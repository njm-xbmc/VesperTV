import 'dart:async';
import 'dart:math' as math;
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart'
    show InputFileStream, OutputFileStream, XZDecoder;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/epg_program.dart';
import 'channel_name_events.dart';
import 'perf_diagnostics.dart';
import 'startup_jobs.dart';
import 'user_activity.dart';
import '../utils/constants.dart';
import 'epg_database.dart';
import 'epg_channel_info.dart';
import 'guide_runs_out.dart';
import 'playlist_user_agent.dart';
import 'programme_search.dart';
import 'xmltv_parser.dart';
import 'storage_service.dart';
import '../l10n/l10n.dart';
import '../utils/title_search.dart';
import 'tuliprox_session_id.dart';

/// One playlist's EPG URL plus the channel ids it's allowed to populate
/// programmes for — see [EpgService.refresh]'s doc comment.
typedef EpgSource = ({String url, Set<String> knownChannelIds});

/// A guide update running now ([EpgService.updating]): [guide] = the guide
/// it's on (1-based; 0 = still waiting for the live lists) of [guides].
typedef GuideUpdateProgress = ({int guide, int guides});

/// Every EPG channel id this service touches — a feed's own `<channel id>`,
/// a provider's `epg_channel_id`, a manual override, an M3U `tvg-id` — is
/// normalized through this before it's ever used as a map key or compared.
/// Two real providers were confirmed to disagree on casing for the exact
/// same channel (`espn.us` vs `ESPN.us`) despite XMLTV ids conventionally
/// being case-insensitive identifiers in practice; a plain exact-string
/// map lookup silently failed on that alone, with no error to show for
/// it — indistinguishable from "the feed just doesn't have this channel".
String normalizeEpgId(String id) => id.trim().toLowerCase();

EpgProgram _toProgram(EpgRow r) => EpgProgram(
      channelId: r.channelId,
      title: r.title,
      description: r.description,
      start: DateTime.fromMillisecondsSinceEpoch(r.startMs),
      stop: DateTime.fromMillisecondsSinceEpoch(r.stopMs),
    );

/// One channel's rows as a clean timeline. Some providers' XMLTV lists two
/// programmes for the same time slot (owner, 2026-10-16: RDS showed two
/// titles drawn on top of each other in the Timeline guide). By start
/// time, the earlier programme keeps its slot; a later one that starts
/// inside it is trimmed to begin when it ends, or dropped if it ends
/// inside it too.
List<EpgProgram> _untangle(List<EpgRow> rows) {
  final sorted = [...rows]..sort((a, b) => a.startMs.compareTo(b.startMs));
  final out = <EpgProgram>[];
  var lastStop = -1;
  for (final r in sorted) {
    if (r.stopMs <= lastStop) continue;
    final p = _toProgram(r);
    out.add(r.startMs < lastStop
        ? EpgProgram(
            channelId: p.channelId,
            title: p.title,
            description: p.description,
            start: DateTime.fromMillisecondsSinceEpoch(lastStop),
            stop: p.stop,
          )
        : p);
    lastStop = r.stopMs;
  }
  return out;
}

/// Fetches and parses XMLTV EPG data into [EpgDatabase], and serves it.
///
/// Programmes live on disk in [EpgDatabase] and are only ever *queried* —
/// the old design decoded one big JSON cache of every programme into memory
/// on each cold start (measured on a Formuler: 24.8 s for 167k programmes,
/// after the splash) and rewrote the whole file after every refresh (20 s,
/// and the step that ran Fire Sticks out of memory).
///
/// The getters stay synchronous so no caller had to change:
/// - [getCurrentProgram]/[getNextProgram] read [_soonRows] — every channel's
///   programmes for the next few hours, preloaded at startup in one query.
/// - [getPrograms] (the Timeline guide) returns a cached full window for a
///   channel, or queues a batched load for the channels being built and
///   returns the [_soonRows] slice meanwhile; [guideRowsLoaded] ticks when the
///   rows arrive.
/// - [hasPrograms] reads [_withData].
class EpgService extends ChangeNotifier {
  EpgService(this._storage, {@visibleForTesting EpgDatabase? database})
      : _db = database ?? EpgDatabase() {
    updating.addListener(_syncLoadingGuide);
  }

  final StorageService _storage;
  final EpgDatabase _db;

  /// The guide database's queue wait ([PerfDiagnostics]).
  Future<void> pingDatabase() => _db.ping();

  /// The guide's file (Settings > Backup & devices > Storage).
  EpgDatabase get database => _db;

  /// Storage > Shorter TV guide turned on or off: the catch-up channels'
  /// past goes at once (off: it comes back with the next guide update, as
  /// far back as the guide still sends).
  Future<void> shortGuideChanged() async {
    _readCatchupDays();
    _full.clear();
    if (_storage.getStorageShortGuide()) {
      final now = DateTime.now();
      await _db.deleteEndedBefore(
          now.subtract(AppConstants.epgPastRetention).millisecondsSinceEpoch);
      unawaited(_db.afterUpdate());
    }
    guideRowsLoaded.value++;
  }

  /// The guide's read connection ([EpgDatabase.pingReader]).
  Future<bool> pingReadConnection() => _db.pingReader();

  /// How far ahead [_soonRows] reaches — comfortably past "next" for any
  /// channel, and reloaded every [_soonReloadEvery] so it never runs dry.
  static const _soonAhead = Duration(hours: 4);
  static const _soonReloadEvery = Duration(minutes: 15);

  /// Cap on [_full] — the Timeline only ever shows a screenful of rows, so
  /// this is just a bound on memory while scrolling a big channel list.
  static const _fullCacheLimit = 400;

  static const _minFirstRefreshDelay = Duration(seconds: 30);

  /// Normalized EPG id -> days of past programmes to keep, for channels
  /// with catch-up (`PlaylistManager.catchupDaysByEpgId`). Every other
  /// channel keeps [AppConstants.epgPastRetention]. Read again on every
  /// refresh and cache reload, so a playlist update is picked up.
  Map<String, int> Function()? catchupDaysProvider;
  Map<String, int> _catchupDays = const {};
  DateTime? _catchupDaysReadAt;

  /// Awaited before a refresh parses anything: the live channel lists
  /// (PlaylistManager.ensureLiveChannelsLoaded). At launch they load after
  /// this service, so the catch-up list read too early was empty: rows kept
  /// only 2 h of past, and a refresh then dropped the catch-up past
  /// (owner, +460: only Update EPG brought it back).
  Future<void> Function()? beforeRefresh;

  /// The guides' channel filters as they are now, by guide link
  /// (`PlaylistManager.guideFilters`): read once [beforeRefresh] loaded
  /// the live lists. The sources an update gets were built when it was
  /// asked for (at launch, after a playlist switch: before the lists), and
  /// an empty filter stores the whole guide, hidden channels included.
  /// Null for a link = its playlist's live list isn't loaded: that guide is
  /// skipped (its rows stay) and retried like a failed one; an empty set =
  /// every channel hidden (skipped). Unset (tests) = the sources' own.
  Map<String, Set<String>?> Function()? guideFilters;

  /// How long a guide download may go without a byte arriving or a batch
  /// being stored before it counts as stalled. It used to be 10 minutes
  /// for the whole guide however it went: a big guide on a slow box was
  /// cut off every time and retried forever (an onn 4K Pro, LOG-RJQ6N6;
  /// the owner's Homatics wrote one guide's ~154,000 programmes in 5.5 min
  /// while playing, 2026-11-30).
  @visibleForTesting
  static Duration stallLimit = const Duration(minutes: 2);

  /// Guides are read on a background isolate ([parseXmltvInIsolate]); off
  /// = on the UI isolate, as before (tests in a fake-time zone).
  @visibleForTesting
  static bool readOffMainThread = true;

  /// A download still going after this long stops anyway (a server that
  /// never ends the file).
  @visibleForTesting
  static Duration downloadLimit = const Duration(minutes: 60);

  @visibleForTesting
  static Duration stallCheckEvery = const Duration(seconds: 5);

