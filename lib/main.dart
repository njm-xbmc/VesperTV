import 'utils/refined_finish.dart';
import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:window_manager/window_manager.dart';

import 'services/stream_dashboard/stream_dashboard.dart';
import 'services/music/music_car.dart';
import 'services/music/music_library.dart';
import 'services/music/music_now_playing_apple.dart';
import 'services/music/music_player.dart';
import 'services/music/music_remote_keys.dart';
import 'services/music/music_server_catalog.dart';
import 'services/music_server/music_server.dart';
import 'services/mpv_tls_fallback.dart';
import 'services/youtube_streams.dart';
import 'services/music/music_sound.dart';
import 'services/music/ytm_account.dart';
import 'services/music/ytm_client.dart';
import 'services/music/ytm_library.dart';
import 'services/music/ytm_link.dart';
import 'screens/music/music_now_playing.dart';
import 'screens/music/music_screen.dart';
import 'screens/music/music_settings_screen.dart';
import 'screens/catalog_sync_prompt_screen.dart';
import 'screens/catalog_sync_screen.dart';
import 'screens/desktop_player_screen.dart';
import 'services/aether/hdr_streams.dart' show AtmosTitles, HdrChannels;
import 'services/aether/player_engine.dart';
import 'services/desktop_mini_player.dart';
import 'services/desktop_tray.dart';
import 'services/desktop_window.dart';
import 'screens/player_screen.dart';
import 'screens/remote_button_actions.dart';
import 'screens/settings/add_playlist_screen.dart';
import 'screens/tv_home_screen.dart';
import 'screens/home_screen.dart';
import 'screens/archive_screen.dart';
import 'screens/sports_screen.dart';
import 'screens/welcome_add_playlist_screen.dart';
import 'b2b/b2b_panel.dart';
import 'b2b/b2b_screens.dart';
import 'b2b/source_priority.dart';
import 'screens/walkthrough/first_time_screen.dart';
import 'screens/walkthrough/walkthrough_coach.dart';
import 'screens/walkthrough/walkthrough_screen.dart';
import 'screens/walkthrough/walkthrough_store.dart';
import 'screens/from_another_device_screen.dart';
import 'screens/startup_profile_screen.dart';
import 'services/app_log.dart';
import 'services/app_storage.dart';
import 'services/audio_track_preferences.dart';
import 'services/apple_tv_comeback.dart'
    show AppleTvComeback, appleTvRelaunchDue;
import 'services/apple_tv_menu.dart';
import 'services/apple_tv_render_size.dart';
import 'services/apple_tv_storage.dart';
import 'services/held_ok_repeat.dart';
import 'services/app_exit.dart';
import 'services/remote_assist/assist_host.dart';
import 'services/remote_buttons.dart';
import 'services/channel_numbers.dart';
import 'services/startup_jobs.dart';
import 'services/streaming_sort_job.dart';
import 'services/watch_providers.dart';
import 'services/user_activity.dart';
import 'services/key_flood_log.dart';
import 'services/startup_quiet.dart';
import 'services/launcher_channels.dart';
import 'services/launcher_search.dart';
import 'services/sync_link.dart';
import 'screens/settings/sync_screen.dart' show openSyncLink;
import 'screens/launcher_open.dart';
import 'services/app_preferences.dart';
import 'services/archive_posters.dart';
import 'services/dispatcharr.dart';
import 'services/tuliprox.dart';
import 'services/app_front.dart';
import 'services/tv_pip.dart';
import 'services/stream_badges.dart';
import 'services/my_live_styles.dart';
import 'services/catalog_database.dart';
import 'services/cloud_sync_service.dart';
import 'services/box_in_use.dart';
import 'services/content_updates.dart';
import 'services/device_defaults.dart';
import 'services/device_memory_service.dart';
import 'services/extra_root_certs.dart';
import 'services/external_player.dart';
import 'services/epg_service.dart';
import 'services/parental_pin.dart';
import 'services/persistent_image_cache.dart';
import 'models/sports.dart';
import 'services/playback_service.dart';
import 'services/player_user_agent.dart';
import 'services/guide_key.dart';
import 'services/profile_gate.dart';
import 'services/archive_ready_watch.dart';
import 'services/catchup_resume.dart';
import 'services/real_4k_channels.dart';
import 'services/recording_service.dart';
import 'services/sleep_timer.dart';
import 'services/sports_channel_library.dart';
import 'services/watch_game_offer.dart';
import 'services/sports_channel_matcher.dart';
import 'services/sports_service.dart';
import 'models/channel.dart';
import 'widgets/remote_assist_banner.dart';
import 'widgets/recording_conflict_dialog.dart';
import 'widgets/sleep_timer_picker.dart';
import 'widgets/tv_canvas.dart';
import 'services/ci_tour.dart';
import 'services/playlist_manager.dart';
import 'services/playlists_here.dart';
import 'services/playlist_session.dart';
import 'services/storage_service.dart';
import 'services/game_reminders.dart';
import 'services/programme_reminders.dart';
import 'widgets/programme_reminder_overlay.dart';
import 'widgets/provider_expiry_overlay.dart';
import 'services/goals_alerts.dart';
import 'services/episode_alert_lookup.dart';
import 'services/episode_alerts.dart';
import 'services/episode_alerts_background.dart';
import 'services/sports_phone_notifications.dart';
import 'services/sports_goal_background.dart' show sportsGoalBackgroundMain;
import 'widgets/game_reminder_overlay.dart';
import 'widgets/goals_alert_overlay.dart';
import 'widgets/top_notice_overlay.dart';
import 'widgets/vpn_helper_prompt.dart';
import 'widgets/channel_number_overlay.dart';
import 'widgets/native_video_hole.dart';
import 'services/viewer_profile_service.dart';
import 'models/cyberpunk_palette.dart';
import 'utils/app_store.dart';
import 'utils/constants.dart';
import 'utils/startup_routes.dart';
import 'utils/route_observer.dart';
import 'utils/splash_greeting.dart';
import 'utils/tv_theme.dart';
import 'widgets/desktop_live_resume_hint.dart';
import 'widgets/live_resume_hint.dart';
import 'widgets/splash_scene.dart';
import 'l10n/l10n.dart';
import 'services/archive_playback_preferences.dart';
import 'services/archive_service.dart';
import 'services/hub_iptv_sources.dart';
import 'services/backup_service.dart';
import 'services/tracker_sync.dart';
import 'services/silo_api.dart';
import 'services/apple_tv_remote.dart';
import 'services/watch_tracker.dart';
import 'services/perf_diagnostics.dart';
import 'services/db_waits.dart';
import 'services/desktop_live_recovery.dart';
import 'services/desktop_audio.dart';
import 'services/desktop_player_control.dart';
import 'services/desktop_back_key.dart';
import 'services/desktop_stream_setup.dart';
import 'services/subtitle_delay.dart';
import 'services/vesper_ai/mcp_bridge.dart';
import 'services/play_on_tv/play_on_tv.dart';
import 'screens/play_on_tv/play_on_tv_host.dart';
import 'screens/vesper_remote/remote_tv_host.dart';
import 'screens/vesper_remote/remote_launch.dart';
import 'screens/vesper_remote/remote_shortcut.dart';
import 'screens/vesper_remote/vesper_remote_screen.dart';
import 'services/hub_remote.dart';
import 'services/vesper_ai/vesper_ai.dart';
import 'services/vesper_ai/vesper_tools.dart';
import 'services/vesper_ai/voice_input.dart';
import 'services/vesper_ai/watch_list.dart';
import 'services/vesper_ai/voice_key.dart';
import 'services/usenet_streams.dart';
import 'screens/vesper_ai/vesper_bubble.dart';
import 'screens/vesper_ai/vesper_host.dart';
import 'screens/vesper_ai/vesper_hub.dart';
import 'screens/vesper_ai/vesper_panel.dart';
import 'utils/desktop_platform.dart';
import 'services/connection_check.dart';
import 'utils/alpha_build.dart';
import 'services/playlist_dns.dart';
import 'services/playlist_wireguard.dart';
import 'widgets/wireguard_down_dialog.dart';
import 'services/news/news_service.dart';
import 'widgets/breaking_news_overlay.dart';
import 'services/app_purchase.dart';
import 'services/app_reset.dart';
import 'screens/purchase/paywall_screen.dart';

@pragma('vm:entry-point')
void sportsPhoneGoalMain() => sportsGoalBackgroundMain();

// AppLog keeps print/errors for Settings > Send log; the binding must be
// initialized inside its zone (same zone as runApp).
Future<void> main() => AppLog.capture(_main, setup: _launchSetup);

/// Before anything opens a file: Settings > Help > Reset VesperTV's erase
/// (computers, iPhone, Apple TV; services/app_reset.dart), then on Apple TV
/// the writable folders and settings storage (services/apple_tv_storage.dart).
Future<void> _launchSetup() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppReset.wipeIfMarked();
  if (isAppleTv) await AppleTvStorage.install();
}

Future<void> _main() async {
  PerfDiagnostics.markLaunch();
  WidgetsFlutterBinding.ensureInitialized();
  // B2B: the panel's address first, so files and links come from it.
  await B2BPanel.instance.load();
  // sqflite's "database has been locked for 10 s" warning, once per waiting
  // call, counted instead: one `DbLocks:` line per 10 s (LOG-QTEEMX: a flood
  // filled Send log and hid the launch). Before the first database opens.
  DbLockWarnings.install();
  // sqflite on Android runs EVERY database (guide, catalog, Media Hub cache and
  // the image cache's metadata) on ONE worker thread. A long query on a big
  // guide (Sports Trak's channel search) then froze all of them: blank logos,
  // posters and Home cards, 1,000+ "database locked for 10 s" warnings (Shield
  // user, LOG-K2RDQM). With several workers different databases run side by
  // side; one database's own queries stay in order (plugin contract). Must run
  // before the first database opens.
  if (Platform.isAndroid) {
    try {
      await const MethodChannel('com.tekartik.sqflite')
          .invokeMethod<void>('options', {'androidThreadCount': 4});
      debugPrint('Sqflite: 4 database worker threads');
    } catch (e) {
      debugPrint('Sqflite: thread count not set: $e');
    }
    // Android 7.0 lacks Let's Encrypt's roots: blank logos / posters there.
    await ExtraRootCerts.installIfNeeded();
    // Whether this APK carries the usenet engine (Media Hub usenet streams;
    // never in an App Store build).
    if (!kAppStoreBinary) unawaited(UsenetStreams.instance.init());
  }
  // Plain `sqflite` has no Windows/Linux implementation at all — confirmed
  // via .flutter-plugins-dependencies: sqflite_android/sqflite_darwin exist
  // for the platforms this app already shipped on, nothing for
  // windows/linux. sqflite_common_ffi's FFI-based factory is the standard
  // swap for those two desktop platforms; Android/iOS/macOS keep using
  // plain sqflite's own already-proven native implementation untouched.
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  if (isAppleTv) {
    // The Siri Remote's click never repeats: without this no hold OK opens.
    HeldOkRepeat.install();
    // media_kit picks libmpv's file by Platform.operatingSystem and has no
    // 'tvos' entry: give it the iOS framework path. If libmpv is missing,
    // Apple TV keeps Apple's player (usesMediaKit stays false).
    try {
      MediaKit.ensureInitialized(libmpv: 'Mpv.framework/Mpv');
      appleTvMediaKitReady = true;
      debugPrint('MediaKit: libmpv loaded on Apple TV');
    } catch (e) {
      debugPrint('MediaKit: no libmpv on Apple TV, Apple player instead: $e');
    }
  } else if (usesMediaKit) {
    // Only ever used by DesktopPlayerScreen — see its own doc comment and
    // pubspec.yaml's media_kit comment. Every other platform keeps using
    // video_player_hdr exclusively and never touches this at all. macOS
    // keeps plain sqflite (native there) but plays through media_kit too.
    MediaKit.ensureInitialized();
  }
  if (isDesktop) {
    // See pubspec.yaml's window_manager comment — maximizing a plain
    // window left the title bar and taskbar visible ("only like 98%"), so
    // the default is real full screen with no title bar, TV-style. Users
    // asked for a resizable window too (half screen): the sidebar's
    // Windowed row, remembered — DesktopWindow creates the window directly
    // in the saved mode, so there's no windowed-then-fullscreen flash.
    await DesktopWindow.init(await SharedPreferences.getInstance());
  }
  // Before runApp so the splash text is already in the right language.
  // Read straight from SharedPreferences: StorageService isn't up yet.
  try {
    final prefs = await SharedPreferences.getInstance();
    // Apple TV: the Siri Remote's touch surface (a no-op elsewhere).
    AppleTvRemote.apply(prefs.getString(AppConstants.keyAppleTvTouch));
    AppleTvMenu.listen();
    AppleTvRenderSize.miniPlayer = () => DesktopMiniPlayer.instance.player;
    // Apple TV only (dev-notes/apple-tv.md): computers / iPhone keep their
    // menus' frost while the preview plays.
    GlassBlur.movingVideo = () {
      if (!isAppleTv) return false;
      final p = DesktopMiniPlayer.instance.player;
      return p != null && p.state.playing && !AppleTvRenderSize.isCovered(p);
    };
    await L10n.apply(prefs.getString(AppConstants.keyLanguage) ?? 'auto');
    await SplashGreeting.pickNext(prefs);
  } catch (_) {
    await L10n.apply('auto');
  }
  await _configureImageCache();
  // See persistent_image_cache.dart's doc comment — the package default
  // stores cached poster/logo *files* in OS-reclaimable storage while its
  // own cache index lives somewhere persistent, so they can (and on a
  // real box, confirmed do) drift out of sync: every poster re-fetches
  // from scratch on a cold start, not just the first one ever.
  CachedNetworkImageProvider.defaultCacheManager = persistentImageCacheManager;
  // Apple TV: drawn on an Android TV box's 960x540 canvas (TvCanvas).
  runApp(isAppleTv ? const TvCanvas(child: NoxIptvApp()) : const NoxIptvApp());
  // tvOS workflow only (a build constant): walks the app for screenshots.
  if (CiTour.enabled) unawaited(CiTour.run());
}

/// Flutter's default ImageCache holds up to 1000 decoded images / ~100MB —
/// fine on a phone, but on a memory-constrained box (some Firesticks have
/// as little as ~1.7GB total RAM) that alone can be enough to trigger a
/// device-wide low-memory kill cascade while browsing a large catalog, even
/// with cacheWidth/cacheHeight shrinking each individual decoded image (see
/// PosterCard/channel_list_tile).
///
/// This used to be one fixed number for every device — confirmed as the
/// wrong model: a Firestick with almost no memory headroom and a Formuler
/// box with plenty both got the exact same ceiling, when what they can
/// each actually spare is very different. Native Android image loaders
/// (Glide, the de facto standard) size their own cache off
/// `ActivityManager.isLowRamDevice()`/`getMemoryInfo()` for exactly this
/// reason — this queries the same real device info (via MainActivity.kt,
/// since Flutter has no built-in way to ask this) and scales the ceiling
/// to what *this* device can actually spare, instead of guessing one
/// number for all of them. Falls back to the old conservative constant
/// (100MB) if the query fails for any reason (non-Android platform,
/// unexpected native exception) — never guesses generous under
/// uncertainty.
Future<void> _configureImageCache() async {
  final info = await DeviceMemoryService.getMemoryInfo();
  final int maxBytes;
  if (info == null || info.isLowRamDevice || info.totalMemGB < 2.0) {
    maxBytes =
        100 << 20; // 100MB — the tier this session already validated as stable
  } else if (info.totalMemGB < 3.0) {
    maxBytes = 175 << 20;
  } else if (info.totalMemGB < 4.0) {
    maxBytes = 250 << 20;
  } else {
    // Was 350MB — bumped after confirming on real hardware that the
    // adaptive ceiling (introduced this same version) was noticeably
    // faster than the old fixed 100MB but still not quite instant on a
    // device with real headroom to spare.
    maxBytes = 500 << 20;
  }
  // The image *count* isn't the real lever — at ~300KB per decoded poster
  // (see PosterCard's cacheWidth/cacheHeight), maxBytes above is reached
  // long before any sane count limit would matter. Set high enough that
  // it's never the actual constraint, so maxBytes is the one true ceiling.
  PaintingBinding.instance.imageCache.maximumSize = 2000;
  PaintingBinding.instance.imageCache.maximumSizeBytes = maxBytes;
}

/// Root widget. Bootstraps [StorageService], [PlaylistManager], and
/// [EpgService] before building the [MaterialApp] so every provider handed
/// down the tree already has its persisted settings/cache loaded — no
/// "waiting for provider" states inside the UI.
class NoxIptvApp extends StatefulWidget {
  const NoxIptvApp({super.key});

  @override
  State<NoxIptvApp> createState() => _NoxIptvAppState();
}

