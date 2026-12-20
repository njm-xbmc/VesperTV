import 'dart:async';
import 'dart:math' as math;
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:video_player_hdr/video_player_hdr.dart';
import 'package:video_player_android/video_player_android.dart'
    show AndroidVideoPlayer, AndroidVideoPlayerOptions;
import 'package:video_player_platform_interface/video_player_platform_interface.dart'
    show VideoPlayerPlatform;
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/channel.dart';
import '../models/epg_program.dart';
import '../models/playlist_profile.dart';
import '../models/stream_drm.dart';
import '../utils/app_store.dart';
import '../utils/constants.dart';
import '../widgets/native_video_hole.dart';
import 'perf_diagnostics.dart';
import 'playlist_edits.dart' show ProbeResult;
import 'playlist_manager.dart';
import 'm3u_parser.dart';
import 'real_4k_channels.dart';
import 'storage_service.dart';
import 'tuliprox.dart';
import 'tv_pip.dart';
import 'audio_track_preferences.dart';
import 'catchup_format.dart';
import 'catchup_resume.dart';
import 'catchup_session.dart';
import 'archive_ready_watch.dart';
import 'device_memory_service.dart';
import 'display_match.dart';
import 'archive_service.dart';
import 'archive_playback_sources.dart';
import 'player_user_agent.dart';
import 'tracker_sync.dart';
import 'watch_tracker.dart';
import 'vod_buffering.dart';
import 'live_backup_servers.dart';
import 'live_stream_format.dart';
import 'live_comeback.dart';
import 'live_freeze_guard.dart';
import 'live_loop_watch.dart';
import 'live_reconnect_log.dart';
import 'live_sources.dart';
import 'live_timeshift.dart';
import '../utils/skip_step.dart';
import 'subtitle_delay.dart';
import 'subtitle_tracks.dart';
import 'vod_stall_log.dart';
import 'hub_iptv_sources.dart';
import 'channel_copy_fallback.dart';
import '../l10n/l10n.dart';
import '../widgets/top_notice_overlay.dart';
import 'silo_api.dart';
import 'usenet_streams.dart';
import 'connection_check.dart';
import 'music/music_player.dart';
import 'playback_speed.dart';
import 'playlist_dns.dart';
import 'playlist_user_agent.dart';
import 'stream_dashboard/stream_dashboard.dart';
import 'stream_dashboard/stream_history.dart';

/// Keeps [channel] open on its server while the player reconnects
/// (`Dispatcharr.holdChannel`); returns the release, or null when it
/// couldn't.
typedef ServerHold = Future<Future<void> Function()?> Function(Channel channel);

/// Owns the single, app-wide [VideoPlayerHdrController] for whatever channel
/// is currently playing.
///
/// Was a plain `VideoPlayerController` (the stock `video_player` package) —
/// switched after a long, evidence-backed diagnosis of a real bug: on
/// Android, going fullscreen showed solid black while the exact same
/// stream played fine in a smaller inline preview elsewhere in the app,
/// even though the decoder logs showed successful decoding the entire
/// time (confirmed via logcat on real Formuler and Firestick hardware). A
/// side-by-side comparison against a native player app on the same
/// hardware showed identical MediaCodec-level success in both — the
/// difference was specifically in how each *displays* the decoded frame,
/// not decoding itself. `video_player`'s Android implementation renders
/// through a GPU-texture path that has a known, documented weakness here;
/// `video_player_hdr` is a drop-in-API fork that can render through a
/// platform view instead, closer to how a native app's own `SurfaceView`
/// works. `EnableImpeller` (Flutter's newer renderer, which fixes this
/// properly) can't be turned on here — it crashes on startup on this
/// hardware's GPU driver (see AndroidManifest.xml) — so this is the
/// practical way to get the same effective fix without it.
///
/// Previously each screen (the inline pane, the fullscreen player) created
/// and disposed its own controller, so navigating back from fullscreen on a
/// phone killed playback entirely — there was nothing left to resume into.
/// Hoisting the controller up here means any number of presentation widgets
/// (the inline pane, the fullscreen screen, a mini-player bar) can all watch
/// the same live controller — switching between them is just a different
/// wrapper around the same video, never a restart.
class PlaybackService extends ChangeNotifier {
  /// Set by the app (main.dart): asked before a channel opens; false =
  /// don't play (a recording holds the playlist's only connection).
  static Future<bool> Function(Channel channel)? confirmOpen;

  /// Set by the app: a different URL to open [channel] from (the
  /// recorder's local tap while that channel records), or null.
  static Future<String?> Function(Channel channel)? openUrlFor;

  PlaybackService(this._storage, this._playlistManager) {
    try {
      unawaited(VodBuffering.setLiveBufferDefault(_storage.getLiveBufferMs()));
      VodBuffering.readAhead = _storage.getReadAhead();
      VodBuffering.readAheadIptv = _storage.getReadAheadIptv();
      LiveTimeshift.minutes = _storage.getLiveRewindMinutes();
      SkipStep.seconds = _storage.getSkipSeconds();
    } catch (_) {
      // Storage not initialised (tests): the 500 ms default stays.
    }
    _reconnectLog.start();
    _vodStallLog.start();
    _freezeGuard.start();
    LiveLoopWatch.hasOtherSource = (channel) async {
      final list = await liveSourceRows(_playlistManager, channel);
      return list.rows.any(
          (r) => !r.$2.current && !r.$1.url.endsWith(Tuliprox.splitMark));
    };
    SubtitleDelay.instance.addListener(_subtitleDelayChanged);
  }

  // Subtitle sync ([SubtitleDelay]): the playing title's own delay on the
  // native text renderer (one value for every Android player, like the audio
  // delay) and on the controller, for a downloaded subtitle file. Checked on
  // every notify, so each path that changes the title or the controller (a
  // new channel, a native live zap, a retry, Multiview's hand-back, a stop)
  // gets it; anything else starts at no delay.
  Channel? _subDelayChannel;
  VideoPlayerHdrController? _subDelayController;
  String? _subDelayViewer;

  @override
  void notifyListeners() {
    _syncSubtitleDelay();
    super.notifyListeners();
  }

  void _syncSubtitleDelay() {
    final channel = currentChannel;
    final c = controller;
    final viewer = _storage.getActiveViewerId();
    if (identical(channel, _subDelayChannel) &&
        identical(c, _subDelayController) &&
        viewer == _subDelayViewer) {
      return;
    }
    _subDelayChannel = channel;
    _subDelayController = c;
    _subDelayViewer = viewer;
    int ms;
    try {
      ms = SubtitleDelay.instance.of(_storage, channel);
    } catch (_) {
      ms = 0; // Storage not initialised (tests).
    }
    if (ms != 0 && channel != null) {
      debugPrint('SubtitleDelay: ${SubtitleDelay.detail(ms)} for '
          '${channel.name}');
    }
    _applySubtitleDelay(ms);
  }

  void _applySubtitleDelay(int ms) {
    unawaited(SubtitleTracks.setDelay(ms));
    final c = controller;
    if (c == null) return;
    try {
      SubtitleDelay.applyToCaptions(c, ms);
    } catch (_) {
      // A controller disposed underneath: nothing shows on it any more.
    }
  }

  /// The Subtitle sync dialog changed a title's delay: this one's applies.
  void _subtitleDelayChanged() {
    final change = SubtitleDelay.instance.lastChange;
    if (change == null || SubtitleDelay.keyOf(currentChannel) != change.key) {
      return;
    }
    _applySubtitleDelay(change.ms);
  }

  /// Send log lines for the native player's silent live reconnects.
  late final _reconnectLog = LiveReconnectLog(() {
    final c = controller;
    return currentChannel?.isLive == true ? c : null;
  });

  /// A live picture stuck while the sound plays: Pause/Play, then a reload
  /// ([LiveFreezeGuard]). Not during catch-up, a reload, a source-switch
  /// watch (it nudges on its own) or with the app in the background (no
  /// picture drawn there).
  late final _freezeGuard = LiveFreezeGuard(
    target: () {
      final c = controller;
      final ch = currentChannel;
      if (c == null ||
          ch == null ||
          !ch.isLive ||
          !c.value.isInitialized ||
          catchup != null ||
          _reloadingCurrentChannel ||
          _switchWatches > 0 ||
          SchedulerBinding.instance.lifecycleState !=
              AppLifecycleState.resumed) {
        return null;
      }
      return (
        player: c,
        key: '${identityHashCode(c)}|${ch.url}',
        channel: ch.id,
        playing: c.value.isPlaying,
        buffering: c.value.isBuffering,
      );
    },
    stats: (p) => _statsChannel.invokeMapMethod<Object?, Object?>('getStats',
        {'playerId': SubtitleTracks.playerIdOf(p as VideoPlayerHdrController)}),
    nudge: () async {
      final c = controller;
      if (c == null) return;
      // Live pause & rewind on: Play no longer resets the live load (the
      // native player keeps the paused picture), so a jump of 0 s does the
      // same flush at the same spot.
      if (_timeshiftPlayer == c && timeshift.value != null) {
        debugPrint('Timeshift: picture stuck, reloading at the same spot');
        await LiveTimeshift.jump(c, Duration.zero);
        return;
      }
      await c.pause();
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (controller == c) await c.play();
    },
    reload: reloadCurrentChannel,
    onLoop: () {
      final ch = currentChannel;
      if (ch != null) unawaited(LiveLoopWatch.tellViewer(ch));
    },
    nudgeReconnects: () =>
        _timeshiftPlayer != controller || timeshift.value == null,
  );

  /// Send log lines for movie / episode buffering.
  late final _vodStallLog = VodStallLog(() {
    final c = controller;
    final channel = currentChannel;
    return channel != null && VodBuffering.appliesTo(channel) ? c : null;
  }, connections: _readAheadConnections);

  ReadAheadSource _readAheadConnections() =>
      readAheadSourceOf(currentChannel, _playlistManager.profiles);

  /// Where [channel]'s file comes from and how many connections that source
  /// allows, for the read-ahead ([VodStallLog]): 3 for a Media Hub source
  /// (debrid / media servers), the subscription's `max_connections` for a
  /// provider's file (3 for "0" = unlimited), null when unknown (M3U, or an
  /// account that never said). An IPTV copy picked in a Media Hub title's
  /// Sources is the provider's file too ([HubIptvSources.playlistOfCopy]).
  @visibleForTesting
  static ReadAheadSource readAheadSourceOf(
      Channel? channel, List<PlaylistProfile> profiles) {
    if (channel == null) return (iptv: true, allowed: null);
    var playlistId = channel.playlistId;
    if (playlistId == ArchiveService.playlistId) {
      final copyOf = HubIptvSources.playlistOfCopy(channel.url);
      if (copyOf == null) return (iptv: false, allowed: 3);
      playlistId = copyOf;
    }
    for (final p in profiles) {
      if (p.id == playlistId) {
        return (
          iptv: true,
          allowed: p.unlimitedConnections ? 3 : p.maxConnections
        );
      }
    }
    return (iptv: true, allowed: null);
  }

  static const _recentlyPlayedCacheKey = 'recently_played';

  /// How many live channels and how many movies / episodes the history
  /// keeps. One cap of 30 for both kept few titles for long: an evening of
  /// zapping pushed the films out (Movies / TV Shows' History group, owner
  /// 2026-12-11).
  static const _maxRecentlyPlayed = 30;
  static const _maxRecentTitles = 100;

  /// Main keeps the bare `recently_played` cache file name an upgrading
  /// install already has — every other viewer gets its own, so "Continue
  /// Watching" doesn't mix one viewer's history into another's. Same
  /// suffix convention as `StorageService`'s per-viewer prefs keys, just
  /// applied to a cache *file* name instead of a prefs key, since this
  /// list has always lived in the file cache, not SharedPreferences.
  String get _recentlyPlayedCacheKeyForViewer {
    final viewerId = _storage.getActiveViewerId();
    return viewerId == AppConstants.mainViewerId
        ? _recentlyPlayedCacheKey
        : '${_recentlyPlayedCacheKey}_vp_$viewerId';
  }

  final StorageService _storage;
  final PlaylistManager _playlistManager;

  Channel? currentChannel;

  /// Set while a past programme plays from a live channel's catch-up
  /// ([playCatchup]); [currentChannel] is then its transient `cu_` channel
  /// and [CatchupSession.live] the channel Back to now returns to.
  CatchupSession? catchup;
  CatchupSession? _pendingCatchup;

  /// The guide's programmes for a live channel (set in main.dart from
  /// EpgService): catch-up stops at the end of the programme it was
  /// started on unless Settings > Playback > Catch-up says keep playing.
  List<EpgProgram> Function(Channel live)? catchupGuide;

  /// Bumped by every catch-up / Back to now request: a late continuation
  /// or retry from an older one sees the change and does nothing.
  int _catchupGen = 0;

  /// Bumped by every [_playChannel] past its same-channel guard (and by
  /// [stop]). Two plays overlapping across their awaits (Back to now while
  /// a catch-up request opens, a fast zap) used to both create a player:
  /// the older one leaked with its provider connection still open. Now
  /// the older one gives up at its next await.
  int _playGen = 0;

  /// The latest [play]'s number: a question asked during a play (the
  /// WireGuard tunnel's, main.dart) checks it is still the one wanted.
  int get playGeneration => _playGen;
  final _catchupErrors = <DateTime>[];

  /// Which Xtream catch-up link each playlist gets (`.m3u8` or `.ts`),
  /// saved per playlist ([CatchupFormat]).
  late final catchupFormat = CatchupFormat(_storage);

  /// A `.m3u8` catch-up still without a picture after
  /// [CatchupFormat.hlsPatience] is asked again as `.ts` ([_watchCatchupStart]).
  Timer? _catchupSlowStart;

  /// When the catch-up now opening was asked for (Send log's start time).
  DateTime? _catchupAskedAt;

  @visibleForTesting
  void debugLearnCatchupTsOnly(String playlistId) =>
      catchupFormat.learnTs(playlistId, 'test');

  /// The native player's stats ([seekPlayer] reads `bufferedMs`); tests
  /// stand in for StatsBridge.
  @visibleForTesting
  Future<Map<Object?, Object?>?> Function(VideoPlayerHdrController c) statsOf =
      DisplayMatch.statsOf;

  /// The live channel behind what's playing — the catch-up's live channel
  /// while catch-up plays.
  Channel? get liveChannel => catchup?.live ?? currentChannel;

  /// When a live channel with catch-up was paused (pause = timeshift).
  DateTime? get livePausedAt => _livePausedAt;
  DateTime? _livePausedAt;

  /// Paused longer than this, Play resumes from the pause through catch-up;
  /// shorter, the live player's own buffer carries on from the pause.
  static const timeshiftAfter = CatchupSession.liveEdge;

  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  @visibleForTesting
  VideoPlayerHdrController Function(String url,
      {Future<ClosedCaptionFile>? closedCaptionFile,
      Map<String, String> httpHeaders}) createController = streamController;

  /// The live list the user last picked a channel from (TvHomeScreen's
  /// Live list / Timeline guide, Favourites included) — what the player's
  /// CH+/CH- step through. Plain field, no notify; PlayerScreen falls back
  /// to the channel's own group when the playing channel isn't in it.
  List<Channel>? zapList;

  /// Media Hub Live TV: its channels have no stream address until played
  /// (ArchiveService.resolveLive); [play] asks this first for one.
  Future<Channel?> Function(Channel channel)? resolveLive;
  VideoPlayerHdrController? controller;

  /// When the current channel was tuned (the Data pool's "Playing for"; a
  /// live stream's position doesn't advance). Kept across a server retry.
  DateTime? playingSince;

  /// True from the start of [play] until the new controller exists. The
  /// old player's release can take most of a second (4K decoders), and a
  /// pane built meanwhile — the guide mounts a fresh one per channel — saw
  /// no controller and drew its empty black state, then the spinner: the
  /// "black flash before the loading circle" (owner, 2026-10-20). With
  /// this the pane shows the spinner from the first frame.
  bool switching = false;
  Future<void>? initFuture;
  String? error;

  /// Set while a failed live stream is being retried against this
  /// playlist's backup servers (see [PlaylistProfile.backupServers]) —
  /// shown by `PlayerControls` in place of the dead-end playback error it
  /// would otherwise land on immediately. Null whenever no such retry is
  /// in progress, which is the overwhelmingly common case.
  String? reconnectStatus;

  /// True while `PlayerScreen` is actually mounted and showing this
  /// channel fullscreen — set/cleared by that screen's own
  /// `initState`/`dispose` via [setFullscreenActive]. `LiveResumeHint`
  /// reads this both to stop the global hold-Right gesture from firing
  /// again on top of an already-showing fullscreen view, and to hide its
  /// own reminder text while fullscreen is already showing.
  bool isFullscreenActive = false;

  /// A plain field assignment here wouldn't notify `LiveResumeHint`,
  /// which listens via [addListener] — confirmed on real hardware as the
  /// cause of its reminder text still showing the just-left channel's
  /// name for a moment right after entering fullscreen for a *different*
  /// one, since nothing had told it anything changed yet.
  void setFullscreenActive(bool value) {
    if (isFullscreenActive == value) return;
    isFullscreenActive = value;
    notifyListeners();
  }

  /// The live channel a previous session was last playing, surfaced by
  /// `LiveResumeHint` as a pill the user can act on — never auto-played.
  /// Cold launch used to start this playing silently in the background
  /// (`main.dart`'s old `_autoResumeLastChannel`), which was itself enough
  /// extra concurrent work (a decoder opening, an EPG fetch queued up) to
  /// make the whole first 10-20s of a cold start feel sluggish, on top of
  /// catalog loading that was already the slow part. Reported directly.
  /// Set once at launch (see `main.dart`'s `_autoResumeLastChannel`, now
  /// just a lookup) and cleared the moment *any* real [play] call happens
  /// — whether the user actually resumed this exact channel or picked a
  /// different one instead, the pending state has nothing left to offer
  /// once real playback has started.
  Channel? pendingResumeChannel;