  /// [input] passed through, each chunk noted with [onProgress]. While it
  /// still downloads, no chunk and no [lastProgress] move (a stored batch)
  /// for [stallLimit], or [downloadLimit] in all, ends it with a
  /// [TimeoutException] and cancels the download. Once the download is in
  /// (a `.xz` unpacking, the last batches stored) nothing can stall it.
  @visibleForTesting
  static Stream<List<int>> stallGuard(Stream<List<int>> input,
      {required void Function() onProgress,
      required DateTime Function() lastProgress,
      DateTime Function() now = DateTime.now}) {
    final started = now();
    StreamSubscription<List<int>>? upstream;
    Timer? check;
    late final StreamController<List<int>> out;
    void stopChecking() {
      check?.cancel();
      check = null;
    }

    out = StreamController<List<int>>(
      onListen: () {
        upstream = input.listen(
          (chunk) {
            onProgress();
            out.add(chunk);
          },
          onError: out.addError,
          onDone: () {
            stopChecking();
            unawaited(out.close());
          },
        );
        check = Timer.periodic(stallCheckEvery, (_) {
          final t = now();
          final String why;
          if (t.difference(lastProgress()) >= stallLimit) {
            why = 'nothing for ${stallLimit.inSeconds} s';
          } else if (t.difference(started) >= downloadLimit) {
            why = 'still downloading after ${downloadLimit.inMinutes} min';
          } else {
            return;
          }
          stopChecking();
          _cancelQuietly(upstream);
          out.addError(TimeoutException('EPG download stopped: $why'));
          unawaited(out.close());
        });
      },
      onPause: () => upstream?.pause(),
      onResume: () => upstream?.resume(),
      // The download's own cancel isn't waited for: a stalled one can take
      // as long as the stall, and a listener's error waits for the cancel
      // its error caused (StreamIterator, await for).
      onCancel: () {
        stopChecking();
        _cancelQuietly(upstream);
      },
    );
    return out.stream;
  }

  static void _cancelQuietly(StreamSubscription<List<int>>? subscription) {
    if (subscription == null) return;
    unawaited(subscription.cancel().catchError((Object _) {}));
  }

  /// A guide link for the log: its host only (the link carries the
  /// account's user and password).
  static String _hostOf(String url) => Uri.tryParse(url)?.host ?? '?';

  static String _secondsSince(DateTime t) =>
      (DateTime.now().difference(t).inMilliseconds / 1000).toStringAsFixed(1);

  Map<String, Set<String>?>? _currentFilters() {
    final read = guideFilters;
    if (read == null) return null;
    try {
      return read();
    } catch (e) {
      debugPrint('EpgService: guide filters unavailable: $e');
      return null;
    }
  }

  /// Checked before each batch of parsed programmes is written: true ends
  /// the refresh like a failed download (the source keeps its old rows).
  /// Content updates with the app closed (ContentUpdates) stop when the
  /// app opens or their time is up.
  bool Function()? shouldStop;

  /// Re-reads the catch-up list; true when it changed.
  bool _readCatchupDays() {
    try {
      // Storage > Shorter TV guide: no channel keeps more past than the
      // usual 2 hours (catch-up channels show no past programmes).
      final next = _storage.getStorageShortGuide()
          ? const <String, int>{}
          : catchupDaysProvider?.call() ?? const <String, int>{};
      _catchupDaysReadAt = DateTime.now();
      if (mapEquals(next, _catchupDays)) return false;
      _catchupDays = next;
      return true;
    } catch (e) {
      debugPrint('EpgService: catch-up channels unavailable: $e');
      return false;
    }
  }

  @visibleForTesting
  static Duration catchupRecheckEvery = const Duration(seconds: 20);

  /// [_readCatchupDays] at most every 20 s, for row loads: channels that
  /// load after launch then get their catch-up past without a refresh.
  bool _readCatchupDaysIfStale() {
    final at = _catchupDaysReadAt;
    if (at != null && DateTime.now().difference(at) < catchupRecheckEvery) {
      return false;
    }
    return _readCatchupDays();
  }

  /// Normalized EPG id -> the event a live channel's name announces
  /// (`PlaylistManager.channelNameEventsByEpgId`). Added to that channel's
  /// listings where the provider has nothing real ([mergeChannelNameEvent]):
  /// event channels often have no guide at all (USA | NBA, 2026-11-07).
  /// Read at most every [catchupRecheckEvery]; [hasPrograms] still means
  /// the provider's own guide (EPG matching, the editor's no-guide cleanup).
  Map<String, ChannelNameEvent> Function()? nameEventsProvider;
  Map<String, ChannelNameEvent> _nameEvents = const {};
  DateTime? _nameEventsReadAt;

  /// Normalized EPG ids of idle event slots (`TSN+ 07: NO EVENT`,
  /// `PlaylistManager.idleEventChannelEpgIds`): without any provider
  /// listing their row says "No game at this time" ([noGameRow]).
  Set<String> Function()? idleEventIdsProvider;
  Set<String> _idleEventIds = const {};

  /// id -> (listings it was merged into, merged result), so a guide row gets
  /// the same list back on every build.
  final Map<String, (List<EpgProgram>, List<EpgProgram>)> _merged = {};

  void _readNameEventsIfStale() {
    final provider = nameEventsProvider;
    if (provider == null && idleEventIdsProvider == null) return;
    final now = DateTime.now();
    final at = _nameEventsReadAt;
    if (at != null && now.difference(at) < catchupRecheckEvery) return;
    _nameEventsReadAt = now;
    try {
      final next = provider?.call() ?? const <String, ChannelNameEvent>{};
      final idle = idleEventIdsProvider?.call() ?? const <String>{};
      if (!identical(next, _nameEvents) || !identical(idle, _idleEventIds)) {
        _nameEvents = next;
        _idleEventIds = idle;
        _merged.clear();
      }
    } catch (e) {
      debugPrint('EpgService: channel name events unavailable: $e');
    }
  }

  /// [programs] for [id] plus the event its channel name announces, or a
  /// "No game at this time" row for an idle event slot without a guide.
  List<EpgProgram> _withNameEvent(String id, List<EpgProgram> programs) {
    _readNameEventsIfStale();
    final event = _nameEvents[id];
    if (event == null && (programs.isNotEmpty || !_idleEventIds.contains(id))) {
      return programs;
    }
    final memo = _merged[id];
    if (memo != null && identical(memo.$1, programs)) return memo.$2;
    // Memoized until the name events are re-read: the filled window's
    // "now" moves on with them.
    final merged = event == null
        ? noGameRow(id, DateTime.now())
        : mergeChannelNameEvent(programs, event, id,
            fillAround: DateTime.now());
    if (_merged.length >= _fullCacheLimit) _merged.clear();
    _merged[id] = (programs, merged);
    return merged;
  }

  /// Oldest programme end kept for [normalizedId] (ms since epoch).
  int _minStopMsFor(String normalizedId, DateTime now) {
    final days = _catchupDays[normalizedId];
    return now
        .subtract(
            days == null ? AppConstants.epgPastRetention : Duration(days: days))
        .millisecondsSinceEpoch;
  }

  /// The preloaded next-hours slice, as read: each channel's rows become
  /// programmes when first asked for ([_soonOf]). Converting all ~8000 at
  /// once held the main thread ~1 s at launch (Homatics, 2026-11-19).
  Map<String, List<EpgRow>> _soonRows = {};
  final Map<String, List<EpgProgram>> _soonDone = {};

  /// The launch's slice is in ([getPrograms] trusts [_withData] then).
  bool _sliceReady = false;

  List<EpgProgram>? _soonOf(String id) {
    final done = _soonDone[id];
    if (done != null) return done;
    final rows = _soonRows[id];
    if (rows == null) return null;
    return _soonDone[id] = _untangle(rows);
  }

  final Map<String, List<EpgProgram>> _full = {};
  Set<String> _withData = {};

  /// Tests: the channels [hasPrograms] reports guide data for.
  @visibleForTesting
  void debugSetChannelsWithData(Set<String> ids) =>
      _withData = {for (final id in ids) normalizeEpgId(id)};

  /// Tests: a guide source's channel directory ([channelsFromSource]) and
  /// what its channels air now ([currentProgramInCatalog]).
  @visibleForTesting
  void debugSetSourceChannels(String url, List<EpgChannelInfo> channels,
      {Map<String, EpgProgram> now = const {}}) {
    _sourceChannels[url] = List.unmodifiable(channels);
    for (final e in now.entries) {
      _nowPlayingCatalog[normalizeEpgId(e.key)] = e.value;
    }
  }

  final Set<String> _pendingLoads = {};
  final Set<String> _inFlightLoads = {};
  bool _loadScheduled = false;

  /// Bumped whenever the database changes under the caches, so a load that
  /// was in flight across a refresh doesn't put old rows back into [_full].
  int _cacheEpoch = 0;

  Timer? _soonTimer;
  Future<void>? _initFuture;

  /// Ticks when [getPrograms] rows finish loading — see [_loadPending].
  final ValueNotifier<int> guideRowsLoaded = ValueNotifier(0);

  /// Every `<channel id>` -> its first `<display-name>` this session has
  /// seen, across every source refreshed so far — *not* scoped to any one
  /// playlist's [EpgSource.knownChannelIds] the way stored programmes are
  /// (see [refresh]'s doc comment): the whole point is letting "Assign
  /// EPG channel" browse the *feed's* full channel directory to search
  /// for a match, independent of which ids a given playlist happens to
  /// already own. Small either way (a few thousand short strings, not
  /// full programme data) so keeping every source's entries around at
  /// once costs nothing worth guarding. Rebuilt fresh each app launch
  /// (not stored in [EpgDatabase]) — "Update EPG Now" is right there in
  /// the same settings screen that would use this.
  final Map<String, String> _channelCatalog = {};
  Map<String, String> get channelCatalog => Map.unmodifiable(_channelCatalog);

