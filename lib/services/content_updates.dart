import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../l10n/l10n.dart';
import '../models/playlist_profile.dart';
import '../utils/desktop_platform.dart';
import 'box_in_use.dart';
import 'catalog_database.dart';
import 'content_update_time.dart';
import 'epg_service.dart';
import 'guide_runs_out.dart';
import 'playlist_manager.dart';
import 'storage_service.dart';
import 'playlists_here.dart';
import 'playlist_session.dart' show PlaylistSession;
import 'playlist_dns.dart';
import 'playlist_wireguard.dart';

/// Settings > Profiles & startup > Startup > Update while VesperTV is
/// closed (Android, opt-in, device-only). An hourly WorkManager job
/// (`ContentUpdateWorker.kt`) refreshes the guide and the playlists due for
/// a full sync while the app isn't on screen, on their usual schedules
/// (Settings > EPG refresh interval, each playlist's Update content every).
///
/// - The app's own engine is still alive (Back > Exit only hides the app):
///   the job asks it to update itself ([attachApp], `runInApp`).
/// - Otherwise a headless engine runs [contentUpdateBackgroundMain]. It
///   stops when the app comes on screen or after [budget], and the app
///   waits for it at launch ([waitForBackgroundRun]).
class ContentUpdates {
  ContentUpdates._();

  static const channel = MethodChannel('vespertv/content_updates');

  /// Android gives a background job 10 minutes; what's left when this runs
  /// out stays due for the next run (the guide first, then each playlist).
  static const budget = Duration(minutes: 8);

  static bool get supported => !kIsWeb && Platform.isAndroid;

  /// Computers, iPhone and Apple TV (media_kit, no WorkManager): no job,
  /// so the app checks by itself every hour while it is on screen
  /// ([OnScreenUpdates]): the same update and rules as Android's job on
  /// screen ([runInApp] `onScreen`), with the same switch
  /// ("Update while VesperTV is not in use" there). Julius, 2026-12-12:
  /// an Apple TV left open all day never updated and the next launch asked
  /// "Update content now?".
  static bool get screenChecksSupported =>
      !kIsWeb && !Platform.isAndroid && usesMediaKit;

  /// The switch exists here: Android's job or the on-screen checks.
  static bool get switchShown => supported || screenChecksSupported;

  static OnScreenUpdates? _screen;

  /// Schedules or cancels the hourly job. Called when the switch changes and
  /// at every launch (an update or a restore may have lost it).
  /// Also arms (or cancels) Update content at a set time
  /// ([ContentUpdateTime]) from the saved time: at every launch, when the
  /// setting changes here or arrives through sync.
  static Future<void> schedule(StorageService storage) async {
    if (!supported) return;
    try {
      await saveNextDue(storage, force: true);
      if (storage.getContentUpdateTime() != null) {
        await ContentUpdateTime.offsetOf(storage);
      }
      await channel
          .invokeMethod<void>('schedule', {'on': storage.getContentUpdates()});
    } catch (e) {
      debugPrint('ContentUpdates: scheduler unavailable: $e');
    }
  }

  /// Music only (V-Musik settings > App): no closed-app update while it's
  /// on; the switch restarts the app, whose next normal launch schedules
  /// it again ([schedule] in [attachApp]).
  static Future<void> cancelForMusicOnly() async {
    if (!supported) return;
    try {
      // The set-time alarm reads Music only natively and stays off.
      await channel.invokeMethod<void>('schedule', {'on': false});
      debugPrint('ContentUpdates: off while Music only is on');
    } catch (e) {
      debugPrint('ContentUpdates: scheduler unavailable: $e');
    }
  }

  /// The job reads this natively and skips the run (no engine started) when
  /// nothing is due yet. [force]: 0, so the next run checks for itself.
  static Future<void> saveNextDue(StorageService storage,
      {bool force = false}) async {
    if (!storage.getContentUpdates()) return;
    await storage.setContentUpdatesNextDue(
        force ? null : ContentDue.next(storage, DateTime.now()));
  }

  /// Send log: whether it's on, when the job last looked, its last runs.
  static Future<String> diagnostics() async {
    final storage = _storage;
    if (!supported) {
      if (storage == null) return 'ContentUpdates: on-screen checks not attached';
      return 'ContentUpdates: on-screen checks '
          '${storage.getContentUpdates() ? 'on, every hour' : 'off'}\n'
          '${screenDiagnostics(storage)}';
    }
    String native;
    try {
      native = await channel.invokeMethod<String>('diagnostics') ??
          'ContentUpdateBg: status unavailable';
    } catch (_) {
      native = 'ContentUpdateBg: status unavailable';
    }
    if (storage == null) return native;
    return '$native\n${screenDiagnostics(storage)}';
  }