  void setPendingResumeChannel(Channel? channel) {
    pendingResumeChannel = channel;
    notifyListeners();
  }

  Timer? _positionSaveTimer;

  /// Ordered episodes the currently playing channel came from (e.g. a
  /// whole series, season-by-season) — set by `SeriesDetailScreen` when an
  /// episode is opened, so playback can auto-advance near the end (see the
  /// position timer in [play]). Left in place across a switch rather than
  /// cleared, so advancing repeatedly through a season/series just keeps
  /// working — a channel that isn't actually in here (a movie, a live
  /// channel picked afterward) simply finds no match in [_nextInQueue] and
  /// this becomes a no-op until the next episode is opened.
  List<Channel>? _upNextQueue;

  /// Turns a queued episode with no URL yet (Archive: its stream is only
  /// looked up when it's about to play) into a playable one — see [play].
  /// Null for queues whose episodes already carry their URL.
  Future<Channel?> Function(Channel)? _upNextResolver;
  bool _resolvingQueued = false;

  /// The Media Hub streams of the title the full-screen player shows (its
  /// source drawer's), for Vesper AI; null for anything else. Set by
  /// PlayerScreen.
  ArchivePlaybackSources? hubSources;

  /// The speed of what plays: always 1x on live TV ([PlaybackSpeed]).
  double get speed => PlaybackSpeed.instance.speedFor(currentChannel);

  /// The viewer's pick for what plays. Does nothing on live TV.
  Future<void> setSpeed(double speed) async {
    final c = controller;
    final channel = currentChannel;
    if (c == null || channel == null || !PlaybackSpeed.offeredFor(channel)) {
      return;
    }
    PlaybackSpeed.instance.pick(channel, speed);
    debugPrint('Speed: ${PlaybackSpeed.label(speed)} picked');
    notifyListeners();
    await c.setPlaybackSpeed(speed);
    if (controller == c) _watchSpeed(c);
  }

  Timer? _speedTimer;

