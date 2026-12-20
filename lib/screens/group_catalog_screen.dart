import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/channel.dart';
import '../models/xtream_series.dart';
import '../services/app_preferences.dart';
import '../services/catalog_database.dart';
import '../services/device_memory_service.dart';
import '../services/external_player.dart';
import '../services/gone_series.dart';
import '../services/play_on_tv/play_on_tv_items.dart';
import '../services/playlist_manager.dart';
import '../services/search_title_groups.dart';
import '../services/storage_service.dart';
import '../services/tmdb_enrichment_service.dart';
import '../utils/catalog_sort.dart';
import '../utils/catalog_year_filter.dart';
import '../utils/desktop_platform.dart';
import '../utils/poster_look.dart';
import '../utils/tv_theme.dart';
import '../utils/display_title.dart';
import '../widgets/glass_filter_chip.dart';
import '../widgets/glass_menu.dart';
import '../widgets/hold_to_activate.dart';
import '../widgets/title_hold_menu.dart';
import '../widgets/vod_group_pick.dart';
import '../widgets/detail_header.dart';
import '../widgets/poster_card.dart';
import '../widgets/tv_dialog_option.dart';
import 'movie_detail_screen.dart';
import 'external_player_open.dart';
import 'series_detail_screen.dart';
import '../l10n/l10n.dart';
import '../utils/refined_finish.dart';

/// A single movies/TV-shows group expanded into its own full poster grid —
/// "Expand catalog" on a group's hold-Select menu (see
/// `TvHomeScreen._showGroupOptions`). Previously the only way to see a
/// group laid out this way (rather than one horizontal row in the normal
/// browse view) was to favorite it and go find it under the Favorites tab
/// — reported directly as a roundabout way to do something that should
/// just be available on any group directly. A real pushed route rather
/// than new state folded into `TvHomeScreen` — the physical Back button
/// popping back to the normal browse view is then just how `Navigator`
/// already behaves, no new link needed in that screen's own, already
/// intricate content → groups → tabs back-handling chain.
class GroupCatalogScreen extends StatefulWidget {
  const GroupCatalogScreen({
    super.key,
    required this.category,
    required this.playlistId,
    required this.title,
  })  : favouriteMovies = null,
        favouriteSeries = null,
        allGroups = null,
        allIds = null;

  /// The Favourites tab's Expand catalog (owner, 2026-12-09): the viewer's
  /// starred movies ([movies]) or shows ([series], or [movies] again for M3U
  /// show entries, which are channels) from every playlist, in the order the
  /// tab's row lists them, instead of one category from the catalog database.
  /// Each title opens through its own playlist ([MovieDetailScreen] /
  /// [SeriesDetailScreen] read it off the item), so no playlist id is needed.
  const GroupCatalogScreen.favourites({
    super.key,
    required this.title,
    List<Channel>? movies,
    List<XtreamSeries>? series,
  })  : category = series == null ? 'vod' : 'series',
        playlistId = favouritesPlaylistId,
        favouriteMovies = movies,
        favouriteSeries = series,
        allGroups = null,
        allIds = null;

  /// Movies / TV Shows' All as one catalog (owner, 2026-12-11: "All doesn't
  /// have an expand catalog so a user could filter and see all movies"):
  /// every title of [groups] (category names by playlist id: the groups the
  /// tab shows), read from the catalog database a page at a time. A big
  /// provider has 250k movies: only their row ids stay in memory.
  ///
  /// [ids]: only these titles of [groups] (an own Movies / TV Shows group's
  /// Expand catalog, `UserVodGroups`: a sorted group can hold tens of
  /// thousands).
  const GroupCatalogScreen.all({
    super.key,
    required this.category,
    required this.title,
    required Map<String, List<String>> groups,
    List<String>? ids,
  })  : playlistId = allPlaylistId,
        favouriteMovies = null,
        favouriteSeries = null,
        allGroups = groups,
        allIds = ids;

  /// Stands in for a playlist id in the remembered Year choice's key.
  static const favouritesPlaylistId = '__favourites__';
  static const allPlaylistId = '__all__';

  /// 'vod' or 'series'.
  final String category;
  final String playlistId;
  final String title;

  /// Set only by [GroupCatalogScreen.favourites].
  final List<Channel>? favouriteMovies;
  final List<XtreamSeries>? favouriteSeries;

  /// Set only by [GroupCatalogScreen.all].
  final Map<String, List<String>>? allGroups;
  final List<String>? allIds;

  bool get isFavourites => playlistId == favouritesPlaylistId;
  bool get isAll => allGroups != null;

  @override
  State<GroupCatalogScreen> createState() => _GroupCatalogScreenState();
}

class _GroupCatalogScreenState extends State<GroupCatalogScreen> {
  /// Explicit initial focus target, not Flutter's default guess — reported
  /// directly: on entry, focus landed "at the bottom of the screen"
  /// instead of near the top-left title/back button. `GridView.builder` is
  /// lazy, so at push time only whatever's already visible is realized as
  /// focusable at all, and Flutter's default initial-focus scan apparently
  /// resolved to one of those grid items rather than the AppBar. Same
  /// "explicit beats default" fix already used for this screen's own
  /// back-focus bug (`TvHomeScreen._showGroupOptions`'s `.then()`).
  late final FocusNode _backButtonFocus = FocusNode(
      debugLabel: 'catalog-back',
      onKeyEvent: (node, event) => _onHeaderKey(node, event));

