import 'music/music_screen.dart' show openMusic;
import '../widgets/frost_glass.dart';
import '../widgets/baked_backdrop.dart';
import '../widgets/native_video_hole.dart';
import '../widgets/glass_menu.dart';
import '../widgets/tv_top_pill.dart';
import '../widgets/phone_pill_bar.dart';
import '../utils/frost_look.dart';
import '../utils/hub_title_order.dart';
import '../utils/poster_look.dart';
import '../utils/refined_finish.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../utils/deep_blue.dart';
import '../widgets/deep_blue_backdrop.dart';
import 'package:flutter/services.dart';
import 'package:media_kit_video/media_kit_video.dart'
    show NoVideoControls, Video;
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/archive_models.dart';
import '../models/hub_collection.dart';
import '../models/channel.dart';
import '../models/epg_program.dart';
import '../models/sports.dart';
import '../models/viewer_profile.dart';
import '../models/xtream_series.dart';
import '../services/app_preferences.dart';
import '../services/archive_service.dart';
import '../services/desktop_mini_player.dart';
import '../services/epg_service.dart';
import '../services/continue_watching_entries.dart';
import '../services/episode_alerts.dart';
import '../services/external_player.dart';
import '../services/home_categories.dart';
import '../services/home_rows.dart';
import '../services/home_wallpaper.dart';
import '../services/logo_colors.dart';
import '../services/multiview_sports.dart';
import '../services/playback_service.dart';
import '../services/play_on_tv/play_on_tv_items.dart';
import '../services/playlist_manager.dart';
import '../widgets/play_on_tv_sheet.dart';
import '../services/network_files.dart';
import '../services/recording_service.dart';
import '../services/remote_buttons.dart';
import '../services/startup_jobs.dart';
import '../services/storage_service.dart';
import '../services/tracker_sync.dart';
import '../services/viewer_profile_service.dart';
import '../utils/image_urls.dart';
import '../utils/time_format.dart';
import '../widgets/download_sheet.dart' show playDownloadChannel;
import '../widgets/hd_network_image.dart';
import '../widgets/trimmed_logo.dart';
import '../widgets/hold_to_activate.dart';
import '../widgets/top_notice_overlay.dart';
import '../widgets/player_controls.dart' show VideoPlayerPane;
import '../widgets/tv_dialog_option.dart';
import '../widgets/video_tap_layer.dart';
import 'archive_detail_screen.dart';
import 'archive_playback.dart';
import 'external_player_open.dart';
import '../widgets/card_trailer.dart';
import '../widgets/hub_spotlight.dart';
import '../services/hub_digital_releases.dart';
import '../widgets/hub_row_label.dart';
import 'archive_catalog_screen.dart';
import 'hub_folder_screen.dart';
import 'desktop_player_screen.dart';
import 'movie_detail_screen.dart';
import 'player_screen.dart';
import 'recordings_screen.dart';
import 'series_detail_screen.dart';
import 'settings/profile_editor_screen.dart';
import 'settings/settings_menu_screen.dart';
import '../widgets/profile_card.dart';
import 'sports_screen.dart';
import '../widgets/sports_widgets.dart' show SportsLogo;
import '../services/vesper_ai/watch_list.dart';
import '../services/apple_tv_render_size.dart';
import '../services/tv_pip.dart';
import '../utils/desktop_platform.dart';
import '../widgets/ink_layer.dart';
import '../widgets/desktop_video_status.dart';
import '../widgets/plane_video.dart';
import '../widgets/team_match_card.dart';
import '../utils/focus_look.dart';

/// The Home page (top of the tabs column, or Settings > Startup > Open on:
/// Home): the viewer's profiles strip, a hero for the focused card, then
/// rows bringing the app together — today's games, Continue Watching across
/// playlists and Media Hub, recent and favourite channels, new movies and
/// shows. Each viewer picks and orders their rows (hold OK on a card,
/// [HomeRows]). User request (Samiam23, Discord, 2026-10-23); the profiles
/// strip replaces the tabs column's profile row (owner).
///
/// D-pad: explicit dispatch like the Media Hub rows (one handler for the
/// page, exact card slots, `jumpTo` only — CLAUDE.md §10).
class HomeScreen extends StatefulWidget {
  const HomeScreen(
      {super.key, this.embedded = false, this.phoneHeader, this.topPill});

  /// Shown inside the TV home's columns (the portrait phone's Home tab, or
  /// every content tab hidden), not as a pushed page: no Back arrow, Back
  /// is the TV home's own.
  final bool embedded;

  /// Portrait phone (embedded): the TV home's title-row buttons. Home then
  /// draws that row itself: "Home", the profiles beside it (owner,
  /// 2026-11-13: no strip of their own), these buttons on the right.
  final Widget? phoneHeader;

  /// Settings > Appearance > Look > Main tabs = Top pill: the TV home's pill
  /// along Home's top too (Home is a page over it). Up from the profiles
  /// (or the first row without them) reaches it, Down comes back.
  final TopPillSpec? topPill;

  /// The TV home's pill for a Home built without [topPill]: Startup > Open
  /// on = Home builds Home with the app (and Apple TV builds it again when
  /// the viewer comes back from the Home screen), before any TV home could
  /// hand its pill over. Set by the TV home while it's mounted; null = no
  /// pill (Main tabs = left column, or no TV home).
  static final rootPill = ValueNotifier<TopPillSpec? Function()?>(null);

  /// Narrower than this (a phone), Home has no mini player.
  static const miniPlayerMinWidth = 720.0;

  /// Whether Home shows its mini player: TvHomeScreen then leaves a
  /// playing live channel running when Home opens instead of parking it.
  static bool showsMiniPlayer(BuildContext context) =>
      context.read<AppPreferences>().homeMiniPlayer &&
      MediaQuery.sizeOf(context).width >= miniPlayerMinWidth;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// One card on the page, whatever it opens.
class _HomeItem {
  const _HomeItem({
    required this.key,
    required this.title,
    required this.open,
    this.subtitle,
    this.imageUrl,
    this.backdropUrl,
    this.description,
    this.progress,
    this.live = false,
    this.game,
    this.removeFromHistory,
    this.removeLabel = 'Remove from history',
    this.tag,
    this.tagHighlight = false,
    this.preview,
    this.logoUrl,
    this.programme,
    this.focusImageUrl,
    this.titleLogoUrl,
    this.expand,
    this.resume,
    this.details,
    this.done = false,
    this.toggleDone,
    this.recording,
  });

  /// A Recent recordings card: its face (both teams, never the score; or
  /// the channel's logo and programme), OK plays it, hold OK > Play.
  final RecordingEntry? recording;

  final String key;

  /// A watch list title marked done (Critical, 2026-12-06): a check on the
  /// card, and hold OK > Mark as not done ([toggleDone] flips it).
  final bool done;
  final Future<void> Function()? toggleDone;

  /// A Continue Watching card's movie / episode: hold OK > Open in external
  /// player plays it from its saved place.
  final Channel? resume;

  /// A Continue Watching card's title page: hold OK > Details, first
  /// (Kal-el23, Discord: change the source or the player instead of
  /// resuming). Null = the card has none.
  final Future<void> Function(BuildContext context)? details;

  /// A collection tile: hold OK > Expand catalog, every title of its
  /// catalogs in one grid.
  final Future<void> Function(BuildContext context)? expand;

  /// A collection tile's title logo: the hero shows it instead of the name
  /// (owner, 2026-11-11: the NETFLIX wordmark, not "Netflix" in text).
  final String? titleLogoUrl;

  /// A collection tile's animated picture, played while the card is
  /// focused (Nuvio's "focus GIF").
  final String? focusImageUrl;

  /// The live channel the mini player plays when the remote stops on this
  /// card (a channel, or a game's first matched channel).
  final Channel? preview;

  /// A live channel's logo and what's on now: the hero shows the logo large
  /// above the programme, the backdrop glows in the logo's colours.
  final String? logoUrl;
  final EpgProgram? programme;
  final String title;
  final String? subtitle;
  final String? imageUrl;
  final String? backdropUrl;
  final String? description;
  final double? progress;
  final bool live;
  final SportsGame? game;
  final Future<void> Function()? removeFromHistory;

  /// Untranslated hold-menu label for [removeFromHistory].
  final String removeLabel;

  /// Top-right corner tag on the card ("NEW", "Airs in 5 days"); gold
  /// when [tagHighlight].
  final String? tag;
  final bool tagHighlight;
  final Future<void> Function(BuildContext context) open;
}

/// Poster (movies/shows) or wide (channels, games, Continue Watching).
enum _CardShape { poster, wide }

class _HomeRow {
  _HomeRow(this.kind, this.shape, this.items, {String? id, this.title})
      : id = id ?? kind.id;
  final HomeRowKind kind;
  final _CardShape shape;
  final List<_HomeItem> items;

  /// Unique on the page: the kind's id, or `collection|<id>` for each
  /// collection row (several rows of [HomeRowKind.collections]).
  final String id;

  /// A collection's own name (not translated); else the kind's title.
  final String? title;
}

class _HomeScreenState extends State<HomeScreen> {
  // Poster look (Settings > Appearance > Look > Posters > Make it your
  // own): size and spacing; 100 x 150 / 176 x 99 and 14 apart at 100 %.
  // Each row keeps its own shape (posters or wide).
  static double get _posterW =>
      100.0 * PosterLook.current.scale * PosterLook.current.widthFactor;
  static double get _posterH =>
      150.0 * PosterLook.current.scale * PosterLook.current.heightFactor;
  static double get _wideW =>
      176.0 * PosterLook.current.scale * PosterLook.current.widthFactor;
  static double get _wideH =>
      99.0 * PosterLook.current.scale * PosterLook.current.heightFactor;
  static double get _gap => (14.0 + PosterLook.current.extraGap).clamp(4.0, 40.0);
  static const _sidePad = 40.0;

  /// A phone's side margin (owner, 2026-11-13: rows started 40 px in; the
  /// cards a swipe had moved to the edge looked right).
  static const _phonePad = 12.0;

  late HomeRows _rowsConfig;
  List<_HomeRow> _rows = const [];
  bool _loading = true;

  /// Bumped per load: an older, slower load never overwrites a newer one.
  int _loadId = 0;

  /// Which zone has the selector: the profiles strip or the rows.
  bool _inProfiles = false;
  int _profileIndex = 0;
  int _row = 0;
  final Map<String, int> _cardIndex = {};
  _HomeItem? _focused;

  /// Bumped by a remote step between cards: the backdrop, the hero, the mini
  /// player's name and the row titles listen to it. A setState per step
  /// rebuilt every row of the page (frame cost audit, 2026-11-13; same fix as
  /// Media Hub's +762).
  final _focusTick = ValueNotifier<int>(0);

  /// Settings > Appearance > Home > What's New on Home: Media Hub's spotlight
  /// (HubSpotlight) in the hero's place while the remote is above the rows
  /// (profiles, the spotlight itself); a card brings the hero back.
  final _spotScope = FocusScopeNode(debugLabel: 'home-spotlight');
  final _spotPlay = FocusNode(debugLabel: 'home-spotlight-play');
  final _spotUp = ValueNotifier<bool>(true);
  List<ArchiveMeta> _spotItems = const [];
  /// The day the slides were asked for ([HubDigitalReleases.dayOf]).
  String? _spotAsked;

  /// Fades the page out and back in around a profile switch.
  bool _switching = false;

  /// False until the remote moves the selector: a slower row appearing
  /// above (Today's games) then takes it, so the page starts at the top.
  bool _userMoved = false;

  final _pageScroll = ScrollController();
  final Map<String, ScrollController> _rowScrolls = {};
  final Map<String, FocusNode> _nodes = {};
  final Map<String, GlobalKey> _rowKeys = {};
  final List<FocusNode> _profileNodes = [];
  final _addProfileNode = FocusNode(debugLabel: 'home add profile');

  /// The Settings gear left of the first profile (owner, 2026-11-25:
  /// "a little gear icon for a setting shortcut"). Profile index -1. Only
  /// on the profiles row that has it ([_gearShown], set each build): the
  /// phone rows keep their own menu button.
  final _settingsNode = FocusNode(debugLabel: 'home settings');
  bool _gearShown = false;

  /// The V-Musik button left of the gear (owner, 2026-12-11: "a VMusik
  /// shortcut ... beside the setting shortcut to the left"). Profile index
  /// -2. Shown with the gear when V-Musik can open here
  /// ([AppPreferences.musicTabHidden]: hidden, a kids profile, Apple with
  /// no V-Musik server).
  final _musicNode = FocusNode(debugLabel: 'home music');
  bool _musicShown = false;
  final _emptyFocus = FocusNode(debugLabel: 'home empty');

  /// The top pill's own focus scope ([HomeScreen.topPill]).
  final _pillScope = FocusScopeNode(debugLabel: 'home-top-pill');
  bool _pillFocused = false;

  /// Up at Home's top: the top pill when there is one.
  /// This Home's pill: the one it was opened with, else the mounted TV
  /// home's. Never inside the TV home's own columns ([embedded]): its pill
  /// is already above.
  TopPillSpec? get _pill =>
      widget.topPill ??
      (widget.embedded ? null : HomeScreen.rootPill.value?.call());

  bool _focusPill() {
    if (_pill == null) return false;
    _pillScope.requestFocus();
    return true;
  }