  /// While [c] plays at another speed than 1x: back to 1x when its sound
  /// can't change speed (Surround passthrough: the player reports 1x), and
  /// the dropped frames in the log once a minute (a weak box at 3x).
  void _watchSpeed(VideoPlayerHdrController c) {
    _speedTimer?.cancel();
    if (speed == PlaybackSpeed.normal) return;
    num? dropped, rendered;
    var ticks = 0;
    _speedTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      final wanted = speed;
      if (controller != c || wanted == PlaybackSpeed.normal) {
        timer.cancel();
        return;
      }
      if (!c.value.isPlaying || c.value.isBuffering) return;
      final stats = await statsOf(c);
      if (controller != c || speed != wanted || stats == null) return;
      final actual = (stats['speed'] as num?)?.toDouble();
      if (actual != null && (actual - PlaybackSpeed.normal).abs() < 0.01) {
        debugPrint('Speed: ${PlaybackSpeed.label(wanted)} refused by the '
            'player (the sound can\'t change speed), back to 1x');
        timer.cancel();
        await setSpeed(PlaybackSpeed.normal);
        TopNotice.show(
            tr('Surround passthrough sends this sound to your receiver as it is, so the speed can\'t change. Turn it off in Settings > Playback to change speed.'),
            duration: const Duration(seconds: 10));
        return;
      }
      final d = stats['dropped'] as num?;
      final r = stats['rendered'] as num?;
      if (d == null || r == null) return;
      if (dropped == null) {
        dropped = d;
        rendered = r;
        return;
      }
      if (++ticks < 12) return;
      debugPrint('Speed: ${PlaybackSpeed.label(wanted)}, ${d - dropped!} '
          'frames dropped, ${r - rendered!} shown in the last minute');
      ticks = 0;
      dropped = d;
      rendered = r;
    });
  }

  /// Same title or episode, another of its streams (the source drawer,
  /// Vesper AI): teardown saves the position and the new player resumes
  /// there; a paused title stays paused.
  Future<void> replaceStream(Channel replacement) async {
    final wasPlaying = controller?.value.isPlaying ?? true;
    await play(replacement);
    final player = controller;
    await initFuture;
    if (!wasPlaying && controller == player) await player?.pause();
  }

  /// The viewer picked another source of the live channel playing (player
  /// options > Sources): the channel keeps its id, name and guide (like the
  /// automatic copy fallback), only the stream changes.
  Future<void> playLiveSource(Channel source) async {
    final playing = currentChannel;
    if (playing == null || source.url == playing.url) return;
    copyFallbackName = source.name;
    _copyFallbackFor = playing.id;
    debugPrint('PlaybackService: source picked -> ${source.name}');
    await play(
        playing.copyWith(url: source.url, httpHeaders: source.httpHeaders),
        recordHistory: false,
        switchSource: true);
  }

  /// Each queued episode's season (channel id -> season), when the show
  /// page knew it: the player's Episodes list jumps by it.
  Map<String, int>? _upNextSeasons;

  void setUpNextQueue(List<Channel>? queue,
      {Future<Channel?> Function(Channel)? resolve,
      Map<String, int>? seasons}) {
    _upNextQueue = queue;
    _upNextResolver = resolve;
    _upNextSeasons = seasons;
  }

  /// The show's episodes while one of them plays (the player's Episodes
  /// list, Kal-el23 2026-11-25), else null: a movie, a live channel, a
  /// one-episode show.
  List<Channel>? get episodeList {
    final queue = _upNextQueue;
    final current = currentChannel;
    if (queue == null || queue.length < 2 || current == null) return null;
    return queue.any((c) => c.id == current.id) ? queue : null;
  }

  /// [episodeId]'s season in [episodeList], when known.
  int? seasonOfEpisode(String episodeId) => _upNextSeasons?[episodeId];

  Channel? get _nextInQueue {
    final queue = _upNextQueue;
    final current = currentChannel;
    if (queue == null || current == null) return null;
    final index = queue.indexWhere((c) => c.id == current.id);
    if (index < 0 || index + 1 >= queue.length) return null;
    return queue[index + 1];
  }

  /// Public alias of [_nextInQueue] — lets the "Up Next" bubble in
  /// [PlayerScreen] show what's coming without duplicating the lookup.
  Channel? get nextUpChannel => _nextInQueue;

  Channel? get _previousInQueue {
    final queue = _upNextQueue;
    final current = currentChannel;
    if (queue == null || current == null) return null;
    final index = queue.indexWhere((c) => c.id == current.id);
    if (index <= 0) return null;
    return queue[index - 1];
  }

  /// Public alias of [_previousInQueue] — lets [PlayerControls]' explicit
  /// "Previous episode" button jump back without duplicating the lookup.
  /// Null (button hidden) for a movie/live channel — anything not actually
  /// in [_upNextQueue] — the same way [nextUpChannel] already behaves.
  Channel? get previousUpChannel => _previousInQueue;

  /// What the last show queue of this run (the show page's episodes) says
  /// comes after [episode]: `known` false = the queue doesn't hold it (no
  /// fetch is made); `next` null with `known` = it was the last one. Home's
  /// Continue Watching keeps a show whose episode was finished while a
  /// later one exists.
  ({bool known, Channel? next}) episodeAfter(Channel episode) {
    final queue = _upNextQueue;
    final index = queue?.indexWhere((c) => c.id == episode.id) ?? -1;
    if (queue == null || index < 0) return (known: false, next: null);
    return (
      known: true,
      next: index + 1 < queue.length ? queue[index + 1] : null
    );
  }

  /// Set when the user dismisses the "Up Next" bubble — reset on every
  /// [play] call, so it only ever suppresses auto-advance for the episode
  /// it was dismissed on, not every episode after it.
  bool _autoAdvanceDismissed = false;

  void dismissAutoAdvance() {
    _autoAdvanceDismissed = true;
    notifyListeners();
  }

  List<Channel> _recentlyPlayed = [];

  /// Most-recently-played items, newest first — the raw material for a
  /// "Continue Watching" row. Filter by id prefix (`xt_vod_`/`xt_ep_`) and
  /// [StorageService.getLastPosition] to find what's actually resumable.
  /// Newest first. Channels and titles of a group locked with the PIN
  /// (`PlaylistManager.isChannelLocked`) are left out while it is locked:
  /// History, Recall, Continue Watching, the launcher rows.
  List<Channel> get recentlyPlayed => _playlistManager.hasGroupsLockedNow
      ? [
          for (final c in _recentlyPlayed)
            if (!_playlistManager.isChannelLocked(c)) c
        ]
      : _recentlyPlayed;

  bool get isPlayingSomething => currentChannel != null;

  /// Bumped (with a notify) each time the viewer's history has been read
  /// from disk ([init], [reloadForViewer]). The launch reads it after the UI
  /// shows, so Home opened at launch fills its history rows only then
  /// (owner, 2026-11-09: no channel rows until a trip to the TV tab).
  int historyLoads = 0;

  Future<void> init() async {
    await _readHistory();
    historyLoads++;
    notifyListeners();
  }

  Future<void> _readHistory() async {
    final raw = await _storage.readCacheFile(_recentlyPlayedCacheKeyForViewer);
    if (raw == null) {
      _recentlyPlayed = [];
      return;
    }
    try {
      // Older M3U history snapshots predate the explicit movie type too.
      // Only M3U profiles use group-title routing; a real Xtream live group
      // named "Movies 24/7" must remain live.
      final m3uIds = _playlistManager.profiles
          .where((p) => !p.isXtream)
          .map((p) => p.id)
          .toSet();
      _recentlyPlayed = (jsonDecode(raw) as List)
          .map((e) => Channel.fromJson(e as Map<String, dynamic>))
          .map((c) =>
              m3uIds.contains(c.playlistId) ? M3uParser.withCatalogType(c) : c)
          .toList();
    } catch (_) {
      _recentlyPlayed = [];
    }
  }

  /// Called by `ViewerProfileService.switchTo` after the active viewer has
  /// already changed — re-reads whichever viewer's recently-played list is
  /// now active (same logic as [init], just callable again later) and
  /// re-stamps `isFavorite` on every item against the newly-active
  /// viewer's own favorites, since these [Channel] objects don't live long
  /// enough to go through `PlaylistSession.restampFavorites`' own pass
  /// over its in-memory catalog lists.
  Future<void> reloadForViewer() async {
    PlaybackSpeed.instance.reset();
    await init();
    for (final c in _recentlyPlayed) {
      c.isFavorite = _playlistManager.isChannelFavorited(c.id);
    }
    notifyListeners();
  }

  /// The last [limit] distinct *live* channels watched, newest first — the
  /// TV layout's "History" popup. [recentlyPlayed] also carries movies/
  /// episodes (Continue Watching), so it's filtered here.
  List<Channel> recentLiveChannels({int limit = 10}) {
    final seen = <String>{};
    final result = <Channel>[];
    for (final c in _recentlyPlayed) {
      if (!c.isLive || !seen.add(c.id)) continue;
      // A playlist this profile turned off (Settings > Playlist Manager).
      if (_playlistManager.isPlaylistOffForViewer(c.playlistId)) continue;
      // A group locked with the PIN.
      if (_playlistManager.isChannelLocked(c)) continue;
      result.add(c);
      if (result.length >= limit) break;
    }
    return result;
  }

  /// Records [channel] in [recentlyPlayed] without playing it — for the
  /// Windows player, which never goes through [play] (see
  /// `DesktopPlayerScreen`'s doc comment) but should still feed History.
  Future<void> recordWatched(Channel channel) => _recordRecentlyPlayed(channel);

  /// Remove the chosen Home history card; resume/watched state remains available.
  /// An episode card represents its series, so remove that series' history entries.
  Future<void> removeFromHistory(Channel channel) async {
    _recentlyPlayed.removeWhere((c) =>
        c.id == channel.id ||
        (channel.seriesId != null &&
            c.seriesId == channel.seriesId &&
            c.playlistId == channel.playlistId));
    await _storage.writeCacheFile(_recentlyPlayedCacheKeyForViewer,
        jsonEncode(_recentlyPlayed.map((c) => c.toJson()).toList()));
    if (!channel.isLive && channel.seriesId == null) {
      await TrackerSync.instance.hidePausedMovie(_storage, channel.id);
    }
    notifyListeners();
  }

  /// The newest [_maxRecentlyPlayed] live channels and [_maxRecentTitles]
  /// movies / episodes of [history] (newest first), in its order.
  @visibleForTesting
  static List<Channel> keepRecentlyPlayed(List<Channel> history) {
    var live = 0, titles = 0;
    return [
      for (final c in history)
        if (c.isLive
            ? ++live <= _maxRecentlyPlayed
            : ++titles <= _maxRecentTitles)
          c
    ];
  }

  /// Movies / TV Shows' History > Delete watched history: the [which] titles
  /// leave the history (and Continue Watching), as Remove from watch history
  /// does one at a time; their resume points stay.
  Future<void> removeTitlesFromHistory(bool Function(Channel c) which) async {
    final before = _recentlyPlayed.length;
    final gone = [
      for (final c in _recentlyPlayed)
        if (!c.isLive && which(c)) c
    ];
    _recentlyPlayed.removeWhere((c) => !c.isLive && which(c));
    if (_recentlyPlayed.length == before) return;
    await _storage.writeCacheFile(_recentlyPlayedCacheKeyForViewer,
        jsonEncode(_recentlyPlayed.map((c) => c.toJson()).toList()));
    for (final c in gone) {
      if (c.seriesId == null) {
        await TrackerSync.instance.hidePausedMovie(_storage, c.id);
      }
    }
    notifyListeners();
  }

  /// Settings > General history clearing, for the active viewer. [live]
  /// true drops the live channels (the "History" popup); false drops the
  /// movies/episodes (Continue Watching) plus their saved positions.
  Future<void> clearRecentlyPlayed({required bool live}) async {
    _recentlyPlayed.removeWhere((c) => c.isLive == live);
    await _storage.writeCacheFile(
      _recentlyPlayedCacheKeyForViewer,
      jsonEncode(_recentlyPlayed.map((c) => c.toJson()).toList()),
    );
    if (!live) {
      await _storage.clearPlaybackPositions();
      await TrackerSync.instance.hideAllPausedMovies(_storage);
    }
    notifyListeners();
  }

  Future<void> _recordRecentlyPlayed(Channel channel) async {
    if (channel.transientPlayback) return;
    if (!channel.isLive) {
      unawaited(_storage.setPlayedAt(
          channel.id, DateTime.now().millisecondsSinceEpoch));
    }
    _recentlyPlayed.removeWhere((c) => c.id == channel.id);
    _recentlyPlayed.insert(0, channel);
    _recentlyPlayed = keepRecentlyPlayed(_recentlyPlayed);
    await _storage.writeCacheFile(
      _recentlyPlayedCacheKeyForViewer,
      jsonEncode(_recentlyPlayed.map((c) => c.toJson()).toList()),
    );
    notifyListeners();
  }

  /// Starts playing [channel]. No-ops if it's already the current channel
  /// (so re-opening the fullscreen view for the channel the mini-player is
  /// already showing doesn't restart it).
  /// Main player as a texture instead of a native (platform) view — the
  /// Settings > General "Compatibility video" switch, on by default for
  /// Android 7 and older (see AppPreferences.compatVideo). Read when a
  /// channel starts, so a change applies from the next channel.
  static bool textureVideo = false;

  static VideoViewType get _viewType =>
      textureVideo ? VideoViewType.textureView : VideoViewType.platformView;

  static final _nativeSurfaceControllers = Expando<bool>();

  /// The view type for [c], remembering whether it draws through the native
  /// video surface (beta): decided when its channel starts, like
  /// [textureVideo], so a settings change never flips a running player.
  static VideoViewType _viewTypeFor(VideoPlayerHdrController c) {
    if (NativeVideoSurface.active && !textureVideo) {
      _nativeSurfaceControllers[c] = true;
    }
    return _viewType;
  }

  /// [VideoPlayerPane] shows a [NativeVideoHole] instead of the platform
  /// view for this controller.
  static bool drawsNativeSurface(VideoPlayerHdrController c) =>
      _nativeSurfaceControllers[c] ?? false;

  /// Whether the current controller uses the restart-applied native beta.
  /// Consult the controller's original choice, not a newly changed setting.
  bool get usesNativeSurface {
    final current = controller;
    return current != null && drawsNativeSurface(current);
  }

  final _nativeSwitchReleases = <VoidCallback>{};

  /// [recordHistory] false: not added to [recentlyPlayed] (History) yet —
  /// the TV guide's Preview on highlight plays every channel the remote
  /// stops on and records it only once it has been watched a while
  /// ([recordWatched]).
  ///
  /// [switchSource]: the same channel from another stream URL (player >
  /// Sources). Without it the same channel id is a no-op (the guide's OK on
  /// the playing channel must not restart it), which swallowed every live
  /// Sources pick since +813 (owner photo, TVA Montreal, 2026-11-18).
  Future<void> play(Channel channel,
      {bool recordHistory = true, bool switchSource = false}) async {
    _playCalls++;
    // V-Musik: a channel / film starting pauses the music.
    if (!kAppStoreBinary && MusicPlayer.supported) {
      unawaited(MusicPlayer.instance.pauseForVideo());
    }
    if (channel.url.isEmpty && resolveLive != null) {
      final resolved = await resolveLive!(channel);
      if (resolved == null || resolved.url.isEmpty) {
        debugPrint('HubLive: no playable stream');
        return;
      }
      channel = resolved;
    }
    if (!usesNativeSurface ||
        !NativeVideoSurface.active ||
        textureVideo ||
        currentChannel?.id == channel.id) {
      return _playChannel(channel, recordHistory, switchSource);
    }
    final release = NativeVideoSurface.retainForPlayerSwitch();
    _nativeSwitchReleases.add(release);
    void finish() {
      _nativeSwitchReleases.remove(release);
      release();
    }

    try {
      await _playChannel(channel, recordHistory, switchSource);
      final initializing = initFuture;
      if (initializing == null) {
        finish();
      } else {
        unawaited(initializing.then((_) => finish(),
            onError: (Object _, StackTrace __) => finish()));
      }
    } catch (_) {
      finish();
      rethrow;
    }
  }

  void _cancelNativeSwitchHolds() {
    for (final release in _nativeSwitchReleases) {
      release();
    }
    _nativeSwitchReleases.clear();
  }

  Future<void> _playChannel(Channel channel,
      [bool recordHistory = true, bool switchSource = false]) async {
    if (channel.id != _copyFallbackFor) copyFallbackName = null;
    _announce(tr('Playing {name}', {'name': channel.name}));
    // A queued episode whose stream isn't known yet (Archive Next / auto-
    // advance): resolve it first. Guarded, so the position timer's repeat
    // calls near the end don't start a second lookup.
    if (channel.url.isEmpty) {
      final resolve = _upNextResolver;
      if (resolve == null || _resolvingQueued) return;
      _resolvingQueued = true;
      Channel? resolved;
      try {
        resolved = await resolve(channel);
      } catch (e) {
        debugPrint('PlaybackService: up-next lookup failed: $e');
      } finally {
        _resolvingQueued = false;
      }
      if (resolved == null || resolved.url.isEmpty) {
        error = tr('No playable stream for this title.');
        notifyListeners();
        return;
      }
      channel = resolved;
    }
    // Archive titles, Media Hub Live TV channels and recordings belong to
    // no playlist (see ArchiveService, RecordingService). Live TV channels
    // hit this on the Formuler: "This playlist is disabled" (+625).
    if (!Channel.isArchiveId(channel.rawId) &&
        !Channel.isHubLiveId(channel.rawId) &&
        !Channel.isRecordingId(channel.rawId) &&
        !_playlistManager.isPlaylistEnabled(channel.playlistId)) {
      error = _playlistManager.isPlaylistOffForViewer(channel.playlistId)
          ? tr(
              'This playlist is off for this profile — turn it on in Settings > Playlist Manager to watch.')
          : tr(
              'This playlist is disabled on this device — enable it in Settings > Playlist Manager to watch.');
      notifyListeners();
      return;
    }
    // A group locked with the parental PIN (hold OK on a group > Lock with
    // PIN): opened only from its group, with the PIN.
    if (_playlistManager.isChannelLocked(channel)) {
      debugPrint('GroupLock: ${channel.name} is in a locked group '
          '(not played)');
      error = tr(
          'This channel is in a group locked with the PIN. Open the group with the PIN to watch it.');
      notifyListeners();
      return;
    }
    // A Media Hub source switch keeps the title ID (and its resume point)
    // but supplies a different file URL. Only the identical file is a no-op.
    if (!_replaySame &&
        currentChannel?.id == channel.id &&
        controller != null &&
        currentChannel?.url == channel.url) {
      return;
    }
    if (!_replaySame &&
        currentChannel?.id == channel.id &&
        controller != null &&
        !switchSource &&
        !Channel.isArchiveId(channel.rawId)) {
      return;
    }

    final gen = ++_playGen;
    // A recording uses this playlist's only connection: ask first (the
    // app shows the Stop recording / Cancel popup, see main.dart).
    final confirm = confirmOpen;
    if (confirm != null && !await confirm(channel)) return;
    if (gen != _playGen) return;
    // Connection check (Settings > Playback, off by default): the account
    // full = the same channel from another playlist. Asked while the old
    // stream still plays, so its connection counts as this one's.
    final picked = await ConnectionCheck.instance.pick(channel,
        replacingPlaylist:
            controller != null ? currentChannel?.playlistId : null);
    if (gen != _playGen) return;
    if (picked != null) channel = picked;
    // The channel being recorded plays from the recorder's local tap, so
    // both share one provider connection.
    final openUrl = await openUrlFor?.call(channel) ?? channel.url;
    if (gen != _playGen) return;
    if (channel.isLive) debugPrint(livePlayLogLine(channel, openUrl));

    // Leaving a Tuliprox stream: it ends on the server first, so the new
    // channel finds a one-connection account free instead of waiting for
    // Tuliprox to notice the closed connection (uzumaki, 2026-11-23). Only
    // when its stream is known (player routes); at most 1.5 s.
    final leaving = currentChannel;
    if (leaving != null && leaving.url != channel.url) {
      await Tuliprox.instance
          .release(leaving)
          .timeout(const Duration(milliseconds: 1500), onTimeout: () {});
      if (gen != _playGen) return;
      // Leaving a usenet stream: its engine session closes once the old
      // player is gone ([UsenetStreams.leave]).
      if (!kAppStoreBinary &&
          UsenetStreams.instance.isSessionUrl(leaving.url)) {
        final old = leaving.url;
        unawaited(Future.delayed(const Duration(seconds: 5),
            () => UsenetStreams.instance.leave(old)));
      }
    }

    if (await _reuseNativeLive(channel, openUrl, recordHistory)) return;
    if (gen != _playGen) return;

    // Before the teardown: it reads currentChannel for the old title's
    // resume save, so only the flag changes here.
    switching = true;
    await _teardown();
    if (gen != _playGen) return;
    if (NativeVideoSurface.active && !textureVideo) {
      await NativeVideoSurface.prepareNewPlayer();
      if (gen != _playGen) return;
    }
    _livePausedAt = null;
    final pending = _pendingCatchup;
    _pendingCatchup = null;
    catchup =
        pending != null && pending.channel.id == channel.id ? pending : null;
    final session = catchup;
    _watchCatchupStart(session);
    currentChannel = channel;
    final speed = PlaybackSpeed.instance.playing(channel, queue: _upNextQueue);
    Tuliprox.instance.noteStarted(channel);
    _checkTuliproxSlate(channel);
    error = null;
    reconnectStatus = null;
    _autoAdvanceDismissed = false;
    // Real playback has started — whatever cold-launch pill this might
    // have been about has nothing left to offer, whether this is the same
    // channel or a different one the user picked instead.
    pendingResumeChannel = null;
    notifyListeners();
    if (recordHistory) unawaited(_recordRecentlyPlayed(channel));

    // Confirmed on real hardware as the cause of a live channel looking
    // "stuck paused": a live id can carry a *stale* saved position from
    // a completely unrelated past session (the periodic save below used
    // to write one unconditionally, live or not), and seeking a live
    // stream to an old position lands outside its actual sliding DVR
    // window — the player then just sits there buffering/frozen instead
    // of joining live. A live channel has no meaningful "resume point" at
    // all, so this is skipped entirely rather than trying to validate the
    // saved value.
    // rawId, not the composite `id` — Channel.isLiveId documents that it
    // expects the raw, unprefixed id. Confirmed as a real regression:
    // with `id` here this always read false for a real live channel,
    // silently reintroducing the exact "stuck paused" bug described
    // above (a live channel getting treated as if it had a saved VOD
    // resume position).
    final isLive = channel.isLive;
    final savedPositionMs = isLive || channel.transientPlayback
        ? 0
        : _storage.getLastPosition(channel.id);
    // A resume point in ms starts the player there; a fraction (length
    // unknown until ready) keeps the seek below.
    final startHintMs =
        savedPositionMs > 0 && _storage.isResumeFraction(channel.id)
            ? null
            : savedPositionMs;
    final newController = createController(
      openUrl,
      // The playlist's DNS (PlaylistDns) for the player (StreamDns.java); a
      // movie / episode says so, and where it starts, before its first start
      // (VodBuffering).
      httpHeaders: VodBuffering.withOnDemandHint(
          PlaylistDns.instance.streamHeaders(channel), channel,
          startMs: startHintMs),
      closedCaptionFile: channel.subtitleUrl != null
          ? _loadCaptions(channel.subtitleUrl!)
          : null,
    );
    controller = newController;
    _watchRestartLoop(newController, channel);
    switching = false;
    playingSince = DateTime.now();

    initFuture = newController
        .initialize(viewType: _viewTypeFor(newController))
        .then((_) async {
      PerfDiagnostics.mark('videoInit');
      if (controller != newController) return;
      if (session != null) _catchupStarted(session, newController);
      await VodBuffering.configure(newController, channel);
      if (controller != newController) return;
      if (session == null) unawaited(_startTimeshift(newController, channel));
      if (savedPositionMs > 0) {
        var seekMs = savedPositionMs;
        // A Trakt/Simkl resume point saved as a fraction (length unknown
        // until now): the real time, then the flag goes.
        if (_storage.isResumeFraction(channel.id)) {
          seekMs = (savedPositionMs /
                  StorageService.resumeFractionScale *
                  newController.value.duration.inMilliseconds)
              .round();
          await _storage.clearResumeFraction(channel.id);
        }
        // Already there when the player started at the saved place
        // (startHintMs): a seek would load it all again.
        final at = startHintMs == null ? null : await newController.position;
        if (at == null || (at.inMilliseconds - seekMs).abs() > 2000) {
          await newController.seekTo(Duration(milliseconds: seekMs));
        }
      }
      // Surface first, then play. The video view (a platform view) is only
      // built once this controller reads as initialized; playing before
      // that meant the decoder started with no surface and got one
      // mid-stream, which some TV boxes' decoders answer with a restart:
      // one frame, black until the next keyframe, then the picture
      // (Formuler, Timeline guide, owner 2026-10-18).
      if (controller == newController) {
        notifyListeners();
        await SchedulerBinding.instance.endOfFrame;
        // The native surface had the player before it prepared (no view
        // to wait for): ~0.3 s sooner on every start (owner, 2026-11-19).
        if (!NativeVideoSurface.active || textureVideo) {
          await Future<void>.delayed(const Duration(milliseconds: 250));
        }
      }
      // Switched channel meanwhile: this controller is already disposed.
      if (controller != newController) return;
      if (session != null) {
        await CatchupSession.markFinite(newController);
        if (controller != newController) return;
        // Watched before the start seek: a `.ts` request can wait a few
        // seconds for its start point to download ([_seekToCatchupStart]),
        // and an error meanwhile must still reach the catch-up retry.
        _watchCatchupEnd(newController, session);
        if (session.startOffset > Duration.zero) {
          await _seekToCatchupStart(newController, session);
        }
        if (controller != newController) return;
      }
      // The next episode / a catch-up skip keeps the viewer's speed (a
      // new player is at 1x, which is all a live channel ever gets).
      if (speed != PlaybackSpeed.normal) {
        await newController.setPlaybackSpeed(speed);
      }
      await newController.play();
      _watchSpeed(newController);
      unawaited(AudioTrackPreferences.apply(_storage, channel, newController,
          isCurrent: () => controller == newController));
      // Fire TV/Android TV boxes otherwise sleep the screen mid-stream on
      // idle-input timeout, exactly like they would for any non-video app —
      // there was nothing here telling the OS playback is active.
      unawaited(WakelockPlus.enable());
      // Trakt/Simkl: titles registered by their page, provider movies by
      // their TMDB id (a no-op otherwise).
      if (!channel.transientPlayback) {
        unawaited(WatchTracker.instance.startedChannel(channel));
      } else {
        _watchOneOffQueueEnd(newController, channel);
      }
      // A Silo server's play: its heartbeat + position (a no-op otherwise).
      SiloSessions.instance.playing(channel.url, () {
        final c = controller;
        if (c != newController || !c!.value.isInitialized) return null;
        return (position: c.value.position, paused: !c.value.isPlaying);
      });
      if (isLive) unawaited(_recordRealResolution(newController, channel));
      unawaited(DisplayMatch.start(
          _storage,
          newController,
          () =>
              controller == newController && currentChannel?.id == channel.id));
      // Catch-up: the live channel is what a restart resumes.
      await _storage.setLastChannelId(session?.live.id ?? channel.id);
      // Live streams report zero/unknown duration — that's fine, it just
      // means StorageService.getWatchedFraction has nothing to compute a
      // percentage from for those, which is the correct outcome (a live
      // channel doesn't have a "% watched").
      final duration = newController.value.duration;
      if (duration > Duration.zero) {
        await _storage.setLastDuration(channel.id, duration.inMilliseconds);
      }
      notifyListeners();
    }).catchError((e) async {
      if (session != null) {
        if (catchup == session) _onCatchupError(session, newController, e);
        return;
      }
      // A `.ts` that was really HLS: once more as HLS, through [play]
      // (clearing currentChannel lets it past its same-channel guard).
      if ((await learnHlsHost(channel.url, e) ||
              unlearnHlsUrl(channel.url, e)) &&
          currentChannel?.id == channel.id) {
        currentChannel = null;
        unawaited(play(channel));
        return;
      }
      // Any other link the player couldn't read: what did it really serve?
      final sniff = await _sniffUnreadable(channel, e);
      if (currentChannel?.id != channel.id) return;
      // A `.strm`-style reply (Jellyfin/Emby debrid libraries): the body
      // is just the real link — play that.
      if (sniff?.kind == 'link') {
        currentChannel = null;
        unawaited(play(channel.copyWith(url: sniff!.text)));
        return;
      }
      if (sniff?.kind == 'hls') {
        _hlsUrls.add(channel.url);
        currentChannel = null;
        unawaited(play(channel));
        return;
      }
      // A DASH manifest behind a link without `.mpd` (ESPN (CLARO TV+),
      // moto g(60), LOG-SWFYNR): opened as a file, no reader took it.
      if (retryAsDash(channel.url, sniff)) {
        debugPrint('PlaybackService: the link serves a DASH manifest, '
            'opening it as DASH');
        currentChannel = null;
        unawaited(play(channel));
        return;
      }
      if (await _retryOnBackupServers(channel, e)) return;
      if (_retryOnCopy(channel)) return;
      error = sniff == null ? e.toString() : '$e\n${sniff.tag}';
      _noteTuliproxRefusal(channel, error!);
      notifyListeners();
    });

    _positionSaveTimer?.cancel();
    _positionSaveTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _noteCatchupPlace();
      final c = controller;
      final ch = currentChannel;
      // See the doc comment above `isLive` — never persist a "resume
      // point" for a live channel in the first place, not just skip
      // reading one back.
      if (c != null &&
          ch != null &&
          !ch.transientPlayback &&
          c.value.isInitialized &&
          !ch.isLive &&
          // A "being downloaded" clip: no resume point, and no auto-advance
          // (its last 30 s are all of it).
          !ArchiveReadyWatch.instance.isClip(ch.id, c.value.duration)) {
        _storage.setLastPosition(ch.id, c.value.position.inMilliseconds);
        final duration = c.value.duration;
        if (duration > Duration.zero) {
          _storage.setLastDuration(ch.id, duration.inMilliseconds);
          // A Tuliprox movie / episode: its server keeps it too.
          unawaited(Tuliprox.instance
              .noteVodProgress(ch, c.value.position, duration));
          // Auto-advance a season/series near the end (Settings >
          // Playback > Up Next; a user missed every episode's last seconds,
          // 1.0.51).
          final remaining = duration - c.value.position;
          final mode = _storage.getUpNextMode();
          final due = switch (mode) {
            'off' => false,
            'end' => c.value.isCompleted ||
                remaining <= const Duration(milliseconds: 500),
            _ => remaining <= const Duration(seconds: 30),
          };
          if (due && !_autoAdvanceDismissed) {
            final next = _nextInQueue;
            if (next != null) unawaited(play(next));
          }
        }
      }
    });

    notifyListeners();
  }

  /// The live list's 4K tag ([Real4kChannels]): what [channel] really
  /// decodes at, read a few seconds in (the size is 0 until the first
  /// frame) and again later (adaptive streams settle on their top
  /// rendition).
  Future<void> _recordRealResolution(
      VideoPlayerHdrController c, Channel channel) async {
    for (final wait in const [Duration(seconds: 4), Duration(seconds: 12)]) {
      await Future<void>.delayed(wait);
      if (controller != c ||
          currentChannel?.id != channel.id ||
          !c.value.isInitialized) {
        return;
      }
      final size = c.value.size;
      Real4kChannels.record(
          channel.id, size.width.round(), size.height.round());
      // The settled size, for Multiview's picker tags (720p / 1080p / 4K).
      if (wait.inSeconds == 12 && size.height >= 240) {
        unawaited(_playlistManager.recordMeasured(
            channel,
            ProbeResult(
                ok: true,
                at: DateTime.now(),
                width: size.width.round(),
                height: size.height.round())));
      }
    }
  }

  /// Plays [live]'s catch-up from [at] (anywhere in its archive; older is
  /// clamped to the oldest the provider keeps). Within
  /// [CatchupSession.liveEdge] of now it plays the live channel instead.
  /// [toProgrammeEnd]: stop at the end of the programme on at [at] (when
  /// the setting asks for it); false for a paused live channel resuming
  /// through catch-up, which carries on like the channel.
  Future<void> playCatchup(Channel live, DateTime at,
      {bool retry = false, bool toProgrammeEnd = true}) async {
    final gen = ++_catchupGen;
    final now = clock();
    if (!live.hasCatchup || now.difference(at) < CatchupSession.liveEdge) {
      return _playLive(live);
    }
    final oldest = CatchupSession.oldest(live, now);
    final from = at.isBefore(oldest) ? oldest : at;
    final start = CatchupSession.floorToMinute(from);
    final span = CatchupSession.spanFrom(start, now);
    final url = CatchupSession.linkFor(live, _profileFor(live.playlistId),
        start: start, span: span, now: now, ext: catchupFormat.extFor(live));
    if (url == null) {
      debugPrint('Catchup: no link for ${live.name} (${live.catchupKind})');
      error = tr('Catch-up is not available for this channel.');
      notifyListeners();
      return;
    }
    if (gen != _catchupGen) return;
    final ch = CatchupSession.channelFor(live, start, url);
    if (!retry) _catchupErrors.clear();
    final guide = catchupGuide;
    final until =
        toProgrammeEnd && guide != null && !_storage.getCatchupKeepPlaying()
            ? CatchupSession.programmeAt(guide(live), from)?.stop
            : null;
    _pendingCatchup = CatchupSession(
        live: live,
        requestStart: start,
        channel: ch,
        startOffset: from.difference(start),
        until: until);
    // Asking again from the same minute (a retry) is still a real switch.
    if (currentChannel?.id == ch.id) currentChannel = null;
    final profile = _profileFor(live.playlistId);
    debugPrint('Catchup: ${live.name} from ${start.toIso8601String()} '
        '+${from.difference(start).inSeconds}s, ${span.inMinutes} min · '
        '${live.catchupKind?.name} ${CatchupSession.linkShape(url)} · '
        'server offset ${profile?.serverTimeOffsetMinutes ?? '-'} min · '
        'archive ${live.catchupDays} d');
    // Recall / Last channels return to the live channel.
    unawaited(_recordRecentlyPlayed(live));
    _catchupAskedAt = now;
    await play(ch);
  }

  /// Where this catch-up is in its programme, for picking it again later
  /// in the guide ([CatchupResume]); [leaving] = the last note before the
  /// player closes.
  void _noteCatchupPlace({bool leaving = false}) {
    final s = catchup;
    final c = controller;
    final guide = catchupGuide;
    if (s == null ||
        c == null ||
        guide == null ||
        !c.value.isInitialized ||
        currentChannel?.id != s.channel.id ||
        // Not at its start point yet (the seek there hasn't landed).
        c.value.position < s.startOffset) {
      return;
    }
    try {
      CatchupResume.noteSession(s, guide(s.live), s.playhead(c.value.position),
          leaving: leaving);
    } catch (e) {
      debugPrint('Catchup: place not noted ($e)');
    }
  }

  /// Back to now: leaves catch-up for its live channel. The catch-up
  /// player is released first (play -> _teardown awaits its dispose), so a
  /// one-connection account never holds two streams.
  Future<void> backToLive() async {
    final s = catchup ?? _pendingCatchup;
    _catchupGen++;
    if (s == null) return;
    await _playLive(s.live);
  }

  /// A seek on [c] from the player's skips, bar or remote (GitHub #31). In
  /// a `.ts` catch-up a target outside what the player holds starts a new
  /// request from that time ([CatchupFormat.seekInMemory]: one request,
  /// ~5 s on a slow panel) instead of media3 searching the long file (one
  /// request per guess: 18.3 s for 4 min there). Anything else seeks.
  Future<void> seekPlayer(VideoPlayerHdrController c, Duration target) async {
    final s = catchup;
    if (s == null ||
        c != controller ||
        currentChannel?.id != s.channel.id ||
        _catchupIsHls(s)) {
      return c.seekTo(target);
    }
    final position = c.value.position;
    final ahead = ((await statsOf(c))?['bufferedMs'] as num?)?.toInt();
    if (controller != c || catchup != s) return;
    if (CatchupFormat.seekInMemory(position, target, ahead)) {
      return c.seekTo(target);
    }
    final at = s.playhead(target);
    debugPrint('Catchup: skip ${_clockText(position)} -> '
        '${_clockText(target)} is outside what is loaded '
        '(${((ahead ?? 0) / 1000).toStringAsFixed(1)} s ahead): a new request '
        'from ${at.toUtc().toIso8601String()}');
    await playCatchup(s.live, at, toProgrammeEnd: s.until != null);
  }

  /// How long a new `.ts` catch-up request waits at most for its start point
  /// to download ([_seekToCatchupStart]); it gives up sooner when the
  /// download stops growing for [_catchupStartStall].
  static const _catchupStartWait = Duration(seconds: 15);
  static const _catchupStartStall = Duration(seconds: 2);
  static const _catchupStartPoll = Duration(milliseconds: 200);

  /// Takes a new catch-up request [c] to [s]'s start point (the request
  /// starts on the whole minute before it). A `.ts` request first waits,
  /// paused on its first picture, until the player has downloaded that far,
  /// then seeks in memory: seeking at once made media3 search the long file
  /// one request at a time (TsBinarySearchSeeker), 17-26 s of still picture
  /// for a 5-52 s offset on a panel answering in 1.2 s, where the download
  /// itself brings ~15 s of video a second (GitHub #31, LOG-QXWZUW, Shield).
  /// Not known, stalled or too slow = seeks as before. HLS seeks at once
  /// (one segment at that time).
  Future<void> _seekToCatchupStart(
      VideoPlayerHdrController c, CatchupSession s) async {
    final target = s.startOffset;
    if (!_catchupIsHls(s)) {
      final watch = Stopwatch()..start();
      var waited = Duration.zero;
      var still = Duration.zero;
      int? last;
      while (true) {
        final ahead = ((await statsOf(c))?['bufferedMs'] as num?)?.toInt();
        if (controller != c || catchup != s) return;
        // An error is the end watcher's ([_watchCatchupEnd]): it asks again.
        if (c.value.hasError) return;
        final position = c.value.position;
        if (CatchupFormat.seekInMemory(position, target, ahead)) {
          if (waited > Duration.zero) {
            debugPrint('Catchup: start point +${target.inSeconds}s downloaded '
                'after ${(watch.elapsedMilliseconds / 1000).toStringAsFixed(1)}'
                ' s, seeking in memory');
          }
          break;
        }
        final got = ahead ?? 0;
        still = last != null && got <= last
            ? still + _catchupStartPoll
            : Duration.zero;
        last = got;
        if (waited >= _catchupStartWait || still >= _catchupStartStall) {
          debugPrint('Catchup: start point +${target.inSeconds}s not '
              'downloaded after '
              '${(watch.elapsedMilliseconds / 1000).toStringAsFixed(1)} s '
              '(${(got / 1000).toStringAsFixed(1)} s ahead), seeking in the '
              'file');
          break;
        }
        await Future<void>.delayed(_catchupStartPoll);
        waited += _catchupStartPoll;
      }
    }
    await c.seekTo(target);
  }

  /// An HLS catch-up seeks by asking for the one segment at that time.
  static bool _catchupIsHls(CatchupSession s) {
    final url = s.channel.url;
    return CatchupFormat.isHls(s) ||
        url.toLowerCase().contains('m3u8') ||
        _streamUsesHls(url);
  }

  static String _clockText(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  Future<void> _playLive(Channel live) async {
    _pendingCatchup = null;
    debugPrint('Catchup: back to live ${live.name}');
    final c = controller;
    // Already on it (a short pause): just carry on.
    if (currentChannel?.id == live.id && c != null) {
      _livePausedAt = null;
      await c.play();
      notifyListeners();
      return;
    }
    await play(live);
  }

  /// Dispatcharr switched the playing live channel to its stream [name]
  /// on the server (`Dispatcharr.switchChannelTo`). Through the open
  /// connection the new stream reaches the screen only once the buffered
  /// video has played (10-30 s), then ExoPlayer stumbles on the splice
  /// (timestamps jump back, the format changes) until a new player: 29-42 s
  /// per pick on AMD's Box R (2026-11-21, LOG-HZQBLZ). [after] the switch
  /// (`Dispatcharr.reconnectDelay`) a fresh connection starts on the new
  /// stream, so the channel reconnects then.
  ///
  /// [hold] keeps the channel on the server meanwhile: Dispatcharr stops a
  /// channel the moment its last viewer leaves (shutdown delay 0 by
  /// default) and the next one restarts it on its first stream, and the
  /// old player must go before the new one starts (the S905X4 boxes have
  /// one 4K HEVC decoder). The same player re-takes the stream when it can
  /// (native surface, like a zap), else [play] opens a new one after
  /// closing the old. Nothing happens when the channel changed, catch-up
  /// started, the viewer paused, another switch followed (it reconnects
  /// instead), or the channel can't be held.
  Future<void> reconnectAfterServerSwitch(Duration after, String name,
      [ServerHold? hold]) async {
    final gen = ++_serverSwitchGen;
    final c = controller;
    final ch = currentChannel;
    if (c == null ||
        ch == null ||
        !ch.isLive ||
        catchup != null ||
        !c.value.isPlaying) {
      return;
    }
    final start = clock();
    bool stillOn() =>
        gen == _serverSwitchGen &&
        controller == c &&
        currentChannel?.id == ch.id &&
        currentChannel?.url == ch.url &&
        catchup == null &&
        !(_viewerPausedAt != null && !_viewerPausedAt!.isBefore(start));
    debugPrint('SourceSwitch: Dispatcharr switched to $name, reconnecting in '
        '${after.inSeconds} s');
    await Future<void>.delayed(after);
    if (!stillOn()) {
      debugPrint('SourceSwitch: channel changed or paused, no reconnect');
      return;
    }
    // Recorded now: the player plays the recorder's copy, not the server.
    final openUrl = await openUrlFor?.call(ch) ?? ch.url;
    if (openUrl != ch.url) {
      debugPrint('SourceSwitch: playing from a recording, no reconnect');
      return;
    }
    final release = hold == null ? null : await hold(ch);
    if (hold != null && release == null) {
      debugPrint('SourceSwitch: the channel could not be held, no reconnect');
      return;
    }
    try {
      if (!stillOn()) return;
      if (await _reuseNativeLive(ch, openUrl, false)) {
        debugPrint('SourceSwitch: reconnected (same player)');
        return;
      }
      if (!stillOn()) return;
      // Past play's same-channel no-op (as the HLS retry does).
      currentChannel = null;
      await play(ch, recordHistory: false);
      await initFuture?.timeout(const Duration(seconds: 20), onTimeout: () {});
      debugPrint('SourceSwitch: reconnected (new player)');
    } catch (e) {
      debugPrint('SourceSwitch: reconnect failed ($e)');
    } finally {
      await release?.call();
    }
  }

  int _serverSwitchGen = 0;

  /// The newest [watchSourceSwitch]; older ones stop.
  int _switchWatchGen = 0;

  /// [watchSourceSwitch]es running ([_freezeGuard] waits for them).
  int _switchWatches = 0;

  /// When the viewer last paused (Play/Pause), so [watchSourceSwitch]
  /// never undoes their own pause.
  DateTime? _viewerPausedAt;

  static const _statsChannel = MethodChannel('vespertv/stats');

  /// After a server switched the open live stream to another source
  /// (Tuliprox, [Tuliprox.switchTo]): the new source only reaches the screen
  /// once the buffered video has played (often ~25 s), and its timestamps
  /// jump there. ExoPlayer was then left paused, or with the picture stuck
  /// while the sound went on, until Pause/Play (owner, 2026-11-19, Homatics).
  /// From the switch on, this gives a stuck picture one Pause/Play and a
  /// pause the viewer didn't ask for a Play (no reconnect: the old automatic
  /// reload fought the provider's connection limit). Also a refused switch
  /// the server undid (it opened the old source again: the same jump) and,
  /// before the expected arrival, a jump from an earlier try: owner,
  /// 2026-11-24, Tuliprox 3.3.207, picture stuck 21 s after a refused
  /// switch, 10 s into the next one's watch. A newer watch replaces this
  /// one. Returns true once the picture moves after the arrival, false when
  /// the channel or player changed, a newer watch began or nothing settled
  /// in time. Android only.
  ///
  /// [onPicture]: the new source's picture is on screen (the first frames
  /// moving after the arrival), said before the watch ends: "landed" waits
  /// for 2 s of steady picture, and the "Source changed" message came ~2 s
  /// after the new picture (owner's video, Homatics 1095, 2026-11-30).
  Future<bool> watchSourceSwitch({void Function()? onPicture}) async {
    _switchWatches++;
    try {
      return await _watchSourceSwitch(onPicture);
    } finally {
      _switchWatches--;
    }
  }

  Future<bool> _watchSourceSwitch(void Function()? onPicture) async {
    final c = controller;
    final ch = currentChannel;
    if (c == null ||
        ch == null ||
        kIsWeb ||
        !(Platform.isAndroid || debugSourceSwitchAnywhere)) {
      return false;
    }
    final gen = ++_switchWatchGen;
    final start = clock();
    final id = SubtitleTracks.playerIdOf(c);
    Future<Map<Object?, Object?>?> stats() async {
      try {
        return await _statsChannel
            .invokeMapMethod<Object?, Object?>('getStats', {'playerId': id});
      } catch (_) {
        return null;
      }
    }

    final first = await stats();
    final bufferedMs = (first?['bufferedMs'] as num?)?.toInt() ?? 0;
    var arrival = start.add(Duration(milliseconds: bufferedMs));
    debugPrint(
        'SourceSwitch: lands in ~${(bufferedMs / 1000).toStringAsFixed(1)} s');
    // After the jump the player reads only the new source (the jump reset
    // its load): any frame from here on is the new picture, so the count
    // starts there (the first poll can already see it move).
    int? lastFrames;
    if (await _skipToNewSource(c, gen, start, bufferedMs)) {
      arrival = clock();
      lastFrames = ((await stats())?['rendered'] as num?)?.toInt();
    }
    var told = false;
    void tell() {
      if (told) return;
      told = true;
      onPicture?.call();
    }

    final deadline = arrival.add(const Duration(seconds: 25));
    var stuckPolls = 0;
    var movingPolls = 0;
    var nudges = 0;
    while (clock().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (gen != _switchWatchGen) return false;
      if (controller != c || currentChannel?.id != ch.id) return false;
      final now = clock();
      final m = await stats();
      final frames = (m?['rendered'] as num?)?.toInt();
      final known = frames != null && lastFrames != null;
      final moved = frames != null && lastFrames != null && frames > lastFrames;
      lastFrames = frames ?? lastFrames;
      final viewerPaused =
          _viewerPausedAt != null && _viewerPausedAt!.isAfter(start);
      if (viewerPaused) return false;
      // Before the expected arrival only a picture stuck while playing
      // counts (the source landed early): not playing there is the old
      // source buffering.
      final early = now.isBefore(arrival.subtract(const Duration(seconds: 1)));
      if (!c.value.isPlaying) {
        if (early) {
          stuckPolls = movingPolls = 0;
          continue;
        }
        if (nudges >= 3) return false;
        nudges++;
        debugPrint('SourceSwitch: paused on its own, Play');
        await c.play();
        stuckPolls = 0;
        continue;
      }
      if (moved) {
        stuckPolls = 0;
        if (!now.isBefore(arrival)) {
          if (!told) {
            debugPrint('SourceSwitch: new picture after '
                '${now.difference(start).inMilliseconds} ms');
          }
          tell();
        }
        // Two seconds of moving picture after the arrival: landed.
        if (++movingPolls >= 4 && now.isAfter(arrival)) {
          debugPrint('SourceSwitch: landed after '
              '${now.difference(start).inMilliseconds} ms, $nudges nudge(s)');
          tell();
          notifyListeners();
          return true;
        }
        continue;
      }
      movingPolls = 0;
      if (!known) continue;
      if (++stuckPolls >= 3 && nudges < 3) {
        nudges++;
        stuckPolls = 0;
        debugPrint('SourceSwitch: picture stuck'
            '${early ? ' (landed early)' : ''}, Pause/Play');
        await c.pause();
        await Future<void>.delayed(const Duration(milliseconds: 200));
        if (controller != c) return false;
        await c.play();
      }
    }
    debugPrint(
        'SourceSwitch: no steady picture by the deadline, $nudges nudge(s)');
    return false;
  }

  /// Tests: [watchSourceSwitch] off Android too (the suite runs on Windows).
  @visibleForTesting
  static bool debugSourceSwitchAnywhere = false;

  /// The player holds at least this much of the old source after a switch:
  /// worth jumping over ([_skipToNewSource]).
  static const _skipQueueMs = 4000;

  /// More of the copy than this unread past the player's buffer = the viewer
  /// is behind on purpose (a pause, a rewind): their place stays.
  static const _skipUnreadMs = 6000;

  /// After a server switched the live stream to another source (Tuliprox's
  /// failover, any server splicing the next source into the same stream),
  /// the player still holds [bufferedMs] of the old one: the provider's
  /// start-up burst queued it there (owner's Homatics, 1091, Tuliprox:
  /// 26 s queued, the new source on screen 26.7 s after the switch; "not
  /// everyone use this same server. We have to find a way to dump that
  /// queued time"). With Live pause & rewind's copy on, the newest bytes of
  /// the copy are already the new source: jump there (the copy's live edge,
  /// a keyframe ~1 s behind its newest byte; its time index counts a switch
  /// as a jump) instead of playing the old one out. Only when that queue is
  /// all the player is behind ([_skipUnreadMs]): a viewer who paused or
  /// rewound keeps their place. Waits 1.5 s first so the new source's
  /// keyframes are in the copy. True = jumped.
  Future<bool> _skipToNewSource(VideoPlayerHdrController c, int gen,
      DateTime start, int bufferedMs) async {
    if (bufferedMs < _skipQueueMs) return false;
    if (_timeshiftPlayer != c || timeshift.value == null) {
      debugPrint('SourceSwitch: no Live pause & rewind copy, the old source '
          'plays out');
      return false;
    }
    // How far behind the picture was BEFORE the switch (the last poll, at
    // most a second old): the new source's own start-up burst lands in the
    // copy within a second of the switch, and a fresh state then reads as
    // far behind on purpose (Homatics 1093: 49 s "behind" with 30 s queued,
    // no pause).
    final before = timeshift.value ?? await LiveTimeshift.state(c);
    if (before == null || !before.on) return false;
    final unreadMs = before.behind.inMilliseconds - bufferedMs;
    if (unreadMs > _skipUnreadMs) {
      debugPrint('SourceSwitch: ${before.behind.inSeconds} s behind live on '
          'purpose (paused or rewound), the old source plays out');
      return false;
    }
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (gen != _switchWatchGen || controller != c || _timeshiftPlayer != c) {
      return false;
    }
    if (_viewerPausedAt != null && _viewerPausedAt!.isAfter(start)) {
      return false;
    }
    final next = await LiveTimeshift.jump(c, const Duration(days: 1));
    if (gen != _switchWatchGen || controller != c) return false;
    if (next == null || !next.on) {
      debugPrint('SourceSwitch: the copy could not jump, the old source '
          'plays out');
      return false;
    }
    if (_timeshiftPlayer == c) {
      // The new source's own delay is learned again from here.
      _timeshiftAtLive(next.behind);
      timeshift.value =
          next.tracked(_timeshiftOwnDelay, wentBack: _timeshiftAway);
    }
    if (!c.value.isPlaying) await c.play();
    debugPrint('SourceSwitch: skipped ~${(bufferedMs / 1000).round()} s of '
        'the old source in the copy, now ${next.behind.inSeconds} s behind '
        'live');
    return true;
  }

  /// Play/Pause from the remote or the bar. Pausing a live channel with
  /// catch-up remembers when; Play after [timeshiftAfter] resumes from
  /// that moment through catch-up (owner, 2026-10-27: pause = timeshift),
  /// sooner the live player's buffer simply carries on.
  Future<void> togglePlayPause() async {
    final c = controller;
    final ch = currentChannel;
    if (c == null) return;
    if (c.value.isPlaying) {
      _viewerPausedAt = clock();
      // Live pause & rewind: the picture leaves the viewer's live here.
      if (_timeshiftPlayer == c && !_timeshiftAway) {
        _timeshiftAway = true;
        _timeshiftAwayByPause = true;
      }
      if (ch != null && ch.hasCatchup) _livePausedAt = clock();
      await c.pause();
      notifyListeners();
      return;
    }
    final pausedAt = _livePausedAt;
    _livePausedAt = null;
    // Live pause & rewind kept everything since the pause: Play carries on
    // from the paused frame, no catch-up request.
    final ts = timeshift.value;
    final kept = ts != null &&
        pausedAt != null &&
        clock().difference(pausedAt) < ts.window - const Duration(seconds: 10);
    if (!kept &&
        ch != null &&
        ch.hasCatchup &&
        pausedAt != null &&
        clock().difference(pausedAt) > timeshiftAfter) {
      await playCatchup(ch, pausedAt, toProgrammeEnd: false);
      return;
    }
    await c.play();
    notifyListeners();
  }

  // ------------------------------------------------ Live pause & rewind

  /// Live pause & rewind on the playing live channel ([LiveTimeshift]):
  /// where the picture is, null when off (not live, HLS, the setting, not
  /// Android). Polled every second while it's on.
  final timeshift = ValueNotifier<TimeshiftState?>(null);

  /// While skip presses gather: how far behind live the picture will land.
  final timeshiftTarget = ValueNotifier<Duration?>(null);

  VideoPlayerHdrController? _timeshiftPlayer;
  Timer? _timeshiftPoll;
  Timer? _timeshiftCommit;
  Duration? _timeshiftFrom;
  Duration _timeshiftDelta = Duration.zero;
  String? _timeshiftNoteSaid;

  /// The channel's own delay behind the newest data in the copy
  /// ([TimeshiftState.ownDelay]): the most "behind" of the last
  /// [_ownDelayPolls] polls while the viewer is at live (bursts make it
  /// swing), frozen while they are away ([_timeshiftAway]).
  Duration _timeshiftOwnDelay = Duration.zero;
  final List<Duration> _timeshiftRecent = [];
  static const _ownDelayPolls = 30;

  /// The viewer went back on purpose: a skip or a scrub back, or a pause.
  /// Away from their live until LIVE or a skip that lands at live
  /// ([TimeshiftState.wentBack]: the only time LIVE and the tag show).
  bool _timeshiftAway = false;

  /// [_timeshiftAway] came from a pause alone: playing within
  /// [TimeshiftState.liveEdge] of the viewer's live again, a short pause
  /// joins the channel's own delay instead (no LIVE for a few seconds).
  bool _timeshiftAwayByPause = false;

  /// LIVE lands at most this far behind the newest data, keeping the
  /// channel's cushion: a delay piled up by stalls doesn't stay forever.
  static const ownDelayMax = Duration(seconds: 15);

  /// Under this, LIVE goes to the copy's own live edge (the native jump
  /// lands 1 s behind the newest data within 3 s of it anyway).
  static const _ownDelayEdge = Duration(seconds: 3);
  bool _ownDelaySaid = false;

  /// The picture is at the viewer's live, [behind] the newest data: the
  /// channel's own delay is learned again from there.
  void _timeshiftAtLive(Duration behind) {
    _timeshiftAway = false;
    _timeshiftAwayByPause = false;
    _timeshiftRecent
      ..clear()
      ..add(behind);
    _timeshiftOwnDelay = behind;
  }

  Future<void> _startTimeshift(
      VideoPlayerHdrController c, Channel channel) async {
    _stopTimeshift();
    if (!LiveTimeshift.supported ||
        !channel.isLive ||
        channel.transientPlayback ||
        catchup != null) {
      return;
    }
    if (LiveTimeshift.minutes <= 0) {
      debugPrint('Timeshift: off (setting)');
      return;
    }
    final why = await LiveTimeshift.arm(c);
    if (controller != c || currentChannel?.id != channel.id) return;
    if (why != null) {
      debugPrint('Timeshift: off ($why)');
      return;
    }
    debugPrint('Timeshift: on, ${LiveTimeshift.minutes} min kept');
    _timeshiftPlayer = c;
    _timeshiftNoteSaid = null;
    _timeshiftPoll = Timer.periodic(
        const Duration(seconds: 1), (_) => unawaited(_pollTimeshift()));
  }

  Future<void> _pollTimeshift() async {
    final c = _timeshiftPlayer;
    if (c == null || controller != c || catchup != null) {
      _stopTimeshift();
      return;
    }
    final s = await LiveTimeshift.state(c);
    if (_timeshiftPlayer != c) return;
    if (s == null || !s.on) {
      timeshift.value = null;
    } else {
      // Playing within reach of the viewer's live again after a short pause:
      // at live, those seconds join the channel's own delay. A skip back
      // stays behind until LIVE, however small.
      if (_timeshiftAway &&
          _timeshiftAwayByPause &&
          c.value.isPlaying &&
          s.behind <= _timeshiftOwnDelay + TimeshiftState.liveEdge) {
        _timeshiftAway = false;
        _timeshiftAwayByPause = false;
      }
      if (!_timeshiftAway) {
        _timeshiftRecent.add(s.behind);
        if (_timeshiftRecent.length > _ownDelayPolls) {
          _timeshiftRecent.removeAt(0);
        }
        _timeshiftOwnDelay = _timeshiftRecent.reduce((a, b) => a > b ? a : b);
        if (!_ownDelaySaid && _timeshiftRecent.length >= 10) {
          _ownDelaySaid = true;
          debugPrint('Timeshift: the channel plays '
              '${_timeshiftOwnDelay.inSeconds} s behind the newest part '
              'received (its own delay, shown as live)');
        }
      }
      timeshift.value = s.tracked(_timeshiftOwnDelay, wentBack: _timeshiftAway);
    }
    final note = s?.note;
    if (note != null && note != _timeshiftNoteSaid) {
      _timeshiftNoteSaid = note;
      debugPrint('Timeshift: $note');
    }
  }

  void _stopTimeshift() {
    _timeshiftPoll?.cancel();
    _timeshiftPoll = null;
    _timeshiftCommit?.cancel();
    _timeshiftCommit = null;
    _timeshiftPlayer = null;
    _timeshiftFrom = null;
    _timeshiftDelta = Duration.zero;
    _timeshiftAway = false;
    _timeshiftAwayByPause = false;
    _timeshiftRecent.clear();
    _timeshiftOwnDelay = Duration.zero;
    _ownDelaySaid = false;
    timeshiftTarget.value = null;
    timeshift.value = null;
  }

  /// A skip press on a live channel with the copy on: [delta] back (negative)
  /// or ahead. Presses gather for 700 ms ([timeshiftTarget] shows where it
  /// lands, behind the viewer's live), then one jump: each jump restarts the
  /// player's load. Past the copy on a channel with catch-up, it goes on
  /// through catch-up.
  void timeshiftNudge(Duration delta) {
    final s = timeshift.value;
    if (s == null || _timeshiftPlayer == null) return;
    final from = _timeshiftFrom ??= s.away;
    _timeshiftDelta += delta;
    final live = liveChannel;
    final most = live != null && live.hasCatchup && live.catchupDays > 0
        ? Duration(days: live.catchupDays)
        : s.reach;
    var target = from - _timeshiftDelta;
    if (target > most) target = most;
    if (target < Duration.zero) target = Duration.zero;
    _timeshiftDelta = from - target;
    timeshiftTarget.value = target;
    _timeshiftCommit?.cancel();
    _timeshiftCommit = Timer(
        const Duration(milliseconds: 700), () => unawaited(_commitTimeshift()));
  }

  Future<void> _commitTimeshift() async {
    _timeshiftCommit?.cancel();
    _timeshiftCommit = null;
    final target = timeshiftTarget.value;
    final delta = _timeshiftDelta;
    final c = _timeshiftPlayer;
    final s = timeshift.value;
    _timeshiftFrom = null;
    _timeshiftDelta = Duration.zero;
    if (target == null || c == null || controller != c || s == null) {
      timeshiftTarget.value = null;
      return;
    }
    await _timeshiftLand(c, s, target, delta);
  }

  /// The picture to [behind] the viewer's live (the live timeline's scrub):
  /// inside the copy, past it through catch-up (a catch-up channel), else as
  /// far as the copy goes.
  Future<void> timeshiftGoTo(Duration behind) async {
    final c = _timeshiftPlayer;
    final s = timeshift.value;
    if (c == null || s == null || controller != c) return;
    _timeshiftCommit?.cancel();
    _timeshiftCommit = null;
    _timeshiftFrom = null;
    _timeshiftDelta = Duration.zero;
    await _timeshiftLand(c, s, behind, s.away - behind);
  }

  /// [target] = behind the viewer's live ([TimeshiftState.away]).
  Future<void> _timeshiftLand(VideoPlayerHdrController c, TimeshiftState s,
      Duration target, Duration delta) async {
    final live = liveChannel;
    final back = target + s.ownDelay;
    if (back > s.available + const Duration(seconds: 5) &&
        live != null &&
        live.hasCatchup) {
      timeshiftTarget.value = null;
      debugPrint('Timeshift: ${back.inSeconds} s back is past the copy '
          '(${s.available.inSeconds} s), catch-up');
      await playCatchup(live, clock().subtract(back), toProgrammeEnd: false);
      return;
    }
    // Ahead to within the edge snaps to live; a skip back lands where asked,
    // however small (a −5 is 5 s back, LIVE shown).
    final toLive = target <= TimeshiftState.liveEdge && delta >= Duration.zero;
    final next = toLive
        ? await _jumpToOwnLive(c, s)
        : await LiveTimeshift.jump(c, delta);
    timeshiftTarget.value = null;
    debugPrint('Timeshift: jump ${delta.inSeconds} s -> '
        '${next?.behind.inSeconds ?? '?'} s behind the newest part'
        '${toLive ? ' (live)' : ''}');
    if (next != null && next.on && _timeshiftPlayer == c) {
      if (toLive) {
        _timeshiftAtLive(next.behind);
      } else {
        _timeshiftAway = true;
        _timeshiftAwayByPause = false;
      }
      timeshift.value =
          next.tracked(_timeshiftOwnDelay, wentBack: _timeshiftAway);
    }
  }

  /// To the viewer's live: the channel's own delay (its cushion, at most
  /// [ownDelayMax]), not 1 s behind the newest data, where a provider's
  /// next gap froze the picture. Nothing to do when already there.
  Future<TimeshiftState?> _jumpToOwnLive(
      VideoPlayerHdrController c, TimeshiftState s) {
    final keep = s.ownDelay > ownDelayMax ? ownDelayMax : s.ownDelay;
    if (keep < _ownDelayEdge) {
      return LiveTimeshift.jump(c, const Duration(days: 1));
    }
    final ahead = s.behind - keep;
    if (ahead < const Duration(seconds: 1)) return Future.value(s);
    return LiveTimeshift.jump(c, ahead);
  }

  /// Back to live inside the copy (Live pause & rewind): the channel's own
  /// delay, its cushion kept.
  Future<void> timeshiftToLive() async {
    final c = _timeshiftPlayer;
    if (c == null) return;
    _timeshiftCommit?.cancel();
    _timeshiftCommit = null;
    _timeshiftFrom = null;
    _timeshiftDelta = Duration.zero;
    timeshiftTarget.value = null;
    final s = timeshift.value;
    final next = s == null
        ? await LiveTimeshift.jump(c, const Duration(days: 1))
        : await _jumpToOwnLive(c, s);
    debugPrint('Timeshift: back to live, '
        '${next?.behind.inSeconds ?? '?'} s behind the newest part (the '
        'channel\'s own delay)');
    if (next != null && next.on && _timeshiftPlayer == c) {
      _timeshiftAtLive(next.behind);
      timeshift.value =
          next.tracked(_timeshiftOwnDelay, wentBack: _timeshiftAway);
    }
    if (controller == c && !c.value.isPlaying) await c.play();
  }

  PlaylistProfile? _profileFor(String playlistId) {
    for (final p in _playlistManager.profiles) {
      if (p.id == playlistId) return p;
    }
    return null;
  }

  /// Arms the slow-start switch for [s] (null = not catch-up: disarms).
  /// LOG-76X9CH (Fire TV, 2026-11-19): a panel that builds its HLS archive
  /// on demand answered the `.m3u8` link after 12-44 s, where TiviMate's
  /// `.ts` link starts at once. No picture after [CatchupFormat.hlsPatience]:
  /// the same request as `.ts`, and the playlist keeps `.ts`.
  void _watchCatchupStart(CatchupSession? s) {
    _catchupSlowStart?.cancel();
    _catchupSlowStart = null;
    if (s == null || !CatchupFormat.isHls(s)) return;
    _catchupSlowStart = Timer(CatchupFormat.hlsPatience, () {
      final c = controller;
      if (catchup != s || c == null || c.value.isInitialized) return;
      catchupFormat.learnTs(s.live.playlistId,
          '.m3u8 gave no picture in ${CatchupFormat.hlsPatience.inSeconds} s');
      debugPrint('Catchup: .m3u8 still loading after '
          '${CatchupFormat.hlsPatience.inSeconds} s, asking again as .ts');
      unawaited(playCatchup(s.live, s.playhead(s.startOffset),
          retry: true, toProgrammeEnd: s.until != null));
    });
  }

  /// [s]'s stream answered: the slow-start switch stands down, and Send log
  /// gets how long it took ("why is catch-up slow" reports).
  void _catchupStarted(CatchupSession s, VideoPlayerHdrController c) {
    _catchupSlowStart?.cancel();
    _catchupSlowStart = null;
    final asked = _catchupAskedAt;
    if (asked == null) return;
    final ms = clock().difference(asked).inMilliseconds;
    debugPrint('Catchup: ready after ${(ms / 1000).toStringAsFixed(1)} s '
        '(${CatchupFormat.extOf(s)})');
    // Each server request of the start (a `.ts` reads its end for the
    // length, then comes back): which one a slow panel spends time on.
    unawaited(() async {
      final opens = (await DisplayMatch.statsOf(c))?['opens'];
      if (opens is String && opens.isNotEmpty) {
        debugPrint('Catchup: server requests $opens');
      }
    }());
  }

  /// One-off videos in a queue (Sports Trak's highlights, 2026-12-04): the
  /// next one starts at the real end. Up Next's "30 s early" (and the
  /// resume points) are for movies and episodes; a 30 s clip would skip.
  void _watchOneOffQueueEnd(VideoPlayerHdrController c, Channel ch) {
    if (!(_upNextQueue?.any((q) => q.id == ch.id) ?? false)) return;
    late final VoidCallback listener;
    listener = () {
      if (controller != c || currentChannel?.id != ch.id) {
        c.removeListener(listener);
        return;
      }
      if (!c.value.isCompleted) return;
      c.removeListener(listener);
      final next = _nextInQueue;
      // Settings > Playback > Up Next off: each one waits, as on computers.
      if (next == null ||
          _autoAdvanceDismissed ||
          _storage.getUpNextMode() == 'off') {
        return;
      }
      debugPrint('PlaybackService: one-off queue, next ${next.name}');
      unawaited(play(next, recordHistory: false));
    };
    c.addListener(listener);
  }

  /// A request's stream ended (the provider sends a span, or only what has
  /// aired): carry on from where it stopped, or go live once caught up.
  void _watchCatchupEnd(VideoPlayerHdrController c, CatchupSession s) {
    late final VoidCallback listener;
    listener = () {
      if (controller != c || catchup != s) {
        c.removeListener(listener);
        return;
      }
      final v = c.value;
      if (v.hasError) {
        c.removeListener(listener);
        _onCatchupError(s, c, v.errorDescription ?? 'playback error');
      } else if (!s.endReached &&
          v.isPlaying &&
          s.pastEnd(s.playhead(v.position))) {
        // The programme it was started on is over: stop there (no next
        // episode rolling in). Play carries on.
        s.endReached = true;
        debugPrint('Catchup: programme ended, paused');
        unawaited(c.pause());
        notifyListeners();
      } else if (v.isCompleted) {
        c.removeListener(listener);
        unawaited(_continueCatchup(s, v.position));
      }
    };
    c.addListener(listener);
  }

  Future<void> _continueCatchup(CatchupSession s, Duration position) async {
    final t = s.playhead(position);
    // The stream ran out at the programme's end: stay stopped there.
    if (!s.endReached && s.pastEnd(t)) {
      s.endReached = true;
      notifyListeners();
      return;
    }
    // An empty request means the provider has nothing newer: caught up.
    if (position - s.startOffset < CatchupSession.minUsefulPlay ||
        clock().difference(t) < CatchupSession.liveEdge) {
      _catchupGen++;
      return _playLive(s.live);
    }
    await playCatchup(s.live, t,
        toProgrammeEnd: s.until != null && !s.endReached);
  }

  /// A catch-up error the native player didn't recover in place. A link the
  /// provider doesn't have (404/410/400) shows a plain message; anything
  /// else asks again from the playhead, at most 3 times a minute.
  void _onCatchupError(CatchupSession s, VideoPlayerHdrController c, Object e) {
    final raw = e.toString();
    final status = httpStatusFromPlaybackError(raw);
    final position = c.value.isInitialized ? c.value.position : Duration.zero;
    debugPrint('Catchup: error at ${position.inSeconds}s '
        '(HTTP ${status ?? '-'}): ${raw.split('\n').first}');
    // MANIFEST_MALFORMED: the panel answered the `.m3u8` link with the video
    // itself or an error page, not a playlist (Shield user, Reddit
    // 2026-10-28: raw error after three retries).
    final notPlaylist = raw.contains('ERROR_CODE_PARSING_MANIFEST_MALFORMED');
    if (status == 400 || status == 404 || status == 410 || notPlaylist) {
      // Some panels route only `.ts` timeshift links: ask once more that way
      // (dev-notes/catchup-plan.md), and keep using it on this playlist.
      final live = s.live;
      if (CatchupFormat.isHls(s) && !catchupFormat.usesTs(live)) {
        _catchupSlowStart?.cancel();
        catchupFormat.learnTs(live.playlistId,
            notPlaylist ? '.m3u8 not a playlist' : '.m3u8 HTTP $status');
        debugPrint('Catchup: .m3u8 refused '
            '(${notPlaylist ? 'not a playlist' : 'HTTP $status'}), '
            'retrying as .ts');
        unawaited(playCatchup(live, s.playhead(s.startOffset),
            retry: true, toProgrammeEnd: s.until != null));
        return;
      }
      if (notPlaylist) {
        error = raw;
        notifyListeners();
        return;
      }
      error = tr('This programme is not available in catch-up.');
      notifyListeners();
      return;
    }
    final now = clock();
    _catchupErrors
        .removeWhere((t) => now.difference(t) > const Duration(seconds: 60));
    if (_catchupErrors.length >= 3) {
      error = raw;
      notifyListeners();
      return;
    }
    _catchupErrors.add(now);
    final at = s.playhead(position < s.startOffset ? s.startOffset : position);
    unawaited(playCatchup(s.live, at,
        retry: true, toProgrammeEnd: s.until != null && !s.endReached));
  }

  /// True while a manual [reloadCurrentChannel] is in flight — guards
  /// against mashing the button mid-reload starting a second overlapping
  /// swap.
  bool _reloadingCurrentChannel = false;

  /// [reloadCurrentChannel]'s 4K path: [play] starts the channel already
  /// playing over again (it normally ignores that).
  bool _replaySame = false;

  static const _audioChannel = MethodChannel('vespertv/audio');
  static const _videoChannel = MethodChannel('vespertv/video');

  /// Tells the vendored player whether new main players' video surface is a
  /// media overlay ([AppPreferences.videoMediaOverlay]); from the next channel.
  static Future<void> setVideoMediaOverlay(bool enabled) async {
    if (!Platform.isAndroid) return;
    try {
      await _videoChannel
          .invokeMethod<void>('setMediaOverlay', {'enabled': enabled});
    } catch (e) {
      debugPrint('PlaybackService: video layering not set: $e');
    }
  }

  /// Tells the vendored player whether new main players pass Dolby audio
  /// through over HDMI ([AppPreferences.audioPassthrough]). Read when a
  /// player is created, so it applies from the next channel.
  /// Shifts the sound against the picture on every Android player at once
  /// ([AppPreferences.audioDelayMs]; positive = sound later).
  static Future<void> setAudioDelay(int ms) async {
    if (!Platform.isAndroid) return;
    try {
      await _audioChannel.invokeMethod<void>('setAudioDelay', {'ms': ms});
    } catch (e) {
      debugPrint('PlaybackService: audio delay not set: $e');
    }
  }

  static Future<void> setAudioPassthrough(bool enabled) async {
    if (!Platform.isAndroid) return;
    try {
      await _audioChannel
          .invokeMethod<void>('setPassthrough', {'enabled': enabled});
    } catch (e) {
      debugPrint('PlaybackService: audio passthrough not set: $e');
    }
  }

  /// Channel id → when [_watchRestartLoop] last reloaded it.
  final Map<String, DateTime> _restartLoopReloads = {};
  final _restartLoopListeners = Expando<VoidCallback>();
  int _nativeZapGeneration = 0;

  Future<bool> _reuseNativeLive(Channel channel, String url,
      [bool recordHistory = true]) async {
    final c = controller;
    final previous = currentChannel;
    if (!NativeVideoSurface.active ||
        textureVideo ||
        !usesNativeSurface ||
        c == null ||
        !c.value.isInitialized ||
        c.value.hasError ||
        previous == null ||
        !previous.isLive ||
        !channel.isLive ||
        previous.subtitleUrl != null ||
        channel.subtitleUrl != null ||
        // replaceLive only takes the URL: a stream with headers (a
        // Dispatcharr pick's X-API-Key, a provider's User-Agent) needs a
        // fresh player, or they're dropped (AMD's LOG-AP4L8B, +853: still
        // Anonymous in Dispatcharr).
        channel.httpHeaders.isNotEmpty ||
        // A link found to serve DASH ([retryAsDash]): replaceLive opens
        // files / HLS only.
        _dashUrls.contains(channel.url) ||
        _dashUrls.contains(previous.url)) {
      return false;
    }
    final generation = ++_nativeZapGeneration;
    currentChannel = channel;
    Tuliprox.instance.noteStarted(channel);
    _checkTuliproxSlate(channel);
    error = null;
    reconnectStatus = null;
    notifyListeners();
    try {
      final liveUrl = LiveStreamFormat.urlFor(url);
      if (liveUrl != url) debugPrint('StreamFormat: HLS (playlist setting)');
      // The native response waits for READY; it never creates a new player.
      // ignore: invalid_use_of_visible_for_testing_member
      final textureId = c.textureId;
      // The playlist's WireGuard tunnel / DNS choice go with the zap (the
      // channel has no headers of its own here): without them the new
      // stream went direct (alpha 1195 review, W1).
      final response = await NativeVideoSurface.replaceLive(textureId, liveUrl,
          hls: _streamUsesHls(liveUrl) || liveUrl != url,
          headers: PlaylistDns.instance.streamHeaders(channel));
      if (generation != _nativeZapGeneration ||
          controller != c ||
          currentChannel?.id != channel.id) {
        return true;
      }
      if (response?['accepted'] != true) {
        currentChannel = previous;
        return false;
      }
      final width = (response?['width'] as num?)?.toDouble() ?? 0;
      final height = (response?['height'] as num?)?.toDouble() ?? 0;
      c.value = c.value.copyWith(
          position: Duration.zero,
          duration: Duration.zero,
          buffered: [],
          size: width > 0 && height > 0 ? Size(width, height) : c.value.size,
          isCompleted: false,
          errorDescription: null);
      pendingResumeChannel = null;
      playingSince = DateTime.now();
      _autoAdvanceDismissed = false;
      _watchRestartLoop(c, channel);
      // What a launch or warm return resumes, as after a fresh player
      // (_playChannel): this path skipped it, so the app came back on the
      // channel played before the zaps (RDS -> Sky Sports F1, owner
      // 2026-11-12).
      unawaited(_storage.setLastChannelId(channel.id));
      if (recordHistory) unawaited(_recordRecentlyPlayed(channel));
      unawaited(_recordRealResolution(c, channel));
      unawaited(DisplayMatch.start(_storage, c,
          () => controller == c && currentChannel?.id == channel.id));
      unawaited(_startTimeshift(c, channel));
      debugPrint('NativeSurface: reused live player for channel zap');
      unawaited(NativeVideoSurface.logDiagnostics());
      notifyListeners();
      return true;
    } catch (e) {
      if (generation != _nativeZapGeneration ||
          controller != c ||
          currentChannel?.id != channel.id) {
        return true;
      }
      // Retry with the established creation/format-learning/backup path.
      debugPrint(
          'NativeSurface: live reuse failed; recreating player (${e.runtimeType})');
      currentChannel = previous;
      return false;
    }
  }

  /// The main player tags its error `[RESTART_LOOP n in 60 s: reasons]`
  /// when it restarted in place more than 6 times in a minute (vendored
  /// `ExoPlayerEventListener.restartLooping`): the preview flashed until
  /// the viewer changed channel or pressed Reload (Discord video,
  /// 2026-10-22). Those restarts happen natively and never reach the app
  /// log, so this line is the only trace Send log gets. A live channel is
  /// reloaded from scratch once — what cured it by hand — after the
  /// backup-server pause, so the provider has dropped the stopped player's
  /// connection first (see [reloadCurrentChannel] on why an instant
  /// automatic reload failed). A second loop within 2 minutes, or a VOD
  /// title, shows the error instead.
  void _watchRestartLoop(VideoPlayerHdrController c, Channel channel) {
    final previous = _restartLoopListeners[c];
    if (previous != null) c.removeListener(previous);
    late final VoidCallback listener;
    listener = () {
      final raw = c.value.errorDescription;
      if (raw == null || !raw.contains('[RESTART_LOOP')) return;
      c.removeListener(listener);
      if (controller != c || currentChannel?.id != channel.id) return;
      final live = channel.isLive;
      debugPrint('PlaybackService: ${live ? 'live' : 'vod'} $raw');
      StreamDashboard.instance.note(StreamEventKind.restart,
          RegExp(r'\[RESTART_LOOP[^\]]*\]').firstMatch(raw)?.group(0) ?? '');
      final now = DateTime.now();
      final last = _restartLoopReloads[channel.id];
      if (!live ||
          (last != null && now.difference(last) < const Duration(minutes: 2))) {
        // A live channel that keeps dying even after a reload: another
        // copy of it before the error screen.
        if (live && _retryOnCopy(channel)) return;
        error = raw;
        notifyListeners();
        return;
      }
      _restartLoopReloads[channel.id] = now;
      reconnectStatus = tr('Reconnecting...');
      notifyListeners();
      Future<void>.delayed(_backupServerDelay, () {
        if (controller == c && currentChannel?.id == channel.id) {
          unawaited(reloadCurrentChannel());
        }
      });
    };
    c.addListener(listener);
    _restartLoopListeners[c] = listener;
  }

  /// Manually relaunches the current live channel against the exact same
  /// URL — the "Reload" button in [PlayerControls], for a channel that's
  /// silently stalled (frozen frame, no spinner, no error — see
  /// `_checkStall`'s removal from this file in git history for why that
  /// can't be detected and fixed automatically). A fresh connection is a
  /// new "initial open" as far as a reverse-proxying relay is concerned,
  /// which is what actually recovers a stream stuck on a dead connection
  /// the relay never retries mid-session on its own.
  ///
  /// Deliberately manual rather than automatic: an automatic watchdog
  /// tried this and made things worse — relaunching within seconds of a
  /// detected stall raced the relay's own per-user connection limit (the
  /// dead connection wasn't reaped on the relay's side yet, so the new one
  /// got rejected outright). A human noticing and pressing a button
  /// naturally takes longer than that race window, which is the entire
  /// reason this is safe as a manual action when the automatic version
  /// wasn't.
  /// When the app left the screen ([noteHidden]) and which live channel was
  /// playing then (null: none, paused, catch-up), for [comeBack].
  DateTime? _hiddenAt;
  String? _liveWhenHidden;

  /// [LiveComeback.after] after the app left with a live channel playing:
  /// [_releaseWhileHidden].
  Timer? _hiddenRelease;

  /// The live channel whose player [_releaseWhileHidden] let go while the
  /// app was away: [comeBack] plays it again.
  Channel? _releasedWhileHidden;

  /// [play] calls so far: [_playReleased] tells its own play from one the
  /// viewer started meanwhile (the same channel from the guide, a Home
  /// card, a launcher card, an AI app).
  int _playCalls = 0;

  /// The app left the screen (Android, main.dart's lifecycle listener).
  void noteHidden() {
    if (_hiddenAt != null) return;
    _hiddenAt = clock();
    final c = controller;
    final ch = currentChannel;
    // In the TV PiP window (TvPip) it keeps playing while the app is away:
    // never let go of it, never reloaded on the way back.
    _liveWhenHidden = c != null &&
            !TvPip.instance.floats(c) &&
            ch != null &&
            ch.isLive &&
            catchup == null &&
            c.value.isInitialized &&
            c.value.isPlaying
        ? ch.id
        : null;
    _hiddenRelease?.cancel();
    // Settings > Playback > Live TV > Free the connection when you leave
    // (off by default, owner 2026-12-12: off, coming back after 2 min
    // reloads the same player, a little quicker than a new one).
    _hiddenRelease = _liveWhenHidden == null || !_storage.getFreeConnectionAway()
        ? null
        : Timer(LiveComeback.after, () => unawaited(_releaseWhileHidden()));
  }

  /// Still away [LiveComeback.after] after leaving with a live channel
  /// playing, and its player paused: the player goes, so the provider's
  /// connection closes (and Live pause & rewind's copy stops downloading).
  /// The channel stays the open one ([currentChannel], [switching]), so the
  /// guide / full screen are as they were and [comeBack] plays it again at
  /// live ([LiveComeback]).
  Future<void> _releaseWhileHidden() async {
    _hiddenRelease = null;
    final liveId = _liveWhenHidden;
    final c = controller;
    final ch = currentChannel;
    if (_hiddenAt == null || liveId == null || c == null || ch == null) {
      return;
    }
    final stillPlaying = c.value.isPlaying;
    if (!LiveComeback.letsGo(
        playedLive: true,
        sameChannel: ch.id == liveId && catchup == null,
        stillPlaying: stillPlaying)) {
      if (stillPlaying) {
        debugPrint('LiveComeback: away ${LiveComeback.awayLabel(
            LiveComeback.after)}, still playing (picture-in-picture or '
            'sound), keeping the stream');
      }
      return;
    }
    debugPrint('LiveComeback: away ${LiveComeback.awayLabel(
        LiveComeback.after)}, letting go of the stream of ${ch.name} (its '
        'connection closes until VesperTV is back)');
    _releasedWhileHidden = ch;
    _nativeZapGeneration++;
    _playGen++;
    _cancelNativeSwitchHolds();
    _stopTimeshift();
    // Its Tuliprox stream ends on the server now ([Tuliprox.release]).
    unawaited(Tuliprox.instance.release(ch));
    switching = true;
    await _teardown();
    notifyListeners();
  }

  /// Back on screen: a live channel that was playing when the app left
  /// [LiveComeback.after] or more ago reopens at live ([LiveComeback]).
  Future<void> comeBack() async {
    final at = _hiddenAt;
    final liveId = _liveWhenHidden;
    final released = _releasedWhileHidden;
    _hiddenAt = null;
    _liveWhenHidden = null;
    _releasedWhileHidden = null;
    final releasePending = _hiddenRelease != null;
    _hiddenRelease?.cancel();
    _hiddenRelease = null;
    if (released != null) return _playReleased(released, at);
    if (at == null || liveId == null) return;
    final away = clock().difference(at);
    // Away long enough, yet the 2 min timer never ran: Android froze the
    // app in the background (cached-app freezer) or the box slept, and the
    // paused player kept its connection all along. For the Send log (the
    // release then needs Android's help, not a Dart timer).
    if (releasePending &&
        away >= LiveComeback.after + const Duration(seconds: 30)) {
      debugPrint('LiveComeback: away ${LiveComeback.awayLabel(away)}, the '
          '${LiveComeback.awayLabel(LiveComeback.after)} release never ran '
          '(app frozen or box asleep while away)');
    }
    final ch = currentChannel;
    final reload = LiveComeback.reloads(
        away: away,
        playedLive: true,
        sameChannel: ch != null && ch.id == liveId && catchup == null);
    final label = LiveComeback.awayLabel(away);
    if (!reload) {
      debugPrint('LiveComeback: away $label, carrying on');
      return;
    }
    debugPrint('LiveComeback: away $label, reloading ${ch!.name} at live');
    // The activity's surfaces come back first (they were rebuilt on return).
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (currentChannel?.id != liveId || catchup != null) return;
    await reloadCurrentChannel();
  }

  /// Back on screen after [_releaseWhileHidden] let [channel]'s player go:
  /// it plays again, at live. Nothing when another channel / player took
  /// over meanwhile.
  Future<void> _playReleased(Channel channel, DateTime? at) async {
    bool stillOpen() =>
        currentChannel?.id == channel.id && controller == null;
    if (!stillOpen()) return;
    final away = at == null ? LiveComeback.after : clock().difference(at);
    debugPrint('LiveComeback: away ${LiveComeback.awayLabel(away)}, '
        'playing ${channel.name} again at live');
    // The activity's surfaces come back first (they were rebuilt on return).
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!stillOpen()) return;
    final calls = _playCalls;
    await play(channel, recordHistory: false);
    // Nothing played (a refusal, a recording's popup cancelled): no
    // spinner left behind; an error stays on screen. Not when the viewer
    // started a play meanwhile: still waiting on its own steps (the
    // recording popup, the connection check), it would be stopped.
    if (stillOpen() && _playCalls == calls + 1) {
      switching = false;
      if (error == null) {
        await stop();
      } else {
        notifyListeners();
      }
    }
  }

  Future<void> reloadCurrentChannel() async {
    final channel = currentChannel;
    if (channel == null ||
        controller == null ||
        !channel.isLive ||
        _reloadingCurrentChannel) {
      return;
    }
    _reloadingCurrentChannel = true;
    reconnectStatus = tr('Reconnecting...');
    error = null;
    notifyListeners();

    final url = await openUrlFor?.call(channel) ?? channel.url;
    // 1. The same player takes the stream again, on its own decoder (what a
    // channel zap does). A second player beside a 4K one can't get a
    // decoder on the Homatics' S905X4 (one 4K HEVC decoder:
    // createComponent NO_MEMORY, then the error screen; owner LOG-PSBGV7,
    // 2026-11-21: Reload on a frozen ESPN 4K).
    if (currentChannel?.id == channel.id &&
        await _reuseNativeLive(channel, url, false)) {
      debugPrint('Reload: same player, same decoder');
      _reloadingCurrentChannel = false;
      reconnectStatus = null;
      notifyListeners();
      return;
    }
    if (currentChannel?.id != channel.id) {
      _reloadingCurrentChannel = false;
      return;
    }
    // 2. A 4K picture: the old player lets go of the decoder first, like a
    // channel change ([play] tears down before it starts the new one).
    final playing = controller?.value.size ?? Size.zero;
    if (math.max(playing.width, playing.height) >= 3000 ||
        Real4kChannels.contains(channel.id)) {
      debugPrint('Reload: 4K, the old player goes first (one 4K decoder)');
      _replaySame = true;
      try {
        await play(channel, recordHistory: false);
      } finally {
        _replaySame = false;
        _reloadingCurrentChannel = false;
      }
      return;
    }
    // 3. Lighter streams: build the new player before dropping the old one
    // (two HD decoders run side by side).
    final newController = createController(url,
        httpHeaders: PlaylistDns.instance.streamHeaders(channel));
    try {
      final future =
          newController.initialize(viewType: _viewTypeFor(newController));
      initFuture = future;
      await future;
      if (currentChannel?.id != channel.id) {
        unawaited(newController.dispose());
        return;
      }
      // Same "build the replacement fully before touching the old one"
      // technique as [_retryOnBackupServers] — disposing the dead
      // controller before the new one is proven just guarantees a black
      // screen if this attempt fails too.
      final previous = controller;
      controller = newController;
      _watchRestartLoop(newController, channel);
      await newController.play();
      unawaited(AudioTrackPreferences.apply(_storage, channel, newController,
          isCurrent: () => controller == newController));
      unawaited(previous?.dispose());
      reconnectStatus = null;
      error = null;
      notifyListeners();
    } catch (e) {
      unawaited(newController.dispose());
      // What the link serves now, for the error screen only (Reload never
      // retries as HLS or follows a link: play() does that).
      final sniff = await _sniffUnreadable(channel, e);
      if (currentChannel?.id != channel.id) return;
      reconnectStatus = null;
      error = sniff == null ||
              sniff.kind == 'hls' ||
              sniff.kind == 'dash' ||
              sniff.kind == 'link'
          ? e.toString()
          : '$e\n${sniff.tag}';
      _noteTuliproxRefusal(channel, error!);
      notifyListeners();
    } finally {
      _reloadingCurrentChannel = false;
    }
  }

  /// TalkBack / screen readers: say what started (the video itself has
  /// nothing to read). Only when a screen reader is on.
  static void _announce(String message) {
    final features =
        SchedulerBinding.instance.platformDispatcher.accessibilityFeatures;
    if (!features.accessibleNavigation) return;
    // ignore: deprecated_member_use
    SemanticsService.announce(message, TextDirection.ltr);
  }

  final _copyFallback = ChannelCopyFallback();

  /// Set while a failover copy plays in place of the channel the viewer
  /// picked (the info card / player bar say which). Cleared on a normal
  /// play of another channel.
  String? copyFallbackName;
  String? _copyFallbackFor;

  /// Backup servers didn't help: play the next quality copy of the same
  /// channel (4K -> FHD -> HD) inside its playlist, decoder errors included
  /// (a box that can't decode a 4K HDR copy usually plays the FHD one).
  /// The requested channel keeps its id; only the URL changes, and [play]
  /// tears the failed player down before the copy opens, so a 1-connection
  /// account isn't hit twice.
  bool _retryOnCopy(Channel channel) {
    if (!_storage.getCopyFallback()) return false;
    final copy = _copyFallback.next(
        channel, _playlistManager.failoverCandidatesFor(channel));
    if (copy == null || currentChannel?.id != channel.id) return false;
    copyFallbackName = copy.name;
    _copyFallbackFor = channel.id;
    debugPrint('PlaybackService: copy fallback -> ${copy.name}');
    reconnectStatus = tr('Trying another copy: {name}', {'name': copy.name});
    error = null;
    notifyListeners();
    currentChannel = null;
    // The copy's own playlist's User-Agent goes with its link.
    unawaited(play(channel.copyWith(
        url: copy.url,
        httpHeaders:
            PlaylistUserAgent.instance.channelHeadersWithFormat(copy))));
    return true;
  }

  /// Same spacing as `PlaylistSession`'s catalog-side fallback, for the
  /// same reason — don't fire every one of a provider's hostnames at once.
  static const _backupServerDelay = Duration(seconds: 3);

  /// A live stream that failed to open gets retried against this
  /// playlist's configured backup servers before the viewer is shown a
  /// dead end. Returns true if one of them took over, in which case the
  /// caller leaves [error] alone.
  ///
  /// Deliberately narrow about when it even tries:
  /// * live only — a VOD/episode URL is a specific file on a specific
  ///   server, not a channel every mirror of an account carries.
  /// * connection-shaped failures only — see [isDecoderPlaybackError]. No
  ///   number of alternate hostnames makes a decoder that can't handle
  ///   4K HDR HEVC suddenly handle it, and cycling servers for half a
  ///   minute before admitting that is strictly worse than saying so.
  Future<bool> _retryOnBackupServers(Channel channel, Object failure) async {
    if (!channel.isLive) return false;
    if (isDecoderPlaybackError(failure.toString())) return false;

    PlaylistProfile? profile;
    for (final p in _playlistManager.profiles) {
      if (p.id == channel.playlistId) {
        profile = p;
        break;
      }
    }
    if (profile == null || !profile.isXtream) return false;

    final candidates = LiveBackupServers.candidatesFor(profile, channel.url);
    if (candidates.isEmpty) return false;

    for (var i = 0; i < candidates.length; i++) {
      // Still the current channel? A viewer who changed channel (or
      // backed out entirely) while this was retrying has already said
      // what they want, and hijacking that with a late reconnect would
      // be worse than the failure being retried. [reconnectStatus] is
      // deliberately left alone on these bail-outs — whoever took over
      // (`play`/`stop`) has already cleared it, and clearing it here
      // could stomp a status that now belongs to *their* attempt.
      if (currentChannel?.id != channel.id) return false;

      final server = candidates[i];
      reconnectStatus = tr(
          'Trying to reconnect on backup servers ({p}/{candidates})...',
          {'p': i + 1, 'candidates': candidates.length});
      error = null;
      notifyListeners();
      await Future<void>.delayed(_backupServerDelay);
      if (currentChannel?.id != channel.id) return false;

      final retryUrl = LiveBackupServers.swapOrigin(channel.url, server);
      final retryController = streamController(retryUrl,
          httpHeaders: PlaylistDns.instance.streamHeaders(channel));
      try {
        final future =
            retryController.initialize(viewType: _viewTypeFor(retryController));
        initFuture = future;
        await future;
        await VodBuffering.configure(retryController, channel);
        // Initialising took real time, and the viewer may have moved on
        // during it — handing them a channel they've already left would
        // be worse than the failure this is recovering from. Dispose the
        // one nobody asked for rather than installing it.
        if (currentChannel?.id != channel.id) {
          unawaited(retryController.dispose());
          return false;
        }
        // Only now is the old one safe to drop — disposing before the
        // replacement is proven just guarantees a black screen if this
        // candidate turns out to be down too.
        final previous = controller;
        controller = retryController;
        _watchRestartLoop(retryController, channel);
        await retryController.play();
        unawaited(AudioTrackPreferences.apply(
            _storage, channel, retryController,
            isCurrent: () => controller == retryController));
        unawaited(previous?.dispose());
        reconnectStatus = null;
        error = null;
        unawaited(_playlistManager.rememberWorkingServer(profile.id, server));
        notifyListeners();
        return true;
      } catch (_) {
        unawaited(retryController.dispose());
      }
    }

    reconnectStatus = null;
    notifyListeners();
    return false;
  }

  /// Same-channel scheduled recording: release the provider before its alarm,
  /// then rejoin through openUrlFor's local recording tap. A later user action
  /// or viewer/background change must win over this delayed continuation.
  Future<void> handOverScheduledRecording(
      Channel channel, Future<void> Function() waitForRecorder,
      {required bool Function() canResume}) async {
    if (currentChannel?.id != channel.id ||
        !channel.isLive ||
        catchup != null) {
      return;
    }
    final generation = _playGen + 1; // stop() owns exactly one increment.
    await stop();
    if (generation != _playGen) return;
    await waitForRecorder();
    if (generation != _playGen || currentChannel != null || !canResume()) {
      return;
    }
    await play(channel);
  }

  /// "Open in Multiview" from the full-screen player (owner, 2026-11-05:
  /// TiviMate shrinks the playing picture into its Multiview; ours stopped
  /// it and reconnected the channel as a new screen). Lets go of the
  /// playing live controller without disposing it: the caller owns it from
  /// here (every listener here checks `controller == c`, so they go
  /// quiet). Null when there is nothing to hand over (catch-up, a movie or
  /// episode, not started yet, an error): the caller stops it as before.
  ({Channel channel, VideoPlayerHdrController controller})? releaseLive() {
    final c = liveHandover;
    final ch = currentChannel;
    if (c == null || ch == null) return null;
    _nativeZapGeneration++;
    _playGen++;
    _catchupGen++;
    _pendingCatchup = null;
    _cancelNativeSwitchHolds();
    _positionSaveTimer?.cancel();
    _positionSaveTimer = null;
    controller = null;
    initFuture = null;
    playingSince = null;
    currentChannel = null;
    reconnectStatus = null;
    pendingResumeChannel = null;
    notifyListeners();
    return (channel: ch, controller: c);
  }

  /// Encoded output cannot be muted per tile; reconnect it as PCM for Multiview.
  /// (PR #12, issue #9.) A player that is already gone natively counts as
  /// not movable: Multiview then opens the channel anew, as before.
  static Future<bool> canHandOverToMultiview(VideoPlayerHdrController c) async {
    final platform = VideoPlayerPlatform.instance;
    if (platform is AndroidVideoPlayer) {
      try {
        return !await platform
            .isAudioPassthroughEnabled(SubtitleTracks.playerIdOf(c));
      } catch (e) {
        debugPrint('Multiview: passthrough check failed ($e), reopening');
        return false;
      }
    }
    return true;
  }

  /// The controller [releaseLive] would hand over now, or null.
  VideoPlayerHdrController? get liveHandover {
    final c = controller;
    final ch = currentChannel;
    if (c == null ||
        ch == null ||
        !ch.isLive ||
        catchup != null ||
        error != null ||
        !c.value.isInitialized) {
      return null;
    }
    return c;
  }

  /// Back from Multiview: [c] (handed over by [releaseLive], still playing
  /// [channel]) is the main player again, no reconnect.
  Future<void> adoptLive(Channel channel, VideoPlayerHdrController c) async {
    if (controller != null && controller != c) await stop();
    _playGen++;
    controller = c;
    currentChannel = channel;
    PlaybackSpeed.instance.playing(channel);
    initFuture = Future<void>.value();
    playingSince = DateTime.now();
    error = null;
    reconnectStatus = null;
    switching = false;
    _watchRestartLoop(c, channel);
    await c.setVolume(1.0);
    unawaited(WakelockPlus.enable());
    // A Multiview screen taken full screen: its own rate and resolution.
    unawaited(DisplayMatch.start(_storage, c, () => controller == c));
    notifyListeners();
    await _storage.setLastChannelId(channel.id);
  }

  /// Tuliprox refused [channel] and said why (`[Tuliprox reason]` in the
  /// error): the error screen words it, and when the account or provider is
  /// full it also names channels already playing that can be joined (read
  /// after, so the screen redraws then).
  void _noteTuliproxRefusal(Channel channel, String raw) {
    final reason = tuliproxReasonOf(raw);
    if (reason == null) return;
    unawaited(Tuliprox.instance.noteFallback(channel, reason).then((fresh) {
      if (fresh && error != null && currentChannel?.url == channel.url) {
        notifyListeners();
      }
    }));
  }

  /// What Tuliprox's answer for [channel] said, kept by the native
  /// StreamStats: its stream uid (`X-Tuliprox-Stream-Uid`, read at 1.5 s:
  /// the exact stream to end on leaving) and whether it is the busy video,
  /// not the channel (`X-Tuliprox-Fallback` on a 200 answer, again at 4 s).
  /// Android only (the computer player's mpv doesn't show headers).
  void _checkTuliproxSlate(Channel channel) {
    if (kIsWeb || !Platform.isAndroid) return;
    if (Tuliprox.instance.refOf(channel) == null) return;
    _readTuliproxHeaders(channel, const Duration(milliseconds: 1500));
    _readTuliproxHeaders(channel, const Duration(seconds: 4));
  }

  void _readTuliproxHeaders(Channel channel, Duration after) {
    Future<void>.delayed(after, () async {
      final c = controller;
      if (c == null ||
          currentChannel?.url != channel.url ||
          !c.value.isInitialized) {
        return;
      }
      try {
        final m = await _statsChannel.invokeMapMethod<Object?, Object?>(
            'getStats', {'playerId': SubtitleTracks.playerIdOf(c)});
        if (currentChannel?.url != channel.url) return;
        final uid = int.tryParse('${m?['streamUid'] ?? ''}');
        if (uid != null) Tuliprox.instance.noteOwnUid(channel, uid);
        final reason = m?['fallback'] as String?;
        if (reason == null || reason.isEmpty) return;
        await Tuliprox.instance.noteFallback(channel, reason);
      } catch (_) {
        // Player gone, or a build without the stats bridge.
      }
    });
  }

  Future<void> stop() async {
    _noteCatchupPlace(leaving: true);
    _stopTimeshift();
    _nativeZapGeneration++;
    _playGen++;
    _catchupGen++;
    catchup = null;
    _pendingCatchup = null;
    _cancelNativeSwitchHolds();
    // Its Tuliprox stream ends on the server now ([Tuliprox.release]).
    final leaving = currentChannel;
    if (leaving != null) unawaited(Tuliprox.instance.release(leaving));
    await _teardown();
    if (!kAppStoreBinary) UsenetStreams.instance.leave(leaving?.url);
    PlaybackSpeed.instance.closed();
    // Nothing plays any more: the TV goes back to its own mode. A channel
    // change doesn't come here, so zapping keeps a matched mode.
    unawaited(DisplayMatch.reset());
    currentChannel = null;
    reconnectStatus = null;
    // Otherwise `LiveResumeHint` reads "currentChannel is null" as "show
    // the cold-launch pending-resume pill" unconditionally — reported
    // directly as the pill reappearing inside Multiview (which calls stop()
    // on entry specifically to free the main tab's decode session, but
    // never touches this field since it never calls play() either): a
    // pending channel set once at cold launch and never consumed by a real
    // play() call would otherwise keep surfacing long after it's stale,
    // anywhere else in the app that also calls stop().
    pendingResumeChannel = null;
    notifyListeners();
  }

  /// When the player couldn't read [channel]'s stream at all
  /// (ERROR_CODE_PARSING_CONTAINER_UNSUPPORTED), what the link really
  /// served — an HLS playlist (retried as HLS), or a source's error reply
  /// instead of the file (a debrid service's plan limit, an expired
  /// account… — Media Hub TV show, user photo 2026-10-21). Logged without
  /// the link, for Send log.
  ///
  /// Asked with the player's own headers on every such failure, so the error
  /// screen says what the link serves now (an empty reply: RTP outside
  /// Portugal answers `204` with no body, owner on a Portugal VPN played it,
  /// 2026-11-22). Acting on an `hls` / `link` reply (the caller's retries)
  /// stays once per link: a link that keeps failing as HLS would loop.
  Future<StreamSniff?> _sniffUnreadable(Channel channel, Object error) async {
    final raw = error.toString();
    // MANIFEST_MALFORMED: opened as HLS, but the reply wasn't a playlist —
    // usually the provider's own error page (Romanian channel, Discord
    // photo 2026-10-22: "Input does not start with the #EXTM3U header").
    if (!(raw.contains('ERROR_CODE_PARSING_CONTAINER_UNSUPPORTED') ||
            raw.contains('ERROR_CODE_PARSING_MANIFEST_MALFORMED')) ||
        channel.url.startsWith('/')) {
      return null;
    }
    final first = _sniffedUrls.add(channel.url);
    // What the Android player sends: the channel's / its playlist's
    // User-Agent, else PlayerUserAgent.
    final sniff = await sniffStream(channel.url,
        headers: PlaylistUserAgent.withAgent(
            StreamDrm.withoutDrm(
                PlaylistUserAgent.instance.channelHeaders(channel)),
            PlayerUserAgent.value));
    final what = channel.isLive
        ? 'live'
        : channel.playlistId == ArchiveService.playlistId
            ? 'media hub'
            : 'vod';
    final path = Uri.tryParse(channel.url)?.path ?? '';
    final dot = path.lastIndexOf('.');
    final ext = dot > path.lastIndexOf('/') ? path.substring(dot) : 'none';
    debugPrint('PlaybackService: unreadable $what stream (extension $ext): '
        'served ${sniff?.tag ?? 'nothing (request failed)'}');
    if (!first &&
        (sniff?.kind == 'hls' ||
            sniff?.kind == 'dash' ||
            sniff?.kind == 'link')) {
      return null;
    }
    return sniff;
  }

  Future<ClosedCaptionFile> _loadCaptions(String url) async {
    final response = await http.get(Uri.parse(url));
    final content = response.body;
    if (url.toLowerCase().endsWith('.vtt')) {
      return WebVTTCaptionFile(content);
    }
    return SubRipCaptionFile(content);
  }

  Future<void> _teardown() async {
    _noteCatchupPlace(leaving: true);
    _catchupSlowStart?.cancel();
    _speedTimer?.cancel();
    _positionSaveTimer?.cancel();
    _positionSaveTimer = null;
    // A final exact-position save before disposing — the periodic timer
    // above only runs every 5 seconds, so without this, stopping shortly
    // after the last tick could leave Continue Watching up to 5 seconds
    // stale instead of reflecting exactly where playback actually left
    // off. Same isLive guard as the periodic save: never persist a
    // "resume point" for a live channel in the first place.
    final ch = currentChannel;
    final old = controller;
    if (ch != null &&
        !ch.transientPlayback &&
        old != null &&
        old.value.isInitialized &&
        !ch.isLive &&
        // A Media Hub source's "being downloaded" clip: no resume point
        // and no Trakt/Simkl "watched" for it.
        !ArchiveReadyWatch.instance.ended(ch.id, old.value.duration)) {
      await _storage.setLastPosition(ch.id, old.value.position.inMilliseconds);
      final duration = old.value.duration;
      if (duration > Duration.zero) {
        await _storage.setLastDuration(ch.id, duration.inMilliseconds);
        unawaited(Tuliprox.instance
            .noteVodProgress(ch, old.value.position, duration, done: true));
        // Watched / paused at, for Trakt/Simkl (Media Hub titles only).
        unawaited(
            WatchTracker.instance.stopped(ch.id, old.value.position, duration));
      }
    }
    if (ch != null && old != null) {
      SiloSessions.instance.stopped(
          ch.url, old.value.isInitialized ? old.value.position : Duration.zero);
    }
    if (ch != null) rememberNextEpisode(ch);
    controller = null;
    playingSince = null;
    initFuture = null;
    unawaited(WakelockPlus.disable());
    await old?.dispose();
  }

  /// An IPTV episode is left while its show's queue is set: the episode
  /// after it is noted per show, so the TV launcher can offer it once this
  /// one is watched (LauncherChannels' next episode card). Also after
  /// another player app had it (ExternalPlayer).
  void rememberNextEpisode(Channel ch) {
    final queue = _upNextQueue;
    if (queue == null ||
        ch.isLive ||
        ch.seriesId == null ||
        ch.playlistId == ArchiveService.playlistId) {
      return;
    }
    final index = queue.indexWhere((c) => c.id == ch.id);
    if (index < 0 || index + 1 >= queue.length) return;
    final next = queue[index + 1]
      ..seriesId ??= ch.seriesId
      ..seriesName ??= ch.seriesName
      ..seriesCoverUrl ??= ch.seriesCoverUrl;
    final key = '${ch.playlistId}:${ch.seriesId}';
    final map = _storage.getNextEpisodes()..remove(key);
    map[key] = {'after': ch.id, 'next': next.toJson()};
    while (map.length > 30) {
      map.remove(map.keys.first);
    }
    unawaited(_storage.setNextEpisodes(map));
  }

  @override
  void dispose() {
    SubtitleDelay.instance.removeListener(_subtitleDelayChanged);
    _hiddenRelease?.cancel();
    _stopTimeshift();
    _reconnectLog.dispose();
    _vodStallLog.dispose();
    _freezeGuard.dispose();
    _nativeZapGeneration++;
    _cancelNativeSwitchHolds();
    _teardown();
    super.dispose();
  }
}