  // Keep source identity for editor branding choices. Publish after a complete
  // parse only; failed refreshes retain the last successful source directory.
  final Map<String, List<EpgChannelInfo>> _sourceChannels = {};
  List<EpgChannelInfo> channelsFromSource(String url) =>
      _sourceChannels[url] ?? const [];

  /// Every `<channel id>`'s own currently-airing programme, as of
  /// whenever it was last refreshed — lets "Assign EPG channel" show what
  /// a *candidate* id is airing right now (e.g. telling `espn.us` apart
  /// from `espn2.us`/`espnu.us` by matching it against what the real
  /// channel is actually showing), not just its display name. Reported
  /// directly: several plausible-looking candidates for the same channel,
  /// no way to tell which one is actually right without trial and error.
  /// Same unfiltered-by-[EpgSource.knownChannelIds] reasoning as
  /// [_channelCatalog] — see [_parseXmltvStream]'s doc comment.
  final Map<String, EpgProgram> _nowPlayingCatalog = {};
  EpgProgram? currentProgramInCatalog(String id) =>
      _nowPlayingCatalog[normalizeEpgId(id)];

  DateTime? lastUpdated;

  /// When the stored guide runs out, measured after each update
  /// ([_measureRunsOut]); a guide that runs out before the next scheduled
  /// update updates early ([runsOutTick]). Null when never measured.
  GuideRunsOut? runsOut;

  /// Told when [runsOut] changes: the closed-app job's next due time
  /// (`ContentUpdates.saveNextDue`) follows it.
  static void Function()? guideScheduleChanged;

  Timer? _runsOutTimer;
  bool isLoading = false;
  String? error;

  /// The full guide update running now (automatic, Update EPG Now, the
  /// first load, Settings changes that load guides; not the retry of the
  /// guides that failed, owner 2026-12-03), null when none: the guide's
  /// "Updating TV guide…" cue listens to this alone. Its own notifier, not
  /// [notifyListeners]: `TvHomeScreen` watches this whole service, and a
  /// step from one guide to the next must not rebuild the TV screen.
  final ValueNotifier<GuideUpdateProgress?> updating = ValueNotifier(null);

  /// No guide update has finished yet this run while the first one is due
  /// ([startAutoRefresh] with no update ever stored): see [loadingGuide].
  bool _firstLoadPending = false;

  /// Rows / lines without programmes say "Loading guide…" instead of "No
  /// program data (available)": a full update is running ([updating]), or
  /// the first one is about to. Back to the normal text once it ends,
  /// loaded or not (it used to stay "Loading" for good while no update had
  /// ever succeeded, a playlist without any guide included). Changes only
  /// when an update starts or ends: the player's panels and Search's lines
  /// listen to it alone (`NoGuideDataText`), the TV screen reads
  /// [guideLoading] when it rebuilds.
  final ValueNotifier<bool> loadingGuide = ValueNotifier(false);
  bool get guideLoading => loadingGuide.value;

  void _syncLoadingGuide() =>
      loadingGuide.value = updating.value != null || _firstLoadPending;

  void _setFirstLoadPending(bool on) {
    if (_firstLoadPending == on) return;
    _firstLoadPending = on;
    _syncLoadingGuide();
    notifyListeners();
  }

  /// When the last full update (every guide, counted as an update)
  /// started: the auto-refresh skips a tick right after one
  /// ([autoRefreshTick]).
  DateTime? _lastUpdateStart;

  /// The refresh running now ([_runRefresh]): [refreshOnce] waits for it.
  Future<void>? _running;

  Timer? _refreshTimer;

  /// The interval [startAutoRefresh] was given.
  Duration _autoInterval =
      const Duration(minutes: AppConstants.defaultRefreshIntervalMinutes);

  /// Evaluated fresh on every auto-refresh tick (not a frozen snapshot
  /// taken once at `startAutoRefresh` time) — playlists can be
  /// added/removed/enabled/disabled while the timer is running, and the
  /// next tick should reflect whichever playlists are enabled *then*, not
  /// whatever was true when the timer was first started.
  List<EpgSource> Function()? _sourcesProvider;

  /// Opens the database and preloads the small always-in-memory slices.
  /// Idempotent: `main.dart` starts it during the splash (cheap — a few
  /// thousand rows, and SQLite does the work on its own thread) and awaits
  /// the same future after the splash.
  Future<void> init() => _initFuture ??= _init();

  Future<void> _init() async {
    lastUpdated = _storage.getEpgLastUpdated();
    runsOut = GuideRunsOut.fromJson(_storage.getEpgRunsOut());
    // Leftover from the pre-database JSON cache — tens of MB on a big feed.
    unawaited(_storage
        .deleteCacheFile(AppConstants.cacheFileEpgPrograms)
        .catchError((_) {}));
    try {
      await _db.open();
      await _reloadCaches(launch: true);
      unawaited(
          Future<void>.delayed(const Duration(seconds: 25), _db.logStats));
      // Search's programme index, off the launch: a Fire Stick's first minute
      // is the next hours' slice (35 s) and then the guide update.
      unawaited(Future<void>.delayed(
          const Duration(minutes: 3), buildSearchIndexWhenIdle));
    } catch (e) {
      debugPrint('EpgService.init: $e');
    }
    _soonTimer = Timer.periodic(_soonReloadEvery, (_) async {
      await _reloadCaches();
      notifyListeners();
    });
    notifyListeners();
  }

  /// Reloads [_soonRows]/[_withData] from the database and drops [_full],
  /// so every guide row re-queries on its next build.
  ///
  /// [launch]: the guide rows wait for [_withData] before loading, and the
  /// exact set is a scan of every future programme; until it's in (15 s
  /// after, off the launch's busy seconds), the channels in the slice
  /// count as having guide data (they do). Every row stayed empty for
  /// 13+ s after a cold launch (owner, 2026-11-19).
  Future<void> _reloadCaches({bool launch = false}) async {
    _readCatchupDays();
    final now = DateTime.now();
    final soon = await PerfDiagnostics.timed(
        'epg soon',
        () => _db.programmesBetween(now.millisecondsSinceEpoch,
            now.add(_soonAhead).millisecondsSinceEpoch));
    _soonRows = soon;
    _soonDone.clear();
    // The launch's rows loaded meanwhile are as fresh as the slice: kept
    // (dropping them emptied the guide again for a moment).
    if (!launch) {
      _full.clear();
      _cacheEpoch++;
    }
    _sliceReady = true;
    if (launch) {
      debugPrint('EpgService: ${soon.length} channels on in the next hours '
          '(${DateTime.now().difference(now).inMilliseconds} ms)');
      _withData = {..._withData, ...soon.keys};
      unawaited(Future<void>.delayed(const Duration(seconds: 15), () async {
        final epoch = _cacheEpoch;
        final withData = await PerfDiagnostics.timed(
            'epg withData',
            () =>
                _db.channelIdsWithData(DateTime.now().millisecondsSinceEpoch));
        if (epoch != _cacheEpoch) return;
        _withData = withData;
        notifyListeners();
      }).catchError((Object e) => debugPrint('EpgService: withData: $e')));
      return;
    }
    _withData = await _db.channelIdsWithData(now.millisecondsSinceEpoch);
  }

  /// (Re)starts auto-refresh every [minutes], refreshing every source
  /// [sourcesProvider] returns (one per enabled playlist with a non-empty
  /// EPG URL — see [EpgSource]). The first tick is due when the stored data
  /// reaches [minutes] old — immediately if it already is, or if the
  /// database is empty (first launch after upgrading from the JSON cache) —
  /// so a box that was off for a day refreshes at launch instead of waiting
  /// a full interval. Call again whenever the interval changes.
  ///
  /// Never sooner than [_minFirstRefreshDelay]: a refresh parses on the UI
  /// isolate for ~30 s on a Formuler, and the first seconds after the
  /// splash are when weak boxes used to crash under load (see main.dart's
  /// splash comments). The stored guide is already on screen meanwhile.
  ///
  /// Each tick goes through [autoRefreshTick], which skips it right after
  /// another update (Every hour, 2026-12-03).
  void startAutoRefresh(
      int minutes, List<EpgSource> Function() sourcesProvider) {
    _refreshTimer?.cancel();
    _sourcesProvider = sourcesProvider;
    final interval = Duration(minutes: minutes);
    _autoInterval = interval;
    final age = lastUpdated == null
        ? interval
        : DateTime.now().difference(lastUpdated!);
    var firstDelay = _withData.isEmpty ? Duration.zero : interval - age;
    if (firstDelay < _minFirstRefreshDelay) {
      firstDelay = _minFirstRefreshDelay;
    }
    if (lastUpdated == null && !isLoading) _setFirstLoadPending(true);
    _refreshTimer = Timer(firstDelay, () {
      unawaited(autoRefreshTick());
      _refreshTimer =
          Timer.periodic(interval, (_) => unawaited(autoRefreshTick()));
    });
    // Never measured (a guide stored before this build): measured off the
    // launch, then an early update if it already ran out.
    if (runsOut == null && lastUpdated != null) {
      _runsOutTimer?.cancel();
      _runsOutTimer = Timer(const Duration(seconds: 20), () async {
        await _measureRunsOut(since: lastUpdated);
        _scheduleRunsOut();
      });
    } else {
      _scheduleRunsOut();
    }
  }

