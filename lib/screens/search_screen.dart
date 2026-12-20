import '../models/archive_library.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/archive_models.dart';
import '../models/channel.dart';
import '../models/epg_program.dart';
import '../models/xtream_series.dart';
import '../services/app_preferences.dart';
import '../services/archive_ready_watch.dart';
import '../services/archive_service.dart';
import '../services/catalog_database.dart';
import '../services/desktop_mini_player.dart';
import '../services/epg_service.dart';
import '../services/programme_search.dart';
import '../widgets/programme_actions.dart';
import '../services/external_player.dart';
import 'external_player_open.dart';
import '../services/playback_service.dart';
import '../services/play_on_tv/play_on_tv_items.dart';
import '../services/playlist_manager.dart';
import '../services/search_sort.dart';
import '../services/search_title_groups.dart';
import '../services/user_activity.dart';
import '../utils/catalog_year_filter.dart';
import '../widgets/glass_filter_chip.dart';
import '../widgets/desktop_row_scroller.dart';
import '../widgets/glass_menu.dart';
import '../widgets/hold_to_activate.dart';
import '../widgets/tv_dialog_option.dart';
import '../services/storage_service.dart';
import '../services/tmdb_enrichment_service.dart';
import '../utils/tv_theme.dart';
import '../utils/title_search.dart';
import '../utils/typing_pause.dart';
import '../widgets/title_hold_menu.dart';
import '../widgets/vod_group_pick.dart';
import '../utils/poster_look.dart';
import '../widgets/poster_card.dart';
import '../widgets/search_list_tiles.dart';
import '../widgets/search_source_menu.dart';
import '../widgets/settings_scaffold.dart';
import '../widgets/tv_text_field_gate.dart';
import 'archive_detail_screen.dart';
import 'archive_playback.dart';
import 'movie_detail_screen.dart';
import 'desktop_player_screen.dart';
import 'player_screen.dart';
import 'series_detail_screen.dart';
import '../l10n/l10n.dart';
import '../services/vesper_ai/vesper_ai.dart';
import '../utils/desktop_platform.dart';
import '../utils/hub_title_order.dart';
import '../services/channel_name_events.dart';

/// Full-screen search — a search bar plus every matching result grouped
/// into its own horizontally-scrolling poster row (Live TV, Movies, TV
/// Shows — in that order, each shown only when it actually has matches —
/// then the Media Hub's Movies and TV Shows under their own heading),
/// instead of the old single flat list gated behind a scope switch. Every
/// content type is visible at once now, the same way a modern TV app's
/// search results page reads.
class SearchScreen extends StatefulWidget {
  /// Tests: the TMDB lookup behind the Year chip.
  @visibleForTesting
  static TmdbEnrichmentService Function(StorageService, CatalogDatabase)?
      debugYearService;

  /// Tests: the Year picks kept for the app run.
  @visibleForTesting
  static void debugForgetYears() => _SearchScreenState._yearFilters.clear();

  const SearchScreen({
    super.key,
    required this.initialScope,
    this.initialQuery,
  });

  /// Searched at once (Vesper AI's "search for ...").
  final String? initialQuery;

  /// Kept for call-site compatibility (callers still pass the tab the user
  /// was on) but no longer used to gate results — every type now shows
  /// together regardless of where search was opened from.
  final String initialScope;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

/// One row's worth of built poster cards plus its first card's focus node
/// — the latter is what [_SearchScreenState._moveRowFocus] jumps to
/// explicitly, the same "never rely on default directional search across
/// an arbitrary number of posters" principle `tv_home_screen.dart`'s own
/// browse rows already established (see that file's `_browseRowKeys` doc
/// comment) — this screen builds the same shape of problem (an unknown,
/// potentially large number of focusable tiles across several rows) and
/// gets the same fix.
class _ResultRow {
  _ResultRow(
    this.label,
    this.rowKey,
    this.firstFocusNode,
    this.children, {
    this.section,
    this.hasSource = false,
    required this.posterHeight,
    required this.view,
    required this.switchNode,
    this.list = false,
    this.columns = 0,
    this.itemNodes = const [],
    this.total = 0,
  });
  final String label;

  /// Its category for the Row / List switch (`live`, `movies`, `shows`,
  /// `hub_movies`, `hub_shows`).
  final String view;

  /// The heading's Row / List switch ([SearchViewSwitch]).
  final FocusNode switchNode;

  /// Shown as a list: [children] are its lines, [itemNodes] their focus
  /// nodes in order (Up / Down walk them, [_SearchScreenState._moveRowFocus]).
  final bool list;
  final List<FocusNode> itemNodes;

  /// Movies / TV Shows / Media Hub in their second view: a poster grid of
  /// this many cards a line (owner, Apple TV 1144: "for VOD and tv shows
  /// (media hub included) users would prefer a grid type instead of list");
  /// [children] are the cards, [itemNodes] theirs. 0 = not a grid.
  final int columns;
  bool get grid => columns > 0;

  /// Results before a list's cap ([_SearchScreenState._listMax]).
  final int total;

  /// Its cards' artwork height (logos are shorter than posters).
  final double posterHeight;

  /// A heading drawn above this row ("Media Hub"), starting a group.
  final String? section;

  /// Its cards carry a source line (taller row).
  final bool hasSource;

  /// Wraps this row's header + horizontal list — see
  /// [_SearchScreenState._ensureRowVisible]'s doc comment for why this
  /// needs to be the whole row, not just whichever card is focused. Built
  /// before the row's children (not inside this constructor) since the
  /// children's own `onFocusGained` closures need to reference it too.
  final GlobalKey rowKey;
  final FocusNode firstFocusNode;
  final List<Widget> children;
}

class _SearchScreenState extends State<SearchScreen> {
  /// Result cards (and their titles) at the TV home's browse size: bigger
  /// on a computer, and 1.2x more with Interface size Large. They were the
  /// TV-tuned size everywhere, and channel names a small 8 pt (Windows
  /// user, 2026-11-14). Set each build.
  double _scale = 1;
  double get _cardWidth => PosterCard.width * _scale;
  double get _posterHeight => PosterCard.posterHeight * _scale;

  /// The grids' cards: 16:9 with Settings > Wide cards, as on the TV home
  /// rows and Expand catalog. Set each build.
  bool _wideGrid = false;

  /// A portrait phone's wide grid (since 2026-12-18; it kept posters): at
  /// least two cards a line, drawn at [_gridFit] of their size (one whole
  /// 16:9 card filled its 390 px). 1 / 1 everywhere else. Set each build.
  double _gridFit = 1;
  int _gridMinColumns = 1;
  double _pageWidth = 0;
  double get _gridCardWidth =>
      _wideGrid ? PosterCard.wideStyleWidth * _scale * _gridFit : _cardWidth;
  double get _gridPosterHeight => _wideGrid
      ? PosterCard.wideStylePosterHeight * _scale * _gridFit
      : _posterHeight;

  /// Cards a grid line holds (a card is its width + its padding, the
  /// poster look's gap; the lines have 10 on each side).
  int get _gridColumns =>
      ((_pageWidth - 20) / (_gridCardWidth + PosterCard.gap))
          .floor()
          .clamp(_gridMinColumns, 1000)
          .toInt();

  final _controller = TextEditingController();
  final _searchFieldFocus = FocusNode();

  /// The first "Recent searches" chip — Down from the empty search field.
  final _recentFirstFocus = FocusNode(debugLabel: 'recent-search-0');

  /// Holds focus (not a text field) while a picked recent search loads.
  /// The picked chip leaves the tree with the results, and focus then went
  /// back to the search field, reopening the keyboard (owner, 2026-10-18).
  final _resultsHolder = FocusNode(
    debugLabel: 'search-results-holder',
    skipTraversal: true,
  );

  /// Set by a picked recent search: focus the first result row once built.
  bool _focusResultsWhenReady = false;
  String _query = '';

  /// What the results show: [_query] once typing has rested ([_wait]: 1 s
  /// after the last remote press on VesperTV's keyboard, arrows included, or
  /// 1.5 s after the last letter on a system keyboard), and never for one
  /// letter. Each keystroke rebuilt the whole page (every live channel
  /// ranked, every row built): 425-517 ms builds on a Fire Stick, the
  /// keyboard waiting on them (LOG-EV8DPH, 2026-12-08); and 350 ms after the
  /// last letter still ran between letters, the way to the next one taking
  /// longer (owner, 1261). Now a keystroke only updates the field.
  String _shown = '';

  // ---- Sort and Year chips (Movies, TV Shows, Media Hub) ------------------
  // cillfog (Discord, 2026-12-08) and the owner: "newer" or by years.

  /// The categories with Sort / Year chips.
  static const _chipViews = {'movies', 'shows', 'hub_movies', 'hub_shows'};

  /// Sort per category, per viewer (saved).
  Map<String, String> _sortIds = const {};

  /// Year per category, kept for the app run (like Expand catalog's).
  static final Map<String, CatalogYearFilter> _yearFilters = {};

  /// The years of each category's matched titles (the Year menu's choices)
  /// and the year filter in effect (null: none, or one keeping nothing for
  /// these results, which is then not applied).
  final Map<String, List<int?>> _matchedYears = {};
  final Map<String, CatalogYearFilter?> _yearInEffect = {};

  final Map<String, FocusNode> _chipNodes = {};
  FocusNode _chipNode(String id) => _chipNodes.putIfAbsent(id, FocusNode.new);

  SearchSort _sortOf(String view) => SearchSort.of(_sortIds[view]);

  /// [items] after the category's Year and Sort, the same list object while
  /// neither they nor the items change (the rows' grouping is kept by it).
  final Map<String, (Object, SearchSort, CatalogYearFilter?, Object)> _refined =
      {};

  List<T> _refine<T>(String view, List<T> items,
      {required String Function(T) name,
      required int? Function(T) year,
      DateTime? Function(T)? added}) {
    final sort = _sortOf(view);
    final picked = _yearFilters[view];
    final hit = _refined[view];
    if (hit != null &&
        identical(hit.$1, items) &&
        hit.$2 == sort &&
        hit.$3 == picked) {
      return hit.$4 as List<T>;
    }
    final years = [for (final i in items) year(i)];
    _matchedYears[view] = years;
    var filter = picked;
    if (filter != null && !years.any(filter.keeps)) filter = null;
    _yearInEffect[view] = filter;
    final kept = keepCatalogYear(items, years, filter);
    final out =
        sortSearchResults(kept, sort, name: name, year: year, added: added);
    _refined[view] = (items, sort, picked, out);
    return out;
  }

  /// The name's year, the provider's, then TMDB's ([known] = `knownYear`).
  static int? _yearOfName(String name, int? known) =>
      searchTitleYear(name) ?? known;

  /// Results whose year TMDB is asked at most, per category and search.
  static const _yearLookupMax = 200;

  /// Categories whose TMDB years are being looked up ("Finding years…").
  final Set<String> _findingYears = {};

  /// Ticks when looked-up years came in, so an open Year menu counts again.
  final ValueNotifier<int> _yearsTick = ValueNotifier(0);