/// True for the one failure class that's about this device rather than
/// the stream's source: a `MediaCodecVideoRenderer` giving up on a format
/// (in practice 4K HDR HEVC 10-bit on a box whose decoder claims support
/// it doesn't actually have). Shared deliberately rather than pattern-
/// matched separately in each place that cares — `PlayerControls` uses it
/// to explain the limitation, `PlaybackService` uses it to *not* waste
/// the viewer's time cycling backup servers over something no server
/// change can fix, and those two must agree on what counts.
/// The HTTP status the stream's server answered with, when the native
/// player put one in its error (`... [HTTP 404 Not Found]`, appended by
/// `ExoPlayerEventListener.describeCause` in the vendored plugin) — the
/// usual reason a stream won't start is the provider, not the app.
/// Null for anything else (decoder, network, unknown).
int? httpStatusFromPlaybackError(String raw) {
  final match = RegExp(r'\[HTTP (\d{3})').firstMatch(raw);
  return match == null ? null : int.parse(match.group(1)!);
}

bool isDecoderPlaybackError(String raw) {
  final lower = raw.toLowerCase();
  return lower.contains('mediacodecvideorenderer') ||
      lower.contains('[unsupported_video:') ||
      // Its protection: retrying never helps either.
      lower.contains('[unsupported_drm:') ||
      (lower.contains('hevc') && lower.contains('10bit'));
}