  /// Sort and Year at the top right (a phone: a row under the title): glass
  /// buttons opening glass menus, as in Media Hub's Expand collection (the
  /// Sort was a Material popup). The remote walks Back, Sort and Year with
  /// Left / Right, Down goes to the first title and Up from the grid's top
  /// row to Sort ([_onHeaderKey], [_rowWrap]: explicit, CLAUDE.md §10).
  final FocusNode _sortNode = FocusNode(debugLabel: 'catalog-sort');
  final FocusNode _yearNode = FocusNode(debugLabel: 'catalog-year');

  /// Defaults to whatever order the provider sent (`none`) rather than
  /// forcing a sort nobody asked for — A-Z/Rating/Release Date are all
  /// opt-in via the top-bar menu, per direct feedback wanting a filter bar
  /// up there rather than buried in a menu elsewhere. The last one picked
  /// is kept per category and used again next time (user request,
  /// 2026-10-21: "Date added/updated" was forgotten on leaving).
  CatalogSort _sort = CatalogSort.none;

  /// The Year menu's choice, a decade or one year (`catalog_year_filter
  /// .dart`; Discord suggestion, 2026-12-05), applied before the sort. Kept
  /// per group for the app run, like Media Hub's Expand collection filters.
  CatalogYearFilter? _yearFilter;
  static final Map<String, CatalogYearFilter> _lastYear = {};

  String get _yearKey =>
      '${widget.playlistId}|${widget.category}|${widget.title}';

  /// The year in each loaded title's name, in the loaded list's order: read
  /// once, when the Year menu first opens or a kept choice needs it (most
  /// never open it, and a big category's names cost a weak box tens of ms).
  List<int?>? _nameYears;

  /// Set only once real TMDB-fetched dates start arriving, so the grid
  /// doesn't re-sort to "everything with no date yet" the instant the user
  /// picks Release Date, before any lookups have actually completed.
  bool _enrichmentStarted = false;

  /// Non-null exactly while TMDB enrichment is running — shown as a
  /// progress banner so a partially-sorted category reads as "still
  /// loading" rather than "wrong"/stuck. Reported directly: a newer title
  /// sitting below an older one looked like a broken sort, when it was
  /// really just a title further down the fetch queue that hadn't been
  /// looked up yet — the in-progress order is only ever a prefix of the
  /// final one, never wrong once [_enrichDone] reaches [_enrichTotal].
  int? _enrichDone;
  int? _enrichTotal;

  /// The category's *full* contents, queried straight from
  /// `CatalogDatabase` rather than `PlaylistManager.vodGroups`/
  /// `visibleSeries` — those only ever hold up to
  /// `PlaylistSession._maxItemsPerCategory` (300) items in memory at once
  /// (a deliberate cap for the normal browse rows, which only ever show a
  /// handful at a time anyway). Reported directly: a 900+ item category
  /// only ever showed/sorted its first 300 titles here. The database
  /// itself was never capped — only what got paged into memory was — so
  /// querying it directly is the fix, not raising the in-memory cap (which
  /// would reintroduce the memory-pressure problem that cap exists for,
  /// for every normal browse row too).
  /// The focused title, shown in the spotlight above the grid (backdrop,
  /// name, year, rating). A notifier, not setState: moving focus must not
  /// rebuild the whole grid on a weak box.
  final ValueNotifier<_Spot?> _spot = ValueNotifier(null);

  List<Channel> _vodItems = [];
  List<XtreamSeries> _seriesItems = [];
  bool _loading = true;

  // --- All ([GroupCatalogScreen.all]): titles by page -----------------------

  /// Every title's row id, in the Sort's order ([CatalogDatabase
  /// .allCatalogKeys]).
  Int32List _allKeys = Int32List(0);

  /// What the grid shows: [_allKeys] the Year choice keeps.
  Int32List _keys = Int32List(0);

  static const _pageSize = 60;

  /// Pages kept at once (the grid's screenful and around it).
  static const _pagesKept = 24;

  /// Loaded pages of [_keys] (titles, null for a row gone since), newest
  /// use last; a sort or Year change ([_pagesRun]) drops them.
  final Map<int, List<Object?>> _pages = {};
  final Set<int> _pagesLoading = {};
  int _pagesRun = 0;

  /// Each title's year by row id (row ids ascending), read when the Year
  /// menu first opens or a kept choice needs it.
  ({Int32List keys, Uint16List years})? _yearIndex;
  bool _yearsLoading = false;

  /// The grid's titles by index, so Right at the end of a row can go to the
  /// next row's first title (see [_rowWrap]).
  final Map<int, FocusNode> _gridNodes = {};
  final ScrollController _gridScroll = ScrollController();
  double _rowExtent = 0;

  FocusNode _gridNode(int index) => _gridNodes[index] ??= FocusNode();

  @override
  void initState() {
    super.initState();
    final saved =
        context.read<StorageService>().getCatalogSort(widget.category);
    _sort = catalogSortFrom(saved);
    _yearFilter = _lastYear[_yearKey];
    _loadItems();
  }

  String _sortLabel(CatalogSort mode) => switch (mode) {
        CatalogSort.none => tr('Default'),
        CatalogSort.aToZ => tr('A to Z'),
        CatalogSort.zToA => tr('Z to A'),
        CatalogSort.rating => tr('Rating (high to low)'),
        CatalogSort.addedDate => tr('Date added/updated'),
        CatalogSort.tmdb => 'TMDB',
      };

