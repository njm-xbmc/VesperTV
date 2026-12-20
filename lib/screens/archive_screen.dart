import 'dart:math' as math;
import '../utils/poster_look.dart';
import 'dart:async';
import '../models/archive_library.dart';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'
    show ItemExtentBuilder, ScrollCacheExtent, SliverLayoutDimensions;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/archive_models.dart';
import '../models/hub_collection.dart';
import '../services/perf_diagnostics.dart';
import '../services/archive_ready_watch.dart';
import '../services/archive_service.dart';
import '../services/archive_stream_session.dart';
import '../services/hub_digital_releases.dart';
import '../utils/image_urls.dart';
import '../utils/app_store.dart';
import '../utils/route_observer.dart';
import '../widgets/detail_header.dart';
import '../widgets/card_trailer.dart';
import '../widgets/hd_network_image.dart';
import '../widgets/archive_row_settings.dart';
import '../widgets/collection_tile.dart';
import '../widgets/desktop_row_scroller.dart';
import '../widgets/trimmed_logo.dart';
import '../widgets/hub_spotlight.dart';
import '../widgets/hold_to_activate.dart';
import '../widgets/live_resume_hint.dart';
import '../widgets/phone_pill_bar.dart';
import '../widgets/poster_card.dart';
import '../widgets/roll_down_menu.dart';
import '../widgets/row_side_clip.dart';
import '../widgets/wide_card_art.dart';
import '../widgets/tv_text_field_gate.dart';
import '../services/app_preferences.dart';
import '../services/storage_service.dart';
import '../services/viewer_profile_service.dart';
import 'archive_live_tv_screen.dart';
import 'archive_watch_list_screen.dart';
import 'archive_catalog_screen.dart';
import 'archive_detail_screen.dart';
import 'archive_playback.dart';
import 'hub_folder_screen.dart';
import 'settings/archive_sources_screen.dart';
import 'settings/media_server_screen.dart';
import '../utils/desktop_platform.dart';
import '../widgets/glass_menu.dart';
import '../widgets/tv_dialog_option.dart';
import '../widgets/hub_row_label.dart';
import '../utils/hub_title_order.dart';
import '../utils/refined_finish.dart';

