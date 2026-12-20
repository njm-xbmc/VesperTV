// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:video_player_hdr/video_player_hdr.dart';

import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../widgets/native_video_hole.dart';
import '../widgets/top_notice_overlay.dart';
import 'app_front.dart';
import 'device_memory_service.dart' show DeviceTypeService;
import 'goal_overlay_probe.dart';
import 'playback_service.dart';
import 'storage_service.dart';
import 'subtitle_tracks.dart';
import 'tv_system_pip.dart';

/// Where the PiP window sits (Settings > Playback > Player).
enum TvPipCorner { topLeft, topRight, bottomLeft, bottomRight }

/// How big it is: a share of the screen's width.
enum TvPipSize { small, medium, large }

/// Settings > Playback > Player > PiP window style.
/// [automatic]: VesperTV's window when the box allows Display over other
/// apps, else Android's picture in picture where the box has it.
/// [window]: always VesperTV's window. [system]: always Android's (TvSystemPip).
enum TvPipStyle { automatic, window, system }

/// Which PiP a start uses: `window`, `system`, or null (none can). A
/// forced style the box can't do falls back to the other one (box 1322,
/// Homatics: Android 14 without the picture-in-picture feature, so "Android's
/// picture in picture" made the PiP tile vanish).
@visibleForTesting
TvPipStyle? resolveTvPipStyle(TvPipStyle choice,
    {required bool windowOk, required bool systemOk}) {
  switch (choice) {
    case TvPipStyle.system:
      if (systemOk) return TvPipStyle.system;
      return windowOk ? TvPipStyle.window : null;
    case TvPipStyle.window:
    case TvPipStyle.automatic:
      if (windowOk) return TvPipStyle.window;
      return systemOk ? TvPipStyle.system : null;
  }
}

/// TV picture in picture (owner, 2026-12-13: "Selecting it put the current
/// stream on PiP then the user can leave vesper with Home on their remote";
/// a viewer wants the game in a corner while his kid watches YouTube).
///
/// Android TV's own picture in picture doesn't play media on most boxes, so
/// the playing player's picture moves to a small window of VesperTV's over
/// other apps (Display over other apps; the vendored plugin's
/// `FloatingPlayer`): the same player, no reload, one connection. The
/// window never takes the remote. A foreground service keeps VesperTV
/// running while it shows.
///
/// - The player options row's **PiP** tile starts it ([start]); full screen
///   closes to where the viewer came from.
/// - Back in VesperTV, the window closes and the stream is full screen again
///   ([_cameBack]); a profile due to relock asks its PIN first and the
///   window closes at once ([resumeHeld]).
/// - Anything else playing in VesperTV ends it: the player it took is no
///   longer [PlaybackService.controller] ([_onPlayback]).
/// - The notification's Close, or a decoder taken by another app (a box's
///   single 4K decoder for YouTube), ends it and the stream stops.
class TvPip {
  TvPip._();

  static final instance = TvPip._();

  static const _channel = MethodChannel('vespertv/floating_player');

  /// Android TV boxes (phones keep Android's own picture in picture).
  static bool get supported => isAndroid() && DeviceTypeService.television;

  /// Tests run on a computer.
  @visibleForTesting
  static bool Function() isAndroid = () => Platform.isAndroid;

  /// The box lets VesperTV draw over other apps, or has Android's page to
  /// allow it (some Fire TVs have neither). Asked when the app opens and
  /// comes back.
  final ValueNotifier<bool> possible = ValueNotifier(false);

  Future<void> _checkPossible() async {
    final s = await GoalOverlayProbe.status();
    final ok = s.access == OverlayProbeAccess.granted || s.canOpenSettings;
    if (ok != possible.value) {
      debugPrint('TvPip: ${ok ? 'offered' : 'not offered: no Display over '
          'other apps on this box'}');
    }
    possible.value = ok;
  }

  /// Whether the player offers PiP for [channel] in [controller].
  /// [restricted]: a kids profile keeps its picture in VesperTV (the window
  /// plays on over every app of the box). Not for trailers, nor a radio
  /// channel (no picture).
  bool offers(Channel channel, VideoPlayerHdrController? controller,
      {required bool restricted}) {
    if (!supported || restricted || styleNow == null) return false;
    if (channel.transientPlayback) return false;
    final v = controller?.value;
    return v == null || !v.isInitialized || !v.size.isEmpty;
  }

  /// The channel in the window, or null.
  final ValueNotifier<Channel?> floating = ValueNotifier(null);