  Future<void> _loadItems() async {
    if (widget.isAll) {
      await context
          .read<CatalogDatabase>()
          .setAllCatalogGroups(widget.allGroups!, ids: widget.allIds);
      if (!mounted) return;
      await _loadAllKeys();
      return;
    }
    if (widget.isFavourites) {
      // The starred titles are already in memory (the tab's rows list the
      // same ones): no database query, which is by category anyway.
      setState(() {
        _vodItems = List.of(widget.favouriteMovies ?? const []);
        _seriesItems = GoneSeries.without(
            List.of(widget.favouriteSeries ?? const []), (s) => s.id);
        _nameYears = null;
        _loading = false;
      });
      _spotFirst();
      _resumeTmdbSort();
      return;
    }
    final db = context.read<CatalogDatabase>();
    if (widget.category == 'vod') {
      final items = await db.getVodCategory(widget.playlistId, widget.title);
      if (!mounted) return;
      setState(() {
        _vodItems = items;
        _nameYears = null;
        _loading = false;
      });
    } else {
      final items = GoneSeries.without(
          await db.getSeriesCategory(widget.playlistId, widget.title),
          (s) => s.id);
      if (!mounted) return;
      setState(() {
        _seriesItems = items;
        _nameYears = null;
        _loading = false;
      });
    }
    _spotFirst();
    _resumeTmdbSort();
  }

  /// All: the titles' row ids in the Sort's order, then the Year choice
  /// (its index first, when a kept choice needs it).
  Future<void> _loadAllKeys() async {
    final watch = Stopwatch()..start();
    final sort = _sort;
    final keys = await context.read<CatalogDatabase>().allCatalogKeys(
        series: widget.category != 'vod', orderBy: sort.orderBy);
    // Another sort picked meanwhile: its own load shows.
    if (!mounted || sort != _sort) return;
    debugPrint('AllCatalog: ${widget.category} ${keys.length} titles, '
        'sort ${_sort.name}, keys in ${watch.elapsedMilliseconds} ms');
    _allKeys = keys;
    if (_yearFilter != null) await _ensureYearIndex();
    if (!mounted) return;
    final shown = await _keysFor(_yearFilter);
    if (!mounted) return;
    setState(() {
      _keys = shown;
      _pages.clear();
      _pagesRun++;
      _loading = false;
    });
    _spotFirst();
  }

  /// [_allKeys] whose year [filter] keeps (all without one), worked out off
  /// the UI isolate (250k titles).
  Future<Int32List> _keysFor(CatalogYearFilter? filter) async {
    final index = _yearIndex;
    if (filter == null || index == null) return _allKeys;
    return compute(keepAllCatalogYear, (
      keys: _allKeys,
      index: index,
      value: filter.value,
      decade: filter.isDecade,
    ));
  }

  Future<void> _ensureYearIndex() async {
    if (_yearIndex != null || _yearsLoading) return;
    _yearsLoading = true;
    if (mounted) setState(() {});
    final watch = Stopwatch()..start();
    try {
      _yearIndex = await context.read<CatalogDatabase>().allCatalogYears(
          series: widget.category != 'vod', yearOfName: searchTitleYear);
      debugPrint('AllCatalog: years of ${_yearIndex!.keys.length} titles in '
          '${watch.elapsedMilliseconds} ms');
    } finally {
      _yearsLoading = false;
      if (mounted) setState(() {});
    }
  }

  /// All: the title at [index] of the grid, or null while its page loads
  /// (asked for here).
  Object? _allItemAt(int index) {
    final page = index ~/ _pageSize;
    final items = _pages[page];
    if (items == null) {
      _loadPage(page);
      return null;
    }
    // Most recently used last: the oldest pages go first.
    _pages.remove(page);
    _pages[page] = items;
    final i = index % _pageSize;
    return i < items.length ? items[i] : null;
  }

  void _loadPage(int page) {
    if (!_pagesLoading.add(page)) return;
    final run = _pagesRun;
    final start = page * _pageSize;
    final keys =
        _keys.sublist(start, math.min(start + _pageSize, _keys.length));
    final db = context.read<CatalogDatabase>();
    Future<List<Object?>> load() async => widget.category == 'vod'
        ? await db.vodByKeys(keys)
        : await db.seriesByKeys(keys);
    load().then((items) {
      if (!mounted || run != _pagesRun) return;
      _pagesLoading.remove(page);
      while (_pages.length >= _pagesKept) {
        _pages.remove(_pages.keys.first);
      }
      setState(() => _pages[page] = items);
      if (page == 0 && _spot.value == null) _spotFirst();
    }, onError: (Object e) {
      _pagesLoading.remove(page);
      debugPrint('AllCatalog: page $page failed: $e');
    });
  }

  /// The spotlight on the grid's first title (on load and after a Year
  /// choice), or empty when the grid is.
  void _spotFirst() {
    if (widget.isAll) {
      final first = _keys.isEmpty ? null : _allItemAt(0);
      _spot.value = switch (first) {
        final Channel c => _Spot.vod(c),
        final XtreamSeries s => _Spot.series(s),
        _ => null,
      };
      return;
    }
    if (widget.category == 'vod') {
      final first = _shownVod().firstOrNull;
      _spot.value = first == null ? null : _Spot.vod(first);
    } else {
      final first = _shownSeries().firstOrNull;
      _spot.value = first == null ? null : _Spot.series(first);
    }
  }

  /// Each loaded title's year (its name's, the provider's, TMDB's), in the loaded
  /// list's order. The names are read once ([_nameYears]).
  List<int?> _years() => widget.category == 'vod'
      ? catalogYears(
          _vodItems,
          _nameYears ??= catalogNameYears(_vodItems, (c) => c.name),
          (c) => c.knownYear)
      : catalogYears(
          _seriesItems,
          _nameYears ??= catalogNameYears(_seriesItems, (s) => s.name),
          (s) => s.knownYear);