/// The Archive tab: classic, public-domain films and series from the
/// user's own sources (Settings > Archive sources, any server speaking the
/// Stremio catalog/stream schema). Same shape as Movies/TV Shows — a rail
/// on the left (Movies / TV Shows, then each catalog as a jump target), a
/// hero with the focused title's backdrop and description, and one
/// [PosterCard] row per catalog. Its own page (like Sports Trak), not a
/// column of TvHomeScreen: nothing here belongs to a playlist.
///
/// D-pad: explicit dispatch inside the rows (Up/Down = neighbour row at
/// its remembered card, Left on the first card = rail), per CLAUDE.md's
/// rule that default traversal is unreliable across differently shaped
/// rows. Both rows and cards are lazy: navigation scrolls an off-screen row
/// into the viewport before requesting its card's focus. Moving
/// along a row jumps its own scroll controller to the card first (a card
/// the list hasn't built can't take focus), and nearing the end of a row
/// loads its next page. Search and Genre sit in a floating bar at the top
/// centre (phone tab bar look), for the category picked in the rail — each
/// of Movies / TV Shows keeps its own search and genre; Up from the first
/// row reaches it. Search puts the results first.
class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key, this.initialQuery});

  /// Vesper's "open Carrie in Media Hub": searched on opening.
  final String? initialQuery;

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen>
    with WidgetsBindingObserver, RouteAware {
  ArchiveType _type = ArchiveType.movie;

  /// What's New's spotlight (HubSpotlight) at the top of Movies / TV Shows:
  /// its titles per type, asked once a page.
  final _spotItems = <ArchiveType, List<ArchiveMeta>>{};
  /// The day each type's slides were asked for ([HubDigitalReleases.dayOf]).
  final _spotAsked = <ArchiveType, String>{};
  final _spotScope = FocusScopeNode(debugLabel: 'hub-spotlight');
  final _spotPlay = FocusNode(debugLabel: 'hub-spotlight-play');

  /// The spotlight fills the top while the remote is above the rows (rail,
  /// bar or the spotlight itself); a card in the rows brings the usual hero
  /// back, Up from the first row the spotlight.
  final _spotUp = ValueNotifier<bool>(true);
  final _railScope = FocusScopeNode(debugLabel: 'archive-rail');
  final _contentScope = FocusScopeNode(debugLabel: 'archive-content');
  final _firstRailNode = FocusNode(debugLabel: 'archive-rail-first');
  final _emptyActionNode = FocusNode(debugLabel: 'archive-empty-action');
  final _barScope = FocusScopeNode(debugLabel: 'archive-bar');
  final _railSearchNode = FocusNode(debugLabel: 'archive-rail-search');
  final _railShowsNode = FocusNode(debugLabel: 'archive-rail-shows');
  final _railLiveNode = FocusNode(debugLabel: 'archive-rail-live');
  final _railWatchListNode = FocusNode(debugLabel: 'archive-rail-watch-list');
  final _railRefreshNode = FocusNode(debugLabel: 'archive-rail-refresh');
  final _railSourcesNode = FocusNode(debugLabel: 'archive-rail-sources');
  final _railServerNode = FocusNode(debugLabel: 'archive-rail-server');
  final _barClearNode = FocusNode(debugLabel: 'archive-bar-clear');
  final _barGenreNode = FocusNode(debugLabel: 'archive-bar-genre');
  final _barNewestNode = FocusNode(debugLabel: 'archive-bar-newest');
  final _barCatalogsNode = FocusNode(debugLabel: 'archive-bar-catalogs');
  final _barSourceNode = FocusNode(debugLabel: 'archive-search-source');
  final _barManageNode = FocusNode(debugLabel: 'archive-bar-manage');
  final _barBackNode = FocusNode(debugLabel: 'archive-bar-back');

  /// The floating bar's row jumps ("Popular", "New"...), by row key.
  final Map<String, FocusNode> _barRowNodes = {};
  final _scroll = ScrollController();

  /// Card focus nodes by row key, created on demand.
  final Map<String, Map<int, FocusNode>> _nodes = {};

  /// Last focused card index per row, so Up/Down lands where you were.
  final Map<String, int> _lastIndex = {};

  /// Continue watching / Recently watched folded away with the eye beside
  /// their title (owner, 2026-11-11, like the groups' playlists), per
  /// viewer. A hidden row is just its title line: the eye and how many
  /// titles it holds.
  late final Set<String> _hiddenRows =
      context.read<StorageService?>()?.getHubHiddenRows() ?? <String>{};
  final Map<String, FocusNode> _eyeNodes = {};

  FocusNode _eyeNode(String key) => _eyeNodes.putIfAbsent(
      key, () => FocusNode(debugLabel: 'archive-row-eye'));

  static bool _hasEye(ArchiveRow row) =>
      row.continuations != null || row.isHistory;

  bool _rowHidden(ArchiveRow row) =>
      _hasEye(row) && _hiddenRows.contains(row.key);

  Future<void> _toggleRowHidden(ArchiveRow row) async {
    debugPrint('HubEye: toggle ${row.catalog.id} '
        '${_hiddenRows.contains(row.key) ? 'show' : 'hide'} '
        '+${_RowEyeState.sinceDown()}');
    setState(() {
      if (!_hiddenRows.remove(row.key)) _hiddenRows.add(row.key);
      _lastIndex[row.key] = 0;
    });
    await context.read<StorageService?>()?.setHubHiddenRows(_hiddenRows);
  }

  /// The tab's rows: the service's, with the collections' tile rows after
  /// search and Continue watching (Nuvio's home), and the catalogs those
  /// tiles open left out of the list with their switch on (less clutter).
  List<ArchiveRow> _rowsOf(ArchiveService service, [ArchiveType? type]) {
    final rows = service.rows(type ?? _type);
    final tiles = service.collectionRows(type ?? _type);
    if (tiles.isEmpty) return rows;
    final hide = service.collectionsHideRows
        ? service.collectionRowKeys()
        : const <String>{};
    var at = rows.indexWhere((r) => !r.isSearch && r.continuations == null);
    if (at < 0) at = rows.length;
    return [
      ...rows.take(at),
      ...tiles,
      for (final row in rows.skip(at))
        if (!hide.contains(row.key)) row,
    ];
  }

  /// The focused tile (the hero names its collection instead of a year).
  HubFolder? _focusedFolder;

  /// Opens a collection tile's page.
  Future<void> _openFolder(ArchiveRow row, int i) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => HubFolderScreen(
            folder: row.folders[i], collection: row.collection?.label)));
    _refreshHistoryProgress();
  }

  /// Hold OK on a tile: Expand catalog (every title of the tile's catalogs
  /// in one grid), turn its collection off (it leaves the tab; Settings
  /// > Media Hub sources > Collections turns it back on), or Home.
  Future<void> _tileMenu(ArchiveRow row, int i) async {
    final collection = row.collection;
    if (collection == null) return;
    final service = context.read<ArchiveService>();
    final choice = await showGlassMenu<String>(
      context: context,
      builder: (dialogContext) => SwallowHeldActivate(
        child: GlassMenuDialog(
          title: Text(collection.label),
          children: [
            TvDialogOption(
              autofocus: true,
              onPressed: () => Navigator.of(dialogContext).pop('expand'),
              child: Text(tr('Expand collection')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop('off'),
              child: Text(tr('Turn off this collection')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop('home'),
              child: Text(collection.onHome
                  ? tr('Remove from Home')
                  : tr('Show on Home')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(tr('Cancel')),
            ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'expand') {
      if (i >= row.folders.length) return;
      await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ArchiveCatalogScreen.folder(
              folder: row.folders[i], collection: collection.label)));
      _refreshHistoryProgress();
      return;
    }
    if (choice == 'home') {
      await service.setCollectionOnHome(collection.id, !collection.onHome);
      return;
    }
    final r = _focusedRow;
    await service.setCollectionEnabled(collection.id, false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr(
            '{name} is off. Settings > Media Hub sources > Collections turns it back on.',
            {'name': collection.label}))));
    // The row is gone: the remote lands on the row that took its place.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final rows = _rowsOf(context.read<ArchiveService>());
      if (rows.isNotEmpty) _focusRow(rows, r.clamp(0, rows.length - 1));
    });
  }

  /// Where tile [i] of a tile row starts (tiles can differ in width).
  static double _tileStart(ArchiveRow row, int i) {
    var x = 0.0;
    for (var k = 0; k < i && k < row.folders.length; k++) {
      x += CollectionTile.slotOf(row.folders[k].shape);
    }
    return x;
  }

  final Map<String, (List<HubFolder>, ItemExtentBuilder)> _tileExtents = {};

  /// One extent builder per tile row (see [_extentBuilder]).
  ItemExtentBuilder _tileExtentBuilder(ArchiveRow row) {
    final cached = _tileExtents[row.key];
    if (cached != null && identical(cached.$1, row.folders)) return cached.$2;
    final folders = row.folders;
    double? builder(int i, SliverLayoutDimensions _) =>
        i < folders.length ? CollectionTile.slotOf(folders[i].shape) : null;
    _tileExtents[row.key] = (folders, builder);
    return builder;
  }

  /// Up from a row with an eye lands on its eye first.
  void _focusEye(List<ArchiveRow> rows, int r) {
    final row = rows[r];
    setState(() => _focusedRow = r);
    final ctx = _rowKey(row.key).currentContext;
    if (ctx != null) Scrollable.ensureVisible(ctx, alignment: 0.05);
    _focusWhenBuilt(_eyeNode(row.key));
  }

  final Map<String, GlobalKey> _rowKeys = {};
  final Map<String, ScrollController> _rowScrolls = {};

  Timer? _progressRefresh;
  Timer? _widePreviewTimer;
  (String, int, String)? _expandedCard;

  /// The focused card's backdrop + logo, loaded during the rest so the card
  /// widens with its picture already drawn ([WideCardArt]).
  WideCardArt? _wideArt;
  Timer? _wideArtTimer;

  /// One per row: bumped when that row's wide card changes, so only the
  /// row redraws. A screen setState per widen / shrink cost ~450 ms on the
  /// Homatics, twice per step once cards widen at 0.5 s (card trailers).
  final Map<String, ValueNotifier<int>> _wideTicks = {};
  ValueNotifier<int> _wideTickOf(String rowKey) =>
      _wideTicks.putIfAbsent(rowKey, () => ValueNotifier(0));

  /// The backdrop the wide card shows; null = none loads, the whole poster
  /// stands in.
  String? _expandedArt;

  /// The focused card that has no backdrop: it stays a poster until its
  /// trailer plays, which its hidden video does.
  (String, int, String)? _videoHost;

  void _setVideoHost((String, int, String)? card) {
    final before = _videoHost;
    if (before == card) return;
    _videoHost = card;
    if (before != null) _wideTicks[before.$1]?.value++;
    if (card != null) _wideTickOf(card.$1).value++;
  }

  void _setExpanded((String, int, String) card, String? art) {
    final before = _expandedCard;
    _expandedCard = card;
    _expandedArt = art;
    if (before != null && before.$1 != card.$1) {
      _wideTicks[before.$1]?.value++;
    }
    _wideTickOf(card.$1).value++;
  }

  /// Settings > Playback > Trailers on Media Hub cards (owner,
  /// 2026-11-26, after ARVIO): the focused title's trailer, looked up while
  /// the remote rests on the card ([_armCardTrailer]) and played in it once
  /// it is wide.
  final _cardTrailer = CardTrailerSlot();
  bool get _cardTrailersOn => CardTrailer.enabledIn(context);
  PageRoute<void>? _previewRoute;
  bool _previewForeground = true;
  bool _previewRouteVisible = true;
  String? _focusedRowKey;
  int _focusedRow = 0;

  /// Bumped on every remote step between cards: the hero, the backdrop and
  /// the row titles listen to it. A setState per step rebuilt the whole
  /// screen (every row): 380 ms per Up/Down on the Homatics (2026-11-13).
  final _focusTick = ValueNotifier<int>(0);
  void _focusChanged() => _focusTick.value++;
  ArchiveMeta? _focused;
  String? _focusedLabel;

  /// The focused title is a Jellyfin/Emby/Plex item: its rating is the
  /// server's community rating, not IMDb's.
  bool _focusedFromServer = false;

  /// Computers: the poster the mouse rests on shows in the hero and the
  /// backdrop after [_hoverDwell] (owner, 2026-11-19: a small delay, so
  /// sweeping across a row doesn't swap backdrops on every poster). Off the
  /// posters, the hero goes back to the selected (focused) title.
  static const _hoverDwell = Duration(milliseconds: 350);
  Timer? _hoverTimer;
  ({
    ArchiveMeta meta,
    HubFolder? folder,
    String? label,
    bool fromServer
  })? _selectedHero;

  /// A click picked this card (row key, index): it goes wide at once
  /// instead of after the remote's 2 s rest.
  (String, int)? _clickedCard;

  /// Runs for a moment after each key in the rows: the row moving under a
  /// resting pointer sends hovers the mouse never made.
  Timer? _rowKeyQuiet;

  void _showInHero(ArchiveMeta meta,
      {HubFolder? folder, String? label, bool fromServer = false}) {
    if (identical(_focused, meta) && identical(_focusedFolder, folder)) {
      return;
    }
    _focused = meta;
    _focusedFolder = folder;
    _focusedLabel = label;
    _focusedFromServer = fromServer;
    _focusChanged();
  }

  void _onCardHover(ArchiveRow row, int i, ArchiveMeta meta, bool hovering) {
    _hoverTimer?.cancel();
    if (!hovering) {
      _hoverTimer = Timer(_hoverDwell, () {
        final selected = _selectedHero;
        if (!mounted || selected == null) return;
        _showInHero(selected.meta,
            folder: selected.folder,
            label: selected.label,
            fromServer: selected.fromServer);
      });
      return;
    }
    if (_rowKeyQuiet?.isActive ?? false) return;
    final label = row.labelAt(i);
    final fromServer = row.sourceAt(i).server != null;
    _hoverTimer = Timer(_hoverDwell, () {
      if (mounted) _showInHero(meta, label: label, fromServer: fromServer);
    });
  }

  /// Computers: drag with the mouse + arrows at both ends.
  Widget _mouseRow(ArchiveRow row, Widget list, {double arrowTop = 0}) {
    if (!isDesktopTarget) return list;
    return DesktopRowScroller(
      controller: _rowScroll(row.key),
      arrowTop: arrowTop,
      arrowHeight: PosterCard.posterHeight,
      onNearEnd: row.collection != null
          ? null
          : () => context.read<ArchiveService>().loadMore(row),
      child: list,
    );
  }

  /// Computers: a wide card left of card [i] in [row] went back to a
  /// poster, which slid the cards after it left by the difference (out
  /// from under the pointer). Scroll back by as much so they stay put.
  void _keepPlaceAfterCollapse(ArchiveRow row, int i, int? wideBefore) {
    if (!isDesktopTarget || wideBefore == null || wideBefore >= i) return;
    final c = _rowScrolls[row.key];
    if (c == null || !c.hasClients || c.positions.length != 1) return;
    final to = c.offset - (_wideExtent - _cardExtent);
    c.jumpTo(to < 0 ? 0 : to);
  }

  late final VoidCallback _releaseResumeHint;

  /// Media Hub pages open right now (one can open over another: Vesper,
  /// Sports Trak). Leaving the last one ends its searches.
  static int _openPages = 0;
  late final ArchiveService _hub;

  @override
  void initState() {
    super.initState();
    _openPages++;
    _hub = context.read<ArchiveService>();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _previewForeground =
        lifecycle == null || lifecycle == AppLifecycleState.resumed;
    _releaseResumeHint = LiveResumeHint.hideWhileMounted();
    // PopScope's canPop reads _contentScope.hasFocus at build time; moving
    // focus rows -> rail doesn't rebuild by itself, which left Back stuck
    // sending focus to the rail forever. Rebuild whenever that flips.
    _contentScope.addListener(_onContentFocus);
    _barScope.addListener(_onContentFocus);
    _railScope.addListener(_onRailFocus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ArchiveService>().open();
      _firstRailNode.requestFocus();
      final query = widget.initialQuery?.trim() ?? '';
      if (query.isNotEmpty) unawaited(_searchFor(query));
    });
  }

  /// [initialQuery]: movies first, TV shows when no movie matches; focus on
  /// the first result like the rail's Search.
  Future<void> _searchFor(String query) async {
    final service = context.read<ArchiveService>();
    for (final type in ArchiveType.values) {
      if (!mounted) return;
      if (!service.canSearch(type)) continue;
      _setType(type);
      setState(() => _focusedRow = 0);
      if (_scroll.hasClients) _scroll.jumpTo(0);
      await service.search(type, query);
      if (!mounted || _type != type) return;
      final rows = _rowsOf(service, type);
      if (rows.isNotEmpty &&
          rows.first.isSearch &&
          rows.first.items.isNotEmpty) {
        _lastIndex[rows.first.key] = 0;
        _rowScrolls[rows.first.key]?.jumpTo(0);
        _focusRow(rows, 0);
        return;
      }
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr('No results for "{query}"', {'query': query}))));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<void> && route != _previewRoute) {
      appRouteObserver.unsubscribe(this);
      _previewRoute = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didPushNext() {
    _previewRouteVisible = false;
    _suspendWidePreview();
  }

  @override
  void didPopNext() {
    _previewRouteVisible = true;
    _resumeWidePreview();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _previewForeground = state == AppLifecycleState.resumed;
    if (_previewForeground) {
      _resumeWidePreview();
    } else {
      _suspendWidePreview();
    }
  }

  bool _contentHadFocus = false;

  /// The rail is open (icons + labels, over the rows) only while it has
  /// focus; elsewhere it is a slim strip of icons (owner, 2026-11-01: the
  /// open pill took too much of the screen).
  bool _railOpen = true;

  /// Icon + both paddings + the label gap: an entry fits even while the
  /// rail starts to open (labels appear at once, the width animates).
  static const double _railSlim = 80;
  // 190 (was 240): short entry names, the rail takes less of the screen
  // (owner photo, 2026-11-19).
  static const double _railWide = 190;

  /// Search's pull-out and dialog take the focus: the rail stays open
  /// behind them instead of closing under the menu.
  bool _railPinned = false;

  void _onRailFocus() {
    final open = _railScope.hasFocus || _railPinned;
    if (open == _railOpen || !mounted) return;
    setState(() => _railOpen = open);
  }

  bool get _narrow => MediaQuery.sizeOf(context).width < 700;

  /// Rows or the floating bar focused: Back goes to the rail first.
  bool get _awayFromRail => _contentScope.hasFocus || _barScope.hasFocus;

  void _onContentFocus() {
    final collapsed = !_contentScope.hasFocus && _clearWidePreview();
    final has = _awayFromRail;
    if ((has == _contentHadFocus && !collapsed) || !mounted) return;
    _contentHadFocus = has;
    setState(() {});
  }

  @override
  void dispose() {
    // Back out of the Media Hub = the search ends (owner, 2026-11-24: it
    // was still there the next time). A title page or the player over the
    // Media Hub keeps it.
    if (--_openPages == 0) {
      for (final type in ArchiveType.values) {
        _hub.clearSearch(type);
      }
    }
    _focusTick.dispose();
    _spotUp.dispose();
    _spotScope.dispose();
    _spotPlay.dispose();
    WidgetsBinding.instance.removeObserver(this);
    appRouteObserver.unsubscribe(this);
    _widePreviewTimer?.cancel();
    _wideArtTimer?.cancel();
    _wideArt?.release();
    _cardTrailer.dispose();
    for (final tick in _wideTicks.values) {
      tick.dispose();
    }
    _hoverTimer?.cancel();
    _rowKeyQuiet?.cancel();
    _contentScope.removeListener(_onContentFocus);
    _barScope.removeListener(_onContentFocus);
    _railScope.removeListener(_onRailFocus);
    _releaseResumeHint();
    _progressRefresh?.cancel();
    _barScope.dispose();
    _railSearchNode.dispose();
    _railShowsNode.dispose();
    _railLiveNode.dispose();
    _railWatchListNode.dispose();
    _railRefreshNode.dispose();
    _railSourcesNode.dispose();
    _railServerNode.dispose();
    _barClearNode.dispose();
    _barGenreNode.dispose();
    _barNewestNode.dispose();
    _barCatalogsNode.dispose();
    _barBackNode.dispose();
    _barManageNode.dispose();
    _barSourceNode.dispose();
    for (final n in _barRowNodes.values) {
      n.dispose();
    }
    for (final n in _eyeNodes.values) {
      n.dispose();
    }
    _railScope.dispose();
    _contentScope.dispose();
    _firstRailNode.dispose();
    _emptyActionNode.dispose();
    _scroll.dispose();
    for (final c in _rowScrolls.values) {
      c.dispose();
    }
    for (final list in _nodes.values) {
      for (final n in list.values) {
        n.dispose();
      }
    }
    super.dispose();
  }

  FocusNode _node(String rowKey, int i) {
    // Jumping into a large catalog must not allocate nodes for every earlier item.
    return _nodes
        .putIfAbsent(rowKey, () => {})
        .putIfAbsent(i, () => FocusNode(debugLabel: 'archive-card'));
  }

  double get _rowHeaderHeight =>
      MediaQuery.textScalerOf(context).scale(15) * 1.3 + 20;
  double get _rowExtent => _rowHeaderHeight + _cardRowHeight;

  /// Room between a row's title and its cards for the focused card's zoom
  /// (its frame and glow draw past the row: [RowSideClip]); without it the
  /// zoomed poster covered the bottom of the title's letters.
  static const _zoomRoom = 6.0;
  /// Follows the poster look (size, titles, spacing: [PosterCard.height],
  /// [PosterCard.extraGap]).
  static double get _cardRowHeight =>
      PosterCard.height +
      (16 + PosterCard.extraGap).clamp(8.0, 40.0) +
      _zoomRoom;

  /// A hidden row is only its title line (owner, 2026-11-11: less clutter).
  double _extentOf(ArchiveRow row) =>
      _rowHidden(row) ? _rowHeaderHeight + 6 : _rowExtent;

  GlobalKey _rowKey(String key) => _rowKeys.putIfAbsent(key, GlobalKey.new);

  /// The phone slideshow's list item (the rows' list finds it by key).
  static const _phoneSpotKey = ValueKey('hub-phone-spotlight');

  ScrollController _rowScroll(String key) =>
      _rowScrolls.putIfAbsent(key, ScrollController.new);

  /// Card slot width in a row: the card, PosterCard's own 6 px padding and
  /// the row's 4 px each side. Was `width + 8` (PosterCard's padding
  /// missed): each Right scrolled 12 px short, so the selector crept off
  /// the right edge after ~15 presses (owner, 2026-10-21).
  /// Poster look: the card's padding is [PosterCard.gap] now (was 12).
  static double get _cardExtent => PosterCard.width + PosterCard.gap + 8;
  static const _rowPadding = 20.0;

  /// The focused card's slot when it is drawn wide (Nuvio style, owner
  /// 2026-11-01): 16:9 backdrop + title logo, same height as a poster.
  static double get _wideExtent =>
      PosterCard.wideCardWidth + PosterCard.gap + 8;

  /// Wide focused cards: TV/desktop widths only (a phone row has no room).
  bool get _wideCards => MediaQuery.sizeOf(context).width >= 700;

  bool get _canPreview =>
      _previewForeground &&
      _previewRouteVisible &&
      _wideCards &&
      ModalRoute.of(context)?.isCurrent != false;

  /// Only the title kept focused for two seconds may occupy a wide slot.
  /// Validate identity again: a refreshed row may reuse the same index/node.
  int? _wideIndex(ArchiveRow row) {
    final expanded = _expandedCard;
    if (row.collection != null ||
        !_canPreview ||
        !_contentScope.hasFocus ||
        expanded == null ||
        expanded.$1 != row.key ||
        row.key != _focusedRowKey) {
      return null;
    }
    final i = expanded.$2;
    if (i >= row.items.length ||
        _lastIndex[row.key] != i ||
        row.items[i].id != expanded.$3 ||
        !(_nodes[row.key]?[i]?.hasFocus ?? false)) {
      return null;
    }
    return i;
  }

  bool _clearWidePreview() {
    _widePreviewTimer?.cancel();
    _widePreviewTimer = null;
    _wideArtTimer?.cancel();
    _wideArtTimer = null;
    _wideArt?.release();
    _wideArt = null;
    final before = _expandedCard;
    _expandedCard = null;
    _expandedArt = null;
    _setVideoHost(null);
    if (before != null) _wideTicks[before.$1]?.value++;
    return before != null;
  }

  void _suspendWidePreview() => _clearWidePreview();

  void _resumeWidePreview() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_canPreview) return;
      final rows = _rowsOf(context.read<ArchiveService>());
      final r = rows.indexWhere((row) => row.key == _focusedRowKey);
      if (r < 0) return;
      final row = rows[r];
      final i = _lastIndex[row.key];
      if (i != null &&
          i < row.items.length &&
          (_nodes[row.key]?[i]?.hasFocus ?? false)) {
        _armWidePreview(row, i);
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  void _armWidePreview(ArchiveRow row, int i) {
    final clicked = _clickedCard;
    _clickedCard = null;
    final wideBefore = _extentBuilders[row.key]?.$1;
    // The step itself no longer rebuilds the screen ([_focusTick]); a card
    // that had gone wide shrinks back with its row alone ([_wideTicks]).
    if (_clearWidePreview() && mounted) {
      _keepPlaceAfterCollapse(row, i, wideBefore);
    }
    final type = _type;
    final id = row.items[i].id;
    final node = _node(row.key, i);
    if (row.collection != null || !_canPreview) {
      _cardTrailer.cancel();
      return;
    }
    final meta = row.items[i];
    // Nothing to widen for: no picture to try and no trailer to make room for.
    if (!HubBackdrops.mayHave(meta) && !_cardTrailersOn) {
      _cardTrailer.cancel();
      return;
    }
    final source = row.sourceAt(i);
    final service = context.read<ArchiveService>();
    WideCardArt load() => WideCardArt.load(context,
        backdrop: meta.backgroundUrl,
        otherBackdrop: () => HubBackdrops.fromMeta(meta,
            () => service.meta(source, meta, registerIdentities: false)),
        logo: meta.logo,
        source: source.name);
    // The card, refreshed, if it may still widen.
    ArchiveRow? still() {
      if (!mounted ||
          !_canPreview ||
          _type != type ||
          _focusedRowKey != row.key ||
          _lastIndex[row.key] != i ||
          !node.hasFocus) {
        return null;
      }
      final rows = _rowsOf(context.read<ArchiveService>(), type);
      final r = rows.indexWhere((item) => item.key == row.key);
      if (r < 0 || i >= rows[r].items.length || rows[r].items[i].id != id) {
        return null;
      }
      return rows[r];
    }

    void widen(String? art) {
      final fresh = still();
      if (fresh == null) return;
      _setExpanded((row.key, i, id), art);
      _revealFocusedAfterLayout(fresh, i);
    }

    // The trailer starts (after [CardTrailerSlot.widenAfter] at rest, or
    // later once found): the card widens then, with its backdrop when that
    // is in; without one it stays a poster until the trailer really plays.
    _armCardTrailer(row, i, onPlaying: () {
      if (_expandedCard == null && _videoHost?.$3 == id) widen(null);
    }, onStart: () {
      if (_expandedCard != null || still() == null) return;
      final art = _wideArt;
      if (art != null && art.result == true) {
        widen(art.url);
      } else {
        _setVideoHost((row.key, i, id));
      }
    });
    // Computers: a click opens the card wide at once (owner, 2026-11-19);
    // the keyboard keeps the remote's 2 s rest.
    final known = HubBackdrops.pick(meta);
    if (clicked != null &&
        clicked.$1 == row.key &&
        clicked.$2 == i &&
        known != null) {
      _setExpanded((row.key, i, id), known);
      _revealFocusedAfterLayout(row, i);
      return;
    }
    // The wide card's pictures load during the rest (none for a card the
    // remote only passes over).
    _wideArtTimer = Timer(WideCardArt.warmAfter, () {
      _wideArtTimer = null;
      if (!mounted || !node.hasFocus || _lastIndex[row.key] != i) return;
      _wideArt = load();
    });

    // The 2 s rest, card trailers on or off (a trailer ready earlier widens
    // the card at its start, above: never before
    // [CardTrailerSlot.widenAfter]; 0.5 s made every card on a D-pad pace
    // widen and shrink). Only once its backdrop is in (LOG-Y7F953: an empty
    // box first on a Fire Stick); one that can't load keeps the poster,
    // unless the card's trailer needs the room.
    _widePreviewTimer = Timer(wideRest, () {
      _widePreviewTimer = null;
      if (_expandedCard != null || still() == null) return;
      _wideArtTimer?.cancel();
      _wideArtTimer = null;
      final art = _wideArt ??= load();
      void answer(bool ok) {
        if (ok) {
          widen(art.url);
        } else if (_cardTrailersOn && still() != null) {
          _setVideoHost((row.key, i, id));
        }
      }

      final loaded = art.result;
      if (loaded != null) {
        answer(loaded);
        return;
      }
      art.ready.then((ok) {
        if (identical(_wideArt, art)) answer(ok);
      });
    });
  }

  /// Looks the focused card's trailer up after a short rest (fast scrolling
  /// asks nothing), so the file is ready when the card widens; the player
  /// starts after 1 s on the card ([CardTrailerSlot]).
  void _armCardTrailer(ArchiveRow row, int i,
      {VoidCallback? onPlaying, VoidCallback? onStart}) {
    if (!_cardTrailersOn) {
      _cardTrailer.stop();
      return;
    }
    final meta = row.items[i];
    final source = row.sourceAt(i);
    final node = _node(row.key, i);
    _cardTrailer.arm(
        place: row.key,
        id: meta.id,
        stillHere: () =>
            mounted &&
            node.hasFocus &&
            _lastIndex[row.key] == i &&
            _focusedRowKey == row.key,
        find: () => CardTrailer.findIn(context, meta, source),
        onPlaying: onPlaying,
        onStart: onStart);
  }

  /// How long a card rests before it widens for its backdrop.
  static const wideRest = Duration(seconds: 2);

  void _revealFocusedAfterLayout(ArchiveRow row, int i) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (_nodes[row.key]?[i]?.hasFocus ?? false)) {
        _revealCard(row, i);
      }
    });
  }

  /// One extent builder per row, replaced only when that row's wide card
  /// changes: the varied-extent list sums every slot to lay out, so a new
  /// closure on each rebuild would re-measure every visible row.
  final Map<String, (int?, ItemExtentBuilder)> _extentBuilders = {};

  ItemExtentBuilder _extentBuilder(String key, int? wideAt) {
    final cached = _extentBuilders[key];
    if (cached != null && cached.$1 == wideAt) return cached.$2;
    double? builder(int i, SliverLayoutDimensions _) =>
        i == wideAt ? _wideExtent : _cardExtent;
    _extentBuilders[key] = (wideAt, builder);
    return builder;
  }

  /// Reveal before focusing so lazy cards exist; reconcile after layout
  /// when a previously expanded card collapses or a row reaches its end.
  void _focusCard(ArchiveRow row, int i) {
    _spotUp.value = false;
    final wideBefore = _extentBuilders[row.key]?.$1;
    if (!(_nodes[row.key]?[i]?.hasFocus ?? false) && _clearWidePreview()) {
      _keepPlaceAfterCollapse(row, i, wideBefore);
    }
    _revealCard(row, i);
    _focusWhenBuilt(_node(row.key, i));
    _revealFocusedAfterLayout(row, i);
  }

  void _revealCard(ArchiveRow row, int i) {
    final c = _rowScrolls[row.key];
    if (c != null && c.hasClients && i < row.items.length) {
      final pos = c.position;
      final tiles = row.collection != null;
      final slot =
          tiles ? CollectionTile.slotOf(row.folders[i].shape) : _cardExtent;
      final start =
          _rowPadding + (tiles ? _tileStart(row, i) : i * _cardExtent);
      if (isDesktopTarget) {
        // Computers: only bring the card fully into view. The mouse picks
        // what it can see; moving the pick to the left edge (the TV's way,
        // below) felt weird there (owner, 2026-11-19).
        final width = !tiles && _wideIndex(row) == i ? _wideExtent : slot;
        double? to;
        if (start < pos.pixels + _rowPadding) {
          to = start - _rowPadding;
        } else if (start + width >
            pos.pixels + pos.viewportDimension - _rowPadding) {
          to = start + width - pos.viewportDimension + _rowPadding;
        }
        if (to != null) c.jumpTo(to.clamp(0.0, pos.maxScrollExtent));
      } else if (_wideCards) {
        // Move the row from the selector's position, showing the upcoming
        // titles immediately. At the actual end, retain the natural clamp.
        c.jumpTo((start - _rowPadding).clamp(0.0, pos.maxScrollExtent));
      } else {
        // Narrow/touch rows retain their existing minimal-reveal behavior.
        double? to;
        if (start - slot < pos.pixels) {
          to = start - slot;
        } else if (start + slot * 2 > pos.pixels + pos.viewportDimension) {
          to = start + slot * 2 - pos.viewportDimension;
        }
        if (to != null) c.jumpTo(to.clamp(0.0, pos.maxScrollExtent));
      }
    }
  }

  void _focusWhenBuilt(FocusNode node, [int framesLeft = 4]) {
    if (node.context != null) {
      node.requestFocus();
    } else if (framesLeft > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusWhenBuilt(node, framesLeft - 1);
      });
      WidgetsBinding.instance.scheduleFrame();
    }
  }

  /// Provider rows ("Popular", "New", "Featured") are translated; a
  /// source's own catalog names are shown as sent. With a genre picked the
  /// rows say so: "Popular · Horror".
  String _rowTitle(ArchiveService service, ArchiveRow row) {
    if (row.isSearch) {
      // Several search rows: name the source(s) each one comes from.
      return '${tr('Results for "{query}"', {'query': row.searchQuery})}'
          ' · ${row.labelAt(0)}';
    }
    if (row.customTitle != null) return row.customTitle!;
    if (row.continuations != null) return tr(row.title);
    if (row.isHistory) return tr('Recently watched');
    if (row.isFavorites) return tr('Favourites');
    final title = row.source.streamOnly || row.source.tracker != null
        ? tr(row.title)
        : row.title;
    final genre = service.genre(_type);
    return genre == null ? title : '$title · ${_genreName(genre)}';
  }

  /// A genre's display name. Genres are ids sent to the source, so they're
  /// translated under `genre.` keys ("History" alone is watch history);
  /// one the dictionaries don't know (a source's own) is shown as sent.
  static String _genreName(String genre) {
    if (genre == ArchiveService.otherGenre) return tr('Other');
    final key = 'genre.$genre';
    final s = tr(key);
    return s == key ? genre : s;
  }

  /// Genre filter, in the floating bar's style: "All genres" then every
  /// genre the rows can be narrowed to, as a grid of pills (equal cells, so
  /// the D-pad moves predictably). Rows that can't be narrowed (the
  /// provider's "New") hide while a genre is picked.
  Future<void> _pickGenre(ArchiveService service) async {
    final type = _type;
    final current = service.genre(type);
    final genres = ['', ...service.genres(type)]; // '' = All genres
    final narrow = MediaQuery.sizeOf(context).width < 700;
    final picked = await showDialog<String>(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => _FloatingPanel(
        title: type == ArchiveType.movie
            ? tr('Movie genres')
            : tr('TV show genres'),
        width: narrow ? 360 : 660,
        child: Flexible(
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: narrow ? 2 : 3,
              mainAxisExtent: 50,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: genres.length,
            itemBuilder: (_, i) {
              final g = genres[i];
              final selected = g == (current ?? '');
              return _BarButton(
                autofocus: selected,
                expand: true,
                icon: i == 0
                    ? Icons.apps
                    : selected
                        ? Icons.check
                        : Icons.category_outlined,
                label: i == 0 ? tr('All genres') : _genreName(g),
                active: selected,
                onTap: () => Navigator.of(ctx).pop(g),
              );
            },
          ),
        ),
      ),
    );
    if (picked == null || !mounted || type != _type) return;
    await _applyGenre(service, picked.isEmpty ? null : picked);
  }

  /// Shows [genre]'s rows (null = all) from the top.
  Future<void> _applyGenre(ArchiveService service, String? genre) async {
    final type = _type;
    setState(() {
      _clearWidePreview();
      _focusedRow = 0;
      _focusedRowKey = null;
      _focused = null;
      _focusedLabel = null;
      _selectedHero = null;
      _hoverTimer?.cancel();
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    await service.setGenre(type, genre);
  }

  /// Search for the current category: a field plus that category's recent
  /// searches as one-press pills (the first focused when there are any, so
  /// the keyboard doesn't open by itself).
  Future<void> _openSearch(ArchiveService service) async {
    final type = _type;
    final query = await showDialog<String>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => _SearchPanel(
        title: type == ArchiveType.movie
            ? tr('Search movies')
            : tr('Search TV shows'),
        initial: service.searchQuery(type) ?? '',
        recent: service.recentSearches(type),
        onForgetRecent: () => service.forgetRecentSearches(type),
      ),
    );
    if (query == null || query.trim().isEmpty || !mounted) return;
    setState(() => _focusedRow = 0);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    await service.search(type, query);
    if (!mounted || type != _type) return;
    if (!_railSearchNode.hasFocus ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final rows = _rowsOf(service, type);
    if (rows.isNotEmpty && rows.first.isSearch) {
      _lastIndex[rows.first.key] = 0;
      _rowScrolls[rows.first.key]?.jumpTo(0);
      _focusRow(rows, 0);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text(tr('No results for "{query}"', {'query': query.trim()}))));
    }
  }

  /// Search on a wide screen lives in the left rail: it pulls a small menu
  /// out to its right (Movies / TV Shows), then opens that category's search.
  /// A category no source can search isn't offered.
  Future<void> _pickSearchType(ArchiveService service) async {
    final types = [
      for (final t in ArchiveType.values)
        if (service.canSearch(t)) t,
    ];
    if (types.isEmpty) return;
    _railPinned = true;
    try {
      await _searchFromRail(service, types);
    } finally {
      _railPinned = false;
      _onRailFocus();
    }
  }

  Future<void> _searchFromRail(
      ArchiveService service, List<ArchiveType> types) async {
    final anchor = rollDownAnchorOf(_railSearchNode.context);
    final type = types.length == 1
        ? types.first
        : await showRollDownMenu<ArchiveType>(
            context,
            // Beside the button, not under it (the menu sits 8 px below its
            // anchor's bottom).
            anchor: anchor == null
                ? null
                : Rect.fromLTWH(anchor.right + 6, anchor.top - 8, 1, 0),
            centered: false,
            width: 220,
            title: tr('Search'),
            items: [
              for (final t in types)
                RollDownMenuItem(
                    value: t,
                    icon: t == ArchiveType.movie
                        ? Icons.movie
                        : Icons.video_library,
                    label:
                        t == ArchiveType.movie ? tr('Movies') : tr('TV Shows'),
                    selected: t == _type),
            ],
          );
    if (!mounted) return;
    _railSearchNode.requestFocus();
    if (type == null) return;
    _setType(type);
    await _openSearch(service);
  }

  Future<void> _chooseSearchSource(ArchiveService service) async {
    final picked = await showDialog<String>(
        context: context,
        builder: (ctx) => AnimatedBuilder(
            animation: service,
            builder: (_, child) =>
                SimpleDialog(title: Text(tr('Search sources')), children: [
                  GlassFocusFrame(
                      child: SimpleDialogOption(
                          onPressed: () => Navigator.pop(ctx, ''),
                          child: Text(tr('All sources')))),
                  for (final entry in service.searchStates(_type).entries)
                    GlassFocusFrame(
                        child: SimpleDialogOption(
                            onPressed: () => Navigator.pop(ctx, entry.key),
                            child: Text(
                                '${service.searchSourceNames(_type)[entry.key] ?? ''} · ${switch (entry.value) {
                              ArchiveSourceStatus.loading => tr('Loading'),
                              ArchiveSourceStatus.ready => tr('Results'),
                              ArchiveSourceStatus.empty => tr('No results'),
                              ArchiveSourceStatus.failed => tr('Unavailable'),
                            }}')))
                ])));
    if (!mounted || picked == null) return;
    service.selectSearchSource(_type, picked.isEmpty ? null : picked);
    _focusBarNode(_barSourceNode);
  }

  void _clearSearch(ArchiveService service) {
    setState(() => _focusedRow = 0);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    service.clearSearch(_type);
  }

  void _setType(ArchiveType type) {
    if (type == _type) return;
    setState(() {
      _clearWidePreview();
      _type = type;
      _spotUp.value = true;
      _focusedRow = 0;
      _focusedRowKey = null;
      _focused = null;
      _focusedLabel = null;
      _selectedHero = null;
      _hoverTimer?.cancel();
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// What's New's spotlight shows at the top of [_type]: Movies / TV Shows on
  /// a TV / computer / tablet in the hero's place ([_phoneSpotlightOn]: a
  /// phone's own place), no search, genre or Newest filter on, and the titles
  /// loaded.
  bool _spotlightOn(ArchiveService service) =>
      !_phoneLayout &&
      // Under 520 px high the page builds no hero and no slideshow (a phone
      // on its side, a short computer window): the keys aimed at a slideshow
      // that wasn't there and Down / Up / Right did nothing.
      MediaQuery.sizeOf(context).height >= 520 &&
      _spotlightAllowed(service);

  /// A phone (owner, 2026-12-01: no slideshow on his phone, so no trailer
  /// button): the slideshow is the first thing in the rows' list and
  /// scrolls away with them.
  bool _phoneSpotlightOn(ArchiveService service) =>
      _phoneLayout && _spotlightAllowed(service);

  bool _spotlightAllowed(ArchiveService service) =>
      _slideshowOn &&
      service.whatsNewSource != null &&
      service.searchQuery(_type) == null &&
      service.genre(_type) == null &&
      !service.newest(_type) &&
      (_spotItems[_type]?.isNotEmpty ?? false);

  /// Settings > Appearance > Movies & TV Shows > What's New slideshow.
  bool get _slideshowOn => context.read<AppPreferences?>()?.hubWhatsNew ?? true;

  /// A phone's slideshow: about four fifths of the width high.
  double get _phoneSpotHeight =>
      ((MediaQuery.sizeOf(context).width - 24) * 0.8).clamp(240.0, 340.0);

  /// Its list item: the slide + [_buildSpotlight]'s padding.
  double get _phoneSpotExtent => _phoneSpotHeight + 20;

  void _loadSpotlight(ArchiveService service) {
    final type = _type;
    final today = HubDigitalReleases.dayOf();
    if (_spotAsked[type] == today ||
        service.whatsNewSource == null ||
        !_slideshowOn) {
      return;
    }
    _spotAsked[type] = today;
    service.whatsNewSlides(type).then((items) {
      if (mounted && items.isNotEmpty) {
        setState(() => _spotItems[type] = items);
      }
    });
  }

  void _focusSpotlight() {
    _spotUp.value = true;
    _spotPlay.requestFocus();
  }

  /// Down from the bar / Right from the rail: the spotlight when it is up,
  /// else the rows as before.
  void _enterContent(ArchiveService service, List<ArchiveRow> rows) {
    if (_spotUp.value && _spotlightOn(service)) {
      _focusSpotlight();
    } else if (rows.isNotEmpty) {
      _focusRow(rows, _focusedRow);
    } else if (_emptyActionNode.context != null) {
      _emptyActionNode.requestFocus();
    }
  }

  /// Focuses row [r]'s remembered card and scrolls the row into view.
  void _focusRow(List<ArchiveRow> rows, int r) {
    if (rows.isEmpty) return;
    r = r.clamp(0, rows.length - 1);
    final row = rows[r];
    final i = (_lastIndex[row.key] ?? 0).clamp(0, row.items.length - 1);
    final ctx = _rowKey(row.key).currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, alignment: 0.05);
    } else if (_scroll.hasClients) {
      // Lazy rows have no context yet. Materialize the destination first,
      // including long jumps from the catalog buttons in the floating bar.
      var offset = _phoneSpotlightOn(context.read<ArchiveService>())
          ? _phoneSpotExtent
          : 0.0;
      for (var k = 0; k < r; k++) {
        offset += _extentOf(rows[k]);
      }
      _scroll.jumpTo(offset.clamp(0.0, _scroll.position.maxScrollExtent));
    }
    // A hidden row has only its eye to land on.
    if (_rowHidden(row)) {
      _focusWhenBuilt(_eyeNode(row.key));
      WidgetsBinding.instance.scheduleFrame();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusCard(row, i);
    });
    // Right from a settled rail can leave layout unchanged. A post-frame
    // callback alone does not arrange a frame to hand focus to the card.
    WidgetsBinding.instance.scheduleFrame();
  }

  KeyEventResult _onContentKey(
      List<ArchiveRow> rows, FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (rows.isEmpty) return KeyEventResult.ignored;
    if (_spotScope.hasFocus) {
      // Left on Play (one slide, or the first) = the rail; the rest is the
      // spotlight's own (slides, Up / Down) or the usual traversal.
      if (event.logicalKey == LogicalKeyboardKey.arrowLeft &&
          _spotPlay.hasFocus) {
        _railScope.requestFocus();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    _rowKeyQuiet?.cancel();
    _rowKeyQuiet = Timer(const Duration(milliseconds: 600), () {});
    _hoverTimer?.cancel();
    final row = rows[_focusedRow.clamp(0, rows.length - 1)];
    final hidden = _rowHidden(row);
    final onEye = _eyeNodes[row.key]?.hasFocus ?? false;
    final i = hidden ? 0 : _lastIndex[row.key] ?? 0;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      if (onEye && !hidden) {
        _focusRow(rows, _focusedRow);
      } else if (_focusedRow < rows.length - 1) {
        _focusRow(rows, _focusedRow + 1);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      if (!onEye && _hasEye(row)) {
        _focusEye(rows, _focusedRow);
      } else if (_focusedRow > 0) {
        _focusRow(rows, _focusedRow - 1);
      } else if (_spotlightOn(context.read<ArchiveService>())) {
        _focusSpotlight();
      } else {
        _focusBar();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      if (!onEye && !hidden && i < row.items.length - 1) {
        _focusCard(row, i + 1);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      if (i > 0 && !onEye) {
        _focusCard(row, i - 1);
      } else {
        _railScope.requestFocus();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Shows open the regular series page (episode cards, Play SxEy);
  /// movies the Archive movie page.
  void _refreshHistoryProgress() {
    if (!mounted) return;
    setState(() {});
    _progressRefresh?.cancel();
    _progressRefresh = Timer(const Duration(milliseconds: 600), () {
      if (mounted) setState(() {});
    });
  }

  Future<void> _openContinuation(ArchiveContinueItem item) async {
    await openArchiveContinuation(context, item);
    _refreshHistoryProgress();
  }

  Future<void> _open(ArchiveSource source, ArchiveMeta meta) async {
    if (meta.type == ArchiveType.series) {
      await openArchiveSeries(context, source, meta);
    } else {
      await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ArchiveDetailScreen(source: source, preview: meta)));
    }
    _refreshHistoryProgress();
  }

  /// A kids profile opens the sources (or adds a server) with the PIN:
  /// they decide what it can watch, like Settings.
  Future<void> _openSources() => _openWithPin(const ArchiveSourcesScreen());

  /// Sign in to a Jellyfin/Emby server; its libraries become rows.
  Future<void> _connectMediaServer() => _openWithPin(const MediaServerScreen());

  Future<void> _openWithPin(Widget page) async {
    final viewers = context.read<ViewerProfileService?>();
    if (viewers != null && !await viewers.requireUnlock(context)) return;
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    PerfDiagnostics.hubBuilds++;
    // Poster look (size, corners, spacing, titles): PosterCard's sizes
    // follow it; rebuild when it changes.
    context.select<AppPreferences?, PosterLook?>((p) => p?.posterLook);
    final service = context.watch<ArchiveService>();
    // The What's New slideshow switch: the page follows it at once.
    context.select<AppPreferences?, bool>((p) => p?.hubWhatsNew ?? true);
    // Frosted tab bar (phones): the rows run on under the see-through pill.
    final frostedOn =
        context.select<AppPreferences?, bool>((p) => FrostedTabBar.on(p));
    final frostedPill = _phoneLayout && frostedOn;
    final rows = _rowsOf(service);
    final keptRow = rows.indexWhere((row) => row.key == _focusedRowKey);
    if (keptRow >= 0 && _contentScope.hasFocus) _focusedRow = keptRow;
    final narrow = MediaQuery.sizeOf(context).width < 700;
    final scheme = Theme.of(context).colorScheme;
    _loadSpotlight(service);
    final spotOn = _spotlightOn(service);

    return PopScope(
      // Back from the rows (or the bar) goes to the rail first, then leaves.
      canPop: !_awayFromRail,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_awayFromRail) {
          _railScope.requestFocus();
        } else {
          // canPop was stale (built while the rows had focus): leave anyway.
          Navigator.of(context).pop();
        }
      },
      // Windows has no remote Back: Esc does what Back does (rows -> rail ->
      // leave), plus a clickable arrow in the rail (user report: no way
      // back to the main UI). Same as SportsScreenFrame / SportsBackButton.
      child: CallbackShortcuts(
        bindings: {
          if (isDesktop)
            const SingleActivator(LogicalKeyboardKey.escape): () =>
                Navigator.of(context).maybePop(),
        },
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              Positioned.fill(
                child: ListenableBuilder(
                  listenable: Listenable.merge(
                      [_focusTick, _spotUp, HubBackdrops.changes]),
                  builder: (context, _) {
                    // The spotlight draws its own picture in its frame.
                    if (spotOn && _spotUp.value) {
                      return const SizedBox.shrink();
                    }
                    final focused = _focused;
                    final backdrop = focused == null
                        ? null
                        : HubBackdrops.pick(focused) ?? focused.posterUrl;
                    if (backdrop == null) return const SizedBox.shrink();
                    return Stack(children: [
                      Positioned(
                        top: 0,
                        right: 0,
                        bottom: 0,
                        // Nuvio-style: the backdrop runs behind the posters all
                        // the way down (it stopped in a hard edge above the first
                        // row, owner 2026-11-02), darkened lower down so the rows
                        // stay readable.
                        left:
                            narrow ? 0 : MediaQuery.sizeOf(context).width * 0.2,
                        child: Stack(fit: StackFit.expand, children: [
                          DetailBackdrop(
                              url: backdrop,
                              fadeLeft: true,
                              onFailed: HubBackdrops.failed),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Color(0x99000000),
                                  Color(0xE6000000),
                                ],
                                stops: [0.35, 0.65, 1.0],
                              ),
                            ),
                          ),
                        ]),
                      ),
                    ]);
                  },
                ),
              ),
              SafeArea(
                // Frosted tab bar: the rows reach the screen's bottom edge
                // behind the pill; the pill keeps its own safe area.
                bottom: !frostedPill,
                child: narrow
                    ? Column(
                        children: _phoneLayout
                            ? [
                                _buildPhoneTop(service),
                                Expanded(
                                  child: PhonePillLayout(
                                    frosted: frostedPill,
                                    pill: _buildPhonePill(service, rows,
                                        frosted: frostedPill),
                                    body: _buildContent(service, rows, scheme),
                                  ),
                                ),
                              ]
                            : [
                                _buildTopBar(service),
                                _buildFloatingBar(service, rows),
                                Expanded(
                                    child:
                                        _buildContent(service, rows, scheme)),
                              ])
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Open, the rail pushes the hero and rows aside
                          // (owner, +553: never over the posters); closed,
                          // they get the room back.
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            width: _railOpen ? _railWide : _railSlim,
                            child: ClipRect(child: _buildRail(service, rows)),
                          ),
                          Expanded(
                            child: Column(children: [
                              _buildFloatingBar(service, rows),
                              Expanded(
                                  child: _buildContent(service, rows, scheme)),
                            ]),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _focusRailNode(FocusNode node) {
    node.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = node.context;
      if (!mounted || !node.hasFocus || ctx == null) return;
      Scrollable.ensureVisible(ctx,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
      Scrollable.ensureVisible(ctx,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart);
    });
  }

  Widget _buildRail(ArchiveService service, List<ArchiveRow> rows) {
    final hasSearch = ArchiveType.values.any(service.canSearch);
    final nodes = [
      if (hasSearch) _railSearchNode,
      _firstRailNode,
      _railShowsNode,
      if (service.hasLiveTv) _railLiveNode,
      _railWatchListNode,
      _railRefreshNode,
      _railSourcesNode,
      _railServerNode,
    ];
    void move(int delta) {
      final current = nodes.indexWhere((node) => node.hasFocus);
      final from = current < 0 ? nodes.indexOf(_firstRailNode) : current;
      _focusRailNode(nodes[(from + delta).clamp(0, nodes.length - 1)]);
    }

    return FocusScope(
      node: _railScope,
      // The old key-handler Focus was itself a directional target: Down
      // past the final entry could land on its invisible full-rail box.
      // CallbackShortcuts cannot take focus; arrows visit concrete entries.
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowUp): () => move(-1),
          const SingleActivator(LogicalKeyboardKey.arrowDown): () => move(1),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () {},
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              _enterContent(service, rows),
        },
        // The same floating glass pill as the top bar (owner, 2026-11-01),
        // stood up: Search (pulls out Movies / TV Shows), the two
        // categories, then Refresh and the sources. Closed: icons only.
        child: ListView(
          padding: const EdgeInsets.fromLTRB(8, 16, 4, 16),
          children: [
            SizedBox(
              height: 48,
              child: Row(children: [
                if (needsBackArrow)
                  ExcludeFocus(
                    child: IconButton(
                      tooltip: tr('Back'),
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                if (_railOpen)
                  Expanded(
                      child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(tr('Media Hub'),
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        softWrap: false,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700)),
                  )),
              ]),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: _glassPill(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (hasSearch) ...[
                    _railButton(
                      node: _railSearchNode,
                      icon: Icons.search,
                      label:
                          service.searching ? tr('Searching…') : tr('Search'),
                      active: ArchiveType.values
                          .any((t) => service.searchQuery(t) != null),
                      onTap: () => _pickSearchType(service),
                    ),
                    _railDivider(),
                  ],
                  _railButton(
                    node: _firstRailNode,
                    icon: Icons.movie,
                    label: tr('Movies'),
                    active: _type == ArchiveType.movie,
                    onTap: () => _setType(ArchiveType.movie),
                  ),
                  _railButton(
                    node: _railShowsNode,
                    icon: Icons.video_library,
                    label: tr('TV Shows'),
                    active: _type == ArchiveType.series,
                    onTap: () => _setType(ArchiveType.series),
                  ),
                  // TV add-ons' channels (ArchiveSource.isLiveTv).
                  if (service.hasLiveTv)
                    _railButton(
                      node: _railLiveNode,
                      icon: Icons.live_tv,
                      label: tr('Live TV'),
                      onTap: _openLiveTv,
                    ),
                  // Movies + TV Shows rows of this viewer's Media Hub
                  // titles on the watch list.
                  _railButton(
                    node: _railWatchListNode,
                    icon: Icons.bookmark_rounded,
                    label: tr('Watch list'),
                    onTap: _openWatchList,
                  ),
                  _railDivider(),
                  _railButton(
                    node: _railRefreshNode,
                    icon: Icons.refresh,
                    label: service.refreshing ? tr('Updating…') : tr('Refresh'),
                    onTap: () => service.refresh(force: true, manifests: true),
                  ),
                  _railButton(
                    node: _railSourcesNode,
                    icon: Icons.extension_outlined,
                    label: tr('Sources'),
                    onTap: _openSources,
                  ),
                  _railButton(
                    node: _railServerNode,
                    icon: Icons.dns_outlined,
                    label: tr('Servers'),
                    onTap: _connectMediaServer,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A rail entry: icon + label while the rail is open, the icon alone
  /// (label as tooltip, for the mouse) while it is closed.
  Widget _railButton({
    FocusNode? node,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = false,
  }) =>
      _BarButton(
        focusNode: node,
        icon: icon,
        label: _railOpen ? label : null,
        tooltip: _railOpen ? null : label,
        expand: true,
        alignStart: _railOpen,
        dense: true,
        active: active,
        onTap: onTap,
      );

  /// The floating bar's look: dark glass, hairline border, soft shadow.
  static BoxDecoration _glassPill(double radius) => BoxDecoration(
        gradient: LinearGradient(colors: [
          Colors.white.withValues(alpha: 0.10),
          Colors.white.withValues(alpha: 0.04),
        ]),
        color: Colors.black,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white24),
        boxShadow: GlassBlur.shadows(const [
          BoxShadow(color: Colors.black54, blurRadius: 12),
        ]),
      );

  Widget _railDivider() => Container(
        height: 1,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        color: Colors.white24,
      );

  void _openLiveTv() => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => const ArchiveLiveTvScreen()));

  void _openWatchList() => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => const ArchiveWatchListScreen()));

  Future<void> _openTypeMenu() async {
    final picked = await showRollDownMenu<ArchiveType>(
      context,
      anchor: rollDownAnchorOf(_firstRailNode.context),
      title: tr('Media Hub'),
      centered: false,
      width: 240,
      items: [
        RollDownMenuItem(
            value: ArchiveType.movie,
            icon: Icons.movie,
            label: tr('Movies'),
            selected: _type == ArchiveType.movie),
        RollDownMenuItem(
            value: ArchiveType.series,
            icon: Icons.video_library,
            label: tr('TV Shows'),
            selected: _type == ArchiveType.series),
      ],
    );
    if (picked != null && mounted) _setType(picked);
  }

  /// A phone (touch, narrow): one top row (Back, the title, a small
  /// search, Servers, Refresh) and the TV home's bottom pill (Movies / TV
  /// Shows / Sources / Sort / Discover). Owner, 2026-11-20: the old
  /// dropdown + icons, the search row and the empty hero under them hid
  /// the rows.
  bool get _phoneLayout =>
      _narrow && !(context.read<AppPreferences?>()?.isTelevision ?? false);

  Widget _buildPhoneTop(ArchiveService service) {
    final query = service.searchQuery(_type);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 4, 4),
      // The rail's scope: Back from the rows still has somewhere to go.
      child: FocusScope(
        node: _railScope,
        child: Row(children: [
          IconButton(
            focusNode: _firstRailNode,
            tooltip: tr('Back'),
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Text(tr('Media Hub'),
              maxLines: 1,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(width: 10),
          Expanded(
            child: service.canSearch(_type)
                ? _PhoneSearchPill(
                    label: service.searching
                        ? tr('Searching…')
                        : query ?? tr('Search'),
                    active: query != null,
                    onTap: () => _openSearch(service),
                    onClear: query == null ? null : () => _clearSearch(service),
                  )
                : const SizedBox.shrink(),
          ),
          if (service.hasLiveTv)
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: tr('Live TV'),
              icon: const Icon(Icons.live_tv),
              onPressed: _openLiveTv,
            ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: tr('Connect Jellyfin / Emby'),
            icon: const Icon(Icons.dns_outlined),
            onPressed: _connectMediaServer,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: service.refreshing ? tr('Updating…') : tr('Refresh'),
            icon: service.refreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh),
            onPressed: service.refreshing
                ? null
                : () => service.refresh(force: true, manifests: true),
          ),
        ]),
      ),
    );
  }

  /// Sort = the old Menu (genres, Newest, row jumps, Watch list,
  /// Customize). Discover = More catalogs (an add-on's catalogs kept off
  /// the home rows), only when there are some for this type.
  Widget _buildPhonePill(ArchiveService service, List<ArchiveRow> rows,
          {bool frosted = false}) =>
      PhonePillBar(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
        frosted: frosted,
        items: [
          PhonePillItem(
              icon: Icons.movie,
              label: tr('Movies'),
              selected: _type == ArchiveType.movie,
              onTap: () => _setType(ArchiveType.movie)),
          PhonePillItem(
              icon: Icons.video_library,
              label: tr('TV Shows'),
              selected: _type == ArchiveType.series,
              onTap: () => _setType(ArchiveType.series)),
          PhonePillItem(
              icon: Icons.extension_outlined,
              label: tr('Sources'),
              onTap: _openSources),
          PhonePillItem(
              icon: Icons.sort,
              label: tr('Sort'),
              onTap: () => _openPhoneMenu(service, rows)),
          if (service.browseOnlyCatalogs(_type).isNotEmpty)
            PhonePillItem(
                icon: Icons.explore_outlined,
                label: tr('Discover'),
                onTap: () => _pickMoreCatalog(service)),
        ],
      );

  /// Narrow window (not a phone): the rail's two choices + sources as a row.
  Widget _buildTopBar(ArchiveService service) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: FocusScope(
        node: _railScope,
        child: Row(children: [
          IconButton(
            tooltip: tr('Back'),
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          // One dropdown instead of two chips: on a phone (and with a big
          // font) the second chip was cut off ("TV Sh…", owner 2026-11-02).
          _RailTile(
            focusNode: _firstRailNode,
            icon:
                _type == ArchiveType.movie ? Icons.movie : Icons.video_library,
            label: _type == ArchiveType.movie ? tr('Movies') : tr('TV Shows'),
            selected: true,
            trailing: Icons.arrow_drop_down,
            onTap: _openTypeMenu,
          ),
          const Spacer(),
          if (service.hasLiveTv)
            IconButton(
              tooltip: tr('Live TV'),
              icon: const Icon(Icons.live_tv),
              onPressed: _openLiveTv,
            ),
          IconButton(
            tooltip: tr('Refresh'),
            icon: const Icon(Icons.refresh),
            onPressed: () => service.refresh(force: true, manifests: true),
          ),
          IconButton(
            tooltip: tr('Media Hub sources'),
            icon: const Icon(Icons.extension_outlined),
            onPressed: _openSources,
          ),
          IconButton(
            tooltip: tr('Connect Jellyfin / Emby'),
            icon: const Icon(Icons.dns_outlined),
            onPressed: _connectMediaServer,
          ),
        ]),
      ),
    );
  }

  /// Rows that get a jump button in the floating bar: all but search
  /// results (the lit Search button stands for those).
  List<int> _barRows(List<ArchiveRow> rows) => [
        for (var r = 0; r < rows.length; r++)
          if (!rows[r].isSearch && rows[r].collection == null) r,
      ];

  /// Hold OK (or long-press) on a row's jump button: a small menu rolls
  /// down under it — Expand catalog (the whole row as a poster grid,
  /// [ArchiveCatalogScreen], like the IPTV groups' hold menu) or Go to row.
  Future<void> _showRowMenu(List<ArchiveRow> rows, int r) async {
    final row = rows[r];
    final anchorNode = _barRowNode(row.key);
    final title = _barRowLabel(row);
    final choice = await showRollDownMenu<String>(
      context,
      anchor: rollDownAnchorOf(anchorNode.context),
      title: title,
      items: [
        RollDownMenuItem(
            value: 'expand',
            icon: Icons.grid_view_rounded,
            label: tr('Expand catalog')),
        RollDownMenuItem(
            value: 'row', icon: Icons.south, label: tr('Go to row')),
        RollDownMenuItem(
            value: 'customize', icon: Icons.tune, label: tr('Customize rows')),
        RollDownMenuItem(
            value: 'rename',
            icon: Icons.edit_outlined,
            label: tr('Rename row')),
        if (row.continuations == null) ...[
          RollDownMenuItem(
              value: 'up', icon: Icons.arrow_upward, label: tr('Move up')),
          RollDownMenuItem(
              value: 'down',
              icon: Icons.arrow_downward,
              label: tr('Move down')),
          RollDownMenuItem(
              value: 'pin',
              icon: Icons.push_pin_outlined,
              label: tr('Pin row')),
        ],
        RollDownMenuItem(
            value: 'hide', icon: Icons.visibility_off, label: tr('Hide row')),
        // Any row on Home (owner, 2026-11-30): Trakt's watchlist, What's
        // New, an add-on's catalog...
        if (ArchiveService.canShowOnHome(row))
          context.read<ArchiveService>().rowOnHome(row.key)
              ? RollDownMenuItem(
                  value: 'home',
                  icon: Icons.home,
                  label: tr('Remove from Home'))
              : RollDownMenuItem(
                  value: 'home',
                  icon: Icons.add_to_home_screen_outlined,
                  label: tr('Show on Home')),
      ],
    );
    if (!mounted) return;
    final service = context.read<ArchiveService>();
    if (['customize', 'rename', 'up', 'down', 'pin', 'hide', 'home']
        .contains(choice)) {
      switch (choice) {
        case 'customize':
          await showArchiveRowSettings(context, _type);
        case 'rename':
          await renameArchiveRow(context, row);
        case 'up':
          await service.moveRow(_type, row.key, -1);
        case 'down':
          await service.moveRow(_type, row.key, 1);
        case 'pin':
          await service.setRowFlag(
              row.key, 'pinned', !service.rowPinned(row.key));
        case 'hide':
          await service.setRowFlag(row.key, 'hidden', true);
        case 'home':
          await service.setRowOnHome(row.key, !service.rowOnHome(row.key));
      }
      if (mounted) _focusBarNode(_barManageNode);
      return;
    }
    switch (choice) {
      case 'expand':
        await Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ArchiveCatalogScreen(
                type: row.catalog.type, rowKey: row.key, title: title)));
        // Back lands on the button that opened it, not wherever Flutter's
        // focus restoration guesses (CLAUDE.md §10: explicit beats default).
        if (mounted && anchorNode.context != null) _focusBarNode(anchorNode);
      case 'row':
        _focusRow(rows, r);
      default:
        if (anchorNode.context != null) _focusBarNode(anchorNode);
    }
  }

  FocusNode _barRowNode(String rowKey) => _barRowNodes.putIfAbsent(
      rowKey, () => FocusNode(debugLabel: 'archive-bar-row'));

  /// A row's jump label: its own title, without the " · Genre" suffix
  /// (the Genre button shows that).
  String _barRowLabel(ArchiveRow row) => hubRowLabel(row);

  /// The floating bar's buttons, in order (for explicit Left/Right).
  List<FocusNode> _barNodes(ArchiveService service, List<ArchiveRow> rows) => [
        if (service.genres(_type).isNotEmpty) _barGenreNode,
        if (_showMoreCatalogs(service)) _barCatalogsNode,
        if (_showNewest(service)) _barNewestNode,
        if (_narrow && service.canSearch(_type)) _railSearchNode,
        if (service.searchQuery(_type) != null) ...[
          _barSourceNode,
          _barClearNode
        ],
        if (service.genre(_type) == ArchiveService.otherGenre) _barBackNode,
        for (final r in _barRows(rows)) _barRowNode(rows[r].key),
        _barManageNode,
      ];

  /// More catalogs: only when an add-on keeps catalogs of this type off
  /// the home screen ([ArchiveService.browseOnlyCatalogs]), not while
  /// searching.
  bool _showMoreCatalogs(ArchiveService service) =>
      service.searchQuery(_type) == null &&
      service.browseOnlyCatalogs(_type).isNotEmpty;

  /// The catalogs an add-on keeps off the home screen (AIOMetadata's Home
  /// switch off), one button each; OK opens the whole catalog as a grid,
  /// like Expand catalog (woodbooger, 2026-11-19). The add-on's name is
  /// added when several add-ons have some.
  Future<void> _pickMoreCatalog(ArchiveService service) async {
    final type = _type;
    final list = service.browseOnlyCatalogs(type);
    if (list.isEmpty) return;
    final several = {for (final (s, _) in list) s.key}.length > 1;
    String label((ArchiveSource, ArchiveCatalog) sc) {
      final name = sc.$2.name.isEmpty ? sc.$2.id : sc.$2.name;
      return several ? '$name · ${sc.$1.name}' : name;
    }

    final narrow = MediaQuery.sizeOf(context).width < 700;
    final picked = await showDialog<int>(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => _FloatingPanel(
        title: tr('More catalogs'),
        width: narrow ? 360 : 660,
        child: Flexible(
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: narrow ? 1 : 2,
              mainAxisExtent: 50,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: list.length,
            itemBuilder: (_, i) => _BarButton(
              autofocus: i == 0,
              expand: true,
              icon: Icons.grid_view_rounded,
              label: label(list[i]),
              onTap: () => Navigator.of(ctx).pop(i),
            ),
          ),
        ),
      ),
    );
    if (picked == null || !mounted || type != _type) return;
    final (source, catalog) = list[picked];
    debugPrint('MediaHub: more catalogs -> ${catalog.wire}/${catalog.id}');
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ArchiveCatalogScreen.folder(
            folder: service.browseFolder(source, catalog),
            collection: source.name)));
    if (mounted) _refreshHistoryProgress();
  }

  /// The Newest button: only when a source has a release-year catalog, and
  /// not under Other (custom catalogs have none).
  bool _showNewest(ArchiveService service) =>
      service.genre(_type) != ArchiveService.otherGenre &&
      service.canNewest(_type);

  /// Newest on/off: new releases only (narrowed by the genre, if any).
  Future<void> _toggleNewest(ArchiveService service) async {
    final type = _type;
    setState(() {
      _clearWidePreview();
      _focusedRow = 0;
      _focusedRowKey = null;
      _focused = null;
      _focusedLabel = null;
      _selectedHero = null;
      _hoverTimer?.cancel();
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    await service.setNewest(type, !service.newest(type));
  }

  /// Up into the bar lands on the current row's jump button (else the
  /// first button).
  void _focusBar() {
    final service = context.read<ArchiveService>();
    final rows = _rowsOf(service);
    final nodes = _barNodes(service, rows);
    if (nodes.isEmpty) return;
    final r = _focusedRow;
    final current = r >= 0 && r < rows.length && !rows[r].isSearch
        ? _barRowNodes[rows[r].key]
        : null;
    _focusBarNode(current ?? nodes.first);
  }

  /// The bar scrolls sideways when a source has many catalogs: bring the
  /// newly focused button into view.
  void _focusBarNode(FocusNode node) {
    node.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = node.context;
      if (mounted && ctx != null) {
        Scrollable.ensureVisible(ctx, alignment: 0.5);
      }
    });
  }

  /// The phone pill's Sort: genres, Newest, row jumps, Watch list and
  /// Customize in one list.
  Future<void> _openPhoneMenu(
      ArchiveService service, List<ArchiveRow> rows) async {
    final movies = _type == ArchiveType.movie;
    final genre = service.genre(_type);
    final query = service.searchQuery(_type);
    final items = <(IconData, String, bool, Future<void> Function())>[
      (
        Icons.bookmark_rounded,
        tr('Watch list'),
        false,
        () async => _openWatchList()
      ),
      if (service.genres(_type).isNotEmpty)
        (
          Icons.category_outlined,
          genre == null
              ? (movies ? tr('Movie genres') : tr('TV show genres'))
              : _genreName(genre),
          genre != null,
          () => _pickGenre(service)
        ),
      if (_showNewest(service))
        (
          Icons.new_releases_outlined,
          tr('Newest'),
          service.newest(_type),
          () => _toggleNewest(service)
        ),
      if (genre == ArchiveService.otherGenre)
        (
          Icons.arrow_back,
          tr('Back to main'),
          false,
          () => _applyGenre(service, null)
        ),
      if (query != null)
        (
          Icons.filter_list,
          tr('Sources'),
          false,
          () => _chooseSearchSource(service)
        ),
      for (final r in _barRows(rows))
        (
          rows[r].isHistory
              ? Icons.history
              : rows[r].isFavorites
                  ? Icons.star_outline
                  : Icons.grid_view_rounded,
          _barRowLabel(rows[r]),
          false,
          () async => _focusRow(rows, r)
        ),
      (
        Icons.tune,
        tr('Customize'),
        false,
        () => showArchiveRowSettings(context, _type)
      ),
    ];
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * 0.8),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (var i = 0; i < items.length; i++)
                GlassFocusFrame(
                    child: ListTile(
                  leading: Icon(items[i].$1),
                  title: Text(items[i].$2),
                  trailing: items[i].$3 ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.of(sheet).pop(i),
                )),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) await items[picked].$4();
  }

  /// Genre first, then Newest, search controls and the category's row
  /// jumps (Popular / New / Featured / Recently watched...), centred at
  /// the top in a floating pill. D-pad: Left/Right along it (Left past the
  /// first = rail), Down = the rows. Not on a phone: search is on its top
  /// row and the rest in the pill's Sort list.
  Widget _buildFloatingBar(ArchiveService service, List<ArchiveRow> rows) {
    final nodes = _barNodes(service, rows);
    if (nodes.isEmpty) return const SizedBox.shrink();
    final narrow = MediaQuery.sizeOf(context).width < 700;
    final barRows = _barRows(rows);
    final canSearch = service.canSearch(_type);
    final hasGenres = service.genres(_type).isNotEmpty;
    final other = service.genre(_type) == ArchiveService.otherGenre;
    void move(int delta) {
      final i = nodes.indexWhere((n) => n.hasFocus);
      final to = i + delta;
      if (to >= 0 && to < nodes.length) {
        _focusBarNode(nodes[to]);
      } else if (to < 0 && !narrow) {
        _railScope.requestFocus();
      }
    }

    final query = service.searchQuery(_type);
    final genre = service.genre(_type);
    final movies = _type == ArchiveType.movie;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Center(
        child: FocusScope(
          node: _barScope,
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                  move(-1),
              const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                  move(1),
              const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                  _enterContent(service, rows),
              const SingleActivator(LogicalKeyboardKey.arrowUp): () {},
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: _glassPill(34),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Keep Genre within reach before the scrolling row
                    // jumps, including sources with many catalogs.
                    if (hasGenres)
                      _BarButton(
                        focusNode: _barGenreNode,
                        icon: Icons.category_outlined,
                        label: genre == null
                            ? (movies
                                ? tr('Movie genres')
                                : tr('TV show genres'))
                            : _genreName(genre),
                        active: genre != null,
                        onTap: () => _pickGenre(service),
                      ),
                    if (hasGenres)
                      Container(
                        width: 1,
                        height: 24,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        color: Colors.white24,
                      ),
                    if (_showMoreCatalogs(service)) ...[
                      _BarButton(
                        focusNode: _barCatalogsNode,
                        icon: Icons.grid_view_rounded,
                        label: tr('More catalogs'),
                        onTap: () => _pickMoreCatalog(service),
                      ),
                      Container(
                        width: 1,
                        height: 24,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        color: Colors.white24,
                      ),
                    ],
                    if (_showNewest(service)) ...[
                      _BarButton(
                        focusNode: _barNewestNode,
                        icon: Icons.new_releases_outlined,
                        label: tr('Newest'),
                        active: service.newest(_type),
                        onTap: () => _toggleNewest(service),
                      ),
                      Container(
                        width: 1,
                        height: 24,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        color: Colors.white24,
                      ),
                    ],
                    if (canSearch && _narrow)
                      _BarButton(
                        focusNode: _railSearchNode,
                        icon: Icons.search,
                        label: service.searching
                            ? tr('Searching…')
                            : query ??
                                (movies
                                    ? tr('Search movies')
                                    : tr('Search TV shows')),
                        active: query != null,
                        onTap: () => _openSearch(service),
                      ),
                    if (query != null)
                      _BarButton(
                          focusNode: _barSourceNode,
                          icon: Icons.filter_list,
                          label: service.searching
                              ? tr('Sources · searching…')
                              : tr('Sources'),
                          onTap: () => _chooseSearchSource(service)),
                    if (query != null)
                      _BarButton(
                        focusNode: _barClearNode,
                        icon: Icons.close,
                        // Wide screens: the rail's Search button no longer
                        // shows the query, so this one does.
                        label: _narrow ? null : '"$query"',
                        tooltip: tr('Clear search'),
                        onTap: () {
                          _clearSearch(service);
                          _focusBarNode(_railSearchNode);
                        },
                      ),
                    if ((canSearch || query != null) &&
                        (other || barRows.isNotEmpty || hasGenres))
                      Container(
                        width: 1,
                        height: 24,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        color: Colors.white24,
                      ),
                    // Under Other, keep Back to main ahead of its many
                    // category buttons.
                    if (other) ...[
                      _BarButton(
                        focusNode: _barBackNode,
                        icon: Icons.arrow_back,
                        label: tr('Back to main'),
                        onTap: () async {
                          await _applyGenre(service, null);
                          if (mounted) _focusBar();
                        },
                      ),
                      Container(
                        width: 1,
                        height: 24,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        color: Colors.white24,
                      ),
                    ],
                    for (final r in barRows)
                      _BarButton(
                        focusNode: _barRowNode(rows[r].key),
                        icon: rows[r].isHistory
                            ? Icons.history
                            : rows[r].isFavorites
                                ? Icons.star_outline
                                : Icons.grid_view_rounded,
                        label: _barRowLabel(rows[r]),
                        onTap: () => _focusRow(rows, r),
                        onHold: () => _showRowMenu(rows, r),
                      ),
                    if (barRows.isNotEmpty)
                      Container(
                        width: 1,
                        height: 24,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        color: Colors.white24,
                      ),
                    _BarButton(
                        focusNode: _barManageNode,
                        icon: Icons.tune,
                        label: tr('Customize'),
                        onTap: () async {
                          await showArchiveRowSettings(context, _type);
                          if (mounted) _focusBarNode(_barManageNode);
                        }),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
      ArchiveService service, List<ArchiveRow> rows, ColorScheme scheme) {
    if (service.sources.isEmpty) {
      return _EmptyState(
        text: appStoreBuild
            ? tr(
                'Connect your Jellyfin, Emby or Plex server, or your Trakt / Simkl lists, in Settings > Media Hub sources.')
            : tr(
                'Add a source to browse films and series. Any source that follows the catalog/stream add-on format works.'),
        action: tr('Add a source'),
        onAction: _openSources,
        focusNode: _emptyActionNode,
      );
    }
    if (rows.isEmpty) {
      if (service.refreshing) {
        return const Center(child: CircularProgressIndicator());
      }
      return _EmptyState(
        text: service.hasAny(_type)
            ? (service.lastError != null
                ? tr("Couldn't load the catalog: {error}",
                    {'error': service.lastError})
                : tr('Nothing here yet.'))
            : (_type == ArchiveType.movie
                ? tr('None of your sources has movies.')
                : tr('None of your sources has TV shows.')),
        action: tr('Refresh'),
        onAction: () => service.refresh(force: true, manifests: true),
        focusNode: _emptyActionNode,
        onUp: _focusBar,
      );
    }

    final narrow = MediaQuery.sizeOf(context).width < 700;
    // A phone on its side: wide enough for the TV layout, too short for its
    // hero (rows were pushed to the bottom edge, owner 2026-11-02).
    final short = MediaQuery.sizeOf(context).height < 520;
    // A phone in portrait: a tap opens the title, nothing ever takes focus,
    // so the hero was 150 px of black above the rows (owner, 2026-11-20).
    final phone = _phoneLayout;
    return FocusScope(
      node: _contentScope,
      child: Focus(
        onKeyEvent: (node, e) => _onContentKey(rows, node, e),
        child: LayoutBuilder(builder: (context, box) {
          final heroHeight = _heroHeightFor(box.maxHeight, narrow, short);
          // A hero squeezed by big cards drops its description (and takes
          // the small logo), as on a short screen.
          final slim = short || heroHeight < 140;
          return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero: the focused title, Nuvio style (owner, 2026-11-01):
            // title logo, one info line with the IMDb rating, 4 lines of
            // description. Sized so a TV shows one row plus the next one's
            // top, which tells the user there is more below.
            if (!phone && !short && _spotlightOn(service))
              ValueListenableBuilder<bool>(
                valueListenable: _spotUp,
                builder: (context, up, hero) =>
                    up ? _buildSpotlight(service, narrow: narrow) : hero!,
                child: _buildHero(narrow, slim, heroHeight),
              )
            else if (!phone)
              _buildHero(narrow, slim, heroHeight),
            Expanded(
              child: Builder(builder: (context) {
                // A phone: the slideshow is item 0, above the rows.
                final lead = phone && _phoneSpotlightOn(service) ? 1 : 0;
                return ListView.builder(
                  controller: _scroll,
                  // + a frosted tab bar's height (phones): the last row
                  // scrolls up above the pill.
                  padding:
                      EdgeInsets.only(bottom: 40 + PhonePillInset.of(context)),
                  itemExtentBuilder: (i, _) => i < lead
                      ? _phoneSpotExtent
                      : (i - lead < rows.length
                          ? _extentOf(rows[i - lead])
                          : null),
                  scrollCacheExtent: ScrollCacheExtent.pixels(_rowExtent),
                  itemCount: rows.length + lead,
                  findChildIndexCallback: (key) {
                    if (key == _phoneSpotKey) return lead > 0 ? 0 : null;
                    final index =
                        rows.indexWhere((row) => _rowKeys[row.key] == key);
                    return index < 0 ? null : index + lead;
                  },
                  itemBuilder: (_, i) => i < lead
                      ? KeyedSubtree(
                          key: _phoneSpotKey,
                          child: _buildSpotlight(service,
                              narrow: true, height: _phoneSpotHeight))
                      : _buildRow(service, rows, i - lead, scheme),
                );
              }),
            ),
          ],
        );
        }),
      ),
    );
  }

  /// The hero's height: 200 on a TV (150 narrow, 96 on a short screen),
  /// less when the poster look's cards are big, so a focused row (its title,
  /// the zoom room and the 1.10 zoomed card, placed 5 % down the rows by
  /// [_focusRow]) still shows whole under it. Never under 88 (the slim
  /// hero's logo and info line). Owner, 2026-12-12: 150 % cards on a
  /// 960 x 540 box.
  double _heroHeightFor(double available, bool narrow, bool short) {
    double need(PosterLook look) =>
        (_rowHeaderHeight + _zoomRoom + look.height * 1.06) / 0.95 + 10;
    return math.min(
        heroUsual(narrow, short),
        PosterLook.fitBanner(
            usual: heroUsual(narrow, short),
            available: available,
            need: need(PosterLook.current),
            standardNeed: need(PosterLook.standard),
            min: 88));
  }

  /// The hero's height before the poster look: 200 on a TV, 150 narrow, 96
  /// on a short screen.
  static double heroUsual(bool narrow, bool short) =>
      narrow ? 150.0 : (short ? 96.0 : 200.0);

  /// The focused title (Nuvio style, owner 2026-11-01): logo, one info line
  /// with the IMDb rating, 4 lines of description. Sized so a TV shows one
  /// row plus the next one's top.
  Widget _buildHero(bool narrow, bool short, double height) => SizedBox(
        key: const ValueKey('hub-hero'),
        height: height,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
          child: ValueListenableBuilder<int>(
            valueListenable: _focusTick,
            builder: (context, _, __) {
              final focused = _focused;
              return focused == null
                  ? const SizedBox.shrink()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_focusedFolder?.logoUrl case final logo?)
                          SizedBox(
                            height: narrow || short ? 36 : 64,
                            child: Align(
                              alignment: Alignment.bottomLeft,
                              child: TrimmedLogo(
                                key: ValueKey(logo),
                                url: logo,
                                height: narrow || short ? 36 : 64,
                                maxWidth: 360,
                                tint: TrimmedLogo.brandColor(focused.name),
                                fallback: Text(focused.name,
                                    style: const TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ),
                          )
                        else
                          _HeroTitle(
                              key: ValueKey(focused.id),
                              meta: focused,
                              height: narrow || short ? 36 : 64),
                        const SizedBox(height: 8),
                        if (_focusedFolder case final folder?)
                          Text(
                              '${_focusedLabel ?? ''} · ${tr('{n} catalogs', {
                                    'n': folder.sources.length
                                  })}',
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white))
                        else
                          _HeroInfoLine(
                              meta: focused,
                              sourceLabel: _focusedLabel,
                              imdbRating: !_focusedFromServer),
                        const SizedBox(height: 8),
                        if (focused.description != null && !short)
                          Flexible(
                            child: SizedBox(
                              width: 520,
                              child: Text(focused.description!,
                                  maxLines: narrow ? 2 : 4,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      height: 1.35,
                                      color: Colors.white70)),
                            ),
                          ),
                      ],
                    );
            },
          ),
        ),
      );

  /// What's New's spotlight in the hero's place, taller: Netflix's framed
  /// slideshow (owner's photo, 2026-11-29). Play: a movie plays its best
  /// stream (the picker as on its page), a show opens its page (no episode
  /// to play yet); More info opens the page.
  /// [height]: a phone's ([_phoneSpotHeight]); else from the screen.
  Widget _buildSpotlight(ArchiveService service,
      {required bool narrow, double? height}) {
    final source = service.whatsNewSource!;
    final phone = height != null;
    height ??= (MediaQuery.sizeOf(context).height * 0.46).clamp(210.0, 460.0);
    return Padding(
      padding: EdgeInsets.fromLTRB(narrow ? 12 : 24, 8, narrow ? 12 : 24, 12),
      child: FocusScope(
        node: _spotScope,
        child: HubSpotlight(
          key: ValueKey('spotlight-${_type.wire}'),
          items: _spotItems[_type] ?? const [],
          height: height,
          compact: phone,
          playFocusNode: _spotPlay,
          onUp: _focusBar,
          onDown: () {
            final rows = _rowsOf(service);
            if (rows.isNotEmpty) _focusRow(rows, 0);
          },
          onOpen: (meta) => _open(source, meta),
          onPlay: (meta) => meta.type == ArchiveType.series
              ? _open(source, meta)
              : playArchiveTitle(context, source: source, meta: meta),
          // Play/Pause (a phone: the Trailer button): the slide's trailer
          // (owner, 2026-11-30 / 12-01: Apple too, CardTrailer.findForSlide).
          findTrailer: CardTrailer.canFindForSlides
              ? (meta) => CardTrailer.findForSlide(context, meta, source)
              : null,
          trailerFor: CardTrailer.slideCanHave,
        ),
      ),
    );
  }

  Widget _buildRow(ArchiveService service, List<ArchiveRow> rows, int r,
      ColorScheme scheme) {
    PerfDiagnostics.hubRowBuilds++;
    final row = rows[r];
    return Column(
      key: _rowKey(row.key),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: _rowHeaderHeight,
          child: Padding(
            padding: _hasEye(row)
                ? const EdgeInsets.fromLTRB(24, 6, 24, 2)
                : const EdgeInsets.fromLTRB(24, 14, 24, 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: _hasEye(row) ? 4 : 0),
                    child: ValueListenableBuilder<int>(
                      valueListenable: _focusTick,
                      builder: (context, _, __) => Text(_rowTitle(service, row),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: r == _focusedRow && _contentScope.hasFocus
                                  ? scheme.primary
                                  : Colors.white)),
                    ),
                  ),
                ),
                if (_hasEye(row)) ...[
                  const SizedBox(width: 10),
                  _RowEye(
                    key: ValueKey('archive-eye-${row.key}'),
                    node: _eyeNode(row.key),
                    hidden: _rowHidden(row),
                    onTap: () => _toggleRowHidden(row),
                    onFocus: () {
                      _focusedRow = r;
                      _focusedRowKey = row.key;
                      _focusChanged();
                    },
                  ),
                  if (_rowHidden(row)) ...[
                    const SizedBox(width: 10),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                            key: ValueKey('archive-hidden-${row.key}'),
                            '${tr('{n} titles', {'n': row.items.length})} · '
                            '${context.read<AppPreferences?>()?.isTelevision ?? false ? tr('OK shows them') : tr('Tap to show them')}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.white60)),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
        if (row.collection != null)
          SizedBox(
            height: _cardRowHeight,
            child: _mouseRow(
                row,
                arrowTop: _zoomRoom,
                RowSideClip(
                    child: ListView.builder(
                  controller: _rowScroll(row.key),
                  scrollDirection: Axis.horizontal,
                  // The focused tile grows past the row (its top edge was cut,
                  // owner photo, 2026-11-11): cut at the sides only.
                  clipBehavior: Clip.none,
                  padding: const EdgeInsets.fromLTRB(
                      _rowPadding, _zoomRoom, _rowPadding, 0),
                  itemExtentBuilder: _tileExtentBuilder(row),
                  scrollCacheExtent:
                      ScrollCacheExtent.pixels(_cardExtent * 5),
                  itemCount: row.folders.length,
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: CollectionTile(
                      key: ValueKey('collection-tile-${row.key}-$i'),
                      folder: row.folders[i],
                      focusNode: _node(row.key, i),
                      // A phone has no focus: every tile on screen plays.
                      animate:
                          !(context.read<AppPreferences?>()?.isTelevision ??
                                  false) &&
                              _narrow,
                      onTap: () => _openFolder(row, i),
                      onHold: () => _tileMenu(row, i),
                      onFocusGained: () {
                        _hoverTimer?.cancel();
                        _focusedRowKey = row.key;
                        _lastIndex[row.key] = i;
                        _focusedRow = r;
                        _focused = row.items[i];
                        _focusedFolder = row.folders[i];
                        _focusedLabel = row.collection!.label;
                        _focusedFromServer = false;
                        _selectedHero = (
                          meta: row.items[i],
                          folder: row.folders[i],
                          label: row.collection!.label,
                          fromServer: false,
                        );
                        _focusChanged();
                        _revealFocusedAfterLayout(row, i);
                      },
                    ),
                  ),
                ))),
          )
        else if (!_rowHidden(row))
          ValueListenableBuilder<int>(
              valueListenable: _wideTickOf(row.key),
              builder: (context, _, __) {
                final wideAt = _wideIndex(row);
                return SizedBox(
                  height: _cardRowHeight,
                  child: _mouseRow(
                      row,
                      arrowTop: _zoomRoom,
                      RowSideClip(
                          child: ListView.builder(
                        controller: _rowScroll(row.key),
                        scrollDirection: Axis.horizontal,
                        // The focused card's zoom draws past the row's top and
                        // bottom (its top edge was cut flat, LOG-Y7F953 video).
                        clipBehavior: Clip.none,
                        padding: const EdgeInsets.fromLTRB(
                            _rowPadding, _zoomRoom, _rowPadding, 0),
                        // Exact slot width: [_focusCard]'s jump lands where the card
                        // really is, even far past the built ones (the TV tab's rows
                        // do the same, see `_categoryRowHeight`). Cards ~5 ahead are
                        // built early, so Right always finds the next one ready. Always
                        // a builder (never switching to itemExtent): another sliver type
                        // would rebuild the cards and drop the focus.
                        itemExtentBuilder: _extentBuilder(row.key, wideAt),
                        scrollCacheExtent:
                            ScrollCacheExtent.pixels(_cardExtent * 5),
                        itemCount: row.items.length,
                        itemBuilder: (_, i) {
                          final meta = row.items[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ValueListenableBuilder<Set<String>>(
                              valueListenable: ArchiveReadyWatch.instance.tags,
                              builder: (context, ready, _) => PosterCard(
                                ready: ready.contains(meta.id),
                                fetching: ArchiveReadyWatch
                                    .instance.fetching.value
                                    .contains(meta.id),
                                focusNode: _node(row.key, i),
                                title: meta.name,
                                imageUrl: meta.posterUrl,
                                wideWidth: i == wideAt
                                    ? PosterCard.wideCardWidth
                                    : null,
                                wideImageUrl:
                                    i == wideAt ? _expandedArt : null,
                                wideLogoUrl: meta.logo,
                                wideVideo: _cardTrailersOn &&
                                        (i == wideAt ||
                                            (_videoHost?.$1 == row.key &&
                                                _videoHost?.$2 == i &&
                                                _videoHost?.$3 == meta.id))
                                    ? _cardTrailer.video(row.key, meta.id)
                                    : null,
                                rating: row.continuations != null
                                    ? (row.continuations![i].episodeLabel
                                            .isNotEmpty
                                        ? row.continuations![i].episodeLabel
                                        : meta.year)
                                    : meta.year,
                                progressFraction:
                                    row.continuations?[i].progress,
                                tag: row.continuations == null
                                    ? meta.releaseTag?.label
                                    : null,
                                tagStrong: row.continuations == null &&
                                    meta.releaseTag == HubReleaseTag.isNew,
                                sourceLabel: row.continuations != null
                                    ? (row.upcoming
                                        ? tr('Airs {date}', {
                                            'date': (row.continuations![i]
                                                        .episode?.released ??
                                                    '')
                                                .split('T')
                                                .first
                                          })
                                        : row.continuations![i].resume
                                            ? tr('Resume')
                                            : meta.type == ArchiveType.movie
                                                ? tr('Play')
                                                : row.continuations![i]
                                                            .episode ==
                                                        null
                                                    ? tr('Continue series')
                                                    : tr('Next episode'))
                                    : null,
                                // Touch: first tap shows the title in the hero, a second
                                // opens it, in both orientations (a phone on its side is
                                // over 700 wide and opened at once, owner 2026-11-02).
                                tapToPreview: Theme.of(context).platform ==
                                        TargetPlatform.android &&
                                    !(context
                                            .read<AppPreferences?>()
                                            ?.isTelevision ??
                                        false),
                                onTap: () => row.continuations != null
                                    ? _openContinuation(row.continuations![i])
                                    : _open(row.sourceAt(i), meta),
                                isFavorite: context
                                    .read<ArchiveService>()
                                    .isFavorite(row.sourceAt(i), meta),
                                onToggleFavorite: () => holdArchiveTitle(
                                    context, row, row.sourceAt(i), meta),
                                onHover: isDesktopTarget
                                    ? (on) => _onCardHover(row, i, meta, on)
                                    : null,
                                onSelect: isDesktopTarget
                                    ? () => _clickedCard = (row.key, i)
                                    : null,
                                onFocusGained: () {
                                  _hoverTimer?.cancel();
                                  _selectedHero = (
                                    meta: meta,
                                    folder: null,
                                    label: row.labelAt(i),
                                    fromServer: row.sourceAt(i).server != null,
                                  );
                                  service.prioritizeRow(row);
                                  service.retainSearchFocus(row);
                                  _focusedRowKey = row.key;
                                  _lastIndex[row.key] = i;
                                  if (i >= row.items.length - 12) {
                                    context
                                        .read<ArchiveService>()
                                        .loadMore(row);
                                  }
                                  _armWidePreview(row, i);
                                  _focusedRow = r;
                                  _focused = meta;
                                  _focusedFolder = null;
                                  _focusedLabel = row.labelAt(i);
                                  _focusedFromServer =
                                      row.sourceAt(i).server != null;
                                  _focusChanged();
                                  _revealFocusedAfterLayout(row, i);
                                },
                              ),
                            ),
                          );
                        },
                      ))),
                );
              }),
      ],
    );
  }
}