/// Hosts whose live `.ts` URLs answer with an HLS playlist instead of a TS
/// stream (a 302 to `….m3u8`: Strong8K behind live.flixnest.app, user
/// photo 2026-10-20). ExoPlayer picks its reader from the URL, so it read
/// the playlist text as video: ERROR_CODE_PARSING_CONTAINER_UNSUPPORTED
/// ("None of the available extractors…"). TiviMate goes by the response.
/// Learned per host on the first such failure, for the app session.
final Set<String> _hlsHosts = {};

/// Live `.ts` links on an [_hlsHosts] host that were NOT a playlist when
/// opened as HLS ([unlearnHlsUrl]): opened the normal way again.
final Set<String> _notHlsUrls = {};

/// Links of any shape found to serve an HLS playlist ([sniffStream]),
/// opened as HLS for the app session.
final Set<String> _hlsUrls = {};

/// Links of any shape found to serve a DASH manifest ([sniffStream]),
/// opened as DASH for the app session.
final Set<String> _dashUrls = {};

/// True when [sniff] says [url] serves a DASH manifest: [url] opens as DASH
/// ([streamController]) for the rest of the app session, and the caller
/// plays it once more.
bool retryAsDash(String url, StreamSniff? sniff) {
  if (sniff?.kind != 'dash') return false;
  _dashUrls.add(url);
  return true;
}