  /// At launch, before the databases open: a headless run that is still
  /// going stops within a second or two once the app is on screen (the job
  /// checks every second). Waits at most [max]; the two engines share the
  /// databases' native connection, so starting anyway is safe, only busier.
  static Future<void> waitForBackgroundRun(StorageService storage,
      {Duration max = const Duration(seconds: 5)}) async {
    if (!supported) return;
    final watch = Stopwatch()..start();
    var waited = false;
    try {
      while (await channel.invokeMethod<bool>('isRunning') == true) {
        waited = true;
        if (watch.elapsed >= max) {
          debugPrint('ContentUpdates: background run still going after '
              '${max.inSeconds} s, starting anyway');
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
    } catch (_) {
      return;
    }
    if (!waited) return;
    debugPrint('ContentUpdates: waited ${watch.elapsedMilliseconds} ms for '
        'the background run to stop');
    // It may have saved sync times after this engine read the preferences.
    await storage.reloadPreferences();
  }

  static AppLifecycleListener? _lifecycle;

  /// The app's storage, once attached (Send log's lines).
  static StorageService? _storage;

  /// The last on-screen check (Send log): when, and why the box was in use
  /// (null = it wasn't, the update ran).
  static DateTime? lastScreenCheck;
  static String? lastInUse;

  /// One job run in the app's own engine. [onScreen]: VesperTV is in front
  /// (the job used to skip it then: a box that keeps VesperTV on screen all
  /// day never updated, and the next launch asked "Update content now?",
  /// owner 2026-12-10). On screen it runs only while the box isn't in use
  /// ([BoxInUse]): in use = `busy(in_use)` at once, nothing loaded; once
  /// started, a key press or playback stops it between steps
  /// (`stopped(in_use)`; a stopped pass is not a full sync, the next hourly
  /// check carries on). Off screen (box asleep, another app in front): as
  /// before.
  ///
  /// [setTime]: Update content at a set time: every playlist that updates on
  /// a schedule and the guide, due or not ([ContentUpdateRunner.force]),
  /// through [syncAllPlaylists]. The same in-use rules (the native side
  /// tries again later). Runs one at a time: an hourly check and a set-time
  /// run arriving together go one after the other.
  @visibleForTesting
  static Future<ContentUpdateOutcome> runInApp({
    required StorageService storage,
    required Future<bool> Function() refreshGuide,
    required Future<(int, int)> Function(bool Function() stop) syncPlaylists,
    Future<(int, int)> Function(bool Function() stop)? syncAllPlaylists,
    bool onScreen = false,
    bool setTime = false,
    String? Function()? inUse,
  }) {
    final previous = _inAppRun;
    final run = previous
        .then((_) => _runInApp(
              storage: storage,
              refreshGuide: refreshGuide,
              syncPlaylists: setTime
                  ? (syncAllPlaylists ?? syncPlaylists)
                  : syncPlaylists,
              onScreen: onScreen,
              setTime: setTime,
              inUse: inUse,
            ));
    _inAppRun = run.then((_) {}, onError: (_) {});
    return run;
  }

  static Future<void> _inAppRun = Future.value();

  static Future<ContentUpdateOutcome> _runInApp({
    required StorageService storage,
    required Future<bool> Function() refreshGuide,
    required Future<(int, int)> Function(bool Function() stop) syncPlaylists,
    required bool onScreen,
    required bool setTime,
    String? Function()? inUse,
  }) async {
    final busy = inUse ?? BoxInUse.current;
    if (onScreen) {
      lastScreenCheck = DateTime.now();
      final why = lastInUse = busy();
      if (why != null) {
        debugPrint('ContentUpdateBg: on screen, in use ($why)');
        return const ContentUpdateOutcome('busy(in_use)');
      }
    }
    final started = DateTime.now();
    String? stopReason() {
      if (DateTime.now().difference(started) >= budget) return 'time';
      if (onScreen) {
        final why = busy();
        if (why != null) {
          lastInUse = why;
          return 'in_use';
        }
      }
      return null;
    }

    final outcome = await ContentUpdateRunner(
      storage: storage,
      refreshGuide: refreshGuide,
      syncPlaylists: () => syncPlaylists(() => stopReason() != null),
      stopReason: stopReason,
      force: setTime,
    ).run();
    debugPrint('ContentUpdates: ${setTime ? 'set time, ' : ''}'
        '${onScreen ? 'on screen, not in use' : 'in the app'} '
        '${outcome.describe()} '
        'took=${DateTime.now().difference(started).inSeconds}s');
    await saveNextDue(storage);
    return outcome;
  }

  /// Send log: the last on-screen check and the early windows in use.
  static String screenDiagnostics(StorageService storage) {
    String hours(Duration d) => d.inMinutes % 60 == 0
        ? '${d.inHours} h'
        : '${(d.inMinutes / 60).toStringAsFixed(1)} h';
    final windows = <String>{
      for (final p in storage.getPlaylists())
        if (PlaylistsHere.used(storage, p) &&
            (p.isXtream || ContentDue.updatesOnSchedule(p)))
          '${hours(p.syncInterval)} -> ${hours(ContentDue.earlyFor(p.syncInterval))} early',
    };
    final at = lastScreenCheck;
    final check = at == null
        ? 'none this run'
        : '${at.hour.toString().padLeft(2, '0')}:'
            '${at.minute.toString().padLeft(2, '0')} '
            '${lastInUse == null ? 'not in use, ran' : 'in use (${lastInUse!})'}';
    return 'ContentUpdates: on-screen check $check; '
        'early window ${windows.isEmpty ? 'none' : windows.join(', ')}';
  }

  /// The app's own engine, once it's ready: the job runs the update here
  /// while the app is hidden instead of starting a second engine. Also
  /// keeps the next-due time current each time the app goes away (it may
  /// have updated by itself, or a schedule may have changed).
  ///
  /// [syncPlaylists] gets the stop check: [budget] here too (the job gives
  /// up after 9 minutes; what's left stays due for the next run).
  static void attachApp({
    required StorageService storage,
    required Future<bool> Function() refreshGuide,
    required Future<(int, int)> Function(bool Function() stop) syncPlaylists,
    Future<(int, int)> Function(bool Function() stop)? syncAllPlaylists,
  }) {
    if (screenChecksSupported) {
      _storage = storage;
      _screen?.dispose();
      _screen = OnScreenUpdates(
        enabled: storage.getContentUpdates,
        run: () => runInApp(
          storage: storage,
          refreshGuide: refreshGuide,
          syncPlaylists: syncPlaylists,
          onScreen: true,
        ),
      )..attach();
      return;
    }
    if (!supported) return;
    _storage = storage;
    channel.setMethodCallHandler((call) async {
      if (call.method != 'runInApp') throw MissingPluginException();
      final args = call.arguments;
      final onScreen = args is Map && args['onScreen'] == true;
      final setTime = args is Map && args['setTime'] == true;
      return (await runInApp(
        storage: storage,
        refreshGuide: refreshGuide,
        syncPlaylists: syncPlaylists,
        syncAllPlaylists: syncAllPlaylists,
        onScreen: onScreen,
        setTime: setTime,
      ))
          .toJson();
    });
    EpgService.guideScheduleChanged =
        () => unawaited(saveNextDue(storage).catchError((_) {}));
    _lifecycle?.dispose();
    _lifecycle = AppLifecycleListener(
        onHide: () => unawaited(saveNextDue(storage).catchError((_) {})));
    unawaited(schedule(storage));
  }
}

/// The hourly on-screen check of computers, iPhone and Apple TV
/// ([ContentUpdates.screenChecksSupported]): every [every] while VesperTV
/// is on screen and the switch is on, [run] (`runInApp` on screen: in use =
/// nothing loaded; nothing due = nothing loaded either). The clock stops
/// while the app is in the background and starts a full [every] again when
/// it comes back. One run at a time.
class OnScreenUpdates {
  OnScreenUpdates({
    required this.run,
    required this.enabled,
    this.every = const Duration(hours: 1),
  });

  final Future<ContentUpdateOutcome> Function() run;
  final bool Function() enabled;
  final Duration every;

  Timer? _timer;
  bool _shown = true;
  bool _running = false;
  AppLifecycleListener? _lifecycle;

  /// Checks done since [attach] (tests, Send log).
  int checks = 0;

  bool get waiting => _timer?.isActive ?? false;

  /// Starts the clock and follows the app's comings and goings.
  void attach() {
    _lifecycle?.dispose();
    _lifecycle = AppLifecycleListener(onHide: hidden, onShow: shown);
    _arm();
  }

  void _arm() {
    _timer?.cancel();
    _timer = _shown ? Timer(every, () => unawaited(tick())) : null;
  }

  /// One check (the clock's; tests call it).
  Future<void> tick() async {
    if (_running || !_shown) return;
    _running = true;
    try {
      if (enabled()) {
        checks++;
        await run();
      }
    } catch (e) {
      debugPrint('ContentUpdates: on-screen check failed: $e');
    } finally {
      _running = false;
      _arm();
    }
  }

  /// The app went to the background: the clock stops.
  void hidden() {
    _shown = false;
    _timer?.cancel();
    _timer = null;
  }

  /// Back on screen: a full hour from now.
  void shown() {
    if (_shown) return;
    _shown = true;
    _arm();
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _lifecycle?.dispose();
    _lifecycle = null;
  }
}

/// What's due, from the saved times alone (no catalog loaded): a run with
/// nothing due ends before opening anything.
class ContentDue {
  ContentDue._();

  /// Never done: due now.
  static final _overdue = DateTime.fromMillisecondsSinceEpoch(0);

  /// When the guide is next due; null when no enabled playlist has one.
  ///
  /// The job only runs while the box isn't in use (closed, or on screen
  /// with nobody at it: [BoxInUse]), so the guide gets the playlists' early
  /// window ([earlyFor]), never sooner than [minGuideMinutes] after the
  /// last update; and sooner still when the stored guide runs out before
  /// that ([GuideRunsOut]). Owner's Homatics, 2026-12-11: a 12 h interval,
  /// a provider guide of ~10 h, the job ran every hour overnight with
  /// nothing due, and from ~08:00 a thousand channels had no programmes.
  static DateTime? guide(StorageService storage) {
    final hasGuide =
        storage.getPlaylists().any(
            (p) => PlaylistsHere.used(storage, p) && p.guideUrls.isNotEmpty);
    if (!hasGuide) return null;
    final last = storage.getEpgLastUpdated();
    if (last == null) return _overdue;
    final interval = guideInterval(storage);
    final floor = last.add(const Duration(minutes: minGuideMinutes));
    var due = last.add(interval - earlyFor(interval));
    if (due.isBefore(floor)) due = floor;
    final early = GuideRunsOut.fromJson(storage.getEpgRunsOut())?.earlyDue(
        scheduled: due,
        lastStart: last,
        gap: const Duration(minutes: minGuideMinutes));
    return early ?? due;
  }

  /// Closed, the guide updates every [minGuideMinutes] at most: with Every
  /// hour picked, a box in standby would read the whole guide each hour
  /// (owner, 2026-12-03). The app's own timer keeps the hourly interval
  /// while it runs (`EpgService.startAutoRefresh`).
  static const int minGuideMinutes = 180;

  /// The guide's interval while VesperTV is closed: Settings' interval,
  /// at least [minGuideMinutes].
  static Duration guideInterval(StorageService storage) {
    final minutes = storage.getRefreshInterval();
    return Duration(
        minutes: minutes < minGuideMinutes ? minGuideMinutes : minutes);
  }

  /// How much earlier than due the job syncs a playlist: a quarter of its
  /// interval, at most [earlyMost] (72 h = 12 h early, 24 h = 6 h, 6 h =
  /// 1.5 h). Each sync starts the next interval, so a playlist updated at
  /// launch came due again right around the next launch, and the hourly job
  /// rarely got there first: "Update content now?" at launch anyway (owner,
  /// 2026-11-27). The job only runs while the box isn't in use (closed, or
  /// on screen with nobody at it: [BoxInUse]), so a wide window costs
  /// nothing; the launch prompt still asks only when truly overdue (owner,
  /// 2026-12-10: "the 72h update is due in 5h and the box is not in use so
  /// I'll do it now"). Was at most 3 h.
  static Duration earlyFor(Duration interval) {
    final quarter = interval ~/ 4;
    return quarter < earlyMost ? quarter : earlyMost;
  }

  static const earlyMost = Duration(hours: 12);

  /// Playlist id -> when the job syncs it next: [earlyFor] before its full
  /// sync is due. Only enabled Xtream playlists and M3U links sync
  /// (`PlaylistSession.needsFullSync`; a playlist from a file never does).
  static Map<String, DateTime> playlists(StorageService storage) => {
        for (final p in storage.getPlaylists())
          if (PlaylistsHere.used(storage, p) && p.isXtream)
            p.id: _xtreamDue(storage, p)
          else if (PlaylistsHere.used(storage, p) &&
              updatesOnSchedule(p) &&
              closedAppM3u(storage, p))
            p.id: _m3uDue(storage, p),
      };

  /// An Xtream login's next update; an account the panel called not active
  /// waits `PlaylistSession.inactiveWait` from then.
  static DateTime _xtreamDue(StorageService storage, PlaylistProfile p) {
    final due = storage
            .getLastFullSyncAt(p.id)
            ?.add(p.syncInterval - earlyFor(p.syncInterval)) ??
        _overdue;
    final inactive = storage.getXtreamInactiveAt(p.id);
    final retry = inactive?.add(PlaylistSession.inactiveWait);
    return retry != null && retry.isAfter(due) ? retry : due;
  }

  /// An M3U link's next update: its interval from the last update (the
  /// first time it is looked at, for a link from before it had a schedule),
  /// and not before a refused one may be tried again.
  static DateTime _m3uDue(StorageService storage, PlaylistProfile p) {
    final due = storage
        .m3uScheduleStart(p.id)
        .add(p.syncInterval - earlyFor(p.syncInterval));
    final refusal = storage.getM3uRefusal(p.id);
    final retry = refusal?.nextTry(p.syncInterval);
    return retry != null && retry.isAfter(due) ? retry : due;
  }

  /// The most entries an M3U link's saved list may have for the closed-app
  /// job to read it again: bigger ones update at launch (the import cannot
  /// be cut short and holds the box for minutes).
  static const closedAppM3uLimit = 50000;

  /// A link whose saved list is known and small enough for the closed-app
  /// job.
  static bool closedAppM3u(StorageService storage, PlaylistProfile p) {
    final entries = storage.getM3uEntries(p.id);
    return entries != null && entries <= closedAppM3uLimit;
  }

  /// An M3U link is read again on its schedule; a file, or no link, never
  /// (`PlaylistSession.updatesOnSchedule`).
  static bool updatesOnSchedule(PlaylistProfile p) =>
      !p.isXtream &&
      !p.localFile &&
      (p.m3uUrl?.isNotEmpty ?? false) &&
      !p.m3uUrl!.startsWith('file:');

  static bool guideDue(StorageService storage, DateTime now) =>
      !(guide(storage)?.isAfter(now) ?? true);

  static int playlistsDue(StorageService storage, DateTime now) =>
      playlists(storage).values.where((at) => !at.isAfter(now)).length;

  /// The earliest of them; null when there's nothing to update.
  static DateTime? next(StorageService storage, DateTime now) {
    DateTime? first;
    for (final at in [guide(storage), ...playlists(storage).values]) {
      if (at != null && (first == null || at.isBefore(first))) first = at;
    }
    return first;
  }
}

class ContentUpdateOutcome {
  const ContentUpdateOutcome(this.result,
      {this.guide = 'not_due', this.synced = 0, this.due = 0});

  /// ok, partial, nothing_due, stopped(app_opened|time), error.
  final String result;

  /// updated, failed, stopped, not_due.
  final String guide;
  final int synced;
  final int due;

  Map<String, Object> toJson() =>
      {'result': result, 'guide': guide, 'synced': synced, 'due': due};

  String describe() => 'result=$result guide=$guide playlists=$synced/$due';
}

/// One run: the guide first (the most visible), then each due playlist.
/// Shared by the app's own engine and the headless one.
class ContentUpdateRunner {
  ContentUpdateRunner({
    required this.storage,
    required this.refreshGuide,
    required this.syncPlaylists,
    this.prepare,
    this.stopReason,
    this.force = false,
    DateTime Function()? now,
  }) : now = now ?? DateTime.now;

  /// Update content at a set time: the guide and every playlist that
  /// updates on a schedule ([ContentDue.playlists]), due or not.
  final bool force;

  final StorageService storage;
  final Future<bool> Function() refreshGuide;
  final Future<(int, int)> Function() syncPlaylists;

  /// Loads what the steps need, only when something is due (headless).
  final Future<void> Function()? prepare;

  /// Why to stop now (the app opened, time's up), or null to go on.
  final String? Function()? stopReason;
  final DateTime Function() now;

  bool get _stopped => stopReason?.call() != null;

  Future<ContentUpdateOutcome> run() async {
    final at = now();
    final guideDue = force
        ? ContentDue.guide(storage) != null
        : ContentDue.guideDue(storage, at);
    final playlistsDue = force
        ? ContentDue.playlists(storage).length
        : ContentDue.playlistsDue(storage, at);
    if (!guideDue && playlistsDue == 0) {
      return const ContentUpdateOutcome('nothing_due');
    }
    await prepare?.call();
    var guide = guideDue ? 'stopped' : 'not_due';
    if (guideDue && !_stopped) {
      final ok = await refreshGuide();
      guide = ok ? 'updated' : (_stopped ? 'stopped' : 'failed');
    }
    var synced = 0, due = playlistsDue;
    if (playlistsDue > 0 && !_stopped) {
      (synced, due) = await syncPlaylists();
    }
    final reason = stopReason?.call();
    return ContentUpdateOutcome(
      reason != null
          ? 'stopped($reason)'
          : guide == 'failed' || synced < due
              ? 'partial'
              : 'ok',
      guide: guide,
      synced: synced,
      due: due,
    );
  }
}

/// Invoked by ContentUpdateWorker.kt when the app's own engine is gone
/// (never the normal main()): no UI, player or Media Hub, only the
/// preferences, the two databases and the network. See [ContentUpdates].
/// Lives in this file because main.dart imports it: a release build leaves
/// out any library the app doesn't import, and the engine then can't find
/// the entry point.
///
/// The databases are never closed here: sqflite keeps one native
/// connection per file for the whole process, which the app's engine
/// reuses if it starts meanwhile.
@pragma('vm:entry-point')
void contentUpdateBackgroundMain([List<String> args = const []]) {
  // "setTime": Update content at a set time (ContentTimeAlarm.kt).
  final setTime = args.contains('setTime');
  // Provider errors may contain private URLs: nothing is printed, the job
  // reports only a fixed result and counts.
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    const bridge = ContentUpdates.channel;
    final started = DateTime.now();
    // app_opened (the app came on screen: the lease ends natively) or
    // android (the job was stopped). Asked every second, so a step stops
    // within one batch or category.
    String? stoppedBy;
    final watch = Timer.periodic(const Duration(seconds: 1), (_) async {
      try {
        stoppedBy ??= await bridge.invokeMethod<String>('stopReason');
      } catch (_) {}
    });
    String? stopReason() =>
        stoppedBy ??
        (DateTime.now().difference(started) >= ContentUpdates.budget
            ? 'time'
            : null);
    PlaylistManager? manager;
    EpgService? epg;
    try {
      final storage = StorageService();
      await storage.init(migrate: false);
      // A playlist's DNS (PlaylistDns): its loads and guides here too.
      installPlaylistDns(storage);
      // A playlist's WireGuard tunnel (PlaylistWireGuard): this engine has
      // no tunnel, so its loads fail here instead of going direct; the app
      // updates it once open. The app moves old tunnels out of the prefs.
      await storage.loadWireGuard(migrate: false);
      PlaylistWireGuard.instance.attach(storage);
      await L10n.apply(storage.getLanguage());
      final outcome = await ContentUpdateRunner(
        storage: storage,
        stopReason: stopReason,
        prepare: () async {
          final m = manager = PlaylistManager(storage, CatalogDatabase());
          await m.init();
        },
        refreshGuide: () async {
          final m = manager!;
          final service = epg = EpgService(storage)
            ..catchupDaysProvider = m.catchupDaysByEpgId
            ..beforeRefresh = m.ensureLiveChannelsLoaded
            ..shouldStop = () => stopReason() != null;
          await m.ensureLiveChannelsLoaded();
          return service.refreshOnce(m.epgSources());
        },
        syncPlaylists: () => manager!.runDueCatalogSync(
            stop: () => stopReason() != null,
            early: true,
            closedApp: true,
            all: setTime),
        force: setTime,
      ).run();
      await ContentUpdates.saveNextDue(storage);
      await bridge.invokeMethod<void>('finish', outcome.toJson());
    } catch (e) {
      await bridge.invokeMethod<void>('finish', {
        'result': switch (stopReason()) {
          final String reason => 'stopped($reason)',
          null => 'error(${e.runtimeType})',
        },
      });
    } finally {
      watch.cancel();
      epg?.dispose();
      manager?.dispose();
    }
  }, (error, stack) {},
      zoneSpecification:
          ZoneSpecification(print: (self, parent, zone, line) {}));
}