/// The eye beside Continue watching / Recently watched: OK (or a tap)
/// hides or shows the row's titles.
class _RowEye extends StatefulWidget {
  const _RowEye({
    super.key,
    required this.node,
    required this.hidden,
    required this.onTap,
    required this.onFocus,
  });

  final FocusNode node;
  final bool hidden;
  final VoidCallback onTap;
  final VoidCallback onFocus;

  @override
  State<_RowEye> createState() => _RowEyeState();
}

class _RowEyeState extends State<_RowEye> {
  bool _focused = false;

  /// When the last OK went down on an eye (Send log: what followed it).
  static final _sinceDown = Stopwatch();

  static String sinceDown() =>
      _sinceDown.isRunning ? '${_sinceDown.elapsedMilliseconds} ms' : '-';

  /// One OK = one toggle. A held OK repeats ActivateIntent, which opened
  /// the row and folded it again (owner, +772): the eye swallows repeats.
  /// Send log `HubEye:` times every OK on the eye.
  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (!isActivateKey(event.logicalKey)) return KeyEventResult.ignored;
    if (event is KeyDownEvent) {
      _sinceDown
        ..reset()
        ..start();
    }
    final kind = switch (event) {
      KeyDownEvent() => 'down',
      KeyRepeatEvent() => 'repeat',
      _ => 'up',
    };
    debugPrint('HubEye: $kind ${event.logicalKey.keyLabel} +${sinceDown()}');
    return event is KeyRepeatEvent
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: Semantics(
        button: true,
        label: widget.hidden ? tr('Show this row') : tr('Hide this row'),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            focusNode: widget.node,
            focusColor: Colors.transparent,
            customBorder: const CircleBorder(),
            onTap: widget.onTap,
            onFocusChange: (f) {
              setState(() => _focused = f);
              if (_sinceDown.isRunning) {
                debugPrint('HubEye: focus ${f ? 'in' : 'out'} +${sinceDown()}');
              }
              if (f) widget.onFocus();
            },
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.35),
                border: Border.all(
                    color: _focused ? scheme.primary : Colors.white24,
                    width: 2),
              ),
              child: Icon(
                  widget.hidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 17,
                  color: _focused
                      ? scheme.primary
                      : widget.hidden
                          ? Colors.white54
                          : Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

/// A button of the floating Search / Genre bar: the phone tab bar's pill
/// look, gold outline when focused, lit when its filter is on.
class _BarButton extends StatefulWidget {
  const _BarButton({
    this.focusNode,
    required this.icon,
    required this.onTap,
    this.label,
    this.tooltip,
    this.active = false,
    this.autofocus = false,
    this.expand = false,
    this.alignStart = false,
    this.dense = false,
    this.onHold,
  });

  final FocusNode? focusNode;

  /// Hold OK / long-press (a row button's menu); null = no hold action.
  final VoidCallback? onHold;
  final bool autofocus;

  /// Fill the width (grid cells), content centred.
  final bool expand;

  /// With [expand]: content at the start (the rail), not centred.
  final bool alignStart;

  /// The rail's tighter padding.
  final bool dense;
  final IconData icon;
  final String? label;
  final String? tooltip;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_BarButton> createState() => _BarButtonState();
}

class _BarButtonState extends State<_BarButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lit = _focused || widget.active;
    final button = InkWell(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onFocusChange: (f) => setState(() => _focused = f),
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(28),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(
            horizontal: widget.label == null ? 10 : (widget.dense ? 12 : 18),
            vertical: widget.dense ? 8 : 9),
        decoration: BoxDecoration(
          color:
              lit ? Colors.white.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
              color: _focused
                  ? scheme.primary
                  : widget.active
                      ? Colors.white24
                      : Colors.transparent,
              width: _focused ? 2 : 1),
        ),
        child: Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: widget.alignStart
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              Icon(widget.icon,
                  size: 20, color: lit ? scheme.primary : Colors.white70),
              if (widget.label != null) ...[
                const SizedBox(width: 8),
                // Grid cells and the rail give the label the room that is
                // left (ellipsis); a lone pill sizes to its text.
                Flexible(
                    child: ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: widget.expand ? double.infinity : 220),
                  child: Text(widget.label!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: lit ? Colors.white : Colors.white70,
                          fontSize: 14,
                          fontWeight: widget.active
                              ? FontWeight.w700
                              : FontWeight.w500)),
                )),
              ],
            ]),
      ),
    );
    final held = widget.onHold == null
        ? button
        : HoldToActivate(
            onTap: widget.onTap, onHold: widget.onHold, child: button);
    return widget.tooltip == null
        ? held
        : Tooltip(message: widget.tooltip!, child: held);
  }
}