/// Links already sniffed after a read failure — one look each.
final Set<String> _sniffedUrls = {};

/// What a stream link really served, from its first bytes ([sniffStream]).
class StreamSniff {
  const StreamSniff(this.kind, {this.text, this.status});

  /// `hls`, `dash` (an MPEG-DASH manifest: `<MPD`, after an optional XML
  /// declaration / comments, or `application/dash+xml`), `link` (the body is only another http(s) link: a `.strm`
  /// file), `json`, `html`, `text` (a reply, not a video), `empty` (a
  /// success status with no body at all: RTP's `204` outside Portugal) or
  /// `binary` (media data the player has no reader for).
  final String kind;

  /// The reply's own words: a JSON `error`/`message`/`detail`, a page's
  /// `<title>`, or the start of a plain text (one line, ≤160 chars).
  final String? text;
  final int? status;

  /// Appended to the player's error: shown under "Technical details",
  /// read back by the error screen (`_friendlyPlaybackError`). A `link`'s
  /// address is never shown (it may carry a token).
  String get tag =>
      '[SOURCE_REPLY:$kind${status == null ? '' : ' HTTP $status'}]'
      '${text == null || kind == 'link' ? '' : ' $text'}';
}

/// The first KB of [url] (redirects followed), classified. Null when the
/// request itself failed. [headers]: the player's, so the link answers as
/// it did to the player.
Future<StreamSniff?> sniffStream(String url,
    {http.Client? client, Map<String, String> headers = const {}}) async {
  final c = client ?? http.Client();
  try {
    final req = http.Request('GET', Uri.parse(url))
      ..headers.addAll(headers)
      ..headers['Range'] = 'bytes=0-1023';
    final r = await c.send(req).timeout(const Duration(seconds: 10));
    final bytes = <int>[];
    await for (final chunk in r.stream.timeout(const Duration(seconds: 10))) {
      bytes.addAll(chunk);
      if (bytes.length >= 1024) break;
    }
    // Nothing at all with a success status (204 No Content, an empty 200):
    // the server chose to send no video. An error status is left to the
    // checks below.
    if (bytes.isEmpty && r.statusCode < 400) {
      return StreamSniff('empty', status: r.statusCode);
    }
    final status = r.statusCode >= 400 ? r.statusCode : null;
    final type = (r.headers['content-type'] ?? '').toLowerCase();
    final body = utf8
        .decode(bytes.take(1024).toList(), allowMalformed: true)
        .replaceFirst('\uFEFF', '')
        .trimLeft();
    String oneLine(String s) {
      final t = s.replaceAll(RegExp(r'\s+'), ' ').trim();
      return t.length > 160 ? '${t.substring(0, 160)}…' : t;
    }

    if (body.startsWith('#EXTM3U')) return StreamSniff('hls', status: status);
    if (status == null && isDashManifest(body, contentType: type)) {
      return const StreamSniff('dash');
    }
    final link = RegExp(r'^https?://\S+$').firstMatch(body.trim())?.group(0);
    if (link != null && status == null) return StreamSniff('link', text: link);
    if (type.contains('json') || body.startsWith('{') || body.startsWith('[')) {
      final m = RegExp(
              r'"(?:error_message|error|message|detail|msg)"\s*:\s*"([^"]{1,300})"')
          .firstMatch(body);
      return StreamSniff('json',
          text: oneLine(m?.group(1) ?? body), status: status);
    }
    if (type.contains('html') || body.startsWith('<')) {
      final title = RegExp(r'<title[^>]*>([^<]{1,300})', caseSensitive: false)
          .firstMatch(body)
          ?.group(1);
      return StreamSniff('html',
          text: title == null ? null : oneLine(title), status: status);
    }
    final printable = body.runes
        .where((r) => r == 9 || r == 10 || r == 13 || (r >= 32 && r != 0xFFFD))
        .length;
    if (body.isNotEmpty && printable / body.runes.length > 0.95) {
      return StreamSniff('text', text: oneLine(body), status: status);
    }
    return StreamSniff('binary', status: status);
  } catch (e) {
    debugPrint('sniffStream failed: $e');
    return null;
  } finally {
    if (client == null) c.close();
  }
}