  /// Tests: the launch's measure of a guide stored before this build.
  @visibleForTesting
  Future<void> debugMeasureRunsOut({DateTime? since}) =>
      _measureRunsOut(since: since);

  /// When the next update is due on the interval alone.
  DateTime? get _scheduledUpdate => lastUpdated?.add(_autoInterval);

  /// When the guide updates before it runs out: [GuideRunsOut.lead] before
  /// [runsOut], at most once an hour, only when that comes before the next
  /// scheduled update. Null = the interval's update comes first.
  DateTime? runsOutDue() {
    final scheduled = _scheduledUpdate;
    if (scheduled == null) return null;
    return runsOut?.earlyDue(
        scheduled: scheduled, lastStart: _lastUpdateStart ?? lastUpdated);
  }

  void _scheduleRunsOut() {
    _runsOutTimer?.cancel();
    _runsOutTimer = null;
    if (_sourcesProvider == null) return;
    final due = runsOutDue();
    if (due == null) return;
    var delay = due.difference(DateTime.now());
    if (delay < _minFirstRefreshDelay) delay = _minFirstRefreshDelay;
    _runsOutTimer = Timer(delay, () => unawaited(runsOutTick()));
  }

  /// The early update: the stored guide runs out before the next scheduled
  /// update ([runsOutDue] has come). True when it updated. [now]: tests.
  Future<bool> runsOutTick({DateTime? now}) async {
    final at = now ?? DateTime.now();
    if (isLoading) return false;
    final due = runsOutDue();
    final ends = runsOut;
    if (due == null || ends == null || due.isAfter(at)) {
      _scheduleRunsOut();
      return false;
    }
    final scheduled = _scheduledUpdate;
    debugPrint('EpgService: updating early: guide ${ends.host} runs out '
        '${GuideRunsOut.clock(ends.endsAt)} (${ends.channels} channel(s)), '
        'the next update was due '
        '${scheduled == null ? '?' : GuideRunsOut.clock(scheduled)}');
    // Marked first: if this update brings no later listings, the next
    // measure keeps the mark and the interval takes over again.
    runsOut = ends.tried();
    await _storage.setEpgRunsOut(runsOut!.toJson());
    await refreshAll();
    return true;
  }