  PlaybackService? _playback;
  StorageService? _storage;
  VideoPlayerHdrController? _controller;
  bool _hooked = false;
  AppLifecycleListener? _lifecycle;

  /// main.dart: the full-screen player for [channel] (the warm-return route).
  Future<void> Function(Channel channel)? openFullScreen;

  /// main.dart: true when Who's watching came up on the way back (a locked
  /// profile due to relock): the window closes, the stream waits for it.
  bool Function()? resumeHeld;

  /// [controller]'s picture is in the window now.
  bool floats(VideoPlayerHdrController? controller) =>
      controller != null && identical(controller, _controller);

  bool get isActive => _controller != null;

  void attach(PlaybackService playback, StorageService storage) {
    _playback = playback;
    _storage = storage;
    if (_hooked) return;
    _hooked = true;
    _channel.setMethodCallHandler(_onNative);
    playback.addListener(_onPlayback);
    unawaited(_checkPossible());
    unawaited(TvSystemPip.instance.check());
    _lifecycle = AppLifecycleListener(
      onPause: _onPaused,
      onResume: () {
        unawaited(_checkPossible());
        unawaited(_cameBack());
      },
    );
  }

  /// Tests: [controller]'s picture in the window as [channel] (no native
  /// window).
  @visibleForTesting
  void debugFloat(VideoPlayerHdrController controller, Channel channel) {
    _controller = controller;
    soundNow = soundOn;
    floating.value = channel;
  }

  @visibleForTesting
  void debugDetach() {
    _playback?.removeListener(_onPlayback);
    _lifecycle?.dispose();
    _lifecycle = null;
    _hooked = false;
    _controller = null;
    floating.value = null;
    possible.value = false;
    _channel.setMethodCallHandler(null);
  }

  /// Settings > Playback > Player > PiP window style.
  TvPipStyle get style =>
      TvPipStyle.values.asNameMap()[_storage?.getPipStyle()] ??
      TvPipStyle.automatic;

  Future<void> setStyle(TvPipStyle value) async =>
      _storage?.setPipStyle(value.name);

  /// The PiP a start would use now ([resolveTvPipStyle]), or null.
  TvPipStyle? get styleNow => resolveTvPipStyle(style,
      windowOk: possible.value, systemOk: TvSystemPip.instance.possible);

  /// Send log: which PiP a start uses, and why.
  String describeStyle() {
    final now = styleNow;
    final window = possible.value
        ? 'Display over other apps allowed'
        : 'no Display over other apps';
    final system = TvSystemPip.instance.possible
        ? "Android's PiP available"
        : "no Android PiP (${TvSystemPip.instance.whyNot ?? '?'})";
    final using = now == TvPipStyle.system
        ? "Android's picture in picture"
        : now == TvPipStyle.window
            ? "VesperTV's window"
            : 'none';
    if (style == TvPipStyle.system && now != TvPipStyle.system) {
      return 'android chosen but not on this box '
          '(${TvSystemPip.instance.whyNot ?? 'no PiP feature'}): using $using';
    }
    if (style == TvPipStyle.window && now != TvPipStyle.window) {
      return 'window chosen but no Display over other apps on this box: '
          'using $using';
    }
    return '$using (choice ${style.name}; $window; $system)';
  }

  /// Settings: what the box can do, to grey a choice it can't.
  bool get windowAvailable => possible.value;
  bool get systemAvailable => TvSystemPip.instance.possible;

  TvPipCorner get corner =>
      TvPipCorner.values.asNameMap()[_storage?.getPipCorner()] ??
      TvPipCorner.bottomRight;

  TvPipSize get size =>
      TvPipSize.values.asNameMap()[_storage?.getPipSize()] ?? TvPipSize.medium;

  bool get soundOn => _storage?.getPipSound() ?? false;

  /// The window's sound now (the setting, or the notification's button).
  bool soundNow = false;

  static String _cornerCode(TvPipCorner c) => switch (c) {
        TvPipCorner.topLeft => 'tl',
        TvPipCorner.topRight => 'tr',
        TvPipCorner.bottomLeft => 'bl',
        TvPipCorner.bottomRight => 'br',
      };

  /// The PiP panel's choice, remembered for next time (device-only).
  Future<void> remember(TvPipCorner corner, TvPipSize size, bool sound) async {
    await _storage?.setPipCorner(corner.name);
    await _storage?.setPipSize(size.name);
    await _storage?.setPipSound(sound);
  }