class _NoxIptvAppState extends State<NoxIptvApp>
    with WindowListener {
  late final StorageService _storage;
  late final CatalogDatabase _catalogDb;
  late final AppPreferences _preferences;
  late final PlaylistManager _playlistManager;
  late final EpgService _epgService;
  late final PlaybackService _playbackService;
  late final ViewerProfileService _viewerProfileService;
  late final ParentalPin _parentalPin;
  late final ArchiveService _archiveService;
  AppLifecycleListener? _musicServerLifecycle;
  late final CloudSyncService _cloudSync;
  AppLifecycleListener? _syncLifecycle;
  AppLifecycleListener? _vesperLifecycle;
  AppLifecycleListener? _playOnTvLifecycle;
  AppLifecycleListener? _launcherLifecycle;
  AppLifecycleListener? _comebackLifecycle;
  bool _ready = false;

  /// Vesper Remote's shortcut started this launch (Android): the remote page
  /// alone, nothing else started (see [_remoteOnlyLaunch]). This launch only:
  /// never saved, Open on never touched.
  bool _remoteOnly = false;
  AppLifecycleListener? _remoteOnlyLifecycle;

  /// A remote shortcut tapped before the app was ready (the splash, Who's
  /// watching?): the page opens once it is.
  bool _remotePending = false;

  /// Black over the app while the launch / a warm return opens the last
  /// channel full screen: the TV home showed for a moment first, TiviMate
  /// goes straight to the channel (owner, 2026-11-19). Dropped once the
  /// player is pushed ([_dropResumeCover]), or after 8 s whatever happens.
  final _resumeCover = ValueNotifier<bool>(false);

  /// The Startup choice will open the last channel full screen: Android (the
  /// launch and a warm return), and the media_kit player (Apple TV,
  /// computers, iPhone) at [launch] only: it has no warm exit, and a computer
  /// quits after AppExit.beforeWarm.
  /// Launch with profiles selector as this device applies it: with one
  /// profile shown here (Profiles on this device) there is nothing to
  /// choose, so no Who's watching (a locked profile still asks: its own
  /// check, `lockActive`). Every reader of the setting goes through this,
  /// [ProfileGate] too.
  bool get _launchWithProfiles =>
      profileSelectorApplies(
          _preferences.launchWithProfiles, _viewerProfileService);

  /// This launch came back from a play in another app ([ExternalPlayer
  /// .takeColdReturn]): no channel resumes over the title the viewer just
  /// watched.
  bool _backFromExternal = false;

  bool _fullscreenResumePlanned({bool launch = false}) =>
      // media_kit: Apple TV only for now (box test 2026-11-28); computers
      // and iPhone keep the resume after the live lists until tried there.
      (Platform.isAndroid || (launch && isAppleTv)) &&
      !_backFromExternal &&
      !_launchWithProfiles &&
      _profileSelection == null &&
      !_preferences.sportsMode &&
      !_preferences.hideLiveTv &&
      _preferences.effectiveStartSection == 'tv' &&
      _storage.getResumeLastChannelAtStartup() &&
      _storage.getLastChannelId() != null &&
      // Live TV plays in another app: no early play, no cover (the resume
      // below shows its pill instead).
      !ExternalPlayer.takesLiveTv(_storage) &&
      // The setup walkthrough opens again where it was: no channel over it.
      !WalkthroughScreen.hasProgress(_storage);

  /// Read at launch for the early resume (then not again after the UI).
  bool _historyReadEarly = false;

  /// The launch's last channel, started before the TV home's first build.
  ({Channel channel, Future<void> started})? _earlyResume;

  /// A notification or a launcher card (Apple TV: a Top Shelf item) opened
  /// the app: it opens that, not the last channel.
  Future<bool> _openedFromOutside() async =>
      (Platform.isAndroid &&
          (await _episodeBackground?.pendingTap == true ||
              await _sportsNotifications?.pendingTap == true ||
              _episodeNotificationOpened)) ||
      await LauncherChannels.instance.hasPendingLink ||
      LauncherChannels.instance.openedRecently;

  /// V-Musik plays already: Android Auto kept it going while the app was
  /// closed, or it went on behind a warm exit. Nothing starts a channel over
  /// it (a channel pauses the music).
  Future<bool> _musicPlaying() async =>
      !kAppStoreBinary &&
      Platform.isAndroid &&
      MusicPlayer.supported &&
      await MusicCar.musicPlaying();

  /// Send log: the launch's resume, step by step, with the time since
  /// launch (`StartupResume: +1234ms ...`). Channel ids only, never links.
  static void _startupLog(String what) =>
      debugPrint('StartupResume: +${PerfDiagnostics.sinceLaunchMs}ms $what');

  /// Why [_fullscreenResumePlanned] is false at launch (first reason).
  String _whyNoFullscreenPlan() {
    if (!(Platform.isAndroid || isAppleTv)) {
      return usesMediaKit
          ? 'early resume is Apple TV only: after the live lists'
          : 'not this player';
    }
    if (_launchWithProfiles || _profileSelection != null) {
      return "Who's watching first";
    }
    if (_preferences.sportsMode) return 'Sports Mode';
    if (_preferences.hideLiveTv) return 'Live TV hidden';
    if (WalkthroughScreen.hasProgress(_storage)) return 'setup walkthrough';
    if (_preferences.effectiveStartSection != 'tv') {
      return 'Open on ${_preferences.effectiveStartSection}';
    }
    if (!_storage.getResumeLastChannelAtStartup()) {
      return 'Resume last channel in full screen is off';
    }
    if (_storage.getLastChannelId() == null) return 'no last channel';
    return '?';
  }

  void _coverForResume({bool launch = false}) {
    if (!_fullscreenResumePlanned(launch: launch)) return;
    _resumeCover.value = true;
    Future<void>.delayed(const Duration(seconds: 8), _dropResumeCover);
  }

  /// After the frame that builds the player, so the home never shows.
  void _dropResumeCover() {
    if (!_resumeCover.value) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resumeCover.value = false;
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  Completer<void>? _profileSelection;

  /// A warm return landed on Who's watching (with the startup selector on,
  /// Back at the root goes there before leaving): the Startup resume
  /// choice runs once a viewer is picked, like a cold start. Nothing ran it
  /// before (owner, LOG-4HACGG).
  bool _resumeAfterSelection = false;

  /// Back at the root opened Who's watching from this viewer
  /// ([_returnToProfiles]): picking them again resumes their channel.
  String? _resumeIfViewer;

  Future<void> _finishProfileSelection() async {
    final selection = _profileSelection;
    // The app is built again from its first route: Startup > Open on
    // applies to this pick too (a no-op before the first one).
    _startupRoutes.reopen(_storage);
    setState(() => _profileSelection = null);
    // The application Navigator must exist before startup playback can push.
    await WidgetsBinding.instance.endOfFrame;
    if (selection != null && !selection.isCompleted) selection.complete();
    // A remote shortcut tapped while Who's watching? showed.
    if (_remotePending) _openRemoteFromShortcut();
    final sameViewer = _resumeIfViewer != null &&
        _resumeIfViewer == _storage.getActiveViewerId();
    final resume = _resumeAfterSelection || sameViewer;
    _resumeAfterSelection = false;
    _resumeIfViewer = null;
    if (resume && mounted) {
      if (sameViewer) debugPrint('Resume: same viewer picked again');
      unawaited(_autoResumeLastChannel());
    }
    unawaited(_episodeBackground?.openPending());
    unawaited(_sportsNotifications?.openPending());
    unawaited(LauncherChannels.instance.openPending());
    unawaited(SyncLinks.instance.openPending());
    unawaited(YtmLinks.instance.openPending());
  }

  /// Vesper AI (Settings > Vesper AI): the remote's voice button when it is
  /// on, and Settings' "teach the button" listener first ([VoiceKey]).
  bool _onVoiceKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    // A learned remote button (Remote buttons) wins, and Settings' learn
    // mode there takes every key.
    if (RemoteButtons.instance.learning != null ||
        RemoteButtons.instance.owns(event)) {
      return false;
    }
    final learn = VoiceKey.learning;
    if (learn != null && learn(event)) return true;
    if (!_ready || _profileSelection != null) return false;
    if (!_storage.getAiVoiceButton()) return false;
    if (!VoiceKey.isVoice(event, learned: _storage.getAiLearnedKey())) {
      return false;
    }
    _openVesper();
    return true;
  }

  void _openVesper({bool listen = true, String? text}) {
    final nav = _navigatorKey.currentState;
    if (nav == null || !_ready || _profileSelection != null) return;
    unawaited(showVesperPanel(nav, listen: listen, text: text));
  }

  /// The remote's Guide button, anywhere in the app ([GuideKey]).
  bool _onGuideKey(KeyEvent event) {
    // Music only: no live guide to open.
    if (AppPreferences.musicOnly) return false;
    final buttons = RemoteButtons.instance;
    if (buttons.learning != null || buttons.owns(event)) return false;
    return GuideKey.handle(event,
        navigator: _ready && _profileSelection == null
            ? _navigatorKey.currentState
            : null);
  }

  /// Back at the root with the startup selector on (see [ProfileGate]):
  /// the current viewer's playback stops and Who's watching replaces the
  /// app; picking a viewer rebuilds it on the TV root.
  Future<void> _returnToProfiles() async {
    if (!_ready || _profileSelection != null) return;
    // Picking the same viewer again resumes their channel (Startup choice);
    // another viewer starts fresh (owner, 2026-11-08).
    _resumeIfViewer = _storage.getActiveViewerId();
    // A locked profile asks its PIN again from Who's watching.
    _viewerProfileService.lockActive();
    if (usesMediaKit) {
      DesktopMiniPlayer.instance.clear();
    } else {
      await _playbackService.stop();
    }
    if (!mounted) return;
    setState(() => _profileSelection = Completer<void>());
  }

  /// When VesperTV went off screen (Home button, another app, minimised):
  /// a locked profile asks its PIN again once it was away long enough
  /// ([profileRelockDue], Settings > Profiles & startup).
  DateTime? _leftAt;
  AppLifecycleListener? _lockLifecycle;

  /// Back on screen: a locked profile in use away past the chosen time
  /// goes behind Who's watching. Runs before the warm-return resume
  /// (registered first), which then waits for the pick.
  /// Apple: V-Musik plays from this profile's V-Musik server in Media Hub
  /// (a box or computer sharing its V-Musik), or has none.
  /// Search's catalog indexes (seconds on a big catalog on a stick): not
  /// while the launch's work (PerfDiagnostics' jobs) or a guide update runs,
  /// a minute later instead. The owner's first search 40 s after a launch
  /// built them on top of that work: an 8.5 s search (LOG-XDMFCK).
  void _buildCatalogIndexesWhenIdle([int waited = 0, int held = 0]) {
    // Ten minutes at most: a job that never ends must not leave Search
    // without its indexes.
    if ((PerfDiagnostics.activeJobs.isNotEmpty ||
            StartupJobs.launching ||
            _epgService.isLoading) &&
        waited < 10) {
      unawaited(Future<void>.delayed(const Duration(minutes: 1),
          () => _buildCatalogIndexesWhenIdle(waited + 1, held)));
      return;
    }
    // The remote in use (Search, the guide): when it rests, half an hour at
    // most. A build in the viewer's hands is what stutters.
    if (UserActivity.holdBuild(held)) {
      unawaited(Future<void>.delayed(const Duration(seconds: 30),
          () => _buildCatalogIndexesWhenIdle(waited, held + 1)));
      return;
    }
    unawaited(StartupJobs.run('searchIndex', _catalogDb.buildSearchIndexes));
  }

  void _useMusicServer() {
    final source = _archiveService.musicServer;
    final login = source?.server;
    final before = ServerMusicCatalog.active;
    // Turned off or removed in Media Hub: its music stops with it (its tab
    // is gone, nothing would show what plays).
    if (before != null && (source == null || login == null)) {
      unawaited(MusicPlayer.instance.stop());
    }
    ServerMusicCatalog.use(source == null || login == null
        ? null
        : ServerMusicCatalog(
            base: source.manifestUrl.split('#').first,
            token: login.token,
            others: login.addresses,
            // The box named another address (Tailscale): kept with the
            // source for the next launch.
            onAddresses: (others) => unawaited(_archiveService
                .setMusicServerAddresses(source.manifestUrl, others)),
            // Its other addresses are only used once they prove to be it.
            serverId: login.serverId,
            proves: login.proves,
            onIdentity: (id, proves) => unawaited(
                _archiveService.updateMusicServer(source.manifestUrl,
                    serverId: id, proves: proves)),
            name: source.name,
            deviceId: login.deviceId,
          ));
  }

  /// A locked profile has been away long enough to ask its PIN again, and
  /// [_relockIfDue] hasn't run yet.
  bool get _relockPending {
    final left = _leftAt;
    final active = _viewerProfileService.active;
    return left != null &&
        active.isLocked &&
        // As lockActive: a restricted profile never asks again.
        !active.isRestricted &&
        profileRelockDue(
            DateTime.now().difference(left), _preferences.profileRelockMinutes);
  }

  void _relockIfDue() {
    // A link held for [_relockPending] opens now unless Who's watching came
    // up (its pick opens it): every early return below would keep it.
    if (!_relockNow()) unawaited(LauncherChannels.instance.openPending());
  }

  /// True when Who's watching was brought up.
  bool _relockNow() {
    final left = _leftAt;
    _leftAt = null;
    if (left == null || !_ready || _profileSelection != null) return false;
    final away = DateTime.now().difference(left);
    // Groups the PIN opened lock again on the same clock as profiles
    // (Settings > Profiles & startup > Lock profiles again).
    if (_playlistManager.hasOpenedGroupLocks &&
        profileRelockDue(away, _preferences.profileRelockMinutes)) {
      _playlistManager.closeGroupLocks();
      unawaited(_stopLockedChannel());
    }
    if (!_viewerProfileService.active.isLocked) return false;
    if (!profileRelockDue(away, _preferences.profileRelockMinutes)) {
      return false;
    }
    if (!_viewerProfileService.lockActive()) return false;
    debugPrint("ProfileLock: back after ${away.inSeconds} s, Who's watching");
    _resumeIfViewer = _storage.getActiveViewerId();
    // Set at once: the warm return (AppExit.afterWarm) reads it next.
    final selection = Completer<void>();
    _profileSelection = selection;
    unawaited(() async {
      if (usesMediaKit) {
        DesktopMiniPlayer.instance.clear();
      } else {
        await _playbackService.stop();
      }
      if (mounted && _profileSelection == selection) setState(() {});
    }());
    return true;
  }

  /// Apple TV: when the app went off screen, and whether Menu took it there
  /// (the viewer left it), for [_relaunchIfDue].
  DateTime? _hiddenAt;
  DateTime? _menuLeftAt;
  AppLifecycleListener? _relaunchLifecycle;

  /// One frame without the application (its Navigator and every page go),
  /// then built again from its first route like a launch.
  bool _relaunching = false;

  /// Menu took the viewer out and the app was built again from its first
  /// route at once ([_relaunchOnLeave]): back on screen, only the Startup
  /// resume choice is left.
  bool _relaunchedOnLeave = false;

  /// Apple TV, Menu leaves the app: the start page (Startup > Open on) is
  /// built now, while the app is still on screen, so the picture tvOS keeps
  /// of it and shows on the way back is that page. Built on the way back
  /// (1064), the guide showed first and Home replaced it (owner, 1069: "It
  /// shows the main tab then switch to home"). The guide's preview stops
  /// now; the Startup resume choice waits for the return.
  void _relaunchOnLeave() {
    _menuLeftAt = DateTime.now();
    if (!_ready ||
        _profileSelection != null ||
        _relaunching ||
        _launchWithProfiles) {
      return;
    }
    debugPrint('Relaunch: Menu left the app: built again from '
        '${_preferences.effectiveStartSection} now, the resume waits for the '
        'return');
    DesktopMiniPlayer.instance.clear();
    _startupRoutes.reopen(_storage);
    _relaunchedOnLeave = true;
    setState(() => _relaunching = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _relaunching = false);
    });
  }

  /// Apple TV, back on screen: after Menu took the viewer out of the app,
  /// or after [appleTvRelaunchAfter] away, it opens like a launch: Startup >
  /// Open on (or Who's watching first when Launch with profiles selector
  /// is on) and the Startup resume choice. A short trip out (the TV button,
  /// Control Center) comes back where it was.
  void _relaunchIfDue() {
    final at = _hiddenAt;
    final menuAt = _menuLeftAt;
    _hiddenAt = null;
    _menuLeftAt = null;
    if (_relaunchedOnLeave) {
      _relaunchedOnLeave = false;
      debugPrint('Relaunch: back after Menu: the start page is up, Startup '
          'resume now');
      WidgetsBinding.instance
          .addPostFrameCallback((_) => unawaited(_autoResumeLastChannel()));
      return;
    }
    if (at == null || !_ready || _profileSelection != null || _relaunching) {
      return;
    }
    final now = DateTime.now();
    final away = now.difference(at);
    final (:due, :byMenu) =
        appleTvRelaunchDue(hiddenAt: at, backAt: now, menuLeftAt: menuAt);
    if (!due) return;
    debugPrint('Relaunch: back after ${away.inSeconds} s '
        '(${byMenu ? 'left with Menu' : 'away a long time'}): opens like a '
        'launch (${_launchWithProfiles ? "Who's watching, then " : ''}'
        '${_preferences.effectiveStartSection})');
    if (_launchWithProfiles) {
      unawaited(_returnToProfiles());
      return;
    }
    DesktopMiniPlayer.instance.clear();
    _startupRoutes.reopen(_storage);
    setState(() => _relaunching = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _relaunching = false);
      WidgetsBinding.instance
          .addPostFrameCallback((_) => unawaited(_autoResumeLastChannel()));
    });
  }

  final _startupRoutes = StartupRoutes();
  GameReminders? _gameReminders;
  ProgrammeReminders? _programmeReminders;
  GoalsAlerts? _goalsAlerts;
  EpisodeAlerts? _episodeAlerts;
  EpisodeAlertsBackground? _episodeBackground;
  SportsPhoneNotifications? _sportsNotifications;
  bool _episodeNotificationOpened = false;

  /// True while [PlaylistManager.runFullCatalogSync] is blocking the
  /// launch — see [CatalogSyncScreen] and [_bootstrap] for the whole
  /// "a few times a week, not every launch" reasoning.
  bool _syncing = false;

  /// Completed by Back on [CatalogSyncScreen]: stop waiting for the sync.
  Completer<void>? _syncSkip;

  void _skipSync() {
    final skip = _syncSkip;
    if (skip != null && !skip.isCompleted) {
      debugPrint('CatalogSync: Back, updating in the background');
      skip.complete();
    }
  }

  /// True while waiting on [CatalogSyncPromptScreen]'s Yes/No answer — a
  /// full sync is a multi-minute, server-round-trip-per-category action
  /// triggered automatically (a stale timestamp), not a direct user tap,
  /// so it asks first rather than just barging into it.
  bool _syncPromptPending = false;
  Completer<bool>? _syncPromptCompleter;

  Future<bool> _confirmAutoSync() {
    final completer = Completer<bool>();
    _syncPromptCompleter = completer;
    if (mounted) setState(() => _syncPromptPending = true);
    return completer.future;
  }

  void _respondToSyncPrompt(bool confirmed) {
    if (mounted) setState(() => _syncPromptPending = false);
    _syncPromptCompleter?.complete(confirmed);
    _syncPromptCompleter = null;
  }

  /// True while waiting on [WelcomeAddPlaylistScreen]'s answer — shown once,
  /// right after [PlaylistManager.init] confirms a brand-new install has
  /// zero playlists configured, since nothing else in the app hints that
  /// content lives behind Settings > Playlist Manager rather than just
  /// showing up on its own.
  bool _newUserPromptPending = false;
  Completer<WelcomeChoice>? _newUserPromptCompleter;

  /// Set from [WelcomeAddPlaylistScreen]'s answer, consumed once `_ready`
  /// flips true (see `_buildReadyContent`'s `build` doc comment below) —
  /// can't just push [AddPlaylistScreen] / [FromAnotherDeviceScreen]
  /// directly from the prompt itself, since the real `MaterialApp`/
  /// `Navigator` this screen's bootstrap gate runs ahead of doesn't exist
  /// yet at that point.
  WelcomeChoice _welcomeChoice = WelcomeChoice.skip;

  // --- B2B panel ------------------------------------------------------------

  /// The panel's sign-in or "account ended" page is on screen.
  bool _b2bPending = false;
  B2BCheck? _b2bLocked;
  String _b2bNotice = '';
  Completer<void>? _b2bDone;

  Future<void> _b2bGate() async {
    final panel = B2BPanel.instance;
    // B2B stream score follows the viewer's Media Hub playback settings.
    SourcePriority.instance.prefs =
        () => ArchivePlaybackPreferences.read(_storage);
    await panel.load();
    if (!panel.configured) return;
    if (panel.signedIn) {
      final c = await panel.check();
      debugPrint('B2BPanel: start-up check ${c.state.name}');
      switch (c.state) {
        case B2BState.ok:
          await panel.applyPlaylist(_playlistManager, c.data);
          await panel.applyTheme(_preferences, c.data);
          await panel.applyOnDemand(_preferences, c.data);
          await panel.applyTmdbKey(_storage, c.data);
          unawaited(panel.syncVod(_archiveService, c.data));
          return;
        case B2BState.offline:
          // No answer: carry on with what this device has.
          if (_playlistManager.profiles.any(B2BPanel.isPanelPlaylist)) return;
        case B2BState.expired:
        case B2BState.blocked:
          _b2bLocked = c;
        case B2BState.signedOut:
          await panel.forget();
          await panel.removePlaylist(_playlistManager);
          await panel.removeVod(_archiveService);
          _b2bNotice = c.message;
      }
    }
    final done = Completer<void>();
    _b2bDone = done;
    if (mounted) setState(() => _b2bPending = true);
    await done.future;
    if (mounted) setState(() => _b2bPending = false);
  }

  Future<void> _b2bSignedIn(Map<String, dynamic> data) async {
    await B2BPanel.instance.applyPlaylist(_playlistManager, data);
    await B2BPanel.instance.applyTheme(_preferences, data);
    await B2BPanel.instance.applyOnDemand(_preferences, data);
    await B2BPanel.instance.applyTmdbKey(_storage, data);
    unawaited(B2BPanel.instance.syncVod(_archiveService, data));
    _b2bLocked = null;
    _b2bDone?.complete();
    _b2bDone = null;
  }

  Future<void> _b2bRetry() async {
    final c = await B2BPanel.instance.check();
    if (!mounted) return;
    if (c.state == B2BState.ok) {
      await _b2bSignedIn(c.data);
    } else if (c.state == B2BState.signedOut) {
      await _b2bSignOut(c.message);
    } else if (c.state != B2BState.offline) {
      setState(() => _b2bLocked = c);
    }
  }

  Future<void> _b2bSignOut([String notice = '']) async {
    await B2BPanel.instance.forget();
    await B2BPanel.instance.removePlaylist(_playlistManager);
    await B2BPanel.instance.removeVod(_archiveService);
    if (!mounted) return;
    setState(() {
      _b2bLocked = null;
      _b2bNotice = notice;
    });
  }

  Future<WelcomeChoice> _askNewUser() {
    final completer = Completer<WelcomeChoice>();
    _newUserPromptCompleter = completer;
    if (mounted) setState(() => _newUserPromptPending = true);
    return completer.future;
  }

  /// "First time on VesperTV?" was answered No: the usual welcome screen.
  bool _firstTimeAnswered = false;

  /// The setup walkthrough opened at launch ended (Done or Leave): the app
  /// is built again from its first route, so it opens on Startup > Open on
  /// as chosen in the walkthrough.
  void _walkthroughDone() {
    if (!mounted || !_ready || _relaunching || _profileSelection != null) {
      return;
    }
    debugPrint('Walkthrough: done, opens on '
        '${_preferences.effectiveStartSection}');
    _startupRoutes.reopen(_storage);
    setState(() => _relaunching = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _relaunching = false);
    });
  }

  /// The launch walkthrough was left part-way: no playlist yet = the usual
  /// welcome screen (Add Playlist / From another device / Skip), else as
  /// [_walkthroughDone].
  void _walkthroughLeft() {
    if (_playlistManager.profiles.isNotEmpty) {
      _walkthroughDone();
      return;
    }
    final nav = _navigatorKey.currentState;
    if (nav == null) return;
    debugPrint('Walkthrough: left with no playlist, the welcome screen');
    unawaited(nav.push(MaterialPageRoute<void>(
        builder: (context) => WelcomeAddPlaylistScreen(
            standalone: false,
            onRespond: (choice) {
              final next = switch (choice) {
                WelcomeChoice.addPlaylist => const AddPlaylistScreen(),
                WelcomeChoice.fromAnotherDevice =>
                  const FromAnotherDeviceScreen(),
                WelcomeChoice.walkthrough || WelcomeChoice.skip => null,
              };
              final navigator = Navigator.of(context);
              if (next == null) {
                navigator.pop();
              } else {
                navigator.pushReplacement(
                    MaterialPageRoute<void>(builder: (_) => next));
              }
            }))));
  }

  void _respondToNewUserPrompt(WelcomeChoice choice) {
    if (mounted) setState(() => _newUserPromptPending = false);
    _newUserPromptCompleter?.complete(choice);
    _newUserPromptCompleter = null;
  }

  /// Lets background work (the initial playlist load finishing, "Update
  /// content" finishing) show a brief toast without needing a BuildContext
  /// tied to whatever screen happens to be on top — same trick other IPTV
  /// players use for their "refresh complete" notification.
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// Lets [LiveResumeHint] push the fullscreen player back on top from
  /// its own position in the tree — it sits as a *sibling* of the
  /// Navigator (see `builder` below), deliberately, so its hold-Right
  /// gesture and reminder text work from any screen; `Navigator.of
  /// (context)` from there would find nothing, since siblings aren't
  /// ancestors.
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  final String _splashStatus = tr('Starting...');
  String? _bootstrapError;


  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onGuideKey);
    HardwareKeyboard.instance.addHandler(_onVoiceKey);
    // Remote buttons: the viewer's own button actions (Settings > Backup &
    // devices > Remote buttons), only once the app is up.
    RemoteButtons.instance
      ..isActive = (() => _ready && _profileSelection == null)
      ..install();
    // The remote's number keys change channel (when the setting is on).
    ChannelNumberKeys.instance
      ..isActive = (() => _ready && _profileSelection == null)
      ..install();
    // The remote's Play/Pause pauses V-Musik wherever it plays.
    MusicRemoteKeys.install();
    _bootstrap();
    // Windows only — a window can't be minimized while it's *in*
    // `fullScreen` mode at all (confirmed directly: the sidebar's
    // Minimize row did nothing with the single `windowManager.minimize()`
    // call this used to be), so the real sequence is exit fullscreen,
    // then minimize (see the sidebar's own onTap in tv_home_screen.dart),
    // then re-enter fullscreen here once the window actually comes back —
    // onWindowRestore is `window_manager`'s event for exactly that
    // (clicking the taskbar icon), not something tied to any specific
    // screen, so this lives at the app root rather than wherever the
    // Minimize button happens to be.
    if (isDesktop) windowManager.addListener(this);
    // Esc / Backspace = Back on a computer keyboard.
    if (isDesktop) DesktopBackKey.install(_navigatorKey);
    // The player's Sleep timer: its last minute asks "Still watching?",
    // its end stops playback ([_sleepNow]).
    SleepTimer.instance.onExpire = _sleepNow;
    SleepTimer.instance.warning.addListener(_onSleepWarning);
  }

  void _onSleepWarning() {
    if (!SleepTimer.instance.warning.value) return;
    final nav = _navigatorKey.currentState;
    if (nav == null || !_ready || _profileSelection != null) return;
    unawaited(SleepTimerPrompt.show(nav));
  }

  /// Groups locked again while one of their channels plays: playback ends
  /// and the screens close, as for the sleep timer.
  Future<void> _stopLockedChannel() async {
    // mpv: full screen, else the guide's preview (full screen takes the
    // preview's player and empties DesktopMiniPlayer.channel).
    final playing = usesMediaKit
        ? DesktopPlayerControl.current?.channel
        : _playbackService.currentChannel;
    if (playing == null || !_playlistManager.isChannelLocked(playing)) return;
    debugPrint('GroupLock: the channel playing is locked again, stopping');
    await _sleepNow();
  }

  /// The Sleep timer ran out (nobody answered "Still watching?"): full
  /// screen and any page over the guide close, then playback stops on
  /// both players. The TV's own screen saver and standby take it from
  /// there; nothing starts again by itself.
  Future<void> _sleepNow() async {
    if (!_ready) return;
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    // The full-screen player hands its channel to the guide's preview as
    // it closes: stop after that.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (usesMediaKit) {
      DesktopMiniPlayer.instance.clear();
    } else {
      await _playbackService.stop();
    }
  }

  @override
  void dispose() {
    _startupRoutes.dispose();
    final selection = _profileSelection;
    if (selection != null && !selection.isCompleted) selection.complete();
    ProfileGate.unregister();
    HardwareKeyboard.instance.removeHandler(_onGuideKey);
    HardwareKeyboard.instance.removeHandler(_onVoiceKey);
    _syncLifecycle?.dispose();
    _lockLifecycle?.dispose();
    _musicServerLifecycle?.dispose();
    _relaunchLifecycle?.dispose();
    _vesperLifecycle?.dispose();
    _playOnTvLifecycle?.dispose();
    _remoteOnlyLifecycle?.dispose();
    PlayOnTv.instance.pause();
    _launcherLifecycle?.dispose();
    _comebackLifecycle?.dispose();
    McpBridge.instance.stop();
    _gameReminders?.dispose();
    _programmeReminders?.dispose();
    _sportsNotifications?.dispose();
    _episodeBackground?.dispose();
    _episodeAlerts?.dispose();
    RecordingService.instance.prepareProgramme = null;
    _goalsAlerts?.dispose();
    SleepTimer.instance.warning.removeListener(_onSleepWarning);
    SleepTimer.instance.onExpire = null;
    if (isDesktop) windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowRestore() {
    if (isDesktop) DesktopWindow.onRestore();
  }

  @override
  void onWindowResized() => DesktopWindow.onBoundsChanged();

  @override
  void onWindowMoved() => DesktopWindow.onBoundsChanged();

  /// PlaybackService.confirmOpen: a running recording holds [channel]'s
  /// playlist's only connection — Stop recording / Cancel.
  Future<bool> _confirmOverRecording(Channel channel) async {
    final rec = RecordingService.instance
        .conflictFor(channel, _playlistManager.profiles);
    final context = _navigatorKey.currentContext;
    if (rec == null || context == null) return true;
    final stop = await showRecordingConflictDialog(context, rec);
    if (!stop) return false;
    await RecordingService.instance.stop(rec);
    // The provider needs a moment to free the connection.
    await Future<void>.delayed(const Duration(seconds: 2));
    return true;
  }

  /// A playlist's WireGuard tunnel (PlaylistWireGuard) that doesn't answer:
  /// play without it? (owner, 2026-12-04: ask). No tunnel = yes.
  Future<bool> _confirmTunnel(Channel channel, int play) async {
    if (!Platform.isAndroid) return true;
    // [play]: this play's number (PlaybackService.play counts them before
    // asking): a newer zap meanwhile = no question for this channel.
    return PlaylistWireGuard.instance
        .prepareToPlay(channel.playlistId, Uri.tryParse(channel.url),
            wanted: () => _playbackService.playGeneration == play,
            ask: (tunnel, reason) async {
              final context = _navigatorKey.currentContext;
              if (context == null) return false;
              return showWireGuardDownDialog(context, tunnel, reason);
            });
  }

  /// A download using this account's last connection lets go first.
  Future<bool> _confirmOpen(Channel channel) async {
    final play = _playbackService.playGeneration;
    if (!await _confirmOverRecording(channel)) return false;
    if (!await _confirmTunnel(channel, play)) return false;
    await RecordingService.instance.yieldConnection(channel);
    return true;
  }

  Future<String?> _recordingTapUrl(Channel channel) =>
      RecordingService.instance.playbackUrl(channel);

  /// Downloads slow down while something plays from the network, and give
  /// the player its account's connection (RecordingService.playerChanged).
  void _reportPlayback() {
    final c = _playbackService.currentChannel;
    final rs = RecordingService.instance;
    final network = c != null &&
        !Channel.isRecordingId(c.rawId) &&
        c.url.startsWith('http') &&
        rs.recordingOf(c) == null;
    final account =
        c != null && _playlistManager.profiles.any((p) => p.id == c.playlistId)
            ? c.playlistId
            : '';
    rs.playerChanged(playing: network, account: account);
  }

  Future<void> _prepareProgrammeRecording(RecordingEntry entry) async {
    if (!mounted ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    final channel = _playbackService.currentChannel;
    if (channel == null ||
        channel.id != entry.channelId ||
        channel.transientPlayback) {
      return;
    }
    final viewer = _storage.getActiveViewerId();
    await _playbackService.handOverScheduledRecording(channel, () async {
      await RecordingService.instance.waitStarted(entry);
      await RecordingService.instance.refreshStatus();
    },
        canResume: () =>
            mounted &&
            _storage.getActiveViewerId() == viewer &&
            WidgetsBinding.instance.lifecycleState ==
                AppLifecycleState.resumed);
  }

  /// Settings > Sports Trak > Watch game button: a reminded game is about
  /// to start, so the player shows a Watch game pill (Up from the player
  /// bar, OK switches; never by itself, owner 1.0.51) for the channel Sports
  /// Trak would pick first (saved pick / added source / best match). No
  /// match = no pill.
  Future<void> _offerStartingGame(GameReminder reminder) async {
    final split = reminder.key.indexOf(':');
    if (split <= 0) return;
    final league = sportsLeagueById(reminder.key.substring(0, split));
    final id = reminder.key.substring(split + 1);
    if (league == null) return;
    final viewer = _storage.getActiveViewerId();
    try {
      await _playlistManager.ensureLiveChannelsLoaded();
      final start = reminder.start.toLocal();
      final games = await SportsService.instance
          .gamesForDay([league], DateTime(start.year, start.month, start.day));
      final game = games.where((g) => g.id == id).firstOrNull;
      if (game == null) return;
      final live = _playlistManager.sportsChannels();
      final matcher = SportsChannelMatcher.shared(_epgService);
      await matcher.prepare(live,
          hidden: _playlistManager.sportsHiddenChannels());
      final picks = SportsChannelPicks.load(_storage);
      final key = SportsChannelPicks.eventKey(game);
      final found = (await matcher.matchDay([game], picks))[key] ?? [];
      final saved = SportsChannelLists(_storage).sourcesFor(game, key);
      final channel = (picks.channelIdFor(game) == null
              ? live.where((c) => saved.contains(c.id)).firstOrNull
              : null) ??
          picks
              .orderMatches(found, countries: picks.countryPreferences)
              .firstOrNull
              ?.channel;
      if (channel == null ||
          !mounted ||
          _storage.getActiveViewerId() != viewer) {
        debugPrint('WatchGame: ${reminder.key} no channel');
        return;
      }
      debugPrint('WatchGame: ${reminder.key} -> ${channel.name}');
      final offer = WatchGameOffer(
          title: '${reminder.home} vs ${reminder.away}',
          channel: channel,
          until: DateTime.now().add(WatchGameOffer.lifetime));
      WatchGameOffer.current.value = offer;
      Timer(WatchGameOffer.lifetime, () {
        if (WatchGameOffer.current.value == offer) {
          WatchGameOffer.current.value = null;
        }
      });
    } catch (e) {
      debugPrint('WatchGame: ${reminder.key} failed: $e');
    }
  }

  Future<void> _refreshAutoRecordings() async {
    final service = RecordingService.instance;
    if (service.autoTeam == null) return;
    await _epgService.init();
    await _playlistManager.ensureLiveChannelsLoaded();
    await service.refreshAutoTeam(
      viewerLeagues: savedSportsLeagues(_storage),
      matcher: SportsChannelMatcher.shared(_epgService),
      picks: SportsChannelPicks.load(_storage),
      channels: _playlistManager.sportsChannels(),
      hiddenChannels: _playlistManager.sportsHiddenChannels(),
    );
  }

  /// Series recordings: new airings from the guide, the scheduled ones kept
  /// in step with it. At startup, then after each guide update (the
  /// guide only reaches a few days ahead, so a series fills in as it goes).
  Future<void> _refreshSeriesRecordings() async {
    final service = RecordingService.instance;
    await service.init();
    if (service.series.isEmpty) return;
    await _epgService.init();
    await _playlistManager.ensureLiveChannelsLoaded();
    final channels = {
      for (final c in [
        ..._playlistManager.visibleChannels(category: 'tv'),
        ..._playlistManager.hiddenLiveChannels(),
      ])
        c.id: c,
    };
    await service.refreshSeries(
      channels: channels,
      programmes: (c) => _epgService.upcomingPrograms(c.epgId),
      maxConnections: (id) =>
          _playlistManager.profiles
              .where((p) => p.id == id)
              .firstOrNull
              ?.maxConnections ??
          1,
    );
  }

  DateTime? _seriesGuideStamp;

  void _guideUpdatedForSeries() {
    final stamp = _epgService.lastUpdated;
    if (stamp == null || stamp == _seriesGuideStamp) return;
    _seriesGuideStamp = stamp;
    unawaited(_refreshSeriesRecordings());
  }

  /// The splash is meant to be *seen*, not just theoretically present —
  /// a boot animation that only flashes for a fraction of a second reads
  /// as broken, not polished. On a normal day (no full sync due),
  /// bootstrap itself now finishes in well under a second, which isn't
  /// enough time to register the pulse at all. This is a deliberate,
  /// fixed minimum floor the splash stays up for regardless of how fast
  /// the real work finishes — same idea as a game console's boot
  /// animation playing out fully even though the actual boot is quick.
  static const _minSplashDuration = Duration(milliseconds: 2600);

  /// Vesper Remote's shortcut on an Android phone (owner, 2026-12-15:
  /// "pad usable in about 1 s"): the remote page alone, straight away. Only
  /// storage, the preferences (theme, language) and Play on TV's identity
  /// are set up: no splash, no playlists, catalog, guide or channel, no
  /// startup routes. Nothing is saved for it: Settings > Open on and the
  /// start section's crash guard are never touched, so the next normal
  /// launch opens on the viewer's own choice. Back, or the app leaving the
  /// screen, closes it (a full exit: a warm one would bring this same
  /// remote-only page back on the next launcher tap).
  Future<bool> _remoteOnlyLaunch(DateTime started) async {
    if (!await RemoteShortcut.takeLaunch()) return false;
    // vespertv://remote on a TV box (adb, another app): the usual start.
    if (await DeviceTypeService.isTelevision()) return false;
    final up = await RemoteLaunch.prepare(_storage);
    _preferences = up.prefs;
    _cloudSync = up.sync;
    _remoteOnlyLifecycle = AppLifecycleListener(onHide: AppExit.full);
    debugPrint('VesperRemote: remote-only start from the shortcut, page in '
        '${DateTime.now().difference(started).inMilliseconds} ms '
        '(Open on untouched)');
    if (mounted) setState(() => _remoteOnly = true);
    return true;
  }

  /// A remote shortcut while the app runs: the remote page over what's
  /// open (music keeps playing, Back returns there). Never twice.
  void _openRemoteFromShortcut() {
    if (_remoteOnly || VesperRemoteScreen.isOpen) return;
    final nav = _navigatorKey.currentState;
    if (!_ready || _profileSelection != null || nav == null) {
      _remotePending = true;
      return;
    }
    _remotePending = false;
    debugPrint('VesperRemote: opened from the shortcut over the app');
    unawaited(nav.push(MaterialPageRoute<void>(
        builder: (_) => const VesperRemoteScreen(fromShortcut: true))));
  }

  Future<void> _bootstrap() async {
    setState(() => _bootstrapError = null);
    final started = DateTime.now();
    try {
      _storage = StorageService();
      await _storage.init();
      // News (Android + computers; never in an App Store build).
      if (!kAppStoreBinary) NewsService.instance = NewsService(_storage);
      if (Platform.isAndroid && await _remoteOnlyLaunch(started)) return;
      // A playlist's DNS (Settings > Playlist Manager > DNS, PlaylistDns):
      // its loads, guides and streams; every other connection unchanged.
      // Android, Apple TV and iPhone (mpv / AetherEngine through
      // PlaylistDnsRelay).
      if (PlaylistDns.supported) installPlaylistDns(_storage);
      // A playlist's WireGuard tunnel (Settings > Playlists & sources >
      // WireGuard, PlaylistWireGuard): Android, this device only, its file
      // outside Android's own backup (StorageService.loadWireGuard).
      if (Platform.isAndroid) {
        await _storage.loadWireGuard();
        PlaylistWireGuard.instance.attach(_storage);
      }
      if (CiTour.enabled) await CiTour.seed(_storage);
      // An update that ran with the app closed stops once the app is on
      // screen; it shares the databases and saves sync times (Settings >
      // Startup > Update while VesperTV is closed).
      await ContentUpdates.waitForBackgroundRun(_storage);
      PerfDiagnostics.mark('prefs');
      // Cloud sync first: the services below read storage once, so other
      // devices' changes are written before they load (dev-notes/
      // cloud-sync.md). Never holds the splash more than a few seconds and
      // never fails the launch.
      _cloudSync = CloudSyncService(_storage);
      // What earlier syncs held for a launch is written from the device's
      // own sync file (no network, nothing to do on most launches). Fast
      // startup: the pull runs once the services are up (below,
      // initAndPullAfterLaunch), not before them.
      try {
        await _cloudSync.applyHeldBeforeLoad();
      } catch (e) {
        debugPrint('Sync: held settings not written at launch: $e');
      }
      final syncBehindLaunch = _storage.getFastStartup();
      if (!syncBehindLaunch) {
        try {
          await _cloudSync.init();
          await _cloudSync.syncBeforeLoad();
        } catch (e) {
          debugPrint('Sync: startup failed: $e');
        }
      }
      PerfDiagnostics.mark('sync');
      _gameReminders = GameReminders(_storage);
      _programmeReminders = ProgrammeReminders(_storage);
      _goalsAlerts = GoalsAlerts(_storage,
          persistSamples: Platform.isAndroid,
          sampleFreshness: const Duration(minutes: 3));
      LiveResumeHint.pillEnabled.value = _storage.getShowResumePill();
      LiveResumeHint.pillPlace.value = _storage.getResumePillPlace();
      ArchivePosters.pattern = _storage.getArchivePosterPattern();
      // Loads its pack the first time a source list needs it.
      StreamBadges.instance.attach(_storage);
      // The viewer's own live styles (a small setting; usually none).
      MyLiveStyles.instance.attach(_storage);
      Dispatcharr.instance.attach(_storage);
      Tuliprox.instance.attach(_storage);

      Real4kChannels.init(_storage);
      // Apple TV: Free the connection when you leave (read at each hide).
      AppleTvComeback.freeConnectionAway = _storage.getFreeConnectionAway;
      HdrChannels.init(_storage);
      AtmosTitles.init(_storage);
      MpvTlsFallback.init(_storage);
      // Where catch-up programmes were left (per viewer).
      CatchupResume.init(_storage);
      ArchiveReadyWatch.instance.init(_storage);
      _preferences = AppPreferences(_storage);
      await _preferences.init();
      // V-Musik settings > App > Music only: VesperTV is V-Musik alone this
      // run; the live TV / catalog / guide work below never starts (owner,
      // 2026-12-09: "as long as the V-Musik as a server keeps working":
      // MusicServer and everything V-Musik needs are set up as usual).
      AppPreferences.musicOnly =
          !kAppStoreBinary && MusicPlayer.supported && _storage.getMusicOnly();
      if (AppPreferences.musicOnly) {
        debugPrint('MusicOnly: on: V-Musik alone, no live TV / catalog / '
            'guide work');
      }
      // Asked once per launch, before anything decides a layout — see
      // DeviceTypeService for why screen width couldn't answer this.
      _preferences.isTelevision = await DeviceTypeService.isTelevision();
      if (_preferences.isTelevision) SiloApi.formFactor = 'tv';
      // A TV has no touch screen, so the focus highlight always shows.
      // Flutter's automatic mode hides it until it sees a "keyboard" event,
      // and a TV's own remote forwarded over HDMI-CEC (owner's Sony on the
      // Formuler, 2026-10-21) moved the selector without ever showing it.
      if (_preferences.isTelevision) {
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.alwaysTraditional;
      }
      if (Platform.isAndroid) {
        _preferences.androidSdk = await DeviceTypeService.sdkInt();
        await PlayerUserAgent.init();
      }
      await DeviceDefaults.load(_storage.getDeviceDefaults());
      // Network + a prefs write: after the quiet period (StartupQuiet).
      unawaited(StartupQuiet.after(const Duration(seconds: 6))
          .then((_) => _preferences.refreshDeviceDefaults()));
      PlaybackService.textureVideo = _preferences.compatVideo;
      NativeVideoSurface.active =
          Platform.isAndroid && _preferences.nativeVideoSurface;
      if (NativeVideoSurface.active) {
        await NativeVideoSurface.configure();
        debugPrint('NativeSurface: beta ON at launch (SDK '
            '${_preferences.androidSdk}, compatibility video '
            '${_preferences.compatVideo ? 'on: native surface unused' : 'off'})');
      }
      unawaited(
          PlaybackService.setAudioPassthrough(_preferences.audioPassthrough));
      unawaited(PlaybackService.setAudioDelay(_preferences.audioDelayMs));
      if (_preferences.audioDelayMs != 0) {
        debugPrint('AudioDelay: ${_preferences.audioDelayMs} ms');
      }
      unawaited(
          PlaybackService.setVideoMediaOverlay(_preferences.videoMediaOverlay));

      _catalogDb = CatalogDatabase();

      _playlistManager = PlaylistManager(_storage, _catalogDb);
      desktopPlaylistOff = _playlistManager.isPlaylistOffForViewer;
      desktopChannelLocked = _playlistManager.isChannelLocked;
      // App Store builds on iPhone / iPad / Apple TV: the subscription
      // (AppPurchase). The gate in openDesktopStream shows the paywall.
      if (AppPurchase.required) {
        AppPurchase.instance.showPaywall = () {
          final nav = _navigatorKey.currentState;
          if (nav != null) unawaited(PaywallScreen.open(nav));
        };
        unawaited(AppPurchase.instance.start());
      }
      desktopLiveAudio = (player, channel) async {
        if (!AudioTrackPreferences.hasOwnChoice(_storage, channel)) return;
        try {
          await DesktopAudio.applyRemembered(_storage, channel, player,
              isCurrent: () => desktopChannelOf(player)?.id == channel.id);
        } catch (_) {
          // A player closed meanwhile.
        }
      };
      // Subtitle sync per title on mpv (Apple TV, iPhone, computers): each
      // open takes its title's delay, a change reaches the players showing
      // it. Android: PlaybackService.
      desktopSubtitleDelayOf =
          (channel) => SubtitleDelay.instance.of(_storage, channel);
      if (usesMediaKit) {
        SubtitleDelay.instance.addListener(desktopSubtitleDelayChanged);
      }
      aetherAudioLanguages = (channel) {
        final lang = AudioTrackPreferences.choice(_storage, channel)?['lang'];
        return lang is String && lang.trim().isNotEmpty
            ? [lang.trim()]
            : const <String>[];
      };
      _epgService = EpgService(_storage)
        ..catchupDaysProvider = _playlistManager.catchupDaysByEpgId
        ..nameEventsProvider = _playlistManager.channelNameEventsByEpgId
        ..idleEventIdsProvider = _playlistManager.idleEventChannelEpgIds
        ..beforeRefresh = _playlistManager.ensureLiveChannelsLoaded
        // Each guide's channel filter, read after the lists loaded.
        ..guideFilters = _playlistManager.guideFilters;
      // An M3U's own guides (`#EXTM3U url-tvg`), found at a download or the
      // first launch after an update: loaded at once.
      _playlistManager.onGuidesFound =
          (sources) => unawaited(_epgService.loadAdded(sources));
      // Started during the splash, not after it: it only opens the EPG
      // database and preloads now/next for every channel (a few thousand
      // rows, SQLite on its own thread), so it doesn't compete with the
      // catalog for the CPU the way the old full JSON decode would have.
      // Not awaited — the splash never waits on it; the post-splash chain
      // below awaits the same future.
      if (!AppPreferences.musicOnly) unawaited(_epgService.init());
      // Connection check (Settings > Playback > Live TV, off): a full
      // provider account = the channel from another playlist.
      ConnectionCheck.instance
        ..enabled = _storage.getConnectionCheck
        ..accountOf = _playlistManager.connectionAccountOf
        ..copiesOf = ((c) =>
            _playlistManager.failoverCandidatesFor(c, crossPlaylist: true))
        ..myStreams = (usesMediaKit
            ? desktopStreamsByPlaylist
            : () => RecordingService.instance.streamsInUse)
        ..serverInMiddle = ((c) =>
            Tuliprox.instance.refOf(c) != null ||
            Dispatcharr.instance.refOf(c) != null);
      // Send-log probes for very large playlists (stalls, database queue).
      // Windows live recovery: a channel's other copies (Settings'
      // automatic failover, same as Android's PlaybackService).
      desktopSoftwareVideo = _storage.getDesktopSoftwareVideo();
      // iPhone / iPad / Apple TV on 18+: AetherEngine for full screen
      // (Settings > Playback > Video player, dev-notes/aether-engine.md).
      if (isAppleTv || isIosTarget) {
        PlayerEngine.choice =
            PlayerEngineChoice.parse(_storage.getPlayerEngine());
        unawaited(PlayerEngine.check());
      }
      DesktopAudio.passthrough = _storage.getAudioPassthrough();
      DesktopAudio.delayMs = _storage.getAudioDelayMs();
      DesktopLiveRecovery.copiesOf = (channel) => _storage.getCopyFallback()
          ? _playlistManager.failoverCandidatesFor(channel)
          : const [];
      // ...and the playlist's backup servers (Android: PlaybackService
      // _retryOnBackupServers), the one that plays tried first next time.
      DesktopLiveRecovery.playlistOf = (id) =>
          _playlistManager.profiles.where((p) => p.id == id).firstOrNull;
      DesktopLiveRecovery.rememberServer = (id, server) =>
          unawaited(_playlistManager.rememberWorkingServer(id, server));
      // What a live channel really played at: Stream sources' quality tags.
      DesktopLiveRecovery.recordMeasured = (channel, measured) =>
          unawaited(_playlistManager.recordMeasured(channel, measured));
      // One read each per 10 s, none while the last one waits (DbPings): the
      // guide's read connection, Media Hub's cache and the posters' index
      // only once open (LOG-QTEEMX's flood was on none of the first two).
      PerfDiagnostics.start({
        'catalog': () => _playlistManager.pingCatalog().then((_) => true),
        'epg': () => _epgService.pingDatabase().then((_) => true),
        'epgRead': _epgService.pingReadConnection,
        // A closure: _archiveService is set a few lines below.
        'hub': () => _archiveService.pingCache(),
        'posters': pingPosterCache,
      });
      if (!AppPreferences.musicOnly) {
        unawaited(Future<void>.delayed(const Duration(seconds: 90)).then((_) =>
            StartupJobs.run('catalogSize', _playlistManager.logCatalogSize)));
        // Search's catalog indexes, well after the launch's own work (cold
        // start never waits for them; never during it either: LOG-XDMFCK).
        unawaited(Future<void>.delayed(
            const Duration(minutes: 3), _buildCatalogIndexesWhenIdle));
      }
      // Automatic subtitles were tried in test +740 and scrapped (owner,
      // 2026-11-12): free the speech models that build downloaded (~140 MB
      // in the app's private folder, out of adb's reach on a release build).
      unawaited(Future<void>.delayed(const Duration(seconds: 60), () async {
        final dir = Directory(
            '${(await getApplicationSupportDirectory()).path}/auto_subtitles');
        if (await dir.exists()) {
          await dir.delete(recursive: true);
          debugPrint('AutoSubs: removed the old speech models');
        }
      }).catchError((Object _) {}));
      _playbackService = PlaybackService(_storage, _playlistManager)
        ..catchupGuide = ((live) => _epgService.getPrograms(live.epgId));
      _playlistManager.playbackBusy =
          () => _playbackService.isPlayingSomething;
      // Settings > Playback > external player (Android).
      ExternalPlayer.instance.attach(_storage, _playbackService);
      if (RecordingService.supported) {
        PlaybackService.confirmOpen = _confirmOpen;
        _playbackService.addListener(_reportPlayback);
        PlaybackService.openUrlFor = _recordingTapUrl;
        RecordingService.instance
          ..prepareProgramme = _prepareProgrammeRecording
          // How many recordings' extra minutes fit beside each other.
          ..connectionsOf = (id) {
            final p =
                _playlistManager.profiles.where((p) => p.id == id).firstOrNull;
            return p == null
                ? null
                : p.unlimitedConnections
                    ? 99
                    : p.maxConnections ?? 1;
          };
      }
      _parentalPin = ParentalPin(_storage);
      _archiveService = ArchiveService(_storage)
        ..iptvStreams = HubIptvSources(_playlistManager).streams;
      // Trakt/Simkl scrobbling reads the connected accounts from here.
      WatchTracker.instance
          .attach(_archiveService, tmdbKey: _storage.getTmdbApiKey);
      TrackerSync.instance.attach(_archiveService);
      // "Notify me" on TV shows: checked at launch and every few hours.
      _episodeAlerts = EpisodeAlerts(_storage);
      EpisodeAlertLookup(_storage, _playlistManager, _archiveService)
          .attach(_episodeAlerts!);
      _episodeBackground = EpisodeAlertsBackground(_episodeAlerts!, onOpen: () {
        final navigator = _navigatorKey.currentState;
        if (!mounted ||
            !_ready ||
            _profileSelection != null ||
            navigator == null) {
          return false;
        }
        _episodeNotificationOpened = true;
        navigator.popUntil((route) => route.isFirst);
        unawaited(navigator
            .push(MaterialPageRoute<void>(builder: (_) => const HomeScreen())));
        return true;
      });
      await _episodeBackground!.start();
      // Music only: no TV show checks or game alerts while the app runs.
      if (!AppPreferences.musicOnly) _episodeAlerts!.start();
      _sportsNotifications = SportsPhoneNotifications(
          _storage, _gameReminders!, _goalsAlerts!, onOpen: (target) {
        final navigator = _navigatorKey.currentState;
        if (!mounted ||
            !_ready ||
            _profileSelection != null ||
            navigator == null) {
          return false;
        }
        _episodeNotificationOpened = true;
        navigator.popUntil((route) => route.isFirst);
        unawaited(navigator.push(MaterialPageRoute<void>(
            builder: (_) => SportsScreen(
                initialGameKey: target.key, initialDay: target.start))));
        return true;
      });
      if (!AppPreferences.musicOnly) _sportsNotifications!.start();
      _viewerProfileService = ViewerProfileService(
          _storage, _playlistManager, _playbackService, onViewerChanged: () {
        _preferences.reloadPaletteForViewer();
        // Trakt / Simkl: this profile's paused movies in Continue Watching.
        unawaited(
            TrackerSync.instance.viewerChanged(_storage, _playlistManager));
        // V-Musik: the new profile's own queue and settings, and its own
        // YouTube Music sign-in (V-Musik settings).
        if (!kAppStoreBinary && MusicPlayer.supported) {
          unawaited(MusicPlayer.instance.switchViewer());
          YtmAccounts.instance.viewerChanged();
        } else if (MusicPlayer.serverOnly) {
          // Apple: the new profile's own V-Musik server and queue.
          _useMusicServer();
          unawaited(MusicPlayer.instance.switchViewer());
        }
      });
      _lockLifecycle = AppLifecycleListener(
          onHide: () {
            // A play VesperTV handed to another app (Vimu, VLC...): not the
            // viewer leaving, the profile stays unlocked when it comes back.
            if (!ExternalPlayer.away) _leftAt ??= DateTime.now();
          },
          onResume: _relockIfDue);
      // Apple TV: tvOS keeps the app alive, so it never launched again and
      // Startup > Open on never applied (owner, 2026-11-28: "Because the
      // app never fully closed, we can never launch on home screen").
      // After the relock above (which may show Who's watching first) and
      // before the preview's own comeback (registered when it first plays).
      if (isAppleTv) {
        AppleTvMenu.onLeftApp = _relaunchOnLeave;
        _relaunchLifecycle = AppLifecycleListener(
            onHide: () => _hiddenAt ??= DateTime.now(),
            onResume: _relaunchIfDue);
      }

      // From here sync only writes what these services re-read (the same
      // reload as a profile switch, no network); the rest waits for the
      // next launch. Their notifications mean the user may have changed
      // something worth sending.
      // A profile shared to this TV from another home came or went.
      _cloudSync.onProfilesChanged =
          () => unawaited(_viewerProfileService.reloadProfiles());
      _cloudSync.onApplied = (keys) {
        _playlistManager.applyActiveViewer();
        unawaited(_playbackService.reloadForViewer());
        _preferences.reloadPaletteForViewer();
        if (keys.any(isHistoryKey)) _archiveService.historyChanged();
        // Update content at a set time is one household setting.
        if (keys.contains(AppConstants.keyContentUpdateTime)) {
          unawaited(ContentUpdates.schedule(_storage));
        }
        // The mother ship changed Profiles on this device.
        if (keys.any((k) => k.startsWith(AppConstants.keySyncDevicePrefix))) {
          _viewerProfileService.reloadHiddenHere();
        }
      };
      _cloudSync.startAutomatic();
      if (syncBehindLaunch) {
        unawaited(_cloudSync
            .initAndPullAfterLaunch()
            .catchError((Object e) => debugPrint('Sync: startup failed: $e')));
      }
      // The cold sync above only pulled: this device's own changes go up
      // after the launch quiet period (StartupQuiet).
      unawaited(StartupQuiet.after(const Duration(seconds: 8))
          .then((_) => _cloudSync.pushPending()));
      _playlistManager.addListener(_cloudSync.noteLocalChange);
      _archiveService.addListener(_cloudSync.noteLocalChange);
      _playbackService.addListener(_cloudSync.noteLocalChange);
      // Profiles on this device lives in this device's sync entry.
      _viewerProfileService.addListener(_cloudSync.noteLocalChange);
      _syncLifecycle = AppLifecycleListener(onResume: () {
        _cloudSync.onResumed();
        Tuliprox.instance.onResumed();
        AppExit.resumed();
      });
      // Back > Exit is a warm exit (AppExit): nothing keeps playing in the
      // background, and coming back runs the Startup resume choice again
      // (after Who's watching when that shows first).
      AppExit.beforeWarm = () async {
        // "A notification opened the app" covers that one launch only. The
        // process outlives a warm exit, and this stayed set: after one
        // notification tap, no warm return resumed the channel again
        // until a cold start (owner, 2026-11-08).
        _episodeNotificationOpened = false;
        await _playbackService.stop();
        // The frame Android shows when the app comes back is the last one
        // drawn: black, not the TV home, when the channel reopens full
        // screen.
        _coverForResume();
        if (_resumeCover.value) await WidgetsBinding.instance.endOfFrame;
      };
      // A computer: every media_kit player closes before the window does
      // (libmpv crashed on close with players still open, Linux).
      AppExit.beforeQuit = disposeAllDesktopPlayers;
      // V-Musik: music and video never play together (owner: music stops
      // the live channel; a channel starting pauses the music).
      if (!kAppStoreBinary && MusicPlayer.supported) {
        // Startup > Open on can be V-Musik.
        AppPreferences.musicSupported = true;
        // Each profile's optional YouTube Music sign-in (V-Musik settings):
        // its own sealed file, a like / a counted play sent to the account.
        wireYouTubeMusicAccount(_storage.getActiveViewerId);
        // Kids profiles: YouTube's Restricted Mode, no music videos.
        YtmClient.kidsProfile = () => _viewerProfileService.isActiveRestricted;
        // V-Musik settings > V-Musik server: this device shares its V-Musik
        // with VesperTV on an iPhone / Apple TV (dev-notes/vmusik-server.md),
        // each login as its own profile.
        MusicServer.instance = MusicServer(
          storage: _storage,
          profiles: _storage.getViewerProfiles,
          catalogFor: (id) => YtmClient(
            signIn: () => YtmAccounts.instance.activeFor(id),
            kids: () => _storage
                .getViewerProfiles()
                .any((p) => p.id == id && p.isRestricted),
          ),
          audio: YouTubeStreams.instance.resolveAudio,
          forgetAudio: YouTubeStreams.instance.forgetAudio,
          deviceName: () async => (await describeSyncDevice()).name,
        );
        unawaited(MusicServer.instance!.load());
        // Windows: Keep running when VesperTV is closed (the server in the
        // notification area, Start with Windows, the PC awake while it
        // plays). Closing stops the videos, never the server or the music.
        DesktopTray.attach(
          storage: _storage,
          server: MusicServer.instance!,
          stopVideo: () async {
            _navigatorKey.currentState?.popUntil((route) => route.isFirst);
            DesktopMiniPlayer.instance.clear();
          },
        );
        // Android 12+ starts its keep-awake service only while VesperTV is
        // on screen: back on screen, the server asks again.
        _musicServerLifecycle = AppLifecycleListener(
            onResume: () => unawaited(MusicServer.instance?.resumed()));
      }
      // V-Musik's player: Android and computers play YouTube Music
      // themselves, Apple plays from Media Hub's V-Musik server.
      if (MusicPlayer.supported || MusicPlayer.serverOnly) {
        MusicLibrary.instance = MusicLibrary(_storage);
        MusicPlayer.storageHook = _storage;
        // This device's equalizer, output and audio quality, to the player
        // before any song (V-Musik settings > Sound).
        MusicSound.instance.load();
        MusicPlayer.stopVideo = () async {
          if (usesMediaKit) {
            DesktopMiniPlayer.instance.clear();
          } else {
            await _playbackService.stop();
          }
        };
        MusicPlayer.notice = (message) => TopNotice.show(message);
        // The stream dashboard on a phone (Settings > Advanced > Data pool
        // overlay, the player's Stream info): what it follows.
        final dash = StreamDashboard.instance;
        dash.mainPlayer = () {
          final c = _playbackService.controller;
          final ch = _playbackService.currentChannel;
          if (c == null || ch == null) return null;
          final name = _playlistManager.profiles
              .where((p) => p.id == ch.playlistId)
              .firstOrNull
              ?.name;
          return DashboardPlayer(
              key: 'main', channel: ch, controller: c, playlistName: name);
        };
        dash.overlayOn = () => _preferences.dataOverlay;
        _preferences.addListener(dash.ensureCollecting);
        dash.ensureCollecting();
        // A VPN blocked: offer the VPN helper (Android, never App Store).
        MusicPlayer.vpnHelperPrompt = () async {
          final ctx = _navigatorKey.currentContext;
          if (kAppStoreBinary || ctx == null || !Platform.isAndroid) {
            return false;
          }
          return showMusicVpnHelperPrompt(ctx);
        };
        MusicPlayer.openNowPlaying = () {
          final nav = _navigatorKey.currentState;
          if (nav != null) unawaited(openNowPlayingOn(nav));
        };
        // Android Auto: the car's V-Musik lists and requests (MusicCar.kt)
        // are answered here while the app runs; first this takes over the
        // queue the car played with the app closed (V-Musik's own Dart).
        if (Platform.isAndroid) unawaited(MusicCar.attach());
      }
      // Apple: V-Musik follows Media Hub's V-Musik server (added as a
      // Jellyfin server); its tab shows while there is one.
      if (MusicPlayer.serverOnly) {
        // Startup > Open on can be V-Musik while a V-Musik server is added.
        AppPreferences.musicFromServer = true;
        // The lock screen, Control Center, AirPods and a car's buttons.
        AppleNowPlaying.attach(MusicPlayer.instance);
        // Likes and counted plays to the box's account when it has one.
        ServerMusicCatalog.wireAccount();
        _archiveService.addListener(_useMusicServer);
        ServerMusicCatalog.changes.addListener(_preferences.musicSourceChanged);
        _useMusicServer();
        // Back on screen: the box's address that answers now (left the
        // home Wi-Fi, or came back to it).
        _musicServerLifecycle = AppLifecycleListener(
            onResume: () => unawaited(
                ServerMusicCatalog.active?.recheck() ?? Future.value()));
      }
      AppExit.askFirst = () => _preferences.askBeforeExit;
      AppExit.hint = (message) => _scaffoldMessengerKey.currentState
          ?.showSnackBar(SnackBar(content: Text(message)));
      AppExit.afterWarm = () {
        if (!mounted || !_ready) return _dropResumeCover();
        if (_profileSelection != null) {
          _dropResumeCover();
          _resumeAfterSelection = true;
          debugPrint("Resume: after Who's watching");
          return;
        }
        unawaited(_autoResumeLastChannel());
      };

      // Own Movies / TV Shows groups by streaming service (my_groups tab
      // movies / series): TMDB's watch providers, cached on this device, and
      // the sort an AI starts. A sort a restart stopped carries on once the
      // launch settled.
      final watchProviders = WatchProviders.instance ??=
          WatchProviders(apiKey: _storage.getTmdbApiKey);
      final sortJob = StreamingSortJob.instance ??= StreamingSortJob(
          playlist: _playlistManager,
          storage: _storage,
          providers: watchProviders)
        ..attachLifecycle();
      void resumeSort() {
        unawaited(watchProviders.prune());
        unawaited(sortJob.resumeSaved());
      }

      if (StartupJobs.settled.value) {
        resumeSort();
      } else {
        void onSettled() {
          if (!StartupJobs.settled.value) return;
          StartupJobs.settled.removeListener(onSettled);
          resumeSort();
        }

        StartupJobs.settled.addListener(onSettled);
      }

      // Vesper AI: one toolbox for the voice / typed commands, the viewer's
      // own AI and linked AI apps (lib/services/vesper_ai/).
      VesperAi.instance.attach(VesperToolbox(
        watchProviders: watchProviders,
        sortJob: sortJob,
        playlist: _playlistManager,
        playback: _playbackService,
        epg: _epgService,
        storage: _storage,
        prefs: _preferences,
        findHubTitle: (name) async {
          final found = await _archiveService.findTitle(name);
          return found == null
              ? null
              : HubTitle(found.$1.manifestUrl, found.$2);
        },
        clearHubHistory: _archiveService.clearHistory,
        hub:
            AppVesperHub(navigatorKey: _navigatorKey, archive: _archiveService),
        archive: _archiveService,
        episodeAlerts: _episodeAlerts,
        profiles: AppVesperProfiles(
            navigatorKey: _navigatorKey,
            viewers: _viewerProfileService,
            pin: _parentalPin),
        host: AppVesperHost(
            navigatorKey: _navigatorKey,
            playback: _playbackService,
            prefs: _preferences),
      ));
      RemoteButtons.instance
        ..attach(_storage)
        ..runner = RemoteButtonActions(
          navigatorKey: _navigatorKey,
          playback: _playbackService,
          prefs: _preferences,
          epg: _epgService,
          toolbox: () => VesperAi.instance.toolbox,
          openVesper: _openVesper,
          toast: _showToast,
        ).run;
      AssistHost.instance.hooks = AssistHostHooks(
        runRemoteAction: (action) async =>
            RemoteButtons.instance.runner?.call(action),
        isTelevision: () => _preferences.isTelevision,
        playing: () => _playbackService.liveChannel?.name,
        reloadChannel: _playbackService.reloadCurrentChannel,
        collectLog: () async =>
            AppLog.redact(await AppLog.collect(), _playlistManager.profiles),
      );
      VesperAi.instance.openPanelHandler = (
              {bool listen = true, String? text}) =>
          _openVesper(listen: listen, text: text);
      VoiceInput.instance
        ..speakReplies = _storage.getAiSpeakReplies
        ..onAssist = _openVesper
        ..start();
      McpBridge.instance.attach(_storage);
      // Manage from phone (Media Hub sources) answers through the same link.
      HubRemote.instance.attach(_archiveService, _storage);
      _vesperLifecycle = AppLifecycleListener(
        onHide: McpBridge.instance.pause,
        onShow: McpBridge.instance.resume,
      );

      // Play on TV (services/play_on_tv/): a TV / computer listens for
      // phones while VesperTV is in front; a phone sends from its menus.
      final playOnTvHost = PlayOnTvHost(
        navigatorKey: _navigatorKey,
        playlist: _playlistManager,
        playback: _playbackService,
        archive: _archiveService,
        storage: _storage,
        pin: _parentalPin,
        host: AppVesperHost(
            navigatorKey: _navigatorKey,
            playback: _playbackService,
            prefs: _preferences),
        hub:
            AppVesperHub(navigatorKey: _navigatorKey, archive: _archiveService),
      );
      // A computer may be minimized when a phone asks: it comes to the
      // front first (nothing to do elsewhere).
      PlayOnTv.instance
        ..handler = (message, {required via}) async {
          await DesktopWindow.raise();
          return playOnTvHost.handle(message, via: via);
        }
        ..askAllow = (phone) async {
          await DesktopWindow.raise();
          return playOnTvHost.askAllow(phone);
        }
        // Vesper Remote (dev-notes/vesper-remote.md): a phone's remote
        // drives this TV through the same server and allowed phones.
        ..askRemote = (phone) async {
          await DesktopWindow.raise();
          return playOnTvHost.askAllowRemote(phone);
        }
        ..remoteHost = PlayOnTv.remoteHere
            ? AppRemoteTvHost(
                navigatorKey: _navigatorKey,
                playback: _playbackService,
                prefs: _preferences,
                epg: _epgService,
                profileName: () => _viewerProfileService.active.name,
                // mpv's volume after Mute: the viewer's own.
                restoreVolume: () => _storage.getDesktopMuted()
                    ? 0
                    : _storage.getDesktopVolume(),
                // The phone's Volume - / +: kept as the player's own
                // (the bar's slider, remembered per device).
                saveVolume: (v) {
                  unawaited(_storage.setDesktopMuted(false));
                  unawaited(_storage.setDesktopVolume(v));
                })
            : null
        // The splash, Who's watching? and a locked profile's PIN: no
        // question and nothing played until a profile is in.
        ..ready = (() =>
            _ready &&
            _profileSelection == null &&
            _navigatorKey.currentState != null)
        ..onNotReady = (phone) {
          if (_profileSelection == null) return;
          TopNotice.show(tr(
              '{phone} wants to play something. Pick a profile first.',
              {'phone': phone.isEmpty ? tr('Phone') : phone}));
        }
        // Through a profile's own sync: only for that profile (the TV's
        // profile is never switched from a phone).
        ..onOtherProfile = (phone, profile) {
          TopNotice.show(tr(
              '{phone} wants to play for {profile}. Switch to {profile} first.',
              {
                'phone': phone.isEmpty ? tr('Phone') : phone,
                'profile': profile.isEmpty ? tr('another profile') : profile,
              }));
        }
        ..attach(_storage, _cloudSync);
      _playOnTvLifecycle = AppLifecycleListener(
        onHide: PlayOnTv.instance.hidden,
        onShow: PlayOnTv.instance.resume,
      );

      // Sync > Link a device's QR scanned with this phone's camera: Sync
      // with the join screen, the code filled in (it asks before joining).
      SyncLinks.instance
        ..arrived = (() {
          if (_newUserPromptPending) {
            _respondToNewUserPrompt(WelcomeChoice.skip);
          }
        })
        ..canOpen = (() =>
            mounted &&
            _ready &&
            _profileSelection == null &&
            _navigatorKey.currentState != null)
        ..open = (code) async {
          final nav = _navigatorKey.currentState;
          if (nav != null) await openSyncLink(nav, code);
        }
        ..attach();

      // V-Musik > Use your phone on a TV: its page opened VesperTV here, to
      // sign in to Google and send the sign-in to that TV over the Wi-Fi.
      if (!kAppStoreBinary && MusicPlayer.supported) {
        YtmLinks.instance
          ..canOpen = (() =>
              mounted &&
              _ready &&
              _profileSelection == null &&
              _navigatorKey.currentState != null)
          ..open = (code) async {
            final nav = _navigatorKey.currentState;
            if (nav != null) await openMusicLinkForTv(nav, code);
          }
          ..attach();
      }

      // TV launcher rows (Settings > Interface > TV home screen): sent each
      // time the app goes away, since that's when the launcher shows them.
      LauncherChannels.instance
        ..attach(
            storage: _storage,
            playback: _playbackService,
            playlist: _playlistManager,
            hub: _archiveService,
            prefs: _preferences,
            alerts: _episodeAlerts,
            epg: _epgService)
        ..canOpen = (() =>
            mounted &&
            _ready &&
            _profileSelection == null &&
            // A link can arrive before the app hears it is back: a locked
            // profile asks its PIN first (_relockIfDue).
            !_relockPending &&
            _navigatorKey.currentState != null)
        ..open = ((card) async {
          final nav = _navigatorKey.currentState;
          if (nav != null) await openLauncherCard(nav, card);
        });
      // Android: back after a long sleep with a live channel open = reload it
      // at live (LiveComeback; the paused stream stayed frozen, LOG-8WJJ7Q).
      if (Platform.isAndroid) {
        _comebackLifecycle = AppLifecycleListener(
            onHide: _playbackService.noteHidden,
            onResume: () => unawaited(_playbackService.comeBack()));
      }
      // TV boxes: the player options row's PiP (a window over other apps).
      // Registered after the relock's listener: back in the app, Who's
      // watching comes first and the stream never shows before its PIN.
      // Send log: who brings VesperTV back to the front (AppFront).
      AppFront.instance.attach();
      if (TvPip.supported) {
        TvPip.instance
          ..attach(_playbackService, _storage)
          ..resumeHeld = (() => _profileSelection != null)
          ..openFullScreen = (channel) async {
            final nav = _navigatorKey.currentState;
            if (nav == null) return;
            await nav.push(_resumeRoute(nav, channel));
          };
      }
      // The TV launcher's search (Settings > Interface > Search from the TV
      // home screen): its index is brought up to date when the app goes away.
      LauncherSearch.instance.attach(
          storage: _storage,
          playlist: _playlistManager,
          hub: _archiveService,
          prefs: _preferences,
          catalog: _catalogDb);
      _launcherLifecycle = AppLifecycleListener(
          onHide: () {
            if (AppPreferences.musicOnly) return;
            LauncherChannels.instance.appHidden();
            LauncherSearch.instance.appHidden();
          },
          onShow: LauncherChannels.instance.appShown);

      // Restores category lists (small, fast regardless of catalog size —
      // see that method's doc comment for why live channels/category
      // *items* are no longer touched here). Awaited, unlike before: the
      // freshness check right below needs isXtream/category state to
      // already be correct, so there's no way to let the UI go up first
      // this time.
      await _playlistManager.init();
      if (PlaylistDns.supported) {
        // A playlist added or edited: its servers' DNS (Android, Apple TV,
        // iPhone); a playlist removed leaves its WireGuard tunnel.
        _playlistManager.addListener(() {
          PlaylistDns.instance.notePlaylists(_playlistManager.profiles);
          if (!PlaylistWireGuard.supported) return;
          unawaited(PlaylistWireGuard.instance
              .keepPlaylists(_playlistManager.profiles.map((p) => p.id)));
        });
      }
      PerfDiagnostics.mark('playlistInit');

      // B2B VESPER TV: the panel's sign-in comes before anything else, and
      // an ended account or blocked device stops here.
      await _b2bGate();

      // Brand-new install, nothing configured yet — ask once up front
      // rather than leaving a new user to land on an empty TV/Movies/TV
      // Shows screen with no indication content has to be added via
      // Settings first. `needsFullSync()` below is always false with zero
      // playlists (nothing enabled to be stale), so this can't race or
      // double up with that prompt.
      // Not when the app was opened by a scanned Link a device QR: that
      // phone is about to get its playlists from sync (SyncLinks).
      // Music only: V-Musik needs no playlist.
      // A setup walkthrough the app closed in the middle of: it opens again
      // on its page, no question first.
      final launch = WalkthroughScreen.launchChoice(
          hasProgress: WalkthroughScreen.hasProgress(_storage),
          hasPlaylists: _playlistManager.profiles.isNotEmpty,
          musicOnly: AppPreferences.musicOnly,
          syncLinkPending: _playlistManager.profiles.isEmpty &&
              await SyncLinks.instance.hasPending);
      if (launch == WalkthroughLaunch.resume) {
        _welcomeChoice = WelcomeChoice.walkthrough;
      } else if (launch == WalkthroughLaunch.ask) {
        _welcomeChoice = await _askNewUser();
      }

      // TiviMate/MyTVOnline3-style: a full catalog sync (every non-hidden
      // category's items, not just category lists) happens a few times a
      // week, not on every launch — an ordinary day skips straight to the
      // main UI with an already-populated local catalog. Blocking behind
      // CatalogSyncScreen here (rather than showing the main UI and
      // syncing behind it, the old approach) is the actual point: the
      // user shouldn't reach a real, usable Movies/TV Shows screen until
      // the catalog is genuinely ready, matching how those apps behave on
      // a sync day. Hidden groups are unaffected either way — see
      // runFullCatalogSync's doc comment.
      //
      // This is triggered by a stale timestamp, not a direct tap, so it
      // asks first (CatalogSyncPromptScreen) rather than just barging into
      // a multi-minute blocking sync — declining leaves the timestamp
      // untouched, so it asks again next launch instead of postponing
      // forever.
      var didSync = false;
      // The sync runs behind the app (setting, or Back on its screen).
      var syncBehind = false;
      if (!AppPreferences.musicOnly && _playlistManager.needsFullSync()) {
        // "Update automatically" on every due playlist: no question.
        var confirmed = _playlistManager.dueSyncIsAutomatic();
        if (!confirmed) {
          // Marked: the viewer's answer time is not the splash's own work.
          PerfDiagnostics.mark('updateAsked');
          confirmed = await _confirmAutoSync();
          PerfDiagnostics.mark('updateAnswered');
        }
        if (confirmed) {
          didSync = true;
          if (_preferences.backgroundSync) {
            // Opt-in (Settings > General > Startup): the app opens on Live
            // TV now and the catalog fills in behind it, instead of the
            // blocking screen (Fire TV user: Back there leaves the app).
            unawaited(_playlistManager.runFullCatalogSync(dueM3u: true));
            syncBehind = true;
          } else {
            // Back on the update screen stops waiting: the app opens and
            // the same sync finishes behind it (_skipSync).
            final sync = _playlistManager.runFullCatalogSync(dueM3u: true);
            final skip = _syncSkip = Completer<void>();
            if (mounted) setState(() => _syncing = true);
            await Future.any([sync, skip.future]);
            syncBehind = skip.isCompleted;
            _syncSkip = null;
            if (mounted) setState(() => _syncing = false);
          }
        }
      }

      // Only relevant on the plain "no sync due today" path — if a sync
      // ran, [runFullCatalogSync] already populated every category via
      // its own warm-up, so there's nothing left to pre-load here.
      //
      // This is the actual point of showing a splash at all: an ordinary
      // cold restart starts with every category's *items* wiped from
      // memory (by design — see _restoreXtreamCache's doc comment), even
      // though they're already sitting in the local database from a
      // previous session. Without this, that repopulation only starts
      // once the user taps into Movies/TV Shows, and they'd watch it
      // happen live, category by category. Driving it here instead means
      // the splash — which the user is already expecting to sit through
      // for a moment, the same as a game console's boot animation —
      // is what "pays for" that, so Movies/TV Shows are already fully
      // populated by the time the main UI appears. Uses the same
      // self-sustaining worker pool "Update Content" already relies on,
      // so this is a fast local-database read in the common case, not a
      // network fetch — no artificial delay, this is genuinely the same
      // work that would otherwise happen the moment you opened either tab.
      // Fast startup (on by default, Settings > General > Startup): the
      // UI opens after the splash floor and Movies/TV Shows load behind
      // it. Until +632 the pre-load ran under the splash and kept going
      // behind the UI at full concurrency: every category's rows crossed
      // the platform channel and became Channel objects on the main
      // thread, with a TV home rebuild every 400 ms, for as long as the
      // catalog took (owner, 2026-11-05: 10-15 s of a laggy, skipping
      // remote after the splash). Dart shares Android's main thread, so
      // that work and the key presses queue on the same thread. Now the
      // pre-load waits for the quiet period and runs one category at a
      // time (StartupQuiet, PlaylistSession.ensureCategoriesLoaded
      // gentle). Opening Movies/TV Shows earlier loads what the screen
      // shows, as it always did.
      // Music only: no catalog to load, no splash floor.
      final fast = _preferences.fastStartup || AppPreferences.musicOnly;
      // Every playlist whose movies/shows are in the catalog database:
      // Xtream, and an M3U stored by M3uImport (it was skipped, so its
      // TV Shows groups filled in one by one after each cold launch).
      final catalogDb = _playlistManager.hasCatalogDb;
      if (AppPreferences.musicOnly) {
        // Nothing: Movies / TV Shows never show.
      } else if (!didSync && catalogDb && fast) {
        StartupJobs.preloadBehindUi(
            guide: _epgService.init,
            preload: () => _preloadCatalogs(gentle: true));
      } else if (!didSync && catalogDb) {
        await _preloadCatalogs();
      }
      PerfDiagnostics.mark('preload');

      // Anything the pre-load above kicked off but didn't itself await
      // (a warm-up someone else started, a category still in flight)
      // finishes behind the splash rather than behind the real UI.
      // Reported directly, and the reason this is worth waiting for: the
      // app's crashes clustered in the first ~20 seconds of a cold start,
      // which is exactly when the catalog fetches, a video decoder
      // opening for the resumed channel, and the EPG parse all used to
      // run at once. The splash is time the user already expects to
      // spend; a half-populated UI that then falls over is not.
      // Not for a sync running behind the app: its categories load for
      // minutes, and the point was not to wait for them.
      // Fast startup opens the UI as soon as the work above is done, like
      // TiviMate (owner, 2026-11-19): no category wait, no splash floor.
      // Both came from before the SQLite guide (the ~25 s guide decode was
      // what crashed weak boxes); the catalog already loads behind the UI
      // (StartupQuiet + gentle pre-load), and a cold launch after the box
      // killed the app cost ~3-6 s of splash for nothing.
      if (!syncBehind && !fast) await _waitForCategoriesToSettle();

      // A fixed floor on top of the real work above — on a very small
      // catalog (or M3U mode, which skips the pre-load entirely) that
      // work alone might finish in well under a second, too fast for the
      // splash's pulse animation to actually register at all. Not with
      // Fast startup (above).
      final floor = fast ? Duration.zero : _minSplashDuration;
      final elapsed = DateTime.now().difference(started);
      if (elapsed < floor) {
        await Future.delayed(floor - elapsed);
      }
      if (!mounted) return;
      PerfDiagnostics.mark('splashEnd');
      // A locked profile in use: Who's watching, its PIN to go back in.
      final locked = _viewerProfileService.lockActive();
      if (locked) debugPrint("ProfileLock: locked profile, Who's watching");
      // VesperTV was killed while another app played a title it handed
      // over (Shield + Vimu): that play is recorded now, and the viewer it
      // was for carries on without Who's watching (a locked profile still
      // asks its PIN).
      final back = Platform.isAndroid
          ? await ExternalPlayer.instance.takeColdReturn(_storage)
          : null;
      final backHere = back != null && back.viewer == _storage.getActiveViewerId();
      if (backHere) {
        await ExternalPlayer.instance.applyColdReturn(back, _storage);
        _backFromExternal = true;
      } else if (back != null) {
        debugPrint('ExternalPlayer: back for another profile: not applied');
      }
      if (!mounted) return;
      if ((_launchWithProfiles && !backHere) || locked) {
        _profileSelection = Completer<void>();
      }
      ProfileGate.register(
          enabled: () => _launchWithProfiles,
          show: _returnToProfiles);
      final selection = _profileSelection;
      _coverForResume(launch: true);
      // The last channel starts connecting now, from the history's copy,
      // while the TV home builds under the cover (it was pushed only after
      // that first build: ~0.8 s + the stream's own ~2 s, owner's
      // stopwatch 2026-11-19). The resume below opens the player on it.
      // media_kit: its player is a page that opens its own stream, so it
      // can't start before the UI; [_resumeLastChannel] pushes it from the
      // same copy as soon as the navigator is there. No copy (the channel
      // only played in the guide's preview, say), or a Top Shelf item opened
      // the app: no cover, the TV home shows while the live lists load.
      final player = usesMediaKit ? 'media_kit' : 'Android';
      if (_resumeCover.value && await _musicPlaying()) {
        _resumeCover.value = false;
        _startupLog('$player: V-Musik is playing, no channel resumes');
      } else if (!_resumeCover.value) {
        _startupLog('$player: no full-screen resume planned '
            '(${_whyNoFullscreenPlan()})');
      }
      if (_resumeCover.value && !await _openedFromOutside()) {
        await _playbackService.init();
        _historyReadEarly = true;
        final lastId = _storage.getLastChannelId();
        final early = _playbackService.recentlyPlayed
            .where((c) => c.id == lastId && c.isLive)
            .firstOrNull;
        _startupLog('$player: cover up, last channel $lastId '
            '${early == null ? 'not in the history (${_playbackService.recentlyPlayed.length} items)' : 'found in the history'}');
        if (early == null) {
          if (usesMediaKit) {
            _resumeCover.value = false;
            _startupLog('media_kit: cover dropped, the resume waits for the '
                'live lists');
          }
        } else if (!usesMediaKit) {
          PerfDiagnostics.mark('earlyPlay');
          _startupLog('Android: playing ${early.id} before the UI');
          _earlyResume =
              (channel: early, started: _playbackService.play(early));
        } else {
          _startupLog('media_kit: the player opens on ${early.id} once the '
              'navigator is there');
        }
      } else if (_resumeCover.value) {
        _startupLog('$player: a notification or launcher card opened the '
            'app${usesMediaKit ? ', cover dropped' : ''}');
        if (usesMediaKit) _resumeCover.value = false;
      }
      // Apple, Open on V-Musik: Media Hub's V-Musik server was read above
      // (_useMusicServer, from the sources on disk) before the start route
      // is decided here; without one it opens on the fallback.
      if (MusicPlayer.serverOnly && _preferences.startSection == 'music') {
        _startupLog('StartupRoute: Open on V-Musik, V-Musik server '
            '${ServerMusicCatalog.active == null ? 'none: opens on ${_preferences.effectiveStartSection}' : 'ready'}');
      }
      setState(() => _ready = true);
      // Never mount a previous viewer's home, consume startup routes, or resume
      // playback until the selected viewer and their appearance are applied.
      if (selection != null) {
        await selection.future;
        PerfDiagnostics.mark('profilePicked');
      }
      if (!mounted) return;
      PerfDiagnostics.mark('ui');
      // Vesper Remote's shortcuts (phones): the app icon's long press, a
      // tap while the app runs, and an iPhone launch from its quick action,
      // which opens the remote over the usual start (Open on untouched).
      if (RemoteShortcut.here) {
        RemoteShortcut.listen(_openRemoteFromShortcut);
        unawaited(RemoteShortcut.publish());
        if (_remotePending || await RemoteShortcut.takeLaunch()) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _openRemoteFromShortcut());
        }
      }
      StartupQuiet.uiShown();
      StartupJobs.begin();
      UserActivity.begin();
      if (_preferences.isTelevision) KeyFloodLog.begin();
      // Started as the device's assistant (VoiceBridge.onIntent).
      unawaited(VoiceInput.instance.takeAssist().then((assist) {
        if (assist && mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _openVesper());
        }
      }));
      if (didSync) {
        // The toast needs the real MaterialApp's ScaffoldMessengerKey,
        // which doesn't exist until the tree above actually builds.
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _showToast(tr('Content updated')));
      }
      final welcome = switch (_welcomeChoice) {
        WelcomeChoice.addPlaylist => const AddPlaylistScreen(),
        WelcomeChoice.fromAnotherDevice => const FromAnotherDeviceScreen(),
        WelcomeChoice.walkthrough || WelcomeChoice.skip => null,
      };
      if (welcome != null) {
        // Same reasoning as the toast above — the real Navigator this
        // pushes onto doesn't exist until this build lands.
        _welcomeChoice = WelcomeChoice.skip;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _navigatorKey.currentState
              ?.push(MaterialPageRoute(builder: (_) => welcome));
        });
      } else if (_welcomeChoice == WelcomeChoice.walkthrough) {
        _welcomeChoice = WelcomeChoice.skip;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _navigatorKey.currentState?.push(WalkthroughScreen.route(
              store: StorageWalkthroughStore(_storage),
              onFinished: _walkthroughDone,
              onLeft: _walkthroughLeft));
        });
      }
      // Profile selection waits for the application's first frame above. Any
      // callbacks just queued still need a new frame, even on an idle screen.
      if (selection != null) WidgetsBinding.instance.ensureVisualUpdate();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_episodeBackground?.openPending());
        unawaited(_sportsNotifications?.openPending());
        unawaited(LauncherChannels.instance.openPending());
        unawaited(SyncLinks.instance.openPending());
        unawaited(YtmLinks.instance.openPending());
      });
      WidgetsBinding.instance.scheduleFrame();
      // `_epgService.init()` was started during the splash (see above);
      // awaiting it here only makes sure startAutoRefresh sees whether the
      // database has data — which decides if a refresh is due right away.
      // Trakt/Simkl: movies watched or paused elsewhere get their mark /
      // resume point (a no-op without an account). Late, off the busy
      // first seconds after the splash.
      if (!AppPreferences.musicOnly) {
        unawaited(Future<void>.delayed(const Duration(seconds: 20)).then((_) =>
            StartupJobs.run(
                'trackers',
                () => TrackerSync.instance
                    .syncCatalog(_storage, _playlistManager))));
      }
      // Weekly automatic backup when switched on (Settings > Backup &
      // restore); a no-op otherwise.
      unawaited(Future<void>.delayed(const Duration(seconds: 40)).then((_) =>
          StartupJobs.run(
              'backup', () => BackupService(_storage).maybeAutoBackup())));
      // Recordings: states of anything that ran while the app was closed,
      // then the auto-recorded team's next games (needs the guide).
      // Windows: downloads only (DesktopRecorder), resumed here. Apple TV /
      // iPhone: the network folder's login (its Recordings tab).
      if (RecordingService.downloadsSupported ||
          RecordingService.networkBrowseOnly) {
        unawaited(StartupQuiet.after(const Duration(seconds: 4))
            .then((_) => RecordingService.instance.init()));
      }
      if (RecordingService.supported && !AppPreferences.musicOnly) {
        unawaited(Future<void>.delayed(const Duration(seconds: 60)).then(
            (_) => StartupJobs.run('autoRecordings', _refreshAutoRecordings)));
        unawaited(
            Future<void>.delayed(const Duration(seconds: 75)).then((_) async {
          if (!mounted) return;
          _seriesGuideStamp = _epgService.lastUpdated;
          _epgService.addListener(_guideUpdatedForSeries);
          await StartupJobs.run('seriesRecordings', _refreshSeriesRecordings);
        }));
      }
      unawaited(() async {
        if (!_historyReadEarly) await _playbackService.init();
        PerfDiagnostics.mark('playbackInit');
        if (AppPreferences.musicOnly) {
          // No guide updates, no catalog updates (closed-app job off too),
          // no launcher rows / search (its index is removed), no channel.
          await ContentUpdates.cancelForMusicOnly();
          await StartupQuiet.after(const Duration(seconds: 20));
          await StartupJobs.run(
              'launcherSearch', () => LauncherSearch.instance.refresh());
          return;
        }
        // The launcher's rows as of now (the last session may have ended
        // before it could send them), after the launch's busy seconds.
        unawaited(StartupQuiet.after(const Duration(seconds: 20)).then((_) =>
            StartupJobs.run(
                'launcherRows', () => LauncherChannels.instance.publish())));
        // The launcher search's index, once the lists have settled.
        unawaited(StartupQuiet.after(const Duration(seconds: 45)).then((_) =>
            StartupJobs.run(
                'launcherSearch', () => LauncherSearch.instance.refresh())));
        await Future.wait([
          _autoResumeLastChannel(),
          PerfDiagnostics.task('epgInit', _epgService.init),
        ]);
        PerfDiagnostics.mark('epgInit');
        _epgService.startAutoRefresh(
            _storage.getRefreshInterval(), _epgSources);
        // With the app hidden, the closed-app update runs here; on screen
        // too while nobody uses the box (BoxInUse).
        // computers / iPhone / Apple TV: the guide preview and the mini
        // player are mpv's (full-screen players and Multiview count
        // themselves: BoxInUse.playerScreens / multiviewOpen).
        BoxInUse.playerOpen = () =>
            _playbackService.isPlayingSomething ||
            DesktopMiniPlayer.instance.channel.value != null;
        BoxInUse.musicPlaying = () =>
            MusicPlayer.instance.playing || MusicPlayer.instance.buffering;
        BoxInUse.recordingNow = () => RecordingService.instance.items
            .any((e) => e.state == RecState.recording);
        // Storage care: leftovers, poster files, the low-space notice and
        // (opt-in) compaction while idle; a minute after the launch settles.
        AppStorage.attach(
            storage: _storage,
            catalog: _catalogDb,
            guide: _epgService,
            playlists: _playlistManager);
        ContentUpdates.attachApp(
          storage: _storage,
          refreshGuide: () =>
              _epgService.refreshOnce(_playlistManager.epgSources()),
          syncPlaylists: (stop) =>
              _playlistManager.runDueCatalogSync(
                  stop: stop, early: true, closedApp: true),
          syncAllPlaylists: (stop) => _playlistManager.runDueCatalogSync(
              stop: stop, early: true, closedApp: true, all: true),
        );
        // No-op for most launches (no key set, or already refreshed this
        // week) — see PlaylistManager.refreshWhatsNewTmdbIfDue's doc
        // comment for why this is a launch-time due-check rather than an
        // in-process weekly timer.
        await StartupQuiet.after(const Duration(seconds: 10));
        await StartupJobs.run(
            'whatsNewTmdb', _playlistManager.refreshWhatsNewTmdbIfDue);
        // Event channels ("NBA 01: ... @ 7 Nov 04:58 PM ET") are renamed
        // daily: their live list is fetched again when it's over an hour
        // old, now and every 10 minutes while the app is on screen.
        await StartupQuiet.after(const Duration(seconds: 14));
        await StartupJobs.run(
            'liveRefresh', _playlistManager.startEventChannelRefresh);
      }());
    } catch (e) {
      // Surfaces any unexpected startup failure as a retryable screen
      // instead of leaving the app stuck on the splash spinner forever.
      if (mounted) setState(() => _bootstrapError = e.toString());
    }
  }

  /// One pre-load pass per enabled Xtream playlist — group names alone
  /// aren't enough to route to the right playlist's session once more
  /// than one can exist (two playlists could share a category name), so
  /// this groups the merged vod/seriesGroups lists by their own
  /// `playlistId` first. [gentle]: one category at a time with a pause
  /// between them (behind the UI, see _bootstrap).
  Future<void> _preloadCatalogs({bool gentle = false}) async {
    // Gentle: one load at a time (Movies, then TV Shows, playlist by
    // playlist); the splash pre-load runs them all together.
    final loads = <Future<void> Function()>[];
    for (final profile in _playlistManager.profiles
        .where((p) =>
            PlaylistsHere.used(_storage, p) &&
            _playlistManager.catalogInDbFor(p.id))) {
      final vodNames = _playlistManager.vodGroups
          .where((g) => g.playlistId == profile.id && !g.isHidden)
          .map((g) => g.title)
          .toList();
      final seriesNames = _playlistManager.seriesGroups
          .where((g) => g.playlistId == profile.id && !g.isHidden)
          .map((g) => g.title)
          .toList();
      loads.add(() => _playlistManager
          .ensureCategoriesLoaded(profile.id, vodNames, 'vod', gentle: gentle));
      loads.add(() => _playlistManager.ensureCategoriesLoaded(
          profile.id, seriesNames, 'series',
          gentle: gentle));
    }
    try {
      await PerfDiagnostics.task('preload', () async {
        if (gentle) {
          for (final load in loads) {
            await load();
          }
        } else {
          await Future.wait([for (final load in loads) load()]);
        }
      });
    } catch (e) {
      debugPrint('Catalog preload: $e');
    }
    if (gentle) PerfDiagnostics.mark('preload');
  }

  /// Upper bound on how long the splash will hold for the catalog. A
  /// provider slow or broken enough to still be fetching after this has
  /// to be allowed to finish behind the UI instead — a splash that never
  /// ends is worse than a catalog that fills in late.
  static const _categorySettleTimeout = Duration(seconds: 30);

  /// [until] (Fast startup) cuts the wait short; the load carries on.
  Future<void> _waitForCategoriesToSettle([DateTime? until]) async {
    final deadline = until ?? DateTime.now().add(_categorySettleTimeout);
    while (_playlistManager.isLoadingCategories &&
        DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
  }

  /// Starts playing straight into whatever live channel was last playing —
  /// the same "turn it on and it's on the last channel" behavior MyTvOnline
  /// has. On Android this was once scaled back to a pill only
  /// ([PlaybackService.setPendingResumeChannel] + `LiveResumeHint`, hold
  /// Right to start) because opening a decoder concurrently with the
  /// catalog/EPG load made the first 10-20 s of a cold start sluggish; with
  /// the EPG now in SQLite it's back, behind Settings > General > "Resume
  /// last channel at startup" (on by default). Off = the pill again. A
  /// second switch there, "...with the guide open", plays it in the guide's
  /// preview box (Windows: the mini player) instead; both off = nothing
  /// plays (Android still offers the pill).
  ///
  /// Windows, restored to the original direct-open behavior —
  /// requested directly: a PC doesn't pay the same cold-launch cost a weak
  /// Android TV box does opening a decoder concurrently with the catalog/
  /// EPG load, so there's no reason to hold it back there. Pushes straight
  /// into [DesktopPlayerScreen] (not [PlaybackService]/[PlayerScreen] at
  /// all — Windows' own, wholly separate player, see that screen's own doc
  /// comment) via [_navigatorKey] directly, not through a postFrame-
  /// callback the way [_welcomeChoice] needs to: unlike that
  /// flag (checked synchronously in the same frame `_ready` flips true),
  /// this runs after a real awaited disk read below, well after the real
  /// Navigator already exists — same reasoning [DesktopLiveResumeHint]
  /// .resume] already pushes through [_navigatorKey] directly with no such
  /// wrapping.
  ///
  /// No-ops if something's already playing (a real user action on this
  /// launch beat the background load) or there's nothing to resume into.
  /// Scoped to live channels only (not movies/episodes): those are
  /// deliberate choices to open, a live channel is just "what's on".
  ///
  /// Awaits [ensureLiveChannelsLoaded] directly (unlike every other caller,
  /// which just kicks it off and lets the UI show a brief loading state) —
  /// this one has to actually search the list, so it can't run until the
  /// list exists. Live channels are no longer loaded eagerly during
  /// PlaylistManager.init() (see that method's doc comment), so without
  /// this, resume-last-channel would silently find an empty list and do
  /// nothing on every Xtream launch.
  /// The launch's / a warm return's full-screen resume: already full
  /// screen (no page animation), and Back shrinks it into the guide's
  /// preview like a channel opened from the guide (the plain page's
  /// zoom-out read as a flash, owner 2026-11-19). The glide needs the
  /// native surface; otherwise the plain page, still without animation.
  Route<void> _resumeRoute(NavigatorState navigator, Channel channel) {
    Widget player(BuildContext _) => PlayerScreen(channel: channel);
    final size = MediaQuery.maybeSizeOf(navigator.context);
    if (NativeVideoSurface.active &&
        !PlaybackService.textureVideo &&
        size != null) {
      return PlayerGlideRoute(
          builder: player, from: Offset.zero & size, instant: true);
    }
    return PlayerPageRoute(instant: true, builder: player);
  }

  /// After a resume from the history's copy: once the live lists are in,
  /// a channel this viewer can no longer see (its group hidden since)
  /// stops. [mediaKit]: the media_kit player plays it (its page, or the
  /// guide's preview after Back), not [PlaybackService]; a viewer who
  /// already moved on to another channel keeps it.
  Future<void> _checkResumedStillVisible(String id,
      {bool mediaKit = false}) async {
    // Only what this viewer sees is searched below: the other profiles'
    // lists load after it (PlaylistManager.ensureLiveChannelsLoaded).
    await PerfDiagnostics.task(
        'liveList', _playlistManager.ensureShownLiveChannelsLoaded);
    PerfDiagnostics.mark('liveList');
    final visible =
        _playlistManager.visibleChannels(category: 'tv').any((c) => c.id == id);
    _startupLog(
        'live lists in: $id ${visible ? 'still visible' : 'no longer in the live list'}');
    if (visible || !mounted) return;
    if (mediaKit && _storage.getLastChannelId() != id) {
      _startupLog('media_kit: the viewer moved on to another channel, kept');
      return;
    }
    debugPrint('Resume: stopped (no longer in the live list)');
    _startupLog('stopped $id (its group is hidden now)');
    if (mediaKit) {
      final mini = DesktopMiniPlayer.instance;
      if (mini.channel.value?.id == id) mini.clear();
    } else {
      await _playbackService.stop();
    }
    // A player page closes without its Back (the media_kit one disposes
    // its stream instead of handing it to the preview).
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
  }

  Future<void> _autoResumeLastChannel() async {
    try {
      await _resumeLastChannel();
    } finally {
      _dropResumeCover();
    }
  }

  Future<void> _resumeLastChannel() async {
    // Send log: why a launch or warm return did or didn't resume.
    void skipped(String why) {
      debugPrint('Resume: skipped ($why)');
      _startupLog('skipped ($why)');
    }

    _startupLog('resume asked (${usesMediaKit ? 'media_kit' : 'Android'}, '
        'cover ${_resumeCover.value ? 'up' : 'down'})');
    if (_backFromExternal) {
      _backFromExternal = false;
      _earlyResume = null;
      skipped('back from a play in another app');
      return;
    }
    // Started before the UI (_bootstrap): open the player on it.
    final early = _earlyResume;
    _earlyResume = null;
    if (early != null) {
      try {
        await early.started;
      } catch (e) {
        debugPrint('Resume: early start failed: $e');
      }
      var navigator = _navigatorKey.currentState;
      // The app's first frame (its navigator) can still be ahead: the
      // early play can return before it, and the player was silently never
      // opened (owner's phone +893: the home on Favourites instead).
      for (var i = 0; navigator == null && mounted && i < 30; i++) {
        await WidgetsBinding.instance.endOfFrame;
        navigator = _navigatorKey.currentState;
      }
      if (navigator == null || !mounted) {
        debugPrint('Resume: early play, no navigator to open the player');
      }
      if (navigator != null && mounted) {
        debugPrint('Resume: full screen (started before the UI)');
        _startupLog('Android: full screen on ${early.channel.id} (started '
            'before the UI)');
        PerfDiagnostics.mark('playerPushed');
        GuideKey.guideLayoutBehindPlayer();
        unawaited(navigator.push(_resumeRoute(navigator, early.channel)));
        _dropResumeCover();
        await _checkResumedStillVisible(early.channel.id);
      }
      return;
    }
    // Started from a card on the TV launcher: it opens that title.
    if (await _openedFromOutside()) {
      return skipped('a notification or launcher card opened the app');
    }
    if (await _musicPlaying()) return skipped('V-Musik is playing');
    // The setup walkthrough is open (or opens again where a restart left it).
    if (WalkthroughScreen.hasProgress(_storage)) {
      return skipped('setup walkthrough');
    }
    // The sports home starts with its dashboard, never an unrelated stream.
    if (_preferences.sportsMode || _preferences.hideLiveTv) {
      return skipped('sports mode or Live TV hidden');
    }
    // Open on V-Musik: the app opened for the music, and music and live TV
    // never play together (owner, 2026-12-05).
    if (_preferences.effectiveStartSection == 'music') {
      return skipped('Open on V-Musik');
    }
    if (_playbackService.isPlayingSomething) {
      return skipped('already playing');
    }
    final lastId = _storage.getLastChannelId();
    if (lastId == null) return skipped('no last channel');
    // Settings > General > Startup (both platforms): full screen (default),
    // or playing in the guide's preview box, or neither.
    // Another start section (Startup > Open on) wins over full screen: the
    // channel then resumes in the background, like "with the guide open".
    final elsewhere = _preferences.effectiveStartSection != 'tv';
    // Settings > Playback > external player takes live TV: never open
    // another app by itself at launch; the Hold > to resume pill does it.
    final external = ExternalPlayer.takesLiveTv(_storage);
    final fullscreen =
        _storage.getResumeLastChannelAtStartup() && !elsewhere && !external;
    final inGuide = !fullscreen &&
        (_storage.getResumeLastChannelInGuide() ||
            (elsewhere && _storage.getResumeLastChannelAtStartup()));
    // Settings > Playback > Live TV > Keep the channel playing on Home and
    // Sports Trak off, and the app opens on one of them: nothing plays
    // there; the channel plays when the guide shows (TvHomeScreen
    // .resumeWhenBack), as it does after a visit from the guide.
    final waitForGuide = inGuide &&
        !_preferences.keepLiveOnPages &&
        (_preferences.effectiveStartSection == 'home' ||
            _preferences.effectiveStartSection == 'sports');
    // Full screen at once from the history's copy of the channel, like
    // TiviMate (owner, 2026-11-19): waiting for every live list (tens of
    // thousands of channels) put the TV home on screen for 3-4 s first.
    // The list still loads behind the player; a channel the viewer can no
    // longer see (its group hidden since) is stopped once it's known.
    if (fullscreen && !usesMediaKit && !_playbackService.isPlayingSomething) {
      final early = _playbackService.recentlyPlayed
          .where((c) => c.id == lastId && c.isLive)
          .firstOrNull;
      final navigator = _navigatorKey.currentState;
      if (early != null && navigator != null) {
        debugPrint('Resume: full screen (from history)');
        PerfDiagnostics.mark('playerPushed');
        GuideKey.guideLayoutBehindPlayer();
        unawaited(navigator.push(_resumeRoute(navigator, early)));
        _dropResumeCover();
        await _checkResumedStillVisible(lastId);
        return;
      }
    }
    if (usesMediaKit) {
      _startupLog('media_kit: last channel $lastId, '
          '${fullscreen ? 'full screen' : inGuide ? 'in the guide' : 'nothing'}'
          '${elsewhere ? ' (Open on ${_preferences.effectiveStartSection})' : ''}');
    }
    if (fullscreen &&
        usesMediaKit &&
        DesktopMiniPlayer.instance.channel.value != null) {
      _startupLog('media_kit: the preview already plays '
          '${DesktopMiniPlayer.instance.channel.value?.id}: no early resume');
    }
    // Apple TV (media_kit; computers / iPhone wait for the lists below until
    // tried there): the same, with its own player page, from the history's
    // copy before the lists are in. No page animation: the
    // launch's cover ([_coverForResume]) drops on the player, not on the TV
    // home sliding away under it.
    if (fullscreen &&
        isAppleTv &&
        DesktopMiniPlayer.instance.channel.value == null) {
      final early = _playbackService.recentlyPlayed
          .where((c) => c.id == lastId && c.isLive)
          .firstOrNull;
      var navigator = _navigatorKey.currentState;
      // The application's first frame (its navigator) can still be ahead.
      var frames = 0;
      for (;
          early != null && navigator == null && mounted && frames < 30;
          frames++) {
        await WidgetsBinding.instance.endOfFrame;
        navigator = _navigatorKey.currentState;
      }
      if (early == null) {
        _startupLog('media_kit: $lastId not in the history '
            '(${_playbackService.recentlyPlayed.length} items): falls back '
            'to the live lists');
      } else if (navigator == null || !mounted) {
        _startupLog('media_kit: no navigator after $frames frame(s): falls '
            'back to the live lists');
      }
      if (early != null && navigator != null && mounted) {
        debugPrint('Resume: full screen (from history)');
        _startupLog('media_kit: full screen on ${early.id} from the history '
            '(early, ${frames == 0 ? 'navigator ready' : 'after $frames frame(s)'})');
        PerfDiagnostics.mark('playerPushed');
        // No forced landscape on a phone (see below).
        final route = PlayerPageRoute<void>(
            instant: true,
            builder: (_) =>
                DesktopPlayerScreen(channel: early, turnSideways: false));
        unawaited(navigator.push(route));
        GuideKey.showPlayingGroupOnHome();
        _dropResumeCover();
        await _checkResumedStillVisible(lastId, mediaKit: true);
        return;
      }
    }
    // Only what this viewer sees is searched below: the other profiles'
    // lists load after it (PlaylistManager.ensureLiveChannelsLoaded).
    await PerfDiagnostics.task(
        'liveList', _playlistManager.ensureShownLiveChannelsLoaded);
    PerfDiagnostics.mark('liveList');
    if (_episodeNotificationOpened ||
        LauncherChannels.instance.openedRecently) {
      return skipped('a notification or launcher card opened the app');
    }
    // visibleChannels, not the raw `channels` getter — a restricted
    // viewer's last-played channel may have had its group hidden since
    // they last watched (by whoever set up their profile), and silently
    // offering it to resume into would bypass that the same way an
    // unfiltered search result would.
    for (final channel in _playlistManager.visibleChannels(category: 'tv')) {
      if (channel.id == lastId) {
        debugPrint(
            'Resume: ${fullscreen ? 'full screen' : waitForGuide ? 'when the guide shows' : inGuide ? 'in the guide' : 'pill only'}');
        _startupLog(
            '${fullscreen ? 'full screen' : waitForGuide ? 'when the guide shows' : inGuide ? 'in the guide' : 'pill only'} '
            'on ${channel.id} after the live lists');
        if (waitForGuide) {
          TvHomeScreen.resumeWhenBack(channel, _storage.getActiveViewerId());
          if (!usesMediaKit) _playbackService.setPendingResumeChannel(channel);
          return;
        }
        if (usesMediaKit) {
          if (fullscreen) {
            // No forced landscape on a phone: nobody asked for this one
            // (owner's iPhone, 2026-11-19: it turned sideways by itself).
            _navigatorKey.currentState?.push(MaterialPageRoute(
                builder: (_) => DesktopPlayerScreen(
                    channel: channel, turnSideways: false)));
            GuideKey.showPlayingGroupOnHome();
          } else if (inGuide &&
              DesktopMiniPlayer.instance.channel.value == null) {
            DesktopMiniPlayer.instance.play(channel);
            if (!elsewhere) GuideKey.showPlayingGroupOnHome();
          }
        } else if (inGuide) {
          if (_playbackService.isPlayingSomething) return;
          await _playbackService.play(channel);
          if (!elsewhere) GuideKey.focusPlayingOnHome();
        } else if (fullscreen) {
          // Back on by default since 1.0.x: the heavy part of the old
          // cold-start load (decoding the whole EPG, ~25 s) is gone — the
          // guide now opens from SQLite in ~0.3 s during the splash, and the
          // first EPG refresh waits >= 30 s. Settings > General turns it off
          // (then only the pill below). Same push the pill's own resume
          // does; PlayerScreen.initState starts playback.
          if (_playbackService.isPlayingSomething) return;
          PerfDiagnostics.mark('playerPushed');
          GuideKey.guideLayoutBehindPlayer();
          final navigator = _navigatorKey.currentState;
          if (navigator != null) {
            unawaited(navigator.push(_resumeRoute(navigator, channel)));
          }
        } else {
          _playbackService.setPendingResumeChannel(channel);
        }
        return;
      }
    }
    skipped('last channel not in the live list');
  }

  /// The oldest last-full-sync timestamp among enabled Xtream playlists —
  /// the most stale one is what actually drove [needsFullSync] to true,
  /// so it's the most representative "how out of date is this" answer to
  /// show on the confirm-before-syncing prompt. Null if none has ever
  /// synced at all.
  DateTime? _oldestLastFullSyncAt() {
    DateTime? oldest;
    for (final profile
        in _playlistManager.shownProfiles.where((p) => p.isXtream)) {
      final at = _storage.getLastFullSyncAt(profile.id);
      if (at == null) return null;
      if (oldest == null || at.isBefore(oldest)) oldest = at;
    }
    return oldest;
  }

  /// Every enabled playlist's EPG source, evaluated fresh on each
  /// `EpgService.startAutoRefresh` tick — see `EpgService.refresh`'s doc
  /// comment for why each playlist's own channel ids matter here.
  /// A playlist's extra guides (playlist editor) come after its own.
  List<EpgSource> _epgSources() => _playlistManager.epgSources();

  void _showToast(String message) {
    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_bootstrapError != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline,
                      color: Colors.white70, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    tr('Startup failed:\n{bootstrapError}',
                        {'bootstrapError': _bootstrapError}),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _bootstrap, child: Text(tr('Retry'))),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Vesper Remote's shortcut (Android): the remote alone, no splash, no
    // providers (nothing but storage, preferences and Play on TV is up).
    if (_remoteOnly) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _appTheme(_preferences.palette, false),
        home: const VesperRemoteScreen(fromShortcut: true),
      );
    }

    // Reported directly, live, on *two* devices after the fix below was
    // first written: a solid white screen for several real seconds on
    // every cold launch — this fix's own regression, not the native-
    // launch-screen bug fixed separately (drawable/launch_background.xml).
    // `_ready`/`_syncPromptPending`/`_syncing` all start false, which is
    // exactly the state this method is in for Flutter's very *first*
    // build — called synchronously as part of the same initState() call
    // stack, before `_bootstrap()` (started, not awaited, from initState)
    // has run past its own first `await` and actually assigned
    // `_preferences`/`_catalogDb`/`_playlistManager`/`_epgService`/
    // `_playbackService`. The previous version of this method wrapped
    // *every* non-error branch in the MultiProvider below unconditionally
    // — including this exact "nothing has happened yet" initial state —
    // so that very first build referenced five still-uninitialized `late
    // final` fields and threw, repeatedly, on every rebuild attempt until
    // `_bootstrap()` finally caught up. This splash branch never actually
    // needed Provider access at all (pure local widget state throughout)
    // — kept outside the wrap below, same as the original structure
    // before that fix, for exactly the reason that structure had it there.
    if (!_ready &&
        !_b2bPending &&
        !_newUserPromptPending &&
        !_syncPromptPending &&
        !_syncing) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            fit: StackFit.expand,
            children: [
              SplashScene(
                below: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFF6E2A8), Color(0xFFF0C75E), Color(0xFFC9781A)],
                      ).createShader(bounds),
                      child: const Text(
                        kAppDisplayName,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // A small kind word on every cold start (owner's
                    // wish), a different one each launch.
                    Text(SplashGreeting.text,
                        style: const TextStyle(
                            color: Color(0xFFF0C75E),
                            fontSize: 16,
                            fontStyle: FontStyle.italic)),
                    const SizedBox(height: 20),
                    ValueListenableBuilder<String?>(
                      valueListenable: PlaylistSession.startupNote,
                      builder: (context, note, _) => Text(
                          note ?? _splashStatus,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Everything below only ever becomes reachable after
    // `_playlistManager.init()` (which itself runs after every `late
    // final` service field above is assigned) has already completed —
    // `_newUserPromptPending`/`_syncPromptPending`/`_syncing` are only ever
    // set true later in `_bootstrap()`, well past that point — so
    // referencing all of them in this MultiProvider is genuinely safe here,
    // unlike in the splash branch above.
    return MultiProvider(
      providers: [
        Provider<StorageService>.value(value: _storage),
        ChangeNotifierProvider<CloudSyncService>.value(value: _cloudSync),
        ChangeNotifierProvider<GameReminders>.value(value: _gameReminders!),
        ChangeNotifierProvider<ProgrammeReminders>.value(
            value: _programmeReminders!),
        ChangeNotifierProvider<GoalsAlerts>.value(value: _goalsAlerts!),
        ChangeNotifierProvider<EpisodeAlerts>.value(value: _episodeAlerts!),
        Provider<CatalogDatabase>.value(value: _catalogDb),
        ChangeNotifierProvider<AppPreferences>.value(value: _preferences),
        ChangeNotifierProvider<PlaylistManager>.value(value: _playlistManager),
        ChangeNotifierProvider<EpgService>.value(value: _epgService),
        ChangeNotifierProvider<PlaybackService>.value(value: _playbackService),
        Provider<ParentalPin>.value(value: _parentalPin),
        ChangeNotifierProvider<ArchiveService>.value(value: _archiveService),
        ChangeNotifierProvider<ViewerProfileService>.value(
            value: _viewerProfileService),
      ],
      child: _buildReadyContent(context),
    );
  }

  Widget _buildReadyContent(BuildContext context) {
    if (_b2bPending) {
      final locked = _b2bLocked;
      if (locked != null) {
        return B2BLockedScreen(
            check: locked, onRetry: _b2bRetry, onSignOut: _b2bSignOut);
      }
      return B2BSignInScreen(
          notice: _b2bNotice, onSignedIn: (d) => _b2bSignedIn(d));
    }
    if (_newUserPromptPending) {
      // First "First time on VesperTV?": Yes = the setup walkthrough, No =
      // the usual welcome screen.
      if (!_firstTimeAnswered) {
        return FirstTimeQuestionScreen(onAnswer: (yes) {
          if (yes) {
            _respondToNewUserPrompt(WelcomeChoice.walkthrough);
          } else {
            setState(() => _firstTimeAnswered = true);
          }
        });
      }
      return WelcomeAddPlaylistScreen(onRespond: _respondToNewUserPrompt);
    }

    if (_syncPromptPending) {
      return CatalogSyncPromptScreen(
        lastSyncedAt: _oldestLastFullSyncAt(),
        onRespond: _respondToSyncPrompt,
      );
    }

    if (_syncing) {
      return CatalogSyncScreen(playlist: _playlistManager, onBack: _skipSync);
    }

    return Consumer<AppPreferences>(
      builder: (context, prefs, _) {
        if (_profileSelection != null) {
          return MaterialApp(
            key: const ValueKey('startup-profile-selector'),
            title: kAppDisplayName,
            debugShowCheckedModeBanner: false,
            locale: L10n.locale,
            supportedLocales: L10n.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: _appTheme(prefs.palette, prefs.isTelevision),
            // Play on TV's "pick a profile first" shows here too. A remote
            // assistance session goes on here (a Back at the root, a
            // relock): the helper still sees it, Mom still sees the bar.
            builder: (context, child) => RepaintBoundary(
              key: AssistHost.captureKey,
              child: Stack(
                children: [
                  if (child != null) child,
                  const TopNoticeOverlay(),
                  const RemoteAssistBanner(),
                ],
              ),
            ),
            home: StartupProfileScreen(onSelected: _finishProfileSelection),
          );
        }
        // Apple TV relaunch ([_relaunchIfDue]): one frame without the
        // application, so its Navigator is built again from the first route.
        if (_relaunching) return const ColoredBox(color: Colors.black);
        return MaterialApp(
          key: const ValueKey('application'),
          title: kAppDisplayName,
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: _scaffoldMessengerKey,
          navigatorKey: _navigatorKey,
          navigatorObservers: [
            appRouteObserver,
            WalkthroughCoach.observer,
            AppleTvMenu.observer,
            AppleTvRenderSize.coverObserver,
          ],
          // macOS: Esc (Flutter's DismissIntent) is Back when nothing
          // closer handles it. Dialogs, menus and screens with their own
          // Esc key handling still win; maybePop honours every PopScope.
          actions: Platform.isMacOS
              ? {
                  ...WidgetsApp.defaultActions,
                  DismissIntent: CallbackAction<DismissIntent>(
                      onInvoke: (_) => _navigatorKey.currentState?.maybePop()),
                }
              : null,
          onGenerateInitialRoutes: (_) => _startupRoutes.generate(
            preferences: prefs,
            storage: _storage,
            portraitPhone: _isPortraitPhone(context),
            rootBuilder: _buildTvRoot,
            destinations: {
              'home': (_) => const HomeScreen(),
              'hub': (_) => const ArchiveScreen(),
              'sports': (_) => const SportsScreen(),
              // Startup > Open on: V-Musik (owner, 2026-12-05).
              // Apple: from Media Hub's V-Musik server.
              if ((!kAppStoreBinary && MusicPlayer.supported) ||
                  MusicPlayer.serverOnly)
                'music': (_) => const MusicScreen(),
            },
          ),
          // Flutter's own widget strings (text-selection menu, tooltips)
          // follow the app language, not the device's (see L10n).
          locale: L10n.locale,
          supportedLocales: L10n.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // Renders above the Navigator's own output rather than inside
          // it, so the hold-Right-to-resume gesture and reminder text
          // work from any screen instead of only the one route they
          // happened to be built into (see LiveResumeHint's doc
          // comment).
          // Remote assistance captures this boundary (what a helper sees).
          builder: (context, child) => RepaintBoundary(
            key: AssistHost.captureKey,
            child: Stack(
              children: [
                if (child != null) child,
                Positioned.fill(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _resumeCover,
                    builder: (_, cover, __) => IgnorePointer(
                      ignoring: !cover,
                      child: cover
                          ? const ColoredBox(color: Colors.black)
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
                // Music only: none of live TV's / Sports Trak's reminders.
                if (!AppPreferences.musicOnly) ...[
                  LiveResumeHint(navigatorKey: _navigatorKey),
                  // Windows-only equivalent — see DesktopPlayerScreen's own
                  // doc comment for why it's a separate widget/holder rather
                  // than reusing LiveResumeHint/PlaybackService.
                  if (usesMediaKit)
                    DesktopLiveResumeHint(navigatorKey: _navigatorKey),
                  GameReminderOverlay(onGameStarting: _offerStartingGame),
                  const ProgrammeReminderOverlay(),
                  const ProviderExpiryOverlay(),
                  const GoalsAlertOverlay(),
                  if (!kAppStoreBinary)
                    BreakingNewsOverlay(
                        storage: _storage, navigatorKey: _navigatorKey),
                ],
                const TopNoticeOverlay(),
                if (!AppPreferences.musicOnly) const ChannelNumberOverlay(),
                const VesperBubbleOverlay(),
                const RemoteAssistBanner(),
              ],
            ),
          ),
          // Always dark, regardless of the OS/system light-dark setting —
          // a deliberate streaming-app convention (Netflix/YouTube/Plex
          // all do this too), confirmed directly: "keep it always dark and
          // remove the toggle". No `darkTheme`/`themeMode` at all, so
          // there's nothing for a system-level light-mode change to flip.
          theme: RefinedFinish.apply(
              _appTheme(prefs.palette, prefs.isTelevision), prefs.refinedFinish,
              quiet: prefs.quietFocus),
          routes: {Navigator.defaultRouteName: _buildTvRoot},
        );
      },
    );
  }

  /// The app's theme. On a TV box its filled buttons take the TV look
  /// (`tvFilledButtonStyle`): screens outside `withTvThemeIfNeeded` kept a
  /// solid pastel fill that looked focused when it wasn't. Cached per
  /// palette: a theme built in `build` must come back equal (CLAUDE.md §10
  /// "Frame cost on weak boxes" (2)).
  static ThemeData _appTheme(CyberpunkPalette palette, bool tv) {
    final key = (palette, tv);
    final cached = _appThemes[key];
    if (cached != null) return cached;
    if (_appThemes.length >= 16) _appThemes.clear();
    final scheme = buildPaletteColorScheme(palette, Brightness.dark);
    return _appThemes[key] = ThemeData(
      brightness: Brightness.dark,
      colorScheme: scheme,
      useMaterial3: true,
      filledButtonTheme:
          tv ? FilledButtonThemeData(style: tvFilledButtonStyle(scheme)) : null,
      // TVs: titles on the left (Apple TV centred them, iPhone style).
      appBarTheme: tv ? const AppBarTheme(centerTitle: false) : null,
    );
  }

  static final _appThemes = <(CyberpunkPalette, bool), ThemeData>{};

  /// Same rule as TvHomeScreen's one-column phone layout (`_compact`).
  static bool _isPortraitPhone(BuildContext context) {
    final size = MediaQueryData.fromView(View.of(context)).size;
    return size.width < 600 && size.height > size.width;
  }

  Widget _buildTvRoot(BuildContext context) {
    // TvHomeScreen is the regular home; Sports Mode selects the sports root.
    // The regular layout adapts to phones itself
    // (one column at a time in portrait, bottom tab bar). The old
    // phone HomeScreen was removed (owner, 2026-10-18).
    // `Consumer<ViewerProfileService>` plus a `ValueKey` on the
    // active viewer's id is what actually makes a profile switch
    // take effect on screen — nothing else in this ancestor
    // chain (just `Consumer<AppPreferences>` above) listens to
    // that service at all, so without this, `switchTo` would
    // update every service's own state correctly but the UI
    // would silently keep showing the OLD viewer's screen,
    // confirmed as a real gap during this feature's own review.
    // A full remount (not just a rebuild) is deliberate too —
    // see `ViewerProfileService.switchTo`'s doc comment: it's
    // what tears down `TvHomeScreen`'s own pending-hide timers
    // and resets its focus/selection state via a clean `dispose`
    // instead of needing dozens of fields manually reset.
    return Consumer2<ViewerProfileService, AppPreferences>(
      builder: (context, viewerService, prefs, _) {
        // The language is part of the key for the same reason:
        // a language change remounts home so every tr() string
        // is rebuilt (General settings pops back here first).
        final key = ValueKey('${viewerService.active.id}|${L10n.code}');
        final section = _startupRoutes.takeRootSection();
        // V-Musik settings > App > Music only: V-Musik is the root.
        if (AppPreferences.musicOnly) {
          return MusicScreen(key: key, home: true);
        }
        if (prefs.sportsMode) {
          return SportsScreen(key: key, home: true);
        }
        return TvHomeScreen(
          key: key,
          initialTab: switch (section) {
            'home' when prefs.hideLiveTv || _startupRoutes.homeInRoot => 'Home',
            'movies' => 'Movies',
            'series' => 'TV Shows',
            _ => 'TV',
          },
          startupSportsCovered: section == 'sports',
          startupBrowseCovered: (section == 'home' &&
                  !prefs.hideLiveTv &&
                  !_startupRoutes.homeInRoot) ||
              section == 'hub',
        );
      },
    );
  }
}
