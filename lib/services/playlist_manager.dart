import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import 'package:http/http.dart' as http;
import '../models/channel.dart';
import '../models/m3u_group.dart';
import '../models/playlist_profile.dart';
import '../models/series_details.dart';
import '../models/vod_details.dart';
import '../models/xtream_series.dart';
import '../utils/name_order.dart';
import '../utils/adult_groups.dart';
import '../utils/channel_name_matching.dart';
import '../utils/catalog_sort.dart';
import '../utils/bulk_move.dart';
import '../utils/constants.dart';
import '../utils/favorite_live_sort.dart';
import '../utils/group_colors.dart';
import 'catalog_database.dart';
import 'gone_series.dart';
import 'home_categories.dart';
import 'xtream_api_service.dart' show XtreamHttpError;
import 'content_updates.dart';
import 'm3u_refusal.dart';
import 'channel_name_events.dart';
import 'epg_service.dart';
import 'live_stream_format.dart';
import 'playlist_session.dart';
import 'playlists_here.dart';
import 'saved_live_channels.dart';
import 'storage_service.dart';
import 'local_playlist_files.dart';
import 'tmdb_enrichment_service.dart';
import 'user_groups.dart';
import 'user_vod_groups.dart';
import 'xtream_switch.dart';
import '../utils/xtream.dart';
import 'channel_copy_fallback.dart';
import 'channel_numbers.dart';
import 'connection_check.dart';
import 'playlist_edits.dart';
import 'perf_diagnostics.dart';
import 'trending_match.dart';
import '../utils/title_search.dart';

/// Holds every playlist's parsed catalog, group visibility, and the
/// (per-viewer — see [applyActiveViewer]) favorites — a thin merge/dispatch
/// layer over a `List<PlaylistSession>`, one per `PlaylistProfile`. Until
/// this version, exactly one playlist could exist at all, and this class
/// *was* the single playlist's whole state; see `PlaylistSession` for where
/// all of that per-playlist logic (and its hard-won real-hardware bug-fix
/// history) actually lives now.
///
/// Two independent source modes per playlist:
/// - **M3U**: a flat [Channel] list parsed from a plain M3U URL, grouped
///   into tabs by keyword-matching the `group-title`.
/// - **Xtream**: talks to the real Xtream Codes API. See `PlaylistSession`
///   for the lazy-category-loading/background-warm-up shape both share.
///
/// Deliberately has no dependency on `ViewerProfileService` (that class
/// depends on *this* one to apply a switch — see its own doc comment — and
/// a two-way dependency between them isn't needed for anything). Instead
/// this class keeps the one bit of viewer state every `PlaylistSession`
/// actually needs — whether the active viewer is restricted — as plain
/// local state, set by [applyActiveViewer].
class PlaylistManager extends ChangeNotifier {
  PlaylistManager(this._storage, this._catalogDb);

  final StorageService _storage;
  final CatalogDatabase _catalogDb;

  bool _deferredNotifyPending = false;

  /// Never notifies while a frame is being built/laid out/painted — a
  /// notification fired synchronously from inside another widget's build
  /// (e.g. TvHomeScreen kicking `ensureCategoriesLoaded` from its own
  /// build, whose first step marks a category as loading and notifies)
  /// can silently drop a rebuild for a *different*, still-mounted
  /// listener in release mode, where debug mode's "setState() called
  /// during build" assertion doesn't exist. Reported repeatedly on the
  /// Formuler and Fire Stick as Group Management's checkmarks (after
  /// Hide All / Show All / a single toggle) not redrawing until you
  /// switched tabs, even though the data was correct — see
  /// `PlaylistSession._loadLiveChannelsOnce` for the first, narrower fix
  /// of the same bug class. This is the general one: anything that
  /// notifies mid-frame is deferred to the end of that frame instead.
  /// Bumped on every [notifyListeners]: a page that reads the catalog only
  /// some of the time selects it ([SearchScreen] with a query) instead of
  /// watching the whole manager.
  int get notifyCount => _notifyCount;
  int _notifyCount = 0;

  /// Bumped when the favourites change (a toggle, a viewer switch, a
  /// reload): pages whose only catalog state is the stars select this, so
  /// the catalog warm-up's row loads (a notify every 400 ms) don't rebuild
  /// them (frame-cost audit, 2026-11-13).
  int get favoritesVersion => _favoritesVersion;
  int _favoritesVersion = 0;