  /// Measures when the stored guide runs out ([GuideRunsOut.measure]);
  /// [since]: when it was downloaded, if not just now.
  Future<void> _measureRunsOut({DateTime? since}) async {
    try {
      final now = DateTime.now();
      final stops = await _db.lastStopPerChannel();
      final measured =
          GuideRunsOut.measure(stops, now, since: since)?.keepTried(runsOut);
      runsOut = measured;
      await _storage.setEpgRunsOut(measured?.toJson());
      final due = runsOutDue();
      final scheduled = _scheduledUpdate;
      debugPrint('EpgService: guide runs out '
          '${measured?.toString() ?? 'never (no listings to come)'}; next '
          'update ${scheduled == null ? '?' : GuideRunsOut.clock(scheduled)}'
          '${due == null ? '' : ', early at ${GuideRunsOut.clock(due)}'}'
          '${measured?.triedEnd == null ? '' : ' (an early update brought '
              'nothing later)'}');
      guideScheduleChanged?.call();
    } catch (e) {
      debugPrint('EpgService: guide end unknown: $e');
    }
  }

  /// A full update that started less than this before a tick, and loaded,
  /// makes the tick skip: 45 min for Every hour (Update EPG Now at 10:50
  /// and the hourly tick at 11:00 read every guide twice in ten minutes on
  /// a box where one update is heavy work). From the update's start, not
  /// its end: an hourly update that takes 20 min still runs every hour.
  static Duration minAutoGap(Duration interval) => interval * 3 ~/ 4;

  /// The auto-refresh timer's tick: [refreshAll], unless an update is
  /// running (that one is the update) or a full update started less than
  /// [minAutoGap] ago and loaded. A failed one doesn't count (its guides
  /// are retried on their own schedule, [_scheduleRetry], and the next tick
  /// tries everything again). True when it refreshed. [now]: tests.
  Future<bool> autoRefreshTick({DateTime? now}) async {
    final at = now ?? DateTime.now();
    if (isLoading) {
      debugPrint('EpgService: auto-update skipped: an update is running');
      return false;
    }
    final started = _lastUpdateStart;
    final loaded = lastUpdated;
    if (started != null &&
        loaded != null &&
        !loaded.isBefore(started) &&
        at.difference(started) < minAutoGap(_autoInterval)) {
      final early = runsOutDue();
      if (early != null && !early.isAfter(at)) return runsOutTick(now: at);
      debugPrint('EpgService: auto-update skipped: the guide updated '
          '${at.difference(started).inMinutes} min ago');
      return false;
    }
    await refreshAll();
    return true;
  }

  void stopAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _runsOutTimer?.cancel();
    _runsOutTimer = null;
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  /// A failed refresh used to wait for the next interval tick (12 h by
  /// default), so the guide stayed a day old: an onn 4K Pro went to standby
  /// mid-refresh and the 10-minute limit failed it (LOG-RJQ6N6). Retried
  /// after 15 min, then 30, 60, 120; a success resets it.
  ///
  /// Per guide since 2026-11-26: a refresh counted as done when ANY guide
  /// loaded, so a guide that failed beside one that worked waited the whole
  /// interval while its listings ran out (owner's Homatics: the 4K channels'
  /// rows empty, the other guide's channels fine; Update EPG fixed it). Now
  /// the failed guides alone are downloaded again on that schedule.
  Timer? _retryTimer;
  int _failedRefreshes = 0;

  /// The guides (URLs) the pending retry downloads again.
  Set<String> _retryUrls = const {};

  void _scheduleRetry(Set<String> failedUrls, {required int of}) {
    _retryTimer?.cancel();
    _retryTimer = null;
    _retryUrls = const {};
    if (failedUrls.isEmpty) {
      _failedRefreshes = 0;
      return;
    }
    if (_sourcesProvider == null) return;
    final minutes = 15 << _failedRefreshes.clamp(0, 3);
    _failedRefreshes++;
    _retryUrls = failedUrls;
    // Hosts only: a guide link carries the account's user and password.
    final hosts = {for (final u in failedUrls) Uri.tryParse(u)?.host ?? '?'};
    debugPrint('EpgService: ${failedUrls.length} of $of guide(s) failed '
        '(${hosts.join(', ')}), retry in $minutes min');
    _retryTimer =
        Timer(Duration(minutes: minutes), () => unawaited(_retryFailed()));
  }

  /// Downloads the guides that failed again ([_scheduleRetry]); the ones
  /// that loaded keep their rows and their channels.
  Future<void> _retryFailed() async {
    final urls = _retryUrls;
    final provider = _sourcesProvider;
    // A refresh running now schedules its own retry.
    if (isLoading || urls.isEmpty || provider == null) return;
    final sources = provider();
    if (!sources.any((s) => urls.contains(s.url))) {
      _scheduleRetry(const {}, of: 0);
      return;
    }
    // Quiet: no "Updating TV guide…" cue for one guide tried again.
    await _runRefresh(sources, only: urls, cue: false);
  }

  /// Tests: the guides the pending retry downloads again.
  @visibleForTesting
  Set<String> get debugRetryUrls => _retryUrls;

  /// Tests: the pending retry, now.
  @visibleForTesting
  Future<void> debugRunRetry() {
    _retryTimer?.cancel();
    return _retryFailed();
  }

  /// Refreshes every source [_sourcesProvider] currently returns, one at a
  /// time — each source only ever replaces its own rows (see
  /// [EpgDatabase.finishSync]), and running them sequentially
  /// keeps `isLoading`/`error` meaningful for whichever one is in flight.
  /// Skipped while another refresh is already running.
  Future<void> refreshAll() async {
    if (isLoading) return;
    // No sources wired (tests): nothing to refresh, keep what's loaded.
    if (_sourcesProvider == null) return;
    final sources = _sourcesProvider?.call() ?? const [];
    _sourceChannels.removeWhere((url, _) => !sources.any((s) => s.url == url));
    if (sources.isEmpty) {
      // No playlist has a guide: nothing is coming.
      _setFirstLoadPending(false);
      return;
    }
    await _runRefresh(sources);
  }

  /// Refreshes one EPG source — the entry point for every *single*-playlist
  /// caller (adding a playlist).
  Future<void> refresh(String url,
      {required Set<String> knownChannelIds}) async {
    await _runRefresh([(url: url, knownChannelIds: knownChannelIds)]);
  }

  /// One refresh of [sources], no timer: content updates with the app
  /// closed (ContentUpdates). True when the guide was updated, by this call
  /// or by the refresh already running when it came. The app's own refresh
  /// timer and the hourly job wake together when Android lets a hidden app
  /// run again: this used to give up at once ("guide=failed took=0s" every
  /// hour in Send logs), the job ended and Android 14 froze the app again
  /// mid-download, so neither finished.
  Future<bool> refreshOnce(List<EpgSource> sources) async {
    final before = lastUpdated;
    while (_running != null) {
      try {
        await _running;
      } catch (_) {}
    }
    if (lastUpdated != before) return true;
    if (sources.isEmpty) return false;
    await _runRefresh(sources);
    return lastUpdated != before;
  }

  /// Guides that just became a playlist's own (its M3U names them:
  /// `PlaylistManager.onGuidesFound`), loaded now or right after the update
  /// already running. Not a guide update: [lastUpdated] and the retry timer
  /// stay as they are, so the other guides still update when they're due.
  Future<void> loadAdded(List<EpgSource> sources) async {
    while (isLoading) {
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    await _runRefresh(sources, countsAsUpdate: false);
  }

  /// Downloads just [urls] of [sources] now, or right after the update
  /// running: guides a playlist just got (free guides by country). The
  /// others keep the channels they fill (the order is still the priority).
  /// Not a guide update: [lastUpdated] and the retries stay as they are.
  Future<void> loadGuides(List<EpgSource> sources, Set<String> urls) async {
    while (isLoading) {
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    await _runRefresh(sources, countsAsUpdate: false, only: urls);
  }

  /// The channels guide [url] fills: this run's, else what it left in the
  /// database (after a restart this run knows none, and a guide loaded
  /// alone would mix its rows into channels an earlier guide fills).
  Future<Set<String>> _filledBy(String url) async {
    final known = _filledBySource[url];
    if (known != null) return known;
    try {
      return await _db.channelIdsFromSource(url);
    } catch (e) {
      debugPrint('EpgService: filled channels of ${_hostOf(url)} unknown: $e');
      return const {};
    }
  }

  /// [only]: a retry ([_retryFailed]) downloads just these guides; the
  /// others keep the channels they filled (the guides' order is still the
  /// priority) and [lastUpdated] stays (their next update stays due).
  ///
  /// [cue]: [updating] / [loadingGuide] follow this run (the guide's
  /// "Updating TV guide…" and "Loading guide…"); false for a retry.
  Future<void> _runRefresh(List<EpgSource> sources,
      {bool countsAsUpdate = true, Set<String>? only, bool cue = true}) {
    final run = _refreshSources(sources,
        countsAsUpdate: countsAsUpdate, only: only, cue: cue);
    _running = run;
    return run.whenComplete(() {
      if (identical(_running, run)) _running = null;
    });
  }

  Future<void> _refreshSources(List<EpgSource> sources,
      {required bool countsAsUpdate,
      Set<String>? only,
      required bool cue}) async {
    isLoading = true;
    if (countsAsUpdate && only == null) _lastUpdateStart = DateTime.now();
    if (cue) updating.value = (guide: 0, guides: 0);
    notifyListeners();
    try {
      await init();
      var anySucceeded = false;
      try {
        await beforeRefresh?.call();
      } catch (e) {
        debugPrint('EpgService: channels not ready for refresh: $e');
      }
      _readCatchupDays();
      // One pass per URL, its playlists' channel ids together (an empty set
      // = no filter): two playlists sharing a guide downloaded it twice,
      // and the second pass dropped the first one's rows as stale.
      final merged = <String, Set<String>?>{};
      for (final source in sources) {
        if (source.url.isEmpty) continue;
        final unfiltered = source.knownChannelIds.isEmpty;
        if (!merged.containsKey(source.url)) {
          merged[source.url] = unfiltered ? null : {...source.knownChannelIds};
        } else if (unfiltered) {
          merged[source.url] = null;
        } else {
          merged[source.url]?.addAll(source.knownChannelIds);
        }
      }
      // In order = priority: a channel an earlier guide filled is left out
      // of the later ones (a playlist's own guide first, then its extra
      // guides), so a second guide only fills the gaps instead of mixing
      // two schedules into one row.
      // The filters as they are now that the live lists loaded ([sources]
      // were built when the update was asked for).
      final fresh = _currentFilters();
      final covered = <String>{};
      final failed = <String>{};
      final started = DateTime.now();
      var loaded = 0;
      var short = 0;
      // "2 of 5" on the guide's cue: the guides this update downloads.
      final guides =
          merged.keys.where((u) => only == null || only.contains(u)).length;
      var guide = 0;
      for (final entry in merged.entries) {
        final url = entry.key;
        if (only != null && !only.contains(url)) {
          covered.addAll(await _filledBy(url));
          continue;
        }
        guide++;
        if (cue) updating.value = (guide: guide, guides: guides);
        var filter = entry.value ?? const <String>{};
        if (fresh != null && fresh.containsKey(url)) {
          final shown = fresh[url];
          if (shown == null) {
            // Its playlist's live list didn't load (refused, offline):
            // unfiltered, the guide would fill every hidden channel too.
            debugPrint('EpgService: guide ${_hostOf(url)} skipped: its '
                "playlist's channels are not loaded");
            covered.addAll(await _filledBy(url));
            failed.add(url);
            continue;
          }
          if (shown.isEmpty) {
            debugPrint('EpgService: guide ${_hostOf(url)} skipped: every '
                'channel of its playlist is hidden');
            continue;
          }
          filter = shown;
        }
        final done =
            await _refreshOne(url, knownChannelIds: filter, covered: covered);
        if (done != null) {
          anySucceeded = true;
          loaded++;
          // Loaded, but short of what it sent last time: tried again soon.
          if (done.retry) {
            failed.add(url);
            short++;
          }
        } else {
          failed.add(url);
        }
      }
      debugPrint('EpgService: update took ${_secondsSince(started)} s: '
          '$loaded guide(s) loaded${short == 0 ? '' : ' ($short short)'}, '
          '${failed.length - short} failed');
      if (countsAsUpdate) _scheduleRetry(failed, of: merged.length);
      if (anySucceeded) {
        final now = DateTime.now();
        await _db.deleteEndedBefore(
            now.subtract(AppConstants.epgPastRetention).millisecondsSinceEpoch,
            keep: {
              for (final id in _catchupDays.keys) id: _minStopMsFor(id, now)
            });
        if (countsAsUpdate && only == null) {
          lastUpdated = DateTime.now();
          await _storage.setEpgLastUpdated(lastUpdated!);
        }
        // Search's title list, on the update's own connection (a guide
        // without the title index gets both from buildSearchIndexWhenIdle).
        if (await _db.hasTitleIndex()) await _db.rebuildTitleList();
        // The update's write-ahead log, into the file and emptied (on the
        // database's thread; never waits for a guide read).
        unawaited(_db.afterUpdate());
        await _measureRunsOut();
        _scheduleRunsOut();
      }
      await _reloadCaches();
    } finally {
      isLoading = false;
      _firstLoadPending = false;
      if (_searchIndexAfterUpdate) {
        _searchIndexAfterUpdate = false;
        unawaited(Future<void>.delayed(
            const Duration(seconds: 10), buildSearchIndexWhenIdle));
      }
      if (cue) updating.value = null;
      _syncLoadingGuide();
      notifyListeners();
    }
  }

  /// Wipes every stored programme ("Clear Cache" in EPG settings).
  Future<void> clearAll() async {
    _sourceChannels.clear();
    await _db.clearAll();
    lastUpdated = null;
    runsOut = null;
    unawaited(_storage.setEpgRunsOut(null));
    _soonRows = {};
    _soonDone.clear();
    _withData = {};
    _full.clear();
    _cacheEpoch++;
    notifyListeners();
  }

  /// Downloads and parses one EPG source, writing its programmes into
  /// [EpgDatabase] in small batches *while* parsing — the full feed is
  /// never held in memory. Returns how many programmes were stored, or null
  /// on failure. A failed/aborted refresh leaves that source's previous
  /// rows alone (stale-removal only runs after a complete parse), so a
  /// network error never empties the guide.
  ///
  /// [knownChannelIds] scopes the stored programmes — a shared
  /// multi-provider EPG source can cover vastly more channels than one
  /// playlist actually has. Empty [knownChannelIds] disables filtering
  /// entirely rather than risking an empty guide if this ever races ahead
  /// of the playlist's own channels finishing their load.
  ///
  /// [covered]: channels an earlier guide of the same refresh filled. They
  /// are skipped here, and this guide's own channels are added to it (on a
  /// failed download, the ones it filled last time: its old rows stay).
  ///
  /// `retry`: the guide loaded but came back short (cut before its end, or
  /// most of the channels it filled before missing): the missing channels
  /// keep their programmes ([keepMissingChannels]) and the guide is
  /// downloaded again on the failed guides' schedule.
  Future<({int stored, bool retry})?> _refreshOne(String url,
      {required Set<String> knownChannelIds, Set<String>? covered}) async {
    if (url.isEmpty || (shouldStop?.call() ?? false)) return null;
    error = null;
    notifyListeners();
    final host = _hostOf(url);
    final started = DateTime.now();
    final skipped = covered?.length ?? 0;
    debugPrint('EpgService: guide $host: '
        '${knownChannelIds.isEmpty ? 'every channel (no filter)' : '${knownChannelIds.length} channel(s) asked'}'
        '${skipped == 0 ? '' : ', $skipped filled by an earlier guide'}');

    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(url));
      // A provider's own guide (its xmltv.php, an M3U's url-tvg on its
      // server) asks with the playlist's User-Agent; other guides as before.
      final agent = PlaylistUserAgent.instance.forUrl(url);
      if (agent != null) request.headers['User-Agent'] = agent;
      // A Tuliprox server's own guide: this launch's X-TP-Session-Id.
      request.headers.addAll(TuliproxSession.headersFor(url));
      final streamedResponse =
          await client.send(request).timeout(const Duration(seconds: 30));
      if (streamedResponse.statusCode != 200) {
        throw Exception(tr('Failed to load EPG (HTTP {code})',
            {'code': streamedResponse.statusCode}));
      }

      // Normalized the same way the parser normalizes the feed's own ids
      // (see [normalizeEpgId]) — these are Channel.epgId values (rawId or
      // a manual override), compared against the feed's <channel>/
      // <programme channel="..."> ids below, and a caller's casing
      // convention won't generally match the feed's own.
      final effectiveFilter = knownChannelIds.isEmpty
          ? null
          : knownChannelIds.map(normalizeEpgId).toSet();
      // Progress = a chunk arriving or a batch stored ([stallGuard]): a big
      // guide on a slow box takes as long as it takes, a stalled one stops.
      var lastProgress = DateTime.now();
      final setup = XmltvParseSetup(
        knownChannelIds: effectiveFilter,
        skipChannelIds:
            covered == null || covered.isEmpty ? null : {...covered},
        sourceUrl: url,
        now: DateTime.now(),
        catchupDays: _catchupDays,
        noTitle: tr('No Title'),
        shiftMinutes: _storage.getGuideShifts()[url] ?? 0,
      );
      // Only new and changed rows are written, the ones this guide no
      // longer sends deleted after it was read to the end
      // ([EpgDatabase.startSync]); rows gone past are left to the trim.
      final sync = _db.startSync(url, keepFrom: setup.minStopMsFor);
      Future<void> onRows(List<EpgRow> rows) async {
        if (shouldStop?.call() ?? false) {
          throw StateError('EPG refresh stopped');
        }
        await _db.syncBatch(sync, rows);
        lastProgress = DateTime.now();
      }

      final bytes = await _autoDecompress(stallGuard(streamedResponse.stream,
          onProgress: () => lastProgress = DateTime.now(),
          lastProgress: () => lastProgress));
      // Read on a background isolate: on the UI isolate a big guide held
      // the TV's frames for minutes.
      final result = readOffMainThread
          ? await parseXmltvInIsolate(bytes, setup, onRows: onRows)
          : await parseXmltv(bytes, setup, onRows: onRows);
      // A channel this guide may fill: asked for, not an earlier guide's.
      bool wanted(String id) =>
          (effectiveFilter == null || effectiveFilter.contains(id)) &&
          !(setup.skipChannelIds?.contains(id) ?? false);
      // The channels it filled before, didn't send now and keep their
      // rows: all of them when it was cut short.
      final kept = (await _db.finishSync(sync,
              partial: !result.complete,
              keepGone: (gone) => keepMissingChannels(
                  gone.where(wanted).toSet(),
                  sent: sync.channels.where(wanted).length)))
          .where(wanted)
          .toSet();
      final retry = !result.complete || kept.isNotEmpty;
      _filledBySource[url] = {...result.filled, ...kept};
      covered?.addAll(result.filled);
      // Later guides leave the kept channels alone, as if this one sent them.
      covered?.addAll(kept);
      _sourceChannels[url] = List.unmodifiable(result.channels.values);
      // First-seen wins on a duplicate id across sources — an arbitrary
      // but harmless tie-break; these are just display labels for a
      // picker, not something correctness depends on.
      for (final entry in result.channelNames.entries) {
        _channelCatalog.putIfAbsent(entry.key, () => entry.value);
      }
      // Overwrite (not putIfAbsent) — unlike a channel's name, "what's on
      // right now" for a given id goes stale, so a fresh refresh's answer
      // should replace whatever an earlier one found.
      _nowPlayingCatalog.addAll(result.nowPlaying);

      // Only this URL's own rows from earlier refreshes that it didn't
      // re-send (channel dropped, programme rescheduled) — never another
      // source's, which used to wrongly wipe a manual override pointing at
      // a different playlist's feed. Done above ([EpgDatabase.finishSync]).
      debugPrint('EpgService: guide $host: ${result.stored} programmes for '
          '${result.filled.length} of ${result.channels.length} channel(s) in '
          '${_secondsSince(started)} s ($sync)');
      if (retry) {
        debugPrint('EpgService: guide $host came back '
            '${result.complete ? 'with ${kept.length} of its channel(s) missing' : 'cut short (no </tv>)'}: '
            'their programmes kept, tried again soon');
      }
      return (stored: result.stored, retry: retry);
    } catch (e) {
      error = e.toString();
      debugPrint('EpgService error: $e (guide $host, after '
          '${_secondsSince(started)} s)');
      covered?.addAll(_filledBySource[url] ?? const <String>{});
      return null;
    } finally {
      client.close();
    }
  }

  /// Of the channels a guide filled before and didn't send now ([missing],
  /// channels it may still fill), the ones whose programmes stay: all of
  /// them when they outnumber the channels it did send ([sent]) and are at
  /// least [missingKeptFrom], none otherwise (a few channels gone = the
  /// lineup changed). Owner's Homatics, 2026-12-10: the provider's guide
  /// came back with 1,290 channels instead of ~4,580 and the update deleted
  /// the other 3,294 (TVA, LCN, Noovo, the 4K and Français groups).
  @visibleForTesting
  static Set<String> keepMissingChannels(Set<String> missing,
          {required int sent}) =>
      missing.length >= missingKeptFrom && missing.length > sent
          ? missing
          : const {};

  /// See [keepMissingChannels].
  static const missingKeptFrom = 20;

  /// The channels each guide stored programmes for in its last refresh
  /// this run ([_refreshOne]'s `covered`).
  final Map<String, Set<String>> _filledBySource = {};

  /// How many channels guide [url] filled in its last refresh this run
  /// (null = not refreshed yet). A later guide only fills the channels the
  /// guides before it left empty.
  int? filledCount(String url) => _filledBySource[url]?.length;

  /// Transparently decompresses gzip — plenty of third-party XMLTV sources
  /// (large ones especially) are served as `.xml.gz` to save bandwidth,
  /// and a plain file host (unlike a real web server) commonly serves that
  /// as its literal bytes with no `Content-Encoding: gzip` header, so
  /// there's nothing for the HTTP client to auto-decompress — confirmed
  /// directly against a real feed advertised for this app. Detected by
  /// sniffing the gzip magic number on the stream's first chunk rather
  /// than trusting the URL's extension (a redirect, or a server not
  /// bothering to name it `.gz`, would defeat that). Still fully
  /// streaming either way — `gzip.decoder` decompresses incrementally, so
  /// this never buffers the whole (routinely much larger, decompressed)
  /// file in memory, matching [_parseXmltvStream]'s own reason for
  /// avoiding a full DOM parse.
  ///
  /// XZ too (`.xml.xz`, magic `FD 37 7A 58 5A 00`): M3UPT's playlist names
  /// only .xz guides and VesperTV showed none (2026-11-22). See [_unxz].
  Future<Stream<List<int>>> _autoDecompress(Stream<List<int>> input) async {
    final it = StreamIterator(input);
    if (!await it.moveNext()) return const Stream.empty();
    final first = it.current;
    Stream<List<int>> rebuilt() async* {
      yield first;
      while (await it.moveNext()) {
        yield it.current;
      }
    }

    final isGzip = first.length >= 2 && first[0] == 0x1F && first[1] == 0x8B;
    if (isGzip) return rebuilt().transform(gzip.decoder);
    if (isXz(first)) return _unxz(rebuilt());
    return rebuilt();
  }

  /// The XZ stream header's magic bytes.
  @visibleForTesting
  static bool isXz(List<int> head) =>
      head.length >= 6 &&
      head[0] == 0xFD &&
      head[1] == 0x37 &&
      head[2] == 0x7A &&
      head[3] == 0x58 &&
      head[4] == 0x5A &&
      head[5] == 0x00;

  /// Its own function so the isolate's closure only captures the two paths
  /// (one made inside [_unxz] would carry its stream along: not sendable).
  static Future<bool> _unxzInBackground(String from, String to) =>
      Isolate.run(() => _unxzFile(from, to));

  /// An `.xz` guide, unpacked. There is no streaming XZ decoder in Dart:
  /// the download goes to a temporary file, `package:archive` unpacks it
  /// file to file on a background isolate (M3UPT's 1.7 MB file is 39 MB of
  /// XML; never all in memory, never on the UI isolate), and the XML is
  /// read back as a stream like any other guide. Both files are deleted
  /// when the read ends, fails or is cancelled.
  Stream<List<int>> _unxz(Stream<List<int>> compressed) async* {
    final dir = await Directory.systemTemp.createTemp('vesper_epg_');
    try {
      final packed = '${dir.path}${Platform.pathSeparator}guide.xz';
      final xml = '${dir.path}${Platform.pathSeparator}guide.xml';
      final sink = File(packed).openWrite();
      try {
        await sink.addStream(compressed);
      } finally {
        await sink.close();
      }
      if (!await _unxzInBackground(packed, xml)) {
        throw const FormatException('Damaged .xz guide');
      }
      yield* File(xml).openRead();
    } finally {
      try {
        await dir.delete(recursive: true);
      } catch (_) {}
    }
  }

  List<EpgProgram> _cached(String id) =>
      _withNameEvent(id, _full[id] ?? _soonOf(id) ?? const []);

  EpgProgram? getCurrentProgram(String channelId) {
    final list = _cached(normalizeEpgId(channelId));
    final now = DateTime.now();
    for (final p in list) {
      if (p.isNowPlaying(now)) return p;
    }
    return null;
  }

  /// The guide's own picture for [channelId]'s programme starting at
  /// [start] (its `<icon>` / `<image>`, a web link), or null. Asked one
  /// programme at a time where a picture shows; the last answers are kept
  /// until the guide updates.
  Future<String?> programmeImage(String channelId, DateTime start) {
    final key = '${normalizeEpgId(channelId)}\u0000'
        '${start.millisecondsSinceEpoch}\u0000${lastUpdated?.millisecondsSinceEpoch}';
    final known = _images.remove(key);
    if (known != null) return _images[key] = known;
    final asked = _db.imageAt(
        normalizeEpgId(channelId), start.millisecondsSinceEpoch);
    _images[key] = asked;
    while (_images.length > 200) {
      _images.remove(_images.keys.first);
    }
    return asked;
  }

  final Map<String, Future<String?>> _images = {};

  EpgProgram? getNextProgram(String channelId) {
    final list = _cached(normalizeEpgId(channelId));
    final now = DateTime.now();
    for (final p in list) {
      if (p.start.isAfter(now)) return p;
    }
    return null;
  }

  /// Search's programmes (Discord suggestion "Program search", like
  /// TiviMate's): the airings on now or within [ahead] of the titles that
  /// hold every word of [query] (folded: case, accents, any script; the
  /// [maxTitles] best titles), soonest first, at most [limit]. Channel ids
  /// come back normalized ([normalizeEpgId]).
  ///
  /// Asked as the viewer types ([programmeSearchMinLetters] letters on),
  /// never when Search opens: the database sieves the titles
  /// ([programmeSievePatterns], at most [sieve] titles) on the read
  /// connection and Dart ranks those few. The whole guide's titles were read
  /// at every open before (2026-12-08: 4.6 s on the Homatics, 241 s on a
  /// Fire Stick with a 715k-programme guide during an update).
  ///
  /// While a guide update writes: on Android it still asks, on the read
  /// connection, and waits [updateSearchWait] (an update can run 20 minutes
  /// of every hour on a Fire Stick). Too slow, or no separate connection =
  /// the last answer to the same words, or none.
  ///
  /// With the title list ([EpgDatabase.titlesFromList], made after each
  /// guide update) a keystroke reads only that list and the chosen titles'
  /// airings, whatever [ahead] is: the 26 s keystroke on a Fire Stick
  /// (LOG-63BD76) sieved the window's programmes. Without it yet (a guide
  /// from before, until the background build): the sieve over 48 hours.
  Future<List<EpgProgram>> searchProgrammes(String query,
      {Duration ahead = const Duration(days: 7),
      int maxTitles = 60,
      int limit = 300,
      int sieve = 1000}) async {
    final search = TitleSearch(query);
    final patterns = programmeSievePatterns(search);
    if (patterns.isEmpty) return const [];
    final key = '${search.folded}|${ahead.inMinutes}|$maxTitles|$limit';
    Future<List<EpgProgram>> ask() =>
        _askProgrammes(search, key, ahead, maxTitles, limit, sieve);
    if (!isLoading) return ask();
    List<EpgProgram> lastAnswer() {
      debugPrint('EpgService: programme search waits for the guide update');
      final last = _lastProgrammeSearch;
      return last != null && last.key == key ? last.found : const [];
    }

    // One at a time: a slow one also holds up the guide's own reads on
    // that connection. One whose time ran out while waiting isn't started.
    final waited = Stopwatch()..start();
    final asked = _searchBesideUpdate.then((_) async {
      if (waited.elapsed >= updateSearchWait ||
          !await _db.canSearchBesideWrites()) {
        return lastAnswer();
      }
      return ask();
    });
    // A failed search must not fail every later one in the chain.
    _searchBesideUpdate =
        asked.then<Object?>((_) => null, onError: (_) => null);
    return asked.timeout(updateSearchWait, onTimeout: lastAnswer);
  }

  /// How long a programme search waits for its answer during a guide update.
  @visibleForTesting
  Duration updateSearchWait = const Duration(seconds: 3);

  Future<Object?> _searchBesideUpdate = Future.value();

  Future<List<EpgProgram>> _askProgrammes(TitleSearch search, String key,
      Duration ahead, int maxTitles, int limit, int sieve) async {
    final patterns = programmeSievePatterns(search);
    final now = DateTime.now();
    final until = now.add(ahead);
    try {
      final watch = Stopwatch()..start();
      final from = now.millisecondsSinceEpoch;
      if (await _db.checkTitleList()) {
        final titles = await _db
            .titlesFromList(search.terms, search.compact, from, limit: sieve);
        final picked = rankProgrammeTitles(
            search, prepareProgrammeTitles(titles),
            max: maxTitles);
        final rows = await _db.programmesOfTitles(
            picked, from, until.millisecondsSinceEpoch,
            limit: limit);
        final found = rows.map(_toProgram).toList();
        debugPrint('EpgService: programme search (title list) '
            '${titles.length} titles, ${picked.length} kept, ${found.length} '
            'airings in ${watch.elapsedMilliseconds} ms');
        _lastProgrammeSearch = (key: key, found: found);
        return found;
      }
      // No title list yet (its one-time build is waiting for a quiet
      // moment): on Android nothing, at once. The sieve took 6-7.6 s per
      // search on a Fire Stick (LOG-EV8DPH). Elsewhere the sieve, over 48
      // hours at most (7 days cost ~2.5x per keystroke, 4x with no match).
      if (!sieveWithoutTitleList) {
        debugPrint('EpgService: programme search waits for the title list');
        return const [];
      }
      final to = math.min(until.millisecondsSinceEpoch,
          now.add(const Duration(hours: 48)).millisecondsSinceEpoch);
      // Titles starting with the first word first (the best rank), then the
      // rest that hold the longest word.
      final titles = {
        ...await _db.titlesMatching(
            programmeSievePatterns(search, starts: true), from, to,
            limit: sieve ~/ 2),
        ...await _db.titlesMatching(patterns, from, to, limit: sieve),
      }.toList();
      var picked = rankProgrammeTitles(search, prepareProgrammeTitles(titles),
          max: maxTitles);
      // Nothing, for a long word: it may be written apart in the guide
      // ("spiderman" / "Spider-Man"). Sieve by its start, rank as typed.
      if (picked.isEmpty && search.terms.first.runes.length >= 6) {
        final start = String.fromCharCodes(search.terms.first.runes.take(4));
        final more = await _db.titlesMatching(
            programmeSievePatterns(TitleSearch(start)), from, to,
            limit: sieve);
        picked = rankProgrammeTitles(search, prepareProgrammeTitles(more),
            max: maxTitles);
      }
      final rows = picked.isEmpty
          ? const <EpgRow>[]
          : await _db.programmesTitled(picked, from, to, limit: limit);
      final found = rows.map(_toProgram).toList();
      debugPrint('EpgService: programme search ${titles.length} titles '
          'sieved, ${picked.length} kept, ${found.length} airings in '
          '${watch.elapsedMilliseconds} ms');
      _lastProgrammeSearch = (key: key, found: found);
      return found;
    } catch (e) {
      debugPrint('EpgService: programme search failed: $e');
      return const [];
    }
  }

  ({String key, List<EpgProgram> found})? _lastProgrammeSearch;

  /// Whether a guide without its title list is searched the slow way.
  @visibleForTesting
  static bool sieveWithoutTitleList = kIsWeb || !Platform.isAndroid;

  /// [EpgDatabase.buildSearchIndex] (a guide saved before 2026-12-08),
  /// after a guide update that runs now ends.
  bool _searchIndexAfterUpdate = false;

  /// Never during a guide update or the launch's work (PerfDiagnostics'
  /// jobs: a minute later then), never from a search: the owner's first
  /// search 40 s after a launch built it on top of the launch (LOG-XDMFCK:
  /// a 21 s programme search). A guide without it is searched as is.
  /// A job that never ends (a sync server that stopped answering) holds it
  /// back [_maxIndexWaits] minutes at most.
  @visibleForTesting
  void buildSearchIndexWhenIdle([int waited = 0, int held = 0]) {
    if (isLoading) {
      _searchIndexAfterUpdate = true;
      return;
    }
    if ((PerfDiagnostics.activeJobs.isNotEmpty || StartupJobs.launching) &&
        waited < _maxIndexWaits) {
      unawaited(Future<void>.delayed(const Duration(minutes: 1),
          () => buildSearchIndexWhenIdle(waited + 1, held)));
      return;
    }
    // The remote in use: when it rests, half an hour at most (LOG-EV8DPH:
    // built during a search, the guide's reads waited 10.8 s).
    if (UserActivity.holdBuild(held)) {
      unawaited(Future<void>.delayed(const Duration(seconds: 30),
          () => buildSearchIndexWhenIdle(waited, held + 1)));
      return;
    }
    unawaited(_db.buildSearchIndex());
  }

  static const _maxIndexWaits = 10;

  /// Programmes starting between [from] and [to] whose title contains any
  /// of [terms] — see [EpgDatabase.programmesStartingWithTitle]. Channel ids
  /// come back normalized (see [normalizeEpgId]).
  Future<List<EpgProgram>> findProgrammesByTitle(
      DateTime from, DateTime to, List<String> terms) async {
    try {
      final rows = await _db.programmesStartingWithTitle(
          from.millisecondsSinceEpoch, to.millisecondsSinceEpoch, terms);
      return rows.map(_toProgram).toList();
    } catch (e) {
      debugPrint('EpgService: title search failed: $e');
      return const [];
    }
  }

  /// [channelId]'s programmes that haven't started yet, read from the
  /// database (not the Timeline's lazy cache, which may not hold this row):
  /// series recording looks for the next airings here. Same clean
  /// timeline as the guide ([_untangle]), so the start times match.
  Future<List<EpgProgram>> upcomingPrograms(String channelId) async {
    final id = normalizeEpgId(channelId);
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final rows = await _db.programmesFor([id], now);
      return [
        for (final p in _untangle(rows[id] ?? const []))
          if (p.start.millisecondsSinceEpoch > now) p
      ];
    } catch (e) {
      debugPrint('EpgService: upcoming programmes failed: $e');
      return const [];
    }
  }

