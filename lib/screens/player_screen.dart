import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/channel.dart';
import '../services/archive_playback_sources.dart';
import '../widgets/archive_source_drawer.dart';
import '../widgets/live_source_drawer.dart';
import '../widgets/episode_drawer.dart';
import '../utils/playback_modal_back_guard.dart';
import '../services/app_preferences.dart';
import '../services/epg_service.dart';
import '../services/external_player.dart';
import '../services/media_volume.dart';
import '../services/playback_service.dart';
import '../services/playing_game.dart';
import '../services/sports_channel_matcher.dart' show SportsChannelPicks;
import '../services/held_key_swallow.dart';
import '../services/remote_buttons.dart';
import '../services/channel_numbers.dart';
import '../services/subtitle_tracks.dart';
import '../services/watch_game_offer.dart';
import '../services/live_sources.dart';
import '../services/play_on_tv/play_on_tv.dart';
import '../services/play_on_tv/play_on_tv_items.dart';
import '../services/playlist_manager.dart';
import '../widgets/play_on_tv_sheet.dart';
import '../services/skip_segments.dart';
import '../services/same_show.dart';
import '../services/storage_service.dart';
import '../services/tuliprox.dart';
import '../services/tv_system_pip.dart';
import '../services/tv_pip.dart';
import '../widgets/tv_pip_panel.dart';
import '../widgets/tv_pip_permission_dialog.dart';
import '../widgets/top_notice_overlay.dart';
import '../services/catchup_resume.dart';
import '../utils/channel_name_matching.dart';
import '../utils/constants.dart';
import '../utils/data_overlay_options.dart';
import '../utils/scrub_steps.dart';
import '../utils/tv_theme.dart';
import '../utils/video_fit.dart';
import '../widgets/channel_schedule_panel.dart';
import '../widgets/live_channel_info_card.dart';
import '../widgets/native_video_hole.dart';
import '../widgets/data_pool_card.dart';
import '../widgets/data_pool_overlay.dart';
import '../widgets/epg_guide.dart';
import '../widgets/player_bar_title.dart';
import '../widgets/player_controls.dart';
import '../widgets/player_options_order.dart';
import '../widgets/player_overlays.dart';
import '../widgets/skip_segment_button.dart';
import '../widgets/watch_game_button.dart';
import '../widgets/subtitle_overlay.dart';
import '../widgets/player_side_panel.dart';
import '../widgets/player_swipes.dart';
import 'multiview_screen.dart';
import 'search_screen.dart';
import 'sports_live_list_screen.dart' show showFullScreenGameStats;
import '../l10n/l10n.dart';
import '../widgets/media_file_info_overlay.dart';
import '../widgets/player_clock_pill.dart';
import '../widgets/phone_picture_in_picture.dart';
import '../widgets/player_touch_lock.dart';
import '../utils/refined_finish.dart';
import '../services/stream_dashboard/stream_dashboard.dart';
import '../services/stream_dashboard/stream_history.dart';
import '../widgets/stream_dashboard_qr.dart';

/// The route every full-screen player opens with, except from the guide's
/// preview with the native surface on ([PlayerGlideRoute]).
class PlayerPageRoute<T> extends MaterialPageRoute<T> {
  PlayerPageRoute(
      {required super.builder, super.settings, this.instant = false});

  /// No page transition: the launch's full-screen resume, which should
  /// look like the app opened on the channel (TiviMate, owner 2026-11-19).
  final bool instant;

  @override
  Duration get transitionDuration =>
      instant ? Duration.zero : super.transitionDuration;
}

/// Full screen from the Live list / Timeline guide preview while the native
/// surface draws it: the playing picture grows out of the preview and, on
/// Back, shrinks back into it, like Multiview's glide (owner, 2026-11-05).
/// Same player, no reload.
///
/// A first try (dropped 2026-11-03) rode the page transition: the player's
/// first build ate the first frames, and the native surface kept the
/// unscaled size of a scaled hole (a black square). Here the page is only
/// scaled (no relayout per frame), the glide starts once the page is built,
/// and the native surface follows the player's hole and its scaled size
/// ([NativeVideoSurface.gliding]). `PlayerGlide:` lines in Send log give
/// each glide's frame count and worst frame.
class PlayerGlideRoute<T> extends PageRoute<T> {
  PlayerGlideRoute(
      {required this.builder, required this.from, this.instant = false});

  /// The launch's full-screen resume: already full screen ([from] is the
  /// screen), no glide in; Back still shrinks it into the guide's preview
  /// (the plain page's zoom-out read as a flash, owner 2026-11-19).
  final bool instant;

  final WidgetBuilder builder;

  /// The preview on screen (logical pixels).
  final Rect from;

  /// Completes once the picture is full screen.
  final glided = Completer<void>();

  /// Into full screen, like TiviMate's (screen recordings on the Homatics,
  /// 2026-11-13): a big first step that settles into full screen in ~200 ms.
  /// Ours eased in over 280 ms and felt slow (~415 ms on the box).
  static const glide = Duration(milliseconds: 220);
  static const curve = Curves.easeOutCubic;

  /// The way back, measured on TiviMate (owner's clip, 2026-11-05, 30 fps):
  /// the shrink starts at full speed (a quarter of the way in its first
  /// frame) and settles into the preview, ~220 ms. Ours eased in.
  static const backGlide = Duration(milliseconds: 220);
  static const backCurve = Curves.easeOutCubic;

  /// The frames Back held for (ms each), and the slowest build / raster
  /// from Back until a second later (`PlayerGlide: back frames`).
  final heldFrames = <int>[];

  /// The glide out of [playback]'s preview, or the plain switch when the
  /// native surface doesn't draw it or no preview of it is on screen.
  static PageRoute<void> open(PlaybackService playback, WidgetBuilder builder) {
    final c = playback.controller;
    final from = c != null && PlaybackService.drawsNativeSurface(c)
        ? NativeVideoSurface.holeRect(playerId: SubtitleTracks.playerIdOf(c))
        : null;
    if (from == null || from.width < 16 || from.height < 16) {
      return PlayerPageRoute(builder: builder);
    }
    return PlayerGlideRoute(builder: builder, from: from);
  }

  // Opaque only once the transition is done: the guide stays painted around
  // the picture while it grows, and again while it shrinks.
  @override
  bool get opaque => true;

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  // The page's first frame plus the glide (which starts after it).
  @override
  Duration get transitionDuration =>
      instant ? Duration.zero : const Duration(milliseconds: 700);

  @override
  Duration get reverseTransitionDuration => glide;

  /// Set by the glide: plays the glide back, then calls [_finishBack].
  VoidCallback? _onBack;
  bool _gone = false;

  /// How long Back held the picture full screen (see [didPop]).
  int heldMs = 0;

  /// Back: the guide below rebuilds on its first frame back (it skips
  /// rebuilds while hidden), ~200 ms on the Formuler, and that frame ate
  /// the glide back's first frames (5 frames of 17, LOG-3B5RGF). The picture
  /// stays where it is until that frame is drawn and a frame is quick again
  /// (the guide's post-frame focus work done; at most 600 ms), then glides
  /// back whole.
  @override
  bool didPop(T? result) {
    final popped = super.didPop(result);
    final c = controller;
    if (c == null || !c.isAnimating) return popped;
    c.stop();
    final held = Stopwatch()..start();
    _watchFrames();
    Future<void> frame() async {
      final f = Stopwatch()..start();
      await WidgetsBinding.instance.endOfFrame;
      heldFrames.add(f.elapsedMilliseconds);
    }

    unawaited(() async {
      await Future.any([
        () async {
          await frame();
          await frame();
          while (held.elapsedMilliseconds < 600) {
            await frame();
            if (heldFrames.last < 30) break;
          }
        }(),
        Future<void>.delayed(const Duration(milliseconds: 600)),
      ]);
      if (_gone) return;
      heldMs = held.elapsedMilliseconds;
      final back = _onBack;
      if (back != null) {
        back();
      } else {
        unawaited(controller?.reverse());
      }
    }());
    return popped;
  }

  /// Build vs raster of the guide's comeback: which side to make cheaper.
  /// Release builds report frame timings in batches, so the line comes a
  /// second and a half after Back.
  void _watchFrames() {
    var build = 0, raster = 0, slow = <String>[];
    void onTimings(List<FrameTiming> timings) {
      for (final t in timings) {
        final b = t.buildDuration.inMilliseconds;
        final r = t.rasterDuration.inMilliseconds;
        build = math.max(build, b);
        raster = math.max(raster, r);
        if ((b >= 30 || r >= 30) && slow.length < 6) slow.add('$b/$r');
      }
    }

    SchedulerBinding.instance.addTimingsCallback(onTimings);
    Timer(const Duration(milliseconds: 1500), () {
      SchedulerBinding.instance.removeTimingsCallback(onTimings);
      debugPrint('PlayerGlide: back frames build max ${build}ms raster max '
          '${raster}ms, slow (build/raster ms) [${slow.join(' ')}],'
          ' held frames $heldFrames');
    });
  }

  /// The glide back is done: the route goes.
  void _finishBack() {
    if (!_gone) controller?.value = 0;
  }

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }

  @override
  Widget buildPage(BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation) =>
      builder(context);

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation, Widget child) =>
      _PlayerGlide(route: this, child: child);
}

class _PlayerGlide extends StatefulWidget {
  const _PlayerGlide({required this.route, required this.child});

  final PlayerGlideRoute<dynamic> route;
  final Widget child;

  @override
  State<_PlayerGlide> createState() => _PlayerGlideState();
}

class _PlayerGlideState extends State<_PlayerGlide>
    with SingleTickerProviderStateMixin {
  /// 0 = on the preview, 1 = full screen.
  final _t = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(_tick);
  late final Animation<double> _page = widget.route.animation!;

  /// Time-based, but one frame never moves the picture more than this much
  /// time's worth: after a slow frame (startup work, the guide's comeback,
  /// LOG-EPR56D) the glide slows for a moment instead of jumping ahead.
  static const _maxStepMs = 33;

  double _target = 1;
  Completer<void>? _run;
  Duration _lastTick = Duration.zero;

  /// Going back, and where the preview is now.
  bool _back = false;
  Rect? _backTo;

  final _clock = Stopwatch();
  int _frames = 0;
  int _worstMs = 0;

  @override
  void initState() {
    super.initState();
    _page.addStatusListener(_onPageStatus);
    if (widget.route.instant) {
      _t.value = 1;
      widget.route.glided.complete();
      return;
    }
    NativeVideoSurface.gliding = widget.route;
    // After the page's first frame and the one after it: that build is the
    // heavy part, and the glide's clock must not count it.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _back) return;
      await _glideTo(1);
      if (!mounted || _back) return;
      _log('in');
      if (NativeVideoSurface.gliding == widget.route) {
        NativeVideoSurface.gliding = null;
      }
      if (!widget.route.glided.isCompleted) widget.route.glided.complete();
    });
  }

  Future<void> _glideTo(double target) {
    _ticker.stop();
    _run?.complete();
    final run = _run = Completer<void>();
    _target = target;
    _lastTick = Duration.zero;
    _frames = 0;
    _worstMs = 0;
    _clock
      ..reset()
      ..start();
    _ticker.start();
    return run.future;
  }

  void _tick(Duration elapsed) {
    final stepMs = (elapsed - _lastTick).inMilliseconds;
    _lastTick = elapsed;
    _frames++;
    _worstMs = math.max(_worstMs, stepMs);
    final length = _back ? PlayerGlideRoute.backGlide : PlayerGlideRoute.glide;
    final step = math.min(stepMs, _maxStepMs) / length.inMilliseconds;
    final t = _t.value;
    final next =
        _target > t ? math.min(_target, t + step) : math.max(_target, t - step);
    _t.value = next;
    if (next == _target) {
      _ticker.stop();
      final run = _run;
      _run = null;
      run?.complete();
    }
  }

  void _onPageStatus(AnimationStatus status) {
    if (status != AnimationStatus.reverse || _back) return;
    _back = true;
    _ticker.stop();
    NativeVideoSurface.gliding = widget.route;
    widget.route._onBack = _glideBack;
  }

  /// Once the guide is drawn again (its preview where it is now).
  Future<void> _glideBack() async {
    if (!mounted) return;
    _backTo = NativeVideoSurface.holeRect(skip: widget.route);
    await _glideTo(0);
    if (!mounted) return;
    _log('out');
    widget.route._finishBack();
  }

  void _log(String way) =>
      debugPrint('PlayerGlide: $way ${_clock.elapsedMilliseconds} ms,'
          ' $_frames frames, worst $_worstMs ms'
          '${way == 'out' ? ', held ${widget.route.heldMs} ms' : ''}');

  @override
  void dispose() {
    widget.route._onBack = null;
    if (NativeVideoSurface.gliding == widget.route) {
      NativeVideoSurface.gliding = null;
    }
    if (!widget.route.glided.isCompleted) widget.route.glided.complete();
    _run?.complete();
    _page.removeStatusListener(_onPageStatus);
    _ticker.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return ValueListenableBuilder<double>(
      valueListenable: _t,
      // Always the same Transform (identity once full screen): the player
      // page below must keep its state.
      child: widget.child,
      builder: (context, t, child) {
        final from = _back ? _backTo ?? widget.route.from : widget.route.from;
        // Back: t runs 1 -> 0, the curve over the shrink (1 - t).
        final k = _back
            ? 1 - PlayerGlideRoute.backCurve.transform(1 - t)
            : PlayerGlideRoute.curve.transform(t);
        final r = Rect.lerp(from, Offset.zero & size, k)!;
        return Transform(
          transform: Matrix4.translationValues(r.left, r.top, 0)
            ..scaleByDouble(r.width / size.width, r.height / size.height, 1, 1),
          child: child,
        );
      },
    );
  }
}

