import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:provider/provider.dart';

import '../utils/focus_look.dart';
import '../utils/desktop_platform.dart';
import '../models/channel.dart';
import '../services/box_in_use.dart';
import '../services/app_preferences.dart';
import '../services/apple_tv_comeback.dart';
import '../services/epg_service.dart';
import '../services/multiview_presets.dart';
import '../services/multiview_sports.dart';
import '../services/live_sources.dart';
import '../services/playlist_manager.dart';
import '../services/storage_service.dart';
import '../widgets/auto_hide_overlay.dart';
import '../widgets/data_pool_overlay.dart';
import '../widgets/game_channel_chooser.dart';
import '../l10n/l10n.dart';
import '../services/desktop_stream_setup.dart';
import '../services/desktop_live_recovery.dart';
import '../services/desktop_audio.dart';
import '../services/held_key_swallow.dart';
import '../services/subtitle_tracks.dart' show audioTrackName;
import '../utils/skip_step.dart';
import '../widgets/desktop_subtitles.dart';
import '../widgets/multiview_header_cue.dart';
import '../widgets/multiview_bar_button.dart';
import '../widgets/glass_menu.dart';
import '../widgets/tv_dialog_option.dart';
import '../widgets/tv_text_field_gate.dart';
import '../widgets/hold_to_activate.dart';
import '../widgets/multiview_presets_menu.dart';
import '../widgets/roll_down_menu.dart';
import '../widgets/top_notice_overlay.dart';
import '../widgets/live_source_drawer.dart';
import '../widgets/sports_mode_live_panel.dart';
import '../widgets/connection_badge.dart';
import '../utils/refined_finish.dart';
import 'multiview_screen.dart'
    show
        swapRotation,
        multiviewSlotRects,
        multiviewMaxScreens,
        multiviewLayoutScreens,
        nineGridMove,
        showNineScreensNotice,
        multiviewHeaderButtonStyle,
        showMultiviewTips,
        MultiviewInfoLook,
        MultiviewHeaderStrip,
        multiviewInfoButton,
        multiviewInfoMenuItem,
        watchMultiviewInfo,
        MultiviewCellTile,
        MultiviewSwapModeBadge,
        MultiviewSwapModePill;

/// Windows-only: a grid of simultaneously-playing live channels —
/// requested directly, citing TiviMate's own multiview (proven to run
/// fine even on a Fire Stick) and that a Windows PC has far more headroom
/// than any box this app otherwise targets. Each cell owns a completely
/// independent `media_kit` `Player`/`VideoController` — safe to run
/// several at once the same way `DesktopMiniPlayer`'s preview box already
/// is (see its own doc comment): `media_kit`'s texture-based rendering
/// supports many simultaneous `Video` widgets, unlike `video_player_hdr`'s
/// platform views, which is exactly why this exists only here and not on
/// mobile/TV. Deliberately standalone, same "doesn't touch
/// PlaybackService" shape as `DesktopPlayerScreen` — see that screen's own
/// doc comment for the fuller reasoning this one shares.
///
/// Only one cell's audio plays at a time (every other `Player` is muted,
/// not paused — all four keep decoding/rendering their video live) —
/// tapping a filled cell makes it the audio-focused one, mirroring
/// TiviMate's own "tap to swap audio" multiview behavior rather than
/// trying to invent a different convention.
///
/// With a TV remote (Apple TV) the screens are the focus stops: the first
/// one has focus on open (a gold-white frame), OK on an empty one opens the
/// channel picker, on a playing one gives it the sound, and on the one with
/// the sound opens Change channel / Reload / Remove (the hover buttons on
/// each screen are for a mouse only).
class DesktopMultiviewScreen extends StatefulWidget {
  const DesktopMultiviewScreen(
      {super.key, this.initialChannel, this.initialChannels = const []});

  /// Plays on the first screen when Multiview opens: the player bar's
  /// Multiview button brings the channel it was playing. Back returns the
  /// channel with the sound ([Navigator.pop] result) so the player can go
  /// on with it.
  final Channel? initialChannel;

  /// Sports Trak's "Play in Multiview": one screen per checked live game
  /// (up to 4, after [initialChannel] if both are given), in order, the
  /// first with the sound ([desktopMultiviewOpening] picks the layout).
  final List<Channel> initialChannels;

  @override
  State<DesktopMultiviewScreen> createState() => _DesktopMultiviewScreenState();
}

class _MultiviewCell {
  Channel? channel;
  Player? player;
  VideoController? controller;

  /// See `DesktopPlayerScreen`'s identical field's doc comment — mpv's
  /// native reconnect config doesn't reliably catch every way a live
  /// stream can end up reporting `completed` on its own, so this forces
  /// a fresh re-open whenever that happens instead.
  StreamSubscription<bool>? completedSubscription;
}

/// Requested directly: a smaller, 2-channel layout alongside the
/// original 4-channel grid — fewer simultaneous decode sessions when you
/// only actually want to watch two things, and each cell gets twice the
/// width to show it. [DesktopMultiviewScreen] always keeps 4 `_cells`
/// allocated regardless of which is active; only [dual]'s own two extra
/// cells get disposed when switching down to it (see [_setLayout]) to
/// actually free their connections rather than just hiding them.
///
/// [main] = 1 + 3: one big screen and three small ones beside it, where
/// Swap mode rotates the playing screens through the big one (Android's,
/// owner 2026-10-29). Remembered with the Android keys
/// (`getMultiviewMain` / `getMultiviewQuad`).
///
/// [nine] = 9 screens (FK, Discord 2026-12-07): a 3x3 grid of equal
/// screens, Android's ([multiviewSlotRects] `nine`), up to
/// [desktopNineScreens] on this device. Remembered with `getMultiviewNine`.
enum DesktopMultiviewLayout { dual, quad, main, pip, nine }

/// The 9 screens layout's places on this device: 9 on a computer, 6 on
/// an Apple TV, iPhone or iPad ([apple]). Each screen is its own mpv
/// player (32 MiB read-ahead, its decoder's frames and a video texture);
/// tvOS / iOS end an app that takes too much memory, and their hardware
/// decoder plays about four 1080p60 streams at full speed (past that mpv
/// decodes in software on the CPU). Not measured on a device: raise it
/// when a box test shows more screens keep up.
int desktopNineScreens({required bool apple}) =>
    apple ? 6 : multiviewMaxScreens;

/// Why [desktopNineScreens] gives what it gives, for the Send log.
String desktopNineScreensWhy({required bool apple}) => apple
    ? '6 places on Apple (memory limit per app, hardware decoder ~4 x '
        '1080p60; not measured yet)'
    : '9 places on a computer';

/// How Multiview opens with [channels] channels handed to it (Sports Trak's
/// Play in Multiview, the player bar's Multiview button): equal screens,
/// one per channel, like Android's `MultiviewScreen.initialChannels`.
/// [slots] = the screens on show.
///
/// A remote (Apple TV, Android's model): 1-4 channels = that many equal
/// screens (2 side by side, 3-4 in the 2 x 2 grid); none = one screen, or
/// 1 + 3 / picture-in-picture when it was chosen last ([remembered]).
///
/// A mouse: 2 channels = the 2-screen layout, 3-4 = the 4-screen grid;
/// none or one keeps the layout chosen last. Never remembered itself.
({DesktopMultiviewLayout layout, int slots}) desktopMultiviewOpening(
    int channels,
    {required bool remote,
    required DesktopMultiviewLayout remembered}) {
  final n = channels.clamp(0, 4);
  if (remote) {
    if (n == 0 && remembered == DesktopMultiviewLayout.nine) {
      // 9 screens chosen last (Android's): its first screen, Add screen
      // for the others.
      return (layout: remembered, slots: 1);
    }
    return n == 0 &&
            (remembered == DesktopMultiviewLayout.main ||
                remembered == DesktopMultiviewLayout.pip)
        ? (layout: remembered, slots: 4)
        : (layout: DesktopMultiviewLayout.quad, slots: math.max(1, n));
  }
  final layout = n >= 3
      ? DesktopMultiviewLayout.quad
      : n == 2
          ? DesktopMultiviewLayout.dual
          : remembered;
  return (layout: layout, slots: layout == DesktopMultiviewLayout.dual ? 2 : 4);
}

/// Why [desktopMultiviewOpening] chose its layout, for the Send log.
String _openingWhy(int channels,
    {required bool remote, required DesktopMultiviewLayout remembered}) {
  final n = channels.clamp(0, 4);
  if (remote) {
    if (n > 0) return 'one equal screen per channel (Android\'s)';
    return switch (remembered) {
      DesktopMultiviewLayout.main =>
        'no channel handed over, 1 + 3 chosen last',
      DesktopMultiviewLayout.pip =>
        'no channel handed over, picture in picture chosen last',
      DesktopMultiviewLayout.nine =>
        'no channel handed over, 9 screens chosen last',
      _ => 'no channel handed over: one screen',
    };
  }
  if (n >= 3) return '3-4 channels = the 4-screen grid';
  if (n == 2) return '2 channels = the 2-screen layout';
  return '$n channel(s): the layout chosen last';
}

class _DesktopMultiviewScreenState extends State<DesktopMultiviewScreen> {
  /// The layout's places: [_nineCap] in 9 screens, else 4. All
  /// [multiviewMaxScreens] cells stay allocated; cells 4-8 are empty
  /// outside 9 screens.
  int get _cellCount => _nine ? _nineCap : multiviewLayoutScreens;

  /// 9 screens' places here ([desktopNineScreens]).
  static int get _nineCap =>
      desktopNineScreens(apple: isAppleTv || isIosTarget);

  final List<_MultiviewCell> _cells =
      List.generate(multiviewMaxScreens, (_) => _MultiviewCell());
  int _activeCell = 0;
  DesktopMultiviewLayout _layout = DesktopMultiviewLayout.quad;

  /// 1 + 3 Swap mode: arrows (or a click on a small screen) move the
  /// playing screens through the big one; only the big one has sound. The
  /// players themselves move, so nothing reconnects.
  bool _swapMode = false;

  /// Bumped on every swap: the big screen flashes gold once.
  int _swapCount = 0;

  /// Swap mode's arrows. Not a focus stop itself: a focusable wrapper the
  /// size of the screen left a remote nowhere to go (every screen lies
  /// inside it, so no arrow found a neighbour) and OK on it did nothing:
  /// "clicking on the + does nothing" on Apple TV (Discord, 2026-11-20).
  /// Its key handler sees the keys of whatever has focus inside.
  final _keys = FocusNode(
      debugLabel: 'desktop-multiview',
      canRequestFocus: false,
      skipTraversal: true);

  /// One focus stop per screen, kept by place (a swap moves the players,
  /// not the stops). The first screen has focus when Multiview opens.
  final List<FocusNode> _cellFocus = List.generate(multiviewMaxScreens,
      (i) => FocusNode(debugLabel: 'desktop-multiview-cell-$i'));
  int? _focusedCell;

  /// A remote, not a mouse: Apple TV. Computers keep the click layout.
  bool get _tv => context.read<AppPreferences?>()?.isTelevision ?? false;

  // ---- A remote (Apple TV): Android's Multiview, its look and its keys
  // (owner, 2026-11-20: both TV apps must look the same). Same model as
  // MultiviewScreen: [_slots] screens on show (Add screen / Remove screen),
  // equal screens or 1 + 3 ([_layout] main), Hold OK enlarges, OK = the
  // screen's menu, the sound follows the focused screen, the header slides
  // down on Up from the top row, the live guide picks channels.
  static const _anim = Duration(milliseconds: 280);
  int _slots = 1;
  int? _enlarged;
  int? _fullscreen;
  List<Rect?> _rects = List.filled(multiviewMaxScreens, null);
  bool _headerShown = true;
  Timer? _headerTimer;
  final _headerScope = FocusScopeNode(debugLabel: 'desktop-multiview-header');
  final _headerFirst = FocusNode(debugLabel: 'desktop-multiview-header-first');
  int? _panelFor;
  Completer<Channel?>? _panelPick;
  final _panelKey = GlobalKey<SportsModeLivePanelState>();
  bool _menuOpen = false;