  DateTime? _coverageStamp;
  final Map<int, Future<int>> _airingCounts = {};

  /// How much of the guide reaches [at]: channels with a programme on then,
  /// over channels with one on now (0 = none, about 1 = as well covered as
  /// today), or null without a guide. Sports Trak uses it to tell "your
  /// guide doesn't reach this game yet" apart from "nothing names this
  /// game". Not the guide's latest end: a few channels listed a week ahead
  /// made a provider's 2-day guide look like it reached Friday (owner,
  /// 2026-10-21). Counts are per hour and kept until the next refresh.
  Future<double?> guideCoverageAt(DateTime at) async {
    if (_coverageStamp != lastUpdated) {
      _coverageStamp = lastUpdated;
      _airingCounts.clear();
    }
    Future<int> airing(DateTime t) {
      final hour = t.millisecondsSinceEpoch ~/ Duration.millisecondsPerHour;
      return _airingCounts[hour] ??=
          _db.countAiringAt(hour * Duration.millisecondsPerHour);
    }

    try {
      final now = await airing(DateTime.now());
      if (now == 0) return null;
      return await airing(at) / now;
    } catch (e) {
      debugPrint('EpgService: guide coverage failed: $e');
      _airingCounts.clear();
      return null;
    }
  }

  /// [getPrograms] limited to programmes overlapping [from]..[to] — the
  /// catch-up guide's view of the past. Same lazy loading.
  List<EpgProgram> programsBetween(
          String channelId, DateTime from, DateTime to) =>
      [
        for (final p in getPrograms(channelId))
          if (p.stop.isAfter(from) && p.start.isBefore(to)) p
      ];