  /// What the grid shows: the Year choice's titles, in the Sort's order.
  List<Channel> _shownVod() => _sortedChannels(_yearFilter == null
      ? _vodItems
      : keepCatalogYear(_vodItems, _years(), _yearFilter));

  List<XtreamSeries> _shownSeries() => _sortedSeries(_yearFilter == null
      ? _seriesItems
      : keepCatalogYear(_seriesItems, _years(), _yearFilter));

  @override
  void dispose() {
    _backButtonFocus.dispose();
    _sortNode.dispose();
    _yearNode.dispose();
    _spot.dispose();
    for (final node in _gridNodes.values) {
      node.dispose();
    }
    _gridScroll.dispose();
    super.dispose();
  }

  /// The category's name as the viewer renamed it (display only), else
  /// the provider's.
  String get _shownTitle =>
      context
          .read<PlaylistManager>()
          .categoryLabel(widget.playlistId, widget.category, widget.title) ??
      widget.title;

  @override
  Widget build(BuildContext context) {
    final vod = widget.category == 'vod';
    final all = widget.isAll;
    final shownVod = _loading || !vod || all ? const <Channel>[] : _shownVod();
    final shownSeries =
        _loading || vod || all ? const <XtreamSeries>[] : _shownSeries();
    final count = all
        ? _keys.length
        : vod
            ? shownVod.length
            : shownSeries.length;
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return withTvThemeIfNeeded(
        context,
        (context) => Stack(
              children: [
                const Positioned.fill(child: ColoredBox(color: Colors.black)),
                // Full height: a shorter box left a visible seam where
                // the image ended (Formuler, 2026-10-31).
                Positioned.fill(
                  child: ValueListenableBuilder<_Spot?>(
                    valueListenable: _spot,
                    builder: (context, spot, _) =>
                        DetailBackdrop(url: spot?.backdrop, fadeLeft: true),
                  ),
                ),
                Scaffold(
                  backgroundColor: Colors.transparent,
                  appBar: AppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    leading: IconButton(
                      tooltip: tr('Back'),
                      focusNode: _backButtonFocus,
                      autofocus: true,
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    toolbarHeight: 64,
                    // Group + count on top, the focused title under it: the
                    // whole body stays a dense grid (more titles per screen).
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                            _loading
                                ? _shownTitle
                                : '$_shownTitle   ·   ${tr('{n} titles', {
                                        'n': count
                                      })}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.white70)),
                        ValueListenableBuilder<_Spot?>(
                          valueListenable: _spot,
                          builder: (context, spot, _) =>
                              _spotLine(context, spot),
                        ),
                      ],
                    ),
                    // Top right; a phone has no room beside the title (a
                    // Portuguese sort name alone is ~300 px), so its
                    // buttons get their own row under it, as in Media
                    // Hub's Expand collection.
                    actions: narrow
                        ? null
                        : [
                            // Centred: the chips keep their own height in
                            // the 64 px bar.
                            Center(child: _chips(narrow: false)),
                            const SizedBox(width: 16),
                          ],
                    bottom: narrow
                        ? PreferredSize(
                            preferredSize: const Size.fromHeight(46),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 8),
                                child: _chips(narrow: true),
                              ),
                            ),
                          )
                        : null,
                  ),
                  body: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : Column(
                          children: [
                            if (_enrichDone != null && _enrichTotal != null)
                              _buildEnrichmentBanner(context),
                            Expanded(
                              child: vod
                                  ? _buildVodGrid(
                                      context,
                                      count,
                                      all
                                          ? (i) => _allItemAt(i) as Channel?
                                          : (i) => shownVod[i])
                                  : _buildSeriesGrid(
                                      context,
                                      count,
                                      all
                                          ? (i) =>
                                              _allItemAt(i) as XtreamSeries?
                                          : (i) => shownSeries[i]),
                            ),
                          ],
                        ),
                ),
              ],
            ));
  }

  /// A saved TMDB sort needs its lookups once the items are in.
  void _resumeTmdbSort() {
    if (_sort == CatalogSort.tmdb && !_enrichmentStarted && !widget.isAll) {
      _enrichmentStarted = true;
      _startEnrichment();
    }
  }

  void _onSortSelected(CatalogSort mode) {
    setState(() {
      _sort = mode;
      // All: the database orders it (TMDB = the release dates it has; no
      // lookups for a whole catalog).
      if (widget.isAll) {
        _loading = true;
        _pagesRun++;
      }
    });
    if (widget.isAll) {
      if (_gridScroll.hasClients) _gridScroll.jumpTo(0);
      unawaited(_loadAllKeys());
    }
    context
        .read<StorageService>()
        .setCatalogSort(widget.category, mode.name)
        .then((_) {
      if (mounted) {
        context.read<PlaylistManager>().applyCatalogSort(widget.category);
      }
    });
    if (mode == CatalogSort.tmdb && !_enrichmentStarted && !widget.isAll) {
      _enrichmentStarted = true;
      _startEnrichment();
    }
  }

  /// Sort and Year, each showing the choice in use: a remembered sort must
  /// not look like the provider's order. "Sort  ·  A to Z" beside the title;
  /// a phone's row shows the choice alone ("A to Z", its icon says which),
  /// like the old Sort button, so both fit. Long names end in "…".
  Widget _chips({required bool narrow}) {
    String label(String name, String? value) =>
        value == null ? name : (narrow ? value : '$name  ·  $value');
    final maxLabel = narrow ? 150.0 : 220.0;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      GlassFilterChip(
        focusNode: _sortNode,
        icon: Icons.sort,
        label: label(
            tr('Sort'), _sort == CatalogSort.none ? null : _sortLabel(_sort)),
        maxLabelWidth: maxLabel,
        selected: _sort != CatalogSort.none,
        onSelect: _pickSort,
        onKey: (e) => _onHeaderKey(_sortNode, e),
      ),
      const SizedBox(width: 6),
      GlassFilterChip(
        focusNode: _yearNode,
        icon: Icons.calendar_month,
        label: label(tr('Year'), _yearFilter?.label),
        maxLabelWidth: maxLabel,
        selected: _yearFilter != null,
        onSelect: _pickYear,
        onKey: (e) => _onHeaderKey(_yearNode, e),
      ),
    ]);
  }

  Future<void> _pickSort() async {
    final picked = await showGlassMenu<CatalogSort>(
      context: context,
      builder: (dialogContext) => SwallowHeldActivate(
        child: GlassMenuDialog(
          title: Text(tr('Sort')),
          maxWidth: 420,
          children: [
            for (final mode in CatalogSort.values)
              TvDialogOption(
                autofocus: mode == _sort,
                onPressed: () => Navigator.of(dialogContext).pop(mode),
                child:
                    GlassMenuChoice(label: _sortLabel(mode), on: mode == _sort),
              ),
          ],
        ),
      ),
    );
    if (!mounted || picked == null || picked == _sort) return;
    _onSortSelected(picked);
  }

  /// The Year menu: All years, then the decades and the years these titles
  /// come from, newest first, each with its count; the one in use has the
  /// check and the focus (one step to the next year).
  Future<void> _pickYear() async {
    if (_loading) return;
    if (widget.isAll) await _ensureYearIndex();
    if (!mounted) return;
    final index = _yearIndex;
    final choices = widget.isAll
        ? catalogYearChoices(index == null
            ? const <int?>[]
            : [for (final y in index.years) y == 0 ? null : y])
        : catalogYearChoices(_years());
    final current = _yearFilter;
    // A kept choice this category no longer has: All years takes the focus.
    final listed = current != null &&
        [...choices.decades, ...choices.years].any((c) => c.filter == current);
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
              autofocus: filter == null ? !listed : filter == current,
              onPressed: () =>
                  Navigator.of(dialogContext).pop((filter: filter)),
              child: GlassMenuChoice(
                  label: label,
                  on: filter == current,
                  detail: count == null ? null : '$count'),
            );
        return SwallowHeldActivate(
          child: GlassMenuDialog(
            title: Text(tr('Year')),
            maxWidth: 420,
            children: [
              option(null, tr('All years')),
              if (choices.decades.isNotEmpty) ...[
                section(tr('Decade')),
                for (final c in choices.decades)
                  option(c.filter, c.filter.label, c.count),
              ],
              if (choices.years.isNotEmpty) ...[
                section(tr('Year')),
                for (final c in choices.years)
                  option(c.filter, c.filter.label, c.count),
              ] else
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(tr('These titles carry nothing to filter by.'),
                      style: const TextStyle(color: Colors.white70)),
                ),
            ],
          ),
        );
      },
    );
    if (!mounted || picked == null || picked.filter == _yearFilter) return;
    _setYearFilter(picked.filter);
  }

  void _setYearFilter(CatalogYearFilter? filter) {
    if (filter == null) {
      _lastYear.remove(_yearKey);
    } else {
      _lastYear[_yearKey] = filter;
    }
    // The grid starts over at its first title, which the spotlight shows.
    if (_gridScroll.hasClients) _gridScroll.jumpTo(0);
    if (widget.isAll) {
      unawaited(_keysFor(filter).then((shown) {
        if (!mounted || _yearFilter != filter) return;
        setState(() {
          _keys = shown;
          _pages.clear();
          _pagesRun++;
        });
        _spotFirst();
      }));
    }
    setState(() => _yearFilter = filter);
    if (!widget.isAll) _spotFirst();
  }

  /// The remote on Back, Sort and Year: Left / Right walk them, Down goes
  /// to the grid's first title, Up stays.
  KeyEventResult _onHeaderKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final header = [_backButtonFocus, _sortNode, _yearNode];
    final i = header.indexOf(node);
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      if (i > 0) header[i - 1].requestFocus();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      if (i >= 0 && i < header.length - 1) header[i + 1].requestFocus();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _focusFirstTitle();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) return KeyEventResult.handled;
    return KeyEventResult.ignored;
  }

  /// The grid's first title, the grid back at the top first (an empty grid
  /// has none: focus stays). A node whose card isn't built yet takes the
  /// focus when the jump builds it (Flutter defers a request on a node
  /// that isn't in the tree).
  void _focusFirstTitle() {
    if (!_gridScroll.hasClients) return;
    if (_gridScroll.offset > 0) _gridScroll.jumpTo(0);
    _gridNode(0).requestFocus();
  }

  /// Kicks off TMDB enrichment for exactly this category's items — see
  /// `TmdbEnrichmentService`'s doc comment for why this is the *only*
  /// place that ever triggers a TMDB lookup at all (never proactively for
  /// a whole catalog, never for a hidden group). Items re-sort
  /// incrementally as each lookup resolves rather than waiting for the
  /// whole category to finish, so the grid visibly settles into place
  /// over a few seconds instead of looking frozen.
  void _startEnrichment() {
    final storage = context.read<StorageService>();
    final db = context.read<CatalogDatabase>();
    final service = TmdbEnrichmentService(storage, db);

    // Throttled separately from the fetching itself — a category like this
    // one can be ~2,900 items, and calling setState (which re-sorts the
    // *entire* list and rebuilds the whole grid) on every single one of
    // those resolutions is what actually broke this: confirmed directly
    // as the cause of "looks frozen, barely anything moved" — not a logic
    // bug, a rebuild-frequency one. The fetching itself stays at full
    // speed (5 concurrent requests throughout); only how often the UI
    // re-sorts/repaints is capped, same "expensive work shouldn't run on
    // every tick" lesson already learned elsewhere in this app (EPG
    // persistence, poster scroll, etc.).
    var lastUiUpdate = DateTime.fromMillisecondsSinceEpoch(0);
    const uiThrottle = Duration(milliseconds: 400);
    void onProgress(int done, int total) {
      if (!mounted) return;
      final isDone = done >= total;
      final now = DateTime.now();
      if (!isDone && now.difference(lastUiUpdate) < uiThrottle) return;
      lastUiUpdate = now;
      setState(() {
        if (isDone) {
          // Done (or nothing needed enrichment at all) — drop the banner
          // rather than leaving it stuck at "100%" forever.
          _enrichDone = null;
          _enrichTotal = null;
        } else {
          _enrichDone = done;
          _enrichTotal = total;
        }
      });
    }

    if (widget.category == 'vod') {
      service.enrichVod(_vodItems, onProgress: onProgress);
    } else {
      service.enrichSeries(_seriesItems, onProgress: onProgress);
    }
  }

  Widget _buildEnrichmentBanner(BuildContext context) {
    final done = _enrichDone!;
    final total = _enrichTotal!;
    return Container(
      width: double.infinity,
      color: Colors.black.withValues(alpha: 0.4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
              tr('Fetching TMDB release dates... {done}/{total}',
                  {'done': done, 'total': total}),
              style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: total == 0 ? null : done / total),
        ],
      ),
    );
  }

  /// Settings > Appearance > Look > Posters: Wide, as on the TV home rows.
  /// A portrait phone too since 2026-12-18 (it kept posters, while the
  /// setting's preview showed wide cards): two a line, see [_posterGrid].
  bool _wide(BuildContext context) => context.watch<AppPreferences>().wideCards;

  /// The manager, rebuilding the grid only when the favourites change (its
  /// stars): watching it re-sorted and rebuilt the grid on every catalog
  /// warm-up notify (frame-cost audit, 2026-11-13).
  PlaylistManager _playlist(BuildContext context) {
    context.select<PlaylistManager, int>((p) => p.favoritesVersion);
    return context.read<PlaylistManager>();
  }

  Widget _buildVodGrid(
      BuildContext context, int count, Channel? Function(int) itemAt) {
    final playlist = _playlist(context);
    final storage = context.read<StorageService>();
    final wide = _wide(context);
    return _posterGrid(
      count,
      itemAt,
      wide: wide,
      (c, node, fit) => PosterCard(
        focusNode: node,
        title: c.name,
        // TMDB's own poster, when enrichment has found one, over the
        // provider's — see `Channel.posterUrl`'s doc comment.
        imageUrl: c.posterUrl ?? c.logoUrl,
        rating: c.rating,
        cardWidth: wide ? PosterCard.wideStyleWidth * fit : PosterCard.width,
        cardPosterHeight: wide
            ? PosterCard.wideStylePosterHeight * fit
            : PosterCard.posterHeight,
        wideStyle: wide,
        backdropUrl: c.anyBackdropUrl,
        artKey: c.id,
        // The movie's get_vod_info brings its backdrop (saved for later).
        loadBackdrop: wide && c.rawId.startsWith('xt_vod_')
            ? () async {
                await playlist.getHeroVodDescription(c);
                return c.anyBackdropUrl;
              }
            : null,
        watched: storage.isFullyWatched(c.id),
        progressFraction: storage.getWatchedFraction(c.id),
        isFavorite: playlist.isChannelFavorited(c.id),
        onToggleFavorite: () => _holdMovie(context, playlist, storage, c),
        onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => MovieDetailScreen(channel: c))),
        onFocusGained: () => _spot.value = _Spot.vod(c),
      ),
    );
  }

  Widget _buildSeriesGrid(
      BuildContext context, int count, XtreamSeries? Function(int) itemAt) {
    final playlist = _playlist(context);
    final wide = _wide(context);
    return _posterGrid(
      count,
      itemAt,
      wide: wide,
      (s, node, fit) => PosterCard(
        focusNode: node,
        title: s.name,
        imageUrl: s.posterUrl ?? s.coverUrl,
        rating: s.rating,
        cardWidth: wide ? PosterCard.wideStyleWidth * fit : PosterCard.width,
        cardPosterHeight: wide
            ? PosterCard.wideStylePosterHeight * fit
            : PosterCard.posterHeight,
        wideStyle: wide,
        backdropUrl: s.anyBackdropUrl,
        artKey: s.id,
        loadBackdrop: wide
            ? () async {
                await playlist.getHeroSeriesDescription(s);
                return s.anyBackdropUrl;
              }
            : null,
        isFavorite: playlist.isSeriesFavorited(s.id),
        onToggleFavorite: () => _holdSeries(context, playlist, s),
        onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => SeriesDetailScreen(series: s))),
        onFocusGained: () => _spot.value = _Spot.series(s),
      ),
    );
  }

  /// A new list, never mutating [items] in place — [items] here is the
  /// *live* list `PlaylistManager`/the catalog database hands back, and
  /// sorting it directly would silently reorder that shared data for
  /// every other screen reading the same group.
  List<Channel> _sortedChannels(List<Channel> items) =>
      sortCatalogChannels(items, _sort);

  List<XtreamSeries> _sortedSeries(List<XtreamSeries> items) =>
      sortCatalogSeries(items, _sort);

  // Catalog rows are separate DB objects. Stars read the manager's saved ids,
  // so returning from a detail page also reflects a toggle made there.
  void _toggleFavoriteWithFeedback(
      BuildContext context, PlaylistManager playlist, Channel channel) {
    playlist.toggleFavorite(channel);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(channel.isFavorite
          ? tr('Added to Favorites')
          : tr('Removed from Favorites')),
      duration: const Duration(seconds: 2),
    ));
  }

  /// Hold OK: favourite, or mark watched / unwatched (title_hold_menu).
  Future<void> _holdMovie(BuildContext context, PlaylistManager playlist,
      StorageService storage, Channel movie) async {
    final action = await showTitleHoldMenu(context,
        title: movie.name,
        isFavorite: playlist.isChannelFavorited(movie.id),
        watched: storage.isFullyWatched(movie.id),
        external: ExternalPlayer.instance.canOpen(movie),
        addToGroup: widget.category == 'vod',
        playOnTv: PlayOnTvItems.channel(playlist, movie));
    if (!context.mounted || action == null) return;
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
      _toggleFavoriteWithFeedback(context, playlist, movie);
      return;
    }
    await setMovieWatched(context, movie,
        watched: action == TitleHoldAction.watched);
    if (mounted) setState(() {});
  }

  Future<void> _holdSeries(BuildContext context, PlaylistManager playlist,
      XtreamSeries series) async {
    final action = await showTitleHoldMenu(context,
        title: series.name,
        isFavorite: playlist.isSeriesFavorited(series.id),
        addToGroup: true,
        playOnTv: PlayOnTvItems.show(playlist, series));
    if (!context.mounted || action == null) return;
    if (action == TitleHoldAction.addToGroup) {
      await addTitleToVodGroup(context,
          kind: 'series', id: series.id, name: series.name);
      return;
    }
    if (action == TitleHoldAction.favorite) {
      _toggleSeriesFavoriteWithFeedback(playlist, series);
      return;
    }
    await setSeriesWatched(context, series,
        watched: action == TitleHoldAction.watched);
  }

  void _toggleSeriesFavoriteWithFeedback(
      PlaylistManager playlist, XtreamSeries series) {
    playlist.toggleSeriesFavorite(series);
    setState(() {});
  }

  /// Same shape as `TvHomeScreen._posterGrid` — a plain rectangular grid
  /// (not a row-per-category layout), which default D-pad traversal
  /// handles reliably on its own; the unbounded-search failure mode this
  /// app has repeatedly hit elsewhere is specifically about *many rows of
  /// differing length*, not a single regular grid like this one. Except
  /// at a row's ends: [_rowWrap].
  Widget _posterGrid<T extends Object>(int count, T? Function(int) itemAt,
      Widget Function(T, FocusNode, double fit) posterBuilder,
      {bool wide = false}) {
    if (count == 0) {
      final empty = widget.isAll
          ? _allKeys.isEmpty
          : (widget.category == 'vod' ? _vodItems : _seriesItems).isEmpty;
      return Center(
          child: Text(empty
              ? tr('No items in this group.')
              : tr('No titles match these filters.')));
    }
    const padding = 24.0, spacing = 8.0;
    // Poster look: the card's own padding is [PosterCard.gap] (was 12),
    // and the rows sit that much more (or less) apart too.
    final rowSpacing = (spacing + PosterCard.extraGap).clamp(2.0, 40.0);
    final maxExtent =
        (wide ? PosterCard.wideStyleWidth : PosterCard.width) + PosterCard.gap;
    final mainExtent =
        (wide ? PosterCard.wideStyleHeight : PosterCard.height) + 10;
    _rowExtent = mainExtent + rowSpacing;
    final phoneWide = wide && _phoneGrid(context);
    return LayoutBuilder(builder: (context, box) {
      if (phoneWide) {
        // A phone: wide cards fill their cells at their own shape, two a
        // line upright (or more when they are small).
        final fitted = PosterLook.phoneWideGrid(
            width: box.maxWidth - 2 * padding,
            cardWidth: PosterCard.wideStyleWidth,
            gap: PosterCard.gap,
            spacing: spacing);
        final columns = fitted.columns;
        final lineExtent = PosterCard.wideStyleHeight * fitted.fit + 10;
        _rowExtent = lineExtent + rowSpacing;
        return GridView.builder(
          controller: _gridScroll,
          padding: const EdgeInsets.fromLTRB(padding, 4, padding, padding),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: lineExtent,
            crossAxisSpacing: spacing,
            mainAxisSpacing: rowSpacing,
          ),
          itemCount: count,
          itemBuilder: (context, i) =>
              _gridCell(i, columns, count, itemAt, posterBuilder, fitted.fit),
        );
      }
      // SliverGridDelegateWithMaxCrossAxisExtent's own column count.
      final columns = ((box.maxWidth - 2 * padding) / (maxExtent + spacing))
          .ceil()
          .clamp(1, 1000);
      return GridView.builder(
        controller: _gridScroll,
        padding: const EdgeInsets.fromLTRB(padding, 4, padding, padding),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: maxExtent,
          mainAxisExtent: mainExtent,
          crossAxisSpacing: spacing,
          mainAxisSpacing: rowSpacing,
        ),
        itemCount: count,
        itemBuilder: (context, i) =>
            _gridCell(i, columns, count, itemAt, posterBuilder, 1),
      );
    });
  }

  /// A phone (Wide cards fit their cells there, [_posterGrid]); never a TV
  /// box or a computer.
  static bool _phoneGrid(BuildContext context) =>
      PosterLook.phoneWideGridScreen(MediaQuery.sizeOf(context),
          handheld: !DeviceTypeService.television && !isDesktopTarget);

  /// Grid cell [i]: its title's card at [fit] of the wide size (1 = as is).
  Widget _gridCell<T extends Object>(
      int i,
      int columns,
      int count,
      T? Function(int) itemAt,
      Widget Function(T, FocusNode, double fit) posterBuilder,
      double fit) {
    final item = itemAt(i);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => _rowWrap(event, i, columns, count),
      // All: a title whose page is loading holds its place (and the
      // remote's focus) until it comes.
      child: item == null
          ? Focus(
              focusNode: _gridNode(i),
              child: const _LoadingCard(),
            )
          : posterBuilder(item, _gridNode(i), fit),
    );
  }

  /// Right on a row's last title goes on to the next row's first, Left on
  /// a row's first back to the previous row's last (owner, 2026-11-17:
  /// Right from the end of a row went up to Sort at the top right). Right
  /// on the very last title stays put. Up from the top row goes to Sort
  /// (Media Hub's Expand collection does the same), Right from there to
  /// Year.
  KeyEventResult _rowWrap(KeyEvent event, int i, int columns, int count) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp && i < columns) {
      _sortNode.requestFocus();
      return KeyEventResult.handled;
    }
    final lastInRow = i % columns == columns - 1 || i == count - 1;
    if (key == LogicalKeyboardKey.arrowRight && lastInRow) {
      if (i + 1 < count) _focusTitle(i + 1, down: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft && i % columns == 0 && i > 0) {
      _focusTitle(i - 1, down: false);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _focusTitle(int index, {required bool down}) {
    void show(FocusNode node) {
      node.requestFocus();
      Scrollable.ensureVisible(node.context!,
          alignmentPolicy: down
              ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
              : ScrollPositionAlignmentPolicy.keepVisibleAtStart);
    }

    final node = _gridNodes[index];
    if (node != null && node.context != null) {
      show(node);
      return;
    }
    // Its row isn't built yet (just past the edge): bring it in first.
    final position = _gridScroll.position;
    _gridScroll.jumpTo((position.pixels + (down ? _rowExtent : -_rowExtent))
        .clamp(position.minScrollExtent, position.maxScrollExtent));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final built = _gridNodes[index];
      if (mounted && built != null && built.context != null) show(built);
    });
  }

  /// The focused title with its year and rating, one line.
  Widget _spotLine(BuildContext context, _Spot? spot) {
    if (spot == null) return const SizedBox.shrink();
    final meta = [
      if (spot.year != null) '${spot.year}',
      if (spot.rating != null) '★ ${spot.rating}',
    ];
    return Row(children: [
      Flexible(
        child: Text(spot.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                shadows: GlassBlur.shadows(
                    [const Shadow(color: Colors.black, blurRadius: 8)]))),
      ),
      if (meta.isNotEmpty) ...[
        const SizedBox(width: 14),
        Text(meta.join('   ·   '),
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary)),
      ],
    ]);
  }
}