  /// The playlists' Movies / TV Shows results still without a year, looked
  /// up on TMDB with the viewer's key (cillfog, 1241: Search never asked,
  /// so his trimmed catalog had no years). Asked when the Year chip opens
  /// or Sort Newest / Oldest is picked, never blocking: what's known shows
  /// at once, and the rows and the menu follow each answer.
  /// [TmdbEnrichmentService] skips what it asked in the last 30 days and
  /// writes the answers to the catalog. The name's and the provider's years
  /// still come first.
  void _findYears(String view) {
    if (view != 'movies' && view != 'shows') return;
    if (_findingYears.contains(view)) return;
    final StorageService storage;
    final CatalogDatabase db;
    try {
      storage = context.read<StorageService>();
      db = context.read<CatalogDatabase>();
    } catch (_) {
      return; // No catalog here (a test without one).
    }
    final key = storage.getTmdbApiKey();
    if (key == null || key.isEmpty) return;
    final items = _refined[view]?.$1;
    if (items is! List) return;
    final service = (SearchScreen.debugYearService ??
        TmdbEnrichmentService.new)(storage, db);
    // Search closed, or other results on screen: no more asking.
    bool stop() => !mounted || !identical(_refined[view]?.$1, items);
    Future<void> Function()? run;
    if (items is List<Channel>) {
      final pending = [
        for (final c in items)
          if (_yearOfName(c.name, c.knownYear) == null) c,
      ].take(_yearLookupMax).toList();
      // M3U shows are Channels too: TMDB's TV lookup is for real shows.
      if (pending.isNotEmpty && view == 'movies') {
        run = () => service.enrichVod(pending,
            stop: stop,
            onProgress: _yearsProgress(
                view,
                () =>
                    [for (final c in items) _yearOfName(c.name, c.knownYear)]));
      }
    } else if (items is List<XtreamSeries>) {
      final pending = [
        for (final s in items)
          if (_yearOfName(s.name, s.knownYear) == null) s,
      ].take(_yearLookupMax).toList();
      if (pending.isNotEmpty) {
        run = () => service.enrichSeries(pending,
            stop: stop,
            onProgress: _yearsProgress(
                view,
                () =>
                    [for (final s in items) _yearOfName(s.name, s.knownYear)]));
      }
    }
    if (run == null) return;
    setState(() => _findingYears.add(view));
    _yearsTick.value++;
    unawaited(run().whenComplete(() {
      if (!mounted) return;
      setState(() {
        _findingYears.remove(view);
        // The answers landed on the results in place: filter, sort and
        // group them again (an unchanged list keeps its old cards).
        _refined.remove(view);
        _titleGroups.remove(view == 'movies' ? 'vod' : 'series');
      });
      _countYearsAgain();
    }));
  }

  /// A lookup's progress: an open Year menu counts again at most every
  /// 400 ms. The page waits for the end: rebuilding it each time is slow on
  /// a weak box, and the cards would move under the remote.
  void Function(int, int) _yearsProgress(
      String view, List<int?> Function() years) {
    var last = DateTime.fromMillisecondsSinceEpoch(0);
    return (done, total) {
      if (!mounted || done >= total) return;
      final now = DateTime.now();
      if (now.difference(last) < const Duration(milliseconds: 400)) return;
      last = now;
      _matchedYears[view] = years();
      _yearsTick.value++;
    };
  }