  /// The PiP slot came or went; the remote on it stays in the pill.
  void _pipChanged() {
    if (!mounted) return;
    setState(() {});
    if (!_pillFocused || TvPip.instance.isActive) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final at = FocusManager.instance.primaryFocus;
      if (mounted && (at == _pillScope || at?.context?.mounted != true)) {
        _focusPill();
      }
    });
  }

  /// The TV home under this Home came or went (a profile switch remounts
  /// it): its pill with it.
  void _rootPillChanged() {
    if (!mounted || widget.topPill != null) return;
    // The TV home sets it in its initState, during a build (a profile switch
    // remounts it under this Home): rebuild after that frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Down from the top pill: the profiles (else the first row).
  void _leavePill() => _focusProfiles();
  bool _profilesHidden = false;
  Timer? _hubProgressRefresh;

  /// The viewer's Home wallpaper (Settings > Interface > Tabs), if any.
  Uint8List? _wallpaper;

  Future<void> _loadWallpaper() async {
    final viewer = context.read<ViewerProfileService>().active.id;
    final bytes = await HomeWallpaper.instance.load(viewer);
    if (mounted) setState(() => _wallpaper = bytes);
  }

  // --- Mini player (Settings > Interface > Tabs, per viewer) ---------------
  // The live channel card the remote stops on plays at the top right, by
  // the TV guide's Preview on highlight rules: only after a remote move,
  // once the remote has rested [_miniDelay] on the card (holding Right past
  // 20 channels opens one stream, not 20), and History only once it has
  // played [_miniHistoryAfter]. Focus landing on a card by itself (Home
  // opening, Back from full screen) never changes what plays.
  static const _miniDelay = Duration(milliseconds: 800);
  static const _miniHistoryAfter = Duration(seconds: 10);
  static final _navKeys = {
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
  };
  DateTime _lastKeyAt = DateTime(0);
  DateTime _lastNavKeyAt = DateTime(0);
  Timer? _miniTimer;
  Timer? _miniHistory;

  /// Turned off (Play/Pause, Stop, hold OK > Stop mini player): resting on
  /// a card plays nothing until OK or Play/Pause plays one (owner, 2026-11-09: it
  /// came back on the next highlight). Kept for the app run, across Home
  /// visits; a channel playing in it again (back from full screen, from
  /// the TV tab) turns it back on.
  static bool _miniOff = false;

  EpisodeAlerts? _episodeAlerts;
  bool? _continueApart;

  /// A check found a new episode (or a follow changed): redraw the two
  /// Continue Watching rows, where new episodes show.
  void _episodesChanged() {
    if (!mounted || _loading) return;
    final visible = _rowsConfig.visible;
    if (!visible.contains(HomeRowKind.continueWatching) &&
        !visible.contains(HomeRowKind.hubContinue)) {
      return;
    }
    final rows = <HomeRowKind, _HomeRow?>{
      for (final row in _rows) row.kind: row,
      ..._continueRows(),
    };
    _apply(_loadId, rows, focusFirst: false, done: true);
  }

  @override
  void initState() {
    super.initState();
    try {
      _episodeAlerts = context.read<EpisodeAlerts>()
        ..addListener(_episodesChanged);
    } on ProviderNotFoundException {
      _episodeAlerts = null;
    }
    // Trakt / Simkl's paused movies, found after the launch's catalog pass.
    TrackerSync.instance.pausedMoviesChanged.addListener(_episodesChanged);
    StartupJobs.settled.addListener(_launchSettled);
    _rowsConfig = HomeRows.load(context.read<StorageService>());
    HomeRows.editedElsewhere.addListener(_rowsEdited);
    _recordingsSig = _recentRecordingsSig();
    RecordingService.instance.addListener(_recordingsChanged);
    HardwareKeyboard.instance.addHandler(_noteKey);
    RemoteButtons.instance.home = _onRemoteAction;
    _playback = context.read<PlaybackService>()..addListener(_historyChanged);
    _historyLoads = _playback.historyLoads;
    _playlists = context.read<PlaylistManager>()
      ..addListener(_playlistsChanged);
    _categorySig = _playlists!.homeCategoriesSig();
    WatchList.instance.changes.addListener(_watchListChanged);
    HomeScreen.rootPill.addListener(_rootPillChanged);
    // The pill's PiP slot comes and goes with the window.
    TvPip.instance.floating.addListener(_pipChanged);
    HomeWallpaper.instance.changes.addListener(_loadWallpaper);
    unawaited(_loadWallpaper());
    _hub = context.read<ArchiveService?>()?..addListener(_hubChanged);
    _hubSig = _homeCollectionsSig();
    unawaited(_load(focusFirst: true));
    // Media Hub's titles (posters, next episodes) feed its row (or its
    // cards in the one Continue Watching row).
    if (_rowsConfig.visible.contains(HomeRowKind.hubContinue)) {
      unawaited(
          context.read<ArchiveService>().refreshHistoryDetails(onProgress: () {
        if (!mounted) return;
        final rows = <HomeRowKind, _HomeRow?>{
          for (final row in _rows) row.kind: row,
          ..._continueRows(),
        };
        _apply(_loadId, rows, focusFirst: false, done: !_loading);
      }));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Apple TV: Home's mini player shows the guide's channel (never a cover).
    AppleTvRenderSize.markVideoRoute(ModalRoute.of(context));
    final prefs = context.watch<AppPreferences>();
    // Continue Watching as one row or two changed (Settings opened from
    // Home's gear): redraw those rows.
    final apart = prefs.homeContinueApart;
    if (_continueApart != null && apart != _continueApart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _episodesChanged();
      });
    }
    _continueApart = apart;
    final hidden = prefs.hideProfiles;
    if (hidden != _profilesHidden) {
      _profilesHidden = hidden;
      if (_inProfiles || _rows.isEmpty) {
        _inProfiles = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _focusProfiles();
        });
      }
    }
  }

  @override
  void dispose() {
    _focusTick.dispose();
    _spotScope.dispose();
    _spotPlay.dispose();
    _spotUp.dispose();
    _pillScope.dispose();
    HomeScreen.rootPill.removeListener(_rootPillChanged);
    TvPip.instance.floating.removeListener(_pipChanged);
    HardwareKeyboard.instance.removeHandler(_noteKey);
    if (RemoteButtons.instance.home == _onRemoteAction) {
      RemoteButtons.instance.home = null;
    }
    _playback.removeListener(_historyChanged);
    // _miniHistory keeps running: the channel plays on behind TV (Back).
    _miniTimer?.cancel();
    WatchList.instance.changes.removeListener(_watchListChanged);
    HomeRows.editedElsewhere.removeListener(_rowsEdited);
    RecordingService.instance.removeListener(_recordingsChanged);
    HomeWallpaper.instance.changes.removeListener(_loadWallpaper);
    _episodeAlerts?.removeListener(_episodesChanged);
    TrackerSync.instance.pausedMoviesChanged.removeListener(_episodesChanged);
    StartupJobs.settled.removeListener(_launchSettled);
    _gameRest?.cancel();
    _hub?.removeListener(_hubChanged);
    _playlists?.removeListener(_playlistsChanged);
    _hubProgressRefresh?.cancel();
    _pageScroll.dispose();
    for (final c in _rowScrolls.values) {
      c.dispose();
    }
    for (final n in _nodes.values) {
      n.dispose();
    }
    for (final n in _profileNodes) {
      n.dispose();
    }
    _addProfileNode.dispose();
    _settingsNode.dispose();
    _musicNode.dispose();
    _emptyFocus.dispose();
    super.dispose();
  }

  late final PlaybackService _playback;
  int _historyLoads = 0;

  /// The viewer's history was read from disk after this page loaded: Home
  /// opened at launch reads it before the app does, and its Continue
  /// Watching / Recent channels rows stayed empty until a trip to the TV
  /// tab (owner, 2026-11-09). Only a new read reloads, never a play
  /// joining History (that would reorder a row under the remote).
  void _historyChanged() {
    if (_playback.historyLoads == _historyLoads) return;
    _historyLoads = _playback.historyLoads;
    if (mounted) unawaited(_load(focusFirst: !_userMoved));
  }

  FocusNode _node(String rowId, int i) =>
      _nodes.putIfAbsent('$rowId#$i', () => FocusNode());

  ScrollController _rowScroll(String rowId) =>
      _rowScrolls.putIfAbsent(rowId, ScrollController.new);

  GlobalKey _rowKey(String rowId) => _rowKeys.putIfAbsent(rowId, GlobalKey.new);

  /// The collections chosen for Home, one row each (Settings > Media Hub
  /// sources > Collections > Show on Home). Read at every load: no fetch.
  List<_HomeRow> _collectionRows() {
    final hub = context.read<ArchiveService?>();
    if (hub == null) return const [];
    return [
      for (final (c, folders) in hub.homeCollections())
        _HomeRow(
          HomeRowKind.collections,
          folders.first.shape == HubTileShape.landscape
              ? _CardShape.wide
              : _CardShape.poster,
          [
            for (final f in folders)
              _HomeItem(
                key: 'col:${c.id}:${f.id}',
                title: f.title,
                subtitle: c.label,
                description: tr('{n} catalogs', {'n': f.sources.length}),
                imageUrl: f.coverUrl,
                backdropUrl: f.backdropUrl,
                focusImageUrl: f.focusUrl,
                titleLogoUrl: f.logoUrl,
                open: (ctx) => Navigator.of(ctx).push(MaterialPageRoute(
                    builder: (_) =>
                        HubFolderScreen(folder: f, collection: c.label))),
                expand: (ctx) => Navigator.of(ctx).push(MaterialPageRoute(
                    builder: (_) => ArchiveCatalogScreen.folder(
                        folder: f, collection: c.label))),
              ),
          ],
          id: 'collection|${c.id}',
          title: c.label,
        ),
    ];
  }

  /// What the Home collection rows show, to reload only when it changes
  /// (the Media Hub notifies on every catalog it loads).
  String _homeCollectionsSig() {
    final hub = context.read<ArchiveService?>();
    if (hub == null) return '';
    return [
      for (final (c, folders) in hub.homeCollections())
        '${c.id}:${folders.map((f) => f.id).join(',')}',
      // Media Hub rows on Home: chosen, or their titles arrived / changed.
      for (final row in hub.homeRows())
        'h:${row.key}:${row.items.length}:${row.items.first.id}:'
            '${row.customTitle ?? ''}',
    ].join('|');
  }

  /// The Media Hub's cached rows are read when it first opens: Home asks for
  /// them once when it shows Media Hub rows (then they refresh behind).
  bool _hubOpened = false;

  /// The Media Hub rows chosen for Home (Media Hub: hold OK on a row's
  /// button > Show on Home, or Customize rows), one row each.
  List<_HomeRow> _hubHomeRows() {
    final hub = context.read<ArchiveService?>();
    if (hub == null) return const [];
    if (!_hubOpened && hub.homeRowKeys.isNotEmpty) {
      _hubOpened = true;
      unawaited(hub.open());
    }
    return [
      for (final row in hub.homeRows())
        _HomeRow(
          HomeRowKind.hubRows,
          _CardShape.poster,
          [
            for (var i = 0; i < row.items.length && i < _hubRowMax; i++)
              _hubItem(row, i),
          ],
          id: 'hub|${row.key}',
          title: hubRowLabel(row),
        ),
    ];
  }

  static const _hubRowMax = 30;

  _HomeItem _hubItem(ArchiveRow row, int i) {
    final meta = row.items[i];
    final source = row.sourceAt(i);
    return _HomeItem(
      key: 'hub:${row.key}:${meta.id}',
      title: meta.name,
      subtitle: meta.year,
      imageUrl: meta.posterUrl,
      backdropUrl: meta.backgroundUrl,
      titleLogoUrl: meta.logoUrl,
      description: meta.description,
      open: (ctx) async {
        if (meta.type == ArchiveType.series) {
          await openArchiveSeries(ctx, source, meta);
        } else {
          await Navigator.of(ctx).push(MaterialPageRoute(
              builder: (_) =>
                  ArchiveDetailScreen(source: source, preview: meta)));
        }
      },
    );
  }

  /// Movies / TV Shows categories chosen for Home, one row each.
  List<_HomeRow> _categoryRows = const [];
  PlaylistManager? _playlists;
  String _categorySig = '';
  int _categoryLoadId = 0;

  Future<void> _loadCategoryRows(PlaylistManager playlist) async {
    final id = ++_categoryLoadId;
    final rows = <_HomeRow>[];
    for (final category in playlist.homeCategories) {
      try {
        final found = await playlist.homeCategoryTitles(category);
        if (found != null) rows.add(_categoryRow(found));
      } catch (e) {
        debugPrint('HomeScreen: category row failed: $e');
      }
    }
    if (!mounted || id != _categoryLoadId) return;
    _categoryRows = [
      for (final r in rows)
        if (r.items.isNotEmpty) r
    ];
  }

  _HomeRow _categoryRow(HomeCategoryTitles found) {
    final rowId = 'cat|${found.category.encoded}';
    return _HomeRow(
      HomeRowKind.iptvRows,
      _CardShape.poster,
      [
        for (final c in found.channels)
          _HomeItem(
            key: '$rowId:${c.id}',
            title: c.name,
            subtitle: c.rating,
            imageUrl: c.posterUrl ?? c.logoUrl,
            backdropUrl: c.anyBackdropUrl,
            open: (ctx) => Navigator.of(ctx).push(MaterialPageRoute(
                builder: (_) => MovieDetailScreen(channel: c))),
          ),
        for (final s in found.series)
          _HomeItem(
            key: '$rowId:${s.id}',
            title: s.name,
            subtitle: s.rating,
            imageUrl: s.posterUrl ?? s.coverUrl,
            backdropUrl: s.anyBackdropUrl,
            open: (ctx) => Navigator.of(ctx).push(MaterialPageRoute(
                builder: (_) => SeriesDetailScreen(series: s))),
          ),
      ],
      id: rowId,
      title: found.label,
    );
  }

  /// A playlist's categories arrived (or one was hidden or locked): only
  /// these rows are read again.
  void _playlistsChanged() {
    final playlist = _playlists;
    if (!mounted ||
        playlist == null ||
        !_rowsConfig.visible.contains(HomeRowKind.iptvRows)) {
      return;
    }
    final sig = playlist.homeCategoriesSig();
    if (sig == _categorySig) return;
    _categorySig = sig;
    unawaited(_loadCategoryRows(playlist).then((_) {
      if (!mounted) return;
      _apply(
          _loadId,
          {for (final row in _rows) row.kind: row},
          focusFirst: false,
          done: !_loading);
    }));
  }

  ArchiveService? _hub;
  String _hubSig = '';

  void _hubChanged() {
    if (!mounted || _loading) return;
    final sig = _homeCollectionsSig();
    if (sig == _hubSig) return;
    _hubSig = sig;
    unawaited(_load());
  }

  // ---------------------------------------------------------------- data --

  /// Today's games show without their channels yet (right after a launch).
  bool _gamesPending = false;

  /// The row with channels asked for by [_matchGames]: it wins over a load's
  /// feed-only one.
  _HomeRow? _lateGames;
  Future<void>? _gamesMatching;
  Timer? _gameRest;

  /// Fills in the channels of [_gamesPending]'s row, in place.
  Future<void> _matchGames() =>
      _gamesMatching ??= _doMatchGames().whenComplete(() {
        _gamesMatching = null;
      });

  Future<void> _doMatchGames() async {
    if (!mounted || !_gamesPending) return;
    StartupJobs.sportsAsked = true;
    final _HomeRow? row;
    try {
      row = await _gamesRow(context.read<StorageService>(),
          context.read<PlaylistManager>(), context.read<EpgService>());
    } catch (e) {
      debugPrint('HomeScreen: game channels failed: $e');
      return;
    }
    if (!mounted || row == null) return;
    _gamesPending = false;
    _lateGames = row;
    final at = _rows.indexWhere((r) => r.kind == HomeRowKind.games);
    if (at < 0 || row.items.isEmpty) return;
    setState(() {
      _rows[at] = row!;
      if (_focused case final f? when f.game != null) {
        _focused = _gameItem(f.key) ?? f;
      }
    });
  }

  _HomeItem? _gameItem(String key) {
    for (final r in _rows) {
      if (r.kind != HomeRowKind.games) continue;
      for (final item in r.items) {
        if (item.key == key) return item;
      }
    }
    return null;
  }

  /// The remote rests on a game whose channel isn't known yet.
  void _noteGameCard(_HomeItem item) {
    _gameRest?.cancel();
    if (!_gamesPending || item.game == null) return;
    final armedAt = DateTime.now();
    // Only the remote: Home focusing its first card by itself asks nothing.
    if (armedAt.difference(_lastNavKeyAt) > const Duration(milliseconds: 500)) {
      return;
    }
    _gameRest = Timer(const Duration(milliseconds: 600), () async {
      if (!mounted || _focused?.key != item.key) return;
      await _matchGames();
      // Still there: the mini player starts, as if the card had just taken
      // the focus with its channel known.
      if (!mounted || _inProfiles || _lastKeyAt.isAfter(armedAt)) return;
      final fresh = _gameItem(item.key);
      if (fresh != null && _focused?.key == item.key) {
        _scheduleMini(fresh, byKey: false);
      }
    });
  }

  void _launchSettled() {
    if (!StartupJobs.settled.value || !_gamesPending) return;
    unawaited(StartupJobs.run('homeGames', _matchGames));
  }

  Future<void> _load({bool focusFirst = false}) async {
    final id = ++_loadId;
    _lateGames = null;
    final storage = context.read<StorageService>();
    final playlist = context.read<PlaylistManager>();
    final epg = context.read<EpgService>();
    final prefs = context.read<AppPreferences>();
    final visible = _rowsConfig.visible;

    // The quick rows first, so the page is never empty while the guide /
    // catalog queries run.
    final quick = <HomeRowKind, _HomeRow?>{
      ..._continueRows(),
      if (visible.contains(HomeRowKind.recentChannels))
        HomeRowKind.recentChannels: _recentRow(epg),
      if (visible.contains(HomeRowKind.recordings))
        HomeRowKind.recordings: _recordingsRow(),
      if (visible.contains(HomeRowKind.watchList))
        HomeRowKind.watchList: _watchListRow(storage),
      if (visible.contains(HomeRowKind.favourites))
        HomeRowKind.favourites: _favouritesRow(epg, playlist, prefs),
    };
    _apply(id, quick, focusFirst: focusFirst, done: false);

    final slow = <HomeRowKind, _HomeRow?>{...quick};
    // Each slow row shows as soon as it's ready (they used to wait for one
    // another), and Today's games twice: straight from the scores feed,
    // then with their channels — matching waits for the whole live list
    // (owner, 2026-11-05: the game cards took seconds to appear).
    void arrived(HomeRowKind kind, _HomeRow? row) {
      slow[kind] = row;
      _apply(id, slow, focusFirst: focusFirst, done: false);
    }

    await Future.wait(<Future<void>>[
      // At launch the live lists load after the UI shows (the TV tab asks
      // for them): Home opened then had no Favourite channels until a trip
      // to the TV tab (owner, 2026-11-09). Already loaded = at once.
      if (visible.contains(HomeRowKind.favourites))
        playlist.ensureLiveChannelsLoaded().then((_) => arrived(
            HomeRowKind.favourites, _favouritesRow(epg, playlist, prefs))),
      if (visible.contains(HomeRowKind.games))
        () async {
          arrived(HomeRowKind.games,
              await _gamesRow(storage, playlist, epg, match: false));
          // Right after a launch the channels wait: matching reads the whole
          // guide (39 s on a Fire Stick). They come when the remote rests on
          // a game, on OK, or once the launch has settled.
          if (StartupJobs.launching && !StartupJobs.sportsAsked) {
            if (id == _loadId) _gamesPending = true;
            return;
          }
          final matched = await _gamesRow(storage, playlist, epg);
          if (id == _loadId) _gamesPending = false;
          arrived(HomeRowKind.games, matched);
        }(),
      // The recordings list is read from disk once per run (main.dart
      // starts it a little after launch): Home opened first waits for it.
      if (visible.contains(HomeRowKind.recordings))
        RecordingService.instance.init().then((_) async {
          // Apple TV / iPhone: the network folder's recordings.
          if (RecordingService.homeFromNetwork) await _loadNetRecordings();
          arrived(HomeRowKind.recordings, _recordingsRow());
        }),
      if (visible.contains(HomeRowKind.newMovies))
        _newMoviesRow(playlist).then((r) => arrived(HomeRowKind.newMovies, r)),
      if (visible.contains(HomeRowKind.newShows))
        _newShowsRow(playlist).then((r) => arrived(HomeRowKind.newShows, r)),
      if (visible.contains(HomeRowKind.iptvRows))
        _loadCategoryRows(playlist).then((_) =>
            _apply(id, slow, focusFirst: focusFirst, done: false)),
    ].map((f) => f.catchError((Object e, StackTrace st) {
          // The first frames of the stack say which row and which call:
          // "RangeError (length) 0..5440: 40600" (LOG-NDQPJU) had no origin.
          final where = st.toString().split('\n').take(6).join(' | ');
          debugPrint('HomeScreen: row failed: $e [$where]');
          return null;
        })));
    _apply(id, slow, focusFirst: focusFirst, done: true);
  }

  void _apply(int id, Map<HomeRowKind, _HomeRow?> byKind,
      {required bool focusFirst, required bool done}) {
    if (!mounted || id != _loadId) return;
    final hadFocus = _rows.isNotEmpty;
    final previous =
        _rows.isEmpty ? null : _rows[_row.clamp(0, _rows.length - 1)].id;
    setState(() {
      _rows = [
        for (final k in _rowsConfig.visible)
          if (k == HomeRowKind.collections)
            ..._collectionRows()
          else if (k == HomeRowKind.hubRows)
            ..._hubHomeRows()
          else if (k == HomeRowKind.iptvRows)
            ..._categoryRows
          else if ((k == HomeRowKind.games
                  ? _lateGames ?? byKind[k]
                  : byKind[k])
              case final r? when r.items.isNotEmpty)
            r,
      ];
      _loading = !done;
      // Keep the selector on the same row when a slower row appears above.
      final keep =
          previous == null ? -1 : _rows.indexWhere((r) => r.id == previous);
      _row = keep >= 0
          ? keep
          : _row.clamp(0, _rows.isEmpty ? 0 : _rows.length - 1);
      // A collection tile taken off Home leaves the hero.
      if (_focused?.key case final key?
          when key.startsWith('col:') ||
              key.startsWith('hub:') ||
              key.startsWith('cat|')) {
        final key = _focused!.key;
        if (!_rows.any((r) => r.items.any((it) => it.key == key))) {
          _focused = null;
        }
      }
      if (_focused == null && _rows.isNotEmpty) {
        _focused = _rows[_row].items.first;
      }
    });
    if (focusFirst && done && hadFocus && !_userMoved && _rows.isNotEmpty) {
      _row = 0;
      _focused = _rows.first.items.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _userMoved) return;
        // What's New on Home: the page opens on the spotlight (Netflix's).
        _spotlightOn ? _focusSpotlight() : _focusCard(0, 0);
      });
    } else if (focusFirst && !hadFocus && _rows.isNotEmpty) {
      // The profiles strip only held the remote because no row was there
      // yet (the launch, see below): the first row takes it once it comes.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && (!_inProfiles || !_userMoved)) {
          if (_spotlightOn && !_userMoved) {
            _focusSpotlight();
          } else {
            _focusCard(_row, _cardIndex[_rows[_row].id] ?? 0);
          }
        }
      });
    } else if (focusFirst && _rows.isEmpty && !_inProfiles) {
      // Nothing to show yet (slow rows still loading, or none at all): the
      // remote needs a target, so the profiles strip takes it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _rows.isEmpty) _focusProfiles();
      });
    }
  }

  /// Home's Continue Watching rows by kind (null = no such row now).
  /// Settings > Appearance > Home > Continue Watching: **One row** (the
  /// default, the look before 2026-12-06 and the owner's pick, 2026-12-08)
  /// or the playlists' and Media Hub's apart (Critical, Discord,
  /// 2026-12-06). One row keeps both rows' saved settings: it holds the
  /// playlists' cards when Continue Watching is shown and the Media Hub's
  /// when its row is shown (a hidden one's cards stay out), and sits in
  /// Continue Watching's place, else in the Media Hub row's.
  Map<HomeRowKind, _HomeRow?> _continueRows() {
    final visible = _rowsConfig.visible;
    final playlists = visible.contains(HomeRowKind.continueWatching);
    final hub = visible.contains(HomeRowKind.hubContinue);
    if (context.read<AppPreferences>().homeContinueApart) {
      return {
        HomeRowKind.continueWatching:
            playlists ? _continueRow(HomeRowKind.continueWatching) : null,
        HomeRowKind.hubContinue: hub
            ? _continueRow(HomeRowKind.hubContinue, playlists: false, hub: true)
            : null,
      };
    }
    final kind =
        playlists ? HomeRowKind.continueWatching : HomeRowKind.hubContinue;
    return {
      HomeRowKind.continueWatching: null,
      HomeRowKind.hubContinue: null,
      if (playlists || hub)
        kind: _continueRow(kind, playlists: playlists, hub: hub),
    };
  }

  /// Continue Watching cards: the playlists' movies and episodes and / or
  /// Media Hub's (add-ons, debrid, Jellyfin / Emby), in play order.
  _HomeRow? _continueRow(HomeRowKind kind,
      {bool playlists = true, bool hub = false}) {
    final playback = context.read<PlaybackService>();
    final storage = context.read<StorageService>();
    final archive = context.read<ArchiveService>();
    final alerts = _episodeAlerts;
    final now = DateTime.now();
    final cards = <_HomeItem>[];
    // The cards themselves come from continueWatchingEntries (shared with
    // the AI apps' watched tool): same titles, same order.
    for (final e in continueWatchingEntries(
        playback: playback,
        storage: storage,
        archive: archive,
        alerts: alerts,
        playlists: playlists,
        hub: hub,
        now: now)) {
      if (cards.length >= 20) break;
      final notice = e.notice;
      final airs = e.airs == null ? null : _airsIn(e.airs!, now);
      switch (e.kind) {
        case ContinueKind.episode:
          final c = e.channel!;
          final series = XtreamSeries(
            seriesId: c.seriesId!,
            playlistId: c.playlistId,
            name: c.seriesName ?? c.name,
            categoryId: '',
            coverUrl: c.seriesCoverUrl,
          );
          final showKey = FollowedShow.iptvKey(c.playlistId, c.seriesId!);
          cards.add(_HomeItem(
            key: 'cw:${c.id}',
            removeFromHistory: () async {
              if (notice != null) await alerts?.dismiss(showKey);
              await playback.removeFromHistory(c);
            },
            title: e.title,
            subtitle: notice != null
                ? _noticeLine(notice)
                : !e.finished
                    ? c.name
                    : e.nextCode != null
                        ? tr('Next: {p}', {'p': e.nextCode!})
                        : (c.seriesName ?? c.name),
            description: notice?.episodeTitle,
            tag: notice != null ? tr('NEW') : airs,
            tagHighlight: notice != null,
            imageUrl: c.backdropUrl ?? c.seriesCoverUrl ?? c.logoUrl,
            backdropUrl: c.backdropUrl,
            progress: e.progress,
            // A new episode is on the show page; this one is the old one.
            // A finished one: OK opens the show page at the next one.
            resume: notice == null && !e.finished ? c : null,
            open: (ctx) => Navigator.of(ctx).push(MaterialPageRoute(
                builder: (_) => SeriesDetailScreen(series: series))),
            details: (ctx) => Navigator.of(ctx).push(MaterialPageRoute(
                builder: (_) => SeriesDetailScreen(series: series))),
          ));
        case ContinueKind.movie:
          final c = e.channel!;
          cards.add(_HomeItem(
            key: 'cw:${c.id}',
            removeFromHistory: () => playback.removeFromHistory(c),
            title: c.name,
            subtitle: tr('Movie'),
            imageUrl: c.backdropUrl ?? c.posterUrl ?? c.logoUrl,
            backdropUrl: c.backdropUrl,
            progress: e.progress,
            resume: c,
            open: (ctx) => Navigator.of(ctx).push(MaterialPageRoute(
                builder: (_) => MovieDetailScreen(channel: c))),
            details: (ctx) => Navigator.of(ctx).push(MaterialPageRoute(
                builder: (_) => MovieDetailScreen(channel: c))),
          ));
        case ContinueKind.trackerMovie:
          final c = e.channel!;
          cards.add(_HomeItem(
            key: 'cw:${c.id}',
            removeFromHistory: () =>
                TrackerSync.instance.hidePausedMovie(storage, c.id),
            title: c.name,
            subtitle: tr('Movie'),
            imageUrl: c.backdropUrl ?? c.posterUrl ?? c.logoUrl,
            backdropUrl: c.backdropUrl,
            progress: e.progress,
            resume: c,
            open: (ctx) => Navigator.of(ctx).push(MaterialPageRoute(
                builder: (_) => MovieDetailScreen(channel: c))),
            details: (ctx) => Navigator.of(ctx).push(MaterialPageRoute(
                builder: (_) => MovieDetailScreen(channel: c))),
          ));
        case ContinueKind.hub:
          final entry = e.hub!;
          final source = entry.source, meta = entry.meta;
          final showKey = FollowedShow.hubKey(source.manifestUrl, meta.id);
          final followed = e.followed;
          cards.add(_HomeItem(
            key: 'hub:${source.key}:${meta.id}',
            removeFromHistory: () async {
              if (notice != null) await alerts?.dismiss(showKey);
              await archive.removeFromHistory(source, meta);
            },
            title: meta.name,
            subtitle: notice != null
                ? _noticeLine(notice)
                : entry.episodeLabel.isNotEmpty
                    ? entry.episodeLabel
                    : source.name,
            tag: notice != null ? tr('NEW') : airs,
            tagHighlight: notice != null,
            imageUrl: meta.backgroundUrl ?? meta.posterUrl,
            backdropUrl: meta.backgroundUrl,
            description: notice?.episodeTitle ?? meta.description,
            progress: e.progress,
            // The new episode is on the show's page (opening it reads the
            // notice); resuming would play the old one.
            open: followed != null
                ? (ctx) => _openFollowed(ctx, followed)
                : (ctx) => openArchiveContinuation(ctx, entry),
            // The title's own page, as from its row (a followed show with a
            // new episode: OK already opens it).
            details: (ctx) => openArchiveTitlePage(ctx, source, meta),
          ));
        case ContinueKind.notice:
          final n = notice!, show = e.followed!;
          cards.add(_HomeItem(
            key: 'ne:${n.showKey}',
            title: n.title,
            subtitle: _noticeLine(n),
            description: n.episodeTitle,
            imageUrl: show.backdropUrl ?? show.posterUrl,
            backdropUrl: show.backdropUrl,
            tag: tr('NEW'),
            tagHighlight: true,
            removeLabel: 'Dismiss',
            removeFromHistory: () => alerts!.dismiss(n.showKey),
            open: (ctx) => _openFollowed(ctx, show),
          ));
      }
    }
    return _HomeRow(kind, _CardShape.wide, cards);
  }

  /// "S1 E3 is available" / "3 new episodes - S1 E3 is available".
  static String _noticeLine(EpisodeNotice n) => n.count > 1
      ? tr('{count} new episodes - {code} is available',
          {'count': '${n.count}', 'code': n.code})
      : tr('{code} is available', {'code': n.code});

  static String _airsIn(DateTime date, DateTime now) {
    final days = DateTime(date.year, date.month, date.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
    if (days <= 0) return tr('Airs today');
    if (days == 1) return tr('Airs tomorrow');
    return tr('Airs in {count} days', {'count': '$days'});
  }

  Future<void> _openFollowed(BuildContext ctx, FollowedShow show) async {
    if (!show.isMediaHub) {
      final playlistId = show.playlistId, seriesId = show.seriesId;
      if (playlistId == null || seriesId == null) return;
      await Navigator.of(ctx).push(MaterialPageRoute(
          builder: (_) => SeriesDetailScreen(
              series: XtreamSeries(
                  seriesId: seriesId,
                  playlistId: playlistId,
                  name: show.title,
                  categoryId: show.categoryId ?? '',
                  coverUrl: show.posterUrl,
                  backdropUrl: show.backdropUrl,
                  tmdbId: show.tmdbId))));
      return;
    }
    final hub = ctx.read<ArchiveService>();
    ArchiveSource? source;
    for (final s in hub.sources) {
      if (s.manifestUrl == show.sourceUrl) source = s;
    }
    final meta = show.meta == null ? null : ArchiveMeta.fromJson(show.meta!);
    if (source == null || meta == null) {
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
          content: Text(tr("This show's Media Hub source was removed."))));
      return;
    }
    await openArchiveSeries(ctx, source, meta);
  }

  /// A Media Hub title on the watch list, through its source.
  Future<void> _openHubTitle(BuildContext ctx, HubTitle title) async {
    ArchiveSource? source;
    for (final s in ctx.read<ArchiveService>().enabledSources) {
      if (s.manifestUrl == title.sourceUrl) source = s;
    }
    if (source == null) {
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
          content:
              Text(tr("This title's Media Hub source is not available."))));
      return;
    }
    if (title.meta.type == ArchiveType.series) {
      await openArchiveSeries(ctx, source, title.meta);
    } else {
      await Navigator.of(ctx).push(MaterialPageRoute(
          builder: (_) =>
              ArchiveDetailScreen(source: source!, preview: title.meta)));
    }
  }

  _HomeItem _channelItem(Channel c, EpgService epg, String prefix) {
    final now = epg.getCurrentProgram(c.epgId);
    return _HomeItem(
      key: '$prefix:${c.id}',
      removeFromHistory: prefix == 'rc'
          ? () => context.read<PlaybackService>().removeFromHistory(c)
          : null,
      title: c.name,
      subtitle: now?.title ?? c.group,
      imageUrl: c.logoUrl,
      logoUrl: c.logoUrl,
      programme: now,
      live: true,
      preview: c,
      open: (ctx) => _playChannel(ctx, c),
    );
  }

  /// The rows were changed on another page (the setup walkthrough).
  void _rowsEdited() {
    if (!mounted) return;
    _rowsConfig = HomeRows.load(context.read<StorageService>());
    unawaited(_load());
  }

  /// Vesper AI / AI apps changed the watch list (maybe from the phone).
  void _watchListChanged() {
    if (mounted) unawaited(_load());
  }

  /// The viewer's watch list (Vesper AI's `watchlist` tool fills it). Done
  /// titles (hold OK > Mark as done) come last, with a check.
  _HomeRow? _watchListRow(StorageService storage) {
    final list = WatchList.instance;
    return _HomeRow(HomeRowKind.watchList, _CardShape.poster, [
      for (final i in list.load(storage).take(40))
        _HomeItem(
          key: 'wl:${i.id}',
          title: i.title,
          subtitle: i.note,
          imageUrl: i.posterUrl,
          backdropUrl: i.backdropUrl,
          removeFromHistory: () => list.remove(storage, i.id),
          removeLabel: 'Remove from watch list',
          done: i.isDone,
          toggleDone: () => list.setDone(storage, i.id, !i.isDone),
          // A Media Hub title still to come / just out (hub_title_order).
          tag: i.isDone ? null : i.hub?.meta.releaseTag?.label,
          tagHighlight: i.hub?.meta.releaseTag == HubReleaseTag.isNew,
          preview: (i.channel?.isLive ?? false) ? i.channel : null,
          open: (ctx) {
            if (i.hub case final h?) return _openHubTitle(ctx, h);
            if (i.series case final s?) {
              return Navigator.of(ctx).push(MaterialPageRoute(
                  builder: (_) => SeriesDetailScreen(series: s)));
            }
            final c = i.channel!;
            if (c.isLive) return _playChannel(ctx, c);
            return Navigator.of(ctx).push(MaterialPageRoute(
                builder: (_) => MovieDetailScreen(channel: c)));
          },
        ),
    ]);
  }

  _HomeRow? _recentRow(EpgService epg) {
    final seen = <String>{};
    final live = [
      for (final c in context.read<PlaybackService>().recentlyPlayed)
        if (c.isLive && seen.add(c.id)) c,
    ];
    return _HomeRow(HomeRowKind.recentChannels, _CardShape.wide,
        [for (final c in live.take(20)) _channelItem(c, epg, 'rc')]);
  }

  /// Settings > Appearance > Home > Recent recordings (Android, off by
  /// default): this device's recordings, newest first. One still recording
  /// shows with its REC cue; delete is only for a finished one.
  _HomeRow? _recordingsRow() {
    if (RecordingService.homeFromNetwork) return _networkRecordingsRow();
    final service = RecordingService.instance;
    return _HomeRow(HomeRowKind.recordings, _CardShape.wide, [
      for (final r in RecordingService.recentForHome(service.items))
        _HomeItem(
          key: 'rec:${r.id}',
          title: r.isChannel
              ? (r.program.isEmpty ? r.channelName : r.program)
              : r.title,
          subtitle: [
            if (r.channelName.isNotEmpty) r.channelName,
            TimeFormat.dayTime(r.startAt),
          ].join(' · '),
          description: r.isChannel ? null : r.league,
          recording: r,
          removeFromHistory:
              r.state == RecState.recording ? null : () => service.delete(r),
          removeLabel: 'Delete recording',
          open: (ctx) => playRecording(ctx, r),
        ),
    ]);
  }

  /// Apple TV / iPhone: what another device recorded into the network
  /// folder (the Recordings tab's "On the network folder"), newest first.
  /// OK plays it from the share, as the Recordings tab does.
  _HomeRow? _networkRecordingsRow() =>
      _HomeRow(HomeRowKind.recordings, _CardShape.wide, [
        for (final f in _netRecordings)
          _HomeItem(
            key: 'netrec:${f.path}',
            title: f.title,
            subtitle: [
              if (f.group.isNotEmpty) f.group,
              TimeFormat.dayTime(f.date),
            ].join(' · '),
            recording: RecordingService.networkCardEntry(f),
            open: (ctx) => playDownloadChannel(ctx, f.toChannel()),
          ),
      ]);

  List<NetworkFile> _netRecordings = const [];

  Future<void> _loadNetRecordings() async {
    _netRecordings = await RecordingService.instance.networkRecentForHome();
  }

  /// What the Recent recordings row lists (ids and states): the recorder's
  /// progress notifies every few seconds, the row only reloads on a change.
  String _recentRecordingsSig() => [
        for (final r
            in RecordingService.recentForHome(RecordingService.instance.items))
          '${r.id}:${r.state.name}',
      ].join(',');
  String _recordingsSig = '';

  void _recordingsChanged() {
    if (!mounted || !_rowsConfig.visible.contains(HomeRowKind.recordings)) {
      return;
    }
    final sig = _recentRecordingsSig();
    if (sig == _recordingsSig) return;
    _recordingsSig = sig;
    final rows = <HomeRowKind, _HomeRow?>{
      for (final row in _rows) row.kind: row,
      HomeRowKind.recordings: _recordingsRow(),
    };
    _apply(_loadId, rows, focusFirst: false, done: !_loading);
  }

  _HomeRow? _favouritesRow(
      EpgService epg, PlaylistManager playlist, AppPreferences prefs) {
    final channels = playlist.orderedFavoriteLiveChannels(
        mixPlaylists: prefs.mixFavoritePlaylists);
    return _HomeRow(HomeRowKind.favourites, _CardShape.wide,
        [for (final c in channels.take(30)) _channelItem(c, epg, 'fav')]);
  }

  /// [match] false: the cards without channels yet (see [_load]); a tap
  /// then opens Sports Trak, like a game no channel carries.
  Future<_HomeRow?> _gamesRow(
      StorageService storage, PlaylistManager playlist, EpgService epg,
      {bool match = true}) async {
    final games = await MultiviewSports.todaysGames(
        storage: storage, playlist: playlist, epg: epg, match: match);
    final hideScores = storage.getSportsHideScores();
    return _HomeRow(HomeRowKind.games, _CardShape.wide, [
      for (final g in games.take(20))
        _HomeItem(
          key: 'game:${g.game.id}',
          title: g.game.title,
          subtitle: g.matches.isEmpty
              ? g.game.league.name
              : '${g.game.league.name} · ${g.matches.first.channel.name}',
          live: g.game.state == GameState.live,
          game: g.game,
          // Only a game on now: an upcoming one's channel shows another show.
          preview: g.matches.isEmpty || g.game.state != GameState.live
              ? null
              : g.matches.first.channel,
          description: hideScores ? null : _scoreLine(g.game),
          open: (ctx) async {
            if (g.matches.isEmpty) {
              await Navigator.of(ctx).push(
                  MaterialPageRoute(builder: (_) => const SportsScreen()));
            } else {
              await MultiviewSports.rememberPick(
                  storage, g.game, g.matches.first.channel);
              if (ctx.mounted) await _playChannel(ctx, g.matches.first.channel);
            }
          },
        ),
    ]);
  }

  Future<_HomeRow?> _newMoviesRow(PlaylistManager playlist) async {
    final movies = await playlist.whatsNewVod(limit: 20);
    return _HomeRow(HomeRowKind.newMovies, _CardShape.poster, [
      for (final c in movies)
        _HomeItem(
          key: 'nm:${c.id}',
          title: c.name,
          subtitle: c.rating,
          imageUrl: c.posterUrl ?? c.logoUrl,
          backdropUrl: c.anyBackdropUrl,
          open: (ctx) => Navigator.of(ctx).push(
              MaterialPageRoute(builder: (_) => MovieDetailScreen(channel: c))),
        ),
    ]);
  }

  Future<_HomeRow?> _newShowsRow(PlaylistManager playlist) async {
    final shows = await playlist.whatsNewSeries(limit: 20);
    return _HomeRow(HomeRowKind.newShows, _CardShape.poster, [
      for (final s in shows)
        _HomeItem(
          key: 'ns:${s.id}',
          title: s.name,
          subtitle: s.rating,
          imageUrl: s.posterUrl ?? s.coverUrl,
          backdropUrl: s.anyBackdropUrl,
          open: (ctx) => Navigator.of(ctx).push(
              MaterialPageRoute(builder: (_) => SeriesDetailScreen(series: s))),
        ),
    ]);
  }

  static String? _scoreLine(SportsGame g) {
    if (g.state == GameState.pre) return null;
    final a = g.first.score, b = g.second.score;
    if (a == null || b == null) return null;
    return '${g.first.abbreviation} $a – $b ${g.second.abbreviation}';
  }

  /// Plays [c] full screen (Windows: its own player), like the live list.
  /// The mini player's stream goes full screen as it is (no reconnect) and
  /// Back returns it there.
  static Future<void> _playChannel(BuildContext context, Channel c) async {
    if (usesMediaKit) {
      final mini = DesktopMiniPlayer.instance;
      final session = mini.channel.value?.id == c.id ? mini.take() : null;
      if (session == null) mini.clear();
      await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => DesktopPlayerScreen(
              channel: c,
              existingPlayer: session?.$1,
              existingController: session?.$2)));
      return;
    }
    final playback = context.read<PlaybackService>();
    // Settings > Playback > Player: automatic external player.
    if (await ExternalPlayer.instance.handOff(c)) return;
    // OK is a real pick: a highlight play hasn't joined History yet.
    if (playback.currentChannel?.id == c.id) {
      unawaited(playback.recordWatched(c));
    }
    // Awaited: PlayerScreen's own play() must find it current (see
    // TvHomeScreen._selectChannel).
    await playback.play(c);
    if (!context.mounted) return;
    // Grows out of the mini player when the native surface draws it.
    await Navigator.of(context)
        .push(PlayerGlideRoute.open(playback, (_) => PlayerScreen(channel: c)));
  }

  /// The remote moved: a live card it rests on plays in the mini player
  /// (see [_miniDelay]).
  bool _noteKey(KeyEvent event) {
    if (event is KeyUpEvent) return false;
    final now = DateTime.now();
    _lastKeyAt = now;
    if (_navKeys.contains(event.logicalKey)) _lastNavKeyAt = now;
    // Focus left on the page itself (no card): no key reaches _onKey and
    // the remote looks dead (owner, 2026-11-11, back from a collection).
    // The first arrow / OK puts it back on the card.
    if (event is KeyDownEvent &&
        (_navKeys.contains(event.logicalKey) ||
            event.logicalKey == LogicalKeyboardKey.select ||
            event.logicalKey == LogicalKeyboardKey.enter) &&
        mounted &&
        ModalRoute.of(context)?.isCurrent == true &&
        !_focusOnHome()) {
      _restoreFocus();
      return true;
    }
    return false;
  }

  /// The selector's row and card from the card that really has the focus
  /// (nodes are keyed `rowId#index`): the arrows always move from there.
  void _syncFromFocus() {
    for (final e in _nodes.entries) {
      if (!e.value.hasPrimaryFocus) continue;
      final hash = e.key.lastIndexOf('#');
      final id = e.key.substring(0, hash);
      final i = int.tryParse(e.key.substring(hash + 1));
      final r = _rows.indexWhere((x) => x.id == id);
      if (r >= 0 && i != null) {
        _row = r;
        _cardIndex[id] = i;
        if (_inProfiles) setState(() => _inProfiles = false);
      }
      return;
    }
  }

  /// The remote's focus is on one of this page's cards or profiles.
  bool _focusOnHome() {
    final f = FocusManager.instance.primaryFocus;
    if (f == null || f is FocusScopeNode || f == _emptyFocus) {
      return f == _emptyFocus && _rows.isEmpty;
    }
    final ctx = f.context;
    return ctx != null &&
        ctx.mounted &&
        ctx.findAncestorStateOfType<_HomeScreenState>() == this;
  }

  /// The card the selector was on (or the profiles strip).
  void _restoreFocus() {
    if (!mounted) return;
    if (_inProfiles || _rows.isEmpty) {
      _focusProfiles(_inProfiles ? _profileIndex : null);
    } else {
      final r = _row.clamp(0, _rows.length - 1);
      _focusCard(r, _cardIndex[_rows[r].id] ?? 0);
    }
  }

  /// Back on Home from a page it opened: Flutter's own focus restoration
  /// can leave the focus on the page's scope instead of the card.
  void _refocusAfterReturn() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (!_focusOnHome()) _restoreFocus();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// [item] took the focus: restarts the mini player's wait. Only with
  /// Settings > Interface > Guide > Preview on highlight on (owner,
  /// 2026-11-10: a user with it off still got previews while scrolling
  /// Home); off, OK (or Play/Pause) on a card plays it.
  void _scheduleMini(_HomeItem item, {bool byKey = true}) {
    _miniTimer?.cancel();
    _miniTimer = null;
    final channel = item.preview;
    if (channel == null ||
        TvPip.instance.isActive ||
        !HomeScreen.showsMiniPlayer(context) ||
        !context.read<AppPreferences>().guideFocusPreview) {
      return;
    }
    final armedAt = DateTime.now();
    if (byKey &&
        armedAt.difference(_lastNavKeyAt) > const Duration(milliseconds: 500)) {
      return;
    }
    _miniTimer = Timer(_miniDelay, () {
      _miniTimer = null;
      // Any key since (OK, Back, a hold) = the remote didn't rest here.
      if (_lastKeyAt.isAfter(armedAt)) return;
      if (!mounted || _inProfiles || _focused?.key != item.key) return;
      if (_miniOff) {
        if (_miniChannelId() == null) return;
        _miniOff = false;
      }
      unawaited(_miniPlay(channel));
    });
  }

  /// Plays [channel] in the mini player; false when it can't (a recording
  /// holds the account's only connection, or Home is covered).
  Future<bool> _miniPlay(Channel channel) async {
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    final playback = context.read<PlaybackService>();
    if (usesMediaKitTarget) {
      final mini = DesktopMiniPlayer.instance;
      if (mini.channel.value?.id == channel.id) return true;
      mini.play(channel);
      unawaited(context.read<StorageService>().setLastChannelId(channel.id));
      _recordAfterWatching(playback, channel,
          () => DesktopMiniPlayer.instance.channel.value?.id == channel.id);
      return true;
    }
    if (playback.liveChannel?.id == channel.id) return true;
    // A recording holds this account's only connection: OK asks Stop
    // recording / Cancel first, a highlight never pops that up.
    final profiles = context.read<PlaylistManager>().profiles;
    if (RecordingService.instance.conflictFor(channel, profiles) != null) {
      return false;
    }
    _recordAfterWatching(
        playback, channel, () => playback.currentChannel?.id == channel.id);
    await playback.play(channel, recordHistory: false);
    return true;
  }

  /// History for a mini player play once it has played [_miniHistoryAfter]
  /// (still playing then, mini player or full screen).
  void _recordAfterWatching(
      PlaybackService playback, Channel channel, bool Function() stillPlaying) {
    _miniHistory?.cancel();
    _miniHistory = Timer(_miniHistoryAfter, () {
      _miniHistory = null;
      if (stillPlaying()) unawaited(playback.recordWatched(channel));
    });
  }

  static final _playKeys = {
    LogicalKeyboardKey.mediaPlayPause,
    LogicalKeyboardKey.mediaPlay,
    LogicalKeyboardKey.mediaPause,
    LogicalKeyboardKey.mediaStop,
  };

  /// The remote's Play/Pause (owner, 2026-11-09: a way to turn the mini
  /// player off that isn't Back, which leaves Home): turns it off
  /// whatever card the remote is on (owner, 2026-11-10: OK plays a card,
  /// Play/Pause turns it off). With nothing playing, it plays the live card
  /// the remote is on. Stop always stops.
  void _onPlayKey(LogicalKeyboardKey key) {
    _miniTimer?.cancel();
    _miniTimer = null;
    final card = _inProfiles ? null : _focused?.preview;
    final playing = _miniChannelId();
    if (key != LogicalKeyboardKey.mediaStop &&
        card != null &&
        playing == null) {
      debugPrint('HomeMini: Play/Pause plays ${card.name}');
      _miniOff = false;
      unawaited(_miniPlay(card));
    } else {
      debugPrint('HomeMini: Play/Pause turns the mini player off '
          '(${playing == null ? 'nothing playing' : 'was playing'}, '
          '${card == null ? 'not on a live card' : 'on ${card.name}'})');
      unawaited(_stopMini());
    }
  }

  /// A remote button set to Play/Pause or Stop (Settings > Remote
  /// buttons) does what the remote's own key does on Home.
  bool _onRemoteAction(String action) {
    if (!mounted || !HomeScreen.showsMiniPlayer(context)) return false;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    _onPlayKey(action == 'stop'
        ? LogicalKeyboardKey.mediaStop
        : LogicalKeyboardKey.mediaPlayPause);
    return true;
  }

  /// The live channel the mini player shows, if any.
  String? _miniChannelId() {
    if (usesMediaKitTarget) return DesktopMiniPlayer.instance.channel.value?.id;
    final playback = context.read<PlaybackService>();
    final channel = playback.currentChannel;
    if (channel == null || (!channel.isLive && playback.catchup == null)) {
      return null;
    }
    return playback.liveChannel?.id;
  }

  /// The mini player button of a phone on its side. Off stops its channel
  /// (like Stop mini player) and Home parks a playing channel again, as with
  /// Settings > Mini player on Home, the same switch; on lets the next
  /// channel play in it (back from full screen).
  void _setPhoneMini(bool on) {
    if (on) {
      _miniOff = false;
    } else {
      unawaited(_stopMini());
    }
    context.read<AppPreferences>().setHomeMiniPlayer(on);
  }

  /// Turns the mini player off: its channel stops and highlights stay
  /// quiet until OK or Play/Pause plays a card ([_miniOff]).
  Future<void> _stopMini() async {
    _miniOff = true;
    _miniHistory?.cancel();
    _miniHistory = null;
    if (_miniChannelId() == null) return;
    if (usesMediaKitTarget) {
      DesktopMiniPlayer.instance.clear();
      return;
    }
    final playback = context.read<PlaybackService>();
    if (playback.isFullscreenActive) return;
    await playback.stop();
  }

  /// A movie, show or Media Hub title opened from Home: the mini player's
  /// channel stops, as on entering Movies / TV Shows, and stays resumable
  /// (see TvHomeScreen._parkLiveChannel). Android only.
  Future<void> _parkMini() async {
    if (usesMediaKitTarget) return;
    final playback = context.read<PlaybackService>();
    // In the PiP window: it keeps floating.
    if (TvPip.instance.floats(playback.controller)) return;
    final channel = playback.currentChannel;
    final resumeTo = playback.catchup?.live ?? channel;
    if (channel == null ||
        playback.isFullscreenActive ||
        (!channel.isLive && playback.catchup == null)) {
      return;
    }
    await playback.stop();
    playback.setPendingResumeChannel(resumeTo);
  }

  Future<void> _open(_HomeItem item) async {
    _miniTimer?.cancel();
    if (item.game != null && _gamesPending) {
      // OK before the channels came: find them first.
      final pressedAt = DateTime.now();
      final looking = tr('Looking for the channel…');
      TopNotice.show(looking, duration: const Duration(seconds: 60));
      await _matchGames();
      TopNotice.hide(looking);
      // Moved on or left meanwhile: nothing opens under the viewer.
      if (!mounted ||
          _lastKeyAt.isAfter(pressedAt) ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      item = _gameItem(item.key) ?? item;
    }
    // OK on a live card plays it in the mini player, OK on the card it
    // plays opens it full screen, like the TV guide's preview (owner,
    // 2026-11-10). No mini player (phones, switched off) = full screen.
    final channel = item.preview;
    if (channel != null &&
        HomeScreen.showsMiniPlayer(context) &&
        _miniChannelId() != channel.id) {
      _miniOff = false;
      // A recording on the account's only connection: full screen asks.
      if (await _miniPlay(channel)) return;
      if (!mounted) return;
    }
    if (item.preview == null && item.game == null) await _parkMini();
    if (!mounted) return;
    await item.open(context);
    // Back on Home: what was watched moves to the front of its rows.
    if (mounted) {
      _refocusAfterReturn();
      unawaited(_load().then((_) {
        if (mounted) _refocusAfterReturn();
      }));
      _hubProgressRefresh?.cancel();
      _hubProgressRefresh = Timer(const Duration(milliseconds: 600), () {
        if (mounted) unawaited(_load());
      });
    }
  }

  // --------------------------------------------------------------- focus --

  /// [usual] less what Home's tallest row needs to show whole in
  /// [available] (the hero + rows area); 0 = no room for a hero at all.
  double _heroHeightIn(double usual, double available) {
    // Row title (10 + 8 + text) + the poster zoomed 1.08 + its title (and
    // a wide row's subtitle) + a little air.
    double need(PosterLook look) =>
        38 +
        150.0 * look.scale * look.heightFactor * 1.04 +
        (look.showTitles ? 48 : 20) +
        8;
    return PosterLook.fitBanner(
        usual: usual,
        available: available,
        need: need(PosterLook.current),
        standardNeed: need(PosterLook.standard),
        hideBelow: 72);
  }

  double _extent(_CardShape s) =>
      (s == _CardShape.poster ? _posterW : _wideW) + _gap;

  void _focusCard(int r, int i) {
    if (_rows.isEmpty) return;
    _spotUp.value = false;
    r = r.clamp(0, _rows.length - 1);
    final row = _rows[r];
    i = i.clamp(0, row.items.length - 1);
    _row = r;
    // Leaving the profiles shrinks the strip: the card's onFocus only
    // rebuilds the page while _inProfiles is still true, so do it here.
    if (_inProfiles) setState(() => _inProfiles = false);
    final c = _rowScrolls[row.id];
    if (c != null && c.hasClients) {
      final pos = c.position;
      final ext = _extent(row.shape);
      final start = i * ext;
      double? to;
      if (start - ext < pos.pixels) {
        to = start - ext;
      } else if (start + 2 * ext > pos.pixels + pos.viewportDimension) {
        to = start + 2 * ext - pos.viewportDimension;
      }
      if (to != null) c.jumpTo(to.clamp(0.0, pos.maxScrollExtent));
    }
    final ctx = _rowKey(row.id).currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, alignment: 0.0, duration: Duration.zero);
    }
    _focusWhenBuilt(_node(row.id, i));
  }

  void _focusWhenBuilt(FocusNode node, [int framesLeft = 4]) {
    if (node.context != null) {
      node.requestFocus();
    } else if (framesLeft > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusWhenBuilt(node, framesLeft - 1);
      });
    }
  }

  /// Home shows What's New's spotlight: the switch on, a Media Hub that
  /// offers it (a stream add-on, not a kids profile), titles loaded and no
  /// channel in the mini player (owner, 2026-11-29: "If a mini player start
  /// it can disappear").
  bool get _spotlightOn =>
      context.read<AppPreferences>().homeWhatsNew &&
      _spotItems.isNotEmpty &&
      _hub?.whatsNewSource != null &&
      _miniChannelId() == null;

  /// What's New on Home on a phone: phone-sized, at the top of the page.
  Widget _phoneSpotlight(double width, double pad) => Padding(
        padding: EdgeInsets.fromLTRB(pad, 4, pad, 12),
        child: FocusScope(
          node: _spotScope,
          child: HubSpotlight(
            items: _spotItems,
            height: ((width - 2 * pad) * 0.8).clamp(240.0, 340.0),
            compact: true,
            playFocusNode: _spotPlay,
            onOpen: _openSpotlight,
            onPlay: _playSpotlight,
            findTrailer:
                CardTrailer.canFindForSlides ? _spotlightTrailer : null,
            trailerFor: CardTrailer.slideCanHave,
          ),
        ),
      );

  /// Films and shows taking turns, today's pick (asked again the next day).
  void _loadSpotlight() {
    final hub = _hub;
    final today = HubDigitalReleases.dayOf();
    if (_spotAsked == today ||
        hub == null ||
        !context.read<AppPreferences>().homeWhatsNew ||
        hub.whatsNewSource == null) {
      return;
    }
    _spotAsked = today;
    () async {
      final movies = await hub.whatsNewSlides(ArchiveType.movie);
      final shows = await hub.whatsNewSlides(ArchiveType.series);
      final mixed = <ArchiveMeta>[];
      for (var i = 0;
          i < math.max(movies.length, shows.length) &&
              mixed.length < HubSpotlight.maxSlides;
          i++) {
        if (i < movies.length) mixed.add(movies[i]);
        if (i < shows.length && mixed.length < HubSpotlight.maxSlides) {
          mixed.add(shows[i]);
        }
      }
      if (!mounted || mixed.isEmpty) return;
      setState(() => _spotItems = mixed);
      // Came after the first row took the remote: the spotlight takes it
      // while nobody has moved yet (Home opens on it).
      if (!_userMoved && !_inProfiles && _spotlightOn) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_userMoved) _focusSpotlight();
        });
      }
    }();
  }

  void _focusSpotlight() {
    _spotUp.value = true;
    // Always a rebuild: build decides whether the slideshow is there
    // (`spotOn`), and it may be stale. The mini player stopping (Play/Pause)
    // doesn't rebuild Home, so the slideshow was never built and Up from the
    // first row went nowhere.
    setState(() => _inProfiles = false);
    if (_pageScroll.hasClients) _pageScroll.jumpTo(0);
    _focusWhenBuilt(_spotPlay);
  }

  /// Play/Pause on the slideshow: the slide's trailer file.
  Future<Uri?> _spotlightTrailer(ArchiveMeta meta) async {
    final source = _hub?.whatsNewSource;
    if (source == null) return null;
    return CardTrailer.findForSlide(context, meta, source);
  }

  /// More info: the title's page (a show's page lists its episodes).
  Future<void> _openSpotlight(ArchiveMeta meta) async {
    final source = _hub?.whatsNewSource;
    if (source == null) return;
    if (meta.type == ArchiveType.series) {
      await openArchiveSeries(context, source, meta);
    } else {
      await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ArchiveDetailScreen(source: source, preview: meta)));
    }
  }

  /// Play: a film's best stream (the picker as on its page); a show opens
  /// its page (no episode to start yet).
  void _playSpotlight(ArchiveMeta meta) {
    final source = _hub?.whatsNewSource;
    if (source == null) return;
    if (meta.type == ArchiveType.series) {
      unawaited(_openSpotlight(meta));
    } else {
      unawaited(playArchiveTitle(context, source: source, meta: meta));
    }
  }

  void _focusProfiles([int? index]) {
    if (context.read<AppPreferences>().hideProfiles) {
      if (_inProfiles) setState(() => _inProfiles = false);
      if (_rows.isEmpty) {
        _emptyFocus.requestFocus();
      } else {
        _focusCard(0, _cardIndex[_rows.first.id] ?? 0);
      }
      return;
    }
    final count = context.read<ViewerProfileService>().shownProfiles.length;
    // The gear only by Left (or coming back from Settings): a plain return
    // to the row lands on the profile in use.
    _profileIndex =
        (index ?? _activeProfileIndex())
            .clamp(_musicShown ? -2 : (_gearShown ? -1 : 0), count);
    setState(() => _inProfiles = true);
    if (_pageScroll.hasClients) _pageScroll.jumpTo(0);
    _focusWhenBuilt(_profileIndex == -2
        ? _musicNode
        : _profileIndex < 0
            ? _settingsNode
            : _profileIndex == count
            ? _addProfileNode
            : _profileNode(_profileIndex));
  }

  int _activeProfileIndex() {
    final viewers = context.read<ViewerProfileService>();
    final i = viewers.shownProfiles.indexWhere((p) => p.id == viewers.active.id);
    return i < 0 ? 0 : i;
  }

  FocusNode _profileNode(int i) {
    while (_profileNodes.length <= i) {
      _profileNodes.add(FocusNode(debugLabel: 'home profile $i'));
    }
    return _profileNodes[i];
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape || key == LogicalKeyboardKey.goBack) {
      if (event is KeyDownEvent) Navigator.of(context).maybePop();
      return KeyEventResult.handled;
    }
    // On the What's New slideshow or Home's pill the cards below aren't what
    // the remote is on: Play / Play-Pause there opened (or played in the mini
    // player) the card left focused in the rows. On the slideshow they press
    // its focused button, as OK does; on the pill they do nothing.
    if (_playKeys.contains(key) &&
        (_spotScope.hasFocus || _pillScope.hasFocus)) {
      if (event is KeyDownEvent &&
          _spotScope.hasFocus &&
          (key == LogicalKeyboardKey.mediaPlayPause ||
              key == LogicalKeyboardKey.mediaPlay)) {
        final button = FocusManager.instance.primaryFocus?.context;
        debugPrint('HomeMini: Play/Pause on the slideshow presses its '
            'focused button');
        if (button != null) Actions.maybeInvoke(button, const ActivateIntent());
      }
      return KeyEventResult.handled;
    }
    if (_playKeys.contains(key) && HomeScreen.showsMiniPlayer(context)) {
      if (event is KeyDownEvent) _onPlayKey(key);
      return KeyEventResult.handled;
    }
    // No mini player on Home (switched off, as on the owner's Apple TV):
    // Play / Play-Pause plays the card the remote is on, as OK does (1067,
    // live log: the presses reached Home and did nothing).
    if ((key == LogicalKeyboardKey.mediaPlayPause ||
            key == LogicalKeyboardKey.mediaPlay) &&
        !_inProfiles &&
        _focused != null) {
      if (event is KeyDownEvent) {
        final item = _focused!;
        debugPrint('HomeMini: Play/Pause opens ${item.title} '
            '(no mini player on Home)');
        unawaited(_open(item));
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      _userMoved = true;
    }
    if (_spotScope.hasFocus) {
      // Left on Play stays, like a row's first card; the spotlight moves its
      // own slides and Up / Down; Play <-> More info is the usual traversal.
      if (key == LogicalKeyboardKey.arrowLeft && _spotPlay.hasFocus) {
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (_inProfiles) {
      final count = context.read<ViewerProfileService>().shownProfiles.length;
      if (key == LogicalKeyboardKey.arrowRight) {
        if (_profileIndex < count) _focusProfiles(_profileIndex + 1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowLeft) {
        // First profile -> the Settings gear -> V-Musik; Left again still
        // leads to the tabs column.
        if (_profileIndex > 0 ||
            (_profileIndex == 0 && _gearShown) ||
            (_profileIndex == -1 && _musicShown)) {
          _focusProfiles(_profileIndex - 1);
        } else {
          Navigator.of(context).maybePop();
        }
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowDown) {
        if (_spotlightOn) {
          _focusSpotlight();
        } else if (_rows.isNotEmpty) {
          _focusCard(0, _cardIndex[_rows.first.id] ?? 0);
        }
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp) {
        _focusPill();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (_rows.isEmpty) {
      if (key == LogicalKeyboardKey.arrowUp) _focusPill();
      if (key == LogicalKeyboardKey.arrowLeft) Navigator.of(context).maybePop();
      if ([
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.arrowDown
      ].contains(key)) {
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    _syncFromFocus();
    final row = _rows[_row.clamp(0, _rows.length - 1)];
    final i = _cardIndex[row.id] ?? 0;
    if (key == LogicalKeyboardKey.arrowDown) {
      if (_row < _rows.length - 1) {
        _focusCard(_row + 1, _cardIndex[_rows[_row + 1].id] ?? 0);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      if (_row > 0) {
        _focusCard(_row - 1, _cardIndex[_rows[_row - 1].id] ?? 0);
      } else if (_spotlightOn) {
        _focusSpotlight();
      } else if (!(context.read<AppPreferences>().hideProfiles &&
          _focusPill())) {
        _focusProfiles();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      if (i < row.items.length - 1) _focusCard(_row, i + 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      // First card of a row: stay. Left there kept dropping out of Home to
      // the IPTV home (owner, 2026-11-05); Back, or Up to the profiles
      // strip then Left, still leaves.
      if (i > 0) _focusCard(_row, i - 1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // ------------------------------------------------------------ profiles --

  void _onProfileFocus(int i) {
    if (!_inProfiles || _profileIndex != i) {
      setState(() {
        _inProfiles = true;
        _profileIndex = i;
      });
    }
  }

  Future<void> _switchProfile(ViewerProfile p) async {
    final viewers = context.read<ViewerProfileService>();
    if (p.id == viewers.active.id) {
      if (_rows.isNotEmpty) _focusCard(0, 0);
      return;
    }
    setState(() => _switching = true);
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    final switched = await viewers.switchTo(context, p.id);
    if (!mounted) return;
    if (switched) {
      _rowsConfig = HomeRows.load(context.read<StorageService>());
      _cardIndex.clear();
      _focused = null;
      _row = 0;
      _rows = const [];
      _loading = true;
      for (final c in _rowScrolls.values) {
        if (c.hasClients) c.jumpTo(0);
      }
      unawaited(_loadWallpaper());
      unawaited(_load());
    }
    setState(() => _switching = false);
    _focusProfiles();
  }

  Future<void> _manageProfiles() async {
    final viewers = context.read<ViewerProfileService>();
    if (!await viewers.requireUnlock(context) || !mounted) return;
    final id = await Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const AddProfileScreen()));
    if (mounted) {
      final index = viewers.shownProfiles.indexWhere((p) => p.id == id);
      _focusProfiles(index < 0 ? null : index);
    }
  }

  Future<void> _editProfile(ViewerProfile profile) async {
    await openProfileEditor(context, profile.id);
    if (mounted) _focusProfiles();
  }

  /// The gear: Settings, behind the same PIN gate as every other way in.
  Future<void> _openSettings() async {
    final viewers = context.read<ViewerProfileService>();
    if (!await viewers.requireUnlock(context) || !mounted) return;
    await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const SettingsMenuScreen()));
    if (mounted) _focusProfiles(-1);
  }

  /// The V-Musik button: music opens over Home (a channel in the mini
  /// player is parked first, as for a movie; starting a song stops a live
  /// channel by itself, `MusicPlayer.stopVideo`). Back lands on the button.
  Future<void> _openMusic() async {
    if (context.read<AppPreferences>().musicTabHidden) return;
    await _parkMini();
    if (!mounted) return;
    await openMusic(context);
    if (mounted) _focusProfiles(-2);
  }

  // ---------------------------------------------------------- row editing --

  Future<void> _rowMenu(HomeRowKind kind,
      [_HomeItem? item, _HomeRow? homeRow]) async {
    final storage = context.read<StorageService>();
    final viewer = storage.getActiveViewerId();
    final shown = _rowsConfig.visible;
    final i = shown.indexOf(kind);
    // The mini player's off switch for remotes without Play/Pause; first,
    // so a hold then OK turns it off.
    final stopMini =
        HomeScreen.showsMiniPlayer(context) && _miniChannelId() != null;
    final onHomeRow = homeRow != null &&
        (kind == HomeRowKind.collections ||
            kind == HomeRowKind.hubRows ||
            kind == HomeRowKind.iptvRows);
    final recording = item?.recording;
    final firstFree = !stopMini &&
        recording == null &&
        item?.details == null &&
        item?.removeFromHistory == null &&
        item?.toggleDone == null &&
        item?.expand == null &&
        !onHomeRow;
    // A channel card (not a game's) or a Continue Watching movie / episode:
    // Open in external player (Android).
    final channel = item?.game == null ? (item?.resume ?? item?.preview) : null;
    // Phones: the card's channel / movie / episode on a TV (Play on TV).
    final tvItem = channel == null
        ? null
        : PlayOnTvItems.channel(context.read<PlaylistManager>(), channel);
    final choice = await showGlassMenu<String>(
      context: context,
      builder: (context) => GlassMenuDialog(
        title: Text(homeRow?.title ?? tr(kind.title)),
        children: [
          // A Recent recordings card: Play first (then Delete recording).
          if (recording != null)
            TvDialogOption(
              autofocus: !stopMini,
              onPressed: () => Navigator.of(context).pop('play'),
              child: Text(tr('Play')),
            ),
          // A Continue Watching card: its title page first.
          if (item?.details != null)
            TvDialogOption(
              autofocus: !stopMini,
              onPressed: () => Navigator.of(context).pop('details'),
              child: Text(tr('Details')),
            ),
          if (item?.expand != null)
            TvDialogOption(
              autofocus: !stopMini,
              onPressed: () => Navigator.of(context).pop('expand'),
              child: Text(tr('Expand collection')),
            ),
          if (onHomeRow)
            TvDialogOption(
              autofocus: !stopMini && item?.expand == null,
              onPressed: () => Navigator.of(context).pop('unhome'),
              child: Text(tr('Remove from Home')),
            ),
          if (stopMini)
            TvDialogOption(
              autofocus: true,
              onPressed: () => Navigator.of(context).pop('stopmini'),
              child: Text(tr('Stop mini player')),
            ),
          // A watch list title: done first, so hold then OK ticks it.
          if (item?.toggleDone != null)
            TvDialogOption(
              autofocus: !stopMini,
              onPressed: () => Navigator.of(context).pop('done'),
              child: Text(
                  item!.done ? tr('Mark as not done') : tr('Mark as done')),
            ),
          if (item?.removeFromHistory != null)
            TvDialogOption(
              autofocus: !stopMini &&
                  recording == null &&
                  item?.toggleDone == null &&
                  item?.details == null,
              onPressed: () => Navigator.of(context).pop('remove'),
              child: Text(tr(item!.removeLabel)),
            ),
          if (playOnTvOption(context, tvItem, 'tv') case final option?) option,
          ...externalPlayerOptions(context, channel, 'external'),
          if (i > 0)
            TvDialogOption(
              autofocus: firstFree,
              onPressed: () => Navigator.of(context).pop('up'),
              child: Text(tr('Move row up')),
            ),
          if (i < shown.length - 1)
            TvDialogOption(
              autofocus: i == 0 && firstFree,
              onPressed: () => Navigator.of(context).pop('down'),
              child: Text(tr('Move row down')),
            ),
          TvDialogOption(
            autofocus: shown.length == 1 && firstFree,
            onPressed: () => Navigator.of(context).pop('hide'),
            child: Text(tr('Hide this row')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('edit'),
            child: Text(tr('Edit Home rows…')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Cancel')),
          ),
        ],
      ),
    );
    if (!mounted || choice == null || storage.getActiveViewerId() != viewer) {
      return;
    }
    if (choice == 'stopmini') {
      _miniTimer?.cancel();
      await _stopMini();
      return;
    }
    if (choice == 'play' && item != null) {
      await _open(item);
      return;
    }
    if (choice == 'details' && item?.details != null) {
      // Opens its page like OK on a title does: a title played from here
      // takes the mini player's place.
      await _parkMini();
      if (!mounted) return;
      await item!.details!(context);
      // Back on Home: the card again, its progress read afresh.
      if (mounted) {
        _refocusAfterReturn();
        unawaited(_load().then((_) {
          if (mounted) _refocusAfterReturn();
        }));
      }
      return;
    }
    if (choice == 'external' && channel != null) {
      _miniTimer?.cancel();
      await openInExternalPlayer(context, channel);
      return;
    }
    if (choice == 'tv' && tvItem != null && channel != null) {
      // A Continue Watching card goes on where it was left.
      final at = channel.isLive ? 0 : storage.getLastPosition(channel.id);
      await showPlayOnTvSheet(context, tvItem, positionMs: at > 0 ? at : null);
      return;
    }
    if (choice == 'expand') {
      // Like opening the tile's page: a title played from the grid takes
      // the mini player's place.
      await _parkMini();
      if (!mounted) return;
      await item?.expand?.call(context);
      // Same return as after a tile's page (focus on the card again).
      if (mounted) _refocusAfterReturn();
      return;
    }
    if (choice == 'unhome') {
      final id = homeRow?.id ?? '';
      // A category's row needs no Media Hub.
      final hub = context.read<ArchiveService?>();
      if (id.startsWith('collection|') && hub != null) {
        await hub.setCollectionOnHome(
            id.substring('collection|'.length), false);
      } else if (id.startsWith('hub|') && hub != null) {
        await hub.setRowOnHome(id.substring('hub|'.length), false);
      } else if (id.startsWith('cat|')) {
        final playlist = context.read<PlaylistManager>();
        if (HomeCategory.decode(id.substring('cat|'.length))
            case final category?) {
          await playlist.setCategoryOnHome(category, false);
        }
        _categoryRows = [
          for (final r in _categoryRows)
            if (r.id != id) r
        ];
        _categorySig = playlist.homeCategoriesSig();
      }
      if (!mounted) return;
      _focused = null;
      await _load();
      if (mounted && _rows.isNotEmpty) _focusCard(0, 0);
      return;
    }
    if (choice == 'remove' || choice == 'done') {
      // Done moves the title to the end of the row: the selector stays on
      // its place, now the next title, like after a removal.
      await (choice == 'done' ? item?.toggleDone : item?.removeFromHistory)
          ?.call();
      if (!mounted || storage.getActiveViewerId() != viewer) return;
      _focused = null;
      // _load paints the quick history rows before fetching games/catalogs.
      // Restore remote focus on that first frame, without waiting on a feed.
      unawaited(_load());
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || storage.getActiveViewerId() != viewer) return;
        if (_rows.isEmpty) {
          _focusProfiles();
        } else {
          final id = homeRow?.id ?? kind.id;
          final row = _rows.indexWhere((r) => r.id == id);
          _focusCard(row < 0 ? 0 : row, _cardIndex[id] ?? 0);
        }
      });
      return;
    }
    switch (choice) {
      case 'up' || 'down':
        _rowsConfig.move(kind, choice == 'up' ? -1 : 1);
      case 'hide':
        _rowsConfig.setHidden(kind, true);
        // One Continue Watching row holds both kinds' cards: hiding it
        // hides both.
        if (!context.read<AppPreferences>().homeContinueApart &&
            (kind == HomeRowKind.continueWatching ||
                kind == HomeRowKind.hubContinue)) {
          _rowsConfig
            ..setHidden(HomeRowKind.continueWatching, true)
            ..setHidden(HomeRowKind.hubContinue, true);
        }
      case 'edit':
        await _editRows();
        return;
    }
    await _saveRows(keep: choice == 'hide' ? null : kind);
  }

  /// Every row with a switch (a hidden row comes back from here).
  Future<void> _editRows() async {
    await showGlassMenu<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => GlassMenuDialog(
          title: Text(tr('Home rows')),
          children: [
            for (final (n, k) in _rowsConfig.offered.indexed)
              TvDialogOption(
                autofocus: n == 0,
                onPressed: () => setDialog(() =>
                    _rowsConfig.setHidden(k, !_rowsConfig.hidden.contains(k))),
                child: Row(children: [
                  Icon(
                      _rowsConfig.hidden.contains(k)
                          ? Icons.check_box_outline_blank
                          : Icons.check_box,
                      size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text(tr(k.title))),
                ]),
              ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr('Done')),
            ),
          ],
        ),
      ),
    );
    if (mounted) await _saveRows();
  }

  Future<void> _saveRows({HomeRowKind? keep}) async {
    await _rowsConfig.save(context.read<StorageService>());
    if (!mounted) return;
    await _load();
    if (!mounted || _rows.isEmpty) return;
    final r = keep == null ? 0 : _rows.indexWhere((x) => x.kind == keep);
    _focusCard(r < 0 ? 0 : r,
        keep == null || r < 0 ? 0 : (_cardIndex[_rows[r].id] ?? 0));
  }

  // --------------------------------------------------------------- build --

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<AppPreferences>();
    final hideProfiles = prefs.hideProfiles;
    final scheme = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);
    // Profiles + hero stay put; only the rows scroll under them.
    final heroHeight = (size.height * 0.34).clamp(150.0, 380.0);
    // A portrait phone has no hero (owner, 2026-11-13): it took half the
    // screen, a tap opens a card at once anyway and there's no mini player.
    // Only the wallpaper stays behind the rows.
    final portraitPhone = size.width < 600 && size.height > size.width;
    // A phone either way up. On its side too: no hero, everything tucked to
    // the top like portrait; the mini player moves into the profiles row with
    // a button to turn it off / on (owner, 2026-11-13: the hero took half the
    // screen, the rows sat at the bottom, and a phone had no way to turn the
    // mini player off: its Settings switch is hidden on phones). Under 500: a
    // TV box is 540 (1080p at 2x), a phone on its side 360-430.
    final phone = portraitPhone ||
        (!prefs.isTelevision && !isDesktopTarget && size.shortestSide < 500);
    final pad = phone ? _phonePad : _sidePad;
    final phoneMini =
        phone && !portraitPhone && size.width >= HomeScreen.miniPlayerMinWidth
            ? _PhoneMini(on: prefs.homeMiniPlayer, onChanged: _setPhoneMini)
            : null;
    // 16:9 in the hero's right side, its room kept even while nothing
    // plays (the hero text doesn't jump when a channel starts).
    final mini =
        prefs.homeMiniPlayer && size.width >= HomeScreen.miniPlayerMinWidth;
    _gearShown =
        !hideProfiles && phoneMini == null && widget.phoneHeader == null;
    _musicShown = _gearShown && !prefs.musicTabHidden;
    _loadSpotlight();
    final spotOn = !phone && _spotlightOn;
    // Bigger than the Media Hub's: it IS the top of Home while it's up
    // (owner's 1085 photo: "needs to be bigger and take over the score
    // behind it").
    final spotHeight = (size.height * 0.58).clamp(240.0, 620.0);
    // Frost theme (utils/frost_look.dart): the glow or the wallpaper behind
    // the glass, never the focused card's colours; never with OLED black.
    // Phones too since 2026-12-17 (owner: "frost over the selected home
    // wallpaper").
    final frost = prefs.frostTheme && !prefs.oledBlack;
    // Deep blue (utils/deep_blue.dart): the night sky under the cards' art
    // and the wallpaper, in place of black.
    final deepBlue = prefs.deepBlueOn;
    // Inside the TV home (a phone's Home tab): its own full-screen sky is
    // under this page already. A second one sized to this box didn't line
    // up with it: a darker rectangle with edges behind the header (owner's
    // phone, 2026-12-19).
    final ownSky = deepBlue && !widget.embedded;
    return Scaffold(
      backgroundColor:
          deepBlue && widget.embedded ? Colors.transparent : Colors.black,
      body: DeepBlue(
        on: deepBlue,
        child: FrostScope(
        on: frost,
        child: Focus(
        focusNode: _emptyFocus,
        canRequestFocus: hideProfiles && _rows.isEmpty,
        skipTraversal: true,
        onKeyEvent: _onKey,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Its own layer: a live card's glow animates 600 ms per step.
            if (frost)
              RepaintBoundary(
                child: FrostBackdrop(
                    primary: prefs.palette.primary,
                    secondary: prefs.palette.secondary),
              )
            else ...[
            if (ownSky) const DeepBlueBackdrop(),
            RepaintBoundary(
              child: ListenableBuilder(
                listenable: Listenable.merge([_focusTick, _spotUp]),
                builder: (_, __) => _Backdrop(
                    item: phone || (spotOn && _spotUp.value) ? null : _focused,
                    wallpaper: _wallpaper,
                    // A cut, not a crossfade, while the mini player's video
                    // plays on the native surface: two full-screen pictures
                    // fading for 450 ms per step, on top of the video's
                    // memory traffic, gave half-drawn frames on the
                    // Homatics (owner photos, +782).
                    cut: NativeVideoSurface.active && _miniChannelId() != null),
              ),
            ),
            ],
            AnimatedOpacity(
              opacity: _switching ? 0 : 1,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              // Below the phone's status bar / notch: the profile cards sat
              // on the clock (owner, 2026-11-02). The backdrop stays full
              // screen behind it.
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_pill case final pill?)
                      // Top pill, slides away: folded while the remote is
                      // below it (still built, so Up reaches it).
                      ClipRect(
                        child: AnimatedAlign(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          heightFactor: pill.slides && !_pillFocused ? 0 : 1,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                            child: Center(
                              child: TvTopPill(
                                items: pill.items(context),
                                scope: _pillScope,
                                trailing: pill.trailing,
                                slotWidth: prefs.compactUi
                                    ? 64
                                    : (prefs.largeUi ? 84 : 72),
                                onDown: _leavePill,
                                onFocusChange: (has) {
                                  if (has != _pillFocused) {
                                    setState(() => _pillFocused = has);
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (phoneMini != null)
                      Row(children: [
                        Expanded(
                          child: hideProfiles
                              ? const SizedBox.shrink()
                              : _ProfilesStrip(
                                  compact: true,
                                  showBack: needsBackArrow && !widget.embedded,
                                  nodes: _profileNode,
                                  addNode: _addProfileNode,
                                  onPick: _switchProfile,
                                  onEdit: _editProfile,
                                  onAdd: _manageProfiles,
                                  onFocus: _onProfileFocus,
                                ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(8, 6, pad, 4),
                          child: phoneMini,
                        ),
                      ])
                    else ...[
                      if (hideProfiles && (isDesktop || size.width >= 800))
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 6),
                          child: Row(children: [
                            if (needsBackArrow && !widget.embedded)
                              ExcludeFocus(
                                  child: IconButton(
                                tooltip: tr('Back'),
                                icon: const Icon(Icons.arrow_back,
                                    color: Colors.white),
                                onPressed: () =>
                                    Navigator.of(context).maybePop(),
                              )),
                            const Spacer(),
                            if (size.width >= 800) const _HomeClock(),
                          ]),
                        ),
                      if (widget.phoneHeader case final actions?)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 0, 4),
                          child: Row(children: [
                            Text(tr('Home'),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600)),
                            Expanded(
                              child: hideProfiles
                                  ? const SizedBox.shrink()
                                  : _ProfilesStrip(
                                      inline: true,
                                      compact: true,
                                      nodes: _profileNode,
                                      addNode: _addProfileNode,
                                      onPick: _switchProfile,
                                      onEdit: _editProfile,
                                      onAdd: _manageProfiles,
                                      onFocus: _onProfileFocus,
                                    ),
                            ),
                            actions,
                          ]),
                        )
                      else if (!hideProfiles)
                        _ProfilesStrip(
                          compact: !_inProfiles,
                          showBack: needsBackArrow && !widget.embedded,
                          nodes: _profileNode,
                          settingsNode: _settingsNode,
                          onSettings: _openSettings,
                          musicNode: _musicShown ? _musicNode : null,
                          onMusic: _openMusic,
                          addNode: _addProfileNode,
                          onPick: _switchProfile,
                          onEdit: _editProfile,
                          onAdd: _manageProfiles,
                          onFocus: _onProfileFocus,
                        ),
                    ],
                    Expanded(
                      child: LayoutBuilder(builder: (context, box) {
                        // The slideshow takes what the top pill and the
                        // profiles leave (the profiles grow while the
                        // remote is on them or the pill): at 58 % beside
                        // both, Home overflowed a 540 high TV by ~50 px
                        // and the rows had no room. A row's worth stays.
                        final spot = math.min(
                            spotHeight, math.max(200.0, box.maxHeight - 150));
                        // Big poster look cards (owner, 2026-12-12: 150 %
                        // on a 960 x 540 box): the hero gives up what a
                        // focused row needs (its title, the card zoomed and
                        // the title under it). Under 72 px: no hero.
                        final hero = _heroHeightIn(heroHeight, box.maxHeight);
                        final heroMiniHeight = math.max(0.0, hero - 16);
                        final heroMiniWidth = math.min(
                            heroMiniHeight * 16 / 9, size.width * 0.38);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!phone)
                              ValueListenableBuilder<bool>(
                                valueListenable: _spotUp,
                                builder: (context, up, _) => spotOn && up
                                    // Full width: Home's top while it's up.
                                    ? SizedBox(
                                        height: spot,
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              _sidePad, 8, _sidePad, 12),
                                          child: FocusScope(
                                            node: _spotScope,
                                            child: HubSpotlight(
                                              items: _spotItems,
                                              height: spot - 20,
                                              playFocusNode: _spotPlay,
                                              onUp: () {
                                                if (context
                                                    .read<AppPreferences>()
                                                    .hideProfiles) {
                                                  _focusPill();
                                                } else {
                                                  _focusProfiles();
                                                }
                                              },
                                              onDown: () {
                                                if (_rows.isNotEmpty) {
                                                  _focusCard(
                                                      0,
                                                      _cardIndex[
                                                              _rows.first.id] ??
                                                          0);
                                                }
                                              },
                                              onOpen: _openSpotlight,
                                              onPlay: _playSpotlight,
                                              // Play/Pause: the slide's
                                              // trailer (owner, 2026-11-30).
                                              findTrailer:
                                                  CardTrailer.canFindForSlides
                                                      ? _spotlightTrailer
                                                      : null,
                                              trailerFor:
                                                  CardTrailer.slideCanHave,
                                            ),
                                          ),
                                        ),
                                      )
                                    : SizedBox(
                                        key: const ValueKey('home-hero'),
                                        height: hero,
                                        child: hero == 0
                                            ? null
                                            : Row(children: [
                                          Expanded(
                                              child:
                                                  ValueListenableBuilder<int>(
                                                      valueListenable:
                                                          _focusTick,
                                                      builder: (_, __, ___) =>
                                                          _Hero(
                                                              item: _focused,
                                                              scheme: scheme,
                                                              slim: hero <
                                                                  heroHeight -
                                                                      20))),
                                          if (mini)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      0, 8, _sidePad, 8),
                                              child: ValueListenableBuilder<
                                                      int>(
                                                  valueListenable: _focusTick,
                                                  builder: (_, __, ___) =>
                                                      _MiniPlayer(
                                                          width: heroMiniWidth,
                                                          height:
                                                              heroMiniHeight,
                                                          focusedChannelId:
                                                              _focused?.preview
                                                                  ?.id)),
                                            ),
                                        ]),
                                      ),
                              ),
                            Expanded(
                              child: SingleChildScrollView(
                                controller: _pageScroll,
                                // + a frosted tab bar's height (phones): the
                                // last row scrolls up above the pill.
                                padding: EdgeInsets.only(
                                    bottom: 40 + PhonePillInset.of(context)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (_rows.isEmpty)
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: pad, vertical: 24),
                                        child: _loading
                                            ? const SizedBox(
                                                width: 28,
                                                height: 28,
                                                child:
                                                    CircularProgressIndicator(
                                                        strokeWidth: 2.5))
                                            : Text(
                                                tr(
                                                    'Nothing here yet. Watch a channel, a movie or a show and it shows up on Home.'),
                                                style: const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 16)),
                                      ),
                                    // A phone: What's New on Home is the
                                    // first thing in the page and scrolls
                                    // away with it (owner, 2026-12-01).
                                    if (phone && _spotlightOn)
                                      _phoneSpotlight(size.width, pad),
                                    for (var r = 0; r < _rows.length; r++)
                                      _buildRow(r, scheme, pad),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      )),
    );
  }

  Widget _buildRow(int r, ColorScheme scheme, double pad) {
    final row = _rows[r];
    final poster = row.shape == _CardShape.poster;
    final w = poster ? _posterW : _wideW;
    final h = poster ? _posterH : _wideH;
    final look = PosterLook.current;
    return Column(
      key: _rowKey(row.id),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(pad, 10, pad, 8),
          child: ValueListenableBuilder<int>(
            valueListenable: _focusTick,
            builder: (_, __, child) => AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 180),
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                  color: !_inProfiles && r == _row
                      ? scheme.primary
                      : Colors.white),
              child: child!,
            ),
            child: Text(row.title ?? tr(row.kind.title)),
          ),
        ),
        SizedBox(
          // Room for the focused card's zoom and its title underneath.
          height: h + (look.showTitles ? 48 : 20),
          child: ListView.builder(
            controller: _rowScroll(row.id),
            scrollDirection: Axis.horizontal,
            // The first card's left edge lines up with the row's title.
            padding: EdgeInsets.symmetric(horizontal: pad - _gap / 2),
            itemExtent: w + _gap,
            clipBehavior: Clip.none,
            itemCount: row.items.length,
            itemBuilder: (_, i) {
              final item = row.items[i];
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: _gap / 2),
                child: _HomeCard(
                  item: item,
                  width: w,
                  height: h,
                  poster: poster,
                  radius: look.radius,
                  showTitle: look.showTitles,
                  focusNode: _node(row.id, i),
                  onTap: () => _open(item),
                  onHold: () => _rowMenu(row.kind, item, row),
                  onFocus: () {
                    // The row's place now, by its id: a card can still hold
                    // an older build's index (Home under a page isn't laid
                    // out, and Back restores the focus before it is), and
                    // Left / Right then moved in the row under it (owner's
                    // photo, +726: row 2 New episodes, focus on Disney).
                    final now = _rows.indexWhere((x) => x.id == row.id);
                    final at = now >= 0 ? now : r;
                    final current = now >= 0 && i < _rows[now].items.length
                        ? _rows[now].items[i]
                        : item;
                    _cardIndex[row.id] = i;
                    _scheduleMini(current);
                    _noteGameCard(current);
                    if (identical(_focused, current) &&
                        _row == at &&
                        !_inProfiles) {
                      return;
                    }
                    // Leaving the profiles changes the page (the strip
                    // shrinks); a step between cards only the listeners.
                    if (_inProfiles) {
                      setState(() {
                        _row = at;
                        _inProfiles = false;
                        _focused = current;
                      });
                      return;
                    }
                    _row = at;
                    _focused = current;
                    _focusTick.value++;
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Full-screen art of the focused card, cross-faded, darkened toward the
/// rows and the left edge so text always reads.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.item, this.wallpaper, this.cut = false});
  final _HomeItem? item;

  /// Switch the art at once (see the caller).
  final bool cut;

  /// The viewer's Home wallpaper: behind any card without art of its own,
  /// in place of a live channel's glow (owner, 2026-11-10).
  final Uint8List? wallpaper;

  @override
  Widget build(BuildContext context) {
    final item = this.item;
    final url = item?.backdropUrl;
    final game = item?.game;
    final size = MediaQuery.sizeOf(context);
    final teamGame = game != null && game.league.kind == SportsKind.team;
    final art = url != null && url.isNotEmpty;
    final wall = !teamGame && !art ? wallpaper : null;
    final glow = !teamGame && !art && wall == null && (item?.live ?? false);
    final Widget child;
    if (teamGame) {
      child = _GameBackdrop(key: ValueKey('game:${game.id}'), game: game);
    } else if (art) {
      child = Align(
        key: ValueKey(url),
        alignment: Alignment.topRight,
        child: FractionallySizedBox(
          widthFactor: 0.75,
          heightFactor: 0.7,
          alignment: Alignment.topRight,
          child: HdNetworkImage(
            url: url,
            kind: ImageKind.backdrop,
            decodeWidth: (size.width * 0.75).round(),
            errorWidget: (_) => const SizedBox.shrink(),
          ),
        ),
      );
    } else if (wall != null) {
      child = Image.memory(
        wall,
        key: ValueKey(wall),
        fit: BoxFit.cover,
        width: size.width,
        height: size.height,
        cacheWidth: HdNetworkImage.screenDecodeWidth(context, size.width),
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    } else if (glow) {
      // One key for every channel: the glow morphs from one channel's
      // colours to the next instead of fading out and in.
      child = _ChannelGlow(key: const ValueKey('glow'), logoUrl: item!.logoUrl);
    } else {
      child = const SizedBox.expand(key: ValueKey('none'));
    }
    // Nothing to darken (a phone, a card without art): no scrim. Over black
    // it never showed; over Deep blue it drew a black box on Home (owner's
    // iPhone-sized photo, 2026-12-19).
    final darken = teamGame || art || wall != null || glow;
    // The darkening over the art, baked into one small image per look
    // (BakedBackdrop, CLAUDE.md §10 rule 19): two full-screen gradients
    // drawn live cost most of Home's ~50 ms frames on the Homatics
    // (2026-12-08, What's New on Home).
    final List<Decoration> scrim = wall != null
        ? _wallScrim
        : glow
            ? _glowScrim
            : _artScrim;
    return Stack(fit: StackFit.expand, children: [
      AnimatedSwitcher(
        duration: cut ? Duration.zero : const Duration(milliseconds: 450),
        switchInCurve: Curves.easeOut,
        child: child,
      ),
      if (darken) BakedBackdrop(layers: scrim),
    ]);
  }

  // The picture stays visible; the hero text and the rows stay readable
  // over it.
  static const List<Decoration> _wallScrim = [
    BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xB3000000), Color(0x00000000)],
        stops: [0, 0.6],
      ),
    ),
    BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x40000000),
          Color(0x00000000),
          Color(0x99000000),
          Color(0xE6000000)
        ],
        stops: [0, 0.25, 0.55, 1],
      ),
    ),
  ];

  // The glow fills the hero and fades out before the rows.
  static const List<Decoration> _glowScrim = [
    BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x00000000), Color(0x00000000), Colors.black],
        stops: [0, 0.3, 0.66],
      ),
    ),
  ];

  static const List<Decoration> _artScrim = [
    BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Colors.black, Color(0xCC000000), Color(0x33000000)],
        stops: [0.25, 0.5, 1],
      ),
    ),
    BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x66000000), Colors.transparent, Colors.black],
        stops: [0, 0.3, 0.68],
      ),
    ),
  ];
}