  /// Another corner / size while it floats (the PiP tab's menu).
  Future<void> move(TvPipCorner corner, TvPipSize size) async {
    await _storage?.setPipCorner(corner.name);
    await _storage?.setPipSize(size.name);
    if (!isActive) return;
    debugPrint('TvPip: moved to ${corner.name}, ${size.name}');
    try {
      await _channel.invokeMethod<bool>(
          'move', {'corner': _cornerCode(corner), 'size': size.name});
    } on PlatformException catch (e) {
      debugPrint('TvPip: move failed: ${e.message}');
    } on MissingPluginException {
      // Tests.
    }
  }

  /// The window's sound on / off now (remembered for next time too).
  Future<void> setSound(bool on) async {
    soundNow = on;
    await _storage?.setPipSound(on);
    if (!isActive) return;
    debugPrint('TvPip: sound ${on ? 'on' : 'off'}');
    try {
      await _channel.invokeMethod<void>('setMuted', {'muted': !on});
    } on PlatformException catch (e) {
      debugPrint('TvPip: sound failed: ${e.message}');
    } on MissingPluginException {
      // Tests.
    }
  }

  /// The playing [channel]'s picture into the window. 'ok', 'permission'
  /// (Display over other apps not allowed yet), or why it couldn't.
  Future<String> start(Channel channel) async {
    final playback = _playback;
    final c = playback?.controller;
    if (playback == null || c == null || !c.value.isInitialized) {
      return 'nothing playing';
    }
    final id = SubtitleTracks.playerIdOf(c);
    // Its holes stop taking it back first (the main native surface's attach).
    NativeVideoSurface.floatAway(id);
    String answer;
    try {
      answer = await _channel.invokeMethod<String>('start', {
            'playerId': id,
            'corner': _cornerCode(corner),
            'size': size.name,
            'muted': !soundOn,
            'texts': {
              'title': tr('VesperTV PiP'),
              'channelName': channel.name,
              'channel': tr('PiP window'),
              'soundOn': tr('Sound on'),
              'soundOff': tr('Sound off'),
              'back': tr('Back to VesperTV'),
              'close': tr('Close'),
            },
          }) ??
          'no answer';
    } on PlatformException catch (e) {
      answer = 'failed: ${e.message}';
    } on MissingPluginException {
      answer = 'not available';
    }
    if (answer != 'ok') {
      NativeVideoSurface.floatBack(id);
      debugPrint('TvPip: not started ($answer)');
      return answer;
    }
    _controller = c;
    soundNow = soundOn;
    floating.value = channel;
    // Window build 2 (1293): touchable (alpha 1, not capped at 0.8) and the
    // video on top of it (no black background layer); 1291 had neither.
    debugPrint('TvPip: ${channel.name} in the window (${corner.name}, '
        '${size.name}, sound ${soundOn ? 'on' : 'off'}; window alpha 1, '
        'video on top, no background layer)');
    return 'ok';
  }

  /// The window closes. [handBack]: VesperTV is on screen and takes the
  /// picture back (full screen); otherwise the stream stops when [stop].
  Future<void> end(String why,
      {bool handBack = false, bool stop = false}) async {
    final c = _controller;
    if (c == null) return;
    _controller = null;
    floating.value = null;
    final id = SubtitleTracks.playerIdOf(c);
    try {
      final summary = await _channel.invokeMapMethod<String, Object?>(
          'stop', {'reason': why, 'handBack': handBack});
      debugPrint('TvPip: window closed ($why)${summaryOf(summary)}');
    } on PlatformException catch (e) {
      debugPrint('TvPip: stop failed: ${e.message}');
    } on MissingPluginException {
      // Tests.
    }
    NativeVideoSurface.floatBack(id);
    final playback = _playback;
    if (stop && playback != null && identical(playback.controller, c)) {
      await playback.stop();
    }
  }

  /// The player it took isn't VesperTV's playing one any more (another
  /// channel, a stop, Multiview, a parked channel): the window goes.
  void _onPlayback() {
    final c = _controller;
    if (c == null) return;
    if (!identical(_playback?.controller, c)) {
      unawaited(end('another player in VesperTV'));
    }
  }

  /// Home / another app: video_player pauses its players when the app
  /// leaves the screen; the window's keeps playing.
  void _onPaused() {
    final c = _controller;
    if (c == null) return;
    // After video_player's own observer (registered later, runs later).
    Timer.run(() {
      if (identical(_controller, c) && !c.value.isPlaying) {
        debugPrint('TvPip: VesperTV left, the window keeps playing');
        unawaited(c.play());
      }
    });
  }