/// A dialog in the floating bar's style: the same dark gradient pill
/// shape, rounded, with a title.
class _FloatingPanel extends StatelessWidget {
  const _FloatingPanel(
      {required this.title, required this.child, this.width = 520});

  final String title;
  final Widget child;
  final double width;

  /// One OK = one pick. The Homatics remote sends an OK repeat ~420 ms
  /// after a press when its release is late, and Flutter turns repeats into
  /// ActivateIntent: the OK that opened the panel then picked its focused
  /// entry (owner, +889: More catalogs opened the first catalog on one
  /// press; the genre picker closed on All genres). A held OK has no use
  /// here, so the panel swallows activate-key repeats (as `_RowEye` does).
  static KeyEventResult _swallowRepeats(FocusNode node, KeyEvent event) {
    if (event is! KeyRepeatEvent || !isActivateKey(event.logicalKey)) {
      return KeyEventResult.ignored;
    }
    debugPrint('HubPanel: OK repeat ignored');
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      // Not a focus target itself (CLAUDE.md §10): only sees the keys of
      // the entries inside.
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _swallowRepeats,
        child: _panel(context),
      ),
    );
  }

  Widget _panel(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
          maxWidth: width, maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.12),
              Colors.white.withValues(alpha: 0.04),
            ],
          ),
          color: const Color(0xF20D0D10),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white24),
          boxShadow: GlassBlur.shadows(
              const [BoxShadow(color: Colors.black87, blurRadius: 24)]),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 14),
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