/// A live channel's banner when there is no wallpaper (owner, 2026-11-10,
/// from a Discord idea): two soft glows in the logo's own colours
/// ([LogoColors]) behind the hero, the theme's colour for a black / white
/// logo. Moving to another channel blends the colours over.
class _ChannelGlow extends StatefulWidget {
  const _ChannelGlow({super.key, required this.logoUrl});
  final String? logoUrl;

  @override
  State<_ChannelGlow> createState() => _ChannelGlowState();
}

class _ChannelGlowState extends State<_ChannelGlow> {
  List<Color>? _colors;
  String? _url;

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void didUpdateWidget(_ChannelGlow old) {
    super.didUpdateWidget(old);
    if (old.logoUrl != widget.logoUrl) _read();
  }

  void _read() {
    final url = widget.logoUrl;
    _url = url;
    if (url == null || url.isEmpty) {
      _colors = const [];
      return;
    }
    LogoColors.of(url).then((c) {
      if (mounted && _url == url) setState(() => _colors = c);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    final accent = Theme.of(context).colorScheme.primary;
    final first = colors == null
        ? null
        : colors.isEmpty
            ? accent.withValues(alpha: 0.32)
            : LogoColors.glow(colors.first).withValues(alpha: 0.55);
    final second = colors == null
        ? null
        : colors.length > 1
            ? LogoColors.glow(colors[1]).withValues(alpha: 0.4)
            : (colors.isEmpty ? accent : LogoColors.glow(colors.first))
                .withValues(alpha: 0.18);
    // Nothing known yet (first channel loading): no glow rather than a
    // flash of the theme colour. Baked (BakedBackdrop): the two full-screen
    // radial gradients were drawn live every frame; a new channel's colours
    // now crossfade from the last ones' image.
    if (first == null || second == null) return const SizedBox.expand();
    final layers = <Decoration>[
      BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.7, -1.0),
          radius: 1.25,
          colors: [first, first.withValues(alpha: 0)],
        ),
      ),
      BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0.45, -1.1),
          radius: 1.0,
          colors: [second, second.withValues(alpha: 0)],
        ),
      ),
    ];
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      child:
          BakedBackdrop(key: ValueKey(Object.hashAll(layers)), layers: layers),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.item, required this.scheme, this.slim = false});
  final _HomeItem? item;
  final ColorScheme scheme;

  /// Squeezed by big poster look cards: no description, and what still
  /// doesn't fit is cut at the top (the title stays at the bottom).
  final bool slim;

  @override
  Widget build(BuildContext context) {
    final item = this.item;
    return Padding(
      padding: const EdgeInsets.fromLTRB(48, 8, 48, 8),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.04), end: Offset.zero)
                  .animate(a),
              child: child),
        ),
        child: item == null
            ? const SizedBox.shrink(key: ValueKey('none'))
            : ClipRect(
                key: ValueKey(item.key),
                child: OverflowBox(
                alignment: Alignment.bottomLeft,
                maxHeight: double.infinity,
                child: Align(
                alignment: Alignment.bottomLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: item.live && item.game == null
                      ? _LiveHero(item: item)
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (item.live)
                              const Padding(
                                padding: EdgeInsets.only(bottom: 10),
                                child: _LivePill(),
                              ),
                            if (item.titleLogoUrl case final logo?)
                              TrimmedLogo(
                                key: ValueKey(logo),
                                url: logo,
                                height: 64,
                                maxWidth: 320,
                                tint: TrimmedLogo.brandColor(item.title),
                                fallback: _HeroName(item.title),
                              )
                            else
                              _HeroName(item.title),
                            if (item.game?.statusText.isNotEmpty ?? false)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                    [
                                      if (item.description != null)
                                        item.description!,
                                      item.game!.state == GameState.pre
                                          ? TimeFormat.hm.format(
                                              item.game!.start.toLocal())
                                          : item.game!.statusText,
                                    ].join('  ·  '),
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: scheme.primary)),
                              ),
                            if (item.subtitle != null &&
                                item.subtitle!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(item.subtitle!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 14, color: Colors.white70)),
                              ),
                            if (item.game == null &&
                                !slim &&
                                (item.description?.isNotEmpty ?? false))
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(item.description!,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 13,
                                        height: 1.35,
                                        color: Colors.white70)),
                              ),
                          ],
                        ),
                ),
              ),
              ),
              ),
      ),
    );
  }
}