  /// Full screen: the screen's playback bar, as on Android
  /// (`MultiviewScreen._buildFullscreenBar`; owner, 2026-11-29: "Desktop/Apple
  /// TV Multiview full-screen bar"). A remote / keyboard: Down opens it, Up /
  /// Back closes it. A mouse: moving over the screen shows it, a click on the
  /// picture shows / hides it (touch). It hides after [_barIdle].
  bool _barShown = false;
  Timer? _barTimer;
  bool _barBusy = false;
  bool _barHovered = false;
  final _barFirst = FocusNode(debugLabel: 'desktop-multiview-bar-first');
  final _barScope = FocusScopeNode(debugLabel: 'desktop-multiview-bar');
  static const _barIdle = Duration(seconds: 6);

  bool get _main => _layout == DesktopMultiviewLayout.main;

  /// Picture in picture (.r.o.m.a.n., Discord 2026-11-30): screen 1 over the
  /// whole area, the others small over it on the right
  /// ([multiviewSlotRects] `pip`). Like 1 + 3, the 4 places stay (screen 1
  /// = the big one), Swap mode and Move to the big screen work.
  bool get _pip => _layout == DesktopMultiviewLayout.pip;

  /// 1 + 3 or picture in picture: screen 1 is the big one.
  bool get _bigLayout => _main || _pip;

  /// 9 screens: equal screens in a 3x3 grid, Android's. Enlarge is off
  /// (8 small screens in a row would be too small); hold OK = full screen.
  bool get _nine => _layout == DesktopMultiviewLayout.nine;

  /// The small screen being picked (Add screen): its place shows meanwhile.
  int? _pipPicking;

  /// Picture in picture's small screens on show, bottom first.
  List<int> get _pipShown => [
        for (var i = 1; i < _cellCount; i++)
          if (_cells[i].channel != null || _pipPicking == i) i
      ];