  @override
  void notifyListeners() {
    PerfDiagnostics.notifies++;
    _notifyCount++;
    // Anything changed (channels loaded, hidden, moved): count again.
    _liveCounts = null;
    _placedCache = null;
    _visibleCache.clear();
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      if (_deferredNotifyPending) return;
      _deferredNotifyPending = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _deferredNotifyPending = false;
        PerfDiagnostics.timedSync('notify', super.notifyListeners);
      });
      return;
    }
    // Every listener runs right here (SlowMain: notify N ms names a slow
    // round; LOG-9CQQJ4 had a 1.6 s stall as the live list landed).
    PerfDiagnostics.timedSync('notify', super.notifyListeners);
  }

  Set<String> _favoriteIds = {};
  Set<String> _favoriteSeriesIds = {};

  // Only favourited catalog items, independent of the 300/category browse cap.
  final Map<String, Channel> _favoriteVod = {};
  final Map<String, XtreamSeries> _favoriteShows = {};
  String? _favoriteCatalogKey;
  Future<void>? _favoriteCatalogFuture;
  int _favoriteCatalogGeneration = 0;

  void _invalidateFavoriteCatalog({bool clear = false}) {
    _favoriteCatalogGeneration++;
    _favoritesVersion++;
    _favoriteCatalogKey = null;
    _favoriteCatalogFuture = null;
    if (clear) {
      _favoriteVod.clear();
      _favoriteShows.clear();
    }
  }

  @override
  void dispose() {
    _favoriteCatalogGeneration++;
    _eventRefreshTimer?.cancel();
    _shownCountsTimer?.cancel();
    liveCountsShown.dispose();
    super.dispose();
  }

  /// A live list with event channels older than this is fetched again
  /// ([PlaylistSession.refreshLiveList]): their names carry the day's games.
  static const eventListMaxAge = Duration(hours: 1);

  /// While something plays the refresh waits, at most this old.
  static const eventListMaxAgePlaying = Duration(hours: 4);
  Timer? _eventRefreshTimer;
  Future<void>? _eventRefreshRun;

  /// After startup: checks now and every 10 minutes. A TV box is rarely
  /// cold-started (Back > Exit only hides the app), so a launch-time check
  /// alone would almost never run there.
  Future<void> startEventChannelRefresh() {
    _eventRefreshTimer ??= Timer.periodic(const Duration(minutes: 10),
        (_) => unawaited(refreshEventChannelsIfStale()));
    return refreshEventChannelsIfStale();
  }

  /// One playlist at a time, only while the app is on screen (no downloads
  /// for a box sitting in the background).
  Future<void> refreshEventChannelsIfStale() => _eventRefreshRun ??=
      _refreshEventChannels().whenComplete(() => _eventRefreshRun = null);

  /// A live list older than an hour: null = skip it (not seen by the
  /// profile in use, or no event channels), false = wait (something plays;
  /// [veryOld] = older than [eventListMaxAgePlaying], refreshed anyway so a
  /// box that plays all day still gets today's games), true = refresh.
  @visibleForTesting
  static bool? eventRefreshWanted(
      {required bool shown,
      required bool hasEvents,
      required bool playing,
      required bool veryOld}) {
    if (!shown || !hasEvents) return null;
    return !playing || veryOld;
  }

  /// Whether a channel or title plays now (main.dart: PlaybackService):
  /// the refresh waits for the next check then.
  bool Function()? playbackBusy;

  /// Only the playlists the viewer in use sees ([_shown]), and never while
  /// something plays: each swap holds the UI thread 4 s or so on a big list,
  /// and three of them in a row starved a 4K stream (owner's Homatics,
  /// LOG-FZA7RM: buffer 10.8 s -> 0, 25 freezes in that minute; two of the
  /// three playlists were off for his profile, on for the kids' ones). The
  /// others refresh when a profile that sees them is in use
  /// ([applyActiveViewer]).
  Future<void> _refreshEventChannels() async {
    for (final s in _loadedSessionsSorted) {
      final state = SchedulerBinding.instance.lifecycleState;
      if (state != null && state != AppLifecycleState.resumed) return;
      if (!s.isXtream || !s.liveListOlderThan(eventListMaxAge)) continue;
      final wanted = eventRefreshWanted(
          shown: _shown(s),
          hasEvents: s.hasEventChannels,
          playing: playbackBusy?.call() ?? false,
          veryOld: s.liveListOlderThan(eventListMaxAgePlaying));
      if (wanted == null) continue;
      if (!wanted) {
        debugPrint('LiveRefresh: held while something plays '
            '(playlist=${s.profile.id})');
        return;
      }
      await s.refreshLiveList();
    }
  }

  /// Settings > Your provider's channel numbers turned on: an Xtream live
  /// list saved before the app kept the provider's numbers (`num`) is
  /// fetched again, one playlist at a time; nothing else changes.
  Future<void> refreshLiveNumbers() async {
    for (final s in _enabledSessionsSorted) {
      if (!s.isXtream ||
          s.liveChannels.isEmpty ||
          s.liveChannels.any((c) => c.sourceNumber != null)) {
        continue;
      }
      final done = await s.refreshLiveList();
      debugPrint('ChannelNumbers: live list of ${s.profile.id} fetched '
          'again for its numbers: $done');
    }
  }

  /// See this class' own doc comment. Read live by every `PlaylistSession`
  /// via the `isRestrictedViewer` callback passed to its constructor —
  /// changed in one place ([applyActiveViewer]) on a viewer switch, visible
  /// to every session immediately with no per-session plumbing needed.
  bool _activeViewerRestricted = false;

  /// Playlists the viewer in use turned off (`StorageService
  /// .getPlaylistsOff`): hidden everywhere for them, still loaded and
  /// updated while another profile shows them (owner, 2026-12-01: two
  /// playlists turned on in his profile showed up in his wife's).
  Set<String> _viewerOff = const {};

  /// The active viewer's groups are limited (a kid profile): Vesper AI may
  /// not hide or show groups for it.
  bool get activeViewerRestricted => _activeViewerRestricted;

  final List<PlaylistSession> _sessions = [];

  /// Whichever session a foreground operation (adding/editing/syncing one
  /// playlist) is currently running against — `CatalogSyncBody` and the
  /// back-compat single-session-shaped getters below all reflect this one
  /// session, not a merge across every playlist. Multiple playlists never
  /// load in the foreground simultaneously — the blocking "Updating
  /// Content" screen is mandatory for every playlist add/sync, first or
  /// not (see `AddPlaylistScreen`) — so there's only ever one meaningful
  /// answer to "what's loading right now" at the UI layer.
  PlaylistSession? _foregroundSession;

  /// True only during [init]'s very first pass, before any session exists
  /// yet to forward `isLoading` from — screens that check
  /// `playlist.isLoading` immediately after construction (e.g. the
  /// launch-time empty/loading-state check in `HomeScreen`) need this to
  /// read true from the very first frame, matching the old single-playlist
  /// behavior where `isLoading` was set synchronously before `init`'s
  /// first `await`.
  bool _initializing = false;

  // --- Back-compat single-session-shaped getters ----------------------------
  // Used by CatalogSyncBody/CatalogSyncScreen and anywhere else that shows
  // "the operation currently in the foreground", not a merge across every
  // playlist.
  bool get isLoading =>
      _initializing || (_foregroundSession?.isLoading ?? false);
  String? get error => _foregroundSession?.error;
  DateTime? get lastLoaded => _foregroundSession?.lastLoaded;
  String? get loadingPhase => _foregroundSession?.loadingPhase;
  Map<String, int>? get lastLoadSummary => _foregroundSession?.lastLoadSummary;
  bool get isWarmingCatalog => _foregroundSession?.isWarmingCatalog ?? false;
  int get warmCatalogDone => _foregroundSession?.warmCatalogDone ?? 0;
  int get warmCatalogTotal => _foregroundSession?.warmCatalogTotal ?? 0;
  int get vodCatalogDone => _foregroundSession?.vodCatalogDone ?? 0;
  int get vodCatalogTotal => _foregroundSession?.vodCatalogTotal ?? 0;
  int get seriesCatalogDone => _foregroundSession?.seriesCatalogDone ?? 0;
  int get seriesCatalogTotal => _foregroundSession?.seriesCatalogTotal ?? 0;

  List<PlaylistProfile> get profiles => _sessions.map((s) => s.profile).toList()
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  /// The playlists the viewer in use sees: on for the household
  /// ([PlaylistProfile.enabled]) and not turned off in their profile.
  bool _shown(PlaylistSession s) =>
      s.profile.enabled &&
      !_viewerOff.contains(s.profile.id) &&
      _ownerShows(s.profile);

  /// A playlist that belongs to a profile shows to that profile only.
  bool _ownerShows(PlaylistProfile p) =>
      p.owner == null || p.owner == _storage.getActiveViewerId();

  /// What the viewer in use sees (every list, count, search, pick).
  List<PlaylistSession> get _enabledSessionsSorted =>
      _sessions.where(_shown).toList()
        ..sort((a, b) => a.profile.sortOrder.compareTo(b.profile.sortOrder));

  /// Every playlist some profile uses: loaded, updated, guides read and
  /// paired for all of them, whoever is watching right now.
  ///
  /// Only those a profile offered on this device uses ([PlaylistsHere]).
  List<PlaylistSession> get _loadedSessionsSorted => _sessions
      .where((s) => PlaylistsHere.used(_storage, s.profile))
      .toList()
        ..sort((a, b) => a.profile.sortOrder.compareTo(b.profile.sortOrder));

  /// Same as [_enabledSessionsSorted], ordered by [tabCategory]'s own
  /// priority override instead of the shared base [PlaylistProfile
  /// .sortOrder] — see [PlaylistProfile.sortOrderFor]'s doc comment. Used
  /// by every getter below whose order is actually what the user sees
  /// rendered in that specific tab (channels/tvGroups/vodGroups/
  /// seriesGroups, the Live TV Favourites and all-playlist channel lists);
  /// everything else (connection retries, counts, ...) stays on the plain
  /// base order above since nothing about
  /// those is tab-specific or genuinely order-sensitive to the viewer.
  List<PlaylistSession> _enabledSessionsSortedFor(String tabCategory) =>
      _sessions.where(_shown).toList()
        ..sort((a, b) => a.profile
            .sortOrderFor(tabCategory)
            .compareTo(b.profile.sortOrderFor(tabCategory)));

  PlaylistSession? _sessionFor(String playlistId) {
    for (final s in _sessions) {
      if (s.profile.id == playlistId) return s;
    }
    return null;
  }

  /// Whether this specific playlist is enabled — used by `PlaybackService`
  /// to block playback for a disabled playlist's channels, the per-channel
  /// replacement for what used to be one global "playlist enabled" toggle
  /// (`AppPreferences.playlistEnabled`) before multi-playlist support.
  ///
  /// Per viewer: a playlist the profile in use turned off counts as off
  /// here (its channels don't play for them, `PlaybackService.play`).
  bool isPlaylistEnabled(String playlistId) {
    final s = _sessionFor(playlistId);
    return s != null && _shown(s);
  }

  /// The movies of [ids] the viewer in use can see (playlist shown for them,
  /// group not hidden), in [ids]' order: Trakt's paused movies in Continue
  /// Watching (TrackerSync).
  Future<List<Channel>> visibleVodByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final rows = await _catalogDb.getVodByIds(ids);
    final loaded = {for (final c in allCachedVod) c.id: c};
    final byId = {for (final c in rows) c.id: loaded[c.id] ?? c};
    return [
      for (final id in ids)
        if (byId[id] case final c?)
          if (canSeeMovie(c)) c,
    ];
  }

  /// The viewer in use sees [movie]'s playlist and group (not hidden, not
  /// locked, allowed on a kids profile).
  bool canSeeMovie(Channel movie) =>
      isPlaylistEnabled(movie.playlistId) &&
      !_isHiddenForActiveViewer(movie.playlistId, movie.group, 'vod');

  /// [canSeeMovie] for a show: its playlist and category ([XtreamSeries
  /// .categoryId] holds the category's name).
  bool canSeeShow(XtreamSeries show) =>
      isPlaylistEnabled(show.playlistId) &&
      !_isHiddenForActiveViewer(show.playlistId, show.categoryId, 'series');

  /// The shows of [ids] ([XtreamSeries.id]) found in the catalog database,
  /// by id. Movies / TV Shows' History reads a watched episode's show here:
  /// the episode only knows the show's name, not its category.
  Future<Map<String, XtreamSeries>> seriesByIds(List<String> ids) async {
    if (ids.isEmpty) return const {};
    final rows = await _catalogDb.getSeriesByIds(ids);
    return {for (final s in rows) s.id: s};
  }

  /// A kids (restricted) profile is in use: anything not checked against
  /// its allowed groups stays out.
  bool get viewerRestricted => _activeViewerRestricted;

  /// The profile in use turned [playlistId] off (its own list only; a
  /// playlist off for the household isn't on it). Recall lists and the
  /// computers' / Apple's player (`desktopPlaylistOff`) leave its channels
  /// out.
  bool isPlaylistOffForViewer(String playlistId) =>
      _viewerOff.contains(playlistId) ||
      !_ownerShowsId(playlistId);

  bool _ownerShowsId(String playlistId) {
    final p = _sessionFor(playlistId)?.profile;
    return p == null || _ownerShows(p);
  }

  /// On for the household: some profile uses it, so it loads and updates.
  bool isPlaylistLoaded(String playlistId) =>
      _sessionFor(playlistId)?.profile.enabled ?? false;

  /// The playlists the viewer in use sees, in the base order.
  List<PlaylistProfile> get shownProfiles => [
        for (final p in profiles)
          if (p.enabled && !_viewerOff.contains(p.id) && _ownerShows(p)) p,
      ];

  /// Turns [playlistId] on or off for the profile in use only (Settings >
  /// Playlists with 2+ profiles). On: a playlist off for everyone starts
  /// loading, and stays off for the other profiles. Off: when no profile
  /// uses it any more it stops loading (the household switch), as the one
  /// switch did before.
  Future<void> setPlaylistShown(String playlistId, bool shown) async {
    final ids = playlistViewers(playlistId);
    final active = _storage.getActiveViewerId();
    shown ? ids.add(active) : ids.remove(active);
    await setPlaylistProfiles(playlistId, ids);
  }

  /// Which profiles show [playlistId] (the Profiles row).
  Set<String> playlistViewers(String playlistId) {
    final owner = _sessionFor(playlistId)?.profile.owner;
    return {
      for (final v in _viewerIds())
        if (_onFor(v, playlistId) && (owner == null || owner == v)) v,
    };
  }

  /// Who [playlistId] belongs to: a profile's id, or null = the household's
  /// (Add Playlist's "Just me / Everyone", a playlist's Belongs to row).
  String? playlistOwner(String playlistId) =>
      _sessionFor(playlistId)?.profile.owner;

  /// Gives [playlistId] to [viewerId] alone (null = everyone in the
  /// household again). Only that profile sees it then; when it has its own
  /// sync the playlist goes with it.
  Future<void> setPlaylistOwner(String playlistId, String? viewerId) async {
    final session = _sessionFor(playlistId);
    if (session == null || session.profile.owner == viewerId) return;
    await updatePlaylist(viewerId == null
        ? session.profile.copyWith(clearOwner: true)
        : session.profile.copyWith(owner: viewerId));
    if (viewerId != null && !session.profile.enabled) {
      await setPlaylistProfiles(playlistId, {viewerId});
    }
    debugPrint('PlaylistManager: playlist ..${_tail(playlistId)} belongs to '
        '${viewerId == null ? 'the household' : 'one profile'}');
    _invalidateFavoriteCatalog(clear: true);
    notifyListeners();
  }

  /// Shows [playlistId] to exactly [viewerIds]; none = off for the
  /// household (stops loading, every profile's own choice cleared).
  Future<void> setPlaylistProfiles(
      String playlistId, Set<String> viewerIds) async {
    final session = _sessionFor(playlistId);
    if (session == null) return;
    final viewers = _viewerIds();
    final anyone = viewers.any(viewerIds.contains);
    for (final v in viewers) {
      final off = _storage.getPlaylistsOff(viewerId: v);
      final want = anyone && !viewerIds.contains(v);
      if (off.contains(playlistId) == want) continue;
      await _storage.setPlaylistsOff(
          want ? {...off, playlistId} : (off..remove(playlistId)),
          viewerId: v);
    }
    _viewerOff = _storage.getPlaylistsOff();
    debugPrint('PlaylistManager: playlist ..${_tail(playlistId)} shown to '
        '${viewerIds.where(viewers.contains).length} of ${viewers.length} '
        'profile(s)');
    // Starred movies / shows of a playlist just hidden or shown.
    _invalidateFavoriteCatalog(clear: true);
    if (session.profile.enabled != anyone) {
      await setPlaylistEnabled(playlistId, anyone);
    } else {
      notifyListeners();
    }
    unawaited(ensureFavoriteCatalogLoaded());
  }

  bool _onFor(String viewerId, String playlistId) =>
      isPlaylistLoaded(playlistId) && !_offFor(viewerId, playlistId);

  bool _offFor(String viewerId, String playlistId) =>
      _storage.getPlaylistsOff(viewerId: viewerId).contains(playlistId);

  /// Every profile on this device (Main always first).
  List<String> _viewerIds() => [
        AppConstants.mainViewerId,
        for (final p in _storage.getViewerProfiles())
          if (p.id != AppConstants.mainViewerId) p.id,
      ];

  static String _tail(String id) =>
      id.length > 4 ? id.substring(id.length - 4) : id;

  /// True if any *enabled* playlist is Xtream mode — gates Xtream-only UI
  /// (the TV Shows tab, Full Catalog Sync, etc.). With a mixed M3U +
  /// Xtream setup, that UI shows up because at least one playlist can use
  /// it; per-playlist screens (Group Management, Playlist Manager's detail
  /// panel) check `PlaylistProfile.isXtream` directly instead.
  bool get isXtream => _enabledSessionsSorted.any((s) => s.isXtream);

  /// Some enabled playlist keeps its movies and shows in the catalog
  /// database (every Xtream one, and an M3U one stored by `M3uImport`):
  /// search them there.
  bool get hasCatalogDb => _enabledSessionsSorted.any((s) => s.catalogInDb);

  /// [playlistId]'s movies and shows are in the catalog database.
  bool catalogInDbFor(String playlistId) =>
      _sessionFor(playlistId)?.catalogInDb ?? false;

  // --- Init / migration -----------------------------------------------------

  Future<void> init() async {
    _invalidateFavoriteCatalog(clear: true);
    LiveStreamFormat.hlsAccounts = () => [
          for (final s in _sessions)
            if (s.profile.isXtream &&
                s.profile.liveHls &&
                (s.profile.xtreamUsername ?? '').isNotEmpty)
              '/live/${s.profile.xtreamUsername}/${s.profile.xtreamPassword}/',
        ];
    // Set synchronously, before the first `await` — matches the old
    // single-playlist behavior where whatever's on screen the instant it
    // renders needs to already read "loading", not a flash of "no
    // channels found" from a still-empty, not-yet-started PlaylistManager.
    _initializing = true;
    notifyListeners();
    try {
      await _migrateLegacySinglePlaylist();
      await _reconcileFavoritesFromDbOnce();

      _catalogDb.isVodFavorite = (id) => _favoriteIds.contains(id);
      _catalogDb.isSeriesFavorite = (id) => _favoriteSeriesIds.contains(id);

      _favoriteIds = _storage.getFavorites();
      _favoritesViewer = _storage.getActiveViewerId();
      _favoriteSeriesIds = _storage.getFavoriteSeries();
      _activeViewerRestricted = _activeViewerIsRestricted();
      _viewerOff = _storage.getPlaylistsOff();
      _myGroups.load(_storage.getMyGroups());
      _loadVodGroups();
      _myGroupColors = _storage.getGroupColors(GroupColor.ownScope);
      _logFavorites('start');

      _sessions
        ..clear()
        ..addAll(_storage.getPlaylists().map(_newSession));

      notifyListeners();
      // Every enabled playlist restores (from its own cache, or a fresh
      // network load if there's none yet) in parallel — each one notifies
      // independently via its own `onNotify`, so the UI fills in
      // playlist-by-playlist rather than waiting for the slowest one.
      await Future.wait(_loadedSessionsSorted.map((s) => s.restoreOrLoad()));
      await ensureFavoriteCatalogLoaded();
    } finally {
      _initializing = false;
      notifyListeners();
    }
  }

  /// Manual "Retry" action for the connection-failed empty state (Live TV,
  /// Movies/TV Shows). Only re-runs sessions that are actually in an error
  /// state — not every enabled playlist — so this can't turn into the same
  /// "hammer the server with more requests than it wants" problem
  /// `XtreamApiService.maxConnections` was added to prevent for the
  /// concurrent-category-fetch path; a manual, user-initiated single retry
  /// is a different, much smaller thing than that was.
  Future<void> retryFailedConnections() async {
    await Future.wait(_loadedSessionsSorted
        .where((s) => s.error != null)
        .map((s) => s.restoreOrLoad()));
    _invalidateFavoriteCatalog(clear: true);
    await ensureFavoriteCatalogLoaded();
  }

  /// Upgrading from the pre-multi-playlist version: the old single set of
  /// global scalar prefs (server/username/password, hidden/favorited
  /// groups, sync frequency) becomes one `PlaylistProfile` under a fixed,
  /// traceable id (`'migrated_default'`) rather than a random one — so
  /// support/logs can recognize it. Guarded so this only ever runs once.
  Future<void> _migrateLegacySinglePlaylist() async {
    if (_storage.getMigratedToMultiPlaylist()) return;
    if (_storage.getPlaylists().isNotEmpty) {
      // Fresh install of a version that already has multi-playlist
      // support — nothing to migrate, but still guard so this check
      // itself doesn't run on every future launch.
      await _storage.setMigratedToMultiPlaylist(true);
      return;
    }

    const migratedId = 'migrated_default';
    final mode = _storage.getLegacyPlaylistMode();
    final m3uUrl = _storage.getLegacyM3uUrl();
    final xtreamServer = _storage.getLegacyXtreamServer();
    final hasLegacyPlaylist =
        (mode == 'xtream' && xtreamServer != null && xtreamServer.isNotEmpty) ||
            (mode == 'm3u' && m3uUrl != null && m3uUrl.isNotEmpty);

    if (hasLegacyPlaylist) {
      final profile = PlaylistProfile(
        id: migratedId,
        name: 'My Playlist',
        mode: mode,
        m3uUrl: m3uUrl,
        epgUrl: _storage.getLegacyEpgUrl(),
        xtreamServer: xtreamServer,
        xtreamUsername: _storage.getLegacyXtreamUsername(),
        xtreamPassword: _storage.getLegacyXtreamPassword(),
        enabled: _storage.getLegacyPlaylistEnabled(),
        sortOrder: 0,
        syncFrequencyDays: _storage.getLegacySyncFrequencyDays(),
        createdAt: DateTime.now(),
      );
      await _storage.setPlaylists([profile]);
      await _storage.setHiddenGroups(
          migratedId, _storage.getLegacyHiddenGroups());
      await _storage.setFavoritedGroups(
          migratedId, _storage.getLegacyFavoritedGroups());
      final legacyLastSync = _storage.getLegacyLastFullSyncAt();
      if (legacyLastSync != null) {
        await _storage.setLastFullSyncAt(migratedId, legacyLastSync);
      }

      // Existing favorite ids were saved before id-prefixing existed —
      // rewrite them to the new '$playlistId::$rawId' shape (see
      // Channel.playlistId's doc comment) or they'd silently stop
      // matching anything post-migration. This is the single most
      // failure-prone step in the whole migration; a bug here would
      // silently drop a user's favorites with no visible error.
      final oldFavorites = _storage.getFavorites();
      await _storage
          .setFavorites(oldFavorites.map((id) => '$migratedId::$id').toSet());
      final oldSeriesFavorites = _storage.getFavoriteSeries();
      await _storage.setFavoriteSeries(
          oldSeriesFavorites.map((id) => '$migratedId::series_$id').toSet());
    }

    await _storage.setMigratedToMultiPlaylist(true);
  }

  // --- Viewer profiles --------------------------------------------------
  // `ViewerProfileService` owns profile CRUD and the actual switch
  // sequence; this class only needs the two things a switch changes for
  // *catalog* state — which favorites are active, and whether group
  // visibility is a blocklist or an allowlist (see `PlaylistSession
  // ._loadViewerScopedState`'s doc comment).

  /// Send log: whose favourites were just read and how many per playlist
  /// (LOG-LGX8TV: a tester's favourites were gone after each update while
  /// he synced 3 devices). `elsewhere` = ids of a playlist this device
  /// doesn't have.
  void _logFavorites(String when) {
    final viewer = _favoritesViewer;
    final here = {for (final p in _storage.getPlaylists()) p.id};
    final per = <String, int>{};
    var elsewhere = 0;
    for (final id in _favoriteIds) {
      final at = id.indexOf('::');
      final p = at < 0 ? '' : id.substring(0, at);
      if (here.contains(p)) {
        per[p] = (per[p] ?? 0) + 1;
      } else {
        elsewhere++;
      }
    }
    debugPrint('Favorites: $when '
        'viewer=${viewer == AppConstants.mainViewerId ? 'main' : 'profile ..${viewer.length > 4 ? viewer.substring(viewer.length - 4) : viewer}'} '
        'n=${_favoriteIds.length}'
        '${per.entries.map((e) => ' ${e.key}:${e.value}').join()}'
        '${elsewhere == 0 ? '' : ' elsewhere=$elsewhere'}');
  }

  bool _activeViewerIsRestricted() {
    final activeId = _storage.getActiveViewerId();
    if (activeId == AppConstants.mainViewerId) return false;
    for (final profile in _storage.getViewerProfiles()) {
      if (profile.id == activeId) return profile.isRestricted;
    }
    return false;
  }

  /// Called by `ViewerProfileService.switchTo` once the new viewer id is
  /// already persisted (`StorageService.setActiveViewerId`) — reloads every
  /// session's favorited/hidden-groups/hidden-channels state and re-stamps
  /// `isFavorite` on every already-loaded `Channel`/`XtreamSeries` for the
  /// newly-active viewer. Deliberately never touches the network — a
  /// profile switch should feel instant, and the actual catalog (as
  /// opposed to which parts of it are hidden/favorited) is shared across
  /// every viewer regardless.
  void applyActiveViewer() {
    // Another profile's playlists may have event channels this one skipped.
    if (_eventRefreshTimer != null) {
      unawaited(Future<void>.delayed(const Duration(seconds: 20),
          refreshEventChannelsIfStale));
    }
    _invalidateFavoriteCatalog(clear: true);
    _activeViewerRestricted = _activeViewerIsRestricted();
    _viewerOff = _storage.getPlaylistsOff();
    _favoriteIds = _storage.getFavorites();
    _favoritesViewer = _storage.getActiveViewerId();
    _logFavorites('reload');
    _savedLiveChecked.clear();
    _favoriteSeriesIds = _storage.getFavoriteSeries();
    _myGroups.load(_storage.getMyGroups());
    _loadVodGroups();
    _myGroupColors = _storage.getGroupColors(GroupColor.ownScope);
    _reloadingViewer = true;
    try {
      for (final session in _sessions) {
        // Another profile: groups the PIN opened are locked again.
        session.closeGroupLocks();
        session.reloadViewerState();
        session.restampFavorites();
      }
    } finally {
      _reloadingViewer = false;
    }
    // Checked once every playlist holds the new profile's order, hides and
    // editor layer (a check follows ids into other playlists' backups).
    for (final session in _sessions) {
      _checkSavedLive(session);
    }
    unawaited(ensureFavoriteCatalogLoaded());
    notifyListeners();
  }

  /// One-time migration safety net for moving favorites off
  /// `CatalogDatabase`'s own `is_favorite` column onto callback-based reads
  /// — see `CatalogDatabase.isVodFavorite`'s doc comment for the drift this
  /// closes. Unions every VOD/series row the database's column still has
  /// set into Main's prefs favorite set, so a favorite that somehow only
  /// ever made it into the database (not the prefs set `toggleFavorite`
  /// actually writes) doesn't silently disappear the moment this version
  /// stops reading that column. Runs at most once per install, ever —
  /// guarded, not once per launch — and only ever touches Main's keys
  /// (this runs before any viewer other than Main can exist).
  /// Every movie with the provider's TMDB id in the enabled playlists'
  /// catalogs, as (channel id, TMDB id), straight from the database: the
  /// Trakt / Simkl backfill must not depend on which categories the launch
  /// pre-load reached (`TrackerSync.syncCatalog`).
  Future<List<(String, String)>> catalogMovieTmdbIds() async {
    final ids = _sessions.map((s) => s.profile.id).toList();
    try {
      return await _catalogDb.vodTmdbIds(ids);
    } catch (e) {
      debugPrint('PlaylistManager: catalog TMDB ids failed: $e');
      return const [];
    }
  }

  Future<void> _reconcileFavoritesFromDbOnce() async {
    if (_storage.getFavoritesDbReconciled()) return;
    final playlistIds = _storage.getPlaylists().map((p) => p.id).toList();
    if (playlistIds.isNotEmpty) {
      final dbVod = await _catalogDb.getAllFavoriteVod(playlistIds);
      final dbSeries = await _catalogDb.getAllFavoriteSeries(playlistIds);
      if (dbVod.isNotEmpty || dbSeries.isNotEmpty) {
        final favorites = _storage.getFavorites()
          ..addAll(dbVod.map((c) => c.id));
        final seriesFavorites = _storage.getFavoriteSeries()
          ..addAll(dbSeries.map((s) => s.id));
        await _storage.setFavorites(favorites);
        await _storage.setFavoriteSeries(seriesFavorites);
      }
    }
    await _storage.setFavoritesDbReconciled(true);
  }

  // --- Add / update / remove / enable ---------------------------------------

  Future<void> addPlaylist(PlaylistProfile profile) async {
    final updated = [..._storage.getPlaylists(), profile];
    await _storage.setPlaylists(updated);
    _sessions.add(_newSession(profile));
    notifyListeners();
  }

  PlaylistSession _newSession(PlaylistProfile profile) {
    late final PlaylistSession session;
    session = PlaylistSession(
      profile: profile,
      storage: _storage,
      catalogDb: _catalogDb,
      favoriteIds: () => _favoriteIds,
      favoriteSeriesIds: () => _favoriteSeriesIds,
      isRestrictedViewer: () => _activeViewerRestricted,
      onNotify: notifyListeners,
      myGroupOf: _myGroupOf,
    )
      ..beforeM3uDownload = _startThroughXtream
      ..isOwnGroup = ((title) => _myGroups.contains(title))
      ..isShown = (() => _shown(session))
      ..movedGroupsOf = (() => _movedGroupsOf(profile.id))
      ..liveGroupsToken = _liveCountsSignature
      ..onEditsApplied = () {
        // The editor's channel numbers are stamped in place.
        ChannelNumbers.forget();
        recomputeMerge();
        _checkSavedLive(session);
      }
      ..onPlaylistGuides =
          (urls) => unawaited(_keepPlaylistGuides(session, urls));
    return session;
  }

  /// Guides that just became some playlist's own (its list names them and
  /// no guide was typed): main.dart loads them at once instead of at the
  /// next timed guide update.
  void Function(List<EpgSource> sources)? onGuidesFound;

  /// Saves the guides [session]'s M3U names ([PlaylistProfile
  /// .playlistEpgUrls]) when they changed, and hands the new ones in use to
  /// [onGuidesFound].
  Future<void> _keepPlaylistGuides(
      PlaylistSession session, List<String> urls) async {
    final before = session.profile.playlistEpgUrls;
    if (before != null && listEquals(before, urls)) return;
    if (_sessionFor(session.profile.id) != session) return;
    final profile = session.profile.copyWith(playlistEpgUrls: urls);
    await updatePlaylist(profile);
    debugPrint('PlaylistGuides: ${profile.id} names ${urls.length} '
        'guide(s)${profile.epgUrl?.isNotEmpty ?? false ? ' (typed one used)' : ''}');
    if (!PlaylistsHere.used(_storage, profile) ||
        (profile.epgUrl?.isNotEmpty ?? false)) {
      return;
    }
    final added = [
      for (final url in urls)
        if (!(before ?? const <String>[]).contains(url)) url
    ];
    if (added.isEmpty) return;
    onGuidesFound?.call([
      for (final url in added)
        (url: url, knownChannelIds: knownChannelIdsFor(profile.id))
    ]);
  }

  /// A playlist read another way (M3U <-> Xtream: an Xtream panel's M3U
  /// link goes through its Xtream login, or back to the M3U when that
  /// fails): same id and settings, but the other kind's catalog is
  /// dropped and a fresh session replaces the old one.
  Future<void> switchPlaylistType(PlaylistProfile profile) async {
    await _sessionFor(profile.id)?.deleteM3uFiles();
    await _catalogDb.clearForPlaylist(profile.id);
    await _storage.setPlaylists([
      for (final p in _storage.getPlaylists()) p.id == profile.id ? profile : p
    ]);
    final index = _sessions.indexWhere((s) => s.profile.id == profile.id);
    final fresh = _newSession(profile);
    if (index >= 0) {
      _sessions[index] = fresh;
    } else {
      _sessions.add(fresh);
    }
    if (_foregroundSession?.profile.id == profile.id) _foregroundSession = null;
    notifyListeners();
  }

  /// Playlists XtreamSwitch looked at this run: asked once, not at every
  /// update.
  final _xtreamAsked = <String>{};

  /// Tests: the Xtream login of each link may be asked for again.
  @visibleForTesting
  void debugForgetXtreamAsked() => _xtreamAsked.clear();

  /// A link found without a usable Xtream login is asked again after this
  /// ([StorageService.getXtreamSwitchChecked]; a new link at once).
  static const xtreamRecheckAfter = Duration(days: 7);

  /// Why [profile] must stay an M3U, or null. Its channel ids change with
  /// an Xtream login (M3U: tvg-id or `ch_N`; Xtream: the EPG id or
  /// `xt_live_N`), so anything saved under them would be lost: favourites,
  /// hidden channels, editor edits, own groups, guide links, channel order,
  /// Recall, catch-up and watch positions ([StorageService.channelDataFor],
  /// every profile). Automatic switches also leave File playlists alone,
  /// and playlists with their own WireGuard tunnel or DNS choice (the
  /// Xtream requests would be a new path for them). [userAsked]: Edit login
  /// (Add Playlist sets the tunnel up itself), only the data counts.
  String? xtreamSwitchBlocker(PlaylistProfile profile,
      {bool userAsked = false}) {
    if (!userAsked) {
      if (profile.localFile) return 'a file playlist';
      if (_storage.getWireGuardPlaylists().containsKey(profile.id)) {
        return 'its WireGuard tunnel';
      }
      final dns = _storage.getPlaylistDns()[profile.id];
      if (dns != null && dns != 'system') return 'its DNS choice';
    }
    final kept = _storage.channelDataFor(profile.id);
    return kept.isEmpty
        ? null
        : 'saved under its channel ids (${kept.join(', ')})';
  }

  /// An M3U playlist that is an Xtream panel's whole-catalog `get.php`
  /// export (or a short link to one), read through the panel's Xtream login
  /// (XtreamSwitch) before its list downloads, as Add Playlist does when
  /// one is saved. Playlists that came through sync, or were added before
  /// that, stayed M3U: GitHub #38, a synced playlist whose `get.php` sent
  /// the TV a one-entry list while TiviMate's Xtream login had everything
  /// (owner, 2026-12-06). Owner: "make sure it won't break anything": only
  /// when nothing would be lost ([xtreamSwitchBlocker], checked before any
  /// request); no login / a refusal keeps the M3U and the link isn't asked
  /// again for [xtreamRecheckAfter]. True = switched (a new session).
  Future<bool> _switchToXtream(PlaylistSession session) async {
    final profile = session.profile;
    final link = profile.m3uUrl ?? '';
    if (profile.isXtream ||
        profile.localFile ||
        link.isEmpty ||
        !_xtreamAsked.add(profile.id)) {
      return false;
    }
    final getPhp = XtreamHelper.fromM3uUrl(link) != null;
    if (getPhp && !XtreamSwitch.plainExport(link)) return false;
    final hash = XtreamSwitch.linkHash(link);
    final checked = _storage.getXtreamSwitchChecked(profile.id);
    if (checked != null &&
        checked.link == hash &&
        DateTime.now().difference(checked.at) < xtreamRecheckAfter) {
      return false;
    }
    final blocker = xtreamSwitchBlocker(profile);
    if (blocker != null) {
      if (getPhp) {
        debugPrint('XtreamSwitch: playlist ${_shortId(profile.id)} stays an '
            'M3U: $blocker');
      }
      return false;
    }
    final xtream = await XtreamSwitch.profileFor(profile,
        timeout: const Duration(seconds: 15), plainOnly: true);
    if (xtream == null) {
      await _storage.setXtreamSwitchChecked(profile.id, hash);
      return false;
    }
    debugPrint('XtreamSwitch: playlist ${_shortId(profile.id)} now reads '
        'through its Xtream login');
    await switchPlaylistType(xtream);
    return true;
  }

  static String _shortId(String id) =>
      id.length > 4 ? '..${id.substring(id.length - 4)}' : id;

  /// [PlaylistSession.beforeM3uDownload]: a switched playlist starts its new
  /// session at once.
  Future<bool> _startThroughXtream(PlaylistSession session) async {
    if (!await _switchToXtream(session)) return false;
    await _sessionFor(session.profile.id)?.restoreOrLoad();
    return true;
  }

  Future<void> updatePlaylist(PlaylistProfile profile) async {
    final updated = _storage
        .getPlaylists()
        .map((p) => p.id == profile.id ? profile : p)
        .toList();
    await _storage.setPlaylists(updated);
    final session = _sessionFor(profile.id);
    if (session != null) session.profile = profile;
    notifyListeners();
  }

  /// Commits a drag-reordered priority list for one tab — see
  /// `PlaylistProfile.liveSortOrder`'s doc comment. [orderedPlaylistIds]
  /// is every enabled playlist's id, first-to-last in the order the user
  /// just arranged them in [PlaylistPriorityScreen]; this stamps 0, 1, 2,
  /// ... onto that tab's override field for each one in turn. One storage
  /// write and one notify for the whole list, not one per playlist —
  /// dragging already fires this on every drop, and nothing here needs
  /// per-item granularity the way a single playlist's own settings edit
  /// does.
  Future<void> setCategoryPriority(
      String tabCategory, List<String> orderedPlaylistIds) async {
    final all = _storage.getPlaylists();
    final updated = all.map((p) {
      final index = orderedPlaylistIds.indexOf(p.id);
      if (index == -1) return p;
      return switch (tabCategory) {
        'tv' => p.copyWith(liveSortOrder: index),
        'vod' => p.copyWith(vodSortOrder: index),
        'series' => p.copyWith(seriesSortOrder: index),
        _ => p,
      };
    }).toList();
    await _storage.setPlaylists(updated);
    for (final profile in updated) {
      final session = _sessionFor(profile.id);
      if (session != null) session.profile = profile;
    }
    notifyListeners();
  }

  Future<void> removePlaylist(String playlistId) async {
    final removed =
        _storage.getPlaylists().where((p) => p.id == playlistId).firstOrNull;
    if (removed != null) {
      await LocalPlaylistFiles().delete(removed.m3uUrl);
    }
    final updated =
        _storage.getPlaylists().where((p) => p.id != playlistId).toList();
    await _storage.setPlaylists(updated);
    await _sessionFor(playlistId)?.deleteM3uFiles();
    _sessions.removeWhere((s) => s.profile.id == playlistId);
    for (final v in _viewerIds()) {
      final off = _storage.getPlaylistsOff(viewerId: v);
      if (off.remove(playlistId)) {
        await _storage.setPlaylistsOff(off, viewerId: v);
      }
    }
    _viewerOff = _storage.getPlaylistsOff();
    await _catalogDb.clearForPlaylist(playlistId);
    // Its live list and category lists stayed in the cache folder for ever.
    await _storage.deletePlaylistCacheFiles({playlistId});
    if (_foregroundSession?.profile.id == playlistId) _foregroundSession = null;
    notifyListeners();
  }

  /// Storage page: the playlists no profile uses (turned off in Playlist
  /// Manager), and catalog rows of playlists that are gone.
  Future<({Set<String> off, Set<String> gone})> idleCatalogPlaylists() async {
    final playlists = _storage.getPlaylists();
    final known = {for (final p in playlists) p.id};
    final off = {
      for (final p in playlists)
        if (!p.enabled) p.id
    };
    final stored = (await _catalogDb.rowsPerPlaylist()).keys;
    return (
      off: off,
      gone: {
        for (final id in stored)
          if (!known.contains(id)) id
      },
    );
  }

  /// Storage page's Free space from turned-off playlists (only from there,
  /// never by itself): their movies, shows and episodes, their cache files,
  /// and rows of playlists that are gone. A playlist turned on again gets a
  /// fresh session and downloads its lists and catalog again, as a new one
  /// would. Returns the playlists cleared.
  Future<int> freeTurnedOffPlaylists() async {
    final idle = await idleCatalogPlaylists();
    for (final id in idle.off) {
      await _sessionFor(id)?.deleteM3uFiles();
      await _catalogDb.clearForPlaylist(id);
      final index = _sessions.indexWhere((s) => s.profile.id == id);
      if (index >= 0) _sessions[index] = _newSession(_sessions[index].profile);
      if (_foregroundSession?.profile.id == id) _foregroundSession = null;
    }
    for (final id in idle.gone) {
      await _catalogDb.clearForPlaylist(id);
    }
    await _storage.deletePlaylistCacheFiles({...idle.off, ...idle.gone});
    debugPrint('Storage: freed ${idle.off.length} turned-off playlist(s), '
        '${idle.gone.length} gone');
    notifyListeners();
    return idle.off.length + idle.gone.length;
  }

  /// Settings > Profiles > Show here / Profiles on this device changed:
  /// playlists a profile now offered here uses load. One no longer used
  /// here stays in memory until the next start, unloaded then.
  Future<void> profilesHereChanged() async {
    final now = [
      for (final s in _loadedSessionsSorted)
        if (s.channels.isEmpty && s.liveChannels.isEmpty) s
    ];
    debugPrint('PlaylistsHere: ${_loadedSessionsSorted.length} of '
        '${_sessions.where((s) => s.profile.enabled).length} playlist(s) used '
        'on this device${now.isEmpty ? '' : ', ${now.length} to load'}');
    await Future.wait(now.map((s) => s.restoreOrLoad()));
    notifyListeners();
  }

  Future<void> setPlaylistEnabled(String playlistId, bool enabled) async {
    final session = _sessionFor(playlistId);
    if (session == null) return;
    session.profile = session.profile.copyWith(enabled: enabled);
    await updatePlaylist(session.profile);
    if (enabled && session.channels.isEmpty && session.liveChannels.isEmpty) {
      await session.restoreOrLoad();
    }
    notifyListeners();
  }

  /// Adds an alternate server URL for this playlist to fall back to when
  /// its primary can't be reached (see
  /// `PlaylistSession._connectWithFallback`). No connection is attempted
  /// here — an unreachable backup is exactly what this list is *for*, so
  /// refusing to save one that happens to be down right now would be
  /// backwards. Ignores blanks and anything already in the list
  /// (including the primary itself, which is always tried anyway).
  Future<void> addBackupServer(String playlistId, String server) async {
    final session = _sessionFor(playlistId);
    if (session == null) return;
    final normalized = server.trim();
    if (normalized.isEmpty) return;
    final profile = session.profile;
    if (normalized == profile.xtreamServer ||
        profile.backupServers.contains(normalized)) {
      return;
    }
    profile.backupServers = [...profile.backupServers, normalized];
    await updatePlaylist(profile);
  }

  /// Records which server actually answered, so the next connect starts
  /// there. Called from the playback side too — a live stream that had to
  /// fall back to a backup mid-watch has just proven which server is
  /// carrying this account right now, and the catalog side should start
  /// from that one rather than rediscovering it on the next launch.
  Future<void> rememberWorkingServer(String playlistId, String server) async {
    final session = _sessionFor(playlistId);
    if (session == null) return;
    if (session.profile.lastWorkingServer == server) return;
    session.profile.lastWorkingServer = server;
    await updatePlaylist(session.profile);
  }

  Future<void> removeBackupServer(String playlistId, String server) async {
    final session = _sessionFor(playlistId);
    if (session == null) return;
    final profile = session.profile;
    profile.backupServers =
        profile.backupServers.where((s) => s != server).toList();
    // Whatever this playlist last connected through has to go too if it
    // was the server just removed, or the next connect would keep
    // preferring a hostname the user deliberately deleted.
    if (profile.lastWorkingServer == server) profile.lastWorkingServer = null;
    await updatePlaylist(profile);
  }

  /// Runs this playlist's fresh network load (Xtream login or M3U fetch),
  /// showing the blocking "Updating Content" screen the whole time — used
  /// by both a brand-new playlist's first add and re-saving an existing
  /// one's edited login details. Sets [_foregroundSession] so
  /// `CatalogSyncBody`'s progress fields reflect this specific playlist.
  Future<void> loadPlaylist(String playlistId) async {
    final session = _sessionFor(playlistId);
    if (session == null) return;
    _foregroundSession = session;
    if (session.isXtream) {
      await session.loadFromXtream();
    } else {
      final url = session.profile.m3uUrl;
      if (url == null || url.isEmpty) {
        // Nothing to load.
      } else if (await _switchToXtream(session)) {
        // Read through its Xtream login now: loaded as an Xtream playlist.
        return loadPlaylist(playlistId);
      } else {
        await session.loadFromUrl(url);
      }
    }
    _invalidateFavoriteCatalog(clear: true);
    await ensureFavoriteCatalogLoaded();
    notifyListeners();
  }

  // --- Merged catalog getters ------------------------------------------------

  /// Live-browsable channels for every enabled playlist — `liveChannels`
  /// for an Xtream session, the flat M3U list for an M3U one (M3U mode has
  /// no separate live/VOD/series storage split, unlike Xtream).
  List<Channel> get channels => _enabledSessionsSortedFor('tv')
      .expand((s) => s.isXtream ? s.liveChannels : s.channels)
      .toList();

  List<Channel> get allCachedVod =>
      _enabledSessionsSortedFor('vod').expand((s) => s.allCachedVod).toList();
  List<XtreamSeries> get allCachedSeries => _enabledSessionsSortedFor('series')
      .expand((s) => s.allCachedSeries)
      .toList();

  List<M3uGroup> get tvGroups =>
      _enabledSessionsSortedFor('tv').expand((s) => s.tvGroups).toList();
  List<M3uGroup> get vodGroups =>
      _enabledSessionsSortedFor('vod').expand((s) => s.vodGroups).toList();
  List<M3uGroup> get seriesGroups => _enabledSessionsSortedFor('series')
      .expand((s) => s.seriesGroups)
      .toList();

  int? vodCategoryTotalCount(String playlistId, String categoryName) =>
      _sessionFor(playlistId)?.vodCategoryTotalCountFor(categoryName);
  int? seriesCategoryTotalCount(String playlistId, String categoryName) =>
      _sessionFor(playlistId)?.seriesCategoryTotalCountFor(categoryName);

  /// The most recently-added movies across every enabled playlist — the TV
  /// layout's "What's New" carousel. Xtream-only by nature: an M3U playlist
  /// carries no "when did this show up" data at all (see `Channel.addedAt`),
  /// so its rows have nothing to sort by and are left out entirely rather
  /// than appearing in an arbitrary order.
  ///
  /// Reads whatever the catalog database already holds — the existing full
  /// sync/on-demand category loads are what put it there. Before any of
  /// that has run, this is simply empty (an empty carousel, never an error).
  /// Recently *added* is not the same as recently *released* — a provider
  /// adding a 1996 film today would otherwise headline "What's New" with
  /// it. Candidates stay ordered newest-added-first (so the last month's
  /// additions lead), but anything whose title carries a release year
  /// older than the current one is dropped. A wider pool than [limit] is
  /// fetched because most of it gets filtered out.
  /// Which *titles* lead "What's New" is still decided by [_thisYearOnly]
  /// above — added-date order, same as always. A TMDB key only changes how
  /// those already-chosen few are *ordered* against each other, by real
  /// release date instead of added-date, when one's been set (see
  /// [refreshWhatsNewTmdbIfDue] for where [Channel.releaseDate] actually
  /// gets populated — never here, this is a plain, fast, no-network read).
  /// The shared "recently added, filtered" pool both [whatsNewVod] (picks
  /// the final display set from it) and [refreshWhatsNewTmdbIfDue] (TMDB-
  /// enriches a wider slice of it than ever actually gets shown) draw
  /// from — [poolSize] differs between the two callers specifically so
  /// enrichment can look at more candidates than the carousel displays at
  /// once (see [refreshWhatsNewTmdbIfDue]'s doc comment for why that gap
  /// matters).
  Future<List<Channel>> _whatsNewVodCandidates(int poolSize) async {
    final rows = await _catalogDb.getRecentlyAddedVod(_enabledXtreamPlaylistIds,
        limit: poolSize);
    // Prefer whichever instance the main Movies browse grid already has
    // loaded in memory for the same item over the fresh, disposable copy
    // getRecentlyAddedVod just built from a DB row — TmdbEnrichmentService
    // mutates whatever object it's handed *in place*; enriching this
    // method's own throwaway copy left the grid's already-loaded Channel
    // (a separate instance for the same id) never finding out, reported
    // directly as the main hero banner not picking up a backdrop that
    // What's New itself already showed for the exact same title. Keyed
    // once up front rather than searched per row.
    final loaded = {for (final c in allCachedVod) c.id: c};
    final canonical = rows.map((c) => loaded[c.id] ?? c).toList();
    // A restricted viewer's hidden groups never headline What's New — see
    // `_isHiddenForActiveViewer`'s doc comment.
    // Nor a category the provider no longer lists (its rows stay until a
    // content update prunes them).
    final listed = <String, Set<String>?>{};
    final visible = canonical.where((c) =>
        !_isHiddenForActiveViewer(c.playlistId, c.group, 'vod') &&
        ((listed[c.playlistId] ??= listedVodCategories(c.playlistId))
                ?.contains(c.group) ??
            true));
    return _thisYearOnly(visible, (c) => c.name)
        .where((c) => _notKnownStale(c.releaseDate))
        .toList();
  }

  /// The curated TMDB-trending selection [refreshWhatsNewTmdbIfDue] built
  /// (see `AppConstants.keyWhatsNewVodIds`'s doc comment), filtered back
  /// down to what's actually visible/still-cached right now — empty
  /// means "no TMDB key", "never refreshed yet", or "everything matched
  /// is since hidden/gone", any of which falls back to
  /// [_whatsNewVodCandidates] in [whatsNewVod] itself.
  Future<List<Channel>> _curatedWhatsNewVod(int limit) async {
    final ids = _storage.getWhatsNewVodIds();
    if (ids.isEmpty) return const [];
    final rows = await _catalogDb.getVodByIds(ids);
    final loaded = {for (final c in allCachedVod) c.id: c};
    final byId = {for (final c in rows) c.id: loaded[c.id] ?? c};
    final picked = <Channel>[];
    // getVodByIds doesn't preserve order (SQL IN doesn't promise it) —
    // walking the original [ids] order here is what actually keeps the
    // carousel trending-ordered.
    for (final id in ids) {
      final c = byId[id];
      // Saved ids can belong to a playlist disabled since: playing one
      // showed "Select a channel to start watching" (owner, 2026-10-18).
      if (c != null &&
          isPlaylistEnabled(c.playlistId) &&
          !_isHiddenForActiveViewer(c.playlistId, c.group, 'vod') &&
          (listedVodCategories(c.playlistId)?.contains(c.group) ?? true)) {
        picked.add(c);
      }
      if (picked.length >= limit) break;
    }
    return picked;
  }

  /// The saved TMDB-trending ids exist but none matches an enabled playlist
  /// any more (playlists switched since the weekly refresh): What's New fell
  /// back to "recently added" — on one provider, all anime (owner,
  /// 2026-10-18). Rebuild the list once per session, in the background.
  final Set<String> _staleWhatsNewTried = {};

  /// Once a day for each profile and set of playlists: switching to another
  /// profile and back never matches the catalog again.
  void _refreshStaleWhatsNew(List<String> savedIds) {
    if (savedIds.isEmpty) return;
    final built = _whatsNewBuiltFor();
    if (_storage.getWhatsNewBuiltFor() == built ||
        !_staleWhatsNewTried.add('${_storage.getActiveViewerId()}|$built')) {
      return;
    }
    unawaited(refreshWhatsNewTmdbIfDue(force: true));
  }

  /// Today and the playlists a What's New list is matched against.
  String _whatsNewBuiltFor() {
    final now = DateTime.now();
    final playlists = _enabledXtreamPlaylistIds..sort();
    return '${now.year}-${now.month}-${now.day}|${playlists.join(',')}';
  }

  Future<List<Channel>> whatsNewVod({int limit = 5}) async {
    if (_storage.getTmdbApiKey()?.isNotEmpty ?? false) {
      final curated = await _curatedWhatsNewVod(limit);
      if (curated.isNotEmpty) return curated;
      _refreshStaleWhatsNew(_storage.getWhatsNewVodIds());
    }
    // Fallback: no TMDB key, or a key but nothing curated yet (first
    // launch with a fresh key, before the first refresh has actually
    // run) — the old provider "recently added" behavior, same as always.
    final candidates = await _whatsNewVodCandidates(limit * 40);
    final picked = _preferEnriched(candidates, limit,
        hasArt: (c) =>
            (c.backdropUrl?.isNotEmpty ?? false) ||
            (c.posterUrl?.isNotEmpty ?? false));
    if (_storage.getTmdbApiKey()?.isNotEmpty ?? false) {
      picked
          .sort((a, b) => _compareNullableDates(a.releaseDate, b.releaseDate));
    }
    return picked;
  }

  Future<List<XtreamSeries>> _whatsNewSeriesCandidates(int poolSize) async {
    final rows = await _catalogDb
        .getRecentlyAddedSeries(_enabledXtreamPlaylistIds, limit: poolSize);
    // See _whatsNewVodCandidates' matching comment just above — same
    // reasoning, same fix.
    final loaded = {for (final s in allCachedSeries) s.id: s};
    final canonical = rows.map((s) => loaded[s.id] ?? s).toList();
    final listed = <String, Set<String>?>{};
    final visible = canonical.where((s) =>
        !_isHiddenForActiveViewer(s.playlistId, s.categoryId, 'series') &&
        !GoneSeries.has(s.id) &&
        ((listed[s.playlistId] ??= listedSeriesCategories(s.playlistId))
                ?.contains(s.categoryId) ??
            true));
    return _thisYearOnly(visible, (s) => s.name)
        .where((s) => _notKnownStale(s.releaseDate))
        .toList();
  }

  /// See [_curatedWhatsNewVod]'s doc comment — same idea for series.
  Future<List<XtreamSeries>> _curatedWhatsNewSeries(int limit) async {
    final ids = _storage.getWhatsNewSeriesIds();
    if (ids.isEmpty) return const [];
    final rows = await _catalogDb.getSeriesByIds(ids);
    final loaded = {for (final s in allCachedSeries) s.id: s};
    final byId = {for (final s in rows) s.id: loaded[s.id] ?? s};
    final picked = <XtreamSeries>[];
    for (final id in ids) {
      final s = byId[id];
      if (s != null &&
          isPlaylistEnabled(s.playlistId) &&
          !_isHiddenForActiveViewer(s.playlistId, s.categoryId, 'series') &&
          (listedSeriesCategories(s.playlistId)?.contains(s.categoryId) ??
              true)) {
        picked.add(s);
      }
      if (picked.length >= limit) break;
    }
    return picked;
  }

  Future<List<XtreamSeries>> whatsNewSeries({int limit = 5}) async {
    if (_storage.getTmdbApiKey()?.isNotEmpty ?? false) {
      final curated = await _curatedWhatsNewSeries(limit);
      if (curated.isNotEmpty) return curated;
      _refreshStaleWhatsNew(_storage.getWhatsNewSeriesIds());
    }
    final candidates = await _whatsNewSeriesCandidates(limit * 40);
    final picked = _preferEnriched(candidates, limit,
        hasArt: (s) =>
            (s.backdropUrl?.isNotEmpty ?? false) ||
            (s.posterUrl?.isNotEmpty ?? false));
    if (_storage.getTmdbApiKey()?.isNotEmpty ?? false) {
      picked
          .sort((a, b) => _compareNullableDates(a.releaseDate, b.releaseDate));
    }
    return picked;
  }

  /// [_thisYearOnly] only has a title's *text* to go on (a regex for a
  /// literal year), so a title with no year written in it at all — common
  /// for series, and confirmed directly on a real provider for movies too
  /// ("FR - American Hostage", nothing dating it) — always passed that
  /// filter regardless of how old it actually is. Once a real
  /// [Channel.releaseDate]/[XtreamSeries.releaseDate] is known (cached
  /// from an earlier [TmdbEnrichmentService] pass — this itself never
  /// waits on a network call, see this class's own doc comment), it's a
  /// strictly better signal than the title-regex guess and should win:
  /// an item that's actually a decade old gets dropped here even though
  /// its title alone looked "new". Unenriched items (the common case the
  /// first time this runs) pass through unchanged — there's nothing
  /// better to go on yet, same as before this existed.
  static bool _notKnownStale(DateTime? releaseDate) {
    if (releaseDate == null) return true;
    return DateTime.now().difference(releaseDate).inDays <= 450;
  }

  /// Picks the final [limit] "What's New" items from a wider candidate
  /// pool, preferring ones TMDB actually found real artwork for — a
  /// title that's merely recently-added-but-unmatched (a provider
  /// re-ingesting a whole batch at once, a sports event that was never
  /// going to be on TMDB in the first place, ...) still sorts by recency
  /// same as before, just behind every candidate that does have one.
  /// Reported directly: one playlist's bulk-added, TMDB-unmatched batch
  /// was edging out an equally-new, successfully-matched title from a
  /// *different* playlist, simply by having a fractionally newer
  /// `added_at` — nothing here is actually playlist-aware, it just
  /// happens to fix that, since whichever playlist's catalog TMDB
  /// matches better naturally floats to the top instead. A plain
  /// `List.sort` by a boolean key isn't used here — Dart's sort isn't
  /// guaranteed stable, and scrambling the already-recency-ordered
  /// candidates *within* either tier would undo the ordering this is
  /// built on top of; partitioning with `.where()` (which does preserve
  /// order) and concatenating keeps each tier's relative order intact.
  static List<T> _preferEnriched<T>(List<T> candidates, int limit,
      {required bool Function(T) hasArt}) {
    final enriched = candidates.where(hasArt).toList();
    final unenriched = candidates.where((c) => !hasArt(c)).toList();
    return [...enriched, ...unenriched].take(limit).toList();
  }

  /// Newest first; a null date (never TMDB-enriched, or TMDB had nothing
  /// for it) always sorts last rather than being treated as oldest — same
  /// rule `GroupCatalogScreen`'s own TMDB sort uses.
  static int _compareNullableDates(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return b.compareTo(a);
  }

  /// Rebuilds "What's New"'s curated selection from TMDB's own weekly-
  /// trending titles — a deliberate rework, not a tweak: sorting by the
  /// *provider's* "recently added" timestamp (the original approach)
  /// surfaced whatever a provider happened to bulk re-ingest, mislabeled
  /// duplicates, and literal sports-event listings right alongside actual
  /// new releases, none of which TMDB could ever match — reported
  /// directly, with screenshots, as an unrecognizable carousel next to a
  /// competing app's trending-backed one that was all familiar titles.
  /// Trending itself doesn't care what any provider's own catalog
  /// metadata says at all; it only asks "is this real catalog item
  /// something TMDB says people are actually watching this week", so the
  /// result is inherently made of recognizable titles — the low-quality-
  /// poster problem and the "showing content nobody's heard of" problem
  /// turn out to be the same root cause, fixed by the same change.
  ///
  /// Walks [TmdbEnrichmentService.fetchTrendingMovies]/[fetchTrendingSeries]
  /// page by page, matching each trending title against this catalog via
  /// [CatalogDatabase.vodTitleCandidates] (`_matchTrendingVod`'s own
  /// doc comment has the match-then-stamp details), until [_curatedPoolSize]
  /// real matches are found per media type or trending data runs out.
  /// Wider than the 5 actually displayed — same reasoning as the
  /// enrichment pool before this rework had: hiding/removal between
  /// refreshes, or simply fewer than 5 trending titles happening to exist
  /// in this specific catalog, still leaves enough to show.
  ///
  /// Runs at most once a week, checked at each app launch rather than via
  /// an in-process timer — a TV app routinely gets closed between
  /// sessions, so a `Timer.periodic(Duration(days: 7))` would frequently
  /// never fire at all; a persisted last-run timestamp, checked every
  /// cold start, actually achieves "about once a week" for how this app
  /// is really used.
  ///
  /// [force] skips the weekly gate entirely — `TmdbSettingsScreen`'s
  /// "Refresh now" button uses this. The persisted timestamp survives an
  /// app *update*, not just a restart — anyone whose weekly window had
  /// already started under an older version of this logic would
  /// otherwise see no change for up to another 7 days, with nothing on
  /// screen to explain why.
  static const _curatedPoolSize = 10;

  /// TMDB's answers in tests.
  @visibleForTesting
  http.Client? tmdbClient;

  final Map<String, Future<void>> _whatsNewRunning = {};

  /// Each profile has its own list (its hidden groups and playlists decide
  /// it); one that never made one shows Main's.
  Future<void> refreshWhatsNewTmdbIfDue({bool force = false}) async {
    final key = _storage.getTmdbApiKey();
    if (key == null || key.isEmpty) return;
    if (!force) {
      final last = _storage.getWhatsNewTmdbLastRefreshed();
      if (last != null &&
          DateTime.now().difference(last) < const Duration(days: 7)) {
        return;
      }
    }
    final viewer = _storage.getActiveViewerId();
    return _whatsNewRunning[viewer] ??=
        _rebuildWhatsNew(viewer, key).whenComplete(() {
      _whatsNewRunning.remove(viewer);
    });
  }

  Future<void> _rebuildWhatsNew(String viewer, String key) async {
    if (_enabledXtreamPlaylistIds.isEmpty) return;
    final built = _whatsNewBuiltFor();
    final service =
        TmdbEnrichmentService(_storage, _catalogDb, client: tmdbClient);
    final oldVod = _storage.getOwnWhatsNewVodIds();
    final oldSeries = _storage.getOwnWhatsNewSeriesIds();
    final trendingVod = <String, TmdbTrendingItem>{};
    final trendingSeries = <String, TmdbTrendingItem>{};
    final vodIds = await _matchTrendingVod(
        service, key, viewer, _curatedPoolSize, trendingVod);
    final seriesIds = await _matchTrendingSeries(
        service, key, viewer, _curatedPoolSize, trendingSeries);
    // TMDB didn't answer: keep the list there is.
    if (trendingVod.isEmpty && trendingSeries.isEmpty) return;
    // Another profile came up meanwhile: its hidden groups aren't this one's.
    if (_storage.getActiveViewerId() != viewer) return;
    final undone = await _undoWrongStamps(service, key,
        movies: oldVod.where((id) => !vodIds.contains(id)).toList(),
        shows: oldSeries.where((id) => !seriesIds.contains(id)).toList(),
        trendingMovies: trendingVod,
        trendingShows: trendingSeries);
    debugPrint('WhatsNew: ${vodIds.length} movie(s), ${seriesIds.length} '
        'show(s) matched; $undone wrong earlier match(es) undone');
    await _storage.setWhatsNewVodIds(vodIds, viewerId: viewer);
    await _storage.setWhatsNewSeriesIds(seriesIds, viewerId: viewer);
    await _storage.setWhatsNewTmdbLastRefreshed(DateTime.now(),
        viewerId: viewer);
    await _storage.setWhatsNewBuiltFor(built, viewerId: viewer);
    notifyListeners();
  }

  /// The previous What's New titles that this pass didn't pick again were
  /// matched by the old first-search-hit rule, which stamped another film's
  /// poster, date and TMDB id onto them ([TmdbEnrichmentService.sameTitle]).
  /// Each one whose stamped id is not this title (by name and the year in
  /// its name) gets them cleared, so its own art and order come back.
  /// One TMDB request per title not in this week's trending lists.
  Future<int> _undoWrongStamps(TmdbEnrichmentService service, String apiKey,
      {required List<String> movies,
      required List<String> shows,
      required Map<String, TmdbTrendingItem> trendingMovies,
      required Map<String, TmdbTrendingItem> trendingShows}) async {
    Future<bool> wrong(String name, String? tmdbId, bool isMovie,
        Map<String, TmdbTrendingItem> trending) async {
      if (tmdbId == null || tmdbId.isEmpty) return false;
      final t = trending[tmdbId];
      final tmdb = t != null
          ? (
              title: t.title,
              originalTitle: t.originalTitle,
              year: t.releaseDate?.year
            )
          : await service.fetchTitle(tmdbId, apiKey, isMovie: isMovie);
      if (tmdb == null) return false;
      // The catalog's own date may be the stamp: the name's year decides.
      return !TmdbEnrichmentService.sameTitle(
          tmdbId: tmdbId,
          tmdbTitle: tmdb.title,
          originalTitle: tmdb.originalTitle,
          tmdbYear: tmdb.year,
          name: name);
    }

    var undone = 0;
    if (movies.isNotEmpty) {
      final loaded = {for (final c in allCachedVod) c.id: c};
      for (final row in await _catalogDb.getVodByIds(movies)) {
        if (!await wrong(row.name, row.tmdbId, true, trendingMovies)) continue;
        await _catalogDb.clearVodTmdb(row.id);
        final c = loaded[row.id];
        if (c != null) {
          c.tmdbId = null;
          c.releaseDate = null;
          c.posterUrl = null;
          c.backdropUrl = null;
        }
        undone++;
      }
    }
    if (shows.isNotEmpty) {
      final loaded = {for (final s in allCachedSeries) s.id: s};
      for (final row in await _catalogDb.getSeriesByIds(shows)) {
        if (!await wrong(row.name, row.tmdbId, false, trendingShows)) continue;
        await _catalogDb.clearSeriesTmdb(row.id);
        final s = loaded[row.id];
        if (s != null) {
          s.tmdbId = null;
          s.releaseDate = null;
          s.posterUrl = null;
          s.backdropUrl = null;
        }
        undone++;
      }
    }
    return undone;
  }

  /// Matches TMDB's weekly-trending movies against this catalog, one
  /// catalog pass per page of trending titles, stamping real TMDB data onto
  /// whichever ones actually exist in it — the match becomes the "What's
  /// New" item itself, so it plays exactly like any other catalog entry
  /// (same URL/playlist), just one TMDB confirms is actually trending. Walks
  /// trending pages (most-trending first) until [target] real matches are
  /// found or TMDB runs out of pages to offer; a hidden/restricted-viewer
  /// copy is skipped in favor of another one of the same title, since a kid
  /// profile shouldn't see a shorter list purely because its own group
  /// happens to carry a trending title too.
  Future<List<String>> _matchTrendingVod(
      TmdbEnrichmentService service,
      String apiKey,
      String viewer,
      int target,
      Map<String, TmdbTrendingItem> seen) async {
    final matched = <String>[];
    final loaded = {for (final c in allCachedVod) c.id: c};
    for (var page = 1; page <= 3 && matched.length < target; page++) {
      final trending = await service.fetchTrendingMovies(apiKey, page: page);
      if (trending.isEmpty) break;
      final items = [
        for (final item in trending)
          if (!seen.containsKey(item.tmdbId)) item
      ];
      for (final item in trending) {
        seen[item.tmdbId] = item;
      }
      final terms = _trendingTerms(service, items);
      final rows =
          await _catalogDb.vodTitleCandidates(terms, _enabledXtreamPlaylistIds);
      final listed = <String, Set<String>?>{
        for (final id in _enabledXtreamPlaylistIds) id: listedVodCategories(id),
      };
      if (_storage.getActiveViewerId() != viewer) break;
      final picks = await matchTrending(
          items: items,
          terms: terms,
          rows: rows,
          claimed: matched.toSet(),
          // A leftover copy never wins over a listed one.
          hidden: (r) =>
              _isHiddenForActiveViewer(r.playlistId, r.group, 'vod') ||
              !(listed[r.playlistId]?.contains(r.group) ?? true));
      for (final (:item, :row) in picks.take(target - matched.length)) {
        matched.add(row.id);
        // Stamps the canonical in-memory instance (if this item's
        // category happens to already be loaded) same as every other
        // TmdbEnrichmentService write — see _whatsNewVodCandidates' own
        // matching comment for why that matters — alongside persisting
        // it, rather than only ever writing to the DB.
        final canonical = loaded[row.id];
        canonical?.tmdbId = item.tmdbId;
        unawaited(_catalogDb.setVodTmdbId(row.id, item.tmdbId));
        if (item.releaseDate != null) {
          canonical?.releaseDate = item.releaseDate;
          unawaited(_catalogDb.setVodReleaseDate(row.id, item.releaseDate!));
        }
        if (item.posterUrl != null) {
          canonical?.posterUrl = item.posterUrl;
          unawaited(_catalogDb.setVodPosterUrl(row.id, item.posterUrl!));
        }
        if (item.backdropUrl != null) {
          canonical?.backdropUrl = item.backdropUrl;
          unawaited(_catalogDb.setVodBackdropUrl(row.id, item.backdropUrl!));
        }
      }
    }
    return matched;
  }

  /// See [_matchTrendingVod]'s doc comment — same idea for series.
  Future<List<String>> _matchTrendingSeries(
      TmdbEnrichmentService service,
      String apiKey,
      String viewer,
      int target,
      Map<String, TmdbTrendingItem> seen) async {
    final matched = <String>[];
    final loaded = {for (final s in allCachedSeries) s.id: s};
    for (var page = 1; page <= 3 && matched.length < target; page++) {
      final trending = await service.fetchTrendingSeries(apiKey, page: page);
      if (trending.isEmpty) break;
      final items = [
        for (final item in trending)
          if (!seen.containsKey(item.tmdbId)) item
      ];
      for (final item in trending) {
        seen[item.tmdbId] = item;
      }
      final terms = _trendingTerms(service, items);
      final rows = await _catalogDb.seriesTitleCandidates(
          terms, _enabledXtreamPlaylistIds);
      final listed = <String, Set<String>?>{
        for (final id in _enabledXtreamPlaylistIds)
          id: listedSeriesCategories(id),
      };
      if (_storage.getActiveViewerId() != viewer) break;
      final picks = await matchTrending(
          items: items,
          terms: terms,
          rows: rows,
          claimed: matched.toSet(),
          // A leftover copy never wins over a listed one.
          hidden: (r) =>
              _isHiddenForActiveViewer(r.playlistId, r.group, 'series') ||
              !(listed[r.playlistId]?.contains(r.group) ?? true));
      for (final (:item, :row) in picks.take(target - matched.length)) {
        matched.add(row.id);
        final canonical = loaded[row.id];
        canonical?.tmdbId = item.tmdbId;
        unawaited(_catalogDb.setSeriesTmdbId(row.id, item.tmdbId));
        if (item.releaseDate != null) {
          canonical?.releaseDate = item.releaseDate;
          unawaited(_catalogDb.setSeriesReleaseDate(row.id, item.releaseDate!));
        }
        if (item.posterUrl != null) {
          canonical?.posterUrl = item.posterUrl;
          unawaited(_catalogDb.setSeriesPosterUrl(row.id, item.posterUrl!));
        }
        if (item.backdropUrl != null) {
          canonical?.backdropUrl = item.backdropUrl;
          unawaited(_catalogDb.setSeriesBackdropUrl(row.id, item.backdropUrl!));
        }
      }
    }
    return matched;
  }

  static List<List<String>> _trendingTerms(
          TmdbEnrichmentService service, List<TmdbTrendingItem> items) =>
      [
        for (final item in items)
          TitleSearch(service.cleanTitleForMatching(item.title)).terms
      ];

  /// Keeps entries whose title states the current year, plus entries that
  /// state no year at all — providers label films consistently but often
  /// not series, and dropping every untitled-year entry would leave TV
  /// Shows permanently empty rather than merely selective.
  static final RegExp _titleYear = RegExp(r'(?:19|20)\d{2}');
  static Iterable<T> _thisYearOnly<T>(
      Iterable<T> rows, String Function(T) nameOf) {
    final currentYear = DateTime.now().year;
    return rows.where((row) {
      final matches = _titleYear.allMatches(nameOf(row));
      if (matches.isEmpty) return true;
      // The last year-looking number wins — titles like "4K-FR-HDR -
      // Blade Runner 2049 (2017)" carry one in the name itself.
      final year = int.parse(matches.last.group(0)!);
      return year >= currentYear;
    });
  }

  List<String> get _enabledXtreamPlaylistIds => _enabledSessionsSorted
      .where((s) => s.isXtream)
      .map((s) => s.profile.id)
      .toList();

  Map<String, int>? summaryFor(String playlistId) =>
      _sessionFor(playlistId)?.lastLoadSummary;
  DateTime? lastLoadedFor(String playlistId) =>
      _sessionFor(playlistId)?.lastLoaded;

  /// This playlist's own display name — used by the merged group columns
  /// to label a divider row wherever two playlists' groups meet, so it's
  /// clear which playlist the groups below it belong to. Empty string
  /// (not null) if the playlist's since been removed out from under a
  /// still-rendering frame, so a stale divider reads as blank rather than
  /// throwing.
  String playlistNameFor(String playlistId) =>
      _sessionFor(playlistId)?.profile.name ?? '';

  bool isGroupFavorited(String playlistId, String title) =>
      _sessionFor(playlistId)?.isGroupFavorited(title) ?? false;

  /// Hidden right now in [playlistId]: hidden by the viewer, plus groups
  /// locked with the PIN and not opened.
  Set<String> hiddenGroupsFor(String playlistId) =>
      _sessionFor(playlistId)?.hiddenGroups ?? {};

  /// Only what the viewer hid in [playlistId] (Group Management, show
  /// again): a locked group isn't one of them.
  Set<String> savedHiddenGroupsFor(String playlistId) =>
      _sessionFor(playlistId)?.savedHiddenGroups ?? {};

  // --- Groups locked with the parental PIN (owner, 2026-12-04) ----------
  // `PlaylistSession.groupLocks`. Hold OK on a group > Lock with PIN.

  /// [title] of [playlistId] (as its groups column shows it) has a lock,
  /// opened or not.
  bool hasGroupLock(String playlistId, String title) =>
      _sessionFor(playlistId)?.hasGroupLock(title) ?? false;

  /// [title] of [playlistId] is locked and not opened in this run.
  bool isGroupLockedNow(String playlistId, String title) =>
      _sessionFor(playlistId)?.isGroupLockedNow(title) ?? false;

  // --- Categories on Home -----------------------------------------------

  /// The viewer's categories on Home, in the order they were added.
  List<HomeCategory> get homeCategories => [
        for (final raw in _storage.getHomeCategories())
          if (HomeCategory.decode(raw) case final category?) category,
      ];

  bool categoryOnHome(String playlistId, String type, String title) => _storage
      .getHomeCategories()
      .contains(HomeCategory(playlistId, type, title).encoded);

  Future<void> setCategoryOnHome(HomeCategory category, bool on) {
    final values = [..._storage.getHomeCategories()];
    final value = category.encoded;
    if (!on) {
      values.remove(value);
    } else if (!values.contains(value)) {
      values.add(value);
    }
    return _storage.setHomeCategories(values);
  }

  /// The row's title, or null when the viewer has no such row now: the
  /// playlist is gone or off for them, the provider no longer lists the
  /// category, or it is hidden or locked with the PIN.
  String? _homeCategoryLabel(HomeCategory c) {
    final s = _sessionFor(c.playlistId);
    if (s == null ||
        !_shown(s) ||
        !s.listsCategory(c.type, c.title) ||
        s.isHiddenIn(c.type, c.title) ||
        s.isGroupLockedNow(c.title)) {
      return null;
    }
    final label = s.edits.categoryLabel(c.type, c.title) ?? c.title;
    return _sessions.where(_shown).length > 1
        ? '$label · ${s.profile.name}'
        : label;
  }

  /// What Home's category rows depend on, to reload only when it changes
  /// (a playlist loading, a category hidden, renamed or locked).
  String homeCategoriesSig() => [
        for (final c in homeCategories)
          '${c.encoded}=${_homeCategoryLabel(c) ?? '-'}'
      ].join('|');

  /// [category]'s newest [limit] titles (added by the provider, so new
  /// episodes and recordings come first); null when it has no row. A list
  /// with no dates (M3U) keeps the provider's order.
  Future<HomeCategoryTitles?> homeCategoryTitles(HomeCategory category,
      {int limit = 30}) async {
    final label = _homeCategoryLabel(category);
    final s = _sessionFor(category.playlistId);
    if (label == null || s == null) return null;
    final id = category.playlistId, title = category.title;
    if (!s.catalogInDb) {
      final all = s.visibleChannels(groupTitle: title, category: category.type);
      return HomeCategoryTitles(category, label,
          channels: sortCatalogChannels(all, CatalogSort.addedDate)
              .take(limit)
              .toList());
    }
    final orderBy = CatalogSort.addedDate.orderBy;
    if (category.type == 'vod') {
      Future<List<Channel>> read() => _catalogDb.getVodCategory(id, title,
          limit: limit, orderBy: orderBy);
      var movies = await read();
      // Never fetched yet: the same load the Movies tab does.
      if (movies.isEmpty) {
        await s.ensureCategoryLoaded(title, 'vod');
        movies = await read();
      }
      return HomeCategoryTitles(category, label, channels: movies);
    }
    Future<List<XtreamSeries>> read() => _catalogDb.getSeriesCategory(id, title,
        limit: limit, orderBy: orderBy);
    var series = await read();
    if (series.isEmpty) {
      await s.ensureCategoryLoaded(title, 'series');
      series = await read();
    }
    return HomeCategoryTitles(category, label,
        series: GoneSeries.without(series, (x) => x.id));
  }

  /// Some playlist shown to the viewer has a group [title] locked now (the
  /// TV's groups column picks groups by title).
  bool isGroupTitleLockedNow(String title) =>
      _sessions.any((s) => _shown(s) && s.isGroupLockedNow(title));

  /// A groups column lists [g] with a lock although it counts as hidden:
  /// locked now and not hidden by the viewer.
  bool listsLockedGroup(M3uGroup g) {
    if (!g.isHidden) return false;
    final s = _sessionFor(g.playlistId);
    return s != null &&
        s.isGroupLockedNow(g.title) &&
        !s.isSavedHiddenIn(g.type, g.title);
  }

  /// Whether any group of an enabled playlist is locked now.
  bool get hasGroupsLockedNow =>
      _sessions.any((s) => s.lockedNow.isNotEmpty && _shown(s));

  /// [c] comes from (or shows in) a group locked now: it never plays,
  /// and History / Continue Watching leave it out.
  bool isChannelLocked(Channel c) =>
      _sessionFor(c.playlistId)?.isChannelLockedNow(c) ?? false;

  /// [c] is in a group with a PIN lock, even one the PIN opened: the
  /// launcher's rows (on the home screen after VesperTV is left) never
  /// show it.
  bool isChannelUnderLock(Channel c) =>
      _sessionFor(c.playlistId)?.isChannelUnderLock(c) ?? false;

  Future<void> setGroupLocked(String playlistId, String title, bool locked,
          {String tab = 'tv'}) =>
      _sessionFor(playlistId)?.setGroupLocked(title, locked, tab: tab) ??
      Future.value();

  /// After the PIN: [title] opens for this run.
  void openGroupLock(String playlistId, String title) {
    if (_sessionFor(playlistId)?.openGroupLock(title) ?? false) {
      debugPrint('GroupLock: opened a group of $playlistId');
    }
  }

  /// Whether the PIN opened a group in this run.
  bool get hasOpenedGroupLocks => _sessions.any((s) => s.hasOpenedLocks);

  /// Every group the PIN opened is locked again (VesperTV left long
  /// enough, Lock now). Returns whether one was open.
  bool closeGroupLocks() {
    var any = false;
    for (final s in _sessions) {
      if (s.closeGroupLocks()) any = true;
    }
    if (any) {
      debugPrint('GroupLock: opened groups locked again');
      notifyListeners();
    }
    return any;
  }

  /// Live TV only — see [AppConstants.keyHiddenChannels]'s doc comment.
  bool isChannelHidden(Channel channel) =>
      _sessionFor(channel.playlistId)?.hiddenChannels.contains(channel.rawId) ??
      false;

  /// Hold OK > Select… > Hide these channels (owner, 2026-11-29): one save
  /// per playlist. Returns how many changed.
  Future<int> setChannelsHidden(Iterable<Channel> channels, bool hidden) async {
    final byPlaylist = <String, List<String>>{};
    for (final c in channels) {
      (byPlaylist[c.playlistId] ??= []).add(c.rawId);
    }
    var changed = 0;
    for (final e in byPlaylist.entries) {
      changed +=
          await _sessionFor(e.key)?.setChannelsHidden(e.value, hidden) ?? 0;
    }
    if (changed > 0) _recordTouched([for (final c in channels) c.id]);
    return changed;
  }

  Future<void> toggleChannelHidden(Channel channel) async {
    await _sessionFor(channel.playlistId)?.toggleChannelHidden(channel.rawId);
    _recordTouched([channel.id]);
  }

  /// [epgId] null clears a channel's manual EPG assignment — see
  /// [Channel.epgIdOverride]'s doc comment.
  Future<void> setEpgIdOverride(Channel channel, String? epgId) =>
      _sessionFor(channel.playlistId)?.setEpgIdOverride(channel.rawId, epgId) ??
      Future.value();

  /// Every channel whose current EPG assignment was set by "Auto-Pair
  /// Channels" rather than picked by hand, across every enabled playlist
  /// — feeds "Unpair Channels"' confirmation count before it actually
  /// runs. See [PlaylistSession.autoPairedEpgOverrides]'s doc comment.
  int get autoPairedEpgOverrideCount => _loadedSessionsSorted.fold(
      0, (sum, s) => sum + s.autoPairedEpgOverrides.length);

  /// Undoes every EPG assignment "Auto-Pair Channels" made (not anything
  /// picked by hand, before or since) — the opt-out for anyone who finds
  /// auto-pairing gets something wrong, requested directly. Returns how
  /// many were actually cleared.
  Future<int> unpairAutoEpgOverrides() async {
    var count = 0;
    for (final session in _enabledSessionsSorted) {
      for (final rawId in session.autoPairedEpgOverrides.toList()) {
        await session.setEpgIdOverride(rawId, null);
        count++;
      }
    }
    return count;
  }

  /// The manually-linked equivalent channel on another playlist, if this
  /// one has been given one — see [AppConstants.keyChannelLinks]'s doc
  /// comment. Null for the overwhelming majority of channels (no link
  /// set). Callers that want the actual live [Channel] this points at,
  /// not just the raw (playlistId, rawId) pair, use [resolveChannelLink].
  ChannelLink? channelLinkFor(Channel channel) =>
      _sessionFor(channel.playlistId)?.channelLinks[channel.rawId];

  /// [link] null clears it. Also points the *target* channel back at
  /// [channel] — a pairing is a mutual relationship (requested directly:
  /// "if I manually swap Trex RDS HD to Ott RDS HD, can I swap back from
  /// Ott to Trex"), not the one-way pointer a single [PlaylistSession
  /// .setChannelLink] call on its own would leave it as. Never overwrites
  /// an existing link already on the target's own side, whatever set
  /// it — the reciprocal fill-in only happens when that side is
  /// genuinely unset. Clearing (`link: null`) only clears this one
  /// direction; the target's own reciprocal link (if any) is left alone,
  /// since there's no single unambiguous "other side" to identify once
  /// the forward pointer is gone.
  Future<void> setChannelLink(Channel channel, ChannelLink? link) async {
    final session = _sessionFor(channel.playlistId);
    if (session == null) return;
    await session.setChannelLink(channel.rawId, link);
    if (link == null) return;
    final targetSession = _sessionFor(link.playlistId);
    if (targetSession != null &&
        !targetSession.channelLinks.containsKey(link.rawId)) {
      await targetSession.setChannelLink(
          link.rawId, (playlistId: channel.playlistId, rawId: channel.rawId));
    }
  }

  /// See [autoPairedEpgOverrideCount]'s doc comment — same idea, for
  /// cross-playlist channel links instead of EPG assignments.
  int get autoPairedChannelLinkCount => _loadedSessionsSorted.fold(
      0, (sum, s) => sum + s.autoPairedChannelLinks.length);

  /// See [unpairAutoEpgOverrides]'s doc comment — same idea, for
  /// cross-playlist channel links instead of EPG assignments.
  Future<int> unpairAutoChannelLinks() async {
    var count = 0;
    for (final session in _enabledSessionsSorted) {
      for (final rawId in session.autoPairedChannelLinks.toList()) {
        await session.setChannelLink(rawId, null);
        count++;
      }
    }
    return count;
  }

  /// Resolves a [ChannelLink] to the actual live [Channel] it points at —
  /// null if that playlist's since been removed/disabled, or that
  /// specific channel's since disappeared from a refreshed catalog (a
  /// provider dropping/renaming a channel). Searches `liveChannels`/
  /// `channels` directly (bypassing [visibleChannels]'s hidden-channel
  /// filtering, [Channel.epgId] resolution, etc.) — a link should still
  /// resolve to a channel the user has deliberately hidden, since hiding
  /// it from normal browsing isn't the same as wanting it excluded from
  /// failover.
  /// Ordered failover streams for a live [channel] (automatic inline
  /// failover, `PlaybackService._retryOnCopy`): the editor's fallback
  /// channels, the manual channel link, then the playlist's other quality
  /// copies, best first. Hidden channels count: a copy hidden by Collapse
  /// copies is exactly what should take over.
  List<Channel> failoverCandidatesFor(Channel channel, {bool? crossPlaylist}) {
    final session = _sessionFor(channel.playlistId);
    if (session == null) return const [];
    final out = <Channel>[];
    void add(Channel? c) {
      if (c == null || c.url.isEmpty || c.url == channel.url) return;
      if (out.any((o) => o.url == c.url)) return;
      out.add(c);
    }

    for (final id in session.edits.fallbacks[channel.rawId] ?? const []) {
      final i = id.indexOf('::');
      if (i <= 0) continue;
      add(resolveChannelLink(
          (playlistId: id.substring(0, i), rawId: id.substring(i + 2))));
    }
    final link = channelLinkFor(channel);
    if (link != null) add(resolveChannelLink(link));
    for (final c in ChannelCopyFallback.copiesOf(
        channel, session.allLiveChannels,
        rank: session.edits.copyRank)) {
      add(c);
    }
    // The same channel in the other playlists, in playlist order.
    if (crossPlaylist ?? _storage.getCrossPlaylistFallback()) {
      for (final other in _enabledSessionsSortedFor('tv')) {
        if (identical(other, session)) continue;
        for (final c in ChannelCopyFallback.copiesOf(
            channel, other.allLiveChannels,
            rank: other.edits.copyRank)) {
          add(c);
        }
      }
    }
    return out;
  }

  /// Multiview's lighter copies (`MultiviewScreen._lighterCopy`): [channel]'s
  /// quality copies ([channelCopyKey]), its own playlist first, then the
  /// other enabled playlists, each with what it was last measured at (the
  /// editor's stream test or a Multiview screen; null = never measured).
  /// Names can't be trusted for this: on one provider "FOX NEWS HD" was
  /// 720p but "BBC NEWS HD" 1080p and "TSN 2 RAW" 368p (2026-11-15).
  List<(Channel, ProbeResult?)> measuredCopiesOf(Channel channel) {
    final own = _sessionFor(channel.playlistId);
    final out = <(Channel, ProbeResult?)>[];
    final seen = <String>{channel.url};
    for (final s in [
      if (own != null) own,
      for (final o in _enabledSessionsSortedFor('tv'))
        if (!identical(o, own)) o,
    ]) {
      for (final c
          in ChannelCopyFallback.copiesOf(channel, s.allLiveChannels)) {
        if (!seen.add(c.url)) continue;
        final p = s.edits.probes[c.rawId];
        out.add((c, p != null && !p.isStale ? p : null));
      }
    }
    return out;
  }

  /// Saves what [channel] really played at (a Multiview screen, a copy
  /// test), beside the playlist editor's own stream tests. Written straight
  /// to storage: re-applying the edits would redo every channel's name.
  Future<void> recordMeasured(Channel channel, ProbeResult r) async {
    final s = _sessionFor(channel.playlistId);
    if (s == null) return;
    // The full-screen player records every live channel it plays: an
    // unchanged size measured in the last day isn't written again.
    final old = s.edits.probes[channel.rawId];
    if (r.ok &&
        old != null &&
        old.ok &&
        old.height == r.height &&
        old.width == r.width &&
        r.at.difference(old.at) < const Duration(days: 1)) {
      return;
    }
    // Keeps what this one didn't measure (a stream test's audio).
    s.edits.probes[channel.rawId] =
        old != null && !old.isStale ? r.fillFrom(old) : r;
    await _storage.setPlaylistEditsJson(s.profile.id, s.edits.encode());
  }

  /// What the live [channel] really played at (a Multiview screen, the
  /// full-screen player, the editor's stream test) in the last 30 days;
  /// null = not measured. Multiview's channel picker shows it as a tag
  /// (owner, 2026-11-17: "I can't find 720p channels").
  ProbeResult? measuredOf(Channel channel) {
    final p = _sessionFor(channel.playlistId)?.edits.probes[channel.rawId];
    return p != null && p.ok && p.height != null && !p.isStale ? p : null;
  }

  /// Every source of the live [channel] for the player's Sources drawer:
  /// the channel itself first, then [failoverCandidatesFor] with the other
  /// playlists always included (the viewer picks; the automatic
  /// cross-playlist setting only governs failover). [channel] may be
  /// playing another source's URL: its own comes from the playlist.
  List<Channel> liveSourcesFor(Channel channel) {
    final own = resolveChannelLink(
            (playlistId: channel.playlistId, rawId: channel.rawId)) ??
        channel;
    final out = <Channel>[own];
    for (final c in failoverCandidatesFor(own, crossPlaylist: true)) {
      if (c.url.isNotEmpty && !out.any((o) => o.url == c.url)) out.add(c);
    }
    return out;
  }

  /// Whether [source] is one of the playlist editor's fallbacks of live
  /// [channel]: the Sources drawer tags it (owner, 2026-11-19).
  bool isEditorFallback(Channel channel, Channel source) =>
      _sessionFor(channel.playlistId)
          ?.edits
          .fallbacks[channel.rawId]
          ?.contains('${source.playlistId}::${source.rawId}') ??
      false;

  /// Adds [fallback] to the playlist editor's fallbacks of live [channel]
  /// (player Sources > Add another source): tried first when [channel]
  /// fails, and listed in its Sources. False = already there, the channel
  /// itself, the 10-fallback limit, or a profile that can't edit playlists.
  Future<bool> addLiveFallback(Channel channel, Channel fallback) async {
    if (activeViewerRestricted) return false;
    final session = _sessionFor(channel.playlistId);
    if (session == null || fallback.id == channel.id) return false;
    final next = PlaylistEdits.fromJson(session.edits.toJson());
    final list = [...?next.fallbacks[channel.rawId]];
    if (list.contains(fallback.id) || list.length >= 10) return false;
    next.fallbacks[channel.rawId] = [...list, fallback.id];
    await session.saveEdits(next);
    return true;
  }

  bool _merging = false;

  /// "Combine playlists" (playlist editor, [StorageService.getMergePlaylists]):
  /// walking the playlists in their order, a live channel whose copy
  /// ([channelCopyKey]) a higher playlist already shows is hidden in the
  /// lower one; it stays an automatic fallback. A group left empty is
  /// hidden too. Off = nothing hidden.
  void recomputeMerge() {
    if (_merging) return;
    _merging = true;
    try {
      final on = _storage.getMergePlaylists();
      final seen = <String>{};
      for (final s in _sessions) {
        s.mergeHidden = {};
        s.mergeHiddenGroups = {};
      }
      if (!on) return;
      for (final s in _enabledSessionsSortedFor('tv')) {
        final hidden = <String>{};
        final own = <String>{};
        final groups = <String>{};
        final shown = <String>{};
        for (final c in s.allLiveChannels) {
          if (s.isOwnHidden(c.rawId)) continue;
          final g = s.liveGroupOf(c);
          if (s.hiddenGroups.contains(g)) continue;
          groups.add(g);
          final k = channelCopyKey(c.name);
          if (k.isNotEmpty && seen.contains(k)) {
            hidden.add(c.rawId);
            continue;
          }
          if (k.isNotEmpty) own.add(k);
          shown.add(g);
        }
        seen.addAll(own);
        s.mergeHidden = hidden;
        s.mergeHiddenGroups = groups.difference(shown);
      }
    } finally {
      _merging = false;
    }
  }

  /// "Recently added" (TV tab, opt in): visible live channels of every
  /// enabled playlist added in the last [days] days, newest first.
  List<Channel> recentLiveChannels({int days = 14, int limit = 300}) =>
      List.of(_visibleCache['recent/$days/$limit'] ??=
          _recentLiveChannels(days, limit));

  List<Channel> _recentLiveChannels(int days, int limit) {
    final since = DateTime.now().subtract(Duration(days: days));
    final found = <(Channel, DateTime)>[];
    for (final s in _enabledSessionsSortedFor('tv')) {
      for (final c in s.allLiveChannels) {
        final at = s.addedAtOf(c);
        if (at == null || at.isBefore(since)) continue;
        if (s.isLiveHidden(c.rawId) ||
            s.hiddenGroups.contains(s.liveGroupOf(c))) {
          continue;
        }
        found.add((c, at));
      }
    }
    found.sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final f in found.take(limit)) f.$1];
  }

  /// Every playlist session, for the playlist editor.
  PlaylistSession? editorSession(String playlistId) => _sessionFor(playlistId);

  /// The provider account behind [playlistId] for [ConnectionCheck]: Xtream
  /// = its server + user name (two playlists on one login share it) and
  /// its Player API's connection counts; anything else = no counts.
  ConnectionAccount? connectionAccountOf(String playlistId) {
    final session = _sessionFor(playlistId);
    if (session == null) return null;
    final p = session.profile;
    if (!p.isXtream) {
      return ConnectionAccount(key: 'playlist:${p.id}', name: p.name);
    }
    final host = Uri.tryParse(p.xtreamServer ?? '')?.host.toLowerCase() ?? '';
    final api = session.xtreamApi;
    return ConnectionAccount(
      key: '$host|${p.xtreamUsername ?? ''}',
      name: p.name,
      max: p.maxConnections,
      unlimited: p.unlimitedConnections,
      status: api?.connectionStatus,
    );
  }

  Channel? resolveChannelLink(ChannelLink link) {
    final session = _sessionFor(link.playlistId);
    if (session == null) return null;
    final all = session.isXtream ? session.liveChannels : session.channels;
    for (final c in all) {
      if (c.rawId == link.rawId) return c;
    }
    return null;
  }

  /// Buckets every channel in [source] by [canonicalChannelKey] — built
  /// once per source and reused across every candidate channel it's
  /// compared against, rather than recomputing/comparing token sets
  /// pairwise for every single pair (quadratic — noticeable on a real
  /// multi-thousand-channel catalog, not just in theory).
  Map<String, List<Channel>> _channelsByKey(Iterable<Channel> source) {
    final map = <String, List<Channel>>{};
    for (final c in source) {
      final key = canonicalChannelKey(c.sourceName);
      if (key.isEmpty) continue;
      (map[key] ??= []).add(c);
    }
    return map;
  }

  /// "Auto-Pair Channels" for cross-playlist links — see
  /// `ChannelLinkingScreen`'s own doc comment and
  /// [channelNamesMatch]'s doc comment for why this only ever assigns an
  /// *unambiguous* exact match (found in exactly one other playlist,
  /// never more) and leaves everything else for the manual picker.
  /// Skips any channel that already has a link — running this again only
  /// fills in gaps, it never revisits a previous pairing (auto or
  /// manual). Returns every channel's composite `id` this pass actually
  /// linked, so the caller can offer to review just those.
  Future<Set<String>> autoPairChannelLinks() async {
    final sessions = _loadedSessionsSorted;
    // Visible (non-hidden-group, non-hidden-channel) live channels only —
    // pairing something the user has deliberately hidden serves no
    // purpose, and it's also most of why this was slow: reported
    // directly as still running after 5 minutes against a playlist with
    // only a handful of *active* groups but many more hidden ones,
    // meaning most of what this was matching (and, before the fix right
    // below, separately disk-writing for) was never going to be looked
    // at anyway. Same list `ChannelLinkingScreen`'s own rows already
    // show, so nothing pairs here that the review step can't explain.
    final visibleBySession = <PlaylistSession, List<Channel>>{
      for (final s in sessions)
        s: visibleChannels(playlistId: s.profile.id, category: 'tv'),
    };
    final byKeyPerSession = <PlaylistSession, Map<String, List<Channel>>>{
      for (final s in sessions) s: _channelsByKey(visibleBySession[s]!),
    };

    final paired = <String>{};
    for (final session in sessions) {
      // Accumulated in memory and written once via setChannelLinksBulk
      // after this session's whole pass, not once per match — see that
      // method's own doc comment for why calling setChannelLink here
      // instead (this code's first version did exactly that) was the
      // other, larger half of the same "still running after 5 minutes"
      // report: every single match was a full disk write of the entire
      // accumulated map, an O(size) cost that grows with every match
      // added.
      final newLinks = <String, ChannelLink>{};
      for (final source in visibleBySession[session]!) {
        if (session.channelLinks.containsKey(source.rawId)) continue;
        final key = canonicalChannelKey(source.sourceName);
        if (key.isEmpty) continue;
        Channel? found;
        var ambiguous = false;
        for (final other in sessions) {
          if (identical(other, session)) continue;
          final candidates = byKeyPerSession[other]?[key];
          if (candidates == null || candidates.isEmpty) continue;
          if (found != null || candidates.length > 1) {
            ambiguous = true;
            break;
          }
          found = candidates.first;
        }
        if (found != null && !ambiguous) {
          newLinks[source.rawId] =
              (playlistId: found.playlistId, rawId: found.rawId);
          paired.add(source.id);
        }
      }
      await session.setChannelLinksBulk(newLinks);
    }
    return paired;
  }

  /// "Auto-Pair Channels" for EPG assignment — see
  /// `EpgChannelMatchingScreen`'s own doc comment. Same unambiguous-
  /// exact-match-only rule as [autoPairChannelLinks]; also skips a
  /// channel that's already showing real programme data (an exact-id
  /// automatic match, or a previous assignment) — nothing to fix there.
  Future<Set<String>> autoPairEpgIds(EpgService epg) async {
    final byKey = <String, List<String>>{};
    for (final entry in epg.channelCatalog.entries) {
      final key = canonicalChannelKey(entry.value);
      if (key.isEmpty) continue;
      (byKey[key] ??= []).add(entry.key);
    }

    final paired = <String>{};
    for (final session in _loadedSessionsSorted) {
      // Same two fixes as autoPairChannelLinks (visible channels only,
      // one bulk write per session instead of one per match) — see that
      // method's own doc comments for why both matter.
      final newOverrides = <String, String>{};
      for (final channel
          in visibleChannels(playlistId: session.profile.id, category: 'tv')) {
        if (channel.epgIdOverride != null) continue;
        if (epg.hasPrograms(channel.epgId)) continue;
        final key = canonicalChannelKey(channel.sourceName);
        if (key.isEmpty) continue;
        final candidates = byKey[key];
        if (candidates == null || candidates.length != 1) continue;
        newOverrides[channel.rawId] = candidates.first;
        paired.add(channel.id);
      }
      await session.setEpgIdOverridesBulk(newOverrides);
    }
    return paired;
  }

  /// Every hidden channel across [playlistId] — used by the "Hidden
  /// channels" section in Group Management to list and unhide them.
  /// Resolved against [visibleChannels]-bypassing raw lists (`liveChannels`
  /// /`channels`) since the whole point is finding entries that
  /// `visibleChannels` itself would now filter out.
  List<Channel> hiddenChannelsFor(String playlistId) {
    final session = _sessionFor(playlistId);
    if (session == null) return const [];
    final rawIds = session.hiddenChannels;
    if (rawIds.isEmpty) return const [];
    final all = session.isXtream ? session.liveChannels : session.channels;
    return all.where((c) => rawIds.contains(c.rawId)).toList();
  }

  Set<String> favoritedGroupsFor(String playlistId) =>
      _sessionFor(playlistId)?.favoritedGroups ?? {};

  /// Every whole-favorited group's title across every enabled playlist —
  /// used by the sidebar's own "Favourites" group-title list. Same-named
  /// groups from two different playlists collapse into one entry here;
  /// an accepted, minor edge case (this feeds a display-only title list,
  /// not the actual channel lookup, which stays correctly scoped per
  /// playlist via `visibleChannels`).
  Set<String> get allFavoritedGroupTitles =>
      _enabledSessionsSorted.expand((s) => s.favoritedGroups).toSet();

  /// A new Expand catalog sort was saved for [tabCategory]: the Movies /
  /// TV Shows rows reload in it (`CatalogSort`).
  void applyCatalogSort(String tabCategory) {
    for (final s in _sessions) {
      s.dropLoadedCategories(tabCategory);
    }
    notifyListeners();
  }

  Future<void> ensureCategoryLoaded(
          String playlistId, String categoryName, String tabCategory) =>
      _sessionFor(playlistId)
          ?.ensureCategoryLoaded(categoryName, tabCategory) ??
      Future.value();

  Future<void> ensureCategoriesLoaded(
          String playlistId, Iterable<String> categoryNames, String tabCategory,
          {bool gentle = false}) =>
      _sessionFor(playlistId)?.ensureCategoriesLoaded(
          categoryNames, tabCategory,
          gentle: gentle) ??
      Future.value();

  /// Cached until the next [notifyListeners] (like [liveGroupCount]): one
  /// group's channels came from a scan of every playlist's channels, at
  /// least twice per TV home build: ~600 ms per remote press with 13
  /// playlists / ~350k channels on an Onn box (LOG-SVXKB7). Callers get
  /// their own copy, so sorting or editing it never touches the cache.
  final Map<String, List<Channel>> _visibleCache = {};

  List<Channel> visibleChannels(
      {String? playlistId, String? groupTitle, required String category}) {
    final key =
        '$category/${playlistId ?? '*'}/${groupTitle == null ? '*' : '=$groupTitle'}';
    final cached = _visibleCache[key] ??=
        playlistId == null && groupTitle == null
            // Every playlist at once: ~350k channels for a 13-playlist user.
            ? PerfDiagnostics.timedSync('visibleChannels($category)',
                () => _visibleChannels(category: category))
            : PerfDiagnostics.timedPart(
                'visible',
                () => _visibleChannels(
                    playlistId: playlistId,
                    groupTitle: groupTitle,
                    category: category));
    return List.of(cached);
  }

  List<Channel> _visibleChannels(
      {String? playlistId, String? groupTitle, required String category}) {
    if (playlistId != null) {
      final s = _sessionFor(playlistId);
      final own =
          s?.visibleChannels(groupTitle: groupTitle, category: category) ??
              const <Channel>[];
      if (s == null || category != 'tv') return own;
      return groupTitle != null
          ? _withPlaced(own, GroupRef.provider(playlistId, groupTitle))
          : _flatPlaced(s, own);
    }
    // The tab's own playlist priority (Live TV can differ from the base
    // order): Multiview's picker and Search list playlists like the tab.
    final live = groupTitle != null && category == 'tv';
    final all = _enabledSessionsSortedFor(category)
        .expand((s) => live
            ? _withPlaced(
                s.visibleChannels(groupTitle: groupTitle, category: category),
                GroupRef.provider(s.profile.id, groupTitle))
            : groupTitle == null && category == 'tv'
                ? _flatPlaced(s, s.visibleChannels(category: category))
                : s.visibleChannels(groupTitle: groupTitle, category: category))
        .toList();
    return live && isUserGroup(groupTitle)
        ? _myGroups.ordered(
            groupTitle, _withPlaced(all, GroupRef.own(groupTitle)))
        : all;
  }

  /// Every visible live channel with catch-up, playlist by playlist in the
  /// TV tab's priority order — the TV tab's Catch-up group.
  /// Cached with [visibleChannels]: the Catch-up group asked for it on
  /// every TV home build, a scan of every live channel each time.
  List<Channel> catchupLiveChannels() =>
      List.of(_visibleCache['catchup'] ??= _enabledSessionsSortedFor('tv')
          .expand((s) => _flatPlaced(s, s.visibleChannels(category: 'tv'))
              .where((c) => c.hasCatchup))
          .toList());

  /// Live channels hidden by the viewer, across enabled playlists — see
  /// [SportsChannelMatcher.whyNoMatch]. None for a restricted viewer: what
  /// a kid profile can't see isn't named to it either.
  List<Channel> hiddenLiveChannels() => _activeViewerRestricted
      ? const []
      : _enabledSessionsSorted.expand((s) => s.hiddenLiveChannels()).toList();

  /// Whether Sports Trak also looks in hidden groups: Settings > Sports
  /// Trak > Find games in hidden groups, never on a kids profile (what it
  /// can't see stays out of its games too).
  bool get sportsSearchesHiddenGroups =>
      !_activeViewerRestricted && _storage.getSportsSearchHiddenGroups();

  /// The live channels Sports Trak works with (game matching, its pickers
  /// and Networks, Multiview's Live now, the player's This game, Vesper's
  /// game tools): [visibleChannels], plus the channels of hidden groups
  /// when [sportsSearchesHiddenGroups] (owner, 2026-11-25: a group hidden
  /// to keep the TV tidy can still carry the games). Channels hidden one
  /// by one stay out.
  List<Channel> sportsChannels() {
    if (!sportsSearchesHiddenGroups) return visibleChannels(category: 'tv');
    return List.of(_visibleCache['tv/sports'] ??= () {
      final visible = visibleChannels(category: 'tv');
      final ids = {for (final c in visible) c.id};
      return [
        ...visible,
        for (final s in _enabledSessionsSortedFor('tv'))
          for (final c in s.liveChannelsOfHiddenGroups())
            if (ids.add(c.id)) c,
      ];
    }());
  }

  /// Whether Search also looks in hidden groups: Settings > Appearance >
  /// Live TV > Search in hidden groups (owner, 2026-12-17), never on a kids
  /// profile. An AI app's search asks for it on its own ([searchChannels]
  /// `hiddenGroups: true`) when the viewer says so.
  bool get searchesHiddenGroups =>
      !_activeViewerRestricted && _storage.getSearchHiddenGroups();

  /// The live channels Search looks through: [visibleChannels], plus the
  /// channels of hidden groups when [hiddenGroups] (default
  /// [searchesHiddenGroups]); never on a kids profile. Channels hidden one
  /// by one and PIN-locked groups stay out (`liveChannelsOfHiddenGroups`).
  List<Channel> searchChannels({bool? hiddenGroups}) {
    final hidden = (hiddenGroups ?? searchesHiddenGroups) &&
        !_activeViewerRestricted;
    if (!hidden) return visibleChannels(category: 'tv');
    return List.of(_visibleCache['tv/search'] ??= () {
      final visible = visibleChannels(category: 'tv');
      final ids = {for (final c in visible) c.id};
      return [
        ...visible,
        for (final s in _enabledSessionsSortedFor('tv'))
          for (final c in s.liveChannelsOfHiddenGroups())
            if (ids.add(c.id)) c,
      ];
    }());
  }

  /// Search's Movies / TV Shows: whether a title of [group] on tab [type]
  /// ('vod', 'series') stays out. With [hiddenGroups] a group the viewer hid
  /// comes in; a PIN-locked one (not opened) and a kids profile's limits
  /// never do.
  bool _hiddenFromSearch(
      String playlistId, String group, String type, bool hiddenGroups) {
    if (!hiddenGroups || _activeViewerRestricted) {
      return _isHiddenForActiveViewer(playlistId, group, type);
    }
    return _sessionFor(playlistId)?.isGroupLockedNow(group) ?? false;
  }

  /// Whether [group] of a movie ('vod') or show ('series') is one the viewer
  /// hid (not a PIN lock): the AI's search names such results.
  bool isSavedHiddenGroup(String playlistId, String group, String type) =>
      _sessionFor(playlistId)?.isSavedHiddenIn(type, group) ?? false;

  /// Whether live [c] is in a group the viewer hid: with hidden groups
  /// searched, Sports Trak lists such channels with a Hidden tag
  /// (`HiddenChannelTag`).
  bool isInHiddenGroup(Channel c) {
    final s = _sessionFor(c.playlistId);
    return s != null && s.hiddenGroups.contains(s.liveGroupOf(c));
  }

  /// [hiddenLiveChannels] as Sports Trak sees them (for "only on a hidden
  /// channel"): with hidden groups searched, the channels hidden one by one.
  List<Channel> sportsHiddenChannels() => sportsSearchesHiddenGroups
      ? _enabledSessionsSorted
          .expand((s) => s.hiddenLiveChannels(groups: false))
          .toList()
      : hiddenLiveChannels();

  List<XtreamSeries> visibleSeries({String? playlistId, String? categoryName}) {
    if (playlistId != null)
      return _sessionFor(playlistId)?.visibleSeries(categoryName) ?? const [];
    return _enabledSessionsSorted
        .expand((s) => s.visibleSeries(categoryName))
        .toList();
  }

  /// `CatalogDatabase.searchVod`/`searchSeries` wrapped here because that
  /// class has no concept of "hidden" at all — unlike [visibleChannels]/
  /// [visibleSeries] above (built from each session's own in-memory lists,
  /// already hidden-group-filtered), a direct SQL search sees every row
  /// regardless of visibility. [SearchScreen] calls these instead of
  /// `CatalogDatabase`'s methods directly, so a restricted viewer's search
  /// results can't surface a hidden category's titles. A restricted viewer
  /// queries a wider pool first, since most of it can get filtered out
  /// before [limit] is reached — same reasoning as [whatsNewVod]'s own
  /// over-fetch, just a smaller multiplier since this is an interactive,
  /// on-demand search, not a background job with time to spare.
  /// Search's Movies: never a movie of a category the provider no longer
  /// lists (`listedVodCategories`; a content update also prunes those rows,
  /// `CatalogDatabase.pruneUnlistedCategories`, this covers the time before
  /// one ran). cillfog, 1242: a trimmed Dispatcharr's old titles.
  Future<List<Channel>> searchVisibleVod(String query, List<String> playlistIds,
      {int limit = 200, bool? hiddenGroups}) async {
    final hidden = hiddenGroups ?? searchesHiddenGroups;
    final listed = <String, Set<String>?>{
      for (final id in playlistIds) id: listedVodCategories(id),
    };
    final filtered =
        _activeViewerRestricted || listed.values.any((l) => l != null);
    final wider = filtered ? limit * 3 : limit;
    final rows = await _catalogDb.searchVod(query, playlistIds, limit: wider);
    return rows
        .where((c) =>
            !_hiddenFromSearch(c.playlistId, c.group, 'vod', hidden) &&
            (listed[c.playlistId]?.contains(c.group) ?? true))
        .take(limit)
        .toList();
  }

  // --- The TV launcher's search (LauncherSearch) --------------------------

  /// What the launcher's search may show of Movies / TV Shows for the viewer
  /// in use, per shown playlist (in order): the groups they hid, the groups
  /// with a PIN lock (opened in this run or not: the launcher is there after
  /// VesperTV is left) and, for a kids profile, its allowlist (adult names
  /// out). LauncherSearchProvider.kt applies it to the catalog database.
  ({
    List<String> playlists,
    Map<String, List<String>> hidden,
    Map<String, List<String>> hiddenShows,
    Map<String, List<String>>? allowed,
    Map<String, List<String>> locks,
  }) launcherSearchScope() {
    final sessions = _enabledSessionsSorted;
    return (
      playlists: [for (final s in sessions) s.profile.id],
      // A kids profile's saved hides are "everything off the allowlist":
      // the allowlist says it.
      // Movies' hidden categories; TV Shows' apart (hides are per tab).
      hidden: _activeViewerRestricted
          ? const {}
          : {
              for (final s in sessions)
                if (s.savedHiddenTitlesOn('vod').isNotEmpty)
                  s.profile.id: s.savedHiddenTitlesOn('vod').toList(),
            },
      hiddenShows: _activeViewerRestricted
          ? const {}
          : {
              for (final s in sessions)
                if (s.savedHiddenTitlesOn('series').isNotEmpty)
                  s.profile.id: s.savedHiddenTitlesOn('series').toList(),
            },
      allowed: _activeViewerRestricted
          ? {
              for (final s in sessions)
                s.profile.id: [
                  for (final g in _storage.getShownGroups(s.profile.id))
                    if (!isAdultGroupName(g)) g,
                ],
            }
          : null,
      locks: {
        for (final s in sessions)
          if (s.groupLocks.isNotEmpty) s.profile.id: s.groupLocks.toList(),
      },
    );
  }

  /// A launcher search result's movie, if the viewer in use still sees it:
  /// playlist shown, group not hidden, never locked, not an adult group.
  Future<Channel?> launcherMovie(String id) async {
    final rows = await _catalogDb.getVodByIds([id]);
    final c = rows.firstOrNull;
    if (c == null ||
        !isPlaylistEnabled(c.playlistId) ||
        _isHiddenForActiveViewer(c.playlistId, c.group, 'vod') ||
        isChannelUnderLock(c) ||
        isAdultGroupName(c.group)) {
      return null;
    }
    return c;
  }

  /// The first movie the active viewer may open whose TMDB id is [tmdbId]
  /// (a `vespertv://title` link, TitleLink), or null.
  Future<Channel?> movieByTmdb(String tmdbId) async {
    for (final id in await _catalogDb.idsWithTmdb(tmdbId)) {
      final c = await launcherMovie(id);
      if (c != null) return c;
    }
    return null;
  }

  /// The TMDB ids the catalog has for these movies ([vodIds], `Channel.id`)
  /// and shows ([seriesIds], `XtreamSeries.id`), by id: the provider's own
  /// (a searched one is never stored there). For the TV launcher's Watch
  /// Next cards (LauncherChannels; Vesper Home, KC900/vesper-home#9).
  Future<Map<String, String>> catalogTmdbIds(
      {List<String> vodIds = const [],
      List<String> seriesIds = const []}) async {
    final out = <String, String>{};
    for (final c in await _catalogDb.getVodByIds(vodIds)) {
      if (c.tmdbId case final t?) out[c.id] = t;
    }
    for (final s in await _catalogDb.getSeriesByIds(seriesIds)) {
      if (s.tmdbId case final t?) out[s.id] = t;
    }
    return out;
  }

  /// [movieByTmdb] for a show.
  Future<XtreamSeries?> showByTmdb(String tmdbId) async {
    for (final id in await _catalogDb.idsWithTmdb(tmdbId, series: true)) {
      final s = await launcherShow(id);
      if (s != null) return s;
    }
    return null;
  }

  /// [launcherMovie] for a show.
  Future<XtreamSeries?> launcherShow(String id) async {
    final rows = await _catalogDb.getSeriesByIds([id]);
    final s = rows.firstOrNull;
    if (s == null ||
        !isPlaylistEnabled(s.playlistId) ||
        _isHiddenForActiveViewer(s.playlistId, s.categoryId, 'series') ||
        hasGroupLock(s.playlistId, s.categoryId) ||
        isAdultGroupName(s.categoryId)) {
      return null;
    }
    return s;
  }

  /// The movie categories [playlistId]'s provider lists now (what the Movies
  /// tab shows), or null when that isn't known: an M3U playlist (its import
  /// drops removed titles itself) or a list not loaded yet. An Xtream
  /// category the provider stops listing keeps its rows in the catalog
  /// database (`HubIptvSources.copyMismatch`).
  Set<String>? listedVodCategories(String playlistId) {
    final session = _sessionFor(playlistId);
    if (session == null || !session.isXtream) return null;
    final names = {for (final c in session.vodCategories) c.name};
    return names.isEmpty ? null : names;
  }

  /// [listedVodCategories] for TV Shows: the series categories the
  /// provider lists now (`XtreamSeries.categoryId` is the category name).
  Set<String>? listedSeriesCategories(String playlistId) {
    final session = _sessionFor(playlistId);
    if (session == null || !session.isXtream) return null;
    final names = {for (final c in session.seriesCategories) c.name};
    return names.isEmpty ? null : names;
  }

  /// Search's TV Shows: never a show of a category the provider no longer
  /// lists (its rows stay in the catalog database) nor one whose episodes
  /// the provider answered 404 for this run ([GoneSeries]).
  Future<List<XtreamSeries>> searchVisibleSeries(
      String query, List<String> playlistIds,
      {int limit = 200, bool? hiddenGroups}) async {
    final hidden = hiddenGroups ?? searchesHiddenGroups;
    final listed = <String, Set<String>?>{
      for (final id in playlistIds) id: listedSeriesCategories(id),
    };
    final filtered =
        _activeViewerRestricted || listed.values.any((l) => l != null);
    final wider = filtered ? limit * 3 : limit;
    final rows =
        await _catalogDb.searchSeries(query, playlistIds, limit: wider);
    return rows
        .where((s) =>
            !_hiddenFromSearch(s.playlistId, s.categoryId, 'series', hidden) &&
            !GoneSeries.has(s.id) &&
            (listed[s.playlistId]?.contains(s.categoryId) ?? true))
        .take(limit)
        .toList();
  }

  /// Play on TV: the movie with composite [id] from the catalog, when the
  /// active viewer may see it (its playlist shown to them, its category and
  /// the title not hidden); else null.
  Future<Channel?> visibleCatalogMovie(String id) async {
    final shown = {for (final p in shownProfiles) p.id};
    for (final c in await _catalogDb.getVodByIds([id])) {
      if (shown.contains(c.playlistId) &&
          !_isHiddenForActiveViewer(c.playlistId, c.group, 'vod') &&
          !isChannelHidden(c)) {
        return c;
      }
    }
    return null;
  }

  /// Play on TV: the show with composite [id] ([XtreamSeries.id]), like
  /// [visibleCatalogMovie].
  Future<XtreamSeries?> visibleCatalogShow(String id) async {
    final shown = {for (final p in shownProfiles) p.id};
    for (final s in await _catalogDb.getSeriesByIds([id])) {
      if (shown.contains(s.playlistId) &&
          !_isHiddenForActiveViewer(s.playlistId, s.categoryId, 'series')) {
        return s;
      }
    }
    return null;
  }

  /// After the PIN (Play on TV): every group lock keeping [c] out opens
  /// for this run, as opening its group with the PIN does.
  void openLocksOf(Channel c) {
    if (_sessionFor(c.playlistId)?.openLocksOf(c) ?? false) {
      debugPrint('GroupLock: opened the groups of a channel sent from a phone');
    }
  }

  /// Every id this one playlist could plausibly have EPG data for — feeds
  /// `EpgService`'s per-playlist `knownChannelIds` filter (see that
  /// class's doc comment on why an unfiltered multi-provider EPG source
  /// is a real OOM risk). Same `isXtream ? liveChannels : channels` split
  /// as the merged [channels] getter above, just scoped to one session.
  ///
  /// Must be `rawId` (the real `tvg-id`/`epg_channel_id`) — or a manual
  /// override, see [Channel.epgId] — not the composite `id`: an XMLTV
  /// feed's own `<programme channel="...">` attribute is always that raw
  /// value, never `$playlistId::$rawId`. Confirmed as a real regression:
  /// with `id` here, this filter never matched a single `<programme>`
  /// while parsing, so every channel showed "No program data" regardless
  /// of a real, successful EPG refresh — see `EpgGuide`'s callers for the
  /// matching display-side fix. `epgId`, not `rawId` directly, for the
  /// same reason every EPG-lookup call site uses it — a channel with a
  /// manual assignment (`Channel.epgIdOverride`) needs *that* id to
  /// survive this filter on the next refresh, not its own unassignable
  /// provider id.
  /// Every enabled playlist's guides, for [EpgService]: its own EPG URL,
  /// then its extra guides in their order (Settings > EPG > More guides,
  /// the playlist editor, Vesper AI). The order is the priority: a channel
  /// an earlier guide fills keeps it ([EpgService] drops it from later
  /// guides). One list for the startup timer and the EPG settings page:
  /// the page used to rebuild it without the extra guides. A blank EPG URL
  /// on an M3U = the guides its list names ([PlaylistProfile.guideUrls]).
  List<EpgSource> epgSources() => [
        for (final p in profiles)
          if (PlaylistsHere.used(_storage, p))
            for (final url in p.guideUrls)
              (url: url, knownChannelIds: knownChannelIdsFor(p.id)),
      ];

  Set<String> knownChannelIdsFor(String playlistId) =>
      _shownGuideIds(playlistId) ?? const {};

  /// Each enabled playlist's guide links -> the guide ids of its shown
  /// live channels ([knownChannelIdsFor]), merged when playlists share a
  /// guide: what a guide update stores. Read by `EpgService` once the live
  /// lists are loaded (`guideFilters`), not when the update was asked
  /// for: a filter built before the list loaded was empty, and an empty
  /// filter stores the whole guide, hidden channels included (owner's
  /// Homatics, 2026-11-30: ~154,000 programmes for one guide). Null = a
  /// playlist of that guide has no live list yet (the update skips that
  /// guide and keeps its rows); an empty set = every channel is hidden.
  Map<String, Set<String>?> guideFilters() {
    final out = <String, Set<String>?>{};
    for (final p in profiles) {
      if (!PlaylistsHere.used(_storage, p)) continue;
      final ids = _shownGuideIds(p.id);
      for (final url in p.guideUrls) {
        if (url.isEmpty) continue;
        if (ids == null) {
          out[url] = null;
        } else if (!out.containsKey(url)) {
          out[url] = {...ids};
        } else {
          out[url]?.addAll(ids);
        }
      }
    }
    return out;
  }

  /// The guide ids of [playlistId]'s shown live channels; null when its
  /// live list isn't loaded (no session, or no channel yet).
  Set<String>? _shownGuideIds(String playlistId) {
    final session = _sessionFor(playlistId);
    if (session == null) return null;
    final live = session.isXtream ? session.liveChannels : session.channels;
    if (live.isEmpty) return null;
    // Skip hidden groups/channels — a catalog with thousands of live
    // channels but only a handful of groups actually kept visible (a real
    // 8kStrong setup: 1,747 groups, ~15-20 active) was retaining EPG
    // programme data for every single one regardless, since this filter
    // used to return the whole catalog unconditionally. That's tens of
    // thousands of discarded-by-the-UI-but-still-parsed programmes held in
    // memory for nothing, which is real pressure on a Fire Stick's tight
    // heap during an EPG refresh — confirmed as a contributing factor in a
    // real low-memory kill on real hardware.
    return live
        .where((c) =>
            !session.hiddenGroups.contains(session.liveGroupOf(c)) &&
            !session.isLiveHidden(c.rawId))
        .map((c) => c.epgId)
        .toSet();
  }

  /// Normalized EPG id -> days of past programmes to keep, for every
  /// visible live channel with catch-up in an enabled playlist (the same
  /// visibility rule as [knownChannelIdsFor]). Capped at
  /// [AppConstants.catchupEpgMaxDays]; the longest wins when channels
  /// share an id. Feeds `EpgService.catchupDaysProvider`.
  /// EpgService asks every 20 s, from screen builds: a full pass over
  /// every live channel (~350k for a 13-playlist user) blocked an Onn box
  /// (LOG-2L5D3S). Cached until a live list or hidden state changes, and
  /// at most 5 minutes (own-group moves aren't in the key).
  String? _catchupKey;
  DateTime? _catchupAt;
  Map<String, int> _catchupDays = const {};

  /// Changes when an enabled playlist's live list or hidden state does.
  String _liveListsKey() => [
        for (final s in _sessions)
          if (_shown(s))
            '${s.profile.id}:${identityHashCode(s.isXtream ? s.liveChannels : s.channels)}'
                ':${(s.isXtream ? s.liveChannels : s.channels).length}'
                ':${s.hiddenGroups.length}:${s.hiddenChannels.length}'
                ':${s.editHidden.length}:${s.mergeHidden.length}'
      ].join('|');

  Map<String, int> catchupDaysByEpgId() {
    final key = _liveListsKey();
    final at = _catchupAt;
    if (key == _catchupKey &&
        at != null &&
        DateTime.now().difference(at) < const Duration(minutes: 5)) {
      return _catchupDays;
    }
    _catchupDays =
        PerfDiagnostics.timedSync('catchupDays', _computeCatchupDaysByEpgId);
    _catchupKey = key;
    _catchupAt = DateTime.now();
    return _catchupDays;
  }

  Map<String, int> _computeCatchupDaysByEpgId() {
    final out = <String, int>{};
    for (final session in _sessions) {
      if (!_shown(session)) continue;
      for (final c
          in (session.isXtream ? session.liveChannels : session.channels)) {
        if (!c.hasCatchup ||
            session.hiddenGroups.contains(session.liveGroupOf(c)) ||
            session.isLiveHidden(c.rawId)) {
          continue;
        }
        final days = c.catchupDays.clamp(1, AppConstants.catchupEpgMaxDays);
        final id = normalizeEpgId(c.epgId);
        if ((out[id] ?? 0) < days) out[id] = days;
      }
    }
    return out;
  }

  /// Normalized EPG id -> the event a visible live channel's own name
  /// announces (`NBA 01: Nuggets vs. Pacers @ 7 Nov 04:58 PM ET`), for the
  /// guide when the provider lists nothing (`EpgService.nameEventsProvider`).
  /// Cached like [catchupDaysByEpgId]: the same identical map comes back
  /// until a live list or hidden state changes, or 5 minutes pass.
  String? _nameEventsKey;
  DateTime? _nameEventsAt;
  Map<String, ChannelNameEvent> _nameEvents = const {};
  Set<String> _idleEventIds = const {};

  Map<String, ChannelNameEvent> channelNameEventsByEpgId() {
    final key = _liveListsKey();
    final at = _nameEventsAt;
    if (key == _nameEventsKey && at != null) {
      // Older than 5 minutes: keep answering with it while the names are
      // read again in the background, a slice at a time. Read here, on the
      // main thread, the pass took 339 ms and stalled a group change on the
      // Homatics (2026-11-12).
      if (DateTime.now().difference(at) >= const Duration(minutes: 5)) {
        unawaited(_refreshNameEvents(key));
      }
      return _nameEvents;
    }
    final out = <String, ChannelNameEvent>{};
    final idle = <String>{};
    // SlowMain with what it read (counts only): the pass's cost follows the
    // names it parses, not the list's size.
    final watch = Stopwatch()..start();
    var lists = 0, scanned = 0, parsed = 0;
    final now = DateTime.now();
    for (final session in _sessions) {
      if (!_shown(session)) continue;
      lists++;
      final channels =
          session.isXtream ? session.liveChannels : session.channels;
      scanned += channels.length;
      for (var i = 0; i < channels.length; i++) {
        if (_readNameEvent(session, channels[i], now, out, idle)) parsed++;
      }
    }
    final ms = watch.elapsedMilliseconds;
    if (ms >= 200) {
      debugPrint('SlowMain: nameEvents ${ms}ms ($lists lists, $scanned '
          'channels, $parsed names read, ${out.length} events, '
          '${idle.length} idle slots)');
    }
    _setNameEvents(key, out, idle);
    return _nameEvents;
  }

  bool _nameEventsRefreshing = false;

  /// [channelNameEventsByEpgId]'s pass, yielding every 2000 channels so
  /// frames keep coming. Dropped if a live list changes meanwhile (the next
  /// read then does a fresh pass).
  Future<void> _refreshNameEvents(String key) async {
    if (_nameEventsRefreshing) return;
    _nameEventsRefreshing = true;
    try {
      final now = DateTime.now();
      final out = <String, ChannelNameEvent>{};
      final idle = <String>{};
      var n = 0;
      for (final session in List.of(_sessions)) {
        if (!_shown(session)) continue;
        final channels =
            session.isXtream ? session.liveChannels : session.channels;
        for (var i = 0; i < channels.length; i++) {
          if (++n % 2000 == 0) {
            await Future<void>.delayed(Duration.zero);
            if (_liveListsKey() != key) return;
          }
          _readNameEvent(session, channels[i], now, out, idle);
        }
      }
      if (_liveListsKey() == key) _setNameEvents(key, out, idle);
    } finally {
      _nameEventsRefreshing = false;
    }
  }

  /// True when it parsed [c]'s name for an event (`@` in it).
  bool _readNameEvent(PlaylistSession session, Channel c, DateTime now,
      Map<String, ChannelNameEvent> out, Set<String> idle) {
    final name = c.name;
    final hasAt = name.contains('@');
    if (!hasAt && !mayBeIdleEventChannelName(name)) return false;
    if (!c.isLive ||
        session.hiddenGroups.contains(session.liveGroupOf(c)) ||
        session.isLiveHidden(c.rawId)) {
      return false;
    }
    final event = hasAt ? parseChannelNameEvent(name, now: now) : null;
    if (event != null) {
      out.putIfAbsent(normalizeEpgId(c.epgId), () => event);
    } else if (isIdleEventChannelName(name)) {
      idle.add(normalizeEpgId(c.epgId));
    }
    return hasAt;
  }

  void _setNameEvents(
      String key, Map<String, ChannelNameEvent> events, Set<String> idle) {
    _nameEvents = events;
    // Kept identical while unchanged: EpgService drops its merged rows
    // whenever a new set comes back.
    if (!setEquals(idle, _idleEventIds)) _idleEventIds = idle;
    _nameEventsKey = key;
    _nameEventsAt = DateTime.now();
  }

  /// Normalized EPG ids of visible idle event slots (`TSN+ 07: NO EVENT`):
  /// their guide row says "No game at this time" when the provider lists
  /// nothing (`EpgService.idleEventIdsProvider`). Same pass and cache as
  /// [channelNameEventsByEpgId].
  Set<String> idleEventChannelEpgIds() {
    channelNameEventsByEpgId();
    return _idleEventIds;
  }

  /// Ensures every enabled Xtream playlist's live channel list is loaded —
  /// see `PlaylistSession.ensureLiveChannelsLoaded`'s doc comment for why
  /// this is lazy per playlist. Safe to call unconditionally on every
  /// build; no-ops for anything already loaded.
  ///
  /// One list at a time, the viewer's own playlists first, then the ones
  /// other profiles use (every profile's load: guides, pairing). Decoded on
  /// four isolates at once, a Homatics' UI froze 7 s after Who's watching
  /// until the first was done, three of the four lists for other profiles
  /// (LOG-CD29S7, 2026-12-18; one at a time froze nothing in the benchmark).
  /// Calls while it runs share it, and it completes once every list is in,
  /// a playlist turned on meanwhile included.
  Future<void> ensureLiveChannelsLoaded() => _liveLoadRun ??=
      _loadLiveListsInTurn().whenComplete(() => _liveLoadRun = null);

  /// The viewer's own playlists' lists only (they come first): what
  /// [visibleChannels] lists. The rest goes on loading behind it. For a
  /// caller that reads only what this viewer sees (the startup resume).
  Future<void> ensureShownLiveChannelsLoaded() {
    final all = ensureLiveChannelsLoaded();
    final shown = _liveShownLoaded;
    // A playlist shown since the run went past them (another viewer): all.
    final behind = _enabledSessionsSorted.any((s) =>
        s.isXtream && s.liveChannels.isEmpty && s.liveChannelsFuture == null);
    return shown == null || behind ? all : shown;
  }

  Future<void>? _liveLoadRun;
  Future<void>? _liveShownLoaded;

  Future<void> _loadLiveListsInTurn() async {
    final shownDone = Completer<void>();
    _liveShownLoaded = shownDone.future;
    final watch = Stopwatch()..start();
    final done = <PlaylistSession>{};
    var loads = 0, shownLoads = 0, shownMs = 0;
    try {
      // The order is read again at each step: a playlist turned on or a
      // profile switched meanwhile.
      for (var shownPart = true;;) {
        final next = (shownPart
                ? _enabledSessionsSorted
                : _loadedSessionsSorted.where((s) => !_shown(s)))
            .where((s) => !done.contains(s))
            .firstOrNull;
        if (next == null) {
          if (!shownPart) break;
          shownPart = false;
          shownMs = watch.elapsedMilliseconds;
          shownLoads = loads;
          if (!shownDone.isCompleted) shownDone.complete();
          continue;
        }
        done.add(next);
        final before = next.liveLoads;
        try {
          await next.ensureLiveChannelsLoaded();
        } catch (e) {
          // One list failing never keeps the others from loading.
          debugPrint('LiveLoad: playlist=${next.profile.id} failed: '
              '${e.runtimeType}');
        }
        loads += next.liveLoads - before;
      }
    } finally {
      if (!shownDone.isCompleted) shownDone.complete();
    }
    if (loads > 0) {
      debugPrint('LiveLoad: $loads list(s) one at a time in '
          '${watch.elapsedMilliseconds} ms ($shownLoads shown first, '
          'in $shownMs ms; ${loads - shownLoads} for other profiles)');
    }
  }

  // --- Favorites (per viewer — see `applyActiveViewer`) ----------------------

  /// A restricted viewer's hidden-but-previously-favorited channel/series
  /// shouldn't still show up in Favorites just because it was favorited
  /// before its group got hidden (by them or by whoever set up their
  /// profile) — every favorite getter below filters through this. Uses the
  /// session's already-computed [PlaylistSession.hiddenGroups] (the
  /// blocklist-or-allowlist result — see that field's own doc comment),
  /// not a second hidden-groups lookup of its own.
  /// [type]: the tab [group] is on ('tv', 'vod', 'series'): Movies / TV
  /// Shows categories hide per tab (`GroupHides`).
  bool _isHiddenForActiveViewer(String playlistId, String group,
          [String type = 'tv']) =>
      _sessionFor(playlistId)?.isHiddenIn(type, group) ?? false;

  // A saved favourite can belong to a category not loaded this session.
  // Restricted viewers must still opt in to that category explicitly.
  bool _isFavoriteGroupVisible(String playlistId, String group,
          [String type = 'tv']) =>
      !_isHiddenForActiveViewer(playlistId, group, type) &&
      (!_activeViewerRestricted ||
          _storage.getShownGroups(playlistId).contains(group));

  List<Channel> get favoriteChannels => _enabledSessionsSorted
          .expand((s) => s.catalogInDb
              ? [
                  ...(s.isXtream ? s.liveChannels : s.channels),
                  ...s.allCachedVod
                ]
              : s.channels)
          .where((c) {
        if (_isHiddenForActiveViewer(
            c.playlistId, c.group, c.isLive ? 'tv' : 'vod')) {
          return false;
        }
        final favoritedGroups = _sessionFor(c.playlistId)?.favoritedGroups;
        return c.isFavorite || (favoritedGroups?.contains(c.group) ?? false);
      }).toList();

  /// The TV tab's Favourites list: starred live channels plus every
  /// channel of a favourited live group, per playlist in order (starred
  /// first within each playlist). Cached like [visibleChannels]: the TV
  /// tab opens on Favourites, and this scanned every live channel on each
  /// TV home build (~0.6 s per build with a 144k-channel M3U, LOG-QKPTCP).
  List<Channel> get favoriteLiveChannelsWithGroups => List.of(
      _visibleCache['favoritesWithGroups'] ??= _favoriteLiveChannelsWithGroups);

  List<Channel> get _favoriteLiveChannelsWithGroups =>
      PerfDiagnostics.timedPart('favourites',
          () => _enabledSessionsSortedFor('tv').expand(_favoritesOf).toList());

  /// [s]'s starred live channels, then its favourited groups' channels,
  /// playlist order. Xtream: only starred channels have their group worked
  /// out, and favourited groups come from the group index; it used to work
  /// out the group of all ~27k channels per playlist, after every notify
  /// (145 ms on the Homatics for the Favourites list, owner 2026-11-18).
  List<Channel> _favoritesOf(PlaylistSession s) {
    if (!s.isXtream) return _favoritesScanned(s);
    final live = s.liveChannels;
    final starred = [
      for (final c in live)
        if (c.isFavorite &&
            !_isHiddenForActiveViewer(c.playlistId, s.liveGroupOf(c)))
          c,
    ];
    final groups = [
      for (final g in s.favoritedGroups)
        if (!_isHiddenForActiveViewer(s.profile.id, g)) g,
    ];
    if (groups.isEmpty) return starred;
    final starredIds = {for (final c in starred) c.id};
    final inGroups = Set<Channel>.identity()
      ..addAll([for (final g in groups) ...s.liveChannelsInGroup(g)]);
    return [
      ...starred,
      for (final c in live)
        if (inGroups.contains(c) && !starredIds.contains(c.id)) c,
    ];
  }

  List<Channel> _favoritesScanned(PlaylistSession s) {
    final live = s.allLiveChannels;
    final visible = live
        .where((c) => !_isHiddenForActiveViewer(c.playlistId, s.liveGroupOf(c)))
        .toList();
    final starred = visible.where((c) => c.isFavorite).toList();
    final starredIds = {for (final c in starred) c.id};
    return [
      ...starred,
      ...visible.where((c) =>
          !starredIds.contains(c.id) &&
          s.favoritedGroups.contains(s.liveGroupOf(c))),
    ];
  }

  FavoriteLiveSort get favoriteLiveSort =>
      FavoriteLiveSort.values
          .where((sort) => sort.name == _storage.getFavoriteLiveSort())
          .firstOrNull ??
      FavoriteLiveSort.original;

  Future<void> setFavoriteLiveSort(FavoriteLiveSort value) async {
    await _storage.setFavoriteLiveSort(value.name);
    notifyListeners();
  }

  /// List and Timeline share the same order. Explicit alphabetical sorting
  /// only applies when playlists are mixed, and never rewrites manual order.
  List<Channel> orderedFavoriteLiveChannels({bool mixPlaylists = false}) {
    var channels = favoriteLiveChannelsWithGroups;
    final sort = favoriteLiveSort;
    if (mixPlaylists && sort != FavoriteLiveSort.original) {
      return sortedByName(channels, (c) => c.name,
          descending: sort == FavoriteLiveSort.zToA);
    }
    if (mixPlaylists) {
      final starred =
          sortedByName(channels.where((c) => c.isFavorite), (c) => c.name);
      channels = [...starred, ...channels.where((c) => !c.isFavorite)];
    }
    final order = _storage.getFavoriteLiveOrder();
    if (order.isEmpty) return channels;
    final byId = {for (final c in channels) c.id: c};
    return [
      for (final id in order)
        if (byId.containsKey(id)) byId.remove(id)!,
      for (final c in channels)
        if (byId.containsKey(c.id)) c,
    ];
  }

  /// Swap adjacent visible favourites, retaining unavailable channels in the
  /// saved order for when their playlist/group becomes visible again.
  /// Provider and own-group orders are deliberately independent.
  Future<int?> moveFavoriteLiveChannel(Channel channel, int delta,
      {bool mixPlaylists = false}) async {
    final shown = orderedFavoriteLiveChannels(mixPlaylists: mixPlaylists);
    final viewer = _storage.getActiveViewerId();
    final from = shown.indexWhere((c) => c.id == channel.id);
    if (from < 0) return null;
    final to = (from + delta).clamp(0, shown.length - 1);
    if (from == to) return null;
    var order = _storage.getFavoriteLiveOrder().toSet().toList();
    if (mixPlaylists && favoriteLiveSort != FavoriteLiveSort.original) {
      // A manual move begins with the currently displayed alphabetical list.
      // Keep unavailable ids in their saved slots instead of dropping them.
      final visible = shown.map((c) => c.id).toSet();
      var next = 0;
      order = [
        for (final id in order)
          if (visible.contains(id)) shown[next++].id else id
      ];
      order.addAll(shown.skip(next).map((c) => c.id));
    }
    final known = order.toSet();
    order.addAll(shown.map((c) => c.id).where((id) => known.add(id)));
    final a = order.indexOf(channel.id);
    final b = order.indexOf(shown[to].id);
    order[a] = shown[to].id;
    order[b] = channel.id;
    await _storage.setFavoriteLiveOrder(order, viewerId: viewer);
    await _storage.setFavoriteLiveSort(FavoriteLiveSort.original.name,
        viewerId: viewer);
    notifyListeners();
    return to;
  }

  /// Put one visible favourite at [index] of the shown list (0 = top), the
  /// others keeping their order: an AI app's "move RDS Info to the top"
  /// (owner, 2026-11-09). Returns the new index.
  Future<int?> placeFavoriteLiveChannel(Channel channel, int index,
      {bool mixPlaylists = false}) async {
    final shown = orderedFavoriteLiveChannels(mixPlaylists: mixPlaylists);
    final from = shown.indexWhere((c) => c.id == channel.id);
    if (from < 0) return null;
    final to = index.clamp(0, shown.length - 1);
    if (from == to) return to;
    await _saveFavoriteLiveSequence(shown.map((c) => c.id).toList()
      ..removeAt(from)
      ..insert(to, channel.id));
    return to;
  }

  /// The visible favourites with [first] (ids) at the top in that order and
  /// the rest after them in their current order: an AI app's "CP24 first,
  /// then my Canadian channels, then US..." (owner, 2026-11-09). Ids that
  /// aren't shown favourites are skipped. Returns the new list.
  Future<List<Channel>> orderFavoriteLiveChannels(List<String> first,
      {bool mixPlaylists = false}) async {
    final shown = orderedFavoriteLiveChannels(mixPlaylists: mixPlaylists);
    final known = {for (final c in shown) c.id};
    final lead = [
      for (final id in first.toSet())
        if (known.contains(id)) id
    ];
    final leading = lead.toSet();
    await _saveFavoriteLiveSequence([
      ...lead,
      for (final c in shown)
        if (!leading.contains(c.id)) c.id
    ]);
    return orderedFavoriteLiveChannels(mixPlaylists: mixPlaylists);
  }

  /// Saves [ids] (every shown favourite, in their new order) as the manual
  /// order. Unavailable ids keep their saved slots, as in
  /// [moveFavoriteLiveChannel].
  Future<void> _saveFavoriteLiveSequence(List<String> ids) async {
    final viewer = _storage.getActiveViewerId();
    final visible = ids.toSet();
    var next = 0;
    final order = [
      for (final id in _storage.getFavoriteLiveOrder().toSet())
        if (visible.contains(id)) ids[next++] else id
    ];
    order.addAll(ids.skip(next));
    await _storage.setFavoriteLiveOrder(order, viewerId: viewer);
    await _storage.setFavoriteLiveSort(FavoriteLiveSort.original.name,
        viewerId: viewer);
    notifyListeners();
  }

  /// The starred live channels, without favourited groups' other channels
  /// ([favoriteLiveChannelsWithGroups]). Hidden by the group the TV lists
  /// them in ([liveGroupOf]), as Favourites does: with the provider's, one
  /// moved out of a hidden group showed there but wasn't one of these, and
  /// Back from full screen left Favourites (2026-12-14).
  List<Channel> get favoriteLiveChannels =>
      List.of(_visibleCache['favorites'] ??= _enabledSessionsSortedFor('tv')
          .expand((s) => s.allLiveChannels.where((c) =>
              c.isFavorite &&
              !_isHiddenForActiveViewer(c.playlistId, s.liveGroupOf(c))))
          .toList());

  /// Resolve saved ids, never the database's legacy Main-only favourite bit.
  /// Cached by viewer/ids/enabled playlists so calling from build is safe.
  /// Small batches also support older Android SQLite variable limits.
  Future<void> ensureFavoriteCatalogLoaded() {
    final playlists =
        _enabledSessionsSorted.where((s) => s.catalogInDb).toList();
    // An M3U movie's id has no `xt_vod_`: any of the playlist's starred
    // ids may be one (the live ones simply aren't in the database).
    final vodIds = _favoriteIds
        .where((id) => playlists.any((s) => id.startsWith(
            s.isXtream ? '${s.profile.id}::xt_vod_' : '${s.profile.id}::')))
        .toList();
    final seriesIds = _favoriteSeriesIds
        .where((id) => playlists.any((s) => id.startsWith('${s.profile.id}::')))
        .toList();
    final key = jsonEncode([
      _storage.getActiveViewerId(),
      playlists.map((s) => s.profile.id).toList(),
      vodIds,
      seriesIds,
    ]);
    if (_favoriteCatalogKey == key && _favoriteCatalogFuture != null) {
      return _favoriteCatalogFuture!;
    }
    _favoriteCatalogKey = key;
    final generation = ++_favoriteCatalogGeneration;
    return _favoriteCatalogFuture =
        _loadFavoriteCatalog(generation, vodIds, seriesIds);
  }

  Future<List<T>> _favoriteRows<T>(
      List<String> ids, Future<List<T>> Function(List<String>) read) async {
    final rows = <T>[];
    for (var offset = 0; offset < ids.length; offset += 400) {
      rows.addAll(
          await read(ids.sublist(offset, (offset + 400).clamp(0, ids.length))));
    }
    return rows;
  }

  Future<void> _loadFavoriteCatalog(
      int generation, List<String> vodIds, List<String> seriesIds) async {
    try {
      final (movies, shows) = await (
        _favoriteRows(vodIds, _catalogDb.getVodByIds),
        _favoriteRows(seriesIds, _catalogDb.getSeriesByIds),
      ).wait;
      if (generation != _favoriteCatalogGeneration) return;
      _favoriteVod
        ..clear()
        ..addEntries(movies.where((c) => _favoriteIds.contains(c.id)).map((c) {
          c.isFavorite = true;
          return MapEntry(c.id, c);
        }));
      _favoriteShows
        ..clear()
        ..addEntries(
            shows.where((s) => _favoriteSeriesIds.contains(s.id)).map((s) {
          s.isFavorite = true;
          return MapEntry(s.id, s);
        }));
      notifyListeners();
    } catch (e) {
      // Permit a later visit/rebuild to retry; a viewer switch invalidates
      // this request and must never receive its rows or error state.
      if (generation == _favoriteCatalogGeneration) _favoriteCatalogKey = null;
      debugPrint('Favourite catalog load failed: $e');
    }
  }

  List<Channel> get favoriteMovies =>
      List.of(_visibleCache['favoriteMovies'] ??=
          _enabledSessionsSorted.expand((s) {
        final byId = <String, Channel>{
          if (s.catalogInDb)
            for (final c in _favoriteVod.values)
              if (c.playlistId == s.profile.id) c.id: c,
          for (final c
              in s.catalogInDb ? s.allCachedVod : s.m3uEntriesOf('vod'))
            c.id: c,
        };
        return byId.values.where((c) =>
            _favoriteIds.contains(c.id) &&
            _isFavoriteGroupVisible(c.playlistId, c.group, 'vod'));
      }).toList());

  List<XtreamSeries> get favoriteSeries => _enabledSessionsSorted
      .where((s) => s.catalogInDb)
      .expand((s) => <String, XtreamSeries>{
            for (final item in _favoriteShows.values)
              if (item.playlistId == s.profile.id) item.id: item,
            for (final item in s.allCachedSeries) item.id: item,
          }.values.where((item) =>
              _favoriteSeriesIds.contains(item.id) &&
              _isFavoriteGroupVisible(
                  item.playlistId, item.categoryId, 'series')))
      .toList();

  List<Channel> get favoriteShowChannels =>
      List.of(_visibleCache['favoriteShows'] ??= _enabledSessionsSorted
          .where((s) => !s.catalogInDb)
          .expand((s) => s.m3uEntriesOf('series'))
          .where((c) =>
              c.isFavorite &&
              !_isHiddenForActiveViewer(c.playlistId, c.group, 'series'))
          .toList());

  /// Hold OK > Select on the TV (owner, 2026-11-18): many live channels
  /// into or out of Favourites at once, with one save and one rebuild.
  /// Returns how many changed.
  Future<int> setLiveFavorites(
      Iterable<Channel> channels, bool favorite) async {
    final changed = <Channel>[];
    for (final c in channels) {
      c.isFavorite = favorite;
      if (_favoriteIds.contains(c.id) == favorite) continue;
      favorite ? _favoriteIds.add(c.id) : _favoriteIds.remove(c.id);
      changed.add(c);
    }
    if (changed.isEmpty) return 0;
    if (favorite) _rememberSavedLive(changed);
    final ids = {for (final c in changed) c.id};
    _invalidateFavoriteCatalog();
    for (final session in _sessions) {
      for (final list in [session.channels, session.liveChannels]) {
        for (final copy in list) {
          if (ids.contains(copy.id)) copy.isFavorite = favorite;
        }
      }
    }
    await _storage.setFavorites(_favoriteIds);
    notifyListeners();
    return changed.length;
  }

  Future<void> toggleFavorite(Channel channel) async {
    channel.isFavorite = !_favoriteIds.contains(channel.id);
    if (channel.isFavorite) {
      _favoriteIds.add(channel.id);
      _rememberSavedLive([channel]);
    } else {
      _favoriteIds.remove(channel.id);
    }
    final owner = _sessionFor(channel.playlistId);
    if (channel.isFavorite &&
        (owner?.catalogInDb ?? false) &&
        (channel.rawId.startsWith('xt_vod_') ||
            // An M3U movie in the catalog database (not an episode).
            (!owner!.isXtream &&
                channel.onDemand &&
                channel.seriesId == null))) {
      _favoriteVod[channel.id] = channel;
    } else {
      _favoriteVod.remove(channel.id);
    }
    _invalidateFavoriteCatalog();
    for (final session in _sessions) {
      for (final list in [
        session.channels,
        session.liveChannels,
        ...session.vodByCategoryName.values,
      ]) {
        for (final copy in list) {
          if (copy.id == channel.id) copy.isFavorite = channel.isFavorite;
        }
      }
    }
    await _storage.setFavorites(_favoriteIds);
    // Only while Main is active — downgrade insurance, not the source of
    // truth (see `CatalogDatabase.isVodFavorite`'s doc comment). Writing
    // this for a *non-Main* viewer would make the column actively wrong
    // for everyone else, not just stale: a bare bit can't represent "is
    // this favorited" for more than one viewer at once. Harmless no-op for
    // a live/M3U channel either way (no matching row in the database).
    if (_storage.getActiveViewerId() == AppConstants.mainViewerId) {
      await _catalogDb.setVodFavorite(channel.id, channel.isFavorite);
    }
    notifyListeners();
  }

  bool isSeriesFavorited(String seriesId) =>
      _favoriteSeriesIds.contains(seriesId);

  /// The composite-id equivalent of [isSeriesFavorited] — used by
  /// `PlaybackService.reloadForViewer` to re-stamp `isFavorite` on its own
  /// recently-played list after a viewer switch, without needing to search
  /// every session's own channel lists for a match.
  bool isChannelFavorited(String channelId) => _favoriteIds.contains(channelId);

  Future<void> toggleSeriesFavorite(XtreamSeries series) async {
    series.isFavorite = !_favoriteSeriesIds.contains(series.id);
    if (series.isFavorite) {
      _favoriteSeriesIds.add(series.id);
    } else {
      _favoriteSeriesIds.remove(series.id);
    }
    if (series.isFavorite) {
      _favoriteShows[series.id] = series;
    } else {
      _favoriteShows.remove(series.id);
    }
    _invalidateFavoriteCatalog();
    for (final session in _sessions) {
      for (final list in session.seriesByCategoryName.values) {
        for (final copy in list) {
          if (copy.id == series.id) copy.isFavorite = series.isFavorite;
        }
      }
    }
    await _storage.setFavoriteSeries(_favoriteSeriesIds);
    // See the matching comment in toggleFavorite above.
    if (_storage.getActiveViewerId() == AppConstants.mainViewerId) {
      await _catalogDb.setSeriesFavorite(series.id, series.isFavorite);
    }
    notifyListeners();
  }

  /// Hold on a tab's Favourites entry: empties that tab's Favourites for the
  /// active viewer — its starred items and its favourited groups (the
  /// Favourites view shows both). [tab] is 'TV', 'Movies' or 'TV Shows';
  /// [groups] are the tab's favourited groups, from the screen that lists
  /// them. Movies/series not loaded yet are cleared by id prefix, so a
  /// starred title in an unopened category doesn't survive.
  Future<void> clearFavorites(
      String tab, Iterable<({String playlistId, String title})> groups) async {
    final enabled = _enabledSessionsSorted.map((s) => '${s.profile.id}::');
    bool ofEnabled(String id) => enabled.any(id.startsWith);
    final channelIds = <String>{
      ...switch (tab) {
        'Movies' => favoriteMovies,
        'TV Shows' => favoriteShowChannels,
        _ => favoriteLiveChannels,
      }
          .map((c) => c.id),
      if (tab == 'Movies')
        ..._favoriteIds
            .where((id) => ofEnabled(id) && id.contains('::xt_vod_')),
      if (tab == 'TV Shows')
        ..._favoriteIds.where((id) => ofEnabled(id) && id.contains('::xt_ep_')),
    };
    final seriesIds = tab == 'TV Shows'
        ? {
            ...favoriteSeries.map((s) => s.id),
            ..._favoriteSeriesIds.where(ofEnabled),
          }
        : const <String>{};
    _favoriteIds.removeAll(channelIds);
    _favoriteSeriesIds.removeAll(seriesIds);
    _favoriteVod.removeWhere((id, _) => channelIds.contains(id));
    _favoriteShows.removeWhere((id, _) => seriesIds.contains(id));
    _invalidateFavoriteCatalog();
    await _storage.setFavorites(_favoriteIds);
    await _storage.setFavoriteSeries(_favoriteSeriesIds);
    // See the matching comment in toggleFavorite.
    if (_storage.getActiveViewerId() == AppConstants.mainViewerId) {
      for (final id in channelIds) {
        await _catalogDb.setVodFavorite(id, false);
      }
      for (final id in seriesIds) {
        await _catalogDb.setSeriesFavorite(id, false);
      }
    }
    for (final g in groups) {
      await _sessionFor(g.playlistId)?.setGroupFavorited(g.title, false);
    }
    // Every loaded copy, not just the ones listed above.
    for (final session in _sessions) {
      session.restampFavorites();
    }
    notifyListeners();
  }

  /// [type]: the tab ('tv', 'vod', 'series'). A Movies / TV Shows
  /// category hides on its own tab only (`GroupHides`).
  Future<void> toggleGroupHidden(String playlistId, String groupTitle,
          {String type = 'tv'}) =>
      _sessionFor(playlistId)?.toggleGroupHidden(groupTitle, type: type) ??
      Future.value();

  Future<void> setGroupHidden(String playlistId, String groupTitle, bool hidden,
          {String type = 'tv', bool loadImmediately = true}) =>
      _sessionFor(playlistId)?.setGroupHidden(groupTitle, hidden,
          type: type, loadImmediately: loadImmediately) ??
      Future.value();

  Future<void> setGroupsHidden(
          String playlistId, Iterable<String> groupTitles, bool hidden,
          {String type = 'tv', bool loadImmediately = true}) =>
      _sessionFor(playlistId)?.setGroupsHidden(groupTitles, hidden,
          type: type, loadImmediately: loadImmediately) ??
      Future.value();

  /// [title] on tab [type] of [playlistId] is hidden by the viewer (not a
  /// PIN lock).
  bool isGroupSavedHidden(String playlistId, String type, String title) =>
      _sessionFor(playlistId)?.isSavedHiddenIn(type, title) ?? false;

  /// The name a Movies / TV Shows category of [playlistId] is renamed to,
  /// or null (the provider's name).
  String? categoryLabel(String playlistId, String type, String title) =>
      _sessionFor(playlistId)?.edits.categoryLabel(type, title);

  /// Hold OK on a Movies / TV Shows category > Rename… / Use the provider's
  /// name (''): see `PlaylistSession.renameCategory`.
  Future<void> renameCategory(
          String playlistId, String type, String title, String name) =>
      _sessionFor(playlistId)?.renameCategory(type, title, name) ??
      Future.value();

  /// Hold OK on a group > Add to / Remove from Favourites, or the playlist
  /// editor's Favourites tab (unstar a group from the phone). The version
  /// moves before the session notifies, so that notify redraws the TV tab
  /// ([liveViewSignature]) and the star-only pages: unstarring a group from
  /// the phone left its channels in the TV's Favourites until another change.
  Future<void> setGroupFavorited(
      String playlistId, String title, bool favorited) {
    final session = _sessionFor(playlistId);
    if (session == null) return Future.value();
    _favoritesVersion++;
    return session.setGroupFavorited(title, favorited);
  }

  /// Hold OK on a live group > Colour… (`GroupColor`): the colour id of
  /// group [title] of [playlistId], or of the viewer's own group [title]
  /// when [playlistId] is null. Null = none.
  String? groupColorOf(String? playlistId, String title) => playlistId == null
      ? _myGroupColors[title]
      : _sessionFor(playlistId)?.groupColors[title];

  /// [colorId] null = no colour.
  Future<void> setGroupColor(
          String? playlistId, String title, String? colorId) =>
      setGroupColorMany([(playlistId, title)], colorId);

  /// Several groups (playlist id, or null for the viewer's own groups +
  /// title) get [colorId] at once: one save per playlist (Colour… > Select
  /// more groups, Vesper AI).
  Future<void> setGroupColorMany(
      Iterable<(String?, String)> groups, String? colorId) async {
    final byPlaylist = <String?, List<String>>{};
    for (final (playlistId, title) in groups) {
      (byPlaylist[playlistId] ??= []).add(title);
    }
    for (final MapEntry(key: playlistId, value: titles) in byPlaylist.entries) {
      if (playlistId != null) {
        await _sessionFor(playlistId)?.setGroupColorMany(titles, colorId);
        continue;
      }
      final next = {..._myGroupColors};
      for (final title in titles) {
        if (colorId == null) {
          next.remove(title);
        } else {
          next[title] = colorId;
        }
      }
      _myGroupColors = next;
      await _storage.setGroupColors(GroupColor.ownScope, next);
      notifyListeners();
    }
  }

  /// The viewer's own groups' colours (title -> colour id).
  Map<String, String> _myGroupColors = {};

  /// Vesper / AI apps' groups `move` ("move every US group to the top", two
  /// people on 2026-12-01 couldn't): in each enabled playlist, the [type]
  /// groups [matches] picks go to the top / bottom ([to]), or just before /
  /// after the group named [anchor] (any case) when that playlist has it,
  /// keeping their own order. A playlist's groups only move among its own
  /// (the tabs list playlist after playlist), like Move Up / Down. Returns
  /// the moved titles by playlist id.
  Future<Map<String, List<String>>> moveGroupsWhere(
      String type, bool Function(String title) matches,
      {required String to, String? anchor}) async {
    if (type == 'tv' && mixGroupPlaylists) {
      return _moveMixedGroupsWhere(matches, to: to, anchor: anchor);
    }
    final moved = <String, List<String>>{};
    for (final s in _enabledSessionsSortedFor(type)) {
      final all = s.groupTitlesInOrder(type);
      bool isAnchor(String t) =>
          anchor != null && t.toLowerCase() == anchor.toLowerCase();
      final picked = [
        for (final t in all)
          if (matches(t) && !isAnchor(t)) t
      ];
      if (picked.isEmpty) continue;
      final rest = [
        for (final t in all)
          if (!picked.contains(t)) t
      ];
      final List<String> order;
      if (to == 'before' || to == 'after') {
        final at = rest.indexWhere(isAnchor);
        if (at < 0) continue;
        final cut = to == 'after' ? at + 1 : at;
        order = [...rest.take(cut), ...picked, ...rest.skip(cut)];
      } else if (to == 'bottom') {
        order = [...rest, ...picked];
      } else {
        order = [...picked, ...rest];
      }
      await s.setGroupLayout(type, order: order);
      moved[s.profile.id] = picked;
    }
    return moved;
  }

  /// Select… on the groups column > Move up / down / to top: [shownNow] =
  /// [playlistId]'s [type] groups as the column lists them, in their new
  /// order. Its groups the column doesn't list (hidden ones) keep their
  /// slots.
  Future<void> reorderShownGroups(
      String playlistId, String type, List<String> shownNow) async {
    final s = _sessionFor(playlistId);
    if (s == null) return;
    final full = s.groupTitlesInOrder(type);
    final known = full.toSet();
    final shown = [
      for (final t in shownNow)
        if (known.contains(t)) t
    ];
    final before = [
      for (final t in full)
        if (shown.contains(t)) t
    ];
    await s.setGroupLayout(type, order: withShownOrder(full, before, shown));
  }

  // --- Mix playlists in groups ---------------------------------------------

  /// Settings > Appearance > Live TV > Mix playlists in groups (per viewer,
  /// Discord, Ruben2020): the TV tab's live groups are one list across
  /// playlists, in [mixedTvGroups]' order, instead of a run per playlist.
  bool get mixGroupPlaylists => _storage.getMixGroupPlaylists();

  Future<void> setMixGroupPlaylists(bool on) async {
    if (on == mixGroupPlaylists) return;
    await _storage.setMixGroupPlaylists(on);
    notifyListeners();
  }

  /// How the mixed order names a group: `<playlistId>::<title>`.
  static String mixedGroupKey(String playlistId, String title) =>
      '$playlistId::$title';

  /// [groups] (any subset of [tvGroups], in its order) in the viewer's
  /// mixed order ([mixGroupsInOrder]).
  List<M3uGroup> mixedGroupOrder(List<M3uGroup> groups) =>
      mixGroupsInOrder(groups, _storage.getMixedGroupOrder());

  /// Every live group (hidden ones too) in the mixed order.
  List<M3uGroup> get mixedTvGroups => mixedGroupOrder(tvGroups);

  /// Moves live group [title] of [playlistId] by [delta] places among
  /// [shown] (the groups column as listed), across playlists, like
  /// [PlaylistSession.moveGroup] within one. Returns the new index in
  /// [shown], or null when it isn't there.
  Future<int?> moveMixedGroup(String playlistId, String title, int delta,
      {required List<M3uGroup> shown}) async {
    final key = mixedGroupKey(playlistId, title);
    final visible = <String>{
      for (final g in shown) mixedGroupKey(g.playlistId, g.title)
    }.toList();
    final from = visible.indexOf(key);
    if (from < 0) return null;
    final to = (from + delta).clamp(0, visible.length - 1);
    if (to == from) return from;
    final all = <String>{
      for (final g in mixedTvGroups) mixedGroupKey(g.playlistId, g.title)
    }.toList();
    // The column can show an order the full list doesn't have yet (A-Z):
    // the shown groups take the shown order first.
    final shownSet = visible.toSet();
    var next = 0;
    final base = [
      for (final k in all)
        if (shownSet.contains(k)) visible[next++] else k
    ];
    final anchor = visible[to];
    base.remove(key);
    final at = base.indexOf(anchor);
    base.insert(delta < 0 ? at : at + 1, key);
    await _saveMixedSequence(base);
    return to;
  }

  /// Saves [keys] first, in that order, then every other live group in
  /// its current mixed place (the editor's All playlists, Move Up / Down
  /// from an A-Z list). Keys of no loaded group are skipped.
  Future<void> setMixedGroupOrder(List<String> keys) async {
    final known = {
      for (final g in tvGroups) mixedGroupKey(g.playlistId, g.title)
    };
    final lead = [
      for (final k in keys.toSet())
        if (known.contains(k)) k
    ];
    final leading = lead.toSet();
    await _saveMixedSequence([
      ...lead,
      for (final g in mixedTvGroups)
        if (leading.add(mixedGroupKey(g.playlistId, g.title)))
          mixedGroupKey(g.playlistId, g.title),
    ]);
  }

  /// Saves [keys] (every loaded group, in their new order): saved entries
  /// of groups not loaded now (a playlist turned off) keep their slots,
  /// like the Favourites order.
  Future<void> _saveMixedSequence(List<String> keys) async {
    final viewer = _storage.getActiveViewerId();
    final visible = keys.toSet();
    var next = 0;
    final order = [
      for (final k in _storage.getMixedGroupOrder().toSet())
        if (visible.contains(k)) keys[next++] else k,
      ...keys.skip(next),
    ];
    await _storage.setMixedGroupOrder(order.toSet().toList(), viewerId: viewer);
    notifyListeners();
  }

  /// [moveGroupsWhere] for live groups with Mix playlists in groups on:
  /// across playlists, in the mixed order.
  Future<Map<String, List<String>>> _moveMixedGroupsWhere(
      bool Function(String title) matches,
      {required String to,
      String? anchor}) async {
    final all = mixedTvGroups;
    bool isAnchor(M3uGroup g) =>
        anchor != null && g.title.toLowerCase() == anchor.toLowerCase();
    final picked = [
      for (final g in all)
        if (matches(g.title) && !isAnchor(g)) g
    ];
    if (picked.isEmpty) return const {};
    final rest = [
      for (final g in all)
        if (!picked.contains(g)) g
    ];
    final List<M3uGroup> order;
    if (to == 'before' || to == 'after') {
      final at = rest.indexWhere(isAnchor);
      if (at < 0) return const {};
      final cut = to == 'after' ? at + 1 : at;
      order = [...rest.take(cut), ...picked, ...rest.skip(cut)];
    } else if (to == 'bottom') {
      order = [...rest, ...picked];
    } else {
      order = [...picked, ...rest];
    }
    await _saveMixedSequence(<String>{
      for (final g in order) mixedGroupKey(g.playlistId, g.title)
    }.toList());
    final moved = <String, List<String>>{};
    for (final g in picked) {
      final list = moved.putIfAbsent(g.playlistId, () => []);
      if (!list.contains(g.title)) list.add(g.title);
    }
    return moved;
  }

  /// See [PlaylistSession.moveGroup].
  Future<int?> moveGroup(
          String playlistId, String type, String title, int delta,
          {List<String>? shown}) =>
      _sessionFor(playlistId)?.moveGroup(type, title, delta, shown: shown) ??
      Future.value(null);

  /// See [PlaylistSession.moveChannel]; in one of the viewer's own groups
  /// the order spans every playlist, so it's kept by [UserGroups], and so
  /// is a provider group's once the editor moved or copied channels into
  /// it. [inGroup] = the group being browsed (a copy is listed in a group
  /// that isn't its own); its own group when null.
  Future<int?> moveChannel(Channel channel, int delta,
      {String? inGroup}) async {
    final group = inGroup ?? liveGroupOf(channel);
    if (_myGroups.contains(group)) {
      final to = _myGroups.moveChannel(group, channel.id, delta,
          visibleChannels(groupTitle: group, category: 'tv'));
      if (to != null) {
        await _saveMyGroups();
        _recordTouched(_myGroups.order[group] ?? const []);
      }
      return to;
    }
    if (_placedGroupOf(channel, group) case final ref?) {
      final to = _myGroups.moveChannelIn(
          ref,
          channel.id,
          delta,
          visibleChannels(
              playlistId: ref.playlistId, groupTitle: group, category: 'tv'));
      if (to != null) {
        await _saveMyGroups();
        _recordTouched(_myGroups.porder[ref.encode()] ?? const []);
      }
      return to;
    }
    final session = _sessionFor(channel.playlistId);
    final to = await session?.moveChannel(group, channel.rawId, delta);
    if (to != null && session != null) {
      _recordTouched([
        for (final raw in session.channelOrder[group] ?? const <String>[])
          '${channel.playlistId}::$raw'
      ]);
    }
    return to;
  }

  /// The playlist editor's channel order for [group] (clayts450, Discord
  /// 2026-11-20): [ids] (Channel.id, as the TV lists the group) become its
  /// order, kept where [moveChannel] keeps it: the viewer's own group, a
  /// provider group with channels placed into it, else [playlistId]'s own
  /// per-group order. Listed channels missing from [ids] follow in their
  /// current order. False when [group] lists nothing here.
  Future<bool> setChannelOrder(
      String playlistId, String group, List<String> ids) async {
    List<String> full(List<Channel> shown) {
      final listed = {for (final c in shown) c.id};
      final first = [
        for (final id in ids.toSet())
          if (listed.contains(id)) id,
      ];
      final firstSet = first.toSet();
      return [
        ...first,
        for (final c in shown)
          if (!firstSet.contains(c.id)) c.id,
      ];
    }

    if (_myGroups.contains(group)) {
      final shown = visibleChannels(groupTitle: group, category: 'tv');
      if (shown.isEmpty) return false;
      _myGroups.order[group] = full(shown);
      await _saveMyGroups();
      _recordTouched(_myGroups.order[group]!);
      return true;
    }
    final shown = visibleChannels(
        playlistId: playlistId, groupTitle: group, category: 'tv');
    if (shown.isEmpty) return false;
    for (final c in shown) {
      final ref = _placedGroupOf(c, group);
      if (ref != null && ref.playlistId == playlistId) {
        _myGroups.porder[ref.encode()] = full(shown);
        await _saveMyGroups();
        _recordTouched(_myGroups.porder[ref.encode()]!);
        return true;
      }
    }
    final session = _sessionFor(playlistId);
    if (session == null) return false;
    await session.setChannelOrder(group, [
      for (final id in full(shown))
        for (final c in shown)
          if (c.id == id && c.playlistId == playlistId) c.rawId,
    ]);
    _recordTouched([
      for (final raw in session.channelOrder[group] ?? const <String>[])
        '$playlistId::$raw'
    ]);
    return true;
  }

  /// The provider group titled [title] that lists [c], when it keeps its
  /// order in [UserGroups] (see [UserGroups.ordersHere]): the one [c] was
  /// moved or copied into, else its own playlist's.
  GroupRef? _placedGroupOf(Channel c, String title) {
    if (!_myGroups.hasPlacements && _myGroups.porder.isEmpty) return null;
    final to = _myGroups.providerMoveOf(c.id);
    if (to != null && to.title == title && isPlaylistEnabled(to.playlistId!)) {
      return to;
    }
    for (final r in _myGroups.copiesOf(c.id)) {
      if (!r.isOwn && r.title == title) return r;
    }
    final home = GroupRef.provider(c.playlistId, title);
    return _myGroups.ordersHere(home) ? home : null;
  }

  // --- The viewer's own groups (see UserGroups) --------------------------

  final UserGroups _myGroups = UserGroups();

  // --- Saved live channels follow a changed id (SavedLiveChannels) -------

  /// The viewer [_favoriteIds] / [_myGroups] belong to.
  String _favoritesViewer = AppConstants.mainViewerId;

  /// Per playlist: the live list [_checkSavedLive] last went through.
  final Map<String, int> _savedLiveChecked = {};

  /// Set while [applyActiveViewer] reloads every playlist's state: a check
  /// then would read a playlist still holding the previous profile's
  /// editor layer (and save it under the new one). Each is checked after.
  bool _reloadingViewer = false;

  /// After each live list load (and a viewer switch, via `applyEdits`):
  /// records the identity of every saved live channel the list has, and
  /// hands a saved id the list no longer has to the channel that took its
  /// place, in Favourites, their order and own groups. Once per list.
  ///
  /// An M3U line without a tvg-id is known by its place in the file
  /// (`ch_<n>`), so a line added above hands its id to another channel:
  /// MattTheTekie (Discord, 2026-12-06, LOG-5KKYAS) sorted his Japanese
  /// group A-Z and the next file put the order on other channels. So for a
  /// line id ([SavedLiveKey.isLineId]), and only on a list this device
  /// downloaded since this profile's last check ([StorageService
  /// .getLiveListGen]; never a cache restore or a sync's re-check, where
  /// another device's file version may differ):
  /// - one still in the list with maybe another channel on it, or a
  ///   same-named copy moved onto it, is looked for like a missing one;
  /// - one whose channel is gone while another took its line is parked
  ///   ([SavedLiveKey.parkedId]) until the channel is back;
  /// - all moves land at once, in Favourites, own groups and what the TV
  ///   and the editor keep by line id ([PlaylistSession.followIds]: channel
  ///   order, hidden channels, names, logos, hides, backups).
  /// Line ids keep their identity in their own key ([StorageService
  /// .getSavedLineKeys]): builds before this rewrite `vesper_saved_live_keys`
  /// from their own file, so it only counts when it agrees with the line.
  /// Send log: `SavedLive:`.
  void _checkSavedLive(PlaylistSession s) {
    if (_reloadingViewer) return;
    final live = s.allLiveChannels;
    // Mid viewer switch: [applyActiveViewer] checks again.
    if (live.isEmpty || _favoritesViewer != _storage.getActiveViewerId()) {
      return;
    }
    // A load applies the editor layer once before the playlist's own order,
    // hides and edits are read: the check after they load is the real one.
    if (!s.viewerStateLoaded) return;
    final mark = identityHashCode(live);
    if (_savedLiveChecked[s.profile.id] == mark) {
      // The same list after a save: what it touched takes its identity from
      // the list the viewer saw.
      _recordTouched(s.takeTouched());
      return;
    }
    _savedLiveChecked[s.profile.id] = mark;
    final viewer = _favoritesViewer;
    final pid = s.profile.id;
    final gen = _storage.getLiveListGen(pid);
    final checked = _storage.getSavedLiveGen(viewer, pid);
    final prefix = '$pid::';
    bool followed(String id) =>
        SavedLiveKey.isFollowedId(id.substring(prefix.length));
    final saved = {
      for (final id in _favoriteIds)
        if (id.startsWith(prefix)) id,
      for (final id in _myGroups.channelIds)
        if (id.startsWith(prefix)) id,
    };
    final lines = {
      ..._savedLines(s),
      for (final id in saved)
        if (followed(id)) id,
    };
    final keys = SavedLiveChannels.decode(_storage.getSavedLiveKeys(viewer));
    final lineKeys =
        SavedLiveChannels.decode(_storage.getSavedLineKeys(viewer));
    // This profile's first check here. A list this device downloaded on
    // this build (only downloads count [gen] up) is its own: it decides.
    // Not yet, with line identities already here (synced from a device on
    // this build, maybe made on another file version): the copy saved
    // before the update must not move them, the first download decides.
    // Neither: this list is the baseline.
    final fresh = checked == null
        ? gen > 0 || !lineKeys.keys.any((id) => id.startsWith(prefix))
        : checked != gen;
    if (saved.isEmpty &&
        lines.isEmpty &&
        !keys.keys.any((id) => id.startsWith(prefix)) &&
        !lineKeys.keys.any((id) => id.startsWith(prefix))) {
      unawaited(_storage.setSavedLiveGen(viewer, pid, gen));
      return;
    }
    var keysChanged = false, lineKeysChanged = false;
    void record(String id, SavedLiveKey k) {
      if (saved.contains(id) && keys[id] != k) {
        keys[id] = k;
        keysChanged = true;
      }
      if (lines.contains(id) && lineKeys[id] != k) {
        lineKeys[id] = k;
        lineKeysChanged = true;
      }
    }

    final here = <String>{};
    // Saved line ids with maybe another channel on their line now.
    final reused = <String, SavedLiveKey>{};
    final onLine = <String, Channel>{};
    // Same name, another stream: renumbered, or a same-named copy moved in.
    final copies = <String, SavedLiveKey>{};
    for (final c in live) {
      final inSaved = saved.contains(c.id);
      if (!inSaved && !lines.contains(c.id)) continue;
      here.add(c.id);
      final k = SavedLiveKey.of(c);
      if (!SavedLiveKey.isLineId(c.rawId)) {
        // An EPG / stream id: as before, its identity follows its channel.
        record(c.id, k);
        continue;
      }
      final legacy = inSaved ? keys[c.id] : null;
      final old = lineKeys[c.id] ??
          (legacy != null && !legacy.mayNotBe(c) ? legacy : null);
      if (old == null) {
        // Never seen here: this device's own new list names it (a synced id
        // whose identity hasn't come yet waits).
        if (fresh) record(c.id, k);
        continue;
      }
      if (old == k) {
        record(c.id, k);
        continue;
      }
      onLine[c.id] = c;
      if (old.mayNotBe(c)) {
        reused[c.id] = old;
      } else if (old.sameNameOtherStream(c)) {
        copies[c.id] = old;
      } else if (fresh) {
        record(c.id, k); // the same channel: renamed with its stream, regrouped
      }
    }
    if (!fresh) {
      reused.clear();
      copies.clear();
    }
    if (copies.isNotEmpty) {
      // A copy of the same name now carrying the saved stream, alone: it is
      // the saved one, moved a line. None (or several): renumbered in place.
      final want = {for (final k in copies.values) k.stream};
      final byStream = <String, List<Channel>>{};
      for (final c in live) {
        final stream = SavedLiveKey.streamKeyOf(c);
        if (want.contains(stream)) (byStream[stream] ??= []).add(c);
      }
      for (final e in copies.entries) {
        final c = onLine[e.key]!;
        final copy = [
          for (final o in byStream[e.value.stream] ?? const <Channel>[])
            if (o.id != c.id && e.value.sameName(o)) o
        ];
        if (copy.length == 1) {
          reused[e.key] = e.value;
        } else {
          record(e.key, SavedLiveKey.of(c));
        }
      }
    }
    final everything = {...saved, ...lines};
    // Starred movies / shows of this playlist are never in the live list,
    // and never keyed. A missing line id moves only on a new list.
    final missing = <String, SavedLiveKey>{};
    for (final id in everything) {
      if (here.contains(id)) continue;
      final line = followed(id);
      if (line && !fresh) continue;
      final k = line ? (lineKeys[id] ?? keys[id]) : keys[id];
      if (k != null) missing[id] = k;
    }
    final found = SavedLiveChannels.rescue({...missing, ...reused}, live);
    final moves = <String, String>{
      for (final e in found.entries)
        if (e.value.id != e.key) e.key: e.value.id,
    };
    final parked = <String, SavedLiveKey>{};
    for (final e in reused.entries) {
      if (moves.containsKey(e.key)) continue;
      final c = onLine[e.key]!;
      if (!found.containsKey(e.key) && e.value.clearlyNot(c)) {
        // Its channel is gone and another took the line: what was saved on
        // it waits under a parked id, so the line's channel gets none of it.
        moves[e.key] = '$prefix${SavedLiveKey.parkedId(e.value)}';
        parked[e.key] = e.value;
        continue;
      }
      // Found on its own line, or nothing says the line's channel is
      // another (no stream to tell): the same channel, renamed.
      record(e.key, SavedLiveKey.of(c));
    }
    final order = List.of(_storage.getFavoriteLiveOrder());
    var favoritesChanged = false, orderChanged = false;
    if (moves.isNotEmpty) {
      if (moves.keys.any(_favoriteIds.contains)) {
        final next = {...SavedLiveChannels.followSet(_favoriteIds, moves)};
        _favoriteIds
          ..clear()
          ..addAll(next);
        favoritesChanged = true;
      }
      final nextOrder = SavedLiveChannels.followList(order, moves);
      if (!identical(nextOrder, order)) {
        order
          ..clear()
          ..addAll(nextOrder);
        orderChanged = true;
      }
      _myGroups.renameIds(moves);
      // Two passes: a moved id may be another one's new id (lines shifted).
      for (final from in moves.keys) {
        if (keys.remove(from) != null) keysChanged = true;
        if (lineKeys.remove(from) != null) lineKeysChanged = true;
      }
      for (final e in moves.entries) {
        final k = parked[e.key] ?? SavedLiveKey.of(found[e.key]!);
        if (saved.contains(e.key)) {
          keys[e.value] = k;
          keysChanged = true;
        }
        if (lines.contains(e.key) && followed(e.value)) {
          lineKeys[e.value] = k;
          lineKeysChanged = true;
        }
      }
    }
    if (fresh) {
      // Unstarred, out of every group, no longer ordered / hidden / edited:
      // forget it (only here: an identity a sync brings before its ids
      // must wait for them).
      Set<String> after(Set<String> ids) =>
          {for (final id in ids) moves[id] ?? id};
      int prune(Map<String, SavedLiveKey> m, Set<String> keep) {
        final before = m.length;
        m.removeWhere((id, _) => id.startsWith(prefix) && !keep.contains(id));
        return before - m.length;
      }

      if (prune(keys, after(saved)) > 0) keysChanged = true;
      if (prune(lineKeys, after(lines)) > 0) lineKeysChanged = true;
    }
    final lost = [
      for (final e in missing.entries)
        if (!found.containsKey(e.key) &&
            !SavedLiveKey.isParkedId(e.key.substring(prefix.length)))
          e.value.name
    ];
    // Into the prefs cache at once (the session's followIds below applies
    // the editor layer again, which checks again; a second playlist's check
    // in the same pass reads the Favourites order this one wrote).
    if (keysChanged) {
      unawaited(
          _storage.setSavedLiveKeys(SavedLiveChannels.encode(keys), viewer));
    }
    if (lineKeysChanged) {
      unawaited(_storage.setSavedLineKeys(
          SavedLiveChannels.encode(lineKeys), viewer));
    }
    unawaited(_storage.setSavedLiveGen(viewer, pid, gen));
    var followedIds = (order: 0, hidden: 0, edits: 0);
    if (moves.isNotEmpty) {
      if (_storage.getActiveViewerId() == viewer) {
        if (favoritesChanged) unawaited(_storage.setFavorites(_favoriteIds));
        if (orderChanged) {
          unawaited(_storage.setFavoriteLiveOrder(order, viewerId: viewer));
        }
        unawaited(_storage.setMyGroups(_myGroups.toJson()));
      }
      followedIds = s.followIds(raw: {
        for (final e in moves.entries)
          e.key.substring(prefix.length): e.value.substring(prefix.length),
      }, ids: moves);
      for (final other in _sessions) {
        if (!identical(other, s)) other.followIds(ids: moves);
      }
      s.restampFavorites();
      notifyListeners();
    }
    // other = not in the live list and never keyed: starred movies / shows,
    // a channel lost before this build, or a line id waiting for a new list.
    if (everything.isNotEmpty) {
      final f = followedIds;
      debugPrint('SavedLive: playlist=$pid ${fresh ? 'new list' : 'same list'} '
          'saved=${saved.length} lines=${lines.length} here=${here.length} '
          'missing=${missing.length} reused=${reused.length} '
          'moved=${moves.length - parked.length} parked=${parked.length}'
          '${f.order + f.hidden + f.edits == 0 ? '' : ' followed=order ${f.order}/hidden ${f.hidden}/edits ${f.edits}'} '
          'other=${everything.length - here.length - missing.length}'
          '${lost.isEmpty ? '' : ' lost=${lost.take(5).join(' | ')}'}');
    }
  }

  /// [s]'s followed ids ([SavedLiveKey.isFollowedId]: line or parked) that
  /// saved state names besides Favourites and own groups: its channel
  /// order, hidden channels and editor layer ([PlaylistSession
  /// .lineIdsInUse]), backups in any playlist (read from storage for one
  /// whose state isn't loaded: starting up, or turned off), and the orders
  /// [UserGroups] keeps. Composite ids.
  Set<String> _savedLines(PlaylistSession s) {
    final prefix = '${s.profile.id}::';
    bool mine(String id) =>
        id.startsWith(prefix) &&
        SavedLiveKey.isFollowedId(id.substring(prefix.length));
    return {
      for (final raw in s.lineIdsInUse()) '$prefix$raw',
      for (final other in _sessions)
        for (final list in (other.viewerStateLoaded
                ? other.edits
                : PlaylistEdits.decode(
                    _storage.getPlaylistEditsJson(other.profile.id)))
            .fallbacks
            .values)
          for (final id in list)
            if (mine(id)) id,
      for (final list in [
        ..._myGroups.order.values,
        ..._myGroups.porder.values
      ])
        for (final id in list)
          if (mine(id)) id,
    };
  }

  /// A save on the list on screen (an order, a hide, an editor change, a
  /// backup naming another playlist's channel): the line ids it touched
  /// take the identity of the channel on their line now, the one the
  /// viewer saw when saving, even over an identity kept before. Nothing
  /// else takes a new identity here (a synced id's comes with it).
  void _recordTouched(Iterable<String> ids) {
    if (_favoritesViewer != _storage.getActiveViewerId()) return;
    final byPlaylist = <String, Set<String>>{};
    for (final id in ids) {
      final at = id.indexOf('::');
      if (at < 0 || !SavedLiveKey.isLineId(id.substring(at + 2))) continue;
      (byPlaylist[id.substring(0, at)] ??= {}).add(id);
    }
    if (byPlaylist.isEmpty) return;
    final viewer = _favoritesViewer;
    final lineKeys =
        SavedLiveChannels.decode(_storage.getSavedLineKeys(viewer));
    var changed = false;
    for (final e in byPlaylist.entries) {
      final s = _sessionFor(e.key);
      if (s == null) continue;
      for (final c in s.allLiveChannels) {
        if (!e.value.contains(c.id)) continue;
        final k = SavedLiveKey.of(c);
        if (lineKeys[c.id] == k) continue;
        lineKeys[c.id] = k;
        changed = true;
      }
    }
    if (changed) {
      unawaited(_storage.setSavedLineKeys(
          SavedLiveChannels.encode(lineKeys), viewer));
    }
  }

  /// Records [channels]' identities as they are saved (starred, put in a
  /// group), so a new id at the next list load already finds them. A line
  /// id's goes into its own key too ([_checkSavedLive] decides with it).
  void _rememberSavedLive(Iterable<Channel> channels) {
    final viewer = _favoritesViewer;
    final keys = SavedLiveChannels.decode(_storage.getSavedLiveKeys(viewer));
    final lineKeys =
        SavedLiveChannels.decode(_storage.getSavedLineKeys(viewer));
    var changed = false, lineChanged = false;
    for (final c in channels) {
      if (!c.isLive || _sessionFor(c.playlistId) == null) continue;
      final k = SavedLiveKey.of(c);
      if (keys[c.id] != k) {
        keys[c.id] = k;
        changed = true;
      }
      if (SavedLiveKey.isLineId(c.rawId) && lineKeys[c.id] != k) {
        lineKeys[c.id] = k;
        lineChanged = true;
      }
    }
    if (changed) {
      unawaited(
          _storage.setSavedLiveKeys(SavedLiveChannels.encode(keys), viewer));
    }
    if (lineChanged) {
      unawaited(_storage.setSavedLineKeys(
          SavedLiveChannels.encode(lineKeys), viewer));
    }
  }

  /// A channel's group when the viewer put it somewhere else: an own group,
  /// or the provider group the editor moved it into (that group's title in
  /// its own playlist; a title no group has when it went to another
  /// playlist, which lists it through [_withPlaced]). Null = where the
  /// provider has it. A destination playlist that is gone or off sends
  /// the channel home.
  ///
  /// On a kid (restricted) profile nothing leaves a group its allowlist
  /// hides: moving a channel can't show it.
  /// [playlistId]'s channels moved to another group (own groups, the
  /// editor's Move to group), Channel.id -> the title [_myGroupOf] gives:
  /// for the isolate that ranks copies ([PlaylistSession.movedGroupsOf]).
  Map<String, String> _movedGroupsOf(String playlistId) {
    final prefix = '$playlistId::';
    return {
      for (final e in _myGroups.moves.entries)
        if (e.key.startsWith(prefix)) e.key: e.value,
      for (final e in _myGroups.pmoves.entries)
        if (e.key.startsWith(prefix) && !_myGroups.moves.containsKey(e.key))
          if (GroupRef.decode(e.value) case final to?)
            e.key: to.playlistId == playlistId
                ? to.title
                : '\u0000${to.playlistId}\u0000${to.title}',
    };
  }

  String? _myGroupOf(Channel c) {
    final own = _myGroups.groupOf(c.id);
    final to = own == null && _myGroups.pmoves.isNotEmpty
        ? _myGroups.providerMoveOf(c.id)
        : null;
    if (own == null && to == null) return null;
    if (_activeViewerRestricted && _nativeHidden(c)) return null;
    // Its group is locked with the PIN: it stays there, out of sight.
    if (_sessionFor(c.playlistId)?.isChannelNativeLockedNow(c) ?? false) {
      return null;
    }
    if (own != null) return own;
    if (!isPlaylistEnabled(to!.playlistId!)) return null;
    return to.playlistId == c.playlistId
        ? to.title
        : '\u0000${to.playlistId}\u0000${to.title}';
  }

  /// Whether the group the provider has [c] in is hidden for the viewer
  /// (a kid profile's allowlist may name it by either title).
  bool _nativeHidden(Channel c) {
    final s = _sessionFor(c.playlistId);
    if (s == null) return true;
    return s.hiddenGroups.contains(c.group) ||
        s.hiddenGroups.contains(s.edits.groupTitle(c.group));
  }

  /// Whether a placed channel may be listed: not hidden on the TV, and on
  /// a kid profile only from a group it is allowed to see.
  bool _placedVisible(Channel c) {
    final s = _sessionFor(c.playlistId);
    if (s == null || s.isLiveHidden(c.rawId)) return false;
    if (s.isChannelNativeLockedNow(c)) return false;
    return !_activeViewerRestricted || !_nativeHidden(c);
  }

  /// Whether destination [r] shows its channels: an own group that exists
  /// or a provider group of an enabled playlist that isn't hidden.
  bool _groupShown(GroupRef r) {
    if (r.isOwn) return _myGroups.contains(r.title);
    final s = _sessionFor(r.playlistId!);
    return s != null && _shown(s) && !s.hiddenGroups.contains(r.title);
  }

  // --- Move / Copy into a group (playlist editor) -----------------------

  Map<String, Channel>? _placedCache;

  /// The live channels with a provider move or a copy, by [Channel.id]:
  /// one pass over their playlists, cleared on every [notifyListeners].
  Map<String, Channel> _placedChannels() => _placedCache ??= () {
        final want = <String, Set<String>>{};
        for (final id in _myGroups.placedIds) {
          final at = id.indexOf('::');
          if (at <= 0) continue;
          (want[id.substring(0, at)] ??= {}).add(id.substring(at + 2));
        }
        final out = <String, Channel>{};
        for (final e in want.entries) {
          final s = _sessionFor(e.key);
          if (s == null || !_shown(s)) continue;
          for (final c in s.allLiveChannels) {
            if (e.value.contains(c.rawId)) out[c.id] = c;
          }
        }
        return out;
      }();

  /// [base] (a group's own channels) plus what the editor moved or copied
  /// into [ref], not listed twice and without hidden channels; a provider
  /// group in the order the user gave it here ([UserGroups.porder]).
  List<Channel> _withPlaced(List<Channel> base, GroupRef ref) =>
      PerfDiagnostics.timedPart('withPlaced', () => _withPlacedNow(base, ref));

  List<Channel> _withPlacedNow(List<Channel> base, GroupRef ref) {
    if (!_myGroups.hasPlacements && _myGroups.porder.isEmpty) return base;
    final ids = _myGroups.idsInto(ref);
    var all = base;
    if (ids.isNotEmpty) {
      final placed = _placedChannels();
      final seen = {for (final c in base) c.id};
      final extra = [
        for (final id in ids)
          if (placed[id] case final c?)
            if (seen.add(id) && _placedVisible(c)) c
      ];
      if (extra.isNotEmpty) all = [...base, ...extra];
    }
    return ref.isOwn ? all : _myGroups.orderedIn(ref, all);
  }

  /// [list] (session [s]'s flat live list: Search, Multiview, Catch-up)
  /// after the editor's Move / Copy: a channel moved into another
  /// playlist's hidden group leaves it, one copied out of a hidden group
  /// into a shown one joins it (not on a kid profile).
  List<Channel> _flatPlaced(PlaylistSession s, List<Channel> list) {
    if (!_myGroups.hasPlacements) return list;
    Set<String>? drop;
    final add = <Channel>[];
    for (final c in _placedChannels().values) {
      if (c.playlistId != s.profile.id || s.isLiveHidden(c.rawId)) continue;
      final shownCopy = _myGroups.copiesOf(c.id).any(_groupShown);
      if (s.hiddenGroups.contains(s.liveGroupOf(c))) {
        if (shownCopy && !_activeViewerRestricted) add.add(c);
        continue;
      }
      // Moved into another playlist ([_myGroupOf]'s NUL title, no group of
      // this one), so the session can't tell that group is hidden.
      final to = _myGroups.providerMoveOf(c.id);
      if (to != null &&
          s.liveGroupOf(c).startsWith('\u0000') &&
          !_groupShown(to) &&
          !shownCopy) {
        (drop ??= {}).add(c.id);
      }
    }
    if (drop == null && add.isEmpty) return list;
    return [
      for (final c in list)
        if (drop == null || !drop.contains(c.id)) c,
      ...add,
    ];
  }

  /// Where the provider has [c] (under the title the TV shows).
  GroupRef _nativeRef(Channel c) => GroupRef.provider(c.playlistId,
      _sessionFor(c.playlistId)?.edits.groupTitle(c.group) ?? c.group);

  /// Put [channels] into [dest] — an own group (it must exist) or a
  /// provider group of an enabled playlist. [copy] false = move (they
  /// leave their group and show only in [dest]; moving one back to its
  /// provider group puts it back), true = copy (they stay where they are
  /// and [dest] shows them too). `skipped` = already there.
  Future<({int changed, int skipped})> placeChannels(
      Iterable<Channel> channels, GroupRef dest,
      {required bool copy}) async {
    if (dest.isOwn
        ? !_myGroups.contains(dest.title)
        : !isPlaylistEnabled(dest.playlistId!)) {
      throw StateError('That group is not available.');
    }
    var changed = 0, skipped = 0;
    for (final c in channels) {
      _placeOne(c, dest, copy: copy) ? changed++ : skipped++;
    }
    _rememberSavedLive(channels);
    if (changed > 0) await _saveMyGroups();
    return (changed: changed, skipped: skipped);
  }

  bool _placeOne(Channel c, GroupRef dest, {required bool copy}) {
    final native = _nativeRef(c);
    final ownMove = _myGroups.groupOf(c.id);
    // Where it lives now, copies aside.
    final home = ownMove != null
        ? GroupRef.own(ownMove)
        : _myGroups.providerMoveOf(c.id) ?? native;
    if (copy) {
      if (home == dest || _myGroups.copiesOf(c.id).contains(dest)) {
        return false;
      }
      _myGroups.addCopy(c.id, dest);
      return true;
    }
    if (home == dest) return false;
    if (dest == native) {
      _myGroups.move(c.id, null); // back where the provider has it
      _myGroups.removeCopy(c.id, dest);
    } else if (dest.isOwn) {
      _myGroups.move(c.id, dest.title);
    } else {
      _myGroups.moveToProvider(c.id, dest);
    }
    return true;
  }

  /// Back in their own groups, copies removed. Returns how many changed.
  Future<int> unplaceChannels(Iterable<Channel> channels) async {
    var n = 0;
    for (final c in channels) {
      if (_myGroups.groupOf(c.id) == null &&
          !_myGroups.pmoves.containsKey(c.id) &&
          !_myGroups.copies.containsKey(c.id)) {
        continue;
      }
      _myGroups.clearPlacement(c.id);
      n++;
    }
    if (n > 0) await _saveMyGroups();
    return n;
  }

  /// A destination's name for the editor's tags: its title, with the
  /// playlist in front when it is not [fromPlaylistId]'s, "(my group)" for
  /// an own group.
  String placementLabel(GroupRef r, {String? fromPlaylistId}) => r.isOwn
      ? '${r.title} (my group)'
      : r.playlistId == fromPlaylistId
          ? r.title
          : '${playlistNameFor(r.playlistId!)} › ${r.title}';

  /// Where [c] was moved to and the groups that also show it, as names;
  /// null when it is where the provider has it.
  ({String? moved, List<String> copies})? placementOf(Channel c) {
    final ownMove = _myGroups.groupOf(c.id);
    final to = ownMove != null
        ? GroupRef.own(ownMove)
        : _myGroups.providerMoveOf(c.id);
    final copies = _myGroups.copiesOf(c.id);
    if (to == null && copies.isEmpty) return null;
    return (
      moved:
          to == null ? null : placementLabel(to, fromPlaylistId: c.playlistId),
      copies: [
        for (final r in copies) placementLabel(r, fromPlaylistId: c.playlistId)
      ],
    );
  }

  /// Whether group [title] (own or a provider's; the TV picks groups by
  /// title) shows [c] as a copy: the TV's Move Up / Down and "Remove from"
  /// there.
  bool isCopyIn(Channel c, String title) =>
      _myGroups.copiesOf(c.id).any((r) => r.title == title);

  /// Takes [c]'s copy out of group [title].
  Future<void> removeCopyFrom(Channel c, String title) {
    for (final r in _myGroups.copiesOf(c.id)) {
      if (r.title == title) _myGroups.removeCopy(c.id, r);
    }
    return _saveMyGroups();
  }

  Future<void> _saveMyGroups() async {
    await _storage.setMyGroups(_myGroups.toJson());
    notifyListeners();
  }

  // --- Group counts (Settings > Interface > Tabs > Show group counts) ----

  static String _countKey(String? playlistId, String title) =>
      '${playlistId ?? ''}\u0000$title';

  /// Live channels per group as listed, one pass over every enabled
  /// playlist; cleared on every [notifyListeners].
  Map<String, int>? _liveCounts;

  /// Channels the TV tab lists in [playlistId]'s group [title] (hidden
  /// channels left out); null [playlistId] = the viewer's own group.
  int liveGroupCount(String? playlistId, String title) {
    final counts = _liveCounts ??= () {
      final sw = Stopwatch()..start();
      final out = <String, int>{};
      for (final s in _enabledSessionsSortedFor('tv')) {
        for (final c in _flatPlaced(s, s.visibleChannels(category: 'tv'))) {
          final own = _myGroups.groupOf(c.id);
          final to = own == null ? _myGroups.providerMoveOf(c.id) : null;
          final key = own != null
              ? _countKey(null, own)
              : to != null
                  ? _countKey(to.playlistId, to.title)
                  // The group's shown title: groups renamed or merged in
                  // the playlist editor showed 0 (Discord, 2026-11-19).
                  : _countKey(s.profile.id, s.edits.groupTitle(c.group));
          out[key] = (out[key] ?? 0) + 1;
          if (_myGroups.copies.isNotEmpty) {
            for (final r in _myGroups.copiesOf(c.id)) {
              final k = _countKey(r.playlistId, r.title);
              out[k] = (out[k] ?? 0) + 1;
            }
          }
        }
      }
      PerfDiagnostics.part('counts', sw.elapsedMicroseconds);
      return out;
    }();
    return counts[_countKey(playlistId, title)] ?? 0;
  }

  /// The TV guide's groups column: [liveGroupCount], but while the catalog
  /// keeps changing (Movies / TV Shows warming up after launch notify every
  /// few hundred ms, and each notify drops the counts) it shows the last
  /// counts and recounts once things have been quiet for [_countsQuiet].
  /// Recounting ~53k channels took 330-470 ms on the Homatics, on every
  /// rebuild of the TV home (owner, 2026-11-18: "groups and channels all
  /// three feel slow"). [liveCountsShown] bumps when fresh counts land.
  int liveGroupCountShown(String? playlistId, String title) {
    final fresh = _liveCounts;
    if (fresh != null) {
      _shownLiveCounts = fresh;
      return fresh[_countKey(playlistId, title)] ?? 0;
    }
    final shown = _shownLiveCounts;
    if (shown == null) {
      final n = liveGroupCount(playlistId, title);
      _shownSignature = _liveCountsSignature();
      return n;
    }
    // Most notifies are the Movies / TV Shows warm-up: the live channels,
    // hidden sets, edits and own groups are the same, so are the counts.
    final signature = _liveCountsSignature();
    if (signature != _shownSignature) {
      _shownCountsTimer?.cancel();
      _shownCountsTimer = Timer(_countsQuiet, () {
        liveGroupCount(null, '');
        _shownLiveCounts = _liveCounts ?? _shownLiveCounts;
        _shownSignature = _liveCountsSignature();
        liveCountsShown.value++;
      });
    }
    return shown[_countKey(playlistId, title)] ?? 0;
  }

  /// What [liveGroupCount] depends on, cheap to compare: each enabled
  /// playlist's live list, hidden groups / channels, edits and merge hiding,
  /// the viewer's own groups and who is watching.
  int _liveCountsSignature() {
    if (_signatureAt == _notifyCount) return _signatureCached;
    _signatureAt = _notifyCount;
    return _signatureCached =
        PerfDiagnostics.timedPart('signature', _computeLiveCountsSignature);
  }

  int _signatureAt = -1;
  int _signatureCached = 0;

  /// What the TV tab's live view shows from this manager, cheap to compare:
  /// [_liveCountsSignature] (channels, hidden, edits, merges, own groups,
  /// viewer) plus groups and their order, playlists (name, on/off, order),
  /// favourites and the error. A notify that leaves it unchanged (the
  /// Movies / TV Shows warm-up after launch: every few hundred ms, for
  /// minutes on big playlists) needn't rebuild the TV screen: those cost
  /// 300-850 ms each on the Homatics (owner, 2026-11-18: "groups and
  /// channels all three feel slow"). Once per notify.
  int liveViewSignature() {
    if (_viewSignatureAt == _notifyCount) return _viewSignatureCached;
    _viewSignatureAt = _notifyCount;
    final parts = <String, int>{
      'viewer': _storage.getActiveViewerId().hashCode,
      'myGroups': _myGroups.toJson().hashCode,
      'liveLists': Object.hashAll([
        for (final s in _enabledSessionsSortedFor('tv')) ...[
          s.profile.id,
          s.lastLoaded,
          identityHashCode(s.liveChannels),
          s.liveChannels.length,
        ],
      ]),
      'hidden': Object.hashAll([
        for (final s in _enabledSessionsSortedFor('tv')) ...[
          Object.hashAllUnordered(s.hiddenGroups),
          Object.hashAllUnordered(s.hiddenChannels),
        ],
      ]),
      // Group locks (the groups column draws a closed or open lock).
      'locks': Object.hashAll([
        for (final s in _enabledSessionsSortedFor('tv')) ...[
          Object.hashAllUnordered(s.groupLocks),
          Object.hashAllUnordered(s.lockedNow),
        ],
      ]),
      'edits': Object.hashAll([
        for (final s in _enabledSessionsSortedFor('tv')) ...[
          identityHashCode(s.edits),
          // Only when the answer changed (a hide re-ranks copies).
          s.editHiddenVersion,
        ],
      ]),
      'mergeHidden': Object.hashAll([
        for (final s in _enabledSessionsSortedFor('tv'))
          Object.hashAllUnordered(s.mergeHidden),
      ]),
      'favourites': _favoritesVersion,
      // Starred groups put their channels in Favourites: a star changed
      // anywhere (the TV, the editor's Favourites tab, a group rename
      // carrying it) redraws the list.
      'favouriteGroups': Object.hashAll([
        for (final s in _enabledSessionsSortedFor('tv'))
          Object.hashAllUnordered(s.favoritedGroups),
      ]),
      // Move Up / Down on a channel: each step must redraw the list at once
      // (owner, 2026-11-23: the moved channel only showed in its new place
      // after OK). A group's order and the Favourites order + sort.
      'channelOrder': Object.hashAll([
        for (final s in _enabledSessionsSortedFor('tv')) s.channelOrderVersion,
      ]),
      // Mix playlists in groups: the switch and the order across playlists.
      'mixGroups': Object.hash(
        _storage.getMixGroupPlaylists(),
        Object.hashAll(_storage.getMixedGroupOrder()),
      ),
      'favouriteOrder': Object.hash(
        Object.hashAll(_storage.getFavoriteLiveOrder()),
        _storage.getFavoriteLiveSort(),
      ),
      'guideLinks': Object.hashAll([
        for (final s in _enabledSessionsSortedFor('tv')) s.guideLinksVersion,
      ]),
      // Hold OK > Colour…: the groups column shows it at once.
      'groupColors': Object.hashAll([
        identityHashCode(_myGroupColors),
        for (final s in _enabledSessionsSortedFor('tv'))
          identityHashCode(s.groupColors),
      ]),
      'init': _initializing.hashCode,
      'error': error.hashCode,
      'merge': _storage.getMergePlaylists().hashCode,
      'playlists': Object.hashAll([
        for (final s in _sessions) ...[
          s.profile.id,
          s.profile.name,
          _shown(s),
          s.profile.sortOrderFor('tv'),
        ],
      ]),
      'groups': Object.hashAll([
        for (final s in _sessions) ...[
          identityHashCode(s.liveCategories),
          s.liveCategories.length,
          Object.hashAll(s.groupOrder['tv'] ?? const <String>[]),
          Object.hashAllUnordered(s.mergeHiddenGroups),
        ],
      ]),
    };
    // Which part moved, for Send log (a TV rebuild costs 100s of ms on a
    // weak box; this says what caused one).
    final last = _viewSignatureParts;
    if (last != null) {
      final changed = [
        for (final e in parts.entries)
          if (last[e.key] != e.value) e.key,
      ];
      if (changed.isNotEmpty) debugPrint('LiveView: changed $changed');
    }
    _viewSignatureParts = parts;
    return _viewSignatureCached = Object.hashAll(parts.values);
  }

  Map<String, int>? _viewSignatureParts;

  int _viewSignatureAt = -1;
  int _viewSignatureCached = 0;

  int _computeLiveCountsSignature() => Object.hashAll([
        _storage.getActiveViewerId(),
        _myGroups.toJson(),
        for (final s in _enabledSessionsSortedFor('tv')) ...[
          s.profile.id,
          s.lastLoaded,
          identityHashCode(s.liveChannels),
          s.liveChannels.length,
          Object.hashAllUnordered(s.hiddenGroups),
          Object.hashAllUnordered(s.hiddenChannels),
          identityHashCode(s.edits),
          Object.hashAllUnordered(s.mergeHidden),
        ],
      ]);

  int? _shownSignature;
  Map<String, int>? _shownLiveCounts;
  Timer? _shownCountsTimer;
  static const _countsQuiet = Duration(milliseconds: 1500);
  final liveCountsShown = ValueNotifier<int>(0);

  Map<String, int> _vodCounts = const {};
  Map<String, int> _seriesCounts = const {};
  int _catalogCountsGen = -1;
  bool _catalogCountsLoading = false;
  DateTime _catalogCountsAt = DateTime.fromMillisecondsSinceEpoch(0);

  /// Movies ([category] `vod`) or shows (`series`) in [playlistId]'s
  /// category [title]: the catalog's real total (rows stop at 300), else
  /// the loaded items (M3U). Null while the first count is loading.
  int? browseGroupCount(String category, String playlistId, String title) {
    _refreshCatalogCounts();
    final saved = (category == 'vod'
        ? _vodCounts
        : _seriesCounts)[_countKey(playlistId, title)];
    if (saved != null && saved > 0) return saved;
    if (_catalogCountsGen < 0) return null;
    final loaded = category == 'vod'
        ? visibleChannels(
                playlistId: playlistId, groupTitle: title, category: 'vod')
            .length
        : visibleSeries(playlistId: playlistId, categoryName: title).length;
    return loaded > 0 ? loaded : null;
  }

  /// Re-reads the catalog's counts after writes, at most every 3 s (a sync
  /// writes category after category).
  void _refreshCatalogCounts() {
    final gen = _catalogDb.writeGeneration;
    if (_catalogCountsLoading || gen == _catalogCountsGen) return;
    final wait = const Duration(seconds: 3) -
        DateTime.now().difference(_catalogCountsAt);
    _catalogCountsLoading = true;
    Future.delayed(wait.isNegative ? Duration.zero : wait, () async {
      final gen = _catalogDb.writeGeneration;
      try {
        _vodCounts = await _catalogDb.categoryCounts('vod_channels');
        _seriesCounts = await _catalogDb.categoryCounts('series_items');
      } catch (e) {
        debugPrint('PlaylistManager: group counts failed: $e');
      }
      _catalogCountsGen = gen;
      _catalogCountsAt = DateTime.now();
      _catalogCountsLoading = false;
      notifyListeners();
    });
  }

  // --- Own Movies / TV Shows groups (`UserVodGroups`, owner 2026-12-18) ---
  //
  // An AI sorts titles into "Netflix", "Disney+"... groups (the my_groups
  // tool, the streaming-service sort). A title is copied in: it stays in
  // its category. Shown on the Movies / TV Shows tabs only, which rebuild on
  // every change (never part of [liveViewSignature]).

  UserVodGroups _myVodGroups = UserVodGroups();

  /// The saved text, read off the UI isolate on first use
  /// ([ensureVodGroupsRead]): a sorted 279k-film catalog is ~1 MB of it.
  String? _vodGroupsRaw;
  Future<void>? _vodGroupsReading;
  bool _vodGroupsRead = true;
  int _vodGroupsGen = 0;
  Future<void> _vodGroupsSave = Future.value();

  /// Bumped on every change of the viewer's own Movies / TV Shows groups.
  int get vodGroupsVersion => _vodGroupsGen;

  /// The CatalogDatabase the catalog's titles come from (the streaming-
  /// service sort reads it a page at a time).
  CatalogDatabase get catalogDatabase => _catalogDb;

  void _loadVodGroups() {
    _myVodGroups = UserVodGroups();
    final raw = _storage.getMyVodGroups();
    _vodGroupsRaw = raw;
    _vodGroupsRead = raw == null || raw.isEmpty;
    _vodGroupsReading = null;
    _vodGroupsGen++;
    _vodRows.clear();
    _vodRowsKey.clear();
  }

  /// Reads the saved groups once (a big one off the UI isolate).
  Future<void> ensureVodGroupsRead() {
    if (_vodGroupsRead) return Future.value();
    return _vodGroupsReading ??= () async {
      final gen = _vodGroupsGen;
      final read = await UserVodGroups.decodeAsync(_vodGroupsRaw);
      if (gen != _vodGroupsGen) return; // another profile meanwhile
      _myVodGroups = read;
      _vodGroupsRaw = null;
      _vodGroupsRead = true;
      _vodGroupsGen++;
      notifyListeners();
    }();
  }

  /// The viewer's own groups of [kind] ('vod' / 'series'), in order.
  List<VodGroup> vodGroupsOf(String kind) => _myVodGroups.of(kind).groups;

  List<String> vodGroupTitles(String kind) =>
      [for (final g in _myVodGroups.of(kind).groups) g.title];

  VodGroup? vodGroupNamed(String kind, String title) =>
      _myVodGroups.of(kind).named(title);

  /// Whether the own groups hide provider category [category] of
  /// [playlistId] on [kind]'s tab (Hide the provider's categories).
  bool vodCategoryHiddenByGroups(
          String kind, String playlistId, String category) =>
      _myVodGroups.of(kind).hidesCategory(playlistId, category);

  /// Whether Hide the provider's categories is on for [kind].
  bool vodCategoriesHidden(String kind) =>
      _myVodGroups.of(kind).hidden != null;

  Future<T> _editVodGroups<T>(T Function(UserVodGroups g) edit) async {
    await ensureVodGroupsRead();
    final out = edit(_myVodGroups);
    _vodGroupsGen++;
    _vodRowsKey.clear();
    notifyListeners();
    await _saveVodGroups();
    return out;
  }

  /// One save after another (the latest groups each time), off the UI
  /// isolate when they are big.
  Future<void> _saveVodGroups() {
    final viewer = _storage.getActiveViewerId();
    return _vodGroupsSave =
        _vodGroupsSave.catchError((Object _) {}).then((_) async {
      if (viewer != _storage.getActiveViewerId()) return;
      final json = await _myVodGroups.encodeAsync();
      await _storage.setMyVodGroups(json, viewerId: viewer);
    });
  }

  /// [edit] on profile [viewerId]'s groups (the streaming-service sort fills
  /// the groups of the profile that started it, whoever watches now).
  Future<void> editVodGroupsOf(
      String viewerId, void Function(UserVodGroups g) edit) async {
    if (viewerId == _storage.getActiveViewerId()) {
      await _editVodGroups(edit);
      return;
    }
    final groups = await UserVodGroups.decodeAsync(
        _storage.getMyVodGroups(viewerId: viewerId));
    edit(groups);
    await _storage.setMyVodGroups(await groups.encodeAsync(),
        viewerId: viewerId);
  }

  Future<String> createVodGroup(String kind, String name) =>
      _editVodGroups((g) => g.of(kind).create(name).title);

  /// [ids] into own group [title] (made if new); the group's title and how
  /// many were new there. A kind's groups hold [UserVodGroups.maxEntries]
  /// titles at most together.
  Future<({String title, int added, int full})> addToVodGroup(
          String kind, String title, List<String> ids) =>
      _editVodGroups((g) {
        final list = g.of(kind);
        final group = list.named(title) ?? list.create(title);
        final room = math.max(0, UserVodGroups.maxEntries - list.total);
        final take = ids.length <= room ? ids : ids.sublist(0, room);
        return (
          title: group.title,
          added: group.addAll(kind, take),
          full: ids.length - take.length,
        );
      });

  Future<int> removeFromVodGroup(String kind, String title, List<String> ids) =>
      _editVodGroups((g) => g.of(kind).named(title)?.removeAll(kind, ids) ?? 0);

  /// Null when [to] is another group's name.
  Future<String?> renameVodGroup(String kind, String from, String to) =>
      _editVodGroups((g) => g.of(kind).rename(from, to));

  Future<bool> deleteVodGroup(String kind, String title) =>
      _editVodGroups((g) => g.of(kind).delete(title));

  Future<int?> moveVodGroup(String kind, String title, int delta) =>
      _editVodGroups((g) => g.of(kind).move(title, delta));

  Future<void> orderVodGroup(String kind, String title, List<String> ids) =>
      _editVodGroups((g) => g.of(kind).named(title)?.setOrder(kind, ids));

  /// Hide the provider's categories: true = every category of [kind]'s
  /// tab, a set of [VodGroupList.categoryRef]s = those, null = shown again.
  Future<void> setVodCategoriesHidden(String kind, Object? hidden) =>
      _editVodGroups((g) => g.of(kind).hidden = hidden);

  /// Whether the viewer sees titles of [category] of [playlistId] ([kind]
  /// 'vod' / 'series'): its playlist shown, the category not hidden nor
  /// locked, a kids profile's allowlist, never an adult one for kids. The
  /// own groups' Hide the provider's categories doesn't count.
  bool catalogCategoryVisible(
      String kind, String playlistId, String category) {
    final s = _sessionFor(playlistId);
    if (s == null || !_shown(s)) return false;
    if (_activeViewerRestricted && isAdultGroupName(category)) return false;
    return _isFavoriteGroupVisible(
        playlistId, category, kind == 'series' ? 'series' : 'vod');
  }

  /// The categories of [kind] the viewer sees, in the tab's order, from the
  /// catalog database ([catalogOnly]: an M3U kept in memory has no TMDB ids).
  List<M3uGroup> visibleCatalogCategories(String kind,
          {bool catalogOnly = true}) =>
      (kind == 'series' ? seriesGroups : vodGroups)
          .where((g) =>
              !g.isHidden &&
              (!catalogOnly ||
                  (_sessionFor(g.playlistId)?.catalogInDb ?? false)) &&
              catalogCategoryVisible(kind, g.playlistId, g.title))
          .toList();

  /// Every own group's first titles, by `kind` NUL `title`: what the rows
  /// show ([vodGroupItems]), read on demand ([ensureVodGroupRows]).
  final Map<String, List<Object>> _vodRows = {};
  final Map<String, String> _vodRowsKey = {};
  final Map<String, Future<void>> _vodRowsLoading = {};

  /// When a load that found no title may be tried again, by kind.
  final Map<String, DateTime> _vodRowsRetryAt = {};

  /// Titles a group's row shows.
  static const vodGroupRowItems = 60;

  /// Own group [title]'s first titles the viewer can see ([Channel]s for
  /// 'vod', [XtreamSeries] for 'series'); a title gone from its provider is
  /// left out (it stays in the group).
  List<Object> vodGroupItems(String kind, String title) {
    final out = <Object>[];
    // A group's titles share a few categories: each checked once (a kids
    // profile's allowlist is read from storage).
    final checked = <String, bool>{};
    bool shown(String playlistId, String category) =>
        checked.putIfAbsent('$playlistId\u0000$category',
            () => catalogCategoryVisible(kind, playlistId, category));
    for (final o in _vodRows['$kind\u0000$title'] ?? const <Object>[]) {
      final visible = switch (o) {
        Channel c => shown(c.playlistId, c.group),
        XtreamSeries s =>
          !GoneSeries.has(s.id) && shown(s.playlistId, s.categoryId),
        _ => false,
      };
      if (visible) out.add(o);
      if (out.length >= vodGroupRowItems) break;
    }
    return out;
  }

  /// Loads the rows' titles of [kind]'s own groups (each group's first
  /// titles, 120 at a time, 960 looked at most); notifies once when done.
  Future<void> ensureVodGroupRows(String kind) async {
    await ensureVodGroupsRead();
    final key = '${_storage.getActiveViewerId()}|$_vodGroupsGen|'
        '${_enabledSessionsSorted.map((s) => s.profile.id).join(',')}';
    if (_vodRowsKey[kind] == key) return;
    final retryAt = _vodRowsRetryAt[kind];
    if (retryAt != null && DateTime.now().isBefore(retryAt)) return;
    final running = _vodRowsLoading[kind];
    if (running != null) return running;
    final groups = List.of(_myVodGroups.of(kind).groups);
    if (groups.isEmpty &&
        !_vodRows.keys.any((k) => k.startsWith('$kind\u0000'))) {
      _vodRowsKey[kind] = key; // nothing to show, nothing to tell
      return;
    }
    final load = () async {
      final rows = <String, List<Object>>{};
      for (final g in groups) {
        final found = <Object>[];
        final ids = g.ids(kind).take(960).toList();
        for (var at = 0;
            at < ids.length && found.length < vodGroupRowItems * 2;
            at += 120) {
          found.addAll(await resolveCatalogTitles(
              kind, ids.sublist(at, math.min(at + 120, ids.length))));
        }
        rows['$kind\u0000${g.title}'] = found;
      }
      _vodRows.removeWhere((k, _) => k.startsWith('$kind\u0000'));
      _vodRows.addAll(rows);
      // Every group with titles came back empty (its playlists' catalogs
      // not there yet, a read refused): not kept, so the next look tries
      // again (at most every 30 s) instead of showing no groups until the
      // groups change.
      final allEmpty = groups.any((g) => g.count > 0) &&
          rows.values.every((r) => r.isEmpty);
      if (allEmpty) {
        _vodRowsRetryAt[kind] = DateTime.now().add(const Duration(seconds: 30));
        debugPrint('Own groups: ${groups.length} $kind group(s), no title '
            'found in the catalog yet');
      } else {
        _vodRowsKey[kind] = key;
      }
      notifyListeners();
    }();
    _vodRowsLoading[kind] = load;
    try {
      await load;
    } catch (e) {
      debugPrint('Own groups: rows not loaded ($e)');
    } finally {
      _vodRowsLoading.remove(kind);
    }
  }

  /// The titles of [ids] ([kind] 'vod' / 'series') in [ids]' order: from
  /// the catalog database, or an M3U kept in memory; an id gone is left
  /// out.
  Future<List<Object>> resolveCatalogTitles(
      String kind, List<String> ids) async {
    if (ids.isEmpty) return const [];
    final byId = <String, Object>{};
    final inDb = <String>[];
    Map<String, Channel>? memory;
    for (final id in ids) {
      final at = id.indexOf('::');
      final s = at > 0 ? _sessionFor(id.substring(0, at)) : null;
      if (s == null) continue;
      if (s.catalogInDb) {
        inDb.add(id);
      } else if (kind == 'vod') {
        memory ??= {
          for (final x in _sessions.where((x) => !x.catalogInDb))
            for (final c in x.m3uEntriesOf('vod')) c.id: c
        };
        if (memory[id] case final c?) byId[id] = c;
      }
    }
    for (var at = 0; at < inDb.length; at += 400) {
      final chunk = inDb.sublist(at, math.min(at + 400, inDb.length));
      if (kind == 'series') {
        for (final s in await _catalogDb.getSeriesByIds(chunk)) {
          byId[s.id] = s;
        }
      } else {
        for (final c in await _catalogDb.getVodByIds(chunk)) {
          byId[c.id] = c;
        }
      }
    }
    return [
      for (final id in ids)
        if (byId[id] case final o?) o
    ];
  }

  /// Every id of own group [title] (its Expand catalog), in the row's order.
  List<String> vodGroupIds(String kind, String title) =>
      _myVodGroups.of(kind).named(title)?.ids(kind).toList() ?? const [];

  /// The viewer's own live groups, in display order (top of the TV tab's
  /// groups column, under Favourites / History).
  List<String> get userGroups => _myGroups.groups;

  bool isUserGroup(String title) => _myGroups.contains(title);

  /// A live channel's group as shown: the viewer's own group it was moved
  /// into, else the provider's.
  String liveGroupOf(Channel channel) {
    final own = _myGroups.groupOf(channel.id);
    if (own != null) return own;
    final to = _myGroups.providerMoveOf(channel.id);
    if (to != null && isPlaylistEnabled(to.playlistId!)) return to.title;
    // Under the title the TV lists it by: in a group renamed or merged in
    // the playlist editor the TV never offered Move Up / Down, and the
    // playing channel's group wasn't found (Discord, 2026-11-19).
    return _sessionFor(channel.playlistId)?.edits.groupTitle(channel.group) ??
        channel.group;
  }

  /// Into the viewer's own group [title] (created if new), or back to its
  /// provider group when [title] is null (Remove from group).
  Future<void> moveChannelToGroup(Channel channel, String? title) {
    _myGroups.move(channel.id, title);
    if (title != null) _rememberSavedLive([channel]);
    return _saveMyGroups();
  }

  /// A new, empty own group named [name]; returns its title (made unique
  /// against every group, since groups are picked by title).
  Future<String> createUserGroup(String name) async {
    final title =
        _myGroups.create(name, taken: {for (final g in tvGroups) g.title});
    await _saveMyGroups();
    return title;
  }

  /// Whether [name] is free for a renamed group: not another own group
  /// nor a live group of an enabled playlist (groups are picked by title;
  /// [except] is the group being renamed).
  bool groupNameTaken(String name, {String? except}) {
    final n = name.trim();
    if (n.isEmpty || n == except) return false;
    return _myGroups.contains(n) || tvGroups.any((g) => g.title == n);
  }

  /// Hold OK on an own group > Rename…: the new title, or null when [name]
  /// is empty or taken ([groupNameTaken]).
  Future<String?> renameUserGroup(String title, String name) async {
    final to = name.trim();
    if (to.isEmpty || !_myGroups.contains(title)) return null;
    if (to == title) return title;
    if (groupNameTaken(to)) return null;
    _myGroups.rename(title, to);
    if (_myGroupColors[title] case final color?) {
      _myGroupColors = {..._myGroupColors}
        ..remove(title)
        ..[to] = color;
      await _storage.setGroupColors(GroupColor.ownScope, _myGroupColors);
    }
    await _saveMyGroups();
    return to;
  }

  /// Hold OK on a live group > Rename… ([PlaylistSession.renameLiveGroup]):
  /// what the editor's Move / Copy put in it follows the new title. A name
  /// of another group of the same playlist merges the two; null = not
  /// renamed ([name] is one of the viewer's own groups, or no such group).
  Future<String?> renameLiveGroup(
      String playlistId, String shown, String name) async {
    final s = _sessionFor(playlistId);
    if (s == null || _myGroups.contains(name.trim())) return null;
    final to = await s.renameLiveGroup(shown, name);
    if (to == null || to == shown) return to;
    _myGroups.renameRef(GroupRef.provider(playlistId, shown),
        GroupRef.provider(playlistId, to));
    await _saveMyGroups();
    return to;
  }

  /// After a rename saved some other way (Vesper AI's playlist editor
  /// `rename_group`): live group [from] of [playlistId], now [to], keeps
  /// its order, star, channel order and what was placed in it.
  Future<void> carryLiveGroupRename(String playlistId, String from, String to,
      {bool staysShown = false}) async {
    final s = _sessionFor(playlistId);
    if (s == null || from == to) return;
    await s.carryLiveGroupState(from, to, staysShown: staysShown);
    _myGroups.renameRef(
        GroupRef.provider(playlistId, from), GroupRef.provider(playlistId, to));
    await _saveMyGroups();
  }

  /// After group rename rules changed (the playlist editor's Rules, Vesper
  /// AI's add_rule / remove_rule / undo): the live groups they retitled
  /// keep their order, hidden state, star, colour, channel order and what
  /// was placed in them ([PlaylistSession.carryRuleRenames]).
  Future<void> carryRuleGroupRenames(
      String playlistId, PlaylistEdits before) async {
    final s = _sessionFor(playlistId);
    if (s == null) return;
    final moves = await s.carryRuleRenames(before);
    if (moves.isEmpty) return;
    for (final e in moves.entries) {
      _myGroups.renameRef(GroupRef.provider(playlistId, e.key),
          GroupRef.provider(playlistId, e.value));
    }
    await _saveMyGroups();
    debugPrint('PlaylistEdits: group rules retitled ${moves.length} '
        'group(s) of $playlistId');
  }

  /// Whether live group [title] of [playlistId] is renamed (or merged) by
  /// the playlist editor / Rename…: hold OK offers the provider's name.
  bool isLiveGroupRenamed(String playlistId, String title) {
    final s = _sessionFor(playlistId);
    if (s == null) return false;
    return s.edits.groupNames.entries
        .any((e) => e.value == title && e.key != title);
  }

  /// Live groups of [playlistId] the TV lists right now, by shown title
  /// (renames and merges applied).
  List<String> liveGroupTitles(String playlistId) =>
      [for (final g in _sessionFor(playlistId)?.tvGroups ?? const []) g.title];

  /// Deletes own group [title]; its channels go back to their groups.
  Future<void> deleteUserGroup(String title) async {
    _myGroups.delete(title);
    if (_myGroupColors.containsKey(title)) {
      _myGroupColors = {..._myGroupColors}..remove(title);
      await _storage.setGroupColors(GroupColor.ownScope, _myGroupColors);
    }
    return _saveMyGroups();
  }

  /// Own group [title]'s channels with [first] (ids) at the top in that
  /// order and the rest after them in their current order (an AI app's
  /// "order my Sports group"). Returns the new list.
  Future<List<Channel>> orderUserGroupChannels(
      String title, List<String> first) async {
    final shown = visibleChannels(groupTitle: title, category: 'tv');
    final known = {for (final c in shown) c.id};
    final lead = [
      for (final id in first.toSet())
        if (known.contains(id)) id
    ];
    final leading = lead.toSet();
    _myGroups.order[title] = [
      ...lead,
      for (final c in shown)
        if (!leading.contains(c.id)) c.id
    ];
    await _saveMyGroups();
    return visibleChannels(groupTitle: title, category: 'tv');
  }

  /// Hold OK on an own group > Move Up / Down / Move to Top.
  Future<int?> moveUserGroup(String title, int delta) async {
    final to = _myGroups.moveGroup(title, delta);
    if (to != null) await _saveMyGroups();
    return to;
  }

  // --- Full catalog sync ------------------------------------------------

  /// What the last scheduled update of an M3U link got wrong, for its
  /// Updates tab (null = nothing, or it worked since).
  M3uRefusal? m3uRefusalOf(String playlistId) =>
      _storage.getM3uRefusal(playlistId);

  /// True if *any* enabled Xtream playlist, or M3U link, is due for a full
  /// sync — see `PlaylistSession.needsFullSync`. main.dart checks this once at
  /// startup to decide whether to block behind [runFullCatalogSync].
  ///
  /// Only the playlists the viewer in use sees ([_enabledSessionsSorted]):
  /// one turned off in this profile but on in another stays loaded for the
  /// household, and asked "Update content now?" at every launch of the
  /// profile that doesn't use it (owner, 2026-12-19: "the playlist has
  /// always been off"). Update Content itself, the closed-app job and the
  /// other profile's own launches still update it.
  bool needsFullSync() =>
      _enabledSessionsSorted.any((s) => s.needsFullSync());

  /// Every playlist that needs a full sync has "Update automatically" on
  /// ([PlaylistProfile.autoSync]): launch runs it without asking.
  bool dueSyncIsAutomatic() => _enabledSessionsSorted
      .where((s) => s.needsFullSync())
      .every((s) => s.profile.autoSync);

  /// Runs every enabled Xtream playlist's full sync in turn (not in
  /// parallel — the blocking "Updating Content" screen shows one
  /// playlist's progress at a time via [_foregroundSession], which would
  /// be meaningless if several ran concurrently). Used by both the
  /// automatic launch-time sync (main.dart, gated by [needsFullSync]) and
  /// every manual "Update Content" trigger, which always re-syncs
  /// everything unconditionally rather than only what's technically stale.
  ///
  /// [dueM3u]: the launch-time sync also reads again the M3U links that are
  /// due (Update content every, [PlaylistSession.updatesOnSchedule]). The
  /// manual Update Content leaves them to its own download of every M3U.
  Future<void> runFullCatalogSync({bool dueM3u = false}) async {
    _fullSyncStarted();
    try {
      for (final session in _loadedSessionsSorted.where((s) => s.isXtream)) {
        _foregroundSession = session;
        notifyListeners();
        await session.runFullCatalogSync();
      }
      if (dueM3u) {
        for (final session
            in _loadedSessionsSorted.where((s) => s.needsFullSync()).toList()) {
          if (session.isXtream) continue;
          _foregroundSession = session;
          notifyListeners();
          await _updateM3u(session);
        }
      }
    } finally {
      _fullSyncEnded();
    }
    _invalidateFavoriteCatalog(clear: true);
    await ensureFavoriteCatalogLoaded();
  }

  /// A due M3U link's update: the link again ([PlaylistSession
  /// .runScheduledM3uUpdate]: a bad answer keeps the saved list), or its
  /// Xtream login when the link turns out to be an Xtream panel's get.php
  /// ([_switchToXtream], the same rules as Update Content). True = done.
  /// [closedApp]: the closed-app job never switches a playlist to its
  /// Xtream login (it changes the playlist's channels: launch and Update
  /// Content do it, with someone there).
  Future<bool> _updateM3u(PlaylistSession session,
      {bool closedApp = false}) async {
    if (!closedApp && await _startThroughXtream(session)) return true;
    return session.runScheduledM3uUpdate();
  }

  /// Full syncs running: a launch sync may still be going behind the app
  /// when the closed-app update asks ([runDueCatalogSync] then waits for
  /// it). [_fullSyncsIdle] completes when the last one ends.
  int _fullSyncs = 0;
  Completer<void>? _fullSyncsIdle;

  void _fullSyncStarted() {
    if (_fullSyncs++ == 0) _fullSyncsIdle = Completer<void>();
  }

  void _fullSyncEnded() {
    if (--_fullSyncs > 0) return;
    _fullSyncsIdle?.complete();
    _fullSyncsIdle = null;
  }

  /// Tests: [body] counts as a full sync running.
  @visibleForTesting
  Future<void> debugRunAsFullSync(Future<void> Function() body) async {
    _fullSyncStarted();
    try {
      await body();
    } finally {
      _fullSyncEnded();
    }
  }

  /// Content updates with the app closed (ContentUpdates): only the
  /// playlists due for a full sync, one at a time. [stop] ends it between
  /// playlists and categories; a stopped playlist stays due, so the next run
  /// picks it up. [early]: also the ones due within `ContentDue.earlyFor`
  /// (the job runs ahead of the next launch). Returns (synced, due).
  ///
  /// A launch sync still running behind the app (Back on its screen, Update
  /// in the background) is waited for first: the job and it wake together
  /// when Android lets the hidden app run again. Returning at once ended the
  /// job ("playlists=0/1 took=0s" every hour in Send logs) and Android 14
  /// froze the app again mid-sync, so it never finished.
  ///
  /// [closedApp]: the job with the app closed: an M3U link is read only when
  /// its saved list has at most [ContentDue.closedAppM3uLimit] entries (a
  /// bigger one waits for the launch: its import can't be cut short), and
  /// is never switched to its Xtream login.
  ///
  /// [all]: Update content at a set time: every playlist that updates on a
  /// schedule (Xtream logins, M3U links), due or not.
  Future<(int, int)> runDueCatalogSync(
      {bool Function()? stop,
      bool early = false,
      bool closedApp = false,
      bool all = false}) async {
    bool wanted(PlaylistSession s) => all
        ? s.isXtream || s.updatesOnSchedule
        : s.needsFullSync(
            early: early ? ContentDue.earlyFor(s.profile.syncInterval) : null);
    bool due(PlaylistSession s) {
      if (!wanted(s)) return false;
      if (!closedApp || s.isXtream) return true;
      if (ContentDue.closedAppM3u(_storage, s.profile)) return true;
      debugPrint('M3uUpdate: "${s.profile.name}" is due but has '
          '${_storage.getM3uEntries(s.profile.id) ?? 'an unknown number of'} '
          'entries: left for the next launch');
      return false;
    }
    while (_fullSyncsIdle != null) {
      if (stop?.call() ?? false) {
        return (0, _loadedSessionsSorted.where(due).length);
      }
      await Future.any([
        _fullSyncsIdle!.future,
        Future<void>.delayed(const Duration(seconds: 1)),
      ]);
    }
    final todo = _loadedSessionsSorted.where(due).toList();
    var synced = 0;
    _fullSyncStarted();
    try {
      for (final session in todo) {
        if (stop?.call() ?? false) break;
        _foregroundSession = session;
        notifyListeners();
        final done = session.isXtream
            ? await session.runFullCatalogSync(stop: stop)
            : await _updateM3u(session, closedApp: closedApp);
        if (done) synced++;
      }
    } finally {
      _fullSyncEnded();
    }
    if (synced > 0) {
      _invalidateFavoriteCatalog(clear: true);
      await ensureFavoriteCatalogLoaded();
    }
    return (synced, todo.length);
  }

  /// A full sync runs now (launch, Update Content, a content update).
  bool get fullSyncRunning => _fullSyncs > 0;

  /// The catalog database's queue wait ([PerfDiagnostics]).
  Future<void> pingCatalog() => _catalogDb.ping();

  /// Send log, once: how big each playlist is (`CatalogSize:`).
  Future<void> logCatalogSize() async {
    final rows =
        await PerfDiagnostics.timed('rowCounts', () => _catalogDb.rowCounts());
    for (final s in _sessions) {
      final (vod, series) = rows[s.profile.id] ?? (0, 0);
      debugPrint('CatalogSize: playlist=${s.profile.id} '
          'enabled=${s.profile.enabled} xtream=${s.isXtream} '
          'live=${s.liveChannels.length} all=${s.channels.length} '
          'liveCats=${s.liveCategories.length} '
          'vodCats=${s.vodCategories.length} '
          'seriesCats=${s.seriesCategories.length} '
          'vodRows=$vod seriesRows=$series '
          'vodLoaded=${s.vodByCategoryName.length} '
          'hiddenGroups=${s.hiddenGroups.length}');
    }
  }

  Future<void> warmAllCategories(String playlistId) =>
      _sessionFor(playlistId)?.warmAllCategories() ?? Future.value();

  /// Whether any playlist currently has category fetches in flight —
  /// used by startup to hold the heaviest work (opening a video decoder,
  /// parsing EPG) until the catalog has gone quiet, rather than running
  /// both at once. See `main.dart`'s `_bootstrap`.
  bool get isLoadingCategories =>
      _sessions.any((s) => s.loadingCategoryNames.isNotEmpty);

  // --- Series / VOD detail --------------------------------------------------

  Future<SeriesEpisodesResult> loadSeriesEpisodes(XtreamSeries series,
      {bool plotOnly = false}) {
    final session = _sessionFor(series.playlistId);
    if (session == null)
      return Future.value(
          (episodes: <int, List<Channel>>{}, plot: null, details: null));
    return session.loadSeriesEpisodes(series, plotOnly: plotOnly).then(
        (result) {
      // get_series_info's fanart — the hero/carousel backdrop for this
      // show from now on, persisted so it isn't refetched next launch.
      _stampSeriesImages(series, result.details);
      if (GoneSeries.remove(series.id)) notifyListeners();
      return result;
    }, onError: (Object e, StackTrace st) {
      // The provider lists the show but has no episodes for it (a movie
      // listed under TV Shows too): out of the rows and Search this run.
      if (e is XtreamHttpError && e.statusCode == 404) {
        if (GoneSeries.add(series.id)) {
          debugPrint('GoneSeries: get_series_info 404 for series '
              '${series.seriesId}, left out of TV Shows this run');
          notifyListeners();
        }
        Error.throwWithStackTrace(SeriesGoneError(e), st);
      }
      Error.throwWithStackTrace(e, st);
    });
  }

  /// Movie plot/description, fetched on demand when [MovieDetailScreen]
  /// opens for one title. [channel.rawId] still carries its `xt_vod_`
  /// prefix (see `Channel.rawId`'s doc comment) — stripped here before
  /// the raw stream id reaches the API call.
  Future<String?> getVodDescription(Channel channel) async =>
      (await getVodDetails(channel)).plot;

  /// The whole `get_vod_info` result for one movie — at most one request
  /// per title per session (cached in memory, like the plot). The same
  /// response carries the provider's HD art (cover_big / backdrop_path):
  /// stamped onto [channel] and persisted, so the hero and the detail
  /// backdrop need neither a second fetch nor a TMDB key.
  Future<VodDetails> getVodDetails(Channel channel) async {
    final cached = _vodDetailsCache[channel.id];
    if (cached != null) {
      _stampVodImages(channel);
      return cached;
    }
    final session = _sessionFor(channel.playlistId);
    if (session == null) return VodDetails.empty;
    final rawStreamId = channel.rawId.replaceFirst('xt_vod_', '');
    final info = await session.getVodInfo(rawStreamId);
    _vodDetailsCache[channel.id] = info;
    _descriptionCache[channel.id] = info.plot;
    _providerImages[channel.id] =
        (poster: info.posterUrl, backdrop: info.backdropUrl);
    _stampVodImages(channel);
    if (info.posterUrl != null || info.backdropUrl != null) {
      unawaited(_catalogDb.setVodProviderImages(channel.id,
          posterUrl: info.posterUrl, backdropUrl: info.backdropUrl));
    }
    return info;
  }

  /// Already-fetched [getVodDetails] result, or null — no request.
  VodDetails? peekVodDetails(String id) => _vodDetailsCache[id];

  final Map<String, VodDetails> _vodDetailsCache = {};

  /// Provider HD art seen this session, by Channel.id / XtreamSeries.id —
  /// lets a *different* object for the same title (What's New, search,
  /// Continue Watching build their own) pick it up from the description
  /// cache path without another request.
  final Map<String, ({String? poster, String? backdrop})> _providerImages = {};

  void _stampVodImages(Channel channel) {
    final images = _providerImages[channel.id];
    if (images == null) return;
    if (images.poster != null) channel.providerPosterUrl = images.poster;
    if (images.backdrop != null) channel.providerBackdropUrl = images.backdrop;
  }

  void _stampSeriesImages(XtreamSeries series, SeriesDetails? details) {
    final fromInfo = details?.firstBackdrop;
    if (fromInfo != null) {
      _providerImages[series.id] = (poster: null, backdrop: fromInfo);
      if (series.providerBackdropUrl != fromInfo) {
        series.providerBackdropUrl = fromInfo;
        unawaited(_catalogDb.setSeriesProviderBackdropUrl(series.id, fromInfo));
      }
      return;
    }
    final known = _providerImages[series.id]?.backdrop;
    if (known != null) series.providerBackdropUrl ??= known;
  }

  // --- Browse-hero description cache ---------------------------------------
  //
  // In-memory only, cleared on relaunch. Shared between the Movies/TV
  // Shows browse hero's dwell-fetch (see `TvHomeScreen._updateBrowseFocus`)
  // and MovieDetailScreen/SeriesDetailScreen — whichever hits a given
  // title first populates it, and both read through it, so opening a
  // detail screen after browsing past it (or vice versa) never repeats
  // the same network fetch. Keyed by Channel.id/XtreamSeries.id, which
  // can't collide with each other (different prefixes).

  final Map<String, String?> _descriptionCache = {};

  bool hasCachedDescription(String id) => _descriptionCache.containsKey(id);
  String? peekCachedDescription(String id) => _descriptionCache[id];
  void cacheDescription(String id, String? plot) =>
      _descriptionCache[id] = plot;

  /// Movies browse hero only — cache-first, at most one network hit per
  /// title per session (a confirmed "no plot" is cached as null too, so
  /// it isn't retried every time the same title is refocused).
  Future<String?> getHeroVodDescription(Channel channel) async {
    if (_descriptionCache.containsKey(channel.id)) {
      _stampVodImages(channel);
      return _descriptionCache[channel.id];
    }
    final plot = await getVodDescription(channel);
    _descriptionCache[channel.id] = plot;
    return plot;
  }

  /// TV Shows browse hero only — `plotOnly: true` skips building the
  /// episode map entirely, which the hero never needs.
  Future<String?> getHeroSeriesDescription(XtreamSeries series) async {
    if (_descriptionCache.containsKey(series.id)) {
      _stampSeriesImages(series, null);
      return _descriptionCache[series.id];
    }
    // Also stamps the get_series_info fanart (see loadSeriesEpisodes).
    final result = await loadSeriesEpisodes(series, plotOnly: true);
    _descriptionCache[series.id] = result.plot;
    return result.plot;
  }
}