  /// Whether [channelId] has any programme that hasn't ended — without
  /// loading its rows.
  bool hasPrograms(String channelId) =>
      _withData.contains(normalizeEpgId(channelId));

  /// Every stored programme for [channelId], ordered by start. Served from
  /// memory when loaded; otherwise queues a batched database load (every
  /// channel requested in the same frame shares one query) and returns the
  /// preloaded next-few-hours slice meanwhile — [guideRowsLoaded] ticks when
  /// the full rows arrive. Safe to call from `build`: the load and its
  /// notification always happen after the current frame.
  List<EpgProgram> getPrograms(String channelId) {
    // Catch-up channels known now (live lists load after launch): rows in
    // memory were cut at 2 h of past, so they all load again.
    if (_readCatchupDaysIfStale()) {
      _full.clear();
      debugPrint('EpgService: catch-up channels: ${_catchupDays.length}');
    }
    final id = normalizeEpgId(channelId);
    final full = _full[id];
    if (full != null) return _withNameEvent(id, full);
    // Before the launch slice is in, [_withData] knows nothing: every row
    // asks (its own query is quick; the slice took 13+ s on the Homatics).
    if (_sliceReady &&
        !_withData.contains(id) &&
        !_catchupDays.containsKey(id)) {
      return _withNameEvent(id, _soonOf(id) ?? const []);
    }
    if (!_inFlightLoads.contains(id)) {
      _pendingLoads.add(id);
      if (!_loadScheduled) {
        _loadScheduled = true;
        Timer.run(_loadPending);
      }
    }
    return _withNameEvent(id, _soonOf(id) ?? const []);
  }