  /// Back in VesperTV: the window closes and the stream is full screen.
  Future<void> _cameBack() async {
    // Why the window went while VesperTV was away (the decoder taken).
    final notice = lastNotice;
    if (notice != null) {
      lastNotice = null;
      TopNotice.show(notice, duration: const Duration(seconds: 6));
    }
    final c = _controller;
    final channel = floating.value;
    if (c == null || channel == null) return;
    // Send log: who brought VesperTV back while the window floats
    // (LOG-RGYBPY: in front again 2-5 s after Home, by itself).
    unawaited(AppFront.instance.forReturn().then((from) => debugPrint(
        'TvPip: back in VesperTV while floating, brought by '
        '${from ?? 'unknown (no note from Android)'}')));
    // After main.dart's relock check (it may bring Who's watching up).
    await Future<void>.delayed(Duration.zero);
    if (!identical(_controller, c)) return;
    // Only when the viewer really left (Home, another app). The TV's
    // notification panel, quick settings or a permission page stop VesperTV
    // too: the window stays floating (box 1293: closing the notification
    // panel took it full screen).
    if (!await _userLeft()) {
      debugPrint('TvPip: back in VesperTV after a system panel: the window '
          'stays');
      return;
    }
    if (!identical(_controller, c)) return;
    if (resumeHeld?.call() ?? false) {
      // Never shown before the PIN: the relock stops the stream.
      await end("back in VesperTV, Who's watching first");
      return;
    }
    final open = openFullScreen;
    if (open == null) {
      await end('back in VesperTV', handBack: true);
      return;
    }
    // The page first, so its hole takes the picture the moment the window
    // lets it go.
    unawaited(open(channel));
    await WidgetsBinding.instance.endOfFrame;
    await end('back in VesperTV', handBack: true);
  }

  /// Android's "the viewer chose to leave" since the window started (Home,
  /// another app). Unknown = true (the old way: full screen).
  Future<bool> _userLeft() async {
    try {
      return await _channel.invokeMethod<bool>('takeUserLeft') ?? true;
    } on PlatformException {
      return true;
    } on MissingPluginException {
      return true;
    }
  }

  Future<dynamic> _onNative(MethodCall call) async {
    switch (call.method) {
      case 'closed':
        final args = (call.arguments as Map?)?.cast<String, Object?>();
        final reason = args?['reason'] as String? ?? '?';
        final c = _controller;
        if (c == null) return null;
        _controller = null;
        floating.value = null;
        NativeVideoSurface.floatBack(SubtitleTracks.playerIdOf(c));
        final why = switch (reason) {
          'decoder' => 'the video decoder was taken',
          'closed' => 'Close in the notification',
          _ => reason,
        };
        debugPrint('TvPip: window closed by Android ($why)${summaryOf(args)}');
        final playback = _playback;
        if (playback != null && identical(playback.controller, c)) {
          // Closed = done watching: the provider's connection is let go.
          await playback.stop();
        }
        if (reason == 'decoder') {
          // Shown when VesperTV is next on screen ([_cameBack]); at once if
          // it already is.
          lastNotice = tr('PiP closed: another app took the video decoder.');
          if (WidgetsBinding.instance.lifecycleState ==
              AppLifecycleState.resumed) {
            unawaited(_cameBack());
          }
        }
        return null;
      case 'stats':
        final m = (call.arguments as Map?)?.cast<String, Object?>() ?? const {};
        debugPrint('TvPip: floating ${m['seconds']} s: last 30 s '
            '${m['rendered']} frames shown, ${m['dropped']} dropped, video '
            '${m['video']} in a ${m['window']} window, decoder ${m['decoder']}'
            '${m['playing'] == true ? '' : ', not playing (state ${m['state']})'}');
        return null;
      case 'error':
        final m = (call.arguments as Map?)?.cast<String, Object?>() ?? const {};
        final closes = m['closes'] == true;
        debugPrint('TvPip: player error while floating: ${m['code']} '
            '(${m['cause']}), ${closes ? 'the window closes' : 'the player retries'}');
        return null;
      case 'muted':
        final muted = (call.arguments as Map?)?['muted'] == true;
        soundNow = !muted;
        debugPrint('TvPip: sound ${muted ? 'off' : 'on'} (notification)');
        return null;
    }
    return null;
  }

  /// The window's numbers for its closing Send-log line.
  @visibleForTesting
  static String summaryOf(Map<String, Object?>? m) {
    if (m == null || m['seconds'] == null) return '';
    return ' after ${m['seconds']} s: ${m['rendered']} frames shown, '
        '${m['dropped']} dropped, video ${m['video']}, decoder ${m['decoder']}';
  }

  /// A message for the viewer when VesperTV is next on screen.
  String? lastNotice;
}