/// [groups] (live groups as the playlists list them, one run per
/// playlist) in the mixed order [saved] (`<playlistId>::<title>` keys,
/// Mix playlists in groups): saved groups first in that order, then each
/// group not in it right after the group listed before it in its own
/// playlist (a new group lands at the end of its playlist's run), or
/// before its playlist's first placed group, or at the end.
List<M3uGroup> mixGroupsInOrder(List<M3uGroup> groups, List<String> saved) {
  if (saved.isEmpty || groups.isEmpty) return groups;
  String keyOf(M3uGroup g) =>
      PlaylistManager.mixedGroupKey(g.playlistId, g.title);
  final byKey = <String, List<M3uGroup>>{};
  for (final g in groups) {
    byKey.putIfAbsent(keyOf(g), () => []).add(g);
  }
  final result = <M3uGroup>[];
  for (final k in saved) {
    final matches = byKey.remove(k);
    if (matches != null) result.addAll(matches);
  }
  if (byKey.isEmpty) return result;
  final lastOf = <String, M3uGroup>{};
  for (final g in groups) {
    if (byKey.containsKey(keyOf(g))) {
      final anchor = lastOf[g.playlistId];
      if (anchor != null) {
        result.insert(result.indexWhere((x) => identical(x, anchor)) + 1, g);
      } else {
        final first = result.indexWhere((x) => x.playlistId == g.playlistId);
        result.insert(first < 0 ? result.length : first, g);
      }
    }
    lastOf[g.playlistId] = g;
  }
  return result;
}