/// What the spotlight shows for one title. Its year is the one the Year
/// menu goes by: the name's, the provider's, then TMDB's.
class _Spot {
  const _Spot(this.title, this.backdrop, this.year, this.rating);

  factory _Spot.vod(Channel c) => _Spot(
      cleanDisplayTitle(c.name),
      c.anyBackdropUrl,
      searchTitleYear(c.name) ?? c.knownYear,
      _ratingOf(c.rating));
  factory _Spot.series(XtreamSeries s) => _Spot(
      cleanDisplayTitle(s.name),
      s.anyBackdropUrl,
      searchTitleYear(s.name) ?? s.knownYear,
      _ratingOf(s.rating));

  final String title;
  final String? backdrop;
  final int? year;
  final String? rating;

  static String? _ratingOf(String? raw) {
    final v = double.tryParse(raw ?? '');
    if (v == null || v <= 0) return null;
    return v.toStringAsFixed(1);
  }
}

/// All's place for a title whose page is still loading: the card's shape,
/// dimmed, a ring while the remote is on it.
class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    final focused = Focus.of(context).hasFocus;
    return Padding(
      padding: const EdgeInsets.all(6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(8),
          border: focused
              ? Border.all(
                  color: Theme.of(context).colorScheme.primary, width: 2)
              : null,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// [GroupCatalogScreen.all]'s Year choice (an isolate's job): the keys
/// whose year (from the row-id-ascending index) a decade or year keeps.
@visibleForTesting
Int32List keepAllCatalogYear(
    ({
      Int32List keys,
      ({Int32List keys, Uint16List years}) index,
      int value,
      bool decade,
    }) input) {
  final index = input.index;
  int? yearOf(int key) {
    var lo = 0, hi = index.keys.length - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final k = index.keys[mid];
      if (k == key) return index.years[mid];
      if (k < key) {
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return null;
  }

  final out = <int>[];
  for (final k in input.keys) {
    final y = yearOf(k);
    if (y == null || y == 0) continue;
    if (input.decade ? y - y % 10 == input.value : y == input.value) {
      out.add(k);
    }
  }
  return Int32List.fromList(out);
}