/// The hero's title in text (no logo, or it failed).
class _HeroName extends StatelessWidget {
  const _HeroName(this.name);
  final String name;

  @override
  Widget build(BuildContext context) => Text(name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
          fontSize: 28,
          height: 1.1,
          fontWeight: FontWeight.w700,
          color: Colors.white));
}

/// The hero for a live channel (owner, 2026-11-10, Discord idea): its logo
/// large with the LIVE pill, what's on now as the title, the channel and
/// the programme's times under it, then the guide's description. Sized to
/// the hero's height (a 1080p TV has ~170 px of it).
class _LiveHero extends StatelessWidget {
  const _LiveHero({required this.item});
  final _HomeItem item;

  @override
  Widget build(BuildContext context) {
    final now = item.programme;
    final logo = item.logoUrl;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(builder: (context, box) {
      final h = box.maxHeight.isFinite ? box.maxHeight : 200.0;
      final logoH = (h * 0.32).clamp(28.0, 72.0);
      final title = now?.title ?? item.title;
      final line = now == null
          ? item.subtitle
          : '${item.title}  ·  ${TimeFormat.hm.format(now.start.toLocal())} – '
              '${TimeFormat.hm.format(now.stop.toLocal())}';
      final description = now?.description?.trim();
      // What's left under logo + title + channel line, in 18 px lines.
      final room = h - logoH - 10 - 32 - 24 - 10;
      final lines = (room / 18).floor().clamp(0, 3);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            if (logo != null && logo.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(maxWidth: logoH * 4, maxHeight: logoH),
                  child: CachedNetworkImage(
                    imageUrl: logo,
                    height: logoH,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerLeft,
                    memCacheHeight: (logoH * dpr).round(),
                    fadeInDuration: const Duration(milliseconds: 200),
                    errorWidget: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            const _LivePill(),
          ]),
          const SizedBox(height: 10),
          Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 28,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          if (line != null && line.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(line,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, color: Colors.white70)),
            ),
          if (lines > 0 && description != null && description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(description,
                  maxLines: lines,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13, height: 1.35, color: Colors.white70)),
            ),
        ],
      );
    });
  }
}