/// True when [body] (a reply's first bytes) is an MPEG-DASH manifest: its
/// root element is `<MPD`, after an optional `<?xml ...?>` declaration and
/// comments, or the server says `application/dash+xml`. Never an HTML page.
@visibleForTesting
bool isDashManifest(String body, {String contentType = ''}) {
  if (contentType.contains('dash+xml')) return true;
  var b = body.replaceFirst('\uFEFF', '').trimLeft();
  for (var i = 0; i < 8; i++) {
    if (b.startsWith('<?')) {
      final end = b.indexOf('?>');
      if (end < 0) return false;
      b = b.substring(end + 2).trimLeft();
    } else if (b.startsWith('<!--')) {
      final end = b.indexOf('-->');
      if (end < 0) return false;
      b = b.substring(end + 3).trimLeft();
    } else {
      break;
    }
  }
  return RegExp(r'^<(?:\w+:)?MPD[\s>]').hasMatch(b);
}

/// A network controller for [url], told to expect HLS when [url] is a
/// live `.ts` on a host [learnHlsHost] has seen redirect to HLS. VOD files
/// on the same host keep the normal detection.
VideoPlayerHdrController streamController(
  String url, {
  Future<ClosedCaptionFile>? closedCaptionFile,
  VideoPlayerOptions? videoPlayerOptions,
  Map<String, String> httpHeaders = const {},
  bool allowEncodedAudio = true,
}) {
  // On a TV box another app taking audio focus (launcher previews, voice
  // assistant, CEC) made ExoPlayer pause silently: a frozen picture with
  // the buffer full and no error (Xiaomi MIBOX4, LOG-V5ET8S:
  // onAudioFocusChange(-1)). mixWithOthers = don't handle audio focus.
  // Phones keep it (pause for a call). The plugin keeps this flag shared,
  // so phones send false explicitly to undo Multiview's true.
  if (videoPlayerOptions == null && Platform.isAndroid) {
    videoPlayerOptions =
        VideoPlayerOptions(mixWithOthers: DeviceTypeService.television);
  }
  // Catch-up keeps its last [CatchupFormat.backBuffer] so −10 replays
  // from memory instead of asking the panel again.
  if (CatchupFormat.isArchiveLink(url)) {
    final o = videoPlayerOptions;
    videoPlayerOptions = VideoPlayerOptions(
      mixWithOthers: o?.mixWithOthers ?? false,
      allowBackgroundPlayback: o?.allowBackgroundPlayback ?? false,
      preventsDisplaySleepDuringVideoPlayback:
          o?.preventsDisplaySleepDuringVideoPlayback ?? true,
      webOptions: o?.webOptions,
      backBufferDurationMs: CatchupFormat.backBuffer.inMilliseconds,
    );
  }
  if (Platform.isAndroid) {
    videoPlayerOptions = AndroidVideoPlayerOptions(
      allowEncodedAudio: allowEncodedAudio,
      options: videoPlayerOptions,
    );
  }
  // A recording (RecordingService.channelFor): a local .ts file.
  if (url.startsWith('/')) {
    return VideoPlayerHdrController.file(File(url),
        closedCaptionFile: closedCaptionFile,
        videoPlayerOptions: videoPlayerOptions);
  }
  // Stream format HLS (Playlist Manager): the account's .ts as .m3u8.
  final link = LiveStreamFormat.urlFor(url);
  final uri = Uri.parse(link);
  if (uri.scheme == 'file') {
    return VideoPlayerHdrController.file(File.fromUri(uri),
        closedCaptionFile: closedCaptionFile,
        videoPlayerOptions: videoPlayerOptions);
  }
  if (uri.scheme == 'content' && Platform.isAndroid) {
    return VideoPlayerHdrController.contentUri(uri,
        closedCaptionFile: closedCaptionFile,
        videoPlayerOptions: videoPlayerOptions);
  }
  // The playlist's `#KODIPROP:inputstream.adaptive.manifest_type`
  // ([StreamDrm.formatKey]): never sent to the server.
  final declared = StreamDrm.formatOf(httpHeaders);
  if (declared != null) httpHeaders = StreamDrm.withoutFormat(httpHeaders);
  final hls = _streamUsesHls(link) || link != url || declared == 'hls';
  final dash = !hls && (declared == 'dash' || _dashUrls.contains(url));
  if (link != url) debugPrint('StreamFormat: HLS (playlist setting)');
  return VideoPlayerHdrController.networkUrl(
    uri,
    formatHint: hls
        ? VideoFormat.hls
        : dash
            ? VideoFormat.dash
            : null,
    httpHeaders: httpHeaders,
    closedCaptionFile: closedCaptionFile,
    videoPlayerOptions: videoPlayerOptions,
  );
}