  /// After the page counted the years again (its next build), the Year
  /// menu reads them.
  void _countYearsAgain() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _yearsTick.value++;
      });

  Future<void> _pickSort(String view) async {
    final current = _sortOf(view);
    final picked = await showGlassMenu<SearchSort>(
      context: context,
      builder: (dialogContext) => SwallowHeldActivate(
        child: GlassMenuDialog(
          title: Text(tr('Sort')),
          maxWidth: 420,
          children: [
            for (final s in SearchSort.values)
              TvDialogOption(
                autofocus: s == current,
                onPressed: () => Navigator.of(dialogContext).pop(s),
                child: GlassMenuChoice(label: s.label, on: s == current),
              ),
          ],
        ),
      ),
    );
    if (!mounted || picked == null || picked == current) return;
    final storage = context.read<StorageService>();
    setState(() => _sortIds = {..._sortIds, view: picked.id});
    unawaited(storage.setSearchSort(view, picked.id));
    if (picked == SearchSort.newest || picked == SearchSort.oldest) {
      _findYears(view);
    }
  }

  Future<void> _pickYear(String view) async {
    _findYears(view);
    final current = _yearInEffect[view];
    Widget section(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
          child: Text(title,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white60)),
        );
    final picked = await showGlassMenu<({CatalogYearFilter? filter})>(
      context: context,
      builder: (dialogContext) {
        Widget option(CatalogYearFilter? filter, String label, [int? count]) =>
            TvDialogOption(
              key: ValueKey(filter ?? 'all'),
              autofocus: filter == current,
              onPressed: () =>
                  Navigator.of(dialogContext).pop((filter: filter)),
              child: GlassMenuChoice(
                  label: label,
                  on: filter == current,
                  detail: count == null ? null : '$count'),
            );
        // Counts again as TMDB's years come in ([_findYears]).
        return ValueListenableBuilder<int>(
          valueListenable: _yearsTick,
          builder: (context, _, __) {
            final choices = catalogYearChoices(_matchedYears[view] ?? const []);
            final finding = _findingYears.contains(view);
            return SwallowHeldActivate(
              child: GlassMenuDialog(
                title: Text(tr('Year')),
                maxWidth: 420,
                children: [
                  option(null, tr('All years')),
                  if (finding)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                      child: Text(tr('Finding years…'),
                          style: const TextStyle(color: Colors.white60)),
                    ),
                  if (choices.decades.isNotEmpty) ...[
                    section(tr('Decade')),
                    for (final c in choices.decades)
                      option(c.filter, c.filter.label, c.count),
                  ],
                  if (choices.years.isNotEmpty) ...[
                    section(tr('Year')),
                    for (final c in choices.years)
                      option(c.filter, c.filter.label, c.count),
                  ] else if (!finding)
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                          tr('These titles carry nothing to filter by.'),
                          style: const TextStyle(color: Colors.white70)),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
    if (!mounted || picked == null) return;
    setState(() {
      final f = picked.filter;
      if (f == null) {
        _yearFilters.remove(view);
      } else {
        _yearFilters[view] = f;
      }
    });
  }

  /// The heading's Sort and Year chips after its Row / Grid switch; Left /
  /// Right walk switch, Sort, Year.
  List<Widget> _chips(_ResultRow row, int rowIndex) {
    final view = row.view;
    final sortNode = _chipNode('sort|$view'),
        yearNode = _chipNode('year|$view');
    KeyEventResult key(FocusNode? left, FocusNode? right, KeyEvent e) {
      if (e is! KeyDownEvent && e is! KeyRepeatEvent) {
        return e.logicalKey == LogicalKeyboardKey.arrowLeft ||
                e.logicalKey == LogicalKeyboardKey.arrowRight
            ? KeyEventResult.handled
            : KeyEventResult.ignored;
      }
      if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
        left?.requestFocus();
        return KeyEventResult.handled;
      }
      if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
        right?.requestFocus();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    final sort = _sortOf(view);
    final year = _yearInEffect[view];
    return [
      Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (on) {
          if (!on) return;
          _focusedZone = rowIndex;
          _ensureRowVisible(row.rowKey);
        },
        child: Wrap(spacing: 6 * _scale, children: [
          GlassFilterChip(
            focusNode: sortNode,
            icon: Icons.sort,
            label: sort == SearchSort.best ? tr('Sort') : sort.label,
            maxLabelWidth: 180 * _scale,
            selected: sort != SearchSort.best,
            onSelect: () => unawaited(_pickSort(view)),
            onKey: (e) => key(row.switchNode, yearNode, e),
          ),
          GlassFilterChip(
            focusNode: yearNode,
            icon: Icons.calendar_month,
            label: year?.label ?? tr('Year'),
            maxLabelWidth: 140 * _scale,
            selected: year != null,
            onSelect: () => unawaited(_pickYear(view)),
            onKey: (e) => key(sortNode, null, e),
          ),
        ]),
      ),
    ];
  }

  bool _headingFocused(_ResultRow row) =>
      row.switchNode.hasPrimaryFocus ||
      (_chipViews.contains(row.view) &&
          (_chipNode('sort|${row.view}').hasPrimaryFocus ||
              _chipNode('year|${row.view}').hasPrimaryFocus));
  List<String> _recentSearches = [];

  /// Xtream Movies/TV Shows results, queried from [CatalogDatabase]
  /// directly rather than `PlaylistManager.allCachedVod`/`allCachedSeries`
  /// — those only ever reflect whatever's paged into memory this session,
  /// capped at 300 items per category even then, so a title anywhere past
  /// that cap in a large category was invisible to search even though it
  /// was fully synced to disk. Null means "no query run yet for the
  /// current text" (shows a brief loading spinner), distinct from an
  /// empty list (a real "nothing found").
  List<Channel>? _dbVodResults;
  List<XtreamSeries>? _dbSeriesResults;
  final _wait = TypingWait();

  /// The TV guide's programmes whose title matches (Discord suggestion
  /// "Program search": "like on Tivimate"), each with the channel it airs
  /// on (the viewer's own channels only: a hidden one never shows); null =
  /// not searched yet for this text.
  List<(EpgProgram, Channel)>? _programmes;
  EpgService? _guide;

  /// Media Hub matches (its sources' search + loaded rows, Other left out),
  /// by type; asked over the network, so on their own, slower debounce.
  List<(ArchiveSource, ArchiveMeta)> _hubMovies = const [];
  List<(ArchiveSource, ArchiveMeta)> _hubShows = const [];
  bool _hubSearching = false;
  Timer? _hubDebounce;

  /// Media Hub sources answer one by one; their rows are applied at most
  /// every [_hubPublishGap] so a dozen replies don't each rebuild the page.
  static const _hubPublishGap = Duration(milliseconds: 350);
  Timer? _hubPublish;
  void Function()? _pendingHubUpdate;

  /// A row's results are capped: a big cached catalog matched hundreds of
  /// titles per keystroke.
  static const _hubRowMax = 100;

  /// One key + first-card node per row for the screen's lifetime. New ones
  /// on every build remounted every row (all posters) per rebuild.
  final Map<String, GlobalKey> _rowKeys = {};
  final Map<String, FocusNode> _rowNodes = {};
  GlobalKey _rowKey(String id) => _rowKeys.putIfAbsent(id, GlobalKey.new);
  FocusNode _rowNode(String id) => _rowNodes.putIfAbsent(id, FocusNode.new);

  /// Each category's Row / List switch, and its list lines' nodes (by
  /// category + result id), kept while the page is open.
  final Map<String, FocusNode> _switchNodes = {};
  final Map<String, FocusNode> _itemNodes = {};
  FocusNode _switchNode(String view) =>
      _switchNodes.putIfAbsent(view, FocusNode.new);
  FocusNode _itemNode(String key) => _itemNodes.putIfAbsent(key, FocusNode.new);

  /// Row / List per category (owner, 2026-12-02: "A single row isn't
  /// great ... view each categories as List"). Every category opens as a
  /// row (owner on 1140: "for channels row should be default actually
  /// otherwise you can't see any other content"); List is the viewer's
  /// pick, remembered per category.
  late Map<String, String> _views =
      context.read<StorageService>().getSearchViews();
  bool _isList(String view) => (_views[view] ?? 'row') == 'list';
  void _setView(String view, bool list) {
    setState(() => _views = {..._views, view: list ? 'list' : 'row'});
    unawaited(context.read<StorageService>().setSearchViews(_views));
  }

  /// A list shows at most this many results (a short query matched
  /// thousands of channels); typing more narrows it.
  static const _listMax = 150;

  /// The last Up (-1) / Down (+1): which edge a list line scrolls to.
  int _lastDelta = 1;

  /// Channel names folded once while this page is open
  /// ([TitleSearch.prepare]), kept with each channel object: a rebuilt
  /// visible list keeps the same channels. The name is kept beside it (an
  /// editor rename shows a new one). Gone with the page: 350k channels'
  /// names would be ~35 MB kept for nothing.
  final _foldedNames =
      Expando<(String, FoldedTitle, bool)>('search names');

  (String, FoldedTitle, bool) _named(Channel c) {
    final name = c.name;
    final hit = _foldedNames[c];
    if (hit != null && identical(hit.$1, name)) return hit;
    // A live event slot (TSN+ 05, ESPN+ 123: …) goes after the real
    // networks ([isEventSlotName]); read once with the fold.
    final named =
        (name, TitleSearch.prepare(name), c.isLive && isEventSlotName(name));
    _foldedNames[c] = named;
    return named;
  }

  FoldedTitle _foldedName(Channel c) => _named(c).$2;

  /// Local matches of the last query per category, reused while neither the
  /// query nor the channel list changed (Media Hub replies rebuild the page).
  final Map<String, (Object, List<Channel>)> _localMatches = {};
  List<Channel> _matching(
    PlaylistManager playlist,
    String category,
    TitleSearch search,
    String query,
  ) {
    // Live TV: hidden groups too with Search in hidden groups on.
    final all = category == 'tv'
        ? playlist.searchChannels()
        : playlist.visibleChannels(category: category);
    // Folding drops the '+': "tsn" and "tsn+" fold the same.
    final slotsLast = !queryNamesEventSlot(query);
    final signature = (
      search.folded,
      slotsLast,
      all.length,
      all.isEmpty ? 0 : identityHashCode(all.first),
      all.isEmpty ? 0 : identityHashCode(all.last),
    );
    final cached = _localMatches[category];
    if (cached != null && cached.$1 == signature) return cached.$2;
    // Best matches first, playlist order within each: "TSN" lists the TSN
    // channels before "Sportsnet", which only holds the letters (Vesper
    // voice search report, 2026-11-06).
    // Event slots (TSN+ 01..45, ESPN+ 123: …) after every real channel the
    // query matches, in their own order, unless the query names a slot
    // ("TSN+ 05"): "TSN" lists TSN 1-5 first, not 300 slots (owner,
    // 2026-12-16). The list cap then keeps the real ones.
    final found = rankSearchChannels(all, search,
        slotsLast: slotsLast, named: (c) => (_named(c).$2, _named(c).$3));
    _localMatches[category] = (signature, found);
    return found;
  }

  /// One row's results as one group per title ([groupSearchTitles]), kept
  /// while that row's result list is the same object (Media Hub replies
  /// rebuild the page; the grouping runs once per query).
  final Map<String, (Object, Object)> _titleGroups = {};
  List<SearchTitleGroup<T>> _grouped<T>(
    String row,
    List<T> items,
    String Function(T) nameOf,
    int? Function(T) yearOf,
  ) {
    final hit = _titleGroups[row];
    if (hit != null && identical(hit.$1, items)) {
      return hit.$2 as List<SearchTitleGroup<T>>;
    }
    final groups = groupSearchTitles(items, nameOf: nameOf, yearOf: yearOf);
    _titleGroups[row] = (items, groups);
    return groups;
  }

  List<SearchTitleGroup<Channel>> _channelGroups(
    String row,
    List<Channel> items,
  ) =>
      _grouped(row, items, (c) => c.name, (c) => c.knownYear);

  /// -1 means the search field/suggestion pills, otherwise an index into
  /// whichever `_ResultRow` list [build] most recently produced — see
  /// [_moveRowFocus].
  int _focusedZone = -1;

  /// playlistId → playlist name, set by [_buildRows] only while two or
  /// more playlists are enabled (null = no source line on the cards).
  Map<String, String>? _sourceNames;

  @override
  void initState() {
    super.initState();
    _recentSearches = context.read<StorageService>().getRecentSearches();
    // Needed for a live-channel search to find anything at all — see
    // PlaylistManager.ensureLiveChannelsLoaded's doc comment.
    final playlist = context.read<PlaylistManager>();
    unawaited(
      playlist.ensureLiveChannelsLoaded().then((_) => _foldLiveNames(playlist)),
    );
    // Programme search asks the guide as the viewer types, never here
    // (reading every title at each open cost seconds on big guides).
    _sortIds = context.read<StorageService>().getSearchSorts();
    try {
      _guide = context.read<EpgService>();
    } catch (_) {
      _guide = null; // No guide here (a test without one).
    }
    final initial = widget.initialQuery?.trim() ?? '';
    if (initial.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _runSearch(initial);
      });
    }
  }

  /// Folds the live channel names while the keyboard opens, a slice per
  /// event-loop turn so frames keep drawing; a letter typed sooner folds
  /// the rest itself ([_foldedName]). 68k names: ~150 ms on a PC.
  Future<void> _foldLiveNames(PlaylistManager playlist) async {
    if (!mounted) return;
    final all = playlist.searchChannels();
    for (var i = 0; i < all.length; i++) {
      _foldedName(all[i]);
      if (i % 2000 == 1999) {
        await Future<void>.delayed(Duration.zero);
        if (!mounted) return;
      }
    }
  }

  @override
  void dispose() {
    _wait.cancel();
    _hubDebounce?.cancel();
    _hubPublish?.cancel();
    for (final node in [
      ..._rowNodes.values,
      ..._switchNodes.values,
      ..._chipNodes.values,
      ..._itemNodes.values,
    ]) {
      node.dispose();
    }
    _controller.dispose();
    _searchFieldFocus.dispose();
    _recentFirstFocus.dispose();
    _resultsHolder.dispose();
    _yearsTick.dispose();
    super.dispose();
  }

  /// Debounced so a real database query (SQL `LIKE` scan over a
  /// potentially 100k+ row table) doesn't fire on every single keystroke
  /// — only once typing actually pauses. Selecting a recent search
  /// ([_runSearch]) is a deliberate one-shot action instead, so that path
  /// searches immediately with no debounce.
  void _onQueryChanged(String value) {
    final wasEmpty = _query.isEmpty;
    _query = value;
    UserActivity.note();
    // The clear button shows / goes.
    if (wasEmpty != value.isEmpty) setState(() {});
    _wait.cancel();
    _hubDebounce?.cancel();
    final trimmed = value.trim();
    // Empty, or one letter (it matches nearly everything): the empty state.
    if (TitleSearch(trimmed).compact.runes.length <
        TypingPause.defaultMinLetters) {
      _applyQuery('');
      return;
    }
    _wait.schedule(() => _applyQuery(trimmed));
  }

  /// The keyboard's search key: the results now, not after the wait, and
  /// for one letter too.
  void _submit(String value) {
    _recordSearch(value);
    final trimmed = value.trim();
    if (trimmed == _shown) return;
    _wait.cancel();
    _applyQuery(trimmed);
  }

  /// Typing paused on [trimmed]: the page shows it, and the catalog, the
  /// guide and the Media Hub are asked (each one at a time, the latest
  /// words only: [_askOneAtATime]).
  void _applyQuery(String trimmed) {
    if (!mounted) return;
    _clearHub();
    final programmes =
        TitleSearch(trimmed).compact.runes.length >= programmeSearchMinLetters;
    final catalog =
        trimmed.isNotEmpty && context.read<PlaylistManager>().hasCatalogDb;
    setState(() {
      _shown = trimmed;
      if (!programmes) _programmes = null;
      if (!catalog) {
        _dbVodResults = null;
        _dbSeriesResults = null;
      }
    });
    if (trimmed.isEmpty) return;
    if (programmes) _askOneAtATime('programmes', trimmed, _runProgrammeSearch);
    if (catalog) _askOneAtATime('catalog', trimmed, _runDbSearch);
    // Asked over the network: a moment later, so a quick next word wins.
    _hubDebounce = Timer(
      const Duration(milliseconds: 150),
      () => _runHubSearch(trimmed),
    );
  }

  /// One [ask] of each [kind] at a time: words typed while one runs wait,
  /// and only the newest of them is asked once it ends (if it is still in
  /// the field). On a Fire Stick each keystroke's catalog search queued
  /// behind the last (8 in 13 s, 1-2.6 s each, LOG-EV8DPH).
  final Map<String, String?> _waitingAsk = {};
  final Set<String> _asking = {};

  void _askOneAtATime(
    String kind,
    String query,
    Future<void> Function(String) ask,
  ) {
    if (_asking.contains(kind)) {
      _waitingAsk[kind] = query;
      return;
    }
    _asking.add(kind);
    unawaited(
      ask(query).catchError((Object e) {
        debugPrint('Search: $kind failed: $e');
      }).whenComplete(() {
        _asking.remove(kind);
        final next = _waitingAsk.remove(kind);
        if (next != null && mounted && next == _query.trim()) {
          _askOneAtATime(kind, next, ask);
        }
      }),
    );
  }

  Future<void> _runDbSearch(String query) async {
    // Settings > General hides Movies/TV Shows: no catalog scan either.
    if (context.read<AppPreferences>().hideMoviesShows) return;
    final playlist = context.read<PlaylistManager>();
    // Restricted to enabled playlists — a disabled playlist's stale
    // cached rows shouldn't surface in search results.
    // Xtream and stored M3U playlists alike (M3uImport).
    final playlistIds = playlist.shownProfiles.map((p) => p.id).toList();
    // Goes through PlaylistManager, not CatalogDatabase directly — see
    // PlaylistManager.searchVisibleVod's doc comment for why a direct DB
    // search has no hidden-group awareness at all.
    final vod = await playlist.searchVisibleVod(query, playlistIds);
    final series = await playlist.searchVisibleSeries(query, playlistIds);
    // The query field may have moved on to something else (or been
    // cleared) by the time this actually returns — a stale result
    // overwriting a newer/empty one would flash wrong results on screen.
    if (!mounted || _query.trim() != query) return;
    setState(() {
      _dbVodResults = vod;
      _dbSeriesResults = series;
    });
  }

  int _hubSearchGeneration = 0;
  void _clearHub() {
    _hubSearchGeneration++;
    _hubPublish?.cancel();
    _hubPublish = null;
    _pendingHubUpdate = null;
    _hubMovies = const [];
    _hubShows = const [];
    _hubSearching = false;
  }

  Future<void> _runHubSearch(String query) async {
    if (context.read<AppPreferences>().hideArchive) return;
    final service = context.read<ArchiveService>();
    if (service.enabledSources.isEmpty) return;
    final generation = ++_hubSearchGeneration;
    setState(() {
      _hubSearching = true;
      _hubMovies = [];
      _hubShows = [];
    });
    final viewer = context.read<StorageService>().viewerGeneration;
    bool current() =>
        mounted &&
        _query.trim() == query &&
        generation == _hubSearchGeneration &&
        context.read<StorageService>().viewerGeneration == viewer;
    List<(ArchiveSource, ArchiveMeta)> flatten(List<ArchiveRow> rows) {
      final seen = <String>{};
      return [
        for (final row in rows)
          for (final meta in row.items)
            if (seen.add(archiveTitleIdentity(row.source, meta)))
              (row.source, meta),
      ];
    }

    List<(ArchiveSource, ArchiveMeta)> merge(
      List<(ArchiveSource, ArchiveMeta)> previous,
      List<(ArchiveSource, ArchiveMeta)> incoming,
    ) {
      final byId = {
        for (final item in previous)
          archiveTitleIdentity(item.$1, item.$2): item,
      };
      for (final item in incoming) {
        final id = archiveTitleIdentity(item.$1, item.$2);
        if (byId[id] == null ||
            byId[id]!.$1.manifestUrl == item.$1.manifestUrl) {
          byId[id] = item;
        }
      }
      return byId.values.toList();
    }

    Future<List<(ArchiveSource, ArchiveMeta)>> find(ArchiveType type) async {
      final seen = <String>{};
      return [
        for (final row in await service.searchRows(
          type,
          query,
          underOther: false,
          isCurrent: current,
          onRows: (rows) {
            if (!current()) return;
            final incoming = flatten(rows);
            final previous = _pendingHubUpdate;
            _pendingHubUpdate = () {
              previous?.call();
              if (type == ArchiveType.movie) {
                _hubMovies = merge(_hubMovies, incoming);
              } else {
                _hubShows = merge(_hubShows, incoming);
              }
            };
            _hubPublish ??= Timer(_hubPublishGap, () {
              _hubPublish = null;
              final update = _pendingHubUpdate;
              _pendingHubUpdate = null;
              if (update != null && current()) setState(update);
            });
          },
        ))
          for (final m in row.items)
            if (seen.add(archiveTitleIdentity(row.source, m))) (row.source, m),
      ];
    }

    final List<(ArchiveSource, ArchiveMeta)> movies, shows;
    try {
      (movies, shows) = await (
        find(ArchiveType.movie),
        find(ArchiveType.series),
      ).wait;
    } catch (e) {
      debugPrint('SearchScreen: Media Hub search failed=${e.runtimeType}');
      if (current()) {
        setState(() => _hubSearching = false);
      }
      return;
    }
    // Typing moved on meanwhile: a stale answer must not show.
    if (!current()) return;
    _hubPublish?.cancel();
    _hubPublish = null;
    final pending = _pendingHubUpdate;
    _pendingHubUpdate = null;
    setState(() {
      pending?.call();
      _hubMovies = merge(_hubMovies, movies);
      _hubShows = merge(_hubShows, shows);
      _hubSearching = false;
    });
  }

  void _openHubTitle(ArchiveSource source, ArchiveMeta meta) {
    _recordSearch(_query);
    if (meta.type == ArchiveType.series) {
      openArchiveSeries(context, source, meta);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ArchiveDetailScreen(source: source, preview: meta),
      ),
    );
  }

  /// Records a completed search (explicit submit, or picking a result) for
  /// the quick-access pills shown while the field is empty — not on every
  /// keystroke, which would just fill history with partial fragments.
  void _recordSearch(String query) {
    if (query.trim().isEmpty) return;
    context.read<StorageService>().addRecentSearch(query).then((_) {
      if (mounted)
        setState(
          () => _recentSearches =
              context.read<StorageService>().getRecentSearches(),
        );
    });
  }

  void _runSearch(String query) {
    _controller.text = query;
    _controller.selection = TextSelection.collapsed(offset: query.length);
    _query = query;
    _wait.cancel();
    _hubDebounce?.cancel();
    _applyQuery(query.trim());
  }

  /// The guide's programmes for [query] ([EpgService.searchProgrammes]),
  /// each on the first of the viewer's channels showing that guide channel.
  Future<void> _runProgrammeSearch(String query) async {
    final epg = _guide;
    if (!mounted || epg == null) return;
    if (TitleSearch(query).compact.runes.length < programmeSearchMinLetters) {
      return;
    }
    final playlist = context.read<PlaylistManager>();
    final found = await epg.searchProgrammes(query);
    if (!mounted || _query.trim() != query) return;
    final byEpg = <String, Channel>{};
    for (final c in playlist.searchChannels()) {
      byEpg.putIfAbsent(normalizeEpgId(c.epgId), () => c);
    }
    final out = <(EpgProgram, Channel)>[
      for (final p in found)
        if (byEpg[normalizeEpgId(p.channelId)] case final c?) (p, c),
    ];
    setState(() => _programmes = out);
  }

  /// OK on a programme: on now = its channel plays; later = the guide's
  /// programme menu (Remind me, Record...).
  void _openProgramme(EpgProgram programme, Channel channel) {
    if (programmeOnNow(programme, DateTime.now())) {
      unawaited(_openChannel(channel));
    } else {
      unawaited(_programmeMenu(programme, channel));
    }
  }

  Future<void> _programmeMenu(EpgProgram programme, Channel channel) {
    _recordSearch(_query);
    return openProgrammeActions(
      context,
      channel: channel,
      programme: programme,
    );
  }

  Future<void> _openChannel(Channel channel) async {
    _recordSearch(_query);
    // See TvHomeScreen._selectChannel's matching comment — Windows has no
    // PlaybackService-compatible player at all (video_player_hdr has no
    // Windows implementation), so PlayerScreen below fails outright there.
    // Every other entry point (TvHomeScreen, movie/series detail) already
    // branches here; this one was missed, reported directly as "picking a
    // channel from search gives a playback error" on Windows specifically.
    if (usesMediaKit) {
      DesktopMiniPlayer.instance.clear();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DesktopPlayerScreen(channel: channel),
        ),
      );
      return;
    }
    // Settings > Playback > Player: automatic external player.
    if (await ExternalPlayer.instance.handOff(channel)) return;
    if (!mounted) return;
    // Awaited so PlayerScreen's own initState (which also calls play(),
    // guarded to no-op once this channel is already current) doesn't
    // race this call — see TvHomeScreen._selectChannel for the full
    // explanation of the bug this avoids.
    await context.read<PlaybackService>().play(channel);
    if (!mounted) return;
    Navigator.of(context)
        .push(PlayerPageRoute(builder: (_) => PlayerScreen(channel: channel)));
  }

  void _openSeries(XtreamSeries series) {
    _recordSearch(_query);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SeriesDetailScreen(series: series)),
    );
  }

  void _toggleSeriesFavorite(XtreamSeries series) {
    context.read<PlaylistManager>().toggleSeriesFavorite(series);
    _favoriteFeedback(
      context.read<PlaylistManager>().isSeriesFavorited(series.id),
    );
  }

  /// Hold OK on a channel or movie result (user report: hold played the
  /// title instead of adding it to Favourites).
  Future<void> _toggleChannelFavorite(Channel channel) async {
    final playlist = context.read<PlaylistManager>();
    await playlist.toggleFavorite(channel);
    _favoriteFeedback(playlist.isChannelFavorited(channel.id));
  }

  /// Hold OK on a movie / show / Media Hub result: favourite or watched
  /// (title_hold_menu).
  Future<void> _holdMovie(Channel movie) async {
    final playlist = context.read<PlaylistManager>();
    final action = await showTitleHoldMenu(
      context,
      title: movie.name,
      isFavorite: playlist.isChannelFavorited(movie.id),
      watched: context.read<StorageService>().isFullyWatched(movie.id),
      external: ExternalPlayer.instance.canOpen(movie),
      addToGroup: true,
      playOnTv: PlayOnTvItems.channel(playlist, movie),
    );
    if (!mounted || action == null) return;
    if (action == TitleHoldAction.addToGroup) {
      await addTitleToVodGroup(context,
          kind: 'vod', id: movie.id, name: movie.name);
      return;
    }
    if (action == TitleHoldAction.external) {
      await openInExternalPlayer(context, movie);
      if (mounted) setState(() {});
      return;
    }
    if (action == TitleHoldAction.favorite) {
      await _toggleChannelFavorite(movie);
      return;
    }
    await setMovieWatched(
      context,
      movie,
      watched: action == TitleHoldAction.watched,
    );
    if (mounted) setState(() {});
  }

  Future<void> _holdSeries(XtreamSeries series) async {
    final playlist = context.read<PlaylistManager>();
    final action = await showTitleHoldMenu(
      context,
      title: series.name,
      isFavorite: playlist.isSeriesFavorited(series.id),
      addToGroup: true,
      playOnTv: PlayOnTvItems.show(playlist, series),
    );
    if (!mounted || action == null) return;
    if (action == TitleHoldAction.addToGroup) {
      await addTitleToVodGroup(context,
          kind: 'series', id: series.id, name: series.name);
      return;
    }
    if (action == TitleHoldAction.favorite) {
      _toggleSeriesFavorite(series);
      return;
    }
    await setSeriesWatched(
      context,
      series,
      watched: action == TitleHoldAction.watched,
    );
  }

  Future<void> _holdHub(ArchiveSource source, ArchiveMeta meta) async {
    await holdHubTitleMenu(context, source, meta);
    if (mounted) setState(() {});
  }

  void _favoriteFeedback(bool added) {
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added ? tr('Added to Favorites') : tr('Removed from Favorites'),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// A movie (or an M3U show item) opens its page — Play, Trailer and the
  /// description — like everywhere else; only live channels play at once.
  void _openTitle(Channel channel) {
    _recordSearch(_query);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MovieDetailScreen(channel: channel)),
    );
  }

  /// A movie (or M3U show) result: one copy opens as before, two or more
  /// ask which ("Choose a source"), the copy played last first.
  Future<void> _openTitleGroup(SearchTitleGroup<Channel> group) async {
    if (!group.hasCopies) return _openTitle(group.first);
    final recent = _recentlyPlayed();
    final ranks = {for (final (i, c) in recent.indexed) c.id: i};
    final pick = await _chooseSource(
      group.lastPlayedFirst((c) => ranks[c.id]),
      (c) => c.name,
      (c) => c.playlistId,
    );
    if (pick != null && mounted) _openTitle(pick);
  }

  Future<void> _openSeriesGroup(SearchTitleGroup<XtreamSeries> group) async {
    if (!group.hasCopies) return _openSeries(group.first);
    // History keeps episodes; each knows its show.
    final recent = _recentlyPlayed();
    int? rankOf(XtreamSeries s) {
      for (final (i, c) in recent.indexed) {
        if (c.seriesId == s.seriesId && c.playlistId == s.playlistId) return i;
      }
      return null;
    }

    final pick = await _chooseSource(
      group.lastPlayedFirst(rankOf),
      (s) => s.name,
      (s) => s.playlistId,
    );
    if (pick != null && mounted) _openSeries(pick);
  }

  /// The viewer's history, newest first (both players record it); none in
  /// a page without playback (tests).
  List<Channel> _recentlyPlayed() =>
      context.read<PlaybackService?>()?.recentlyPlayed ?? const [];

  /// "Choose a source" for [group]'s copies in their order: a playlist name
  /// per row when the copies come from two or more playlists, else "IPTV".
  Future<T?> _chooseSource<T>(
    SearchTitleGroup<T> group,
    String Function(T) nameOf,
    String Function(T) playlistOf,
  ) async {
    final playlists = {
      for (final p in context.read<PlaylistManager>().profiles) p.id: p.name,
    };
    final many = group.copies.map(playlistOf).toSet().length > 1;
    final index = await showSearchSourceMenu(
      context,
      title: group.displayTitle,
      options: [
        for (final (i, copy) in group.copies.indexed)
          SearchSourceOption(
            source: many ? playlists[playlistOf(copy)] ?? 'IPTV' : 'IPTV',
            title: nameOf(copy),
            quality: group.qualities[i].label,
          ),
      ],
    );
    if (index == null || !mounted) return null;
    return group.copies[index];
  }

  /// Explicit Up/Down between the search field and each result row — see
  /// [_ResultRow]'s doc comment for why this can't be left to default
  /// traversal. `-1` (the search field) is one end of the range, the last
  /// built row is the other; a plain `setState`-free field assignment
  /// (`_focusedZone`) tracks whichever currently has focus, updated by
  /// every row's first poster *and* the search field's own focus change.
  void _moveRowFocus(int delta, List<_ResultRow> rows) {
    final target = _focusedZone + delta;
    // Nothing typed: the recent-search chips are the one row below the
    // field (owner: after Back closed the keyboard, Down went nowhere).
    if (rows.isEmpty && _shown.isEmpty && _recentSearches.isNotEmpty) {
      if (target < -1 || target > 0) return;
      _focusedZone = target;
      (target == -1 ? _searchFieldFocus : _recentFirstFocus).requestFocus();
      return;
    }
    _lastDelta = delta;
    final zone = _focusedZone;
    if (zone >= 0 && zone < rows.length) {
      final row = rows[zone];
      // On the heading's Row / List switch: Down = this category's first
      // result, Up = the category above.
      if (_headingFocused(row)) {
        if (delta > 0) {
          row.firstFocusNode.requestFocus();
        } else {
          _enterZone(zone - 1, rows, fromBelow: true);
        }
        return;
      }
      // A card row: Up = its heading's Row / List switch, then the category
      // above (owner on 1140: Movies' and TV Shows' switches couldn't be
      // reached; Up went straight to the row above).
      if (!row.list && delta < 0 && row.switchNode.context != null) {
        row.switchNode.requestFocus();
        return;
      }
      // A list: Up / Down walk its lines first; Up past the first = its
      // switch, Down past the last = the next category. A grid steps a
      // whole line; Down onto a shorter last line lands on its last card.
      if (row.list) {
        final i = row.itemNodes.indexWhere((n) => n.hasPrimaryFocus);
        if (i >= 0) {
          final step = row.grid ? row.columns : 1;
          final j = i + delta * step;
          if (j < 0) {
            row.switchNode.requestFocus();
            return;
          }
          if (j < row.itemNodes.length) {
            row.itemNodes[j].requestFocus();
            return;
          }
          final last = row.itemNodes.length - 1;
          if (row.grid && delta > 0 && i ~/ step < last ~/ step) {
            row.itemNodes[last].requestFocus();
            return;
          }
        }
      }
    }
    _enterZone(target, rows, fromBelow: delta < 0);
  }

  /// Focus on category [target] (-1 = the search field): its first result,
  /// or a list's last line when arriving from below.
  void _enterZone(
    int target,
    List<_ResultRow> rows, {
    required bool fromBelow,
  }) {
    if (target < -1 || target >= rows.length) return;
    // Set directly rather than relying on a focus-change callback to do
    // it as a side effect — `TextField` only exposes `onTap`, which never
    // fires for a `requestFocus()` triggered programmatically from here,
    // so without this the search field's zone would never actually
    // update and the very next Down press would skip row 0 entirely.
    _focusedZone = target;
    if (target == -1) {
      _searchFieldFocus.requestFocus();
      return;
    }
    final row = rows[target];
    // From below: a list's last line, a grid's last line's first card.
    final last = row.grid
        ? row.itemNodes[(row.itemNodes.length - 1) ~/ row.columns * row.columns]
        : row.itemNodes.lastOrNull;
    if (fromBelow && row.list && last?.context != null) {
      last!.requestFocus();
    } else {
      row.firstFocusNode.requestFocus();
    }
  }

  /// A list line got focus: its category's first line shows the heading
  /// too; the others stay in view at the edge they came from.
  void _showListItem(GlobalKey rowKey, FocusNode node, int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (index == 0) {
        final heading = rowKey.currentContext;
        if (heading != null) Scrollable.ensureVisible(heading, alignment: 0);
        return;
      }
      final ctx = node.context;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        alignmentPolicy: _lastDelta < 0
            ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
            : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  /// Keeps a whole row's header visible when D-pad focus lands on (or
  /// moves within) one of its cards — Flutter's own default "scroll the
  /// focused widget into view" only guarantees the *card* is visible,
  /// which for a row near the bottom of the viewport means it can scroll
  /// just far enough to reveal that one card while pushing an earlier
  /// row's header out of frame above. Reported directly: reaching TV
  /// Shows didn't "roll up" to show it properly, and moving right within
  /// a row made Live TV disappear. Same fix `tv_home_screen.dart`'s own
  /// browse rows already use for this exact problem — `addPostFrameCallback`
  /// so this runs *after* Flutter's own minimal scroll, overriding it
  /// rather than racing it.
  void _ensureRowVisible(GlobalKey rowKey) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = rowKey.currentContext;
      if (ctx != null) {
        // A jump (CLAUDE.md §10): a 200 ms glide per step restarted on
        // every held Up / Down.
        Scrollable.ensureVisible(ctx, alignment: 0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Results follow the catalog as it loads; with no query the page reads
    // nothing from it (the warm-up line has its own listener), so a catalog
    // warm-up notify every 400 ms no longer rebuilds it (frame-cost audit,
    // 2026-11-13).
    context.select<PlaylistManager, int>(
      (p) => _shown.isEmpty ? 0 : p.notifyCount,
    );
    final playlist = context.read<PlaylistManager>();
    _scale = (isDesktopTarget ? 1.26 : 1.0) *
        (context.select<AppPreferences, bool>((p) => p.largeUi) ? 1.2 : 1.0);
    final size = MediaQuery.sizeOf(context);
    _pageWidth = size.width;
    // Poster look (size, corners, spacing, titles): PosterCard's sizes.
    context.select<AppPreferences, PosterLook>((p) => p.posterLook);
    _wideGrid = context.select<AppPreferences, bool>((p) => p.wideCards);
    final portraitPhone = size.width < 600 && size.height > size.width;
    _gridMinColumns = _wideGrid && portraitPhone ? 2 : 1;
    _gridFit = _gridMinColumns < 2
        ? 1
        : math.min(
            1.0,
            ((_pageWidth - 20) / 2 - PosterCard.gap) /
                (PosterCard.wideStyleWidth * _scale));
    final scheme = Theme.of(context).colorScheme;
    final q = _shown.toLowerCase();
    final rows = q.isEmpty ? const <_ResultRow>[] : _buildRows(playlist, q);
    if (_focusResultsWhenReady && rows.isNotEmpty) {
      _focusResultsWhenReady = false;
      final first = rows.first.firstFocusNode;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_resultsHolder.hasFocus) return;
        _focusedZone = 0;
        first.requestFocus();
      });
    }

    // Missed in the original Settings-family gradient redesign — Search
    // isn't a Settings screen, it's reached straight from the main tabs,
    // so it wasn't in that pass at all. Same Stack-behind-a-transparent-
    // Scaffold approach as SettingsScaffold itself (not that widget
    // directly: this AppBar's title is a live TextField, not a plain
    // string, which SettingsScaffold's API doesn't have a slot for).
    return withTvThemeIfNeeded(
      context,
      (context) => Stack(
        children: [
          const Positioned.fill(child: SettingsGradientBackground()),
          // A subtle purple wash distinct from whichever palette is
          // active elsewhere — this screen gets its own quiet
          // identity (per direct feedback wanting it to look more
          // like a modern TV search page) without touching the
          // app-wide theme system every other screen relies on.
          // Low alpha + a soft radial falloff keeps it a hint, not
          // a takeover.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topRight,
                    radius: 1.4,
                    colors: [
                      Colors.deepPurple.withValues(alpha: 0.16),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Around the whole Scaffold, not just the body: the search
          // field lives in the AppBar, and Up/Down from it must be
          // caught here too (closer than the app-level text-editing
          // shortcuts, so it wins over the field's own arrow keys).
          CallbackShortcuts(
            bindings: {
              const TvNavigationActivator(LogicalKeyboardKey.arrowUp): () =>
                  _moveRowFocus(-1, rows),
              const TvNavigationActivator(LogicalKeyboardKey.arrowDown): () =>
                  _moveRowFocus(1, rows),
            },
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                // TV: focused on open, keyboard on OK (a TCL Android TV
                // keyboard opened with the screen came up unusable).
                title: TvTextFieldGate(
                  focusNode: _searchFieldFocus,
                  builder: (context, readOnly) => TextField(
                    controller: _controller,
                    focusNode: _searchFieldFocus,
                    readOnly: readOnly,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      // readOnly = a TV box until OK is pressed.
                      hintText: readOnly
                          ? tr('Search everything... (press OK to type)')
                          : tr('Search everything...'),
                      border: InputBorder.none,
                      // TV: a ring while the remote is on the field
                      // (owner on 1140: Up from the results "lands
                      // nowhere": the field had focus, nothing showed).
                      focusedBorder: readOnly
                          ? OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(
                                color: Theme.of(context).colorScheme.primary,
                                width: 2,
                              ),
                            )
                          : InputBorder.none,
                      contentPadding:
                          context.read<AppPreferences>().isTelevision
                              ? const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                )
                              : null,
                      hintStyle: TextStyle(
                        color: Theme.of(context)
                            .appBarTheme
                            .foregroundColor
                            ?.withValues(alpha: 0.6),
                      ),
                    ),
                    style: TextStyle(
                      color: Theme.of(context).appBarTheme.foregroundColor,
                      fontSize: 18,
                    ),
                    onChanged: _onQueryChanged,
                    onSubmitted: _submit,
                    onTap: () => _focusedZone = -1,
                  ),
                ),
                actions: [
                  // Vesper AI: say it instead ("play TSN 1"...).
                  IconButton(
                    tooltip: 'Vesper AI',
                    icon: const Icon(Icons.mic_none),
                    onPressed: () => VesperAi.instance.openPanel(),
                  ),
                  if (_query.isNotEmpty)
                    IconButton(
                      tooltip: tr('Clear'),
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _wait.cancel();
                        _hubDebounce?.cancel();
                        setState(() {
                          _controller.clear();
                          _query = '';
                          _shown = '';
                          _dbVodResults = null;
                          _dbSeriesResults = null;
                          _programmes = null;
                          _clearHub();
                        });
                      },
                    ),
                ],
              ),
              body: Focus(
                focusNode: _resultsHolder,
                child: Column(
                  children: [
                    if (q.isEmpty) _buildSuggestionPills(scheme),
                    const _WarmupLine(),
                    Expanded(
                      child: q.isEmpty
                          ? (_recentSearches.isEmpty
                              ? Center(
                                  child: Text(
                                    tr(
                                      'Search Live TV, Movies, TV Shows & the Media Hub',
                                    ),
                                  ),
                                )
                              : const SizedBox())
                          : _buildResultRows(rows),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionPills(ColorScheme scheme) {
    if (_recentSearches.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tr('Recent searches'),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              TextButton(
                onPressed: () {
                  context.read<StorageService>().clearRecentSearches();
                  setState(() => _recentSearches = []);
                },
                child: Text(tr('Clear')),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            // Computers: room for the row arrows (44 px) around the chips.
            height: isDesktopTarget ? 44 : 40,
            child: _SideRow(
              builder: (controller) => ListView.separated(
                controller: controller,
                padding: isDesktopTarget
                    ? const EdgeInsets.symmetric(vertical: 2)
                    : null,
                scrollDirection: Axis.horizontal,
                itemCount: _recentSearches.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final term = _recentSearches[i];
                  return ActionChip(
                    focusNode: i == 0 ? _recentFirstFocus : null,
                    avatar: const Icon(Icons.history, size: 16),
                    label: Text(term),
                    onPressed: () {
                      _resultsHolder.requestFocus();
                      // Up from here goes back to the field (zone -1).
                      _focusedZone = 0;
                      _focusResultsWhenReady = true;
                      _runSearch(term);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds every non-empty result row, Live TV first then Movies then TV
  /// Shows — per direct feedback: channels read better smaller than a
  /// movie/show poster, and should lead since that's most often what's
  /// being looked for.
  List<_ResultRow> _buildRows(PlaylistManager playlist, String q) {
    final rows = <_ResultRow>[];
    final search = TitleSearch(q);
    // With two or more playlists on, every card names its playlist.
    final enabled = playlist.shownProfiles;
    _sourceNames =
        enabled.length > 1 ? {for (final p in enabled) p.id: p.name} : null;

    // visibleChannels, not the raw `channels` getter — that one bypasses
    // hidden-group/hidden-channel filtering entirely, which would otherwise
    // let a restricted viewer search their way straight to a hidden
    // channel without ever un-hiding its group.
    final channelMatches = _matching(playlist, 'tv', search, q);
    if (channelMatches.isNotEmpty) {
      rows.add(_buildChannelRow(rows.length, tr('Live TV'), channelMatches));
    }
    final programmes = _programmes;
    if (programmes != null && programmes.isNotEmpty) {
      rows.add(_buildProgrammeRow(rows.length, tr('Programmes'), programmes));
    }
    final prefs = context.read<AppPreferences>();
    if (prefs.hideMoviesShows) return rows..addAll(_buildHubRows(rows.length));

    final vodFound = playlist.hasCatalogDb
        ? _dbVodResults
        : _matching(playlist, 'vod', search, q);
    final vodMatches = vodFound == null
        ? null
        : _refine('movies', vodFound,
            name: (c) => c.name,
            year: (c) => _yearOfName(c.name, c.knownYear),
            added: (c) => c.addedAt);
    if (!prefs.hideMovies && vodMatches != null && vodMatches.isNotEmpty) {
      rows.add(
        _buildTitleRow(
          rows.length,
          tr('Movies'),
          _channelGroups('vod', vodMatches),
          view: 'movies',
        ),
      );
    }

    if (prefs.hideShows) {
      // Settings > General hides TV Shows: no series row.
    } else if (playlist.hasCatalogDb) {
      final seriesFound = _dbSeriesResults;
      final seriesMatches = seriesFound == null
          ? null
          : _refine('shows', seriesFound,
              name: (s) => s.name,
              year: (s) => _yearOfName(s.name, s.knownYear),
              added: (s) => s.addedAt);
      if (seriesMatches != null && seriesMatches.isNotEmpty) {
        rows.add(
          _buildSeriesRow(
            rows.length,
            tr('TV Shows'),
            _grouped(
              'series',
              seriesMatches,
              (s) => s.name,
              (s) => s.knownYear,
            ),
          ),
        );
      }
    } else {
      final seriesMatches = _refine(
          'shows', _matching(playlist, 'series', search, q),
          name: (c) => c.name,
          year: (c) => _yearOfName(c.name, c.knownYear),
          added: (c) => c.addedAt);
      if (seriesMatches.isNotEmpty) {
        rows.add(
          _buildTitleRow(
            rows.length,
            tr('TV Shows'),
            _channelGroups('m3u_series', seriesMatches),
            view: 'shows',
          ),
        );
      }
    }

    return rows..addAll(_buildHubRows(rows.length));
  }

  /// The Media Hub's Movies and TV Shows, after the playlists' rows, under
  /// a "Media Hub" heading so the two never read as one catalog.
  List<_ResultRow> _buildHubRows(int firstIndex) {
    final rows = <_ResultRow>[];
    final watch = ArchiveReadyWatch.instance;
    final hub = context.read<ArchiveService>();
    for (final (id, label, found) in [
      ('hub_movies', tr('Movies'), _hubMovies),
      ('hub_shows', tr('TV Shows'), _hubShows),
    ]) {
      if (found.isEmpty) continue;
      final all = _refine(id, found,
          name: (e) => e.$2.name,
          year: (e) =>
              // "2019" or "2019-2023" (a show's run): its first year.
              int.tryParse(
                  (e.$2.year ?? '').trim().split(RegExp(r'\D')).first) ??
              searchTitleYear(e.$2.name));
      final items = all.length > _hubRowMax ? all.sublist(0, _hubRowMax) : all;
      final rowIndex = firstIndex + rows.length;
      final rowKey = _rowKey(id);
      if (_isList(id)) {
        final nodes = [
          for (final (s, m) in items) _itemNode('$id|${s.key}|${m.id}'),
        ];
        final columns = _gridColumns;
        rows.add(
          _ResultRow(
            label,
            rowKey,
            nodes.first,
            [
              for (var i = 0; i < items.length; i++)
                PosterCard(
                  key: ValueKey('hubg_${items[i].$1.key}_${items[i].$2.id}'),
                  focusNode: nodes[i],
                  title: items[i].$2.name,
                  sourceLabel: items[i].$1.name,
                  imageUrl: items[i].$2.posterUrl,
                  cardWidth: _gridCardWidth,
                  cardPosterHeight: _gridPosterHeight,
                  wideStyle: _wideGrid,
                  backdropUrl: items[i].$2.backgroundUrl,
                  artKey: '${items[i].$1.key}|${items[i].$2.id}',
                  rating: items[i].$2.year,
                  tag: items[i].$2.releaseTag?.label,
                  tagStrong: items[i].$2.releaseTag == HubReleaseTag.isNew,
                  ready: watch.isReady(items[i].$2.id),
                  fetching: watch.fetching.value.contains(items[i].$2.id),
                  isFavorite: hub.isFavorite(items[i].$1, items[i].$2),
                  onToggleFavorite: () => _holdHub(items[i].$1, items[i].$2),
                  onTap: () => _openHubTitle(items[i].$1, items[i].$2),
                  onFocusGained: () {
                    _focusedZone = rowIndex;
                    _showListItem(rowKey, nodes[i], i < columns ? 0 : i);
                  },
                ),
            ],
            section: rows.isEmpty ? tr('Media Hub') : null,
            hasSource: true,
            posterHeight: _gridPosterHeight,
            view: id,
            switchNode: _switchNode(id),
            list: true,
            columns: columns,
            itemNodes: nodes,
            total: items.length,
          ),
        );
        continue;
      }
      final firstFocusNode = _rowNode(id);
      rows.add(
        _ResultRow(
          label,
          rowKey,
          firstFocusNode,
          [
            for (var i = 0; i < items.length; i++)
              PosterCard(
                key: ValueKey(
                  'hub_${label}_${items[i].$1.key}_${items[i].$2.id}',
                ),
                focusNode: i == 0 ? firstFocusNode : null,
                title: items[i].$2.name,
                sourceLabel: items[i].$1.name,
                imageUrl: items[i].$2.posterUrl,
                cardWidth: _cardWidth,
                cardPosterHeight: _posterHeight,
                rating: items[i].$2.year,
                tag: items[i].$2.releaseTag?.label,
                tagStrong: items[i].$2.releaseTag == HubReleaseTag.isNew,
                ready: watch.isReady(items[i].$2.id),
                fetching: watch.fetching.value.contains(items[i].$2.id),
                isFavorite: hub.isFavorite(items[i].$1, items[i].$2),
                onToggleFavorite: () => _holdHub(items[i].$1, items[i].$2),
                onTap: () => _openHubTitle(items[i].$1, items[i].$2),
                onFocusGained: () {
                  _focusedZone = rowIndex;
                  _ensureRowVisible(rowKey);
                },
              ),
          ],
          section: rows.isEmpty ? tr('Media Hub') : null,
          hasSource: true,
          posterHeight: _posterHeight,
          view: id,
          switchNode: _switchNode(id),
          total: items.length,
        ),
      );
    }
    return rows;
  }

  /// [rowIndex] is this row's final position in the list [_buildRows] is
  /// assembling — known at build time (`rows.length` right before this
  /// row is appended), so every poster's `onFocusGained` can close over
  /// the correct, stable index directly instead of inferring it from
  /// whatever `ListView.builder` happened to lay out most recently (which
  /// doesn't reliably match the focused widget's actual row once lazy
  /// building and scrolling are involved).
  /// A live result's source line: its playlist (2+ playlists), and "Hidden"
  /// in front when Search in hidden groups found it in a group the viewer
  /// hid (the TV tab doesn't list it).
  String? _liveSource(Channel c) {
    final name = _sourceNames?[c.playlistId];
    final playlist = context.read<PlaylistManager>();
    if (!playlist.searchesHiddenGroups || !playlist.isInHiddenGroup(c)) {
      return name;
    }
    return name == null ? tr('Hidden') : '${tr('Hidden')} · $name';
  }

  /// Live channels: every match its own card (copies of a channel stay
  /// apart here; movies and shows group, [_buildTitleRow]).
  _ResultRow _buildChannelRow(int rowIndex, String label, List<Channel> items) {
    final rowKey = _rowKey('local_$label');
    if (_isList('live')) {
      final shown =
          items.length > _listMax ? items.sublist(0, _listMax) : items;
      final nodes = [for (final c in shown) _itemNode('live|${c.id}')];
      final playlist = context.read<PlaylistManager>();
      return _ResultRow(
        label,
        rowKey,
        nodes.first,
        [
          for (var i = 0; i < shown.length; i++)
            SearchChannelTile(
              key: ValueKey('livel_${shown[i].id}'),
              channel: shown[i],
              focusNode: nodes[i],
              scale: _scale,
              source: _liveSource(shown[i]),
              starred: playlist.isChannelFavorited(shown[i].id),
              onTap: () => _openChannel(shown[i]),
              onHold: () => _toggleChannelFavorite(shown[i]),
              onFocusGained: () {
                _focusedZone = rowIndex;
                _showListItem(rowKey, nodes[i], i);
              },
              onLeft: () => _switchNode('live').requestFocus(),
            ),
        ],
        posterHeight: 64 * _scale,
        view: 'live',
        switchNode: _switchNode('live'),
        list: true,
        itemNodes: nodes,
        total: items.length,
      );
    }
    final firstFocusNode = _rowNode('local_$label');
    final children = <Widget>[
      for (var i = 0; i < items.length; i++)
        PosterCard(
          key: ValueKey('${label}_${items[i].id}'),
          focusNode: i == 0 ? firstFocusNode : null,
          title: items[i].name,
          sourceLabel: _liveSource(items[i]),
          imageUrl: items[i].logoUrl,
          // Logos: as wide as a poster (so the name gets the same size),
          // a short box.
          cardWidth: _cardWidth,
          cardPosterHeight: 64 * _scale,
          fit: BoxFit.contain,
          isFavorite: context.read<PlaylistManager>().isChannelFavorited(
                items[i].id,
              ),
          onToggleFavorite: () => _toggleChannelFavorite(items[i]),
          onTap: () => _openChannel(items[i]),
          onFocusGained: () {
            _focusedZone = rowIndex;
            _ensureRowVisible(rowKey);
          },
        ),
    ];
    return _ResultRow(
      label,
      rowKey,
      firstFocusNode,
      children,
      posterHeight: 64 * _scale,
      view: 'live',
      switchNode: _switchNode('live'),
      total: items.length,
    );
  }

  /// The guide's programmes: a card each (the channel's logo, the title,
  /// when + the channel) or, in the List view, a line each with the
  /// programme's progress while it is on. OK = [_openProgramme], hold OK =
  /// the guide's programme menu.
  _ResultRow _buildProgrammeRow(
    int rowIndex,
    String label,
    List<(EpgProgram, Channel)> items,
  ) {
    const view = 'programmes';
    final rowKey = _rowKey(view);
    final shown = items.length > _listMax ? items.sublist(0, _listMax) : items;
    String idOf((EpgProgram, Channel) e) =>
        '${e.$2.id}|${e.$1.start.millisecondsSinceEpoch}';
    if (_isList(view)) {
      final nodes = [for (final e in shown) _itemNode('prog|${idOf(e)}')];
      return _ResultRow(
        label,
        rowKey,
        nodes.first,
        [
          for (var i = 0; i < shown.length; i++)
            SearchProgrammeTile(
              key: ValueKey('progl_${idOf(shown[i])}'),
              programme: shown[i].$1,
              channel: shown[i].$2,
              focusNode: nodes[i],
              scale: _scale,
              source: _sourceNames?[shown[i].$2.playlistId],
              onTap: () => _openProgramme(shown[i].$1, shown[i].$2),
              onHold: () => unawaited(_programmeMenu(shown[i].$1, shown[i].$2)),
              onFocusGained: () {
                _focusedZone = rowIndex;
                _showListItem(rowKey, nodes[i], i);
              },
              onLeft: () => _switchNode(view).requestFocus(),
            ),
        ],
        posterHeight: 64 * _scale,
        view: view,
        switchNode: _switchNode(view),
        list: true,
        itemNodes: nodes,
        total: items.length,
      );
    }
    final firstFocusNode = _rowNode(view);
    return _ResultRow(
      label,
      rowKey,
      firstFocusNode,
      [
        for (var i = 0; i < shown.length; i++)
          PosterCard(
            key: ValueKey('prog_${idOf(shown[i])}'),
            focusNode: i == 0 ? firstFocusNode : null,
            title: shown[i].$1.title,
            sourceLabel: '${programmeWhen(shown[i].$1)} · ${shown[i].$2.name}',
            imageUrl: shown[i].$2.logoUrl,
            cardWidth: _cardWidth,
            cardPosterHeight: 64 * _scale,
            fit: BoxFit.contain,
            onToggleFavorite: () =>
                unawaited(_programmeMenu(shown[i].$1, shown[i].$2)),
            onTap: () => _openProgramme(shown[i].$1, shown[i].$2),
            onFocusGained: () {
              _focusedZone = rowIndex;
              _ensureRowVisible(rowKey);
            },
          ),
      ],
      hasSource: true,
      posterHeight: 64 * _scale,
      view: view,
      switchNode: _switchNode(view),
      total: items.length,
    );
  }

  /// A movie / show result as a list line ([_titleCard]'s list twin).
  /// A movie / show result's card. One copy: the card as before (its own
  /// name and playlist). Two or more: the clean title + year, "N sources"
  /// and the best copy's quality tag; poster and rating from the first copy
  /// (best picture first) that has one.
  PosterCard _titleCard<T>(
    SearchTitleGroup<T> group, {
    required Key key,
    required FocusNode? focusNode,
    required String Function(T) nameOf,
    required String playlistId,
    required String? Function(T) imageOf,
    String? Function(T)? ratingOf,
    required bool Function(T) isStarred,
    required void Function(T) onHold,
    required VoidCallback onTap,
    required int rowIndex,
    required GlobalKey rowKey,
    bool grid = false,
    String? Function(T)? backdropOf,
    Future<String?> Function(T)? loadBackdrop,
    VoidCallback? onFocused,
  }) {
    final many = group.hasCopies;
    String? firstOf(String? Function(T) of) {
      for (final copy in group.copies) {
        final value = of(copy);
        if (value != null && value.isNotEmpty) return value;
      }
      return null;
    }

    final wide = grid && _wideGrid;
    final load = loadBackdrop;
    // Hold OK acts on a starred copy when there is one, so the hold menu's
    // Add / Remove matches the card's star.
    final starred = group.copies.where(isStarred).firstOrNull;
    return PosterCard(
      key: key,
      focusNode: focusNode,
      title: many ? group.displayTitle : nameOf(group.first),
      sourceLabel: many
          ? tr('{n} sources', {'n': group.copies.length})
          : _sourceNames?[playlistId],
      imageUrl: many ? firstOf(imageOf) : imageOf(group.first),
      rating: ratingOf == null
          ? null
          : (many ? firstOf(ratingOf) : ratingOf(group.first)),
      tag: many ? group.best.label : null,
      cardWidth: grid ? _gridCardWidth : _cardWidth,
      cardPosterHeight: grid ? _gridPosterHeight : _posterHeight,
      wideStyle: wide,
      backdropUrl: wide && backdropOf != null ? firstOf(backdropOf) : null,
      artKey: wide ? '$key' : null,
      loadBackdrop: wide && load != null ? () => load(group.first) : null,
      isFavorite: starred != null,
      onToggleFavorite: () => onHold(starred ?? group.first),
      onTap: onTap,
      onFocusGained: onFocused ??
          () {
            _focusedZone = rowIndex;
            _ensureRowVisible(rowKey);
          },
    );
  }

  /// Movies (and M3U shows): one card per title, its copies behind
  /// "Choose a source" (services/search_title_groups.dart).
  _ResultRow _buildTitleRow(
    int rowIndex,
    String label,
    List<SearchTitleGroup<Channel>> groups, {
    required String view,
  }) {
    final rowKey = _rowKey('local_$label');
    final playlist = context.read<PlaylistManager>();
    if (_isList(view)) {
      final shown =
          groups.length > _listMax ? groups.sublist(0, _listMax) : groups;
      final nodes = [for (final g in shown) _itemNode('$view|${g.first.id}')];
      final columns = _gridColumns;
      return _ResultRow(
        label,
        rowKey,
        nodes.first,
        [
          for (final (i, group) in shown.indexed)
            _titleCard<Channel>(
              group,
              key: ValueKey('${view}g_${group.first.id}'),
              focusNode: nodes[i],
              nameOf: (c) => c.name,
              playlistId: group.first.playlistId,
              imageOf: (c) => c.logoUrl,
              ratingOf: (c) => c.rating,
              isStarred: (c) => playlist.isChannelFavorited(c.id),
              onHold: _holdMovie,
              onTap: () => _openTitleGroup(group),
              rowIndex: rowIndex,
              rowKey: rowKey,
              grid: true,
              backdropOf: (c) => c.anyBackdropUrl,
              // A provider movie's get_vod_info brings its backdrop.
              loadBackdrop: (c) async {
                if (!c.rawId.startsWith('xt_vod_')) return c.anyBackdropUrl;
                await playlist.getHeroVodDescription(c);
                return c.anyBackdropUrl;
              },
              onFocused: () {
                _focusedZone = rowIndex;
                _showListItem(rowKey, nodes[i], i < columns ? 0 : i);
              },
            ),
        ],
        hasSource: shown.any((g) => g.hasCopies),
        posterHeight: _gridPosterHeight,
        view: view,
        switchNode: _switchNode(view),
        list: true,
        columns: columns,
        itemNodes: nodes,
        total: groups.length,
      );
    }
    final firstFocusNode = _rowNode('local_$label');
    final children = <Widget>[
      for (final (i, group) in groups.indexed)
        _titleCard<Channel>(
          group,
          key: ValueKey('${label}_${group.first.id}'),
          focusNode: i == 0 ? firstFocusNode : null,
          nameOf: (c) => c.name,
          playlistId: group.first.playlistId,
          imageOf: (c) => c.logoUrl,
          ratingOf: (c) => c.rating,
          isStarred: (c) => playlist.isChannelFavorited(c.id),
          onHold: _holdMovie,
          onTap: () => _openTitleGroup(group),
          rowIndex: rowIndex,
          rowKey: rowKey,
        ),
    ];
    return _ResultRow(
      label,
      rowKey,
      firstFocusNode,
      children,
      hasSource: groups.any((g) => g.hasCopies),
      posterHeight: _posterHeight,
      view: view,
      switchNode: _switchNode(view),
      total: groups.length,
    );
  }

  _ResultRow _buildSeriesRow(
    int rowIndex,
    String label,
    List<SearchTitleGroup<XtreamSeries>> groups,
  ) {
    final rowKey = _rowKey('series_$label');
    final playlist = context.read<PlaylistManager>();
    if (_isList('shows')) {
      final shown =
          groups.length > _listMax ? groups.sublist(0, _listMax) : groups;
      final nodes = [for (final g in shown) _itemNode('shows|${g.first.id}')];
      final columns = _gridColumns;
      return _ResultRow(
        label,
        rowKey,
        nodes.first,
        [
          for (final (i, group) in shown.indexed)
            _titleCard<XtreamSeries>(
              group,
              key: ValueKey('showsg_${group.first.id}'),
              focusNode: nodes[i],
              nameOf: (s) => s.name,
              playlistId: group.first.playlistId,
              imageOf: (s) => s.coverUrl,
              isStarred: (s) => playlist.isSeriesFavorited(s.id),
              onHold: _holdSeries,
              onTap: () => _openSeriesGroup(group),
              rowIndex: rowIndex,
              rowKey: rowKey,
              grid: true,
              backdropOf: (s) => s.anyBackdropUrl,
              loadBackdrop: (s) async {
                await playlist.getHeroSeriesDescription(s);
                return s.anyBackdropUrl;
              },
              onFocused: () {
                _focusedZone = rowIndex;
                _showListItem(rowKey, nodes[i], i < columns ? 0 : i);
              },
            ),
        ],
        hasSource: shown.any((g) => g.hasCopies),
        posterHeight: _gridPosterHeight,
        view: 'shows',
        switchNode: _switchNode('shows'),
        list: true,
        columns: columns,
        itemNodes: nodes,
        total: groups.length,
      );
    }
    final firstFocusNode = _rowNode('series_$label');
    final children = <Widget>[
      for (final (i, group) in groups.indexed)
        _titleCard<XtreamSeries>(
          group,
          key: ValueKey('series_${group.first.id}'),
          focusNode: i == 0 ? firstFocusNode : null,
          nameOf: (s) => s.name,
          playlistId: group.first.playlistId,
          imageOf: (s) => s.coverUrl,
          isStarred: (s) => playlist.isSeriesFavorited(s.id),
          onHold: _holdSeries,
          onTap: () => _openSeriesGroup(group),
          rowIndex: rowIndex,
          rowKey: rowKey,
        ),
    ];
    return _ResultRow(
      label,
      rowKey,
      firstFocusNode,
      children,
      hasSource: groups.any((g) => g.hasCopies),
      posterHeight: _posterHeight,
      view: 'shows',
      switchNode: _switchNode('shows'),
      total: groups.length,
    );
  }

  /// Row titles grow with the cards (not past them).
  TextScaler _labelScaler(BuildContext context) {
    final base = MediaQuery.textScalerOf(context);
    return _scale == 1 ? base : TextScaler.linear(base.scale(1) * _scale);
  }

  /// Left / Right stay in their row: at a row's end Flutter's own arrow
  /// handling picked a card of another row built just off screen, and the
  /// remote then felt stuck there (owner, Apple TV 1116: "Going to the end of
  /// one row brings the focus to the next row but it get stuck"). Up / Down
  /// change rows ([_moveRowFocus]).
  KeyEventResult _keepInRow(
    FocusNode row,
    KeyEvent event, {
    VoidCallback? atStart,
  }) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final right = key == LogicalKeyboardKey.arrowRight;
    if (!right && key != LogicalKeyboardKey.arrowLeft) {
      return KeyEventResult.ignored;
    }
    final focused = FocusManager.instance.primaryFocus;
    if (focused == null || focused.context == null) {
      return KeyEventResult.ignored;
    }
    final here = focused.rect;
    final more = row.traversalDescendants.any(
      (n) =>
          n != focused &&
          n.context != null &&
          (right
              ? n.rect.left >= here.right - 1
              : n.rect.right <= here.left + 1),
    );
    if (more) return KeyEventResult.ignored;
    // Left at the row's start: its heading's Row / List switch.
    if (!right && event is KeyDownEvent) atStart?.call();
    return KeyEventResult.handled;
  }

  /// A category's heading: its name, how many results, the Row / List
  /// switch (and the "Media Hub" section line above the first hub row).
  Widget _heading(_ResultRow row, int rowIndex) => Padding(
        key: row.rowKey,
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (row.section != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: Row(
                  children: [
                    Text(
                      row.section!,
                      textScaler: _labelScaler(context),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Divider(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              // Wraps on a phone: the chips go under the name.
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 6,
                children: [
                  Text(
                    row.label,
                    textScaler: _labelScaler(context),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${row.total}',
                    textScaler: _labelScaler(context),
                    style: const TextStyle(color: Colors.white54),
                  ),
                  const SizedBox(width: 14),
                  SearchViewSwitch(
                    focusNode: row.switchNode,
                    list: row.list,
                    // Channels and programmes list as lines, titles as grids.
                    grid: row.view != 'live' && row.view != 'programmes',
                    scale: _scale,
                    onChanged: (list) => _setView(row.view, list),
                    onFocusGained: () {
                      _focusedZone = rowIndex;
                      _ensureRowVisible(row.rowKey);
                    },
                    onRight: _chipViews.contains(row.view)
                        ? () => _chipNode('sort|${row.view}').requestFocus()
                        : null,
                  ),
                  if (_chipViews.contains(row.view)) ...[
                    const SizedBox(width: 10),
                    ..._chips(row, rowIndex),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      );

  /// A grid's cards, one entry per line of [_ResultRow.columns] (the page's
  /// lazy list builds only the lines on screen). Left / Right are explicit:
  /// Right at a line's end = the next line's first card, Left at a line's
  /// start = the previous line's last (the first line's: the heading's
  /// switch), Right on the last card stays.
  List<Widget> _gridLines(_ResultRow row) {
    final cols = row.columns;
    final count = row.children.length;
    final height = row.posterHeight +
        PosterCard.titleHeight *
            (_wideGrid ? PosterCard.wideStyleScale * _gridFit : 1) *
            _scale +
        (12 + PosterCard.extraGap).clamp(4.0, 40.0) +
        (_sourceNames == null && !row.hasSource
            ? 0
            : PosterCard.sourceHeight * _scale);
    KeyEventResult step(int i, KeyEvent event) {
      if (event is KeyUpEvent) return KeyEventResult.ignored;
      final key = event.logicalKey;
      if (key == LogicalKeyboardKey.arrowRight) {
        if (i + 1 < count) row.itemNodes[i + 1].requestFocus();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowLeft) {
        if (i == 0) {
          if (event is KeyDownEvent) row.switchNode.requestFocus();
        } else {
          row.itemNodes[i - 1].requestFocus();
        }
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    return [
      for (var start = 0; start < count; start += cols)
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
          child: SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = start; i < start + cols && i < count; i++)
                  Focus(
                    canRequestFocus: false,
                    skipTraversal: true,
                    onKeyEvent: (_, event) => step(i, event),
                    child: row.children[i],
                  ),
              ],
            ),
          ),
        ),
    ];
  }

  Widget _buildResultRows(List<_ResultRow> rows) {
    if (rows.isEmpty && _hubSearching) {
      return const Center(child: CircularProgressIndicator());
    }
    if (rows.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off,
                size: 48,
                color: Theme.of(context).disabledColor,
              ),
              const SizedBox(height: 12),
              Text(tr('Nothing found')),
            ],
          ),
        ),
      );
    }
    // One flat lazy list: each category's heading, then its card row or
    // its list lines (a list of 150 channels costs only the lines on
    // screen). The next line is always built (cache extent), so Down from
    // a line finds it.
    final entries = <Widget>[];
    for (final (rowIndex, row) in rows.indexed) {
      entries.add(_heading(row, rowIndex));
      if (row.list) {
        if (row.grid) {
          entries.addAll(_gridLines(row));
        } else {
          entries.addAll(row.children);
        }
        if (row.total > row.children.length) {
          entries.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Text(
                tr('Showing {shown} of {total}: type more to narrow it down', {
                  'shown': row.children.length,
                  'total': row.total,
                }),
                style: const TextStyle(color: Colors.white54),
              ),
            ),
          );
        }
        entries.add(const SizedBox(height: 16));
        continue;
      }
      entries.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: SizedBox(
            height: row.posterHeight +
                PosterCard.titleHeight * _scale +
                12 +
                (_sourceNames == null && !row.hasSource
                    ? 0
                    : PosterCard.sourceHeight * _scale),
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: (node, event) => _keepInRow(
                node,
                event,
                atStart: () => row.switchNode.requestFocus(),
              ),
              child: _SideRow(
                // The arrows centre on the pictures, not the names.
                arrowHeight: row.posterHeight,
                builder: (controller) => ListView(
                  controller: controller,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  // The next card is always built, so [_keepInRow] sees it.
                  scrollCacheExtent: ScrollCacheExtent.pixels(_cardWidth * 2),
                  children: row.children,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      scrollCacheExtent: const ScrollCacheExtent.pixels(600),
      itemCount: entries.length,
      itemBuilder: (context, i) => entries[i],
    );
  }
}

/// A sideways row of the page. Computers: drag it with the mouse, with
/// arrows at both ends while the pointer is over it, as the Media Hub's rows
/// ([DesktopRowScroller]). TV and phones: the list alone.
class _SideRow extends StatefulWidget {
  const _SideRow({required this.builder, this.arrowHeight});

  /// The list, with [controller] on computers (null elsewhere).
  final Widget Function(ScrollController? controller) builder;
  final double? arrowHeight;

  @override
  State<_SideRow> createState() => _SideRowState();
}

class _SideRowState extends State<_SideRow> {
  ScrollController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!isDesktopTarget) return widget.builder(null);
    final controller = _controller ??= ScrollController();
    return DesktopRowScroller(
      controller: controller,
      arrowHeight: widget.arrowHeight,
      child: widget.builder(controller),
    );
  }
}

/// "Still loading the full catalog…" under the search field: the one part
/// of Search that follows every warm-up step.
class _WarmupLine extends StatelessWidget {
  const _WarmupLine();

  @override
  Widget build(BuildContext context) {
    final (warming, done, total) =
        context.select<PlaylistManager, (bool, int, int)>(
      (p) => (
        p.isXtream && p.isWarmingCatalog,
        p.warmCatalogDone,
        p.warmCatalogTotal,
      ),
    );
    if (!warming) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tr(
                'Still loading the full catalog in the background ({warmCatalogDone}/{warmCatalogTotal} categories) — some results may not show up yet.',
                {'warmCatalogDone': done, 'warmCatalogTotal': total},
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// Search's channel order: best match first, the list's order within one;
/// with [slotsLast], event slots ([named]'s flag) after every other match,
/// in their own order.
@visibleForTesting
List<Channel> rankSearchChannels(List<Channel> all, TitleSearch search,
    {required bool slotsLast,
    required (FoldedTitle, bool) Function(Channel) named}) {
  final ranked = <(int, int, int, Channel)>[
    for (final (i, c) in all.indexed)
      if (named(c) case (final f, final slot))
        if (search.rankFolded(f) case final r?)
          (slotsLast && slot ? 1 : 0, r, i, c),
  ]..sort((a, b) => a.$1 != b.$1
      ? a.$1 - b.$1
      : a.$2 != b.$2
          ? a.$2 - b.$2
          : a.$3 - b.$3);
  return [for (final r in ranked) r.$4];
}