/// Search box + the category's recent searches. Pops the query to search.
class _SearchPanel extends StatefulWidget {
  const _SearchPanel({
    required this.title,
    required this.initial,
    required this.recent,
    required this.onForgetRecent,
  });

  final String title;
  final String initial;
  final List<String> recent;
  final Future<void> Function() onForgetRecent;

  @override
  State<_SearchPanel> createState() => _SearchPanelState();
}

class _SearchPanelState extends State<_SearchPanel> {
  late final _controller = TextEditingController(text: widget.initial);
  final _fieldNode = FocusNode(debugLabel: 'archive-search-field');
  final _firstRecentNode = FocusNode(debugLabel: 'archive-search-recent');
  late List<String> _recent = widget.recent;

  @override
  void dispose() {
    _controller.dispose();
    _fieldNode.dispose();
    _firstRecentNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _FloatingPanel(
      title: widget.title,
      child: Flexible(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Down from the field = the recent searches (a text field
              // keeps the arrows otherwise).
              CallbackShortcuts(
                bindings: {
                  if (_recent.isNotEmpty)
                    const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                        _firstRecentNode.requestFocus(),
                },
                child: TvTextFieldGate(
                  focusNode: _fieldNode,
                  builder: (context, readOnly) => TextField(
                    controller: _controller,
                    focusNode: _fieldNode,
                    readOnly: readOnly,
                    autofocus: _recent.isEmpty,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: tr('Title'),
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.06),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: const BorderSide(color: Colors.white24),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: const BorderSide(color: Colors.white24),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide(color: scheme.primary, width: 2),
                      ),
                    ),
                    onSubmitted: (v) => Navigator.of(context).pop(v),
                  ),
                ),
              ),
              if (_recent.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
                  child: Text(tr('Recent searches'),
                      style:
                          const TextStyle(fontSize: 13, color: Colors.white54)),
                ),
                for (final (i, q) in _recent.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _BarButton(
                      focusNode: i == 0 ? _firstRecentNode : null,
                      autofocus: i == 0,
                      expand: true,
                      icon: Icons.history,
                      label: q,
                      onTap: () => Navigator.of(context).pop(q),
                    ),
                  ),
                _BarButton(
                  expand: true,
                  icon: Icons.delete_outline,
                  label: tr('Clear recent searches'),
                  onTap: () async {
                    await widget.onForgetRecent();
                    if (!mounted) return;
                    setState(() => _recent = const []);
                    _fieldNode.requestFocus();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A rail row: same focus look as the detail pages' pills.
/// The phone top row's search: a small outlined pill (the query and a
/// clear cross while searching).
class _PhoneSearchPill extends StatelessWidget {
  const _PhoneSearchPill({
    required this.label,
    required this.onTap,
    this.active = false,
    this.onClear,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: tr('Search'),
      child: Material(
        color: Colors.transparent,
        shape: StadiumBorder(
            side: BorderSide(color: active ? scheme.primary : Colors.white54)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 36,
            // A very narrow phone: the magnifier alone.
            child: LayoutBuilder(
              builder: (context, box) => box.maxWidth < 80
                  ? const Center(child: Icon(Icons.search, size: 18))
                  : Row(children: [
                      const SizedBox(width: 10),
                      const Icon(Icons.search, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 14,
                                color: active ? Colors.white : Colors.white70)),
                      ),
                      if (onClear case final clear?)
                        InkResponse(
                          onTap: clear,
                          radius: 18,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(Icons.close,
                                size: 18, semanticLabel: tr('Clear search')),
                          ),
                        )
                      else
                        const SizedBox(width: 10),
                    ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _RailTile extends StatefulWidget {
  const _RailTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.focusNode,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final FocusNode? focusNode;

  /// A dropdown arrow after the label (the phone's Movies / TV Shows pick).
  final IconData? trailing;

  @override
  State<_RailTile> createState() => _RailTileState();
}

class _RailTileState extends State<_RailTile> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = (_focused || widget.selected) ? scheme.primary : Colors.white;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        focusNode: widget.focusNode,
        onFocusChange: (f) => setState(() => _focused = f),
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: detailFocusDecoration(scheme,
              focused: _focused, selected: widget.selected, radius: 10),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(widget.icon, size: 20, color: fg),
            const SizedBox(width: 10),
            Flexible(
              child: Text(widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: fg,
                      fontSize: 15,
                      fontWeight:
                          widget.selected ? FontWeight.w700 : FontWeight.w500)),
            ),
            if (widget.trailing != null) Icon(widget.trailing, color: fg),
          ]),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState(
      {required this.text,
      required this.action,
      required this.onAction,
      required this.focusNode,
      this.onUp});

  final FocusNode focusNode;
  final VoidCallback? onUp;
  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.local_movies_outlined,
              size: 48, color: Colors.white38),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70)),
          ),
          const SizedBox(height: 16),
          CallbackShortcuts(
            bindings: {
              if (onUp != null)
                const SingleActivator(LogicalKeyboardKey.arrowUp): onUp!,
            },
            child: OutlinedButton(
                focusNode: focusNode, onPressed: onAction, child: Text(action)),
          ),
        ]),
      ),
    );
  }
}