/// Home's mini player (owner, 2026-11-09): the live channel playing, the
/// same stream as the TV guide's preview. Android: a [VideoPlayerPane] on
/// [PlaybackService]'s shared controller (with the native surface the
/// picture moves to this hole, the topmost one on screen); Windows:
/// [DesktopMiniPlayer]'s texture. Nothing live playing = an empty slot the
/// backdrop shows through. Its channel's name shows only when it isn't the
/// focused card's (the hero names that one). Tap = full screen.
/// A phone on its side: Home's mini player in the profiles row, while a
/// live channel plays in it, beside a small button that turns it off (or
/// back on). Portrait phones have no mini player.
class _PhoneMini extends StatelessWidget {
  const _PhoneMini({required this.on, required this.onChanged});
  final bool on;
  final ValueChanged<bool> onChanged;

  static const _height = 90.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final button = ExcludeFocus(
      child: Tooltip(
        message:
            on ? tr('Turn off the mini player') : tr('Turn on the mini player'),
        child: Material(
          color: on ? scheme.primary : Colors.white.withValues(alpha: 0.1),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onChanged(!on),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                  on
                      ? Icons.picture_in_picture_alt
                      : Icons.picture_in_picture_alt_outlined,
                  size: 20,
                  color: on ? scheme.onPrimary : Colors.white60),
            ),
          ),
        ),
      ),
    );
    if (!on) return button;
    Widget slot(bool playing) => Row(mainAxisSize: MainAxisSize.min, children: [
          button,
          if (playing) ...[
            const SizedBox(width: 10),
            const _MiniPlayer(width: _height * 16 / 9, height: _height),
          ],
        ]);
    if (usesMediaKitTarget) {
      return ValueListenableBuilder<Channel?>(
          valueListenable: DesktopMiniPlayer.instance.channel,
          builder: (_, channel, __) => slot(channel != null));
    }
    final playback = context.watch<PlaybackService>();
    final channel = playback.currentChannel;
    return slot(channel != null &&
        playback.liveChannel != null &&
        (channel.isLive || playback.catchup != null));
  }
}