/// True (once per host) when [error] says [url]'s live `.ts` was not a TS
/// stream **and** the link really answers with an HLS playlist: the caller
/// then retries it, and [streamController] opens that host's channels as
/// HLS from now on. Checked first since 1.0.36: one dead channel answering
/// with an error page used to mark the whole server, and every other
/// channel on it then failed with "Input does not start with the #EXTM3U
/// header" until the app restarted (Romanian channels, Discord photo,
/// 2026-10-22).
Future<bool> learnHlsHost(String url, Object error,
    {http.Client? client}) async {
  if (!error.toString().contains('ERROR_CODE_PARSING_CONTAINER_UNSUPPORTED')) {
    return false;
  }
  final uri = Uri.tryParse(url);
  if (uri == null ||
      !uri.path.toLowerCase().endsWith('.ts') ||
      _hlsHosts.contains(uri.host)) {
    return false;
  }
  final sniff = await sniffStream(url, client: client);
  if (sniff?.kind != 'hls') return false;
  return _hlsHosts.add(uri.host);
}

/// True (once per link) when [url] was opened as HLS only because its host
/// is in [_hlsHosts] and the reply was not a playlist
/// (MANIFEST_MALFORMED): this channel is a plain TS stream on a mixed
/// server, so the caller retries it the normal way.
bool unlearnHlsUrl(String url, Object error) {
  if (!error.toString().contains('ERROR_CODE_PARSING_MANIFEST_MALFORMED')) {
    return false;
  }
  final uri = Uri.tryParse(url);
  if (uri == null ||
      !uri.path.toLowerCase().endsWith('.ts') ||
      !_hlsHosts.contains(uri.host) ||
      _hlsUrls.contains(url)) {
    return false;
  }
  return _notHlsUrls.add(url);
}

bool _streamUsesHls(String url) {
  final uri = Uri.parse(url);
  // A Dispatcharr stream picked in Sources names its format (it has no
  // .m3u8 in the path): opened as HLS at once, not after a failed read
  // and a sniff (clayts450, 2026-11-18: the switch should be smooth).
  final format = uri.queryParameters['output_format']?.toLowerCase();
  if (format == 'hls' || format == 'm3u8') return true;
  return _hlsUrls.contains(url) ||
      (_hlsHosts.contains(uri.host) &&
          uri.path.toLowerCase().endsWith('.ts') &&
          !_notHlsUrls.contains(url));
}

/// Send log, every live play: which copy of a channel started (dajokahn,
/// 2026-11-25, LOG-5MXR4H: TNT Sports 4 froze from a Sports Trak card but
/// "the same channel" played fine from the guide, and the log only had the
/// name). `stream` = a short hash of the address (no host or login in the
/// log), so two plays of one copy show the same tag; `tap` = the recorder's
/// local copy.
@visibleForTesting
String livePlayLogLine(Channel channel, String openUrl) {
  final path = Uri.tryParse(channel.url)?.path.toLowerCase() ?? '';
  final kind = path.endsWith('.m3u8')
      ? 'm3u8'
      : path.endsWith('.ts')
          ? 'ts'
          : 'other';
  final tag =
      sha256.convert(utf8.encode(channel.url)).toString().substring(0, 8);
  return 'LivePlay: ${channel.name} | group ${channel.group} | '
      'playlist ${channel.playlistId} | stream $tag $kind'
      '${openUrl != channel.url ? ' | tap' : ''}'
      '${channel.httpHeaders.isNotEmpty ? ' | headers' : ''}';
}