/// The hero's title: the title's logo art (Nuvio style), else its name.
class _HeroTitle extends StatelessWidget {
  const _HeroTitle({super.key, required this.meta, required this.height});

  final ArchiveMeta meta;
  final double height;

  /// Logo URLs that failed (MetaHub has no logo for many titles): those
  /// show the name at once on the next visit instead of retrying.
  static final Set<String> _failed = {};

  @override
  Widget build(BuildContext context) {
    final name = Align(
      alignment: Alignment.bottomLeft,
      child: Text(meta.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontSize: height >= 60 ? 30 : 24, fontWeight: FontWeight.w700)),
    );
    final logo = meta.logo;
    return SizedBox(
      height: height,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: logo == null || _failed.contains(logo)
            ? name
            : HdNetworkImage(
                url: logo,
                kind: ImageKind.poster,
                fit: BoxFit.contain,
                alignment: Alignment.bottomLeft,
                decodeWidth:
                    HdNetworkImage.cardDecodeWidth(context, 360, oversample: 1),
                fadeInDuration: const Duration(milliseconds: 200),
                onFailed: () => _failed.add(logo),
                errorWidget: (_) => name,
              ),
      ),
    );
  }
}

/// "Movie • Horror • 2026" plus the rating badge and the source chip.
class _HeroInfoLine extends StatelessWidget {
  const _HeroInfoLine({
    required this.meta,
    required this.sourceLabel,
    required this.imdbRating,
  });

  final ArchiveMeta meta;
  final String? sourceLabel;

  /// The rating is IMDb's (add-ons send `imdbRating`); a media server's
  /// community rating gets a plain star instead.
  final bool imdbRating;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
        fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white);
    final parts = [
      meta.type == ArchiveType.movie ? tr('Movie') : tr('Series'),
      ...meta.genres.take(2),
      if (meta.year != null) meta.year!,
      if (meta.runtime != null) meta.runtime!,
    ];
    final rating = meta.rating;
    return Wrap(
      spacing: 10,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(parts.join('  •  '), style: style),
        if (rating != null)
          Row(mainAxisSize: MainAxisSize.min, children: [
            if (imdbRating)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5C518),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: const Text('IMDb',
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontWeight: FontWeight.w900)),
              )
            else
              const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
            const SizedBox(width: 5),
            Text(rating, style: style),
          ]),
        if (sourceLabel != null) DetailMetaChip(scale: 1, label: sourceLabel!),
      ],
    );
  }
}