class _MiniPlayer extends StatelessWidget {
  const _MiniPlayer(
      {required this.width, required this.height, this.focusedChannelId});

  final double width;
  final double height;
  final String? focusedChannelId;

  @override
  Widget build(BuildContext context) {
    if (usesMediaKitTarget) {
      final mini = DesktopMiniPlayer.instance;
      return ValueListenableBuilder<Channel?>(
        valueListenable: mini.channel,
        builder: (context, channel, _) {
          final controller = mini.controller;
          if (channel == null || controller == null) return _empty();
          return _frame(
            context,
            name: channel.name,
            live: true,
            showName: channel.id != focusedChannelId,
            video: DesktopVideoWithSpinner(
                player: controller.player,
                video: PlaneVideo(
                    player: controller.player,
                    why: 'Home',
                    child: Video(
                        controller: controller,
                        controls: NoVideoControls,
                        pauseUponEnteringBackgroundMode:
                            mediaKitPausesInBackground))),
            onTap: () => _HomeScreenState._playChannel(context, channel),
          );
        },
      );
    }
    final playback = context.watch<PlaybackService>();
    final channel = playback.currentChannel;
    final live = playback.liveChannel;
    if (channel == null ||
        live == null ||
        (!channel.isLive && playback.catchup == null)) {
      return _empty();
    }
    final failed = playback.error != null;
    return _frame(
      context,
      name: live.name,
      live: playback.catchup == null,
      showName: failed || live.id != focusedChannelId,
      // The error text needs the full screen: OK there shows it.
      video: failed
          ? const Center(
              child: Icon(Icons.error_outline, color: Colors.white54, size: 28))
          // Keyed by channel like the TV guide's preview pane (stale frame
          // vs. texture teardown, see tv_home_screen).
          : VideoPlayerPane(
              key: ValueKey(channel.id),
              showEpgBar: false,
              showControls: false),
      onTap: () => _HomeScreenState._playChannel(context, channel),
    );
  }