  Future<void> _loadPending() async {
    _loadScheduled = false;
    if (_pendingLoads.isEmpty) return;
    final ids = _pendingLoads.toList();
    _pendingLoads.clear();
    _inFlightLoads.addAll(ids);
    final epoch = _cacheEpoch;
    try {
      final now = DateTime.now();
      var since = now.subtract(AppConstants.epgPastRetention);
      for (final id in ids) {
        final days = _catchupDays[id];
        if (days == null) continue;
        final own = now.subtract(Duration(days: days));
        if (own.isBefore(since)) since = own;
      }
      final rows = await _db.programmesFor(ids, since.millisecondsSinceEpoch);
      if (epoch != _cacheEpoch) return;
      if (_full.length + ids.length > _fullCacheLimit) _full.clear();
      for (final id in ids) {
        // One query for the batch reaches the oldest catch-up horizon;
        // channels without catch-up still only show their usual past.
        final minStop = _minStopMsFor(id, now);
        _full[id] = _untangle([
          for (final r in rows[id] ?? const <EpgRow>[])
            if (r.stopMs > minStop) r
        ]);
      }
      // Not notifyListeners(): TvHomeScreen watches this whole service, and
      // rebuilding all of it for every guide row scrolled into view would
      // jank a weak box. Only the Timeline listens to this.
      guideRowsLoaded.value++;
    } catch (e) {
      debugPrint('EpgService: guide load failed: $e');
    } finally {
      _inFlightLoads.removeAll(ids);
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _runsOutTimer?.cancel();
    _retryTimer?.cancel();
    _soonTimer?.cancel();
    guideRowsLoaded.dispose();
    updating.dispose();
    loadingGuide.dispose();
    super.dispose();
  }
}

/// [EpgService._unxz]'s unpacking, file to file (runs on a background
/// isolate). False when the file isn't a whole XZ stream: the decoder says
/// so, or (a cut download) reads past the end and throws a RangeError.
bool _unxzFile(String from, String to) {
  final input = InputFileStream(from);
  final output = OutputFileStream(to);
  try {
    return XZDecoder().decodeStream(input, output);
  } catch (_) {
    return false;
  } finally {
    output.closeSync();
    input.closeSync();
  }
}