/// Fullscreen playback screen. Pushed when a channel is tapped on a phone,
/// or when the mini-player bar is tapped to expand back into fullscreen —
/// either way it attaches to the same shared [PlaybackService] controller,
/// so it never restarts playback that's already running.
///
/// Also owns the actual "fullscreen" behavior other apps mean by that word:
/// landscape orientation + hidden system bars ([_cycleFit]) — but
/// only the "hidden system bars" half of that on a TV-sized screen. A TV
/// never physically rotates, so forcing an orientation there does nothing
/// useful and can actively backfire: [AppPreferences.layoutMode] "auto"
/// (see main.dart) picks the TV UI vs. phone UI based on
/// `MediaQuery.size.width`, and forcing `portraitUp` on restore was
/// observed to shrink that reported width enough to flip the *entire app*
/// into the phone layout after leaving fullscreen on a TV box. Orientation
/// is now only ever touched when [_isTvLayout] is false.
///
/// D-pad navigation is a small explicit state machine rather than default
/// focus traversal, mirroring the fix applied to [TvHomeScreen]'s columns:
/// - **Left** (live only, no bar focused) opens [PlayerSidePanel] — Last
///   channels / Favourites / My Teams / Live now. It used to exit back to
///   the list; the owner moved that to Back only (2026-10-14).
/// - **Up** first reveals the top bar (back/search/fullscreen + the
///   current/next EPG line for live channels); pressed again, it moves
///   focus onto the back button so Left/Right can reach Search too.
/// - **Down** does the same for the bottom bar (title/seek bar/play-pause);
///   once focus is inside it with nowhere further to move, a further Down
///   reveals `PlayerControls`'s own secondary action row (Recall/Reload/
///   audio track/linked-channel) — see [_moreVisible].
/// Both bars auto-hide after inactivity so they can't permanently trap the
/// D-pad the way the seek bar used to.
///
/// **Remote (TV) flow since 2026-11-05 (owner, TiviMate-style):** no top
/// bar. A: video only — Up/Down change channel on live (Fire Sticks have no
/// CH+/CH-), OK = B. B: the player bar (focus on Play/Pause) + the channel
/// info card; Up from the bar reaches the card's Channel schedule, Down = C.
/// C: the options row ([PlayerControls.optionsRow]) replaces the bar; Up or
/// Back = B. Back in B = A; 6 s without a key = A. Touch keeps the old bars.
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.channel, this.sources});

  final Channel channel;
  final ArchivePlaybackSources? sources;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    implements RemotePlayerTarget, ChannelNumberTarget {
  bool _immersive = false;
  bool _topVisible = false;
  bool _bottomVisible = false;
  bool _touchLocked = false;

  void _setTouchLocked(bool locked) {
    _hideTimer?.cancel();
    _zapInfoTimer?.cancel();
    _dataPoolTimer?.cancel();
    _skipCommit?.cancel();
    setState(() {
      _touchLocked = locked;
      _topVisible = !locked;
      _bottomVisible = !locked;
      _moreVisible = false;
      _optionsVisible = false;
      _panelOpen = false;
      _scheduleOpen = false;
      _zapInfoVisible = false;
      _dataPoolVisible = false;
      _skipTarget = null;
      _skipSteps = 0;
      _scrubSteps.reset();
    });
    if (!locked) {
      _resetHideTimer();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_touchLocked) _rootFocus.requestFocus();
      });
    }
  }

  /// Whether `PlayerControls`'s secondary ("more") action row — Recall,
  /// Reload, audio track, linked-channel failover — is expanded. A second
  /// Down press once focus is already inside the bottom bar with nowhere
  /// further to move reveals it (see [_handleDown]) — found this exact
  /// "press Down again" pattern on a competitor's player by accident, with
  /// no visual cue it existed; [PlayerControls.onToggleMore]'s chevron
  /// hint is what keeps that from being true here too. Reset alongside
  /// [_topVisible]/[_bottomVisible] on auto-hide so the bar always starts
  /// collapsed again next time it's revealed.
  bool _moreVisible = false;
  Timer? _hideTimer;

  /// Remote only: the options row (state C), shown instead of the bar.
  bool _optionsVisible = false;
  final FocusScopeNode _optionsScope =
      FocusScopeNode(debugLabel: 'player-options');

  /// The bar button focused when the options row opened (Up returns to it).
  FocusNode? _barFocusBeforeOptions;

  /// Request counter for the independent Media Hub selected-file cue.
  final _fileInfoRequests = ValueNotifier<int>(0);

  /// CH+/CH- info card ([LiveChannelInfoCard]) — separate from the top bar so a
  /// zap shows what's on without moving focus or the bars.
  bool _zapInfoVisible = false;
  Timer? _zapInfoTimer;

  /// Data pool card ([DataPoolCard]) under the info card — OK only, when
  /// Settings > General > Data pool display is on. Stays 10 s (more to
  /// read than the info card's 4 s); OK again hides both.
  bool _dataPoolVisible = false;
  Timer? _dataPoolTimer;

  /// The picture mode just picked, named at the top for a moment
  /// ([_cycleFit]); [_fitPill] keeps the last one while it fades out.
  bool _fitPillVisible = false;
  VideoFit _fitPill = VideoFit.fit;
  Timer? _fitPillTimer;

  /// Skip intro / recap / credits on episodes (IntroDB, Settings >
  /// Playback > Skip intro). OK skips while its button shows.
  final _skip = SkipSegmentWatcher();

  /// The pill, focused by Up from the player bar (OK there reaches the
  /// focused bar button, not the pill). Focus returns to the screen when
  /// the pill goes away under it.
  final FocusNode _skipFocus = FocusNode(debugLabel: 'player-skip');

  bool get _skipShowing => _skip.visibleWith(_bottomVisible) != null;

  void _onSkipChanged() {
    if (_skipFocus.hasFocus && !_skipShowing) _rootFocus.requestFocus();
  }

  /// Watch game pill (Settings > Sports Trak > Watch game button): a
  /// reminded game started. Up from the bar (or from the skip pill) reaches
  /// it, OK switches; it never switches by itself (owner, 1.0.51).
  final FocusNode _watchFocus = FocusNode(debugLabel: 'player-watch-game');

  /// Like the skip pill: 10 s when it arrives (once per game), then
  /// only while the player bar shows or the pill has focus (owner, +544:
  /// it stayed forever).
  WatchGameOffer? get _watchOffer {
    final offer = WatchGameOffer.current.value;
    if (offer == null || offer.expired) return null;
    final playing = _playback.currentChannel ?? widget.channel;
    if (offer.channel.id == playing.id) return null;
    final fresh =
        _watchShownUntil != null && DateTime.now().isBefore(_watchShownUntil!);
    return fresh || _bottomVisible || _watchFocus.hasFocus ? offer : null;
  }

  DateTime? _watchShownUntil;
  Timer? _watchTimer;

  /// The bottom bar's measured height: the Watch game pill hugs its top
  /// edge (owner, +546), and the bar is taller with a seek bar (VOD).
  final _bottomBarKey = GlobalKey();
  double _bottomBarHeight = 96;

  void _measureBottomBar() {
    final box = _bottomBarKey.currentContext?.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      final h = box.size.height;
      if ((h - _bottomBarHeight).abs() > 1 && mounted) {
        setState(() => _bottomBarHeight = h);
      }
    }
    final row = _optionsRowKey.currentContext?.findRenderObject();
    if (row is RenderBox && row.hasSize) {
      final h = row.size.height;
      if ((h - _optionsRowHeight).abs() > 1 && mounted) {
        setState(() => _optionsRowHeight = h);
      }
    }
  }

  /// The options row's measured height: the Data pool overlay in a bottom
  /// corner sits above it.
  final _optionsRowKey = GlobalKey();
  double _optionsRowHeight = 120;

  /// The Data pool overlay's distance from the top: under the touch top
  /// bar while it shows, under the clock in the top-right corner.
  double _dataOverlayTop(AppPreferences prefs, bool infoBarShown) {
    final pad = MediaQuery.paddingOf(context).top;
    if (_touch && _topVisible) return pad + 72;
    final clockShown = prefs.playerClock && !infoBarShown;
    if (clockShown && !DataOverlayOptions.isLeft(prefs.dataOverlayCorner)) {
      return pad + 6 + PlayerClockPill.height + 6;
    }
    return pad + 12;
  }

  /// ... and from the bottom: above the player bar / options row.
  double _dataOverlayBottom(bool infoBarShown) {
    if (_bottomVisible || infoBarShown) return _bottomBarHeight + 8;
    if (_optionsVisible) return _optionsRowHeight + 8;
    return MediaQuery.paddingOf(context).bottom + 16;
  }

  void _armWatchTimer() {
    _watchTimer?.cancel();
    final offer = WatchGameOffer.current.value;
    if (offer == null || offer.announced) return;
    offer.announced = true;
    const shown = Duration(seconds: 10);
    _watchShownUntil = DateTime.now().add(shown);
    _watchTimer = Timer(shown, () {
      if (mounted) setState(() {});
    });
  }

  /// The stream is Tuliprox's busy video, not the channel: say why, and
  /// which channels already playing can be joined (in Sources). A refusal
  /// shows the error screen instead.
  void _onTuliproxFallback() {
    final n = Tuliprox.instance.fallbackNotice.value;
    if (n == null ||
        !mounted ||
        _playback.error != null ||
        _playback.currentChannel?.url != n.url) {
      return;
    }
    final text = tuliproxFallbackMessage(n.reason);
    if (text == null) return;
    TopNotice.show(text, duration: const Duration(seconds: 8));
  }

  /// Something the Tuliprox server says about this channel (its event
  /// stream: another device took it, the server moved it to another
  /// source) or about a recording ([url] empty).
  void _onTuliproxEvent() {
    final n = Tuliprox.instance.eventNotice.value;
    final playing = _playback.currentChannel?.url;
    if (n == null || !mounted) return;
    if (n.url.isNotEmpty &&
        (playing == null || !Tuliprox.sameStream(playing, n.url))) {
      return;
    }
    TopNotice.show(n.text, duration: const Duration(seconds: 6));
  }

  void _onWatchOfferChanged() {
    if (!mounted) return;
    _armWatchTimer();
    if (_watchFocus.hasFocus && _watchOffer == null) _rootFocus.requestFocus();
    setState(() {});
  }

  void _watchGame(WatchGameOffer offer) {
    if (_watchFocus.hasFocus) _rootFocus.requestFocus();
    WatchGameOffer.current.value = null;
    _zapTo(offer.channel);
  }

  /// Game stats (options row; a phone's pill > More; Kal-el23, Discord,
  /// 2026-12-05): the game Sports Trak finds on the live channel playing
  /// ([PlayingGame], shared with the side panel's This game). Looked up 3 s
  /// after a channel starts (a zap moves it on), and again when the bar or
  /// the options row opens if that lookup is a minute old. No timer runs
  /// while nothing changes.
  String? _gameChannelId;
  Timer? _gameLookup;

  void _onGameChannel() {
    final channel = _playback.currentChannel;
    final id = channel != null && channel.isLive ? channel.id : null;
    if (id == _gameChannelId) return;
    _gameChannelId = id;
    _gameLookup?.cancel();
    if (id != null) _gameLookup = Timer(const Duration(seconds: 3), _checkGame);
  }

  void _onPlayingGameChanged() {
    if (mounted) setState(() {});
  }

  void _checkGame() {
    if (!mounted) return;
    final channel = _playback.currentChannel;
    final storage = context.read<StorageService>();
    if (channel == null ||
        !channel.isLive ||
        _playback.catchup != null ||
        storage.getSportsOff()) {
      return;
    }
    unawaited(PlayingGame.check(channel,
        storage: storage,
        playlist: context.read<PlaylistManager>(),
        epg: context.read<EpgService>()));
  }

  /// The game on [channel] when the Game stats option shows: live (not a
  /// catch-up), Sports Trak on.
  PlayingGame? _statsGame(Channel channel) => channel.isLive &&
          _playback.catchup == null &&
          !context.read<StorageService>().getSportsOff()
      ? PlayingGame.on(channel.id)
      : null;

  /// Phones: More > Play on TV. A movie / episode goes on at the same point
  /// on the TV; once it plays there, it pauses here.
  Future<void> _playOnTv(Channel channel) async {
    final item =
        PlayOnTvItems.channel(context.read<PlaylistManager>(), channel);
    if (item == null) return;
    final controller = _playback.controller;
    final at = channel.isLive || controller == null
        ? null
        : controller.value.position.inMilliseconds;
    final answer = await showPlayOnTvSheet(context, item, positionMs: at);
    if (!mounted || answer?.result != PlayOnTvResult.playing) return;
    if (_playback.controller?.value.isPlaying ?? false) {
      await _playback.togglePlayPause();
    }
  }

  /// Game stats: the game's stats over the whole picture, see-through
  /// ([showFullScreenGameStats]). Watch on a channel there plays it, as the
  /// side panel's This game does (another source becomes the game's pick).
  Future<void> _openGameStats() async {
    final channel = _playback.currentChannel;
    if (channel == null || _sourceDrawerOpen) return;
    final found = _statsGame(channel);
    if (found == null) return;
    final storage = context.read<StorageService>();
    _sourceBackGuard.opened();
    _hideTimer?.cancel();
    setState(() {
      _topVisible = false;
      _bottomVisible = false;
      _optionsVisible = false;
      _moreVisible = false;
    });
    try {
      final picked = await showFullScreenGameStats(context,
          game: found.game,
          sources: found.sources,
          hideScores: storage.getSportsHideScores());
      if (!mounted ||
          picked == null ||
          picked.id == channel.id ||
          _playback.currentChannel?.id != channel.id) {
        return;
      }
      if (picked.id != found.sources.first.channel.id) {
        unawaited(SportsChannelPicks.load(storage)
            .pickForGame(found.game, picked.id));
      }
      _zapTo(picked);
    } finally {
      if (mounted) {
        _sourceBackGuard.closed();
        _rootFocus.requestFocus();
      }
    }
  }

  void _onOk() {
    if (_sourceDrawerOpen) return;
    final segment = _skip.visibleWith(_bottomVisible);
    if (segment != null && !_panelOpen && !_scheduleOpen) {
      _skipSegment(segment);
      return;
    }
    if (!_touch) {
      _openBar();
      return;
    }
    _toggleInfoCard();
  }

  /// Remote, state B: the player bar with Play/Pause focused, the channel
  /// info card above it on live/catch-up, and the Data pool card when that
  /// setting is on (what OK used to show on its own).
  void _openBar() {
    if (_panelOpen || _scheduleOpen) return;
    final current = _playback.currentChannel ?? widget.channel;
    if (current.mediaFileInfo != null) _fileInfoRequests.value++;
    final live = current.isLive || _playback.catchup != null;
    _zapInfoTimer?.cancel();
    // No Data pool here: on TV it opens from the options row's Stream info
    // only (owner, 2026-11-05).
    setState(() {
      _zapInfoVisible = live;
      _optionsVisible = false;
    });
    _resetHideTimer();
    _focusBottomBar();
    // A game may have started since this channel was looked up.
    _checkGame();
  }

  /// Remote, state C: the options row replaces the bar and the info card.
  void _openOptions() {
    _barFocusBeforeOptions = FocusManager.instance.primaryFocus;
    _dataPoolTimer?.cancel();
    setState(() {
      _optionsVisible = true;
      _bottomVisible = false;
      _zapInfoVisible = false;
      // It sat over the row (owner photo, 2026-11-05); Stream info reopens it.
      _dataPoolVisible = false;
    });
    _resetHideTimer();
    _checkGame();
    // Next frames: the row is ExcludeFocus'd until it's visible, then
    // land on its first tile.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_optionsVisible) return;
      _optionsScope.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_optionsVisible) return;
        if (FocusManager.instance.primaryFocus == _optionsScope) {
          _optionsScope.nextFocus();
        }
      });
      WidgetsBinding.instance.scheduleFrame();
    });
  }

  /// Up / Back from the options row: the bar again, on the button it left.
  void _closeOptions() {
    if (!_optionsVisible) return;
    final current = _playback.currentChannel ?? widget.channel;
    setState(() {
      _optionsVisible = false;
      _bottomVisible = true;
      _zapInfoVisible = current.isLive || _playback.catchup != null;
    });
    _resetHideTimer();
    final previous = _barFocusBeforeOptions;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (previous != null && previous.context != null) {
        previous.requestFocus();
      } else {
        _focusBottomBar();
      }
    });
  }

  /// Remote, state A or a bar without focus: hide everything, focus the video.
  void _hideAll() {
    _hideTimer?.cancel();
    setState(() {
      _bottomVisible = false;
      _optionsVisible = false;
      _zapInfoVisible = false;
    });
    _rootFocus.requestFocus();
  }

  /// What Up/Down zap from (catch-up zaps from its live channel).
  bool get _zappable => (_playback.liveChannel ?? widget.channel).isLive;

  void _skipSegment(SkipSegment segment) {
    if (_skipFocus.hasFocus) _rootFocus.requestFocus();
    final next = _playback.nextUpChannel;
    _skip.skip(segment,
        playNext: next == null ? null : () => _playback.play(next));
  }

  /// [PlayerSidePanel] showing (Left on a live channel). Back closes it
  /// instead of leaving the player (see the PopScope in [build]).
  bool _panelOpen = false;

  /// It was opened on its Favourites tab (an arrow set to Favourites in
  /// Settings > Remote).
  bool _panelFavourites = false;

  /// The screen's own key-catching Focus — focus goes back here when the
  /// panel closes, so Up/Down/Left work again straight away.
  final FocusNode _rootFocus = FocusNode(debugLabel: 'player-root');

  void _openPanel({bool favourites = false}) {
    _hideTimer?.cancel();
    setState(() {
      _panelOpen = true;
      _panelFavourites = favourites;
      _topVisible = false;
      _bottomVisible = false;
      _optionsVisible = false;
      _moreVisible = false;
    });
  }

  void _closePanel() {
    if (!_panelOpen) return;
    setState(() => _panelOpen = false);
    _rootFocus.requestFocus();
  }

  /// "Channel schedule" control inside the info card: Up from the card
  /// focuses it, OK opens [ChannelSchedulePanel] (owner, 2026-10-28).
  final FocusNode _scheduleChipFocus =
      FocusNode(debugLabel: 'player-schedule-chip');

  /// [ChannelSchedulePanel] showing. Back closes it (PopScope).
  bool _scheduleOpen = false;

  void _focusScheduleChip() {
    _zapInfoTimer?.cancel();
    _scheduleChipFocus.requestFocus();
  }

  /// Down/Back on the chip: back to the video, the card hides as usual.
  void _leaveScheduleChip() {
    if (!_touch) {
      _focusBottomBar();
      return;
    }
    _rootFocus.requestFocus();
    _zapInfoTimer?.cancel();
    _zapInfoTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _zapInfoVisible = false);
    });
  }

  void _openSchedule() {
    _hideTimer?.cancel();
    _zapInfoTimer?.cancel();
    _dataPoolTimer?.cancel();
    setState(() {
      _scheduleOpen = true;
      _zapInfoVisible = false;
      _dataPoolVisible = false;
      _topVisible = false;
      _bottomVisible = false;
      _optionsVisible = false;
      _moreVisible = false;
    });
  }

  void _closeSchedule() {
    if (!_scheduleOpen) return;
    setState(() => _scheduleOpen = false);
    _rootFocus.requestFocus();
  }

  KeyEventResult _onScheduleChipKey(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      if (event is KeyDownEvent) _openSchedule();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      if (event is KeyDownEvent) _leaveScheduleChip();
      return KeyEventResult.handled;
    }
    // Up/Left/Right stay on the chip (the root would open the bars or the
    // side panel under it).
    if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  late final _sourceBackGuard = PlaybackModalBackGuard(onChanged: () {
    if (mounted) setState(() {});
  });
  bool get _sourceDrawerOpen => _sourceBackGuard.isOpen;

  Future<void> _openSources() async {
    final sources = widget.sources;
    final channel = _playback.currentChannel;
    if (sources == null || channel == null || _sourceDrawerOpen) return;
    _sourceBackGuard.opened();
    _hideTimer?.cancel();
    setState(() {
      _topVisible = false;
      _bottomVisible = false;
      _optionsVisible = false;
      _moreVisible = false;
    });
    try {
      final selection = await showArchiveSourceDrawer(context,
          sources: sources, channelId: channel.id);
      if (!mounted ||
          selection == null ||
          _playback.currentChannel?.id != channel.id) {
        return;
      }
      await sources.remember(channel.id, selection.option);
      if (!mounted || _playback.currentChannel?.id != channel.id) return;
      // Same title/episode ID, new URL: teardown saves its exact position
      // before the replacement controller reads the normal resume point.
      await _playback.replaceStream(selection.channel);
    } catch (_) {
      if (mounted) {
        TopNotice.show(tr('Could not switch stream. Try another source.'));
      }
    } finally {
      if (mounted) {
        _sourceBackGuard.closed();
        _rootFocus.requestFocus();
      }
    }
  }

  /// The show's episodes (options row > Episodes, the phone's top bar):
  /// another episode plays here, no trip back to the show page.
  Future<void> _openEpisodes() async {
    final episodes = _playback.episodeList;
    final channel = _playback.currentChannel;
    if (episodes == null || channel == null || _sourceDrawerOpen) return;
    final storage = context.read<StorageService>();
    _sourceBackGuard.opened();
    _hideTimer?.cancel();
    setState(() {
      _topVisible = false;
      _bottomVisible = false;
      _optionsVisible = false;
      _moreVisible = false;
    });
    try {
      final picked = await showEpisodeDrawer(context, entries: [
        for (final e in episodes)
          EpisodeEntry(
            channel: e,
            current: e.id == channel.id,
            season: _playback.seasonOfEpisode(e.id),
            progress: storage.getWatchedFraction(e.id),
            watched: storage.isFullyWatched(e.id),
          ),
      ]);
      if (!mounted ||
          picked == null ||
          _playback.currentChannel?.id != channel.id) {
        return;
      }
      await _playback.play(episodes[picked]);
    } finally {
      if (mounted) {
        _sourceBackGuard.closed();
        _rootFocus.requestFocus();
      }
    }
  }

  /// A Tuliprox source switch reaches the screen after the buffer: the
  /// player watches for it (and unsticks it), then says it changed. No
  /// [name]: a refused switch the server undid (the same jump, no message).
  void _watchServerSwitch(String? name) {
    // Said as soon as the new picture is on screen (the watch goes on
    // guarding it), not after the 2 s of steady picture "landed" waits for.
    final ch = _playback.currentChannel?.id;
    unawaited(_playback.watchSourceSwitch(onPicture: () {
      if (!mounted || name == null || _playback.currentChannel?.id != ch) {
        return;
      }
      TopNotice.show(tr('Source changed to {stream}.', {'stream': name}));
      StreamDashboard.instance.note(StreamEventKind.source, name);
    }));
  }

  /// Live: the playing channel's other sources (quality copies, editor
  /// fallbacks, the same channel in other playlists), picked by hand; the
  /// last row adds one (a playlist editor fallback) and reopens the list.
  Future<void> _openLiveSources() async {
    final channel = _playback.currentChannel;
    if (channel == null || !channel.isLive || _sourceDrawerOpen) return;
    final manager = context.read<PlaylistManager>();
    _sourceBackGuard.opened();
    _hideTimer?.cancel();
    setState(() {
      _topVisible = false;
      _bottomVisible = false;
      _optionsVisible = false;
      _moreVisible = false;
    });
    try {
      while (mounted && _playback.currentChannel?.id == channel.id) {
        final playing = _playback.currentChannel!;
        final (:rows, :canAdd) = await liveSourceRows(manager, playing);
        if (!mounted || _playback.currentChannel?.id != channel.id) return;
        final sources = [for (final r in rows) r.$1];
        final entries = [for (final r in rows) r.$2];
        Channel? other;
        final picked = await showLiveSourceDrawer(context,
            canAdd: canAdd,
            entries: entries,
            sameShow: () => SameShow.find(playing,
                playlist: manager,
                epg: context.read<EpgService>(),
                storage: context.read<StorageService>()),
            onSameShow: (c) => other = c);
        // Also on: a normal zap to that channel (history, its own sources).
        if (other case final c? when mounted) {
          await _playback.play(c);
          return;
        }
        if (!mounted ||
            picked == null ||
            _playback.currentChannel?.id != channel.id) {
          return;
        }
        if (picked != liveSourceAdd) {
          StreamDashboard.instance.notePicked(sources[picked],
              index: picked,
              quality: entries[picked].quality ??
                  liveSourceQuality(entries[picked].channel));
          final note = await playPickedLiveSource(
              playing, sources[picked], _playback.playLiveSource,
              playChannel: (c) => _playback.play(c),
              onServerSwitch: _watchServerSwitch,
              reconnect: _playback.reconnectAfterServerSwitch);
          if (note != null && mounted) TopNotice.show(note);
          return;
        }
        await manager.ensureLiveChannelsLoaded();
        if (!mounted) return;
        final fallback = await showLiveSourceSearch(context,
            title: tr('Another source for {channel}',
                {'channel': sources.first.name}),
            channels: manager.visibleChannels(category: 'tv'),
            suggest: channelCopyProbe(channelCopyKey(sources.first.name)),
            skipUrls: {for (final s in sources) s.url},
            describe: (c) => [
                  manager.playlistNameFor(c.playlistId).trim(),
                  c.group,
                ].where((s) => s.isNotEmpty).join(' · '));
        if (!mounted || fallback == null) continue;
        final added = await manager.addLiveFallback(sources.first, fallback);
        if (!mounted) return;
        if (!added) TopNotice.show(tr('That source is already on the list.'));
      }
    } finally {
      if (mounted) {
        _sourceBackGuard.closed();
        _rootFocus.requestFocus();
      }
    }
  }

  /// Refreshed on every build (see [build]) and read from [_cycleFit]
  /// / [_restoreChrome] / [dispose] — those don't call [build] themselves,
  /// so this caches the last-known answer rather than doing a fresh
  /// `context.watch`/`MediaQuery.of` lookup from places where that's
  /// unsafe (dispose) or unnecessary (a plain button handler).
  bool _isTvLayout = false;

  /// A touch device (phone/tablet), refreshed on every build like
  /// [_isTvLayout] — unlike that one it stays true for a phone held
  /// sideways, whose width can pass the TV-layout threshold.
  bool _touch = false;

  /// Remote + a live channel: the one bottom info bar
  /// ([PlayerControls.liveInfoBar]) is both the zap info and the bar; the
  /// info card at the top stays for catch-up and touch. Refreshed on every
  /// build like [_touch].
  bool _infoBar = false;

  /// The rotate button forced an orientation (released on leaving).
  bool _rotated = false;

  /// Touch devices: the orientation the system bars were last set for —
  /// hidden in landscape (they sat over the video and the player bar,
  /// Pixel 10 Pro XL, Discord 2026-10-28), shown in portrait unless Fill.
  Orientation? _barsFor;
  bool _barsHidden = false;

  void _syncSystemBars(Orientation orientation) {
    if (_barsFor == orientation) return;
    _barsFor = orientation;
    final hide = _immersive || orientation == Orientation.landscape;
    if (hide == _barsHidden) return;
    _barsHidden = hide;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SystemChrome.setEnabledSystemUIMode(
          hide ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
    });
  }

  final FocusScopeNode _topScope = FocusScopeNode(debugLabel: 'player-top');
  final FocusNode _playFocus = FocusNode(debugLabel: 'player-play');
  final FocusScopeNode _bottomScope =
      FocusScopeNode(debugLabel: 'player-bottom');

  /// The "Switch to linked channel" button VideoPlayerPane shows on a
  /// playback error — owned here (not by that button itself) so Up/Down can
  /// treat it as a third explicit zone. See
  /// [VideoPlayerPane.switchButtonFocusNode]'s doc comment for why.
  final FocusNode _switchButtonFocus =
      FocusNode(debugLabel: 'player-switch-button');

  /// Refreshed on every build, same pattern as [_isTvLayout] — read from
  /// [_handleUp]/[_handleDown], which don't run during a build themselves.
  bool _hasSwitchButton = false;

  bool get _focusInBar =>
      _topScope.hasFocus || _bottomScope.hasFocus || _optionsScope.hasFocus;

  /// Search from the player should land on the tab that matches what's
  /// playing — inferred from the Xtream id prefix (see
  /// XtreamApiService.getVodStreams/getSeriesEpisodes/getLiveStreams).
  String get _searchScope {
    final id = widget.channel.id;
    if (id.startsWith('xt_vod_')) return 'Movies';
    if (id.startsWith('xt_ep_')) return 'TV Shows';
    return 'TV';
  }

  late final PlaybackService _playback;

  @override
  void initState() {
    super.initState();
    _playback = context.read<PlaybackService>();
    // Remote buttons' player actions (info, picture, last channel...).
    RemoteButtons.instance.registerPlayer(this);
    // The remote's number keys on a live channel (when the setting is on).
    ChannelNumberKeys.instance.register(this);
    // Vesper AI's media_hub tool switches streams through the same sources.
    _playback.hubSources = widget.sources;
    _playback.play(widget.channel);
    // Full screen on the channel in the PiP window (OK on it in the guide,
    // on the preview, the PiP tab's Full screen): the window closes and its
    // picture comes back here (owner, 2026-12-13: "within vesper I can't
    // find how to remove the pip and go back to full screen").
    // After this frame: the PiP tab and the preview's placeholder listen,
    // and a rebuild asked for mid-build is lost in a release build. This
    // page's picture is there by then to take it.
    if (TvPip.instance.floats(_playback.controller) &&
        TvPip.instance.floating.value?.id == widget.channel.id) {
      final floating = _playback.controller;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (TvPip.instance.floats(floating)) {
          unawaited(
              TvPip.instance.end('full screen in VesperTV', handBack: true));
        }
      });
    }
    // Read by LiveResumeHint — stops its hold-Right gesture from firing
    // again on top of an already-showing fullscreen view, and hides its
    // reminder text while this is showing. Deferred a frame: this is
    // called from `initState`, itself running mid-build for the frame
    // that's mounting this freshly-pushed route — `setFullscreenActive`'s
    // `notifyListeners()` reaching another, already-mounted widget's
    // `setState()` at that exact moment isn't a safe time to do it.
    // Confirmed on real hardware as the cause of the reminder text
    // sometimes not hiding when it should: a release build has no
    // assertion for this (unlike debug), so the resulting rebuild just
    // silently got lost instead of throwing.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Gliding out of the preview: after the glide, so the guide behind
      // it doesn't rebuild mid-glide.
      final route = mounted ? ModalRoute.of(context) : null;
      if (route is PlayerGlideRoute) await route.glided.future;
      if (mounted) _playback.setFullscreenActive(true);
    });
    _topScope.addListener(_onBarFocusChange);
    _bottomScope.addListener(_onBarFocusChange);
    _skip.addListener(_onSkipChanged);
    WatchGameOffer.current.addListener(_onWatchOfferChanged);
    Tuliprox.instance.fallbackNotice.addListener(_onTuliproxFallback);
    Tuliprox.instance.eventNotice.addListener(_onTuliproxEvent);
    PlayingGame.changes.addListener(_onPlayingGameChanged);
    _playback.addListener(_onGameChannel);
    _onGameChannel();
    _armWatchTimer();
    _switchButtonFocus.addListener(_onBarFocusChange);
    _scheduleChipFocus.addListener(_onBarFocusChange);
    _resetHideTimer();
    // Fill remembered from last time: hide the system bars again (no
    // orientation lock — that only comes with pressing ⛶).
    if (context.read<AppPreferences>().videoFill &&
        !context.read<AppPreferences>().isTelevision) {
      _immersive = true;
      _barsHidden = true;
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  void _onBarFocusChange() {
    if (mounted) setState(() {});
  }

  void _resetHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 6), () {
      if (mounted) {
        final remoteUi = !_touch && (_bottomVisible || _optionsVisible);
        final hadFocus = _bottomScope.hasFocus ||
            _optionsScope.hasFocus ||
            _scheduleChipFocus.hasFocus;
        setState(() {
          _topVisible = false;
          _bottomVisible = false;
          _optionsVisible = false;
          _moreVisible = false;
          if (remoteUi) _zapInfoVisible = false;
        });
        if (hadFocus) _rootFocus.requestFocus();
        // An auto-hidden pill goes with the bar.
        _onSkipChanged();
      }
    });
  }

  /// Once inside a bar (e.g. focus on the new favorite-star button next to
  /// the seek bar), Up/Down always jumping straight to "reveal/focus the
  /// scope" — instead of first trying to move to the *next* thing in that
  /// bar (star → play/pause) — left nothing reachable past the star: the
  /// exact "trapped, can't do anything else" bug the seek bar itself used
  /// to have. Try the normal move first, same fallback pattern used
  /// elsewhere this session; only fall back to the reveal/jump behavior
  /// once there's nowhere further to go.
  ///
  /// [FocusNode.focusInDirection]'s geometric search isn't bounded to "the
  /// bar you started in" the way that comment assumes, though — confirmed
  /// directly, once the switch-to-linked-channel button existed as a third
  /// focusable thing sitting between the two bars, as it jumping straight
  /// from the bottom bar to the (differently-shaped, full-width) top bar
  /// and skipping the button entirely. [_tryIntraBarMove] below keeps the
  /// legitimate star→play/pause case working while rejecting exactly that:
  /// a move is only accepted if it lands back inside the same bar it
  /// started in, so escaping to somewhere else on screen is never mistaken
  /// for "nothing further to move to in this bar".
  bool _tryIntraBarMove(FocusScopeNode scope, TraversalDirection direction) {
    final previous = FocusManager.instance.primaryFocus;
    final moved = previous?.focusInDirection(direction) ?? false;
    if (moved && scope.hasFocus) return true;
    if (moved) previous?.requestFocus();
    return false;
  }

  /// Remote Up (see the class doc's flow). Always handles the key.
  void _remoteUp() {
    if (_sourceDrawerOpen) return;
    _resetHideTimer();
    if (_optionsScope.hasFocus) {
      _closeOptions();
      return;
    }
    if (_scheduleChipFocus.hasFocus ||
        _skipFocus.hasFocus ||
        _watchFocus.hasFocus ||
        _switchButtonFocus.hasFocus) {
      return;
    }
    if (_bottomScope.hasFocus) {
      if (_tryIntraBarMove(_bottomScope, TraversalDirection.up)) return;
      if (_skipShowing) {
        _skipFocus.requestFocus();
      } else if (_watchOffer != null) {
        _watchFocus.requestFocus();
      } else if (_hasSwitchButton) {
        _switchButtonFocus.requestFocus();
      } else if (_zapInfoVisible && !_infoBar) {
        _focusScheduleChip();
      }
      return;
    }
    if (_bottomVisible || _optionsVisible) {
      _focusBottomBar();
    } else if (_zappable) {
      _runArrow(PlayerArrow.up);
    } else {
      _openBar();
    }
  }

  /// Remote Down (see the class doc's flow). Always handles the key.
  void _remoteDown() {
    if (_sourceDrawerOpen) return;
    _resetHideTimer();
    if (_optionsScope.hasFocus || _skipFocus.hasFocus || _watchFocus.hasFocus) {
      return;
    }
    if (_switchButtonFocus.hasFocus) {
      _focusBottomBar();
      return;
    }
    if (_bottomScope.hasFocus) {
      if (!_tryIntraBarMove(_bottomScope, TraversalDirection.down)) {
        _openOptions();
      }
      return;
    }
    if (_bottomVisible || _optionsVisible) {
      _focusBottomBar();
    } else if (_zappable) {
      _runArrow(PlayerArrow.down);
    } else {
      _openBar();
    }
  }

  void _handleUp() {
    if (!_touch) {
      _remoteUp();
      return;
    }
    // Info card up: Up reaches its "Channel schedule" chip first.
    if (_zapInfoVisible &&
        !_focusInBar &&
        !_switchButtonFocus.hasFocus &&
        !_scheduleOpen) {
      _focusScheduleChip();
      return;
    }
    _resetHideTimer();
    if (_switchButtonFocus.hasFocus) {
      if (!_topVisible) {
        setState(() => _topVisible = true);
        return;
      }
      _topScope.requestFocus();
      return;
    }
    if (_bottomScope.hasFocus) {
      if (_tryIntraBarMove(_bottomScope, TraversalDirection.up)) return;
      if (_skipShowing) {
        _skipFocus.requestFocus();
        return;
      }
      if (_watchOffer != null) {
        _watchFocus.requestFocus();
        return;
      }
      if (_hasSwitchButton) {
        _switchButtonFocus.requestFocus();
        return;
      }
      if (!_topVisible) {
        setState(() => _topVisible = true);
        return;
      }
      _topScope.requestFocus();
      return;
    }
    if (_topScope.hasFocus) {
      _tryIntraBarMove(_topScope, TraversalDirection.up);
      return;
    }
    if (!_topVisible) {
      setState(() => _topVisible = true);
      return;
    }
    _topScope.requestFocus();
  }

  /// Shows the bottom bar with Play/Pause focused in one press. Showing it
  /// alone, then focusing the bar's scope (no child), left nothing
  /// highlighted: it took a second Down plus Left/Right to see where the
  /// remote was (owner, 2026-10-18).
  void _focusBottomBar() {
    if (_bottomVisible && _playFocus.context != null) {
      _playFocus.requestFocus();
      return;
    }
    if (!_bottomVisible) setState(() => _bottomVisible = true);
    // Next frame: the bar is ExcludeFocus'd until it's visible.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_playFocus.context != null) {
        _playFocus.requestFocus();
      } else {
        _bottomScope.requestFocus();
      }
    });
  }

  void _handleDown() {
    if (!_touch) {
      _remoteDown();
      return;
    }
    _resetHideTimer();
    if (_switchButtonFocus.hasFocus) {
      _focusBottomBar();
      return;
    }
    if (_topScope.hasFocus) {
      if (_tryIntraBarMove(_topScope, TraversalDirection.down)) return;
      if (_hasSwitchButton) {
        _switchButtonFocus.requestFocus();
        return;
      }
      _focusBottomBar();
      return;
    }
    if (_bottomScope.hasFocus) {
      // All the buttons are on one line now (no second row to reveal).
      _tryIntraBarMove(_bottomScope, TraversalDirection.down);
      return;
    }
    _focusBottomBar();
  }

  /// The options row's PiP tile (TV boxes): the picture goes to a small
  /// window over other apps (TvPip) and full screen closes to where the
  /// viewer came from; Home then leaves it playing over another app.
  Future<void> _openPip(Channel channel) async {
    final pip = TvPip.instance;
    debugPrint('TvPip: style ${pip.describeStyle()}');
    if (pip.styleNow == TvPipStyle.system) {
      await _openSystemPip();
      return;
    }
    // Which corner, size and sound (owner, 2026-12-13: "I wasn't asked which
    // corner"); the last ones focused, so OK twice starts it.
    final choice = await showTvPipPanel(context,
        corner: pip.corner, size: pip.size, sound: pip.soundOn);
    if (choice == null || !mounted) return;
    await pip.remember(choice.corner, choice.size, choice.sound);
    final answer = await pip.start(channel);
    if (!mounted) return;
    if (answer == 'permission') {
      await askTvPipPermission(context);
      return;
    }
    if (answer != 'ok') {
      TopNotice.show(tr("PiP couldn't start on this box."),
          duration: const Duration(seconds: 6));
      return;
    }
    _hideAll();
    // Back to the guide / page it came from; the player keeps playing in
    // the window (dispose leaves a floating movie playing).
    Navigator.of(context).pop();
    TopNotice.show(
        tr('Press Home to leave VesperTV. OK on the channel brings it back to full screen.'),
        duration: const Duration(seconds: 7));
  }

  /// Android's own picture in picture (TvSystemPip): the whole app goes
  /// small with only the picture showing; back to full size is this screen
  /// as it was, closing the window stops the stream and this screen.
  Future<void> _openSystemPip() async {
    final c = _playback.controller;
    final aspect = c != null && c.value.isInitialized && c.value.aspectRatio > 0
        ? c.value.aspectRatio
        : 16 / 9;
    _hideAll();
    final answer = await TvSystemPip.instance.enter(aspect, onClosed: () async {
      // Closed = done watching: the provider's connection goes too.
      await _playback.stop();
      if (mounted) Navigator.of(context).pop();
    });
    if (answer != 'ok') {
      debugPrint("TvSystemPip: not started ($answer)");
      if (mounted) {
        TopNotice.show(tr("PiP couldn't start on this box."),
            duration: const Duration(seconds: 6));
      }
    }
  }

  /// `PlaybackService`'s own controller is deliberately kept alive in the
  /// background for the normal "back out of fullscreen" case (the mobile
  /// "island"/resume hint) — but here, the same channel is about to start
  /// playing again from scratch as Multiview's own first cell, an entirely
  /// separate decode session. Leaving the old one running underneath
  /// doesn't serve that "resume where I left off" purpose at all in this
  /// case, it just duplicates the stream — reported directly as its audio
  /// bleeding through on top of whichever Multiview cell has focus, and on
  /// hardware already close to its concurrent-decoder ceiling, an extra
  /// background session is a real stability cost too. Same fix already
  /// established for `TvHomeScreen`'s own "Multiview" sidebar entry —
  /// this just applies it to this second entry point, which missed it.
  ///
  /// Since 2026-11-05 (owner: TiviMate shrinks the playing picture into its
  /// Multiview, ours reloaded the channel) the playing player itself becomes
  /// screen 1 when it can ([PlaybackService.releaseLive]): on the native
  /// video surface it moves onto a tile surface, as a texture it is simply
  /// shown in the grid. Back returns the screen with the sound to full
  /// screen: this same player again without a reconnect, or that screen's
  /// channel played anew. The platform-view player (native surface off, not
  /// Compatibility video) can't be moved: stopped and reopened as before.
  /// Live channels, and recordings (Discord, 2026-11-14: last night's game
  /// beside a live fight); a recording carries on from where it was.
  static bool _multiviewable(Channel c) =>
      c.isLive || Channel.isRecordingId(c.rawId);

  Future<void> _openMultiview(Channel channel) async {
    final c = _playback.controller;
    final resumeAt = !channel.isLive && c != null && c.value.isInitialized
        ? c.value.position
        : null;
    // The picture moves to its full-screen tile first (while this screen
    // still shows it), then the controller is handed over: no black gap.
    final candidate =
        _playback.usesNativeSurface || PlaybackService.textureVideo
            ? _playback.liveHandover
            : null;
    final movable = candidate != null &&
        await PlaybackService.canHandOverToMultiview(candidate) &&
        (!PlaybackService.drawsNativeSurface(candidate) ||
            await NativeMultiviewTiles.adopt(
                SubtitleTracks.playerIdOf(candidate)));
    var handover = movable ? _playback.releaseLive() : null;
    if (handover != null && handover.controller != candidate) {
      // Zapped meanwhile: that player isn't on the tile.
      await handover.controller.dispose();
      handover = null;
    }
    if (handover == null) await _playback.stop();
    if (!mounted) {
      unawaited(handover?.controller.dispose());
      return;
    }
    Widget page(BuildContext _) => MultiviewScreen(
        initialChannel: handover == null ? channel : null,
        initialPosition: resumeAt,
        handover: handover);
    // On a tile, Multiview's own glide is the transition: it opens on the
    // same full-screen picture and closes on it, so the route switches
    // instantly both ways (a page slide would move the picture twice).
    final glides = handover != null &&
        PlaybackService.drawsNativeSurface(handover.controller);
    final back = await Navigator.of(context).push<MultiviewReturn>(glides
        ? PageRouteBuilder<MultiviewReturn>(
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
            pageBuilder: (context, _, __) => page(context))
        : MaterialPageRoute<MultiviewReturn>(builder: page));
    if (back == null) return;
    final kept = back.controller;
    if (!mounted) {
      unawaited(kept?.dispose());
      return;
    }
    if (kept != null) {
      await _playback.adoptLive(back.channel, kept);
    } else {
      unawaited(_playback.play(back.channel));
    }
  }

  void _revealBottomOnTap() {
    // Touch: a tap on the video beside the open side panel closes it.
    if (_panelOpen) {
      _closePanel();
      return;
    }
    if (_scheduleOpen) {
      _closeSchedule();
      return;
    }
    if ((_playback.currentChannel ?? widget.channel).mediaFileInfo != null) {
      _fileInfoRequests.value++;
    }
    // Phone/tablet: a tap shows both bars (the top one holds the
    // fullscreen button, which turns the phone landscape without the
    // system rotation lock), and a second tap hides them again.
    if (_touch) {
      final show = !(_topVisible && _bottomVisible);
      if (show) {
        _resetHideTimer();
        // The pill's More > Game stats: a game may have started since.
        _checkGame();
      } else {
        _hideTimer?.cancel();
      }
      setState(() {
        _topVisible = show;
        _bottomVisible = show;
        if (!show) _moreVisible = false;
      });
      return;
    }
    _resetHideTimer();
    setState(() => _bottomVisible = true);
  }

  /// A remote's dedicated hardware Play/Pause button (or separate Play/
  /// Pause keys, on remotes that split them) should just work regardless
  /// of where D-pad focus currently is — requiring the user to navigate to
  /// the on-screen button first defeats the entire point of a physical
  /// media key existing. Bound alongside Up/Down below rather than gated
  /// by `!_focusInBar` the way Left/Right are: this should fire no matter
  /// which bar (if any) currently has focus, not just when none does. A
  /// remote with no such key simply never sends this event — the on-screen
  /// button (and D-pad navigation to it) keeps working exactly as before.
  void _handlePlayPause() {
    if (_playback.controller == null) return;
    _resetHideTimer();
    // Through the service: pausing a live channel with catch-up is a
    // timeshift (Play resumes from the pause).
    _playback.togglePlayPause();
  }

  /// The remote's Fast-forward / Rewind skip like the bar's +10 / -10
  /// (owner, 2026-10-28): on a movie, episode or catch-up each press (or
  /// key repeat while held) moves a target that grows 10 s → 30 s → 1 → 2
  /// → 5 min, one seek lands 700 ms after the last press ([_ScrubBar]'s
  /// rule: each seek re-buffers). Fast-forward to a catch-up's end = live.
  /// On a live channel with catch-up, Rewind goes back in minutes (a
  /// timeshift through catch-up); Fast-forward does nothing there.
  void _handleFastForward() => _skipKey(1);

  void _handleRewind() => _skipKey(-1);

  /// Seekable target ([_skipLive] false) or minutes back from now (true).
  Duration? _skipTarget;
  bool _skipLive = false;
  int _skipSteps = 0;

  /// Movies: a tap is 10 s, a held key grows the step (see [ScrubSteps]).
  final _scrubSteps = ScrubSteps();
  Timer? _skipCommit;

  /// Live rewind: past catch-up's 90 s live edge from the first press.
  static int _liveStepMinutes(int steps) => steps == 0
      ? 2
      : steps < 4
          ? 1
          : steps < 8
              ? 5
              : 15;

  void _skipKey(int sign) {
    if (_panelOpen || _scheduleOpen) return;
    final controller = _playback.controller;
    if (controller == null) return;
    final channel = _playback.currentChannel ?? widget.channel;
    final duration = controller.value.duration;
    final seekable = !channel.isLive && duration > Duration.zero;
    if (seekable) {
      if (_skipLive) _skipTarget = null;
      _skipLive = false;
      // The shortcut can't tell a held key's repeat from a new press:
      // ScrubSteps guesses from the time between them.
      final step = _scrubSteps.next();
      if (step == null) return;
      final from = _skipTarget ?? controller.value.position;
      final next = from + step * sign;
      _skipTarget = next < Duration.zero
          ? Duration.zero
          : next > duration
              ? duration
              : next;
    } else if (_playback.catchup == null &&
        _playback.timeshift.value?.on == true) {
      // Live pause & rewind: steps inside the copy (a tap = the Skip
      // buttons setting, held = bigger), one jump 700 ms after the last
      // press; past the copy, catch-up on a catch-up channel.
      final step = _scrubSteps.next();
      if (step == null) return;
      _playback.timeshiftNudge(step * sign);
      _resetHideTimer();
      return;
    } else {
      final live = _playback.liveChannel ?? channel;
      if (sign > 0 || !live.isLive || !live.hasCatchup) return;
      if (!_skipLive) _skipTarget = null;
      _skipLive = true;
      final back = (_skipTarget ?? Duration.zero) +
          Duration(minutes: _liveStepMinutes(_skipSteps++));
      final most = Duration(days: live.catchupDays);
      _skipTarget = back > most ? most : back;
    }
    _resetHideTimer();
    setState(() {});
    _skipCommit?.cancel();
    _skipCommit = Timer(const Duration(milliseconds: 700), _commitSkip);
  }

  void _commitSkip() {
    _skipCommit?.cancel();
    final target = _skipTarget;
    final live = _skipLive;
    _skipTarget = null;
    _skipSteps = 0;
    _scrubSteps.reset();
    if (mounted) setState(() {});
    final controller = _playback.controller;
    if (target == null || controller == null) return;
    if (live) {
      final channel = _playback.liveChannel ?? widget.channel;
      _playback.playCatchup(channel, DateTime.now().subtract(target),
          toProgrammeEnd: false);
      return;
    }
    // Fast-forward to the end of a catch-up: that's now, so live.
    if (_playback.catchup != null &&
        controller.value.duration - target < const Duration(seconds: 5)) {
      _playback.backToLive();
      return;
    }
    // Catch-up past what's loaded = a new request from there (GitHub #31).
    unawaited(_playback.seekPlayer(controller, target));
  }

  /// A phone's swipes over the picture (owner, 2026-12-18): up / down = the
  /// next / previous channel (as CH- / CH+), left / right = the phone's
  /// media volume, a swipe right from the left fifth = the side panel on a
  /// live channel (it was a swipe right anywhere), left = close it. TV
  /// boxes: none (the remote).
  Widget _withSwipes(Channel channel, Widget child) {
    if (!_touch) return child;
    return PlayerSwipes(
      onZap: _zapChannel,
      volume: MediaVolume.instance,
      onPanelSwipe:
          channel.isLive && !_scheduleOpen && !_panelOpen ? _openPanel : null,
      onPanelClose: _closePanel,
      panelOpen: _panelOpen,
      child: child,
    );
  }

  /// A remote's CH+/CH- (or Page Up/Down) keys: CH- = next channel (the
  /// one below in the list), CH+ = previous (above) — matches the guide,
  /// owner's call. Steps through the list the channel was picked from
  /// ([PlaybackService.zapList], e.g. Favourites), else the channel's own
  /// group; wraps at either end. Live only; a remote without these keys
  /// (Fire Stick) never sends them. Reveals the top bar so the new
  /// channel's name + now/next show.
  void _zapChannel(int step) {
    if (_panelOpen || _scheduleOpen || _sourceDrawerOpen) return;
    // From catch-up, zapping steps from its live channel (and leaves it).
    final current = _playback.liveChannel ?? widget.channel;
    if (!current.isLive) return;
    // A playlist can list the same channel twice (same id, e.g. a tvg-id
    // used as the id): find the exact entry playing, and step past any
    // copy with the same id — play() no-ops on it, which used to leave
    // CH+/- stuck on a duplicate (owner, Favourites).
    int indexIn(List<Channel> l) {
      final exact = l.indexWhere((c) => identical(c, current));
      return exact >= 0 ? exact : l.indexWhere((c) => c.id == current.id);
    }

    var list = _playback.zapList ?? const <Channel>[];
    var i = indexIn(list);
    if (i < 0) {
      list = context.read<PlaylistManager>().visibleChannels(
          playlistId: current.playlistId,
          groupTitle: current.group,
          category: 'tv');
      i = indexIn(list);
    }
    if (i < 0) return;
    Channel? next;
    for (var n = 1; n < list.length; n++) {
      final c = list[(i + step * n) % list.length];
      if (c.id != current.id) {
        next = c;
        break;
      }
    }
    final target = next;
    if (target == null) return;
    _zapTo(target);
  }

  /// When the last non-zap arrow action ran: a held arrow repeats, and
  /// the side drawer / last channel / bar must run once per press.
  DateTime? _arrowAt;

  /// An arrow on a live channel with nothing on screen: what Settings >
  /// Backup & devices > Remote buttons > Player arrows says (default Left
  /// = side drawer, Right = last channel, Up / Down = zap).
  void _runArrow(PlayerArrow arrow) {
    // The Sources drawer (or its search) is opening or open: keys pressed
    // meanwhile reached the player and changed the channel (owner, +816).
    if (_sourceDrawerOpen) return;
    final buttons = RemoteButtons.instance;
    if (buttons.arrowHold(arrow) != PlayerArrow.defaultHold) {
      // A hold is set: press or hold is known at the release (or after
      // _arrowHoldTime); the arrow's repeats meanwhile change nothing.
      if (_heldArrow != arrow) _startArrowHold(arrow);
      return;
    }
    final action = buttons.arrowAction(arrow);
    // Runs on the key-down: a press held a little longer must not repeat
    // into what it opened (Back to the guide stepped into catch-up). A
    // zap keeps its repeats: a held Up / Down zaps on.
    if (action != 'channel_up' && action != 'channel_down') {
      HeldKeySwallow.restOfPress(_arrowKey(arrow));
    }
    _runArrowAction(action);
  }

  /// Remote buttons > Hold Left / Right / Up / Down in the player (owner,
  /// 2026-11-21: Left = guide, hold Left = side drawer). The arrow being
  /// held, its timer, and whether its hold action already ran.
  static const _arrowHoldTime = Duration(milliseconds: 550);
  PlayerArrow? _heldArrow;
  Timer? _arrowHoldTimer;
  bool _arrowHoldRan = false;

  void _startArrowHold(PlayerArrow arrow) {
    _endArrowHold();
    _heldArrow = arrow;
    _arrowHoldRan = false;
    // Observes the release only (never handles it): the shortcuts that
    // call _runArrow see key downs.
    HardwareKeyboard.instance.addHandler(_onArrowHoldKey);
    _arrowHoldTimer = Timer(_arrowHoldTime, () {
      if (!mounted || _heldArrow != arrow) return;
      _arrowHoldRan = true;
      // The arrow is still down: its repeats and release must not reach
      // what the hold opens (the guide stepped hours back into catch-up).
      HeldKeySwallow.restOfPress(_arrowKey(arrow));
      _runArrowAction(RemoteButtons.instance.arrowHold(arrow));
    });
  }

  static LogicalKeyboardKey _arrowKey(PlayerArrow arrow) => switch (arrow) {
        PlayerArrow.left => LogicalKeyboardKey.arrowLeft,
        PlayerArrow.right => LogicalKeyboardKey.arrowRight,
        PlayerArrow.up => LogicalKeyboardKey.arrowUp,
        PlayerArrow.down => LogicalKeyboardKey.arrowDown,
      };

  bool _onArrowHoldKey(KeyEvent event) {
    final arrow = _heldArrow;
    if (arrow == null || event is! KeyUpEvent) return false;
    if (event.logicalKey != _arrowKey(arrow)) return false;
    final held = _arrowHoldRan;
    _endArrowHold();
    if (!held && mounted) {
      _runArrowAction(RemoteButtons.instance.arrowAction(arrow));
    }
    return false;
  }

  void _endArrowHold() {
    _arrowHoldTimer?.cancel();
    _arrowHoldTimer = null;
    if (_heldArrow != null) {
      HardwareKeyboard.instance.removeHandler(_onArrowHoldKey);
    }
    _heldArrow = null;
  }

  void _runArrowAction(String action) {
    if (_sourceDrawerOpen) return;
    if (action == 'channel_up') {
      _zapChannel(-1);
      return;
    }
    if (action == 'channel_down') {
      _zapChannel(1);
      return;
    }
    final now = DateTime.now();
    final last = _arrowAt;
    _arrowAt = now;
    if (last != null &&
        now.difference(last) < const Duration(milliseconds: 400)) {
      return;
    }
    if (PlayerArrow.optionTileOf(action) case final tile?) {
      // The options row's own tile, as if OK was pressed on it (the row
      // stays hidden; its sheet / drawer opens over the video).
      PlayerOptionsOrder.activate(tile);
      return;
    }
    switch (action) {
      case 'panel':
        _openPanel();
      case 'favourites':
        // The side drawer on its Favourites tab (Thefibertek, Discord
        // 2026-12-05: browse the favourites and what's on, no guide).
        _openPanel(favourites: true);
      case 'last':
        _lastChannel();
      case 'bar':
        _openBar();
      case 'back':
        // The Back button's own path: the PopScope decides (nothing is on
        // screen here, so the player closes to the guide).
        unawaited(Navigator.of(context).maybePop());
    }
  }

  // RemotePlayerTarget (Remote buttons).
  @override
  void lastChannel() => _lastChannel();
  @override
  void zap(int step) => _zapChannel(step);
  @override
  void skip(int step) => _skipKey(step);
  @override
  void showInfo() => _toggleInfoCard();
  @override
  void showOptions() => _openOptions();
  @override
  void cycleFit() => unawaited(_cycleFit());
  @override
  void openMultiview() {
    final channel = _playback.currentChannel ?? widget.channel;
    if (_multiviewable(channel) &&
        !context.read<AppPreferences>().hideMultiview) {
      unawaited(_openMultiview(channel));
    }
  }

  /// Options row "External player" (owner, 2026-12-03): this stream in the
  /// viewer's other player app (movies / episodes / catch-up where they are
  /// now). VesperTV's playback stops and this page closes first, so the
  /// viewer comes back from that app to where the player was opened; when
  /// the app can't open it (its notice says so), the player opens again.
  Future<void> _openExternalPlayer() async {
    final channel = _playback.currentChannel ?? widget.channel;
    if (!ExternalPlayer.instance.canOpen(channel)) return;
    ExternalPlayer.instance.choose(ask: false);
    final c = _playback.controller;
    final at = !channel.isLive && c != null && c.value.isInitialized
        ? c.value.position
        : null;
    final nav = Navigator.of(context);
    final sources = widget.sources;
    _hideAll();
    // Stopped here, not by the page's dispose (its own stop of a movie is
    // deferred a frame and would run beside the hand-off's).
    await _playback.stop();
    if (!mounted) return;
    close();
    if (await ExternalPlayer.instance.handOff(channel, force: true, from: at)) {
      return;
    }
    if (!nav.mounted) return;
    unawaited(nav.push(PlayerPageRoute(
        builder: (_) => PlayerScreen(channel: channel, sources: sources))));
  }

  @override
  void close() {
    final route = ModalRoute.of(context);
    if (!mounted || route == null || !route.isActive) return;
    // pop, not maybePop: the PopScope would only hide the bars.
    final nav = Navigator.of(context);
    nav.popUntil((r) => r == route);
    nav.pop();
  }

  // ChannelNumberTarget (Settings > Your provider's channel numbers).
  @override
  bool get takesNumbers {
    if (!mounted ||
        !context.read<AppPreferences>().providerChannelNumbers ||
        ModalRoute.of(context)?.isCurrent != true ||
        _panelOpen ||
        _scheduleOpen ||
        _sourceDrawerOpen) {
      return false;
    }
    return (_playback.liveChannel ?? widget.channel).isLive;
  }

  /// The list CH+ / CH- step through ([_zapChannel]).
  @override
  List<Channel> get numberedList {
    final current = _playback.liveChannel ?? widget.channel;
    final list = _playback.zapList;
    if (list != null && list.any((c) => c.id == current.id)) return list;
    return context.read<PlaylistManager>().visibleChannels(
        playlistId: current.playlistId,
        groupTitle: current.group,
        category: 'tv');
  }

  @override
  List<Channel> allNumbered() =>
      context.read<PlaylistManager>().visibleChannels(category: 'tv');

  @override
  String? get numberPlaylistId =>
      (_playback.liveChannel ?? widget.channel).playlistId;

  @override
  void playNumbered(Channel channel) {
    // Already on it (live): nothing to open again. From catch-up it goes
    // back to live.
    if (_playback.catchup == null &&
        _playback.currentChannel?.id == channel.id) {
      return;
    }
    _zapTo(channel);
  }

  /// Right on a live channel: back to the channel watched before this one
  /// (the side panel's Last channels list), so Right again flips back.
  void _lastChannel() {
    if (_panelOpen || _scheduleOpen || _sourceDrawerOpen) return;
    final current = _playback.liveChannel ?? widget.channel;
    if (!current.isLive) return;
    final target = _playback.recentlyPlayed
        .where((c) => c.isLive && c.id != current.id)
        .firstOrNull;
    if (target != null) _zapTo(target);
  }

  void _zapTo(Channel target) {
    // Info overlay stays up while the new stream connects, then for 3 s
    // once it's started (owner's call) — counted from the start, not the
    // key press, so a slow stream doesn't eat the whole window.
    _zapInfoTimer?.cancel();
    setState(() => _zapInfoVisible = true);
    _playback.play(target).whenComplete(() {
      if (!mounted || _playback.currentChannel?.id != target.id) return;
      _zapInfoTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _zapInfoVisible = false);
      });
    });
  }

  /// OK with no bar focused on a live channel: the CH+/CH- info card for
  /// 4 s (owner, 2026-10-18); OK again hides it. With Data pool on, its
  /// card too — and on movies/episodes (provider or Media Hub) the Data
  /// pool card alone (owner, 2026-10-21: a user missed VOD stream specs).
  /// Options row > Stream info (shown while Settings > Playback > Data pool
  /// is on, the default): the Data pool card for 10 s.
  void _showDataPool() {
    _hideAll();
    _dataPoolTimer?.cancel();
    setState(() => _dataPoolVisible = true);
    _dataPoolTimer = Timer(const Duration(seconds: 10), () {
      if (mounted) setState(() => _dataPoolVisible = false);
    });
  }

  /// Touch: the bar's Stream info button (phones had no OK and no options
  /// row, so no way to the card). Opens it like the options row's tile
  /// (the bars step aside for 10 s); pressed again while it shows, hides it.
  void _toggleTouchDataPool() {
    if (_dataPoolVisible) {
      _dataPoolTimer?.cancel();
      setState(() => _dataPoolVisible = false);
      return;
    }
    _showDataPool();
  }

  void _toggleInfoCard() {
    if (_panelOpen || _scheduleOpen) return;
    final current = _playback.currentChannel ?? widget.channel;
    if (current.mediaFileInfo != null) _fileInfoRequests.value++;
    // Catch-up gets the same card, for the programme at the playhead.
    final live = current.isLive || _playback.catchup != null;
    final dataPool = context.read<AppPreferences>().dataPool;
    if (!live && !dataPool) return;
    _zapInfoTimer?.cancel();
    _dataPoolTimer?.cancel();
    if (_zapInfoVisible || _dataPoolVisible) {
      setState(() {
        _zapInfoVisible = false;
        _dataPoolVisible = false;
      });
      return;
    }
    setState(() {
      _zapInfoVisible = live;
      _dataPoolVisible = dataPool;
    });
    if (live) {
      _zapInfoTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _zapInfoVisible = false);
      });
    }
    if (dataPool) {
      _dataPoolTimer = Timer(const Duration(seconds: 10), () {
        if (mounted) setState(() => _dataPoolVisible = false);
      });
    }
  }

  /// The picture button: the next way to size the picture (Fit,
  /// Stretched, Crop, Fit height, Fit width, Slight zoom, Cinema zoom;
  /// remembered), named at the top for a moment (owner, 2026-11-11, like
  /// Nuvio). Leaving Fit hides the system bars (a phone also turns
  /// sideways); back to Fit brings them back. Owner: on his phone the old
  /// ⛶ looked like it did nothing — it only toggled the system bars.
  Future<void> _cycleFit() async {
    final prefs = context.read<AppPreferences>();
    final wasFill = prefs.videoFill;
    final fit = prefs.videoFit.next;
    prefs.setVideoFit(fit);
    _resetHideTimer();
    _fitPillTimer?.cancel();
    setState(() {
      _fitPill = fit;
      _fitPillVisible = true;
    });
    _fitPillTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _fitPillVisible = false);
    });
    final next = prefs.videoFill;
    if (next == wasFill) return;
    setState(() => _immersive = next);
    _barsHidden = next;
    _barsFor = null;
    if (next) {
      if (!_isTvLayout) {
        await SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
      }
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      await _restoreChrome();
    }
  }

  /// Phone: flips between landscape and portrait without the system's
  /// rotation lock (top bar's rotate button).
  Future<void> _toggleRotation() async {
    final toLandscape =
        MediaQuery.of(context).orientation == Orientation.portrait;
    _rotated = true;
    _resetHideTimer();
    await SystemChrome.setPreferredOrientations(toLandscape
        ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
        : [DeviceOrientation.portraitUp]);
  }

  Future<void> _restoreChrome() async {
    if (!_isTvLayout) {
      // Release the lock instead of forcing portraitUp specifically — a
      // phone/tablet held sideways (or a tablet used in landscape as its
      // normal orientation) shouldn't get snapped to portrait just because
      // it watched a video fullscreen; letting go of the restriction lets
      // the sensor/app defaults decide instead.
      await SystemChrome.setPreferredOrientations([]);
    }
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  @override
  void dispose() {
    RemoteButtons.instance.unregisterPlayer(this);
    ChannelNumberKeys.instance.unregister(this);
    _fitPillTimer?.cancel();
    _sourceBackGuard.dispose();
    if (identical(_playback.hubSources, widget.sources)) {
      _playback.hubSources = null;
    }
    // Deferred a frame for the same reason `initState` defers the
    // opposite call — this runs mid-build for the frame that's tearing
    // down this route, not a safe time for another widget's `setState`
    // to land. `_playback` is a long-lived singleton, safe to touch
    // after this widget's own disposal.
    //
    //
    // Live TV deliberately keeps playing in the background (see
    // LiveResumeHint) — channel-surfing while keeping a live stream "on
    // standby" is a real pattern a live stream's own lack of a fixed
    // endpoint supports. A movie/episode has a clear stop, and backing
    // out was reported directly as leaving it audibly still playing with
    // no way back short of manually finding and reselecting it — no
    // resume prompt exists for VOD at all, unlike live. Stopping it here
    // instead, with the exact position saved (see
    // PlaybackService._teardown), means Continue Watching is the one,
    // deliberate way back in, instead of a confusing background audio
    // leak with no discoverable resume path. Bundled into the same
    // deferred callback as setFullscreenActive below — stop() also calls
    // notifyListeners(), the exact same "not safe mid-teardown" case that
    // callback already exists for.
    final ch = _playback.currentChannel;
    // Catch-up keeps playing behind the guide, like live.
    // In the PiP window (TvPip) a movie / episode carries on.
    final shouldStopVod = ch != null &&
        !ch.isLive &&
        _playback.catchup == null &&
        !TvPip.instance.floats(_playback.controller);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (shouldStopVod) unawaited(_playback.stop());
      _playback.setFullscreenActive(false);
    });
    _endArrowHold();
    _hideTimer?.cancel();
    _zapInfoTimer?.cancel();
    _dataPoolTimer?.cancel();
    _skipCommit?.cancel();
    _skip.removeListener(_onSkipChanged);
    _skip.dispose();
    _skipFocus.dispose();
    WatchGameOffer.current.removeListener(_onWatchOfferChanged);
    Tuliprox.instance.fallbackNotice.removeListener(_onTuliproxFallback);
    Tuliprox.instance.eventNotice.removeListener(_onTuliproxEvent);
    PlayingGame.changes.removeListener(_onPlayingGameChanged);
    _playback.removeListener(_onGameChannel);
    _gameLookup?.cancel();
    _watchTimer?.cancel();
    _watchFocus.dispose();
    _fileInfoRequests.dispose();
    _topScope.removeListener(_onBarFocusChange);
    _bottomScope.removeListener(_onBarFocusChange);
    _switchButtonFocus.removeListener(_onBarFocusChange);
    _scheduleChipFocus.removeListener(_onBarFocusChange);
    _scheduleChipFocus.dispose();
    _topScope.dispose();
    _bottomScope.dispose();
    _optionsScope.dispose();
    _playFocus.dispose();
    _switchButtonFocus.dispose();
    _rootFocus.dispose();
    // Defensive: never leave the whole app stuck in landscape/immersive
    // mode if this screen is popped while _immersive was still on.
    if (_immersive || _rotated || _barsHidden) _restoreChrome();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PhonePictureInPicture(
        controller: context.watch<PlaybackService>().controller,
        isTelevision: context.watch<AppPreferences>().isTelevision,
        // TV boxes: Android's own PiP (TvSystemPip) shows the picture only,
        // as a phone's does.
        builder: (context, inPip) => ValueListenableBuilder<bool>(
          valueListenable: TvSystemPip.instance.active,
          builder: (context, systemPip, _) =>
              _buildPlayer(context, inPip || systemPip),
        ),
      );

  Widget _buildPlayer(BuildContext context, bool inPip) {
    final playback = context.watch<PlaybackService>();
    final controller = playback.controller;
    final prefs = context.watch<AppPreferences>();
    final dataOverlay =
        !inPip && controller != null && prefs.dataOverlayVisible;
    if (WatchGameOffer.current.value != null ||
        (dataOverlay && !DataOverlayOptions.isTop(prefs.dataOverlayCorner))) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureBottomBar());
    }
    // Just to rebuild (and so the star reflects the current state) when
    // toggled from this screen — widget.channel is the same object
    // instance PlaylistManager.toggleFavorite mutates, not a copy.
    final playlist = context.watch<PlaylistManager>();
    // Auto-advancing into the next episode (see PlaybackService's up-next
    // queue) swaps `playback.currentChannel` without this screen being
    // popped/re-pushed — everything below reflects whatever's *actually*
    // playing, not just the episode this screen was originally opened for.
    final channel = playback.currentChannel ?? widget.channel;
    final storage = context.read<StorageService>();
    // Options row / More > Game stats ([_openGameStats]).
    final statsGame = _statsGame(channel);
    _skip.attach(controller, channel.id,
        enabled: storage.getSkipSegments(),
        episodeCandidate: !channel.isLive &&
            !channel.transientPlayback &&
            playback.catchup == null,
        tmdbKey: storage.getTmdbApiKey());
    // Catch-up: the guide line and the OK card follow the playhead.
    final session = playback.catchup;
    final catchupAt = session == null || controller == null
        ? null
        : session.playhead(controller.value.position);
    // See PlayerControls.linkedChannel's doc comment. Resolved fresh on
    // every build (not cached) — a link the user just set in Settings, or
    // a channel that's disappeared from a refreshed catalog, should show
    // up/go away here without needing to reopen this screen.
    final channelLink = playlist.channelLinkFor(channel);
    final linkedChannel =
        channelLink == null ? null : playlist.resolveChannelLink(channelLink);
    // Read by [_handleUp]/[_handleDown] — kept in sync with whatever
    // VideoPlayerPane below actually decides to show (playback.error != null
    // && a linkedChannel to offer), same caching pattern as [_isTvLayout].
    _hasSwitchButton = playback.error != null && linkedChannel != null;
    _touch = !prefs.isTelevision;
    _infoBar = !_touch && channel.isLive;
    // A zap shows the info bar too, display only (nothing in it focused).
    final infoBarShown =
        _infoBar && (_bottomVisible || (_zapInfoVisible && !_optionsVisible));
    final phoneTouch =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android && _touch;
    final touchLocked = phoneTouch && _touchLocked && !inPip;
    if (_touch && !inPip) _syncSystemBars(MediaQuery.orientationOf(context));
    _isTvLayout = prefs.layoutMode == 'tv' ||
        (prefs.layoutMode == 'auto' &&
            (prefs.isTelevision ||
                MediaQuery.of(context).size.width >=
                    AppConstants.tvLayoutWidthThreshold));

    final player = withTvThemeIfNeeded(
        context,
        (context) => PopScope(
            // Back with the side panel / schedule open just closes it;
            // on the schedule chip, it returns to the video.
            canPop: !_panelOpen &&
                !_scheduleOpen &&
                !_scheduleChipFocus.hasFocus &&
                !_sourceBackGuard.blocksBack &&
                (_touch || (!_bottomVisible && !_optionsVisible)),
            onPopInvokedWithResult: (didPop, _) {
              if (didPop || touchLocked || _sourceBackGuard.blocksBack) return;
              if (_scheduleOpen) {
                _closeSchedule();
              } else if (_scheduleChipFocus.hasFocus) {
                _leaveScheduleChip();
              } else if (_panelOpen) {
                _closePanel();
              } else if (_optionsVisible && PlayerOptionsOrder.isMoving) {
                // Back while a tile is being moved: done, the row stays.
                PlayerOptionsOrder.endMove();
              } else if (_optionsVisible) {
                _closeOptions();
              } else if (!_touch && _bottomVisible) {
                _hideAll();
              }
            },
            child: Scaffold(
              backgroundColor: Colors.black,
              body: CallbackShortcuts(
                bindings: <ShortcutActivator, VoidCallback>{
                  const SingleActivator(LogicalKeyboardKey.arrowUp): _handleUp,
                  const SingleActivator(LogicalKeyboardKey.arrowDown):
                      _handleDown,
                  // Some remotes send a single combined key, others send separate
                  // Play and Pause keys (e.g. a dedicated Pause button) — bound to
                  // the same toggle handler either way, since it already checks
                  // the actual current state rather than assuming.
                  const SingleActivator(LogicalKeyboardKey.mediaPlayPause):
                      _handlePlayPause,
                  const SingleActivator(LogicalKeyboardKey.mediaPlay):
                      _handlePlayPause,
                  const SingleActivator(LogicalKeyboardKey.mediaPause):
                      _handlePlayPause,
                  const SingleActivator(LogicalKeyboardKey.mediaFastForward):
                      _handleFastForward,
                  const SingleActivator(LogicalKeyboardKey.mediaRewind):
                      _handleRewind,
                  const SingleActivator(LogicalKeyboardKey.channelUp): () =>
                      _zapChannel(-1),
                  const SingleActivator(LogicalKeyboardKey.channelDown): () =>
                      _zapChannel(1),
                  const SingleActivator(LogicalKeyboardKey.pageUp): () =>
                      _zapChannel(-1),
                  const SingleActivator(LogicalKeyboardKey.pageDown): () =>
                      _zapChannel(1),
                  if (!_focusInBar) ...{
                    // Back is the only way out now; Left opens the side
                    // panel on a live channel (a no-op on movies/episodes).
                    const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
                      if (channel.isLive || playback.catchup != null) {
                        _runArrow(PlayerArrow.left);
                      }
                    },
                    // Right never had any established purpose here — it simply had
                    // no handler at all, so with no bar focused (nothing else on
                    // this screen to move to) it fell through to Flutter's
                    // *default* directional focus search across every focusable
                    // widget currently attached, including whatever's still
                    // mounted (just covered, never torn down) on the route
                    // underneath. If that was a big Movies/TV Shows catalog with
                    // hundreds of poster cards, that geometric search over a huge
                    // focus graph is expensive enough to hang weaker hardware —
                    // confirmed on real hardware as a genuine ANR ("Input
                    // dispatching timed out... Waited 5004ms for KeyEvent", CPU at
                    // 186%), not a clean exception: the video kept playing (it's
                    // driven independently of the Dart UI thread) while the UI
                    // froze solid until Android force-killed the app. Consume
                    // it even when no Media Hub sources exist;
                    // Media Hub playback uses it to open its source drawer.
                    // Live: Right = last channel (owner, 2026-10-29). No
                    // repeats: the Right held to resume this player (the
                    // "Hold > to resume" pill) recalled the last channel on
                    // arrival (owner, +545).
                    const SingleActivator(LogicalKeyboardKey.arrowRight,
                        includeRepeats: false): () {
                      if (channel.isLive || playback.catchup != null) {
                        _runArrow(PlayerArrow.right);
                      } else {
                        _openSources();
                      }
                    },
                    // No repeats: the OK held to open this player must not
                    // pop the card on arrival.
                    const SingleActivator(LogicalKeyboardKey.select,
                        includeRepeats: false): _onOk,
                    const SingleActivator(LogicalKeyboardKey.enter,
                        includeRepeats: false): _onOk,
                    const SingleActivator(LogicalKeyboardKey.numpadEnter,
                        includeRepeats: false): _onOk,
                  },
                },
                child: Focus(
                  focusNode: _rootFocus,
                  autofocus: true,
                  // Moving inside the bar or the options row (Left/Right)
                  // keeps them up; only 6 s without a key hides them.
                  onKeyEvent: (_, event) {
                    if (event is! KeyUpEvent &&
                        (_bottomVisible || _optionsVisible)) {
                      _resetHideTimer();
                    }
                    return KeyEventResult.ignored;
                  },
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _revealBottomOnTap,
                    // No outer SafeArea here (deliberately — it was tried and
                    // wasn't the fix; left off anyway since it's unneeded once the
                    // real bug below is fixed). The top/bottom bars keep their own
                    // narrow `SafeArea(bottom: false)` for their own content.
                    //
                    // Every entry in this Stack's children list must resolve to a
                    // `Positioned` widget, with no exceptions — see [_UpNextBubble]
                    // for why: Stack only sizes itself to fill the available space
                    // (`constraints.biggest`) when *every* child is `Positioned`;
                    // a single non-positioned child (even a zero-size
                    // `SizedBox.shrink()`) makes Stack size itself to fit that
                    // child instead, which was collapsing this entire Stack —
                    // video included — to 0x0 whenever `_UpNextBubble` had nothing
                    // to show (i.e. essentially always). That was the actual cause
                    // of the black fullscreen screen.
                    child: _withSwipes(
                        channel,
                        Stack(
                          children: [
                            Positioned.fill(
                              // See HomeScreen's identical fix for why this is
                              // keyed to the channel rather than const.
                              child: VideoPlayerPane(
                                key: ValueKey(channel.id),
                                showControls: false,
                                showEpgBar: false,
                                fit: prefs.videoFit,
                                fullScreen: !inPip,
                                switchButtonFocusNode: _switchButtonFocus,
                              ),
                            ),
                            if (!inPip)
                              Positioned(
                                top: 56,
                                left: 0,
                                right: 0,
                                child: IgnorePointer(
                                  child: AnimatedOpacity(
                                    key: const ValueKey('video-fit-pill'),
                                    opacity: _fitPillVisible ? 1 : 0,
                                    duration: const Duration(milliseconds: 180),
                                    child:
                                        Center(child: _FitPill(fit: _fitPill)),
                                  ),
                                ),
                              ),
                            // Settings > Advanced > Data pool overlay: under the
                            // bars and menus, lifted over them.
                            if (dataOverlay)
                              DataPoolOverlay.positioned(
                                corner: prefs.dataOverlayCorner,
                                top: _dataOverlayTop(prefs, infoBarShown),
                                bottom: _dataOverlayBottom(infoBarShown),
                                child: AndroidDataPoolOverlay(
                                  key: ValueKey('data-overlay-${channel.id}'),
                                  controller: controller,
                                  items: prefs.dataOverlayItems,
                                  transparency: prefs.dataOverlayTransparency,
                                  size: prefs.dataOverlaySize,
                                  onDemand: !channel.isLive &&
                                      !channel.transientPlayback,
                                  fileSizeBytes:
                                      channel.mediaFileInfo?.sizeBytes,
                                ),
                              ),
                            if (!inPip) ...[
                              // Top bar: back, current/next EPG line (live only), search,
                              // fullscreen toggle. Positioned has to be the outermost
                              // widget of this Stack entry — burying it under
                              // ExcludeFocus/AnimatedOpacity (as an earlier draft of
                              // this did) breaks Stack's "nearest RenderObjectWidget
                              // ancestor" resolution for Positioned's parent data.
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                // Hidden = not tappable either (an invisible back
                                // button used to still catch taps up there).
                                // Touch only: on TV its items moved to the
                                // options row (owner, 2026-11-05).
                                child: IgnorePointer(
                                  ignoring: !_topVisible || !_touch,
                                  child: ExcludeFocus(
                                    excluding: !_topVisible || !_touch,
                                    child: AnimatedOpacity(
                                      opacity: _topVisible && _touch ? 1 : 0,
                                      duration:
                                          const Duration(milliseconds: 200),
                                      child: FocusTraversalGroup(
                                        child: FocusScope(
                                          node: _topScope,
                                          // A fade, not a band (the iPhone
                                          // player's look, owner 2026-11-09).
                                          child: Container(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.black
                                                      .withValues(alpha: 0.7),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                            padding: const EdgeInsets.fromLTRB(
                                                4, 4, 4, 20),
                                            child: SafeArea(
                                              bottom: false,
                                              child: Row(
                                                children: [
                                                  _TopBarIconButton(
                                                    icon: Icons.arrow_back,
                                                    tooltip: tr('Back'),
                                                    onPressed: () =>
                                                        Navigator.of(context)
                                                            .pop(),
                                                  ),
                                                  // The title and the clock
                                                  // (moved up from the bar on
                                                  // touch), live: the programme
                                                  // on now under it.
                                                  Expanded(
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        PlayerBarTitle(
                                                          title: channel.name,
                                                          style: const TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: 16,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600),
                                                        ),
                                                        if (channel.isLive ||
                                                            catchupAt != null)
                                                          DefaultTextStyle
                                                              .merge(
                                                            style: const TextStyle(
                                                                color: Colors
                                                                    .white70),
                                                            // epgId (rawId, or a
                                                            // manual override),
                                                            // not the composite
                                                            // `id` — see
                                                            // PlaylistManager
                                                            // .knownChannelIdsFor.
                                                            child: EpgGuide(
                                                                channelId:
                                                                    channel
                                                                        .epgId,
                                                                compact: true,
                                                                at: catchupAt),
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                  // Media Hub: other files of
                                                  // this title (a remote uses
                                                  // Right; touch has no key).
                                                  // Live: the tab on the right
                                                  // edge (see below).
                                                  if (playback.episodeList !=
                                                      null)
                                                    _TopBarIconButton(
                                                      icon: Icons
                                                          .video_library_outlined,
                                                      tooltip: tr('Episodes'),
                                                      onPressed: _openEpisodes,
                                                    ),
                                                  if (widget.sources != null)
                                                    _TopBarIconButton(
                                                      icon: Icons.swap_horiz,
                                                      tooltip: tr('Sources'),
                                                      onPressed: _openSources,
                                                    )
                                                  // Live: the channel's other
                                                  // sources (a remote finds them
                                                  // in the Down options row;
                                                  // phones had no way in).
                                                  else if (channel.isLive &&
                                                      playback.catchup == null)
                                                    _TopBarIconButton(
                                                      icon: Icons.swap_horiz,
                                                      tooltip: tr('Sources'),
                                                      onPressed:
                                                          _openLiveSources,
                                                    ),
                                                  _TopBarIconButton(
                                                    icon: Icons.search,
                                                    tooltip: tr('Search'),
                                                    onPressed: () =>
                                                        Navigator.of(context)
                                                            .push(
                                                      MaterialPageRoute(
                                                        builder: (_) =>
                                                            SearchScreen(
                                                                initialScope:
                                                                    _searchScope),
                                                      ),
                                                    ),
                                                  ),
                                                  if (_touch)
                                                    _TopBarIconButton(
                                                      icon:
                                                          Icons.screen_rotation,
                                                      tooltip: tr('Rotate'),
                                                      onPressed:
                                                          _toggleRotation,
                                                    ),
                                                  if (phoneTouch)
                                                    _TopBarIconButton(
                                                      icon: Icons.lock_open,
                                                      tooltip: tr(
                                                          'Lock touch controls'),
                                                      onPressed: () =>
                                                          _setTouchLocked(true),
                                                    ),
                                                  _TopBarIconButton(
                                                    icon: prefs.videoFit.icon,
                                                    tooltip: tr(
                                                        prefs.videoFit.label),
                                                    onPressed: _cycleFit,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              // Touch: the top bar has its own clock.
                              if (prefs.playerClock)
                                PlayerClockPill(
                                    top: 6,
                                    // The info bar starts with its own clock.
                                    visible: !(_touch && _topVisible) &&
                                        !infoBarShown),
                              if (channel.mediaFileInfo case final info?)
                                MediaFileInfoOverlay(
                                  key: ValueKey('file-info-${channel.id}'),
                                  top: (_touch ? 72 : 16) +
                                      (prefs.playerClock && !_touch
                                          ? PlayerClockPill.height
                                          : 0),
                                  info: info,
                                  requests: _fileInfoRequests,
                                ),
                              // Touch: the top bar already names the title.
                              if (channel.mediaFileInfo != null && !_touch)
                                MediaTitleCue.forChannel(
                                  key: ValueKey('title-cue-${channel.id}'),
                                  seriesName: channel.seriesName,
                                  name: channel.name,
                                  requests: _fileInfoRequests,
                                ),
                              // The schedule control stays inside the compact info card.
                              Positioned(
                                top: MediaQuery.paddingOf(context).top + 48,
                                left: 0,
                                right: 0,
                                child: AnimatedOpacity(
                                  opacity: _zapInfoVisible && !_infoBar ? 1 : 0,
                                  duration: const Duration(milliseconds: 200),
                                  child: IgnorePointer(
                                    ignoring: !_zapInfoVisible || _infoBar,
                                    child: ExcludeFocus(
                                      excluding: !_zapInfoVisible || _infoBar,
                                      child: Center(
                                          child: LiveChannelInfoCard(
                                        channel: channel,
                                        at: catchupAt,
                                        touch: _touch,
                                        scheduleFocus: _scheduleChipFocus,
                                        onScheduleKey: _onScheduleChipKey,
                                        onSchedule: _openSchedule,
                                      )),
                                    ),
                                  ),
                                ),
                              ),

                              // One bottom layout keeps captions above the actual panel
                              // height, including on phones and with larger text. Only
                              // build the Data pool while visible (it polls the player).
                              // Over the info bar while it shows.
                              if (controller != null)
                                AnimatedPositioned(
                                  duration: const Duration(milliseconds: 200),
                                  left: 0,
                                  right: 0,
                                  bottom: infoBarShown
                                      ? PlayerControls.liveInfoBarHeight + 8
                                      : 48,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IgnorePointer(
                                        child: SubtitleOverlay(
                                            controller: controller),
                                      ),
                                      if (_dataPoolVisible)
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              16, 8, 16, 0),
                                          child: ConstrainedBox(
                                            constraints: BoxConstraints(
                                              maxHeight:
                                                  MediaQuery.sizeOf(context)
                                                          .height *
                                                      0.45,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Flexible(
                                                  child: SingleChildScrollView(
                                                    child: DataPoolCard(
                                                      controller: controller,
                                                      since:
                                                          playback.playingSince,
                                                      showFileSize: !channel
                                                              .isLive &&
                                                          !channel
                                                              .transientPlayback,
                                                      fileSizeBytes: channel
                                                          .mediaFileInfo
                                                          ?.sizeBytes,
                                                    ),
                                                  ),
                                                ),
                                                // The phone's stream
                                                // dashboard (TV boxes; a
                                                // phone is the phone).
                                                if (StreamDashboard.supported &&
                                                    !_touch &&
                                                    MediaQuery.sizeOf(context)
                                                            .width >=
                                                        700) ...[
                                                  const SizedBox(width: 12),
                                                  const StreamDashboardQr(),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),

                              // Bottom bar: title, seek bar, play/pause.
                              if (controller != null)
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: ExcludeFocus(
                                    key: _bottomBarKey,
                                    excluding: !_bottomVisible,
                                    child: AnimatedOpacity(
                                      opacity: _bottomVisible || infoBarShown
                                          ? 1
                                          : 0,
                                      duration:
                                          const Duration(milliseconds: 200),
                                      child: FocusTraversalGroup(
                                        child: FocusScope(
                                          node: _bottomScope,
                                          child: PlayerControls(
                                            active:
                                                _bottomVisible || infoBarShown,
                                            liveInfoBar: _infoBar,
                                            infoBarButtons: _bottomVisible,
                                            onSchedule: _openSchedule,
                                            insetForSystemBars: true,
                                            controller: controller,
                                            title: channel.name,
                                            // epgId (rawId, or a manual override), not the composite `id` —
                                            // see PlaylistManager
                                            // .knownChannelIdsFor's doc comment;
                                            // Channel.isLiveId also documents
                                            // that it expects rawId, not id.
                                            channelId: channel.epgId,
                                            isLive: channel.isLive,
                                            isFavorite: channel.isFavorite,
                                            onToggleFavorite: () => playlist
                                                .toggleFavorite(channel),
                                            onPrevious: playback
                                                        .previousUpChannel !=
                                                    null
                                                ? () => playback.play(
                                                    playback.previousUpChannel!)
                                                : null,
                                            onNext:
                                                playback.nextUpChannel != null
                                                    ? () => playback.play(
                                                        playback.nextUpChannel!)
                                                    : null,
                                            onActivity: _resetHideTimer,
                                            linkedChannel: linkedChannel,
                                            channel: channel,
                                            showMore: _moreVisible,
                                            onToggleMore: () => setState(() =>
                                                _moreVisible = !_moreVisible),
                                            playFocusNode: _playFocus,
                                            showActions: _touch,
                                            touchLayout: _touch,
                                            onStreamInfo:
                                                _touch && prefs.dataPool
                                                    ? _toggleTouchDataPool
                                                    : null,
                                            onToggleDataOverlay: _touch &&
                                                    prefs.dataOverlay
                                                ? prefs.toggleDataOverlayShown
                                                : null,
                                            dataOverlayShown:
                                                prefs.dataOverlayShown,
                                            onGameStats: _touch &&
                                                    statsGame != null
                                                ? () =>
                                                    unawaited(_openGameStats())
                                                : null,
                                            onPlayOnTv: _touch &&
                                                    PlayOnTv.canSend &&
                                                    playback.catchup == null &&
                                                    PlayOnTvItems.channel(
                                                            context.read<
                                                                PlaylistManager>(),
                                                            channel) !=
                                                        null
                                                ? () => unawaited(
                                                    _playOnTv(channel))
                                                : null,
                                            onOpenMultiview:
                                                _multiviewable(channel) &&
                                                        !prefs.hideMultiview
                                                    ? () =>
                                                        _openMultiview(channel)
                                                    : null,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              // Touch: big round play/pause and -10 / +10 in
                              // the middle of the picture, with the bars (the
                              // iPhone player's look, owner 2026-11-09).
                              if (controller != null && _touch && !touchLocked)
                                Positioned.fill(
                                  child: IgnorePointer(
                                    ignoring: !_bottomVisible,
                                    child: ExcludeFocus(
                                      child: AnimatedOpacity(
                                        opacity: _bottomVisible ? 1 : 0,
                                        duration:
                                            const Duration(milliseconds: 200),
                                        child: Center(
                                          child: PlayerTouchTransport(
                                            controller: controller,
                                            isLive: channel.isLive,
                                            onActivity: _resetHideTimer,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              // Remote: the options row (Down from the bar),
                              // shown instead of the bar.
                              if (controller != null && !_touch)
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: IgnorePointer(
                                    key: _optionsRowKey,
                                    ignoring: !_optionsVisible,
                                    child: ExcludeFocus(
                                      excluding: !_optionsVisible,
                                      child: AnimatedOpacity(
                                        opacity: _optionsVisible ? 1 : 0,
                                        duration:
                                            const Duration(milliseconds: 200),
                                        child: FocusTraversalGroup(
                                          child: FocusScope(
                                            node: _optionsScope,
                                            child: PlayerControls(
                                              active: _optionsVisible,
                                              optionsRow: true,
                                              // TV only: the system-bar inset
                                              // left a big gap under the row.
                                              insetForSystemBars: false,
                                              controller: controller,
                                              title: channel.name,
                                              channelId: channel.epgId,
                                              isLive: channel.isLive,
                                              channel: channel,
                                              linkedChannel: linkedChannel,
                                              onActivity: _resetHideTimer,
                                              onToggleMore: () {},
                                              onOpenMultiview: _multiviewable(
                                                          channel) &&
                                                      !prefs.hideMultiview
                                                  ? () =>
                                                      _openMultiview(channel)
                                                  : null,
                                              onPip: TvPip.instance.offers(
                                                      channel, controller,
                                                      restricted: context
                                                          .read<
                                                              PlaylistManager>()
                                                          .activeViewerRestricted)
                                                  ? () => unawaited(
                                                      _openPip(channel))
                                                  : null,
                                              leadingOptions: [
                                                if (playback.episodeList !=
                                                    null)
                                                  PlayerOption(
                                                    id: 'episodes',
                                                    icon: Icons
                                                        .video_library_outlined,
                                                    label: tr('Episodes'),
                                                    onPressed: _openEpisodes,
                                                  ),
                                                if (channel.isLive ||
                                                    playback.catchup !=
                                                        null) ...[
                                                  PlayerOption(
                                                    id: 'channels',
                                                    icon: Icons.list,
                                                    label: tr('Channels'),
                                                    onPressed: _openPanel,
                                                  ),
                                                  if (channel.isLive &&
                                                      playback.catchup == null)
                                                    PlayerOption(
                                                      id: 'live_sources',
                                                      icon: Icons.swap_horiz,
                                                      label: tr('Sources'),
                                                      onPressed:
                                                          _openLiveSources,
                                                    ),
                                                  // While the channel shows a
                                                  // game Sports Trak knows.
                                                  if (statsGame != null)
                                                    PlayerOption(
                                                      id: 'game_stats',
                                                      icon: Icons
                                                          .scoreboard_outlined,
                                                      label: tr('Game stats'),
                                                      onPressed: () =>
                                                          unawaited(
                                                              _openGameStats()),
                                                    ),
                                                ],
                                                if (prefs.dataPool)
                                                  PlayerOption(
                                                    id: 'stream_info',
                                                    icon: Icons
                                                        .analytics_outlined,
                                                    label: tr('Stream info'),
                                                    onPressed: _showDataPool,
                                                  ),
                                                // Only while Settings > Data pool
                                                // overlay is on (owner): hides /
                                                // shows it, the setting stays.
                                                if (prefs.dataOverlay)
                                                  PlayerOption(
                                                    id: 'data_overlay',
                                                    icon: Icons.speed,
                                                    label: prefs
                                                            .dataOverlayShown
                                                        ? tr('Hide overlay')
                                                        : tr('Show overlay'),
                                                    onPressed: prefs
                                                        .toggleDataOverlayShown,
                                                  ),
                                              ],
                                              trailingOptions: [
                                                if (widget.sources != null)
                                                  PlayerOption(
                                                    id: 'sources',
                                                    icon: Icons.swap_horiz,
                                                    label: tr('Sources'),
                                                    onPressed: _openSources,
                                                  ),
                                                PlayerOption(
                                                  id: 'picture',
                                                  icon: prefs.videoFit.icon,
                                                  label:
                                                      tr(prefs.videoFit.label),
                                                  onPressed: _cycleFit,
                                                ),
                                                PlayerOption(
                                                  id: 'search',
                                                  icon: Icons.search,
                                                  label: tr('Search'),
                                                  onPressed: () {
                                                    _hideAll();
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (_) =>
                                                            SearchScreen(
                                                                initialScope:
                                                                    _searchScope),
                                                      ),
                                                    );
                                                  },
                                                ),
                                                // Android, once a Player app is
                                                // chosen (ExternalPlayer.inUse).
                                                if (ExternalPlayer.instance
                                                    .showsPlayerButtonFor(
                                                        channel))
                                                  PlayerOption(
                                                    id: 'external_player',
                                                    icon: Icons.open_in_new,
                                                    label: ExternalPlayer
                                                        .instance
                                                        .labelFor(
                                                            otherwise: tr(
                                                                'External player')),
                                                    onPressed: () => unawaited(
                                                        _openExternalPlayer()),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              // Live pause & rewind: where gathered presses land.
                              ValueListenableBuilder<Duration?>(
                                valueListenable: playback.timeshiftTarget,
                                // Always positioned: a bare non-positioned
                                // child would size the whole Stack to itself.
                                builder: (context, target, _) =>
                                    Positioned.fill(
                                  child: IgnorePointer(
                                    child: target == null
                                        ? const SizedBox.shrink()
                                        : Center(
                                            child: TimeshiftCue(
                                              target: target,
                                              from: playback
                                                      .timeshift.value?.away ??
                                                  Duration.zero,
                                            ),
                                          ),
                                  ),
                                ),
                              ),

                              // Fast-forward / Rewind target until it lands.
                              if (_skipTarget case final target?
                                  when controller != null)
                                Positioned(
                                  top: 0,
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: IgnorePointer(
                                    child: Center(
                                      child: SkipCue(
                                        target: target,
                                        live: _skipLive,
                                        position: controller.value.position,
                                        duration: controller.value.duration,
                                      ),
                                    ),
                                  ),
                                ),

                              if (!touchLocked)
                                SkipSegmentButton(
                                  watcher: _skip,
                                  controlsVisible: _bottomVisible,
                                  hasNext: playback.nextUpChannel != null,
                                  hint: _touch
                                      ? SkipHint.none
                                      : _bottomScope.hasFocus
                                          ? SkipHint.up
                                          : _focusInBar
                                              ? SkipHint.none
                                              : SkipHint.ok,
                                  onSkip: _skipSegment,
                                  focusNode: _skipFocus,
                                  onDown: _focusBottomBar,
                                  onUp: _watchOffer == null
                                      ? null
                                      : _watchFocus.requestFocus,
                                ),

                              if (!touchLocked)
                                WatchGameButton(
                                  offer: _watchOffer,
                                  // Hugs the player bar (bottom corner while the
                                  // bar is hidden); above the skip pill when
                                  // both show.
                                  bottom: _skipShowing
                                      ? 262
                                      : _bottomVisible || infoBarShown
                                          ? _bottomBarHeight + 8
                                          : 28,
                                  showUpHint: !_touch &&
                                      _bottomScope.hasFocus &&
                                      !_skipShowing,
                                  onWatch: _watchGame,
                                  focusNode: _watchFocus,
                                  onDown: _skipShowing
                                      ? _skipFocus.requestFocus
                                      : _focusBottomBar,
                                ),

                              if (controller != null && !touchLocked)
                                UpNextBubble(
                                  mode: context
                                      .read<StorageService>()
                                      .getUpNextMode(),
                                  progress: () => (
                                    position: controller.value.position,
                                    duration: controller.value.duration
                                  ),
                                  nextChannel: playback.nextUpChannel,
                                  onPlayNow: () {
                                    final next = playback.nextUpChannel;
                                    if (next != null) playback.play(next);
                                  },
                                  onDismiss: playback.dismissAutoAdvance,
                                ),

                              // Touch: a tab on the left edge while the bars show
                              // opens the side panel (a remote uses Left).
                              if (_touch && channel.isLive)
                                Positioned(
                                  left: 0,
                                  top: 0,
                                  bottom: 0,
                                  child: IgnorePointer(
                                    ignoring: !_topVisible || _panelOpen,
                                    child: AnimatedOpacity(
                                      opacity:
                                          _topVisible && !_panelOpen ? 1 : 0,
                                      duration:
                                          const Duration(milliseconds: 200),
                                      child: SafeArea(
                                        right: false,
                                        child: Center(
                                          child: PlayerSidePanelTab(
                                              onTap: _openPanel),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              // Touch, live: the same tab on the right edge opens
                              // the channel's Sources drawer (a remote has Sources
                              // in the options row).
                              if (_touch &&
                                  channel.isLive &&
                                  playback.catchup == null)
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  bottom: 0,
                                  child: IgnorePointer(
                                    ignoring: !_topVisible ||
                                        _panelOpen ||
                                        _sourceDrawerOpen,
                                    child: AnimatedOpacity(
                                      opacity:
                                          _topVisible && !_panelOpen ? 1 : 0,
                                      duration:
                                          const Duration(milliseconds: 200),
                                      child: SafeArea(
                                        left: false,
                                        child: Center(
                                          child: PlayerSidePanelTab(
                                            onTap: _openLiveSources,
                                            rightEdge: true,
                                            icon: Icons.swap_horiz,
                                            label: tr('Sources'),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              // Always Positioned (see the Stack comment above).
                              // Narrower than 400 on a portrait phone.
                              Positioned(
                                left: 0,
                                top: 0,
                                bottom: 0,
                                width: _panelOpen
                                    ? math.min(PlayerSidePanel.width,
                                        MediaQuery.sizeOf(context).width * 0.88)
                                    : 0,
                                child: _panelOpen
                                    ? GestureDetector(
                                        // Taps on the panel's empty space mustn't
                                        // reach the video's tap-to-close.
                                        onTap: () {},
                                        child: PlayerSidePanel(
                                            current: channel,
                                            onClose: _closePanel,
                                            startOnFavourites:
                                                _panelFavourites),
                                      )
                                    : const SizedBox.shrink(),
                              ),

                              if (_scheduleOpen)
                                Positioned.fill(
                                  child: ChannelSchedulePanel(
                                    channel: playback.liveChannel ?? channel,
                                    at: catchupAt,
                                    onClose: _closeSchedule,
                                    // A programme picked again carries on
                                    // where it was left (CatchupResume).
                                    onCatchup: (start) {
                                      final live =
                                          playback.liveChannel ?? channel;
                                      final reopened =
                                          CatchupResume.reopen(live, start);
                                      if (reopened.notice case final notice?) {
                                        TopNotice.show(notice);
                                      }
                                      _playback.playCatchup(live, reopened.at);
                                    },
                                    onLive: () {
                                      if (_playback.catchup != null) {
                                        _playback.backToLive();
                                      }
                                    },
                                  ),
                                ),
                            ],
                          ],
                        )),
                  ),
                ),
              ),
            )));
    // The same wrapper stays mounted through lock, rotation and PiP changes;
    // locking must never recreate the video/controller or intercept PiP's UI.
    return PlayerTouchLock(
      locked: touchLocked,
      onUnlock: () => _setTouchLocked(false),
      child: player,
    );
  }
}

/// Plain [IconButton]s gave no visible cue for which of the top bar's three
/// buttons the D-pad cursor was actually on — Material's default focus
/// highlight is too subtle to read at 10-foot distance, especially over a
/// busy video background. Same highlight pattern as the rest of the TV UI
/// (Material+InkWell+onFocusChange, e.g. TvHomeScreen's _SelectableRow): a
/// solid filled circle behind the icon while focused.
class _TopBarIconButton extends StatefulWidget {
  const _TopBarIconButton(
      {required this.icon, required this.onPressed, this.tooltip});

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  State<_TopBarIconButton> createState() => _TopBarIconButtonState();
}

class _TopBarIconButtonState extends State<_TopBarIconButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Every palette now gets the same contour + gradient-sheen treatment
    // — see `TvHomeScreen._SelectableRow`'s doc comment for the full
    // story.
    final button = Padding(
      padding: const EdgeInsets.all(4),
      child: Container(
        // Always present (even with an empty shadow list) — see
        // MinimalGlassFocus's doc comment elsewhere for why a focus
        // widget's ancestor shape must stay stable across builds.
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          // A flat `black87` fill here photographed as more "filled" than
          // the real diagonal sheen `_SelectableRow`/`_GroupRow` use for
          // the exact same focus state — see their doc comment.
          gradient: _focused
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.black,
                    Color.lerp(Colors.black, scheme.primaryContainer, 0.4)!,
                    Colors.black,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                )
              : null,
          boxShadow: GlassBlur.shadows(_focused
              ? [
                  BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.45),
                      blurRadius: 12)
                ]
              : const []),
        ),
        child: Material(
          color: Colors.transparent,
          shape: _focused
              ? CircleBorder(side: BorderSide(color: scheme.primary, width: 2))
              : const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onPressed,
            onFocusChange: (f) => setState(() => _focused = f),
            child: Padding(
              padding: const EdgeInsets.all(10),
              // `scheme.tertiary` — a dedicated icon/symbol-glyph accent,
              // separate from the border/gradient accent
              // (`focusForeground`) — see `buildPaletteColorScheme`'s own
              // doc comment for why (Habs: white contour, blue icons).
              child: Icon(widget.icon,
                  color: _focused ? scheme.tertiary : Colors.white, size: 22),
            ),
          ),
        ),
      ),
    );
    return widget.tooltip != null
        ? Tooltip(message: widget.tooltip!, child: button)
        : button;
  }
}

/// The picture mode's name over the video right after the picture button
/// (Nuvio's look: a round icon and the name).
class _FitPill extends StatelessWidget {
  const _FitPill({required this.fit});

  final VideoFit fit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
                color: Colors.white24, shape: BoxShape.circle),
            child: Icon(fit.icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Text(
            tr(fit.label),
            style: const TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