  @override
  void initState() {
    super.initState();
    // In use: no on-screen content update while Multiview is open.
    BoxInUse.multiviewOpen++;
    _comeback = AppleTvComeback.listen(_onBackOnScreen);
    final storage = context.read<StorageService>();
    _layout = storage.getMultiviewMain()
        ? DesktopMultiviewLayout.main
        : storage.getMultiviewPip()
            ? DesktopMultiviewLayout.pip
            : storage.getMultiviewNine()
                ? DesktopMultiviewLayout.nine
                : storage.getMultiviewQuad()
                    ? DesktopMultiviewLayout.quad
                    : DesktopMultiviewLayout.dual;
    // Up to 4, as on Android (one equal screen each).
    final initial = [
      if (widget.initialChannel case final c?) c,
      ...widget.initialChannels,
    ].take(multiviewLayoutScreens).toList();
    // From the player or Sports Trak: equal screens, one per channel
    // (Android's); else the layout chosen last.
    final remote = _tv;
    final remembered = _layout;
    final opening = desktopMultiviewOpening(initial.length,
        remote: remote, remembered: remembered);
    _layout = opening.layout;
    final given =
        (widget.initialChannel == null ? 0 : 1) + widget.initialChannels.length;
    debugPrint('DesktopMultiview: open with ${initial.length} channel(s)'
        '${given > initial.length ? ' ($given given, first $multiviewLayoutScreens kept)' : ''}'
        ' [player ${widget.initialChannel == null ? 0 : 1}, '
        'picks ${widget.initialChannels.length}], '
        '${remote ? 'remote' : 'mouse'}, remembered ${remembered.name} -> '
        '${opening.layout.name}, ${opening.slots} screen(s): '
        '${_openingWhy(initial.length, remote: remote, remembered: remembered)}'
        '${_nine ? ', ${desktopNineScreensWhy(apple: isAppleTv || isIosTarget)}' : ''}');
    if (_tv) {
      _slots = opening.slots;
      _headerScope.addListener(_onHeaderFocus);
      _hideHeaderSoon(const Duration(seconds: 4));
    }
    // The connections tip (one per screen) first, Android's popup, until
    // "Don't show this again" (Settings' "Show the Multiview tip" brings it
    // back). A remote: screen 1 has focus under it and again after it; OK
    // is focused in it, Up reaches the check box. Opened empty: the saved
    // presets come next (Back = empty screens).
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final tv = _tv;
      if (tv) _cellFocus[0].requestFocus();
      final storage = context.read<StorageService>();
      if (storage.getMultiviewHideTips()) {
        debugPrint(
            'DesktopMultiview: tip not shown (Don\'t show again is set)');
      } else {
        debugPrint('DesktopMultiview: tip shown (${tv ? 'remote' : 'mouse'})');
        final shown = Stopwatch()..start();
        await showMultiviewTips(context);
        debugPrint('DesktopMultiview: tip dismissed after '
            '${shown.elapsedMilliseconds} ms, Don\'t show again '
            '${storage.getMultiviewHideTips() ? 'ticked' : 'not ticked'}');
      }
      if (mounted && tv) _cellFocus[0].requestFocus();
      if (mounted && initial.isEmpty) await _presetsOnOpen();
    });
    if (initial.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_openInitial(initial));
      });
    }
  }

  /// The longest a screen of [DesktopMultiviewScreen.initialChannels] or a
  /// preset waits for the one before it to show a picture ([_openOneByOne]).
  static const _openGap = Duration(seconds: 4);

  /// Bumped by each [_openOneByOne]: an older one still connecting its
  /// screens stops (a preset picked while the last one was opening).
  int _openRun = 0;

  /// The channels Multiview opened with, one screen each in order.
  Future<void> _openInitial(List<Channel> channels) =>
      _openOneByOne([for (final (i, channel) in channels.indexed) (i, channel)],
          what: 'open');

  /// [screens] (place, channel) one at a time like Android's: the next
  /// screen connects once the one before shows a picture (at most
  /// [_openGap]), as a 1-connection account or a weak device (Apple TV)
  /// chokes on several streams opening together. A screen the viewer filled
  /// meanwhile, or that is no longer on show, is skipped. [what] = `open`
  /// (Multiview's first channels: screen 1 always takes its channel) or
  /// `preset`.
  ///
  /// Send log: one `DesktopMultiview: screen i/n ...` line per screen when
  /// it connects (ms since Multiview started opening them) and one when its
  /// first picture came, it timed out or it closed first (ms since it
  /// connected); the last screen's wait is watched without holding anything.
  Future<void> _openOneByOne(List<(int, Channel)> screens,
      {required String what}) async {
    final run = ++_openRun;
    final opening = Stopwatch()..start();
    final n = screens.length;
    for (final (k, (i, channel)) in screens.indexed) {
      if (!mounted) return;
      final screen = '${k + 1}/$n';
      if (run != _openRun) {
        debugPrint('DesktopMultiview: $what stopped before screen $screen: '
            'a newer one started');
        return;
      }
      if ((what != 'open' || i > 0) && _cells[i].channel != null) {
        debugPrint('DesktopMultiview: screen $screen skipped: the viewer '
            'filled it (${_cells[i].channel!.name})');
        continue;
      }
      if (i > 0 && i >= _placesShown) {
        debugPrint('DesktopMultiview: screen $screen skipped: not on show '
            '(${_layout.name}, $_placesShown screen(s))');
        continue;
      }
      debugPrint('DesktopMultiview: screen $screen ($what, place ${i + 1}) '
          'connecting at +${opening.elapsedMilliseconds} ms: ${channel.name}'
          '${i == _activeCell ? ' (sound)' : ''}');
      final player = _assign(i, channel);
      final picture = _firstPicture(screen, player, last: k == n - 1);
      if (k < n - 1) {
        await picture;
      } else {
        unawaited(picture);
      }
    }
  }

  /// [player]'s first picture, at most [_openGap], logged as [screen]'s
  /// (once: the first frame size only, never every change).
  static Future<void> _firstPicture(String screen, Player player,
      {required bool last}) async {
    final waited = Stopwatch()..start();
    String result;
    if ((player.state.width ?? 0) > 0) {
      result = 'first picture at once '
          '(${player.state.width}x${player.state.height ?? 0})';
    } else {
      try {
        final width = await player.stream.width
            .firstWhere((w) => (w ?? 0) > 0)
            .timeout(_openGap);
        result = 'first picture after ${waited.elapsedMilliseconds} ms '
            '(${width}x${player.state.height ?? 0})';
      } on TimeoutException {
        result = 'no picture in ${_openGap.inMilliseconds} ms (timeout)'
            '${last ? '' : ', the next screen connects now'}';
      } catch (_) {
        // The screen closed (Remove, Change channel, Back) first.
        result = 'closed before a picture '
            '(${waited.elapsedMilliseconds} ms)';
      }
    }
    debugPrint('DesktopMultiview: screen $screen $result');
  }

  /// Opened empty: the saved presets first (Back = empty screens).
  Future<void> _presetsOnOpen() async {
    if (MultiviewPresets.read(context.read<StorageService>()).isEmpty) return;
    await _openPresets();
  }

  /// Screens a preset can hold here: equal screens on a remote = the
  /// [_slots] on show; a computer's 2, 4 or 9 places; 1 + 3 and picture in
  /// picture = all four places.
  int get _placesShown => _bigLayout
      ? _cellCount
      : _tv
          ? math.min(_slots, _cellCount)
          : _layout == DesktopMultiviewLayout.dual
              ? 2
              : _cellCount;

  /// Header > Presets: the viewer's saved screens (`showMultiviewPresets`).
  Future<void> _openPresets() async {
    final preset = await showMultiviewPresets(context,
        now: (
          channels: [
            for (var i = 0; i < _placesShown; i++) _cells[i].channel,
          ],
          main: _main,
          pip: _pip,
          audio: _activeCell,
        ),
        nine: _nine);
    if (preset == null || !mounted) {
      if (mounted && _tv) _cellFocus[_activeCell].requestFocus();
      return;
    }
    _openPreset(preset);
  }

  /// Puts [preset]'s channels on the screens. A channel already playing
  /// keeps its player (it moves to its place, nothing reconnects); the
  /// others close before the new ones open.
  void _openPreset(MultiviewPreset preset) {
    final found = MultiviewPresets.resolve(preset,
        context.read<PlaylistManager>().visibleChannels(category: 'tv'));
    tellMissingPresetChannels(context, found.missing, preset.count);
    final main = preset.main;
    final pip = preset.pip;
    final nine = preset.nine && !main && !pip;
    final places = nine ? _nineCap : multiviewLayoutScreens;
    final soundChannel = preset.audio < found.channels.length
        ? found.channels[preset.audio]
        : null;
    final List<Channel?> wanted = main || pip
        ? found.channels.take(places).toList()
        : found.channels.whereType<Channel>().take(places).toList();
    if (nine && found.channels.whereType<Channel>().length > places) {
      debugPrint('MultiviewPresets: "${preset.name}" has '
          '${found.channels.whereType<Channel>().length} screens, the first '
          '$places open here: '
          '${desktopNineScreensWhy(apple: isAppleTv || isIosTarget)}');
    }
    if (wanted.every((c) => c == null)) return;
    var sound = soundChannel == null ? -1 : wanted.indexOf(soundChannel);
    if (sound < 0) sound = wanted.indexWhere((c) => c != null);
    debugPrint('MultiviewPresets: opening "${preset.name}" '
        '(${nine ? '9 screens' : pip ? 'picture in picture' : main ? '1 + 3' : 'equal'}, '
        '${wanted.whereType<Channel>().length} '
        'of ${preset.count} found)');
    final playing = <String, _MultiviewCell>{
      for (final c in _cells)
        if (c.channel != null && c.player != null) c.channel!.id: c,
    };
    final placed = List<_MultiviewCell?>.generate(
        multiviewMaxScreens,
        (i) => i < wanted.length && wanted[i] != null
            ? playing.remove(wanted[i]!.id)
            : null);
    final layout = pip
        ? DesktopMultiviewLayout.pip
        : main
            ? DesktopMultiviewLayout.main
            : nine
                ? DesktopMultiviewLayout.nine
                : _tv || wanted.length > 2
                    ? DesktopMultiviewLayout.quad
                    : DesktopMultiviewLayout.dual;
    setState(() {
      _swapMode = false;
      _enlarged = null;
      _fullscreen = null;
      _layout = layout;
      _pipPicking = null;
      _slots =
          main || pip ? multiviewLayoutScreens : math.max(1, wanted.length);
      for (var i = 0; i < multiviewMaxScreens; i++) {
        _cells[i] = placed[i] ?? _MultiviewCell();
      }
      _activeCell = sound;
    });
    for (final cell in playing.values) {
      cell.completedSubscription?.cancel();
      DesktopLiveRecovery.disposePlayer(cell.player);
    }
    final storage = context.read<StorageService>();
    unawaited(storage.setMultiviewMain(main && !pip));
    unawaited(storage.setMultiviewPip(pip));
    unawaited(storage.setMultiviewNine(nine));
    if (!main && !pip && !nine) {
      unawaited(storage
          .setMultiviewQuad(!_tv && layout == DesktopMultiviewLayout.quad));
    }
    for (var i = 0; i < multiviewMaxScreens; i++) {
      _cells[i].player?.setVolume(i == sound ? 100 : 0);
    }
    // The screens the preset adds connect one by one (a channel it kept
    // plays on); Android's preset waits for each screen the same way.
    unawaited(_openOneByOne([
      for (var i = 0; i < wanted.length; i++)
        if (wanted[i] case final channel? when _cells[i].channel == null)
          (i, channel),
    ], what: 'preset'));
    if (_tv) _cellFocus[sound].requestFocus();
    if (nine) unawaited(showNineScreensNotice(context));
  }

  void _revealHeader({bool focus = false}) {
    _headerTimer?.cancel();
    if (!_headerShown) setState(() => _headerShown = true);
    if (focus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _headerFirst.requestFocus();
      });
    } else {
      _hideHeaderSoon(const Duration(seconds: 4));
    }
  }

  void _hideHeaderSoon([Duration after = const Duration(milliseconds: 1500)]) {
    _headerTimer?.cancel();
    _headerTimer = Timer(after, () {
      if (mounted && !_headerScope.hasFocus && _headerShown) {
        setState(() => _headerShown = false);
      }
    });
  }

  void _onHeaderFocus() {
    if (_headerScope.hasFocus) {
      _headerTimer?.cancel();
    } else {
      _hideHeaderSoon();
    }
  }

  /// Equal screens -> 1 + 3 -> picture in picture -> 9 screens -> equal
  /// screens (remembered), Android's cycle. 1 + 3 and picture in picture
  /// keep the 4 places; to equal screens or 9 screens the playing screens
  /// move to the front (nothing reconnects). Leaving 9 screens with more
  /// than 4 playing keeps the first 4 (the one with the sound among them).
  void _tvNextLayout() {
    final main = !_main && !_pip && !_nine;
    final pip = _main;
    final nine = _pip;
    final closed = _nine && !nine ? _fitFour() : 0;
    setState(() {
      _swapMode = false;
      _enlarged = null;
      _pipPicking = null;
      if (main || pip) {
        _layout =
            pip ? DesktopMultiviewLayout.pip : DesktopMultiviewLayout.main;
        _slots = multiviewLayoutScreens;
      } else {
        _layout =
            nine ? DesktopMultiviewLayout.nine : DesktopMultiviewLayout.quad;
        _compactScreens();
        _slots = math.max(1, _cells.where((c) => c.channel != null).length);
      }
    });
    final storage = context.read<StorageService>();
    unawaited(storage.setMultiviewMain(main));
    unawaited(storage.setMultiviewPip(pip));
    unawaited(storage.setMultiviewNine(nine));
    unawaited(storage.setMultiviewQuad(false));
    debugPrint('DesktopMultiview: layout '
        '${nine ? '9 screens' : pip ? 'picture in picture' : main ? '1 + 3' : 'equal'}'
        '${nine ? ' (${desktopNineScreensWhy(apple: isAppleTv || isIosTarget)})' : ''}'
        '${closed == 0 ? '' : ' ($closed screen(s) closed)'}');
    _tellClosed(closed);
    // The remote stays on the layout button (the next press goes on round).
    if (nine) unawaited(showNineScreensNotice(context));
  }

  /// The playing screens to the front in their order, the empty ones
  /// after; the sound stays with its screen. Call inside setState.
  void _compactScreens() {
    final active = _cells[_activeCell];
    final order = [
      for (final c in _cells)
        if (c.channel != null) c,
      for (final c in _cells)
        if (c.channel == null) c,
    ];
    for (var i = 0; i < multiviewMaxScreens; i++) {
      _cells[i] = order[i];
    }
    final a = _cells.indexOf(active);
    _activeCell = a < 0 || _cells[a].channel == null ? 0 : a;
  }

  /// Leaving 9 screens: at most [multiviewLayoutScreens] keep playing, the
  /// first ones with the one with the sound among them (Android's); the
  /// others close (their players and connections go). Moves the kept ones
  /// to the front. Returns how many closed.
  int _fitFour() {
    final playing = [
      for (var i = 0; i < multiviewMaxScreens; i++)
        if (_cells[i].channel != null) i
    ];
    var closed = 0;
    if (playing.length > multiviewLayoutScreens) {
      final keep = playing.take(multiviewLayoutScreens).toList();
      if (!keep.contains(_activeCell) && _cells[_activeCell].channel != null) {
        keep[multiviewLayoutScreens - 1] = _activeCell;
      }
      for (final i in playing) {
        if (keep.contains(i)) continue;
        _cells[i].completedSubscription?.cancel();
        DesktopLiveRecovery.disposePlayer(_cells[i].player);
        _cells[i] = _MultiviewCell();
        closed++;
      }
    }
    _compactScreens();
    return closed;
  }

  void _tellClosed(int closed) {
    if (closed == 0 || !mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
        duration: const Duration(seconds: 5),
        content: Text(
            tr('Only 4 screens fit this layout: the others were closed.'))));
  }

  /// Picture in picture's Add screen: picks a channel for the first free
  /// place (the big one when empty, else a small one); the place shows while
  /// the picker is open and goes again when nothing was picked.
  Future<void> _addPipScreen() async {
    final index = _cells.indexWhere((c) => c.channel == null);
    if (index < 0) return;
    setState(() => _pipPicking = index);
    _cellFocus[index].requestFocus();
    await (_tv ? _tvOpenPicker(index) : _openPicker(index));
    if (!mounted) return;
    setState(() => _pipPicking = null);
    if (_cells[index].channel == null) _cellFocus[0].requestFocus();
  }

  /// Add screen: a new empty screen, focused, with the live guide open.
  /// Backing out of the guide takes the empty screen away again.
  Future<void> _tvAddScreen() async {
    if (_slots >= _cellCount) return;
    final index = _slots;
    setState(() => _slots++);
    _cellFocus[index].requestFocus();
    await _tvOpenPicker(index);
    if (!mounted || _cells[index].channel != null) return;
    if (_slots == index + 1) setState(() => _slots--);
    _cellFocus[math.max(0, index - 1)].requestFocus();
  }

  /// Remove screen: closes it, the later screens move up one place (their
  /// streams keep playing).
  void _tvRemoveScreen(int index) {
    final removed = _cells[index];
    removed.completedSubscription?.cancel();
    DesktopLiveRecovery.disposePlayer(removed.player);
    if (_bigLayout) {
      setState(() {
        _cells[index] = _MultiviewCell();
        _swapMode = false;
        if (_fullscreen == index) _fullscreen = null;
      });
      // Picture in picture: no empty full screen under the small ones.
      if (_pip && index == 0) {
        if (_pipShown.firstOrNull case final next?) _moveToMain(next);
      } else if (_pip) {
        _cellFocus[0].requestFocus();
      }
      return;
    }
    final wasActive = index == _activeCell;
    setState(() {
      for (var j = index; j < _slots - 1; j++) {
        _cells[j] = _cells[j + 1];
      }
      _cells[_slots - 1] = _MultiviewCell();
      if (_slots > 1) _slots--;
      if (_activeCell > index) _activeCell--;
      if (_activeCell >= _slots) _activeCell = _slots - 1;
      final e = _enlarged;
      _enlarged = e == null || e == index
          ? null
          : e > index
              ? e - 1
              : e;
      if (_fullscreen == index) _fullscreen = null;
      if (_slots < 2) _enlarged = null;
    });
    final focus = math.min(index, _slots - 1);
    _cellFocus[focus].requestFocus();
    if (wasActive) _setActive(focus);
  }

  void _tvToggleEnlarge(int index) {
    if (_slots < 2 || _fullscreen != null || _bigLayout || _nine) return;
    setState(() => _enlarged = _enlarged == index ? null : index);
  }

  void _tvEnterFullscreen(int index) {
    if (_cells[index].channel == null) return;
    _setActive(index);
    _barTimer?.cancel();
    setState(() {
      _fullscreen = index;
      _barShown = false;
    });
    _hideHeaderSoon(Duration.zero);
    // Computers / iPhone: the full-screen view takes this screen's focus
    // stop (the grid isn't built), so the keyboard's Down / Esc reach it.
    if (!_tv) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _fullscreen == index) _cellFocus[index].requestFocus();
      });
    }
  }

  void _tvExitFullscreen() {
    final index = _fullscreen;
    if (index == null) return;
    _barTimer?.cancel();
    setState(() {
      _fullscreen = null;
      _barShown = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _cellFocus[index].requestFocus();
    });
  }

  static bool _isPlayPauseKey(LogicalKeyboardKey key) =>
      key == LogicalKeyboardKey.mediaPlayPause ||
      key == LogicalKeyboardKey.mediaPlay ||
      key == LogicalKeyboardKey.mediaPause;

  /// Full screen: the bar. [focus] = the remote / keyboard on its first
  /// button (a mouse leaves focus where it is).
  void _showBar({bool focus = true}) {
    if (_fullscreen == null) return;
    if (!_barShown) setState(() => _barShown = true);
    _armBarTimer();
    if (focus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _barShown) _barFirst.requestFocus();
      });
    }
  }

  void _armBarTimer() {
    _barTimer?.cancel();
    if (_barBusy || _barHovered) return;
    _barTimer = Timer(_barIdle, _hideBar);
  }

  void _hideBar() {
    _barTimer?.cancel();
    _barHovered = false;
    if (!_barShown || !mounted) return;
    final hadFocus = _barScope.hasFocus;
    setState(() => _barShown = false);
    final index = _fullscreen;
    if (index != null && hadFocus) _cellFocus[index].requestFocus();
  }

  /// Keys on the bar: any of them keeps it up, Up closes it.
  KeyEventResult _onBarKey(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    _armBarTimer();
    final index = _fullscreen;
    if (e is KeyDownEvent && index != null) {
      if (e.logicalKey == LogicalKeyboardKey.arrowUp) {
        HeldKeySwallow.restOfPress(e.logicalKey);
        _hideBar();
        return KeyEventResult.handled;
      }
      if (_isPlayPauseKey(e.logicalKey)) {
        _togglePause(index);
        return KeyEventResult.handled;
      }
      // In the bar only the remote's Rewind / Fast forward skip: on a
      // computer Left / Right seeked there too, so the bar's buttons past
      // Play / Pause could only be reached with Tab or the mouse.
      if ((e.logicalKey == LogicalKeyboardKey.mediaRewind ||
              e.logicalKey == LogicalKeyboardKey.mediaFastForward) &&
          _skipKey(index, e.logicalKey)) {
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  /// Full screen, focus on the screen (not the bar): Down = the bar, the
  /// remote's Play / Pause and Rewind / Fast forward act on this screen.
  KeyEventResult _onFullscreenKey(KeyEvent e) {
    final full = _fullscreen;
    if (full == null ||
        _swapMode ||
        _panelFor != null ||
        _barScope.hasFocus ||
        e is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final key = e.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _showBar();
      return KeyEventResult.handled;
    }
    if (_isPlayPauseKey(key) || (!_tv && key == LogicalKeyboardKey.space)) {
      _togglePause(full);
      return KeyEventResult.handled;
    }
    if (_skipKey(full, key)) return KeyEventResult.handled;
    return KeyEventResult.ignored;
  }

  /// Rewind / Fast forward (a keyboard's Left / Right on a computer) on a
  /// screen that can seek.
  bool _skipKey(int index, LogicalKeyboardKey key) {
    final back = key == LogicalKeyboardKey.mediaRewind ||
        (!_tv && key == LogicalKeyboardKey.arrowLeft);
    final ahead = key == LogicalKeyboardKey.mediaFastForward ||
        (!_tv && key == LogicalKeyboardKey.arrowRight);
    if (!back && !ahead) return false;
    if (!_canSkip(index)) return false;
    unawaited(_skip(index, back ? -SkipStep.tap : SkipStep.tap));
    return true;
  }

  /// Skips: a movie / recording seeks. A live screen doesn't (Live pause &
  /// rewind is the Android player's own copy; mpv has none yet).
  bool _canSkip(int index) {
    final cell = _cells[index];
    return cell.player != null &&
        cell.channel != null &&
        !cell.channel!.isLive &&
        cell.player!.state.duration > Duration.zero;
  }

  Future<void> _skip(int index, Duration by) async {
    final player = _cells[index].player;
    if (player == null) return;
    final state = player.state;
    var to = state.position + by;
    if (to < Duration.zero) to = Duration.zero;
    if (state.duration > Duration.zero && to > state.duration) {
      to = state.duration;
    }
    await player.seek(to);
  }

  /// A bar button's menu: the bar stays up while it's open.
  Future<T?> _barMenu<T>(Future<T?> Function() open) async {
    _barBusy = true;
    _barTimer?.cancel();
    try {
      return await open();
    } finally {
      _barBusy = false;
      if (mounted) _armBarTimer();
    }
  }

  Future<void> _pickBarAudio(int index) async {
    final player = _cells[index].player;
    if (player == null) return;
    final tracks = DesktopAudio.tracksOf(player);
    final current = player.state.track.audio.id;
    final picked = await _barMenu(() => showRollDownMenu<int>(
          context,
          anchor: null,
          title: tr('Audio track'),
          items: [
            for (final (i, t) in tracks.indexed)
              RollDownMenuItem(
                value: i,
                icon: t.id == current
                    ? Icons.check_circle
                    : Icons.circle_outlined,
                label: DesktopAudio.label(t, i),
                selected: t.id == current,
              ),
          ],
        ));
    if (picked == null || !mounted || _cells[index].player != player) return;
    await player.setAudioTrack(tracks[picked]);
    if (mounted) setState(() {});
  }

  Future<void> _pickBarSubtitles(int index) async {
    final player = _cells[index].player;
    if (player == null) return;
    final tracks = DesktopSubtitles.embedded(player);
    final current = player.state.track.subtitle.id;
    final none = !tracks.any((t) => t.id == current);
    final picked = await _barMenu(() => showRollDownMenu<int>(
          context,
          anchor: null,
          title: tr('Subtitles'),
          items: [
            RollDownMenuItem(
                value: -1,
                icon: none ? Icons.check_circle : Icons.circle_outlined,
                label: tr('Off'),
                selected: none),
            for (final (i, t) in tracks.indexed)
              RollDownMenuItem(
                value: i,
                icon: t.id == current
                    ? Icons.check_circle
                    : Icons.circle_outlined,
                label: () {
                  final name = audioTrackName(t.title, t.language);
                  return name.isNotEmpty ? name : '${i + 1}';
                }(),
                selected: t.id == current,
              ),
          ],
        ));
    if (picked == null || !mounted || _cells[index].player != player) return;
    await player
        .setSubtitleTrack(picked < 0 ? SubtitleTrack.no() : tracks[picked]);
    if (mounted) setState(() {});
  }

  /// The full-screen screen's bar (Android's look): its name, what's on /
  /// where a movie is, and its buttons.
  Widget _buildFullscreenBar(int index) {
    final cell = _cells[index];
    final channel = cell.channel;
    final player = cell.player;
    if (channel == null || player == null) return const SizedBox.shrink();
    final live = channel.isLive;
    final now = live
        ? context.read<EpgService>().getCurrentProgram(channel.epgId)?.title
        : null;
    final buttons = <Widget>[
      StreamBuilder<bool>(
        stream: player.stream.playing,
        initialData: player.state.playing,
        builder: (context, snap) {
          final playing = snap.data ?? false;
          return MultiviewBarButton(
            focusNode: _barFirst,
            icon: Icon(playing ? Icons.pause : Icons.play_arrow),
            label: playing ? tr('Pause') : tr('Play'),
            onPressed: () => _togglePause(index),
          );
        },
      ),
      if (_canSkip(index)) ...[
        MultiviewBarButton(
          icon: const SkipIcon(forward: false),
          label: tr('Back {seconds} s', {'seconds': '${SkipStep.seconds}'}),
          onPressed: () => _skip(index, -SkipStep.tap),
        ),
        MultiviewBarButton(
          icon: const SkipIcon(forward: true),
          label: tr('Ahead {seconds} s', {'seconds': '${SkipStep.seconds}'}),
          onPressed: () => _skip(index, SkipStep.tap),
        ),
      ],
      if (DesktopAudio.tracksOf(player).length > 1)
        MultiviewBarButton(
          icon: const Icon(Icons.multitrack_audio),
          label: tr('Audio track'),
          onPressed: () => _pickBarAudio(index),
        ),
      if (DesktopSubtitles.embedded(player).isNotEmpty)
        MultiviewBarButton(
          icon: const Icon(Icons.closed_caption_outlined),
          label: tr('Subtitles'),
          onPressed: () => _pickBarSubtitles(index),
        ),
      if (live)
        MultiviewBarButton(
          icon: const Icon(Icons.layers_outlined),
          label: tr('Stream sources'),
          onPressed: () {
            _hideBar();
            unawaited(_openSources(index));
          },
        ),
      MultiviewBarButton(
        icon: const Icon(Icons.refresh),
        label: tr('Reload'),
        onPressed: () => _reload(index),
      ),
      MultiviewBarButton(
        icon: const Icon(Icons.fullscreen_exit),
        label: tr('Exit full screen'),
        onPressed: _tvExitFullscreen,
      ),
    ];
    return MouseRegion(
      // The mouse resting on the bar keeps it up.
      onEnter: (_) {
        _barHovered = true;
        _barTimer?.cancel();
      },
      onExit: (_) {
        _barHovered = false;
        _armBarTimer();
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(32, 48, 32, 20),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Color(0xE6000000), Color(0x00000000)],
          ),
        ),
        child: LayoutBuilder(builder: (context, box) {
          final info = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(channel.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
              if (now != null)
                Text(now,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 13)),
              if (!live)
                StreamBuilder<Duration>(
                  stream: player.stream.position,
                  initialData: player.state.position,
                  builder: (context, snap) => Text(
                      '${_clock(snap.data ?? Duration.zero)} / '
                      '${_clock(player.state.duration)}',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 13)),
                ),
            ],
          );
          // A narrow window (an iPhone): the buttons under the name, sideways
          // scroll when they still don't fit.
          final narrow = box.maxWidth < buttons.length * 76 + 240;
          final strip = Row(mainAxisSize: MainAxisSize.min, children: buttons);
          final row = FocusScope(
            node: _barScope,
            child: Focus(
              // Listen-only (see the screen's Focus).
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: _onBarKey,
              child: narrow
                  ? SingleChildScrollView(
                      scrollDirection: Axis.horizontal, child: strip)
                  : strip,
            ),
          );
          if (narrow) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [info, const SizedBox(height: 8), row],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: info),
              const SizedBox(width: 16),
              row,
            ],
          );
        }),
      ),
    );
  }

  static String _clock(Duration d) {
    final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
  }

  /// The bar over the full-screen screen (both layouts).
  Widget _fullscreenBarLayer() {
    final index = _fullscreen;
    if (index == null) return const SizedBox.shrink();
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: IgnorePointer(
        ignoring: !_barShown,
        child: AnimatedSlide(
          offset: _barShown ? Offset.zero : const Offset(0, 1),
          duration: const Duration(milliseconds: 200),
          child: AnimatedOpacity(
            opacity: _barShown ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: ExcludeFocus(
              excluding: !_barShown,
              child: _buildFullscreenBar(index),
            ),
          ),
        ),
      ),
    );
  }

  /// Computers / iPhone: the full-screen screen over the whole window, with
  /// its bar. A double click (or Esc / Back) leaves full screen.
  Widget _buildFullTile(int index) {
    final cell = _cells[index];
    final controller = cell.controller;
    final prefs = context.read<AppPreferences>();
    return Focus(
      focusNode: _cellFocus[index],
      autofocus: true,
      child: MouseRegion(
        onHover: (_) => _showBar(focus: false),
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _barShown ? _hideBar() : _showBar(focus: false),
                onDoubleTap: _tvExitFullscreen,
                child: ColoredBox(
                  color: Colors.black,
                  child: controller == null
                      ? const SizedBox.shrink()
                      : Center(
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Video(
                                key: ObjectKey(controller),
                                controller: controller,
                                controls: NoVideoControls,
                                pauseUponEnteringBackgroundMode:
                                    mediaKitPausesInBackground,
                                subtitleViewConfiguration:
                                    SubtitleViewConfiguration(
                                        style: prefs.subtitleStyle.mediaKit(),
                                        textScaler: TextScaler.linear(
                                            prefs.subtitleScale))),
                          ),
                        ),
                ),
              ),
            ),
            _fullscreenBarLayer(),
            if (_streamInfo(index, full: true) case final info?)
              Positioned.fill(key: const ValueKey('stream-info'), child: info),
          ],
        ),
      ),
    );
  }

  /// Multiview's Stream info (AMD, Discord suggestion, 2026-12-06): the
  /// Data pool overlay's lines on every screen, each with its own player's
  /// numbers (Android: `MultiviewScreen._streamInfo`). Set in build.
  MultiviewInfoLook? _info;

  void _toggleStreamInfo() {
    final prefs = context.read<AppPreferences?>();
    if (prefs == null) return;
    final on = !prefs.dataOverlayMultiview;
    prefs.setDataOverlayMultiview(on);
    debugPrint('DesktopMultiview: stream info ${on ? 'on' : 'off'}'
        '${on && prefs.dataOverlayItems.isEmpty ? ' (no line ticked)' : ''}');
  }

  /// Stream info over screen [index]; null = off or nothing playing there.
  Widget? _streamInfo(int index, {bool full = false}) {
    final info = _info;
    final cell = _cells[index];
    final player = cell.player;
    final channel = cell.channel;
    if (info == null || player == null || channel == null) return null;
    return MultiviewStreamInfo(
      corner: info.corner,
      // A full screen's bar: the box stays above it.
      bottomInset: full && _barShown ? MultiviewStreamInfo.barLift : 0,
      builder: (fontSize) => DesktopDataPoolOverlay(
          player: player,
          items: info.items,
          transparency: info.transparency,
          size: info.size,
          fontSize: fontSize,
          onDemand: !channel.isLive),
    );
  }

  void _togglePause(int index) {
    final player = _cells[index].player;
    if (player == null) return;
    unawaited(player.state.playing ? player.pause() : player.play());
  }

  /// OK on an empty screen, Change channel, Add screen: the live guide over
  /// the left of the screens (they keep playing), Android's picker.
  Future<void> _tvOpenPicker(int index) async {
    if (_panelFor != null) return;
    final chosen = await _pickFromGuide(index);
    if (chosen == null || !mounted) return;
    _assign(index, chosen);
    // The sound follows the selected screen.
    if (_cellFocus[index].hasFocus) _setActive(index);
  }

  Future<Channel?> _pickFromGuide(int index) {
    _panelPick?.complete(null);
    final done = Completer<Channel?>();
    _panelPick = done;
    // The header goes with it (Add screen / Change channel from it): its
    // focus listener never heard the guide take the focus, and it stayed
    // over the guide's titles (Apple TV tour, +921).
    _headerTimer?.cancel();
    setState(() {
      _panelFor = index;
      _headerShown = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final panel = _panelKey.currentState;
      if (!mounted || panel == null) return;
      panel.focusGroups();
      panel.openGuide();
    });
    return done.future;
  }

  void _closePanel([Channel? picked]) {
    final index = _panelFor;
    final done = _panelPick;
    _panelPick = null;
    setState(() => _panelFor = null);
    if (done != null && !done.isCompleted) done.complete(picked);
    if (index != null) _cellFocus[index].requestFocus();
  }

  /// The live guide's game groups: Sports Trak's live games with a channel.
  Future<List<LivePanelGame>> _panelLiveGames() async {
    final games = await MultiviewSports.liveGames(
      storage: context.read<StorageService>(),
      playlist: context.read<PlaylistManager>(),
      epg: context.read<EpgService>(),
    );
    return [
      for (final g in games)
        (
          id: g.game.id,
          title: g.game.title,
          note: trSports(g.game.statusText),
          channels: [for (final m in g.matches) m.channel],
        ),
    ];
  }

  /// OK on a playing screen: Android's menu in the screen's top right.
  Future<void> _tvCellMenu(int index) async {
    final cell = _cells[index];
    if (cell.channel == null || _menuOpen) return;
    _menuOpen = true;
    try {
      final rect = rollDownAnchorOf(_cellFocus[index].context);
      const width = 280.0;
      final anchor = rect == null
          ? null
          : Rect.fromLTWH(math.max(rect.left + 8, rect.right - width - 8),
              rect.top, width, 0);
      final playing = cell.player?.state.playing ?? false;
      final full = _fullscreen == index;
      final action = await showRollDownMenu<String>(
        context,
        anchor: anchor,
        centered: false,
        width: width,
        title: cell.channel!.name,
        items: [
          if ((_pip
                  ? _cells.any((c) => c.channel == null)
                  : _slots < _cellCount) &&
              !full)
            RollDownMenuItem(
                value: 'add',
                icon: Icons.add_box_outlined,
                label: tr('Add screen')),
          RollDownMenuItem(
              value: 'search', icon: Icons.search, label: tr('Search and add')),
          RollDownMenuItem(
              value: 'change',
              icon: Icons.swap_horiz,
              label: tr('Change channel')),
          if (cell.channel!.isLive)
            RollDownMenuItem(
                value: 'sources',
                icon: Icons.layers_outlined,
                label: tr('Stream sources')),
          RollDownMenuItem(
              value: 'pause',
              icon: playing ? Icons.pause : Icons.play_arrow,
              label: playing ? tr('Pause') : tr('Play')),
          if (_bigLayout && index != 0 && !full)
            RollDownMenuItem(
                value: 'main',
                icon: Icons.open_in_full,
                label: tr('Move to the big screen')),
          if (_canSwap && !_swapMode && !full)
            RollDownMenuItem(
                value: 'swapMode',
                icon: Icons.swap_vert,
                label: tr('Swap mode')),
          if (_slots >= 2 && !full && !_bigLayout && !_nine)
            RollDownMenuItem(
                value: 'enlarge',
                icon: _enlarged == index ? Icons.grid_view : Icons.open_in_full,
                label: _enlarged == index
                    ? tr('Equal screens')
                    : tr('Enlarge screen')),
          RollDownMenuItem(
              value: 'full',
              icon: full ? Icons.fullscreen_exit : Icons.fullscreen,
              label: full ? tr('Exit full screen') : tr('Full screen')),
          multiviewInfoMenuItem(_info != null),
          RollDownMenuItem(
              value: 'reload', icon: Icons.refresh, label: tr('Reload')),
          RollDownMenuItem(
              value: 'remove', icon: Icons.close, label: tr('Remove screen')),
        ],
      );
      if (!mounted) return;
      switch (action) {
        case 'info':
          _toggleStreamInfo();
        case 'add':
          await (_pip ? _addPipScreen() : _tvAddScreen());
        case 'search':
          await _openPicker(index);
        case 'change':
          await _tvOpenPicker(index);
        case 'sources':
          await _openSources(index);
        case 'pause':
          _togglePause(index);
        case 'main':
          _moveToMain(index);
          _cellFocus[0].requestFocus();
        case 'swapMode':
          _enterSwapMode();
        case 'enlarge':
          _tvToggleEnlarge(index);
        case 'full':
          full ? _tvExitFullscreen() : _tvEnterFullscreen(index);
        case 'reload':
          _reload(index);
        case 'remove':
          _tvRemoveScreen(index);
      }
    } finally {
      _menuOpen = false;
    }
  }

  /// Back: the channel with the sound goes back to the player that opened
  /// Multiview (null when no screen plays).
  void _leave() {
    final active = _cells[_activeCell].channel ??
        _cells.map((c) => c.channel).whereType<Channel>().firstOrNull;
    // Every screen lets go of its stream now, not after the closing
    // animation (dispose): the player that opened Multiview reconnects at
    // once, and many accounts allow one connection.
    for (final cell in _cells) {
      final player = cell.player;
      if (player == null) continue;
      DesktopLiveRecovery.of(player).stop();
      unawaited(player.stop());
      // Not this device's stream any more (the guide's preview opens next
      // and the connection check counts what plays).
      forgetDesktopStream(player);
    }
    Navigator.of(context).pop(active);
  }

  bool _playing(_MultiviewCell c) => c.channel != null && c.player != null;

  bool get _canSwap => _bigLayout && _cells.where(_playing).length >= 2;

  void _enterSwapMode() {
    if (!_canSwap) return;
    // A playing screen on the big one first.
    if (!_playing(_cells[0])) _moveToMain(_cells.indexWhere(_playing));
    setState(() => _swapMode = true);
    _setSwapAudio();
    _cellFocus[0].requestFocus();
    debugPrint('DesktopMultiview: swap mode on');
  }

  void _exitSwapMode() {
    if (_swapMode) setState(() => _swapMode = false);
  }

  /// [index]'s screen onto the big one (the big one's goes where it was).
  void _moveToMain(int index) {
    if (index <= 0 || index >= _cellCount) return;
    final big = _cells[0];
    _cells[0] = _cells[index];
    _cells[index] = big;
    setState(() => _swapCount++);
    _setSwapAudio();
  }

  /// Every playing screen [step] places through the big one; empty slots
  /// stay put.
  void _rotateSwap(int step) {
    final slots = [
      for (var i = 0; i < _cellCount; i++)
        if (_playing(_cells[i])) i
    ];
    if (slots.length < 2) return;
    final moved = [for (final from in swapRotation(slots, step)) _cells[from]];
    for (var k = 0; k < slots.length; k++) {
      _cells[slots[k]] = moved[k];
    }
    setState(() => _swapCount++);
    _setSwapAudio();
  }

  /// Swap mode / 1 + 3 after a move: only the big screen plays sound.
  void _setSwapAudio() {
    _activeCell = 0;
    for (var i = 0; i < _cellCount; i++) {
      _cells[i].player?.setVolume(i == 0 ? 100 : 0);
    }
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (_onFullscreenKey(e) == KeyEventResult.handled) {
      return KeyEventResult.handled;
    }
    if (_pip &&
        !_swapMode &&
        _fullscreen == null &&
        _panelFor == null &&
        (e is KeyDownEvent || e is KeyRepeatEvent)) {
      final moved = _pipKey(e.logicalKey);
      if (moved != null) return moved;
    }
    if (_tv &&
        _nine &&
        _fullscreen == null &&
        _panelFor == null &&
        (e is KeyDownEvent || e is KeyRepeatEvent)) {
      final moved = _nineKey(e.logicalKey, repeat: e is KeyRepeatEvent);
      if (moved != null) return moved;
    }
    if (_tv &&
        !_swapMode &&
        e is KeyDownEvent &&
        e.logicalKey == LogicalKeyboardKey.arrowUp &&
        _fullscreen == null &&
        _panelFor == null) {
      final i = _cellFocus.indexWhere((n) => n.hasFocus);
      if (i < 0 || _rects[i] == null) return KeyEventResult.ignored;
      final top = _rects.whereType<Rect>().map((r) => r.top).reduce(math.min);
      if (_rects[i]!.top > top + 1) return KeyEventResult.ignored;
      _revealHeader(focus: true);
      return KeyEventResult.handled;
    }
    if (!_swapMode || e is KeyUpEvent) return KeyEventResult.ignored;
    final key = e.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowRight) {
      _rotateSwap(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowLeft) {
      _rotateSwap(-1);
      return KeyEventResult.handled;
    }
    if (e is KeyDownEvent &&
        (key == LogicalKeyboardKey.escape ||
            key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter ||
            key == LogicalKeyboardKey.select)) {
      _exitSwapMode();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// 9 screens (a remote): the arrows walk the 3x3 grid by place
  /// ([nineGridMove], Android's), not by Flutter's direction search
  /// (unreliable across many small screens, CLAUDE.md §10). Up from the top
  /// row = the header (a held Up's repeats never open it). Null = not an
  /// arrow.
  KeyEventResult? _nineKey(LogicalKeyboardKey key, {bool repeat = false}) {
    if (key != LogicalKeyboardKey.arrowUp &&
        key != LogicalKeyboardKey.arrowDown &&
        key != LogicalKeyboardKey.arrowLeft &&
        key != LogicalKeyboardKey.arrowRight) {
      return null;
    }
    final i = _cellFocus.indexWhere((n) => n.hasFocus);
    if (i < 0) return null;
    final to = nineGridMove(i, math.min(_slots, _cellCount), key);
    if (to != null) {
      _cellFocus[to].requestFocus();
    } else if (key == LogicalKeyboardKey.arrowUp && !repeat) {
      _revealHeader(focus: true);
    }
    return KeyEventResult.handled;
  }

  /// Picture in picture: the small screens sit over the big one, so the
  /// arrows find them by no direction. Right (or Down) from the big one =
  /// the small screens, the bottom one first; Up / Down among them (Up past
  /// the top one = the header on a remote); Left = the big one. Null = not
  /// handled here (Up on the big one opens the header as in every layout).
  KeyEventResult? _pipKey(LogicalKeyboardKey key) {
    final i = _cellFocus.indexWhere((n) => n.hasFocus);
    if (i < 0) return null;
    final small = [
      for (final j in _pipShown)
        if (_rects[j] != null) j
    ];
    void focus(int j) => _cellFocus[j].requestFocus();
    if (i == 0) {
      if (key == LogicalKeyboardKey.arrowRight ||
          key == LogicalKeyboardKey.arrowDown) {
        if (small.isNotEmpty) focus(small.first);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowLeft) return KeyEventResult.handled;
      return null;
    }
    final k = small.indexOf(i);
    if (k < 0) return null;
    if (key == LogicalKeyboardKey.arrowLeft) {
      focus(0);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      if (k + 1 < small.length) {
        focus(small[k + 1]);
      } else if (_tv) {
        _revealHeader(focus: true);
      } else {
        return null;
      }
    } else if (key == LogicalKeyboardKey.arrowDown) {
      if (k > 0) focus(small[k - 1]);
    } else if (key != LogicalKeyboardKey.arrowRight) {
      return null;
    }
    return KeyEventResult.handled;
  }

  void _setLayout(DesktopMultiviewLayout layout) {
    if (layout == _layout) return;
    final storage = context.read<StorageService>();
    final big = layout == DesktopMultiviewLayout.main ||
        layout == DesktopMultiviewLayout.pip;
    final nine = layout == DesktopMultiviewLayout.nine;
    unawaited(storage.setMultiviewMain(layout == DesktopMultiviewLayout.main));
    unawaited(storage.setMultiviewPip(layout == DesktopMultiviewLayout.pip));
    unawaited(storage.setMultiviewNine(nine));
    _pipPicking = null;
    if (!big) {
      if (!nine) {
        unawaited(
            storage.setMultiviewQuad(layout == DesktopMultiviewLayout.quad));
      }
      _swapMode = false;
    }
    // Out of 9 screens: the first 4 playing ones (the sound among them)
    // move to the first places, the others close.
    final closed = _nine && !nine ? _fitFour() : 0;
    if (closed > 0 || nine) {
      debugPrint('DesktopMultiview: layout ${layout.name}'
          '${nine ? ' (${desktopNineScreensWhy(apple: isAppleTv || isIosTarget)})' : ''}'
          '${closed == 0 ? '' : ' ($closed screen(s) closed)'}');
    }
    _tellClosed(closed);
    if (nine) unawaited(showNineScreensNotice(context));
    if (layout == DesktopMultiviewLayout.dual) {
      // Actually free cells 2/3's connections/decode sessions, not just
      // hide them — leaving them playing, muted, off-screen would still
      // hold a connection slot and a decoder for nothing visible.
      for (var i = 2; i < _cellCount; i++) {
        _cells[i].completedSubscription?.cancel();
        DesktopLiveRecovery.disposePlayer(_cells[i].player);
        _cells[i] = _MultiviewCell();
      }
      if (_activeCell >= 2) _activeCell = 0;
    }
    setState(() => _layout = layout);
  }

  /// Apple TV: back from the Home screen every screen opens again at live
  /// (media_kit paused them, tvOS cut their connections: [AppleTvComeback]).
  AppLifecycleListener? _comeback;

  void _onBackOnScreen(Duration away) {
    if (!mounted) return;
    debugPrint('AppleTvComeback: Multiview opened again after '
        '${away.inSeconds} s away');
    for (var i = 0; i < _cells.length; i++) {
      _reload(i);
    }
  }

  @override
  void dispose() {
    BoxInUse.multiviewOpen--;
    _comeback?.dispose();
    _headerTimer?.cancel();
    _barTimer?.cancel();
    _barScope.dispose();
    _barFirst.dispose();
    _headerScope.dispose();
    _headerFirst.dispose();
    _panelPick?.complete(null);
    _keys.dispose();
    for (final node in _cellFocus) {
      node.dispose();
    }
    for (final cell in _cells) {
      cell.completedSubscription?.cancel();
      DesktopLiveRecovery.disposePlayer(cell.player);
    }
    super.dispose();
  }

  /// [channel] on screen [index] (its old stream closes); the new player.
  /// 9 screens: a known lighter copy of it ([_nineCopy]) unless [asPicked]
  /// (a Stream sources pick stays as picked).
  Player _assign(int index, Channel channel, {bool asPicked = false}) {
    if (_nine && !asPicked) channel = _nineCopy(channel);
    final cell = _cells[index];
    cell.completedSubscription?.cancel();
    DesktopLiveRecovery.disposePlayer(cell.player);
    final player = newDesktopPlayer();
    // See DesktopPlayerScreen's identical fix for the full story —
    // reconnect_streamed=1 is necessary (not optional) to recover from a
    // genuine dropped read on a live/non-seekable stream, which is exactly
    // what reconnect_streamed governs; reconnect_on_network_error doesn't
    // cover it (that one's only for failures during the initial connect).
    // rw_timeout is what avoids reopening the *original* hang-forever bug
    // reconnect_streamed=0 was first added for: it bounds any single
    // blocked read/write (including a hanging Range-reconnect attempt on a
    // server that doesn't support it) to a fixed ceiling instead of
    // letting it hang forever, so ffmpeg's own reconnect loop can retry.
    configureDesktopStreamPlayer(player, 'multiview');
    final controller = desktopVideoController(player, tag: 'multiview');
    unawaited(openDesktopStream(player, channel)
        .then((_) => DesktopLiveRecovery.of(player).watch(channel)));
    player.setVolume(index == _activeCell ? 100 : 0);
    // Reconnects: DesktopLiveRecovery (waits, retries, copies).
    setState(() {
      cell.channel = channel;
      cell.player = player;
      cell.controller = controller;
      cell.completedSubscription = null;
    });
    return player;
  }

  /// Hold menu > Stream sources (AMD, 2026-11-29): the player's Sources
  /// list for this screen; a pick plays on this screen only and keeps the
  /// channel's name and guide (Android: `MultiviewScreen._openSources`).
  Future<void> _openSources(int index) async {
    final playing = _cells[index].channel;
    if (playing == null || !playing.isLive) return;
    final manager = context.read<PlaylistManager>();
    final (:rows, canAdd: _) = await liveSourceRows(manager, playing);
    if (!mounted || rows.isEmpty || _cells[index].channel != playing) return;
    final picked = await showLiveSourceDrawer(context,
        entries: [for (final r in rows) r.$2]);
    if (!mounted ||
        picked == null ||
        picked < 0 ||
        _cells[index].channel != playing) {
      return;
    }
    final source = rows[picked].$1;
    if (source.url == playing.url) return;
    final note = await playPickedLiveSource(
        playing,
        source,
        (s) async => _assign(
            index, playing.copyWith(url: s.url, httpHeaders: s.httpHeaders),
            asPicked: true),
        playChannel: (c) async => _assign(index, c, asPicked: true),
        reconnect: (after, _, __) async {
          await Future<void>.delayed(after);
          if (mounted && _cells[index].channel?.id == playing.id) {
            _reload(index);
          }
        });
    if (note != null && mounted) TopNotice.show(note);
    if (mounted) _cellFocus[index].requestFocus();
  }

  /// 9 screens: [channel], or a copy of it already measured at 360-720p
  /// ([PlaylistManager.measuredCopiesOf]: mpv records each live stream's
  /// size), Android's `MultiviewScreen._nineCopy`. No stream test here (a
  /// connection per copy). Its own size known at 720p or less = itself.
  Channel _nineCopy(Channel channel) {
    if (!channel.isLive) return channel;
    final pm = context.read<PlaylistManager>();
    final own = pm.measuredOf(channel)?.height;
    if (own != null && own <= 720) return channel;
    final known = [
      for (final (c, p) in pm.measuredCopiesOf(channel))
        if (p != null &&
            p.ok &&
            p.height != null &&
            p.height! >= 340 &&
            p.height! <= 720)
          (c, p.height!)
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    final pick = known.firstOrNull?.$1;
    if (pick == null) return channel;
    debugPrint('DesktopMultiview: 9 screens, ${channel.name} -> lighter copy '
        '${pick.name} (${known.first.$2}p)');
    return pick;
  }

  /// Same manual-relaunch idea as `DesktopPlayerScreen._reload`/
  /// `PlayerControls`' own Reload button — for a cell that's silently
  /// stalled (frozen frame, no error), requested directly for every
  /// multiview cell the same way.
  void _reload(int index) {
    final cell = _cells[index];
    final channel = cell.channel;
    if (channel == null) return;
    final player = cell.player;
    if (player == null) return;
    unawaited(openDesktopStream(player, channel)
        .then((_) => DesktopLiveRecovery.of(player).watch(channel)));
  }

  void _clear(int index) {
    _cells[index].completedSubscription?.cancel();
    DesktopLiveRecovery.disposePlayer(_cells[index].player);
    setState(() => _cells[index] = _MultiviewCell());
    if (!_pip) return;
    // Picture in picture: no empty full screen under the small ones; the
    // big one keeps the sound.
    if (index == 0) {
      if (_pipShown.firstOrNull case final next?) _moveToMain(next);
    } else if (_activeCell == index) {
      _setActive(0);
    }
  }

  void _setActive(int index) {
    if (_cells[index].channel == null) return;
    setState(() => _activeCell = index);
    for (var i = 0; i < _cells.length; i++) {
      _cells[i].player?.setVolume(i == _activeCell ? 100 : 0);
    }
  }

  Future<void> _openPicker(int index) async {
    final playlist = context.read<PlaylistManager>();
    final channels = playlist.visibleChannels(category: 'tv');
    final chosen = await showDialog<Channel>(
      context: context,
      builder: (_) => _ChannelPickerDialog(channels: channels),
    );
    if (chosen != null) _assign(index, chosen);
    if (mounted && _tv) _cellFocus[index].requestFocus();
  }

  /// Remote: OK on the screen with the sound. The mouse has these as
  /// buttons on the screen itself.
  Future<void> _cellMenu(int index) async {
    final channel = _cells[index].channel;
    if (channel == null) return;
    final choice = await showGlassMenu<String>(
      context: context,
      builder: (context) => GlassMenuDialog(
        title: Text(channel.name),
        children: [
          TvDialogOption(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop('change'),
            child: Text(tr('Change channel')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('reload'),
            child: Text(tr('Reload')),
          ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop('remove'),
            child: Text(tr('Remove')),
          ),
          if (_canSwap && !_swapMode)
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('swap'),
              child: Text(tr('Swap mode')),
            ),
          TvDialogOption(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Cancel')),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'change':
        await _openPicker(index);
      case 'reload':
        _reload(index);
      case 'remove':
        _clear(index);
      case 'swap':
        _enterSwapMode();
    }
    if (mounted && choice != 'change' && choice != 'swap') {
      _cellFocus[index].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    _info = watchMultiviewInfo(context);
    return PopScope(
      // Back in Swap mode ends it first; otherwise it leaves with the
      // channel that has the sound ([_leave]).
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_swapMode) {
          _exitSwapMode();
        } else if (_tv && _panelFor != null) {
          if (!(_panelKey.currentState?.back() ?? false)) _closePanel();
        } else if (_fullscreen != null && _barShown && _barScope.hasFocus) {
          _hideBar();
        } else if (_fullscreen != null) {
          _tvExitFullscreen();
        } else {
          _leave();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Focus(
          focusNode: _keys,
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _onKey,
          child: _tv
              ? SafeArea(child: _buildTv())
              : _fullscreen != null && _cells[_fullscreen!].channel != null
                  ? _buildFullTile(_fullscreen!)
                  : SafeArea(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
                            child: Row(
                              children: [
                                IconButton(
                                  tooltip: tr('Back'),
                                  icon: const Icon(Icons.arrow_back,
                                      color: Colors.white),
                                  onPressed: _leave,
                                ),
                                Text(tr('Multiview'),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(width: 8),
                                // A portrait iPhone / a narrow window: the
                                // buttons slide (Stream info overflowed).
                                Expanded(
                                    child: MultiviewHeaderStrip(
                                        buttons: [
                                      PopupMenuButton<DesktopMultiviewLayout>(
                                        tooltip: tr('Layout'),
                                        icon: const Icon(Icons.grid_view,
                                            color: Colors.white),
                                        onSelected: _setLayout,
                                        itemBuilder: (context) => [
                                          CheckedPopupMenuItem(
                                            value: DesktopMultiviewLayout.dual,
                                            checked: _layout ==
                                                DesktopMultiviewLayout.dual,
                                            child: Text(tr('2 channels')),
                                          ),
                                          CheckedPopupMenuItem(
                                            value: DesktopMultiviewLayout.quad,
                                            checked: _layout ==
                                                DesktopMultiviewLayout.quad,
                                            child: Text(tr('4 channels')),
                                          ),
                                          CheckedPopupMenuItem(
                                            value: DesktopMultiviewLayout.main,
                                            checked: _layout ==
                                                DesktopMultiviewLayout.main,
                                            child: Text(tr('1 + 3 screens')),
                                          ),
                                          CheckedPopupMenuItem(
                                            value: DesktopMultiviewLayout.pip,
                                            checked: _layout ==
                                                DesktopMultiviewLayout.pip,
                                            child:
                                                Text(tr('Picture-in-picture')),
                                          ),
                                          CheckedPopupMenuItem(
                                            value: DesktopMultiviewLayout.nine,
                                            checked: _nine,
                                            child: Text(tr('9 screens')),
                                          ),
                                        ],
                                      ),
                                      if (_pip &&
                                          _cells.any((c) => c.channel == null))
                                        TextButton.icon(
                                          icon: const Icon(
                                              Icons.add_box_outlined,
                                              color: Colors.white,
                                              size: 18),
                                          label: Text(tr('Add screen'),
                                              style: const TextStyle(
                                                  color: Colors.white)),
                                          onPressed: () =>
                                              unawaited(_addPipScreen()),
                                        ),
                                      if (_bigLayout)
                                        TextButton.icon(
                                          icon: Icon(Icons.swap_vert,
                                              color: _swapMode
                                                  ? Colors.amber
                                                  : Colors.white),
                                          label: Text(tr('Swap mode'),
                                              style: TextStyle(
                                                  color: _swapMode
                                                      ? Colors.amber
                                                      : Colors.white)),
                                          onPressed: _swapMode
                                              ? _exitSwapMode
                                              : _canSwap
                                                  ? _enterSwapMode
                                                  : null,
                                        ),
                                      TextButton.icon(
                                        icon: const Icon(
                                            Icons.bookmarks_outlined,
                                            color: Colors.white,
                                            size: 18),
                                        label: Text(tr('Presets'),
                                            style: const TextStyle(
                                                color: Colors.white)),
                                        onPressed: () =>
                                            unawaited(_openPresets()),
                                      ),
                                      if (context.read<AppPreferences?>() !=
                                          null)
                                        multiviewInfoButton(
                                            on: _info != null,
                                            onPressed: _toggleStreamInfo),
                                    ],
                                        trailing: _swapMode
                                            ? const _DesktopSwapPill()
                                            : MultiviewHeaderStrip.hint(tr(
                                                '= audio — click a channel to switch')))),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              // Stacked (Column), not side-by-side — requested
                              // directly: splitting a landscape screen into left/
                              // right halves squeezes each cell into a tall, narrow
                              // near-square, badly distorting a widescreen video's
                              // actual shape. Splitting top/bottom instead lets each
                              // cell span the full screen width, keeping something
                              // much closer to its real aspect ratio even though it's
                              // shorter.
                              // The cell *frame* (border/header/buttons) fills the
                              // whole row, same as a quad cell fills its quarter —
                              // constraining the whole frame to 16:9 (an earlier
                              // version of this fix) made dual cells look noticeably
                              // smaller than quad's. Only the video itself is aspect-
                              // constrained now (inside `_buildCell`), letterboxing
                              // within the full-size frame instead of shrinking the
                              // frame around it.
                              // Flex 13:7 instead of a flat 50/50 split when only one
                              // of the two cells actually has a channel in it — a
                              // plain even split made a single active stream look
                              // small (letterboxed within an exactly-half-height row),
                              // reported directly as needing to be "bigger by 30%".
                              // 13:7 gives the occupied row exactly 65% of the
                              // available height, i.e. 1.3x the even-split baseline —
                              // once both cells are filled they're back to equal flex
                              // (13:13) and split evenly like a normal multiview grid.
                              child: _nine
                                  ? _buildNineGrid()
                                  : _pip
                                      ? _buildPipGrid()
                                      : _layout == DesktopMultiviewLayout.main
                                          ? Row(
                                              children: [
                                                Expanded(
                                                    flex: 3,
                                                    child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(3),
                                                        child:
                                                            _DesktopSwapFlash(
                                                                swaps:
                                                                    _swapCount,
                                                                child:
                                                                    _buildCell(
                                                                        0)))),
                                                Expanded(
                                                  child: Column(
                                                    children: [
                                                      for (var i = 1;
                                                          i < _cellCount;
                                                          i++)
                                                        Expanded(
                                                            child: Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .all(3),
                                                                child:
                                                                    _buildCell(
                                                                        i))),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            )
                                          : _layout ==
                                                  DesktopMultiviewLayout.dual
                                              ? Column(
                                                  children: [
                                                    Expanded(
                                                        flex:
                                                            _cells[0].channel !=
                                                                    null
                                                                ? 13
                                                                : 7,
                                                        child: Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(3),
                                                            child:
                                                                _buildCell(0))),
                                                    Expanded(
                                                        flex:
                                                            _cells[1].channel !=
                                                                    null
                                                                ? 13
                                                                : 7,
                                                        child: Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(3),
                                                            child:
                                                                _buildCell(1))),
                                                  ],
                                                )
                                              : Column(
                                                  children: [
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          Expanded(
                                                              child: Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          3),
                                                                  child:
                                                                      _buildCell(
                                                                          0))),
                                                          Expanded(
                                                              child: Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          3),
                                                                  child:
                                                                      _buildCell(
                                                                          1))),
                                                        ],
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          Expanded(
                                                              child: Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          3),
                                                                  child:
                                                                      _buildCell(
                                                                          2))),
                                                          Expanded(
                                                              child: Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          3),
                                                                  child:
                                                                      _buildCell(
                                                                          3))),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                            ),
                          ),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }

  /// Computers / iPhone: picture in picture's places ([multiviewSlotRects]
  /// `pip`), the big screen first so the small ones are drawn over it.
  Widget _buildPipGrid() => LayoutBuilder(builder: (context, box) {
        _rects = multiviewSlotRects(box.biggest, _cellCount, pip: _pipShown);
        return Stack(
          children: [
            for (var i = 0; i < _cellCount; i++)
              if (_rects[i] != null)
                AnimatedPositioned.fromRect(
                  key: ValueKey(i),
                  rect: _rects[i]!,
                  duration: _anim,
                  curve: Curves.easeInOutCubic,
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: i == 0
                        ? _DesktopSwapFlash(
                            swaps: _swapCount, child: _buildCell(0))
                        : _buildCell(i),
                  ),
                ),
          ],
        );
      });

  /// Computers / iPhone: 9 screens' places ([multiviewSlotRects] `nine`),
  /// every place shown (an empty one: click to pick a channel).
  Widget _buildNineGrid() => LayoutBuilder(builder: (context, box) {
        _rects = multiviewSlotRects(box.biggest, _cellCount, nine: true);
        return Stack(
          children: [
            for (var i = 0; i < _cellCount; i++)
              if (_rects[i] != null)
                Positioned.fromRect(
                  key: ValueKey(i),
                  rect: _rects[i]!,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: _buildCell(i),
                  ),
                ),
          ],
        );
      });

  /// A remote: Android's Multiview (see [_slots]).
  Widget _buildTv() {
    final size = MediaQuery.sizeOf(context);
    final buttonStyle =
        multiviewHeaderButtonStyle(Theme.of(context).colorScheme.primary);
    final header = Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 12, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.92),
            Colors.black.withValues(alpha: 0.75),
            Colors.transparent,
          ],
          stops: const [0.0, 0.7, 1.0],
        ),
      ),
      child: Focus(
        // Listen-only: Down from the header goes back to the first screen.
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, e) {
          if (e is KeyDownEvent &&
              e.logicalKey == LogicalKeyboardKey.arrowDown) {
            _cellFocus[0].requestFocus();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Row(
          children: [
            IconButton(
              tooltip: tr('Back'),
              style: buttonStyle,
              focusNode: _headerFirst,
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: _leave,
            ),
            Text(tr('Multiview'),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(width: 12),
            Expanded(
                child: MultiviewHeaderStrip(
              buttons: [
                if (_fullscreen == null)
                  TextButton.icon(
                    style: buttonStyle,
                    onPressed: _tvNextLayout,
                    icon: Icon(
                        _nine
                            ? Icons.apps
                            : _pip
                                ? Icons.picture_in_picture_alt
                                : _main
                                    ? Icons.view_quilt
                                    : Icons.grid_view,
                        color: Colors.white,
                        size: 18),
                    label: Text(
                        _nine
                            ? tr('9 screens')
                            : _pip
                                ? tr('Picture-in-picture')
                                : _main
                                    ? tr('1 + 3 screens')
                                    : tr('Equal screens'),
                        style: const TextStyle(color: Colors.white)),
                  ),
                if (_bigLayout && _canSwap && _fullscreen == null)
                  TextButton.icon(
                    style: buttonStyle,
                    onPressed: _enterSwapMode,
                    icon: const Icon(Icons.swap_vert,
                        color: Colors.white, size: 18),
                    label: Text(tr('Swap mode'),
                        style: const TextStyle(color: Colors.white)),
                  ),
                if (_pip &&
                    _fullscreen == null &&
                    _cells.any((c) => c.channel == null))
                  TextButton.icon(
                    style: buttonStyle,
                    onPressed: () => unawaited(_addPipScreen()),
                    icon: const Icon(Icons.add_box_outlined,
                        color: Colors.white, size: 18),
                    label: Text(tr('Add screen'),
                        style: const TextStyle(color: Colors.white)),
                  ),
                if (_slots < _cellCount && _fullscreen == null && !_bigLayout)
                  TextButton.icon(
                    style: buttonStyle,
                    onPressed: _tvAddScreen,
                    icon: const Icon(Icons.add_box_outlined,
                        color: Colors.white, size: 18),
                    label: Text(tr('Add screen'),
                        style: const TextStyle(color: Colors.white)),
                  ),
                if (_fullscreen == null)
                  TextButton.icon(
                    style: buttonStyle,
                    onPressed: () => unawaited(_openPresets()),
                    icon: const Icon(Icons.bookmarks_outlined,
                        color: Colors.white, size: 18),
                    label: Text(tr('Presets'),
                        style: const TextStyle(color: Colors.white)),
                  ),
                if (_fullscreen == null)
                  multiviewInfoButton(
                      on: _info != null,
                      onPressed: _toggleStreamInfo,
                      style: buttonStyle),
              ],
              trailing: MultiviewHeaderStrip.hint(tr(
                  '= audio follows the selected screen · OK for options · hold OK to enlarge')),
            )),
          ],
        ),
      ),
    );
    return Stack(
      children: [
        Positioned.fill(
          child: LayoutBuilder(builder: (context, box) {
            _rects = multiviewSlotRects(
                box.biggest, math.min(_slots, _cellCount),
                enlarged: _enlarged,
                fullscreen: _fullscreen,
                main: _main,
                pip: _pip ? _pipShown : null,
                nine: _nine);
            // The big / full-screen screen last, so it's painted on top.
            final top = _fullscreen ?? _enlarged;
            final order = [
              for (var i = 0; i < _cellCount; i++)
                if (i != top) i,
              if (top != null) top,
            ];
            return Stack(
              children: [
                for (final i in order)
                  if (_rects[i] != null)
                    AnimatedPositioned.fromRect(
                      key: ValueKey(i),
                      rect: _rects[i]!,
                      duration: _anim,
                      curve: Curves.easeInOutCubic,
                      child: _buildTvCell(i, full: i == _fullscreen),
                    ),
              ],
            );
          }),
        ),
        if (_fullscreen != null) _fullscreenBarLayer(),
        if (_swapMode && _rects[0] != null)
          Positioned(
            left: _rects[0]!.left,
            width: _rects[0]!.width,
            top: math.min(_rects[0]!.bottom + 8, size.height - 48),
            child: const Center(child: MultiviewSwapModePill()),
          ),
        if (_panelFor != null)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: FocusScope(
              child: SportsModeLivePanel(
                key: _panelKey,
                current: _cells[_panelFor!].channel,
                onPlay: (channel, _) async => _closePanel(channel),
                onRight: () => _panelKey.currentState?.focusGroups(),
                liveGames: _panelLiveGames,
                showConnections: true,
              ),
            ),
          ),
        // The header is hidden on purpose: a small Up arrow says it's there.
        if (!_headerShown && _fullscreen == null)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(child: Center(child: MultiviewHeaderCue())),
          ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            ignoring: !_headerShown,
            child: AnimatedSlide(
              offset: _headerShown ? Offset.zero : const Offset(0, -1),
              duration: const Duration(milliseconds: 220),
              child: ExcludeFocus(
                excluding: !_headerShown,
                child: FocusScope(node: _headerScope, child: header),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// A remote: Android's screen tile ([MultiviewCellTile]). OK: an empty
  /// screen opens the live guide, a playing one takes the sound and opens
  /// its menu. Hold OK: enlarge (1 + 3: to the big screen; the big one or a
  /// single screen: full screen).
  Widget _buildTvCell(int index, {bool full = false}) {
    final cell = _cells[index];
    void onTap() {
      if (_swapMode) {
        if (index == 0) {
          _exitSwapMode();
        } else if (_playing(cell)) {
          _moveToMain(index);
        }
        return;
      }
      if (cell.channel == null) {
        unawaited(_tvOpenPicker(index));
        return;
      }
      _setActive(index);
      unawaited(_tvCellMenu(index));
    }

    void onHold() {
      if (cell.channel == null || _swapMode) return;
      // 9 screens: no Enlarge (8 small screens in a row would be too
      // small): full screen, Android's.
      if (_nine) {
        full ? _tvExitFullscreen() : _tvEnterFullscreen(index);
        return;
      }
      if (_bigLayout) {
        if (index == 0) {
          full ? _tvExitFullscreen() : _tvEnterFullscreen(index);
        } else {
          _moveToMain(index);
          _cellFocus[0].requestFocus();
        }
        return;
      }
      if (_slots < 2) {
        full ? _tvExitFullscreen() : _tvEnterFullscreen(index);
      } else {
        _tvToggleEnlarge(index);
      }
    }

    final controller = cell.controller;
    return HoldToActivate(
      onTap: onTap,
      onHold: cell.channel == null ? null : onHold,
      child: MultiviewCellTile(
        focusNode: _cellFocus[index],
        channel: cell.channel,
        video: controller == null
            ? null
            : Video(
                // A swap moves the controller to another screen.
                key: ObjectKey(controller),
                controller: controller,
                controls: NoVideoControls,
                pauseUponEnteringBackgroundMode: mediaKitPausesInBackground,
                subtitleViewConfiguration: SubtitleViewConfiguration(
                    style:
                        context.read<AppPreferences>().subtitleStyle.mediaKit(),
                    // The viewer's size in full screen only: a screen of the
                    // grid keeps media_kit's own fit to its size (pinned, two
                    // caption lines covered a third of a 2 x 2 screen).
                    textScaler: full
                        ? TextScaler.linear(
                            context.read<AppPreferences>().subtitleScale)
                        : null)),
        active: index == _activeCell && cell.channel != null,
        onTap: onTap,
        onLongPress: cell.channel == null ? null : onHold,
        // The sound follows the selected screen (TiviMate-style).
        onFocused: () => _setActive(index),
        widthBoost: 1,
        fill: true,
        bare: full,
        alignment: Alignment.center,
        badge: _swapMode && index == 0
            ? MultiviewSwapModeBadge(swaps: _swapCount)
            : null,
        info: _streamInfo(index, full: full),
      ),
    );
  }

  Widget _buildCell(int index) {
    final cell = _cells[index];
    final active = index == _activeCell && cell.channel != null;
    // The frame shows the remote's place; a mouse needs none.
    final focused = _tv && _focusedCell == index;
    return InkWell(
      focusNode: _cellFocus[index],
      autofocus: index == 0,
      onFocusChange: (f) {
        if (f) {
          setState(() => _focusedCell = index);
        } else if (_focusedCell == index) {
          setState(() => _focusedCell = null);
        }
      },
      onTap: () {
        if (cell.channel == null) {
          _openPicker(index);
        } else if (_swapMode) {
          // A small screen moves up; the big one ends Swap mode.
          index == 0 ? _exitSwapMode() : _moveToMain(index);
        } else if (_tv && active) {
          _cellMenu(index);
        } else {
          _setActive(index);
        }
      },
      child: Container(
        // The remote's place: white, over the gold of the screen with the
        // sound (InkWell's own focus colour is drawn under the video).
        decoration: BoxDecoration(
          border: Border.all(
              color: focused
                  ? Colors.white
                  : active
                      ? Colors.amber
                      : Colors.white24,
              width: focused || active ? 3 : 1),
          borderRadius: BorderRadius.circular(8),
        ),
        clipBehavior: Clip.antiAlias,
        // The name bar fades after a few seconds (it covered the score
        // bug); it's back on a new channel, when the sound moves here, and
        // while the mouse is over the tile (its buttons live there). One
        // Stack with the picture first: the Stream info coming and going
        // never moves the picture to another parent.
        child: Stack(fit: StackFit.expand, children: [
          AutoHideOverlay(
            flashKey: (cell.channel?.id, active),
            hidden: active ? const MultiviewAudioBadge() : null,
            video: cell.controller != null
                // AspectRatio wraps only the video, not the frame around it
                // — media_kit's Video widget has no fit/letterbox option of
                // its own and otherwise just stretches to fill whatever box
                // it's handed.
                ? Center(
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Video(
                          // A swap moves the controller to another screen.
                          key: ObjectKey(cell.controller),
                          controller: cell.controller!,
                          controls: NoVideoControls,
                          pauseUponEnteringBackgroundMode:
                              mediaKitPausesInBackground),
                    ),
                  )
                : const ColoredBox(
                    color: Color(0xFF1A1A1A),
                    child: Center(
                      child: Icon(Icons.add_circle_outline,
                          color: Colors.white38, size: 40),
                    ),
                  ),
            overlay: cell.channel == null
                ? const SizedBox.shrink()
                : Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 4),
                      // Was a 2-stop gradient fading to transparent almost
                      // immediately — reported directly as barely visible
                      // against a bright/busy video frame. A mid-bar stop
                      // keeps the whole header solidly dark (not just its
                      // very top edge) before fading out underneath it, and
                      // the text itself now carries its own shadow as a
                      // second, independent line of contrast — the same
                      // "readable over anything behind it" fix already used
                      // elsewhere in this app (e.g. PosterCard's progress
                      // label) rather than relying on the backdrop alone.
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.6, 1.0],
                          colors: [
                            Colors.black.withValues(alpha: 0.92),
                            Colors.black.withValues(alpha: 0.92),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      // A remote never stops on these (they show on mouse
                      // hover): OK on the screen opens the same actions.
                      child: ExcludeFocus(
                        excluding: _tv,
                        child: Row(
                          children: [
                            if (active) ...[
                              Icon(Icons.volume_up,
                                  color: Colors.amber,
                                  size: 15,
                                  shadows: GlassBlur.shadows([
                                    const Shadow(
                                        color: Colors.black, blurRadius: 4)
                                  ])),
                              const SizedBox(width: 4),
                            ],
                            Expanded(
                              child: Text(
                                cell.channel!.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    shadows: GlassBlur.shadows([
                                      const Shadow(
                                          color: Colors.black, blurRadius: 4)
                                    ])),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.fullscreen,
                                  color: Colors.white70, size: 18),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              tooltip: tr('Full screen'),
                              onPressed: () => _tvEnterFullscreen(index),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              icon: const Icon(Icons.refresh,
                                  color: Colors.white70, size: 18),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              tooltip: tr('Reload'),
                              onPressed: () => _reload(index),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              icon: const Icon(Icons.swap_horiz,
                                  color: Colors.white70, size: 18),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              tooltip: tr('Change channel'),
                              onPressed: () => _openPicker(index),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              icon: const Icon(Icons.close,
                                  color: Colors.white70, size: 18),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              tooltip: tr('Remove'),
                              onPressed: () => _clear(index),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
          if (_streamInfo(index) case final info?) info,
        ]),
      ),
    );
  }
}

/// A plain search-and-pick list — the live channel list this draws from
/// can run into the tens of thousands across every enabled playlist (see
/// `PlaylistManager.visibleChannels`), so a simple substring filter over
/// a lazily-built `ListView` is what keeps this responsive rather than
/// anything fancier.
class _ChannelPickerDialog extends StatefulWidget {
  const _ChannelPickerDialog({required this.channels});

  final List<Channel> channels;

  @override
  State<_ChannelPickerDialog> createState() => _ChannelPickerDialogState();
}

/// The picker's quick filters: every channel, games playing now (with
/// their matched channel) and sports channels — see [MultiviewSports].
enum _PickerFilter { all, live, sports }

class _ChannelPickerDialogState extends State<_ChannelPickerDialog> {
  /// Playlist names beside each channel, with 2+ playlists shown.
  late final Map<String, String>? _playlistNames = () {
    final shown = context.read<PlaylistManager>().shownProfiles;
    return shown.length > 1 ? {for (final p in shown) p.id: p.name} : null;
  }();
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode(debugLabel: 'desktop-multiview-search');

  bool get _tv => context.read<AppPreferences?>()?.isTelevision ?? false;
  String _query = '';
  _PickerFilter _filter = _PickerFilter.all;

  /// Loaded the first time Live now is picked; null until then.
  List<LiveGameChannel>? _live;
  bool _liveLoading = false;

  Future<void> _loadLive() async {
    if (_live != null || _liveLoading) return;
    setState(() => _liveLoading = true);
    List<LiveGameChannel> live;
    try {
      live = await MultiviewSports.liveGames(
        storage: context.read<StorageService>(),
        playlist: context.read<PlaylistManager>(),
        epg: context.read<EpgService>(),
      );
    } catch (_) {
      live = const [];
    }
    if (!mounted) return;
    setState(() {
      _live = live;
      _liveLoading = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Live now: one row per game; search matches the game or its channels.
    final live = MultiviewSports.search(_live ?? const [], _query);
    final Iterable<Channel> base = switch (_filter) {
      _PickerFilter.all => widget.channels,
      _PickerFilter.live => [for (final l in live) l.channel],
      _PickerFilter.sports => widget.channels.where(MultiviewSports.isSports),
    };
    final q = _query.toLowerCase();
    final filtered = q.isEmpty || _filter == _PickerFilter.live
        ? base.toList()
        : base.where((c) => c.name.toLowerCase().contains(q)).toList();
    Widget chip(_PickerFilter f, String label, IconData icon) => ChoiceChip(
          avatar: Icon(icon, size: 18),
          label: Text(label),
          selected: _filter == f,
          onSelected: (_) {
            setState(() => _filter = f);
            if (f == _PickerFilter.live) _loadLive();
          },
        );
    return Dialog(
      backgroundColor: const Color(0xFF1A1A1A),
      child: SizedBox(
        width: 480,
        height: 560,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              // On a computer it types at once (autofocus); with a remote
              // (Apple TV) the keyboard waits for OK and the arrows pass
              // over it, and the first channel has focus instead: a
              // focused field kept the arrows for its cursor.
              child: TvTextFieldGate(
                focusNode: _searchFocus,
                builder: (context, readOnly) => TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  readOnly: readOnly,
                  autofocus: !_tv,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: tr('Search channels...'),
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(Icons.search, color: Colors.white54),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Wrap(spacing: 8, children: [
                chip(_PickerFilter.all, tr('All'), Icons.apps),
                chip(_PickerFilter.live, tr('Live now'), Icons.sports_score),
                chip(_PickerFilter.sports, tr('Sports'), Icons.sports),
              ]),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: _filter == _PickerFilter.live && _live == null
                          ? const CircularProgressIndicator()
                          : Text(
                              _filter == _PickerFilter.live
                                  ? tr(
                                      'No live games on your channels right now')
                                  : tr('No channels found'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white54)),
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final c = filtered[i];
                        final row =
                            _filter == _PickerFilter.live && i < live.length
                                ? live[i]
                                : null;
                        // Remote: the list starts focused (see the search
                        // field above).
                        final first = i == 0 && _tv;
                        if (row != null) {
                          final n = row.matches.length;
                          return GlassFocusFrame(
                              child: ListTile(
                            autofocus: first,
                            leading: const Icon(Icons.sports_score,
                                color: Colors.white54),
                            title: Text(MultiviewSports.label(row.game),
                                style: const TextStyle(color: Colors.white)),
                            subtitle: Text(
                                n > 1
                                    ? '${c.name} · ${tr('{n} channels', {
                                            'n': n
                                          })}'
                                    : c.name,
                                style: const TextStyle(color: Colors.white54)),
                            trailing: n > 1
                                ? const Icon(Icons.chevron_right,
                                    color: Colors.white54)
                                : null,
                            onTap: () async {
                              final navigator = Navigator.of(context);
                              final picked =
                                  await chooseGameChannel(context, row);
                              if (picked != null && mounted) {
                                navigator.pop(picked);
                              }
                            },
                          ));
                        }
                        return GlassFocusFrame(
                            child: ListTile(
                          autofocus: first,
                          leading: (c.logoUrl != null && c.logoUrl!.isNotEmpty)
                              ? Image.network(c.logoUrl!,
                                  width: 32,
                                  height: 32,
                                  errorBuilder: (_, __, ___) => const Icon(
                                      Icons.tv,
                                      color: Colors.white54))
                              : const Icon(Icons.tv, color: Colors.white54),
                          title: Text(c.name,
                              style: const TextStyle(color: Colors.white)),
                          // Its playlist (2+ shown) + connections in use
                          // (owner, 2026-12-02).
                          trailing: ConnectionSourceTag(
                              playlistId: c.playlistId,
                              name: _playlistNames?[c.playlistId]),
                          onTap: () => Navigator.of(context).pop(c),
                        ));
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Swap mode in the header: blinks like Android's SWAP pill.
class _DesktopSwapPill extends StatefulWidget {
  const _DesktopSwapPill();

  @override
  State<_DesktopSwapPill> createState() => _DesktopSwapPillState();
}

class _DesktopSwapPillState extends State<_DesktopSwapPill>
    with SingleTickerProviderStateMixin {
  // Focus style Quiet (FocusLook): no blink, the pill stays lit.
  late final _blink = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300), value: 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (FocusLook.of(context)) {
      _blink
        ..stop()
        ..value = 1;
    } else if (!_blink.isAnimating) {
      _blink.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.35, end: 1.0).animate(_blink),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.75),
          border: Border.all(color: Colors.amber, width: 2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.swap_vert, color: Colors.amber, size: 18),
            const SizedBox(width: 6),
            Text(tr('SWAP'),
                style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2)),
            const SizedBox(width: 10),
            Text(tr('Arrows or a click swap · Esc to finish'),
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

/// A gold flash over the big screen on every swap ([swaps] changes).
class _DesktopSwapFlash extends StatefulWidget {
  const _DesktopSwapFlash({required this.swaps, required this.child});

  final int swaps;
  final Widget child;

  @override
  State<_DesktopSwapFlash> createState() => _DesktopSwapFlashState();
}

class _DesktopSwapFlashState extends State<_DesktopSwapFlash>
    with SingleTickerProviderStateMixin {
  late final _flash = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 450), value: 1);

  @override
  void didUpdateWidget(_DesktopSwapFlash old) {
    super.didUpdateWidget(old);
    if (old.swaps != widget.swaps) _flash.forward(from: 0);
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _flash,
            builder: (context, _) => DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: Colors.amber
                        .withValues(alpha: (1 - _flash.value) * 0.9),
                    width: 4),
                color:
                    Colors.amber.withValues(alpha: (1 - _flash.value) * 0.18),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