  Widget _empty() => SizedBox(width: width, height: height);

  Widget _frame(BuildContext context,
      {required String name,
      required bool live,
      required bool showName,
      required Widget video,
      required VoidCallback onTap}) {
    return SizedBox(
      width: width,
      height: height,
      // Not focusable: the remote stays on the cards (OK there = full
      // screen); touch / mouse tap the picture.
      child: ExcludeFocus(
        child: VideoTapLayer(
          onTap: onTap,
          // No clip around the video: a clip on a platform view costs weak
          // boxes a lot.
          child: DecoratedBox(
            // A light frame + soft shadow: the picture stands out from a
            // wallpaper or a channel glow (owner, 2026-11-10).
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.7), width: 2),
              borderRadius: BorderRadius.circular(6),
              boxShadow: GlassBlur.shadows(const [
                BoxShadow(color: Color(0x99000000), blurRadius: 14),
              ]),
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Stack(fit: StackFit.expand, children: [
                video,
                if (showName)
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 8,
                    child: Row(children: [
                      if (live) ...[
                        const _LivePill(),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                shadows: GlassBlur.shadows([
                                  const Shadow(
                                      blurRadius: 4, color: Colors.black)
                                ]))),
                      ),
                    ]),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// A focused game's backdrop, in the movie art's place: both logos large
/// with the time / score between, a glow in each team's colour, faded so
/// the backdrop's gradients keep the hero text readable.
class _GameBackdrop extends StatelessWidget {
  const _GameBackdrop({super.key, required this.game});
  final SportsGame game;

  static Color? _teamColor(String? hex) {
    final v = int.tryParse(hex ?? '', radix: 16);
    return v == null || hex!.length != 6 ? null : Color(0xFF000000 | v);
  }

  @override
  Widget build(BuildContext context) {
    final hideScores = context.read<StorageService>().getSportsHideScores();
    return Align(
      alignment: Alignment.topRight,
      child: FractionallySizedBox(
        widthFactor: 0.62,
        heightFactor: 0.62,
        alignment: Alignment.topRight,
        child: LayoutBuilder(builder: (context, box) {
          final logoSize = box.maxHeight * 0.46;
          Widget side(SportsTeam t, Alignment glowAt) {
            final glow = _teamColor(t.color);
            return Expanded(
              child: Stack(fit: StackFit.expand, children: [
                // Baked (BakedBackdrop): a live radial gradient per side.
                if (glow != null)
                  BakedBackdrop(layers: [
                    BoxDecoration(
                      gradient: RadialGradient(
                        center: glowAt,
                        radius: 0.9,
                        colors: [
                          glow.withValues(alpha: 0.35),
                          glow.withValues(alpha: 0)
                        ],
                      ),
                    ),
                  ]),
                Center(
                  child: SizedBox.square(
                    dimension: logoSize,
                    child: t.logoUrl == null
                        ? const Icon(Icons.shield_outlined,
                            color: Colors.white24, size: 96)
                        : HdNetworkImage(
                            url: t.logoUrl!,
                            kind: ImageKind.poster,
                            decodeWidth: (logoSize * 1.5).round(),
                            fit: BoxFit.contain,
                            errorWidget: (_) => const SizedBox.shrink(),
                          ),
                  ),
                ),
              ]),
            );
          }

          return Opacity(
            opacity: 0.55,
            child: Row(children: [
              side(game.first, Alignment.centerLeft),
              Text(_gameMiddle(game, hideScores),
                  style: TextStyle(
                      fontSize: (logoSize * 0.3).clamp(28.0, 64.0),
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
              side(game.second, Alignment.centerRight),
            ]),
          );
        }),
      ),
    );
  }
}

/// Start time before the game, else the score (or the status when scores
/// are hidden / not posted) — shared by the card face and the backdrop.
String _gameMiddle(SportsGame game, bool hideScores) =>
    game.state == GameState.pre
        ? TimeFormat.hm.format(game.start.toLocal())
        : hideScores || game.first.score == null
            ? game.statusText
            : '${game.first.score} – ${game.second.score}';

/// The colour card's small line under the score: a live game's clock /
/// period, "Final"; nothing before it starts or with scores hidden (the
/// middle then shows that status itself).
String? _gameSub(SportsGame game, bool hideScores) =>
    game.state == GameState.pre || hideScores || game.first.score == null
        ? null
        : game.statusText;

/// Broadcast red whatever the theme (the palette's error colour came out
/// salmon on Neon Green).
class _LivePill extends StatelessWidget {
  const _LivePill();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
            color: const Color(0xFFE50914),
            borderRadius: BorderRadius.circular(4)),
        child: Text(tr('LIVE'),
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                color: Colors.white)),
      );
}

/// "NEW" (theme gold) or "Airs in 5 days" (dark glass) on a card's corner.
class _CornerTag extends StatelessWidget {
  const _CornerTag(this.text, {this.highlight = false});
  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final gold = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
          color: highlight ? gold : Colors.black.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(6)),
      child: Text(text,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: highlight ? Colors.black : Colors.white)),
    );
  }
}

/// The render tool (tool/team_cards_sheet_test.dart): Home's own card for a
/// game, as Today's games shows it.
@visibleForTesting
Widget debugHomeGameCard(SportsGame game,
        {required String subtitle,
        required FocusNode focusNode,
        double width = 176,
        double height = 99}) =>
    _HomeCard(
      item: _HomeItem(
          key: 'game:${game.id}',
          title: game.title,
          subtitle: subtitle,
          live: game.state == GameState.live,
          game: game,
          open: (_) async {}),
      width: width,
      height: height,
      poster: false,
      focusNode: focusNode,
      onTap: () {},
      onHold: () {},
      onFocus: () {},
    );

/// A card: art with rounded corners that grows and gets a gold edge when
/// focused, the title (and progress / LIVE) underneath.
class _HomeCard extends StatefulWidget {
  const _HomeCard({
    required this.item,
    required this.width,
    required this.height,
    required this.poster,
    required this.focusNode,
    required this.onTap,
    required this.onHold,
    required this.onFocus,
    this.radius = 10,
    this.showTitle = true,
  });

  final _HomeItem item;
  final double width;
  final double height;
  final bool poster;

  /// Poster look: corners and Show titles (the row reads it once).
  final double radius;
  final bool showTitle;
  final FocusNode focusNode;
  final VoidCallback onTap;
  final VoidCallback onHold;
  final VoidCallback onFocus;

  @override
  State<_HomeCard> createState() => _HomeCardState();
}

class _HomeCardState extends State<_HomeCard> {
  bool _focused = false;

  /// A colour game card's face: logos, their codes, time or score.
  Widget _teamArt(SportsGame game, TeamCardColors teams) {
    final hideScores = context.read<StorageService>().getSportsHideScores();
    final h = widget.height;
    return Stack(fit: StackFit.expand, children: [
      TeamMatchBackground(colors: teams, game: game),
      Padding(
        padding: EdgeInsets.fromLTRB(4, h * 0.1, 4, h * 0.06),
        child: Center(
          child: TeamCardFace(
            game: game,
            colors: teams,
            middle: _gameMiddle(game, hideScores),
            sub: _gameSub(game, hideScores),
            logoSize: h * 0.5,
            codeSize: (h * 0.105).clamp(9.0, 13.0),
            middleSize: (h * 0.2).clamp(14.0, 24.0),
          ),
        ),
      ),
    ]);
  }

  /// The walkthrough's light round a focused colour game card.
  Widget _withSweep(bool team, Widget card) => team
      ? TeamCardSweep(focused: _focused, radius: widget.radius, child: card)
      : card;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final item = widget.item;
    final url = item.imageUrl;
    // Channel logos sit on a panel; real art fills the card.
    final logo = item.live && !widget.poster && item.backdropUrl == null;
    // A game: both teams' colours fill the card (TeamCardColors), when the
    // feed has them.
    final game = item.game;
    final teams = game != null &&
            item.recording == null &&
            (url == null || url.isEmpty)
        ? TeamCardColors.of(game)
        : null;
    final effects = teams != null && TeamCardSweep.enabled(context);
    final quiet = FocusLook.of(context);
    final art = teams != null
        ? _teamArt(game!, teams)
        : url == null || url.isEmpty
        ? Center(
            child: item.recording != null
                ? _RecordingCardFace(entry: item.recording!)
                : item.game != null
                    ? _GameCardFace(game: item.game!)
                    : Icon(widget.poster ? Icons.movie_outlined : Icons.live_tv,
                        color: Colors.white38, size: 36))
        : Padding(
            padding: logo ? const EdgeInsets.all(22) : EdgeInsets.zero,
            child: HdNetworkImage(
              url: url,
              kind: widget.poster ? ImageKind.poster : ImageKind.backdrop,
              decodeWidth: (widget.width * 2).round(),
              fit: logo ? BoxFit.contain : BoxFit.cover,
              errorWidget: (_) => const Center(
                  child: Icon(Icons.image_not_supported_outlined,
                      color: Colors.white24)),
            ),
          );
    final progress = item.progress;
    final card = AnimatedScale(
      scale: _focused ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      child: _withSweep(teams != null, AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: widget.width,
        height: widget.height,
        foregroundDecoration: RefinedFinish.artworkRim(
            context, BorderRadius.circular(widget.radius),
            focused: _focused),
        decoration: RefinedFinish.decorate(
            context,
            BoxDecoration(
              color: const Color(0xFF16161A),
              borderRadius: BorderRadius.circular(widget.radius),
              // A colour card: a hairline edge; focused, a thin gold ring
              // (Quiet: its outline) with, unless Quiet / reduced motion, a
              // soft glow outside it.
              border: Border.all(
                  color: _focused
                      ? (teams != null && quiet
                          ? FocusLook.outline
                          : scheme.primary)
                      : teams != null
                          ? Colors.white.withValues(alpha: 0.14)
                          : Colors.white10,
                  width: _focused ? (teams != null ? 1.5 : 3) : 1),
              boxShadow: GlassBlur.shadows(
                  _focused && (teams == null || effects)
                      ? [
                          teams != null
                              ? BoxShadow(
                                  color:
                                      scheme.primary.withValues(alpha: 0.45),
                                  blurRadius: 22)
                              : BoxShadow(
                                  color:
                                      scheme.primary.withValues(alpha: 0.35),
                                  blurRadius: 18,
                                  spreadRadius: 1)
                        ]
                      : const []),
            ),
            focused: _focused,
            artwork: true),
        clipBehavior: Clip.antiAlias,
        child: Stack(fit: StackFit.expand, children: [
          art,
          if (_focused && item.focusImageUrl != null)
            HdNetworkImage(
              key: ValueKey(item.focusImageUrl),
              url: item.focusImageUrl!,
              kind: ImageKind.backdrop,
              decodeWidth: (widget.width * 2).round(),
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 200),
              errorWidget: (_) => const SizedBox.shrink(),
            ),
          // A colour game card: over the dark middle, clear of the away
          // team's logo.
          if (item.live && teams != null)
            const Positioned(
                left: 0, right: 0, top: 6, child: Center(child: _LivePill()))
          else if (item.live)
            const Positioned(left: 8, top: 8, child: _LivePill()),
          if (item.recording?.state == RecState.recording)
            const Positioned(left: 8, top: 8, child: _RecPill()),
          if (item.done)
            // Like a watched poster's check (PosterCard.watched).
            Positioned(
              right: 6,
              top: 6,
              child: Icon(Icons.check_circle,
                  color: scheme.primary,
                  size: 22,
                  shadows: GlassBlur.shadows(const [
                    Shadow(color: Colors.black, blurRadius: 4),
                  ])),
            )
          else if (item.tag case final tag?)
            Positioned(
                right: 8,
                top: 8,
                child: _CornerTag(tag, highlight: item.tagHighlight)),
          if (progress != null && progress > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: Colors.black54,
                color: scheme.primary,
              ),
            ),
        ]),
      )),
    );
    return HoldToActivate(
      onTap: widget.onTap,
      onHold: widget.onHold,
      child: InkLayer(
          child: InkWell(
        focusNode: widget.focusNode,
        onTap: widget.onTap,
        onLongPress: widget.onHold,
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onFocusChange: (f) {
          setState(() => _focused = f);
          if (f) widget.onFocus();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            card,
            if (widget.showTitle) ...[
            const SizedBox(height: 8),
            Text(item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: _focused ? Colors.white : Colors.white70)),
            if (!widget.poster &&
                item.subtitle != null &&
                item.subtitle!.isNotEmpty)
              Text(item.subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: Colors.white54)),
            ],
          ],
        ),
      )),
    );
  }
}

/// "● REC" on a Recent recordings card still recording.
class _RecPill extends StatelessWidget {
  const _RecPill();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.redAccent),
        ),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.circle, size: 7, color: Colors.redAccent),
          SizedBox(width: 4),
          Text('REC',
              style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6)),
        ]),
      );
}

/// A Recent recordings card, like the Recordings tab's: a game shows both
/// teams (never the score), a channel recording its logo and programme.
class _RecordingCardFace extends StatelessWidget {
  const _RecordingCardFace({required this.entry});
  final RecordingEntry entry;

  @override
  Widget build(BuildContext context) {
    final r = entry;
    if (r.isChannel) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(children: [
          SportsLogo(
              url: r.channelLogo,
              size: 40,
              fallback: r.channelName.isEmpty ? 'TV' : r.channelName[0],
              color: null),
          const SizedBox(width: 8),
          Expanded(
            child: Text(r.program.isEmpty ? tr('Live channel') : r.program,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ),
        ]),
      );
    }
    Widget team(String? logo, String name, String abbr, String? color) =>
        Expanded(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SportsLogo(url: logo, size: 34, fallback: abbr, color: color),
            const SizedBox(height: 6),
            Text(abbr.isEmpty ? name : abbr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ]),
        );
    if (r.team2.isEmpty) {
      // Golf / racing: the event.
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          SportsLogo(url: r.logo, size: 34, fallback: r.abbr1, color: r.color1),
          const SizedBox(width: 8),
          Expanded(
            child: Text(r.team1.isEmpty ? r.title : r.team1,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: Colors.white)),
          ),
        ]),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(children: [
        team(r.logo, r.team1, r.abbr1, r.color1),
        const Text('vs', style: TextStyle(fontSize: 13, color: Colors.white54)),
        team(r.logo2, r.team2, r.abbr2, r.color2),
      ]),
    );
  }
}

/// A game card without art: both logos, the score or kick-off time.
class _GameCardFace extends StatelessWidget {
  const _GameCardFace({required this.game});
  final SportsGame game;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hideScores = context.read<StorageService>().getSportsHideScores();
    Widget team(SportsTeam t) => Expanded(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 34,
              height: 34,
              child: t.logoUrl == null
                  ? const Icon(Icons.shield_outlined, color: Colors.white38)
                  : HdNetworkImage(
                      url: t.logoUrl!,
                      kind: ImageKind.poster,
                      decodeWidth: 68,
                      fit: BoxFit.contain,
                      errorWidget: (_) => const Icon(Icons.shield_outlined,
                          color: Colors.white38),
                    ),
            ),
            const SizedBox(height: 6),
            Text(t.abbreviation.isEmpty ? t.shortName : t.abbreviation,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ]),
        );
    final middle = _gameMiddle(game, hideScores);
    if (game.league.kind != SportsKind.team) {
      return Padding(
        padding: const EdgeInsets.all(14),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.emoji_events_outlined, color: Colors.white54),
          const SizedBox(height: 6),
          Text(game.title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: Colors.white)),
        ]),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(children: [
        team(game.first),
        Text(middle,
            style: TextStyle(
                fontSize: game.state == GameState.pre ? 13 : 18,
                fontWeight: FontWeight.w800,
                color: game.state == GameState.live
                    ? scheme.primary
                    : Colors.white)),
        team(game.second),
      ]),
    );
  }
}

/// Portraits are all built so D-pad focus can reach even off-screen viewers.
class _ProfilesStrip extends StatelessWidget {
  const _ProfilesStrip(
      {required this.nodes,
      required this.addNode,
      required this.onPick,
      required this.onEdit,
      required this.onAdd,
      required this.onFocus,
      this.settingsNode,
      this.onSettings,
      this.musicNode,
      this.onMusic,
      this.showBack = false,
      this.inline = false,
      this.compact = false});
  final bool compact;
  final bool showBack;

  /// The Settings gear before the first profile (both or neither).
  final FocusNode? settingsNode;
  final VoidCallback? onSettings;

  /// V-Musik's button left of the gear (both or neither; only with the gear).
  final FocusNode? musicNode;
  final VoidCallback? onMusic;

  /// Only the scrolling cards, for the phone's title row (no padding,
  /// Back arrow or clock).
  final bool inline;
  final FocusNode Function(int) nodes;
  final FocusNode addNode;
  final void Function(ViewerProfile) onPick, onEdit;
  final VoidCallback onAdd;
  final void Function(int) onFocus;
  @override
  Widget build(BuildContext context) {
    final viewers = context.watch<ViewerProfileService>();
    final scale = MediaQuery.sizeOf(context).width < 600 ? .8 : 1.0;
    final cards = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: inline
            ? const EdgeInsets.symmetric(vertical: 2, horizontal: 10)
            : EdgeInsets.symmetric(vertical: compact ? 4 : 12, horizontal: 12),
        child: Row(children: [
          for (final (i, p) in viewers.shownProfiles.indexed)
            Builder(
                builder: (cardContext) => ProfileCard(
                    profile: p,
                    label: p.displayName,
                    focusNode: nodes(i),
                    active: p.id == viewers.active.id,
                    scale: scale,
                    compact: compact,
                    onTap: () => onPick(p),
                    onHold: () => onEdit(p),
                    onFocused: () {
                      onFocus(i);
                      Scrollable.ensureVisible(cardContext,
                          duration: Duration.zero,
                          alignmentPolicy:
                              ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
                    })),
          Builder(
              builder: (cardContext) => ProfileCard(
                  label: tr('Add Profile'),
                  focusNode: addNode,
                  scale: scale,
                  compact: compact,
                  onTap: onAdd,
                  onFocused: () {
                    onFocus(viewers.shownProfiles.length);
                    Scrollable.ensureVisible(cardContext,
                        duration: Duration.zero,
                        alignmentPolicy:
                            ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
                  })),
        ]));
    if (inline) return cards;
    return AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        alignment: Alignment.topLeft,
        child: Padding(
            padding: EdgeInsets.fromLTRB(20, compact ? 6 : 14, 20, 0),
            child: Row(children: [
              if (showBack)
                ExcludeFocus(
                  child: IconButton(
                    tooltip: tr('Back'),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              if (musicNode case final node?)
                _SettingsGear(
                    focusNode: node,
                    compact: compact,
                    scale: scale,
                    icon: Icons.graphic_eq,
                    // A brand, not translated.
                    tooltip: 'V-Musik',
                    onTap: onMusic!,
                    onFocused: () => onFocus(-2)),
              if (settingsNode case final node?)
                _SettingsGear(
                    focusNode: node,
                    compact: compact,
                    scale: scale,
                    onTap: onSettings!,
                    onFocused: () => onFocus(-1)),
              Expanded(child: cards),
              if (MediaQuery.sizeOf(context).width >= 800) const _HomeClock(),
            ])));
  }
}

/// The Settings gear left of the profile cards, tucked away (owner,
/// 2026-11-26: "kind of hidden to the left with a small indicator"): a slim
/// tab until the remote reaches it with Left (or a mouse hovers it), then it
/// opens into a lit round gear and the cards slide right to make room.
class _SettingsGear extends StatefulWidget {
  const _SettingsGear(
      {required this.focusNode,
      required this.onTap,
      required this.onFocused,
      this.icon = Icons.settings_outlined,
      this.tooltip,
      this.compact = false,
      this.scale = 1});
  final FocusNode focusNode;
  final VoidCallback onTap, onFocused;
  final IconData icon;

  /// Null = "Settings" (translated).
  final String? tooltip;
  final bool compact;
  final double scale;

  /// The tab's width while the gear is tucked away.
  static const double tabWidth = 6;

  @override
  State<_SettingsGear> createState() => _SettingsGearState();
}

class _SettingsGearState extends State<_SettingsGear> {
  bool _focused = false, _hovered = false;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final open = _focused || _hovered;
    final size = widget.compact ? 30.0 : 44.0 * widget.scale;
    final tabHeight = widget.compact ? 16.0 : 26.0 * widget.scale;
    return Padding(
      // Centred on the portraits, not portrait + name.
      padding: EdgeInsets.only(
          right: 2, bottom: widget.compact ? 0 : 20 * widget.scale),
      child: InkLayer(
        child: InkWell(
          focusNode: widget.focusNode,
          onTap: widget.onTap,
          onHover: (h) => setState(() => _hovered = h),
          borderRadius: BorderRadius.circular(size / 2),
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          onFocusChange: (f) {
            setState(() => _focused = f);
            if (f) widget.onFocused();
          },
          child: Tooltip(
            message: widget.tooltip ?? tr('Settings'),
            child: Padding(
              // A wider touch / click target than the slim tab.
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                width: open ? size : _SettingsGear.tabWidth,
                height: open ? size : tabHeight,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: open ? primary : Colors.white38,
                  borderRadius: BorderRadius.circular(
                      open ? size / 2 : _SettingsGear.tabWidth / 2),
                  border: Border.all(
                      width: 2,
                      color: _focused ? Colors.white : Colors.transparent),
                ),
                child: AnimatedOpacity(
                  opacity: open ? 1 : 0,
                  duration: const Duration(milliseconds: 160),
                  // The gear keeps its size while the tab opens around it.
                  child: OverflowBox(
                    minWidth: 0,
                    minHeight: 0,
                    maxWidth: size,
                    maxHeight: size,
                    child: Icon(widget.icon,
                        size: size * 0.55,
                        color: ThemeData.estimateBrightnessForColor(primary) ==
                                Brightness.dark
                            ? Colors.white
                            : Colors.black),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeClock extends StatelessWidget {
  const _HomeClock();

  @override
  Widget build(BuildContext context) => StreamBuilder<void>(
      stream: Stream<void>.periodic(const Duration(seconds: 20)),
      builder: (context, _) => Text(TimeFormat.hm.format(DateTime.now()),
          style: const TextStyle(fontSize: 20, color: Colors.white70)));
}
