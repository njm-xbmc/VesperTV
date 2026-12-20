// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../utils/refined_finish.dart';
import '../../l10n/l10n.dart';
import '../../services/app_exit.dart';
import '../../services/play_on_tv/play_on_tv.dart';
import '../../services/vesper_remote/remote_client.dart';
import '../../services/vesper_remote/remote_protocol.dart';
import '../../utils/constants.dart';
import '../../widgets/baked_backdrop.dart';
import '../../widgets/remote_touch_pad.dart';
import '../../widgets/vesper_remote_parts.dart';
import 'remote_shortcut.dart';

/// The pad's size on a phone held upright (owner, 2026-12-16: the D-pad's
/// size comes first): at least ~64 % of the width, up to ~78 % (room left
/// for its switch on each side), from the room the rest leaves. Never
/// smaller to make the page fit: the page scrolls instead.
@visibleForTesting
(double, double) remotePadRange(double width, double switchRoom) {
  final most = [width * 0.78, width - 2 * switchRoom - 16, 340.0]
      .reduce((a, b) => a < b ? a : b);
  final least = (width * 0.64).clamp(0.0, most);
  return (least, most);
}

/// **Vesper Remote** on a phone (owner, 2026-12-15; dev-notes/
/// vesper-remote.md): drives VesperTV on a TV on the same Wi-Fi. At the top
/// what the TV shows now; the TV's own tabs as tiles, in its viewer's
/// order (Edit order writes that order); the keys row, the D-pad and the
/// play row. When a text field takes focus on the TV, a text box slides up
/// with the phone's keyboard (and its mic) and what's typed goes into the
/// TV's field live.
///
/// Latency first: every press goes out the moment a finger lands, its
/// haptic and ripple never wait for the TV, and the debug line under the
/// pad shows press -> TV key as measured (RemoteLatency).
class VesperRemoteScreen extends StatefulWidget {
  const VesperRemoteScreen({super.key, this.fromShortcut = false});

  /// Opened by the Vesper Remote shortcut: on a cold launch Back leaves the
  /// app (a warm exit), as nothing else was opened.
  final bool fromShortcut;

  /// Where a phone has the remote: not a TV box, an Apple TV or a computer.
  static bool get available => PlayOnTv.canSend;

  static int _open = 0;

  /// A remote page is open (a shortcut never opens a second one).
  static bool get isOpen => _open > 0;

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const VesperRemoteScreen()));

  @override
  State<VesperRemoteScreen> createState() => _VesperRemoteScreenState();
}

class _VesperRemoteScreenState extends State<VesperRemoteScreen> {
  late final VesperRemoteClient _client = PlayOnTv.instance.newRemoteClient();
  final _opened = Stopwatch()..start();
  static const _assist = MethodChannel('vespertv/assist');

  List<PlayOnTvTv> _tvs = const [];
  bool _looking = false;
  PlayOnTvTv? _tv;

  /// The TV found that needs a newer VesperTV for the remote.
  final _tooOld = <String>{};

  /// A field the viewer closed the box for (it comes back with the next).
  String? _boxClosedFor;
  bool _wakeWasOn = false;
  bool _loggedReady = false;
  int _loggedPresses = 0;
  RemoteStatus _lastStatus = RemoteStatus.idle;

  /// The app left the screen: the link is closed (a bye: the TV ends the
  /// session at once, the phone's Wi-Fi and pings rest) and made again when
  /// the app comes back. The page itself may live on in memory (Android
  /// keeps the engine after the app's window closes).
  late final AppLifecycleListener _life =
      AppLifecycleListener(onHide: _away, onShow: _back);
  bool _awayClosed = false;

  @override
  void initState() {
    super.initState();
    VesperRemoteScreen._open++;
    _life;
    _client.addListener(_changed);
    HardwareKeyboard.instance.addHandler(_volumeKeys);
    unawaited(_wake());
    unawaited(_start());
    unawaited(_loadPadKind());
  }

  /// The touch pad instead of the D-pad (this phone's choice, never synced).
  bool _touchPad = false;

  Future<void> _loadPadKind() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final on = prefs.getBool(AppConstants.keyRemoteTouchPad) ?? false;
      if (mounted && on != _touchPad) setState(() => _touchPad = on);
    } catch (_) {}
  }

  Future<void> _togglePadKind() async {
    HapticFeedback.selectionClick();
    setState(() => _touchPad = !_touchPad);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.keyRemoteTouchPad, _touchPad);
    } catch (_) {}
  }

  Future<void> _wake() async {
    // The phone's screen stays on while the remote is open; left as it
    // was when the page closes (a video playing here keeps its own).
    try {
      _wakeWasOn = await WakelockPlus.enabled;
      if (!_wakeWasOn) await WakelockPlus.enable();
    } catch (_) {}
  }

  void _away() {
    if (_client.status == RemoteStatus.idle) return;
    _awayClosed = true;
    debugPrint('VesperRemote: the app left the screen, link closed');
    unawaited(_client.close());
    unawaited(_lowLatency(false));
  }

  void _back() {
    final tv = _tv;
    if (!_awayClosed || tv == null || !mounted) return;
    _awayClosed = false;
    _opened
      ..reset()
      ..start();
    _loggedReady = false;
    _use(tv);
  }

  @override
  void dispose() {
    _life.dispose();
    HardwareKeyboard.instance.removeHandler(_volumeKeys);
    _volumeRepeat?.cancel();
    VesperRemoteScreen._open--;
    _client.removeListener(_changed);
    if (_client.latency.presses > 0) {
      debugPrint('VesperRemote: page closed, ${_client.latency.summary} '
          '(${_client.trust})');
    }
    _client.dispose();
    unawaited(_lowLatency(false));
    if (!_wakeWasOn) unawaited(WakelockPlus.disable().catchError((_) {}));
    super.dispose();
  }

  /// Back on the remote-only start: the bye first (the page isn't
  /// disposed when the app's window closes), then the app closes.
  Future<void> _leaveApp() async {
    _awayClosed = false;
    await _client.close().timeout(const Duration(seconds: 1), onTimeout: () {});
    await _lowLatency(false);
    await AppExit.full();
  }

  void _changed() {
    if (!mounted) return;
    final status = _client.status;
    if (status != _lastStatus) {
      _lastStatus = status;
      if (status == RemoteStatus.connected) {
        unawaited(_lowLatency(true));
        if (!_loggedReady) {
          _loggedReady = true;
          debugPrint('VesperRemote: pad ready ${_opened.elapsedMilliseconds} '
              'ms after the page opened (${_client.trust}'
              '${widget.fromShortcut ? ', from the shortcut' : ''})');
        }
        final tv = _tv;
        if (tv != null) {
          // A TV typed in by its address: its id and name from its hello.
          tv.id ??= _client.tvId;
          if (tv.name.isEmpty || tv.name == tv.address?.address) {
            tv.name = _client.tvName;
          }
          unawaited(PlayOnTv.instance.setLastRemoteTv(tv));
        }
      }
    }
    // The Send log gets the numbers now and then, not only at the end.
    final presses = _client.latency.count;
    if (presses - _loggedPresses >= 25) {
      _loggedPresses = presses;
      debugPrint('VesperRemote: ${_client.latency.summary}');
    }
    setState(() {});
  }

  /// Android: the phone's Wi-Fi without power save while connected (the
  /// TV takes the same during a session).
  Future<void> _lowLatency(bool on) async {
    try {
      await _assist.invokeMethod<void>('lowLatency', {'on': on});
    } catch (_) {}
  }

  // ---------------------------------------------------------------- TVs

  /// The last TV at once (its address remembered), and a look for TVs
  /// beside it: one TV that takes the remote is used, several = a choice.
  Future<void> _start() async {
    await PlayOnTv.instance.ensureName();
    final last = PlayOnTv.instance.lastRemoteTv;
    if (last != null && last.address != null && last.port != null) {
      _use(last);
    }
    await _look();
  }

  Future<void> _look() async {
    if (_looking) return;
    setState(() => _looking = true);
    final found = await PlayOnTv.instance.sender.targets(onUpdate: (tvs) {
      if (mounted) setState(() => _tvs = _onWifi(tvs));
    });
    if (!mounted) return;
    setState(() {
      _tvs = _onWifi(found);
      _looking = false;
    });
    final takes = _tvs.where(_takesRemote).toList();
    final current = _tv;
    if (current != null) {
      // The remembered address moved (a new lease): the found one is used.
      final now = takes.where((t) => t.id == current.id).firstOrNull;
      if (now != null &&
          (now.address?.address != current.address?.address ||
              now.port != current.port) &&
          !_client.connected) {
        _use(now);
      }
      return;
    }
    final lastId = PlayOnTv.instance.lastRemoteTv?.id;
    final pick = takes.where((t) => t.id == lastId).firstOrNull ??
        (takes.length == 1 ? takes.single : null);
    if (pick != null) {
      _use(pick);
    } else if (takes.length > 1) {
      unawaited(_chooseTv());
    }
  }

  /// Only a TV this phone reaches on the Wi-Fi: the remote never goes
  /// through the relay (owner: same Wi-Fi).
  static List<PlayOnTvTv> _onWifi(List<PlayOnTvTv> tvs) => [
        for (final t in tvs)
          if (t.address != null &&
              t.port != null &&
              // A computer only when it takes the remote (claude/remote-
              // computers): older computers' receivers don't, and listing them
              // would offer a remote that can never join.
              (t.kind == 'tv' || (t.kind == 'computer' && _takesRemote(t))))
            t
      ];

  static bool _takesRemote(PlayOnTvTv tv) =>
      tv.features?.contains(kRemoteFeature) ?? false;

  void _use(PlayOnTvTv tv) {
    if (!_takesRemote(tv)) {
      setState(() => _tooOld.add(tv.key));
      return;
    }
    setState(() {
      _tv = tv;
      _boxClosedFor = null;
    });
    unawaited(_client.connect(tv.address!, tv.port!, tvId: tv.id));
  }

  Future<void> _chooseTv() async {
    final picked = await showModalBottomSheet<PlayOnTvTv>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _TvPicker(
        tvs: _tvs,
        current: _tv?.id,
        looking: _looking,
        tooOld: (tv) => !_takesRemote(tv),
        onAgain: () {
          Navigator.of(context).pop();
          unawaited(_look());
        },
        onAddress: () async {
          final tv = await _askAddress(context);
          if (tv != null && context.mounted) Navigator.of(context).pop(tv);
        },
      ),
    );
    if (picked != null && mounted) _use(picked);
  }

  /// A network the phone can't find the TV on (another subnet, a router
  /// that drops the probe): its address typed in, e.g. 192.168.1.20.
  static Future<PlayOnTvTv?> _askAddress(BuildContext context) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr("Enter the TV's address")),
        // tv-text-field-gate: exempt — a phone's dialog (the remote is
        // never on a TV box).
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(hintText: '192.168.1.20'),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr('Cancel'))),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: Text(tr('Connect'))),
        ],
      ),
    );
    controller.dispose();
    return tvAt(text);
  }

  /// "host" or "host:port" as a TV to try (Play on TV's port when none).
  @visibleForTesting
  static PlayOnTvTv? tvAt(String? text) {
    final t = text?.trim() ?? '';
    if (t.isEmpty) return null;
    final colon = t.lastIndexOf(':');
    // One colon: an IPv4 address or a name with a port.
    final withPort = colon > 0 && t.indexOf(':') == colon;
    final host = withPort ? t.substring(0, colon) : t;
    final port =
        withPort ? int.tryParse(t.substring(colon + 1)) : kPlayOnTvHttpPort;
    final address = InternetAddress.tryParse(host);
    if (address == null || port == null || port <= 0 || port > 65535) {
      return null;
    }
    return PlayOnTvTv(
        name: address.address,
        address: address,
        port: port,
        features: const [kRemoteFeature]);
  }

  // -------------------------------------------------------------- keys

  // ---------------------------------------------------------------- volume

  /// The TV offers Volume keys ([RemoteState.volume]): an older one doesn't.
  bool get _volumeOffered => (_client.state?.volume ?? '').isNotEmpty;

  /// A held Volume key repeats: 400 ms, then every 150 ms.
  Timer? _volumeRepeat;

  void _volumeDown(String action) {
    _volumeRepeat?.cancel();
    _client.action(action);
    if (action == RemoteActions.volumeMute) return;
    _volumeRepeat = Timer(const Duration(milliseconds: 400), () {
      _volumeRepeat = Timer.periodic(const Duration(milliseconds: 150),
          (_) => _client.action(action));
    });
  }

  void _volumeUp() {
    _volumeRepeat?.cancel();
    _volumeRepeat = null;
  }

  /// Android phones: the phone's own volume keys drive the TV's while this
  /// page is open and the TV offers it (the phone's media volume stays as it
  /// is meanwhile); the phone repeats a held key itself.
  bool _volumeKeys(KeyEvent event) {
    if (!Platform.isAndroid || !_volumeOffered || !_client.connected) {
      return false;
    }
    final action = switch (event.logicalKey) {
      LogicalKeyboardKey.audioVolumeUp => RemoteActions.volumeUp,
      LogicalKeyboardKey.audioVolumeDown => RemoteActions.volumeDown,
      LogicalKeyboardKey.audioVolumeMute => RemoteActions.volumeMute,
      _ => null,
    };
    if (action == null) return false;
    if (event is! KeyUpEvent) _client.action(action);
    return true;
  }

  /// One slim pill (owner on 1337: the first one was "just way too big"):
  /// Mute, Volume - , whose volume and its level, Volume +. Icons only.
  Widget _volumePill() {
    final s = _client.state;
    final muted = s?.volumeMuted ?? false;
    final level = s?.volumeLevel;
    final player = s?.volume == 'player';
    // Apple TV / a computer: VesperTV's own volume, not the TV's.
    final whose = player ? tr('VesperTV volume') : tr('Box volume');
    final line = muted
        ? '$whose · ${tr('Muted')}'
        : level == null
            ? whose
            : '$whose $level %';
    return RemoteVolumePill(
      line: line,
      muted: muted,
      onMute: () => _volumeDown(RemoteActions.volumeMute),
      onDown: () => _volumeDown(RemoteActions.volumeDown),
      onUp: () => _volumeDown(RemoteActions.volumeUp),
      onRelease: _volumeUp,
    );
  }

  void _keyDown(int code) => _client.key(code, RemoteKeyAction.down);
  void _keyUp(int code) => _client.key(code, RemoteKeyAction.up);

  static int _padCode(RemotePadZone z) => switch (z) {
        RemotePadZone.up => RemoteKeys.up,
        RemotePadZone.down => RemoteKeys.down,
        RemotePadZone.left => RemoteKeys.left,
        RemotePadZone.right => RemoteKeys.right,
        RemotePadZone.ok => RemoteKeys.ok,
      };

  // ------------------------------------------------------------ sections

  Future<void> _editOrder() async {
    final state = _client.state;
    if (state == null || state.tabs.isEmpty) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OrderSheet(
        tabs: state.pillTabs,
        more: state.moreTabs,
        onChanged: (tabs, more) => _client.reorder(
            [for (final t in tabs) t.id], [for (final t in more) t.id]),
      ),
    );
  }

  // --------------------------------------------------------------- text

  void _typed(RemoteField field, String text, {bool submit = false}) =>
      _client.text(field.id, text, submit: submit);

  // -------------------------------------------------------------- build

  String? _statusLine() {
    final tv = _tv?.name ?? _client.tvName;
    return switch (_client.status) {
      RemoteStatus.connected => null,
      RemoteStatus.idle =>
        _tv == null ? (_looking ? tr('Looking for TVs…') : null) : null,
      RemoteStatus.connecting => tr('Connecting to {tv}…', {'tv': tv}),
      RemoteStatus.asking =>
        tr('Press OK on {tv} to allow this phone', {'tv': tv}),
      RemoteStatus.lost => tr('Reconnecting...'),
      RemoteStatus.refused => tr("{tv} didn't allow this phone", {'tv': tv}),
      RemoteStatus.busy =>
        tr('{tv} is asking about another phone. Try again.', {'tv': tv}),
      RemoteStatus.notready => tr('Pick a profile on {tv} first', {'tv': tv}),
      RemoteStatus.off => tr('Turn on Play on TV on {tv}', {'tv': tv}),
      RemoteStatus.unreachable =>
        tr('Not on the same Wi-Fi as {tv}', {'tv': tv}),
    };
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final state = _client.state;
    final field = _client.connected ? state?.field : null;
    final showBox = field != null && _boxClosedFor != field.id;
    final child = PopScope(
      // The remote-only start (the shortcut on a closed app): Back closes
      // the app. A full exit, not a warm one: the next launch is a normal
      // one, on the viewer's Open on choice.
      canPop: !widget.fromShortcut || Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.fromShortcut) unawaited(_leaveApp());
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        resizeToAvoidBottomInset: false,
        body: Stack(children: [
          Positioned.fill(child: _Backdrop(accent: accent)),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => box.maxWidth > box.maxHeight
                  ? _landscape(context, box)
                  : _portrait(context, box),
            ),
          ),
          // The text box over the pad, above the phone's keyboard.
          Positioned(
            left: 10,
            right: 10,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 10,
            child: SafeArea(
              top: false,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, a) => SlideTransition(
                  position: Tween(begin: const Offset(0, 1.2), end: Offset.zero)
                      .animate(a),
                  child: FadeTransition(opacity: a, child: child),
                ),
                child: showBox
                    ? RemoteTextBox(
                        key: ValueKey(field.id),
                        field: field,
                        onChanged: (t) => _typed(field, t),
                        onSubmit: (t) => _typed(field, t, submit: true),
                        onClose: () {
                          FocusManager.instance.primaryFocus?.unfocus();
                          setState(() => _boxClosedFor = field.id);
                        },
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ]),
      ),
    );
    return child;
  }

  Widget _header(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final connected = _client.connected;
    final tvName =
        _tv?.name ?? (_client.tvName.isEmpty ? null : _client.tvName);
    return Row(children: [
      IconButton(
        tooltip: tr('Back'),
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      const Icon(Icons.settings_remote_outlined, size: 22),
      const SizedBox(width: 8),
      const Expanded(
        child: Text('Vesper Remote',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
      ),
      if (RemoteShortcut.canPin)
        IconButton(
          tooltip: tr('Add to Home screen'),
          icon: const Icon(Icons.add_to_home_screen_outlined),
          onPressed: () async {
            // Sent: the launcher asks the viewer itself (Add / Cancel).
            if (await RemoteShortcut.pin() || !context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(
                    tr("This phone's home screen doesn't take shortcuts"))));
          },
        ),
      GestureDetector(
        // The picker always: its Search again, or the TV's address typed in.
        onTap: () => unawaited(_chooseTv()),
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.white.withValues(alpha: 0.08),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: connected
                    ? const Color(0xFF43D17A)
                    : _client.status == RemoteStatus.connecting ||
                            _client.status == RemoteStatus.asking ||
                            _client.status == RemoteStatus.lost
                        ? const Color(0xFFFFB300)
                        : Colors.white38,
                boxShadow: GlassBlur.shadows([
                  if (connected)
                    const BoxShadow(color: Color(0x8843D17A), blurRadius: 6),
                ]),
              ),
            ),
            const SizedBox(width: 7),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: Text(tvName ?? tr('Choose a TV'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13)),
            ),
            Icon(Icons.expand_more, size: 18, color: accent),
          ]),
        ),
      ),
    ]);
  }

  Widget _nowCard() => RemoteNowCard(
        now: _client.connected ? _client.state?.now : null,
        // Full screen on what plays (the card says when it can).
        onTap: () => _client.action(RemoteActions.fullScreen),
        age: _client.stateAge,
        tvName: _tv?.name ?? 'Vesper Remote',
        status: _statusLine() ??
            (_tv == null && !_looking
                ? (_tvs.isEmpty
                    ? tr('No TV found on this Wi-Fi. Open VesperTV on your TV.')
                    : tr('Choose a TV'))
                : null),
      );

  Widget _sections(BuildContext context, {int perRow = 4}) {
    final state = _client.state;
    if (state == null) return const SizedBox.shrink();
    // The TV's tabs, then Settings (always).
    final tiles = RemoteSectionTile.tilesFor(state.pillTabs);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(tr('Sections'),
                style: const TextStyle(
                    fontSize: 12.5,
                    color: Colors.white60,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4)),
          ),
          const Spacer(),
          TextButton.icon(
            style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                foregroundColor: Colors.white70),
            onPressed: _editOrder,
            icon: const Icon(Icons.swap_vert, size: 18),
            label:
                Text(tr('Edit order'), style: const TextStyle(fontSize: 12.5)),
          ),
        ]),
        LayoutBuilder(builder: (context, box) {
          const gap = 8.0;
          final w = (box.maxWidth - gap * (perRow - 1)) / perRow;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final tab in tiles)
                SizedBox(
                  width: w,
                  child: tab.id == RemoteSectionTile.settings.id
                      ? RemoteSectionTile(
                          tab: tab,
                          lit: state.section == tab.id,
                          onTap: () => _client.action(RemoteActions.settings),
                        )
                      : RemoteSectionTile(
                          tab: tab,
                          lit: state.section == tab.id,
                          onTap: () => _client.open(tab.id),
                          onLongPress: _editOrder,
                        ),
                ),
            ],
          );
        }),
      ],
    );
  }

  Widget _keysPill() => RemoteKeyPill(keys: [
        RemotePillKey(
            icon: Icons.arrow_back,
            label: tr('Back'),
            onDown: () => _keyDown(RemoteKeys.back),
            onUp: () => _keyUp(RemoteKeys.back)),
        RemotePillKey(
            icon: Icons.home_outlined,
            label: tr('Home'),
            onDown: () => _client.action(RemoteActions.home)),
        RemotePillKey(
            icon: Icons.view_list_outlined,
            label: tr('Guide'),
            onDown: () => _client.action('guide')),
        RemotePillKey(
            icon: Icons.info_outline,
            label: tr('Info'),
            onDown: () => _client.action('info')),
        RemotePillKey(
            icon: Icons.tune,
            label: tr('Options'),
            onDown: () => _client.action(RemoteActions.options)),
        RemotePillKey(
            icon: Icons.history,
            label: tr('Recall'),
            onDown: () => _client.action(RemoteActions.recall)),
      ]);

  Widget _playPill() {
    final muted = _client.state?.muted ?? false;
    final paused = _client.state?.now?.paused ?? false;
    return RemoteKeyPill(keys: [
      RemotePillKey(
          icon: Icons.fast_rewind_rounded,
          label: tr('Rewind'),
          onDown: () => _keyDown(RemoteKeys.rewind),
          onUp: () => _keyUp(RemoteKeys.rewind)),
      RemotePillKey(
          icon: Icons.keyboard_arrow_down_rounded,
          label: 'CH-',
          onDown: () => _keyDown(RemoteKeys.channelDown),
          onUp: () => _keyUp(RemoteKeys.channelDown)),
      RemotePillKey(
          icon: paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
          label: tr('Play / Pause'),
          big: true,
          onDown: () => _keyDown(RemoteKeys.playPause),
          onUp: () => _keyUp(RemoteKeys.playPause)),
      RemotePillKey(
          icon: Icons.keyboard_arrow_up_rounded,
          label: 'CH+',
          onDown: () => _keyDown(RemoteKeys.channelUp),
          onUp: () => _keyUp(RemoteKeys.channelUp)),
      RemotePillKey(
          icon: Icons.fast_forward_rounded,
          label: tr('Fast forward'),
          onDown: () => _keyDown(RemoteKeys.fastForward),
          onUp: () => _keyUp(RemoteKeys.fastForward)),
      // A TV with Volume keys has its own Mute there.
      if (!_volumeOffered)
        RemotePillKey(
            icon: muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
            label: muted ? tr('Sound on') : tr('Mute'),
            lit: muted,
            onDown: () => _client.action(RemoteActions.mute)),
    ]);
  }

  Widget _pad(double size) => _touchPad
      ? RemoteTouchPad(
          size: size,
          onDown: (z) => _keyDown(_padCode(z)),
          onUp: (z) => _keyUp(_padCode(z)),
        )
      : RemoteDpad(
          size: size,
          onDown: (z) => _keyDown(_padCode(z)),
          onUp: (z) => _keyUp(_padCode(z)),
        );

  /// Room beside the pad for its D-pad / Touch pad switch (and the same on
  /// the other side, so the pad stays centred).
  static const double _switchRoom = 46;

  /// The pad with its switch at its top right.
  Widget _padArea(double size) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: _switchRoom),
          _controls(child: _pad(size)),
          SizedBox(
            width: _switchRoom,
            child: Align(
              alignment: Alignment.topRight,
              child: IconButton(
                key: const ValueKey('remote-pad-kind'),
                tooltip: _touchPad ? tr('D-pad') : tr('Touch pad'),
                iconSize: 20,
                color: Colors.white60,
                onPressed: _togglePadKind,
                icon: Icon(
                    _touchPad ? Icons.gamepad_outlined : Icons.touch_app_outlined),
              ),
            ),
          ),
        ],
      );

  static (double, double) _padRange(double width) =>
      remotePadRange(width, _switchRoom);

  /// The page height the upright layout last didn't fit in: it scrolls
  /// at that size (another size tries the fitted layout again).
  Size? _scrollsAt;

  /// The debug line (owner: measured and shown): press -> TV key, last
  /// and its p50 / p90, with the round trip.
  Widget _latencyLine() {
    final l = _client.latency;
    String ms(int? v) => RemoteLatency.ms(v);
    final text = l.presses == 0
        ? (l.rttP50 == null ? '' : '${tr('Round trip')} ${ms(l.rttP50)} ms')
        : '${tr('Press to TV')} ${ms(l.last)} ms · p50 ${ms(l.p50)} · '
            'p90 ${ms(l.p90)} · ${tr('Round trip')} ${ms(l.rttP50)} ms';
    return SizedBox(
      height: 18,
      child: Center(
        child: Text(text,
            style: const TextStyle(
                fontSize: 10.5,
                color: Colors.white38,
                fontFeatures: [FontFeature.tabularFigures()])),
      ),
    );
  }

  Widget _controls({required Widget child}) => AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: _client.connected ? 1 : 0.45,
        child: child,
      );

  Widget _portrait(BuildContext context, BoxConstraints box) {
    final (least, most) = _padRange(box.maxWidth - 8);
    final scrolls = _scrollsAt == box.biggest;
    final top = [
      _header(context),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            _nowCard(),
            const SizedBox(height: 8),
            _controls(child: _sections(context, perRow: 5)),
            const SizedBox(height: 8),
            _controls(child: _keysPill()),
          ],
        ),
      ),
    ];
    final bottom = [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: _controls(child: _playPill()),
      ),
      if (_volumeOffered)
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
          child: _controls(child: _volumePill()),
        ),
      const SizedBox(height: 4),
      _latencyLine(),
    ];
    if (scrolls) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...top,
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Center(child: _padArea(least)),
            ),
            ...bottom,
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...top,
          Expanded(
            child: LayoutBuilder(
              builder: (context, rest) {
                final room = rest.maxHeight - 12;
                if (room < least) {
                  // Not enough room for the pad at its smallest: the page
                  // scrolls at this size instead.
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && _scrollsAt != box.biggest) {
                      setState(() => _scrollsAt = box.biggest);
                    }
                  });
                }
                final size = room.clamp(least, most);
                return OverflowBox(
                  maxHeight: size + 12,
                  child: Center(child: _padArea(size)),
                );
              },
            ),
          ),
          ...bottom,
        ],
      ),
    );
  }

  /// On its side: keys and tiles on the left, the pad on the right.
  Widget _landscape(BuildContext context, BoxConstraints box) => Column(
        children: [
          _header(context),
          Expanded(
            child: Row(children: [
              Expanded(
                flex: 11,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 0, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _nowCard(),
                      const SizedBox(height: 10),
                      _controls(child: _sections(context, perRow: 5)),
                      const SizedBox(height: 10),
                      _controls(child: _keysPill()),
                      const SizedBox(height: 8),
                      _controls(child: _playPill()),
                      if (_volumeOffered) ...[
                        const SizedBox(height: 8),
                        _controls(child: _volumePill()),
                      ],
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 9,
                child: LayoutBuilder(builder: (context, rest) {
                  final size = (rest.maxHeight - 30)
                      .clamp(140.0, 300.0)
                      .clamp(0.0, rest.maxWidth - 2 * _switchRoom - 8);
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _padArea(size),
                      _latencyLine(),
                    ],
                  );
                }),
              ),
            ]),
          ),
        ],
      );
}

/// The page's background: dark, with the accent's glow, painted once
/// (BakedBackdrop: never a live gradient or blur under the moving parts).
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context) => BakedBackdrop(layers: [
        const BoxDecoration(color: Color(0xFF07080B)),
        BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.7, -0.95),
            radius: 1.1,
            colors: [
              accent.withValues(alpha: 0.30),
              accent.withValues(alpha: 0)
            ],
          ),
        ),
        BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.9, 0.85),
            radius: 1.0,
            colors: [
              const Color(0xFF3A5BFF).withValues(alpha: 0.16),
              const Color(0x003A5BFF),
            ],
          ),
        ),
      ]);
}

/// The TVs on this Wi-Fi to drive.
class _TvPicker extends StatelessWidget {
  const _TvPicker({
    required this.tvs,
    required this.current,
    required this.looking,
    required this.tooOld,
    required this.onAgain,
    required this.onAddress,
  });

  final List<PlayOnTvTv> tvs;
  final String? current;
  final bool looking;
  final bool Function(PlayOnTvTv tv) tooOld;
  final VoidCallback onAgain, onAddress;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: RemoteGlass(
          solid: true,
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(children: [
                  Icon(Icons.tv, color: accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(tr('Choose a TV'),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600)),
                  ),
                  if (looking)
                    const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                  else
                    TextButton(
                        onPressed: onAgain, child: Text(tr('Search again'))),
                ]),
              ),
              if (tvs.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                  child: Text(
                      looking
                          ? tr('Looking for TVs…')
                          : tr(
                              'No TV found on this Wi-Fi. Open VesperTV on your TV.'),
                      style: const TextStyle(color: Colors.white70)),
                ),
              for (final tv in tvs)
                ListTile(
                  leading: Icon(Icons.tv,
                      color: tooOld(tv) ? Colors.white38 : accent),
                  title: Text(tv.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                      tooOld(tv)
                          ? tr('Update VesperTV on this TV')
                          : tr('Same Wi-Fi'),
                      style: TextStyle(
                          color: tooOld(tv) ? accent : Colors.white60)),
                  trailing: tv.id == current
                      ? Icon(Icons.check_circle, color: accent)
                      : null,
                  onTap:
                      tooOld(tv) ? null : () => Navigator.of(context).pop(tv),
                ),
              ListTile(
                leading: const Icon(Icons.edit_location_alt_outlined,
                    color: Colors.white54),
                title: Text(tr("Enter the TV's address"),
                    style: const TextStyle(color: Colors.white70)),
                onTap: onAddress,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Edit order: the TV pill's tabs, then More's, dragged into the order the
/// TV's viewer gets (the same order as Move on the TV's pill). Each move is
/// written at once.
class _OrderSheet extends StatefulWidget {
  const _OrderSheet(
      {required this.tabs, required this.more, required this.onChanged});

  final List<RemoteTab> tabs, more;
  final void Function(List<RemoteTab> tabs, List<RemoteTab> more) onChanged;

  @override
  State<_OrderSheet> createState() => _OrderSheetState();
}

class _OrderSheetState extends State<_OrderSheet> {
  /// The pill's tabs, null (the "In More" line), then More's.
  late final List<RemoteTab?> _rows = [...widget.tabs, null, ...widget.more];

  int get _split => _rows.indexOf(null);

  void _apply() {
    final split = _split;
    final tabs = [for (final t in _rows.take(split)) t!];
    final more = [for (final t in _rows.skip(split + 1)) t!];
    widget.onChanged(tabs, more);
  }

  /// Row [from] to its new place [to] (counted after it left [from]).
  void _reorder(int from, int to) {
    final row = _rows[from];
    final next = [..._rows]
      ..removeAt(from)
      ..insert(to, row);
    if (next.indexOf(null) < 2) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(tr('Keep at least two tabs'))));
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _rows
        ..clear()
        ..addAll(next);
    });
    _apply();
  }

  void _move(RemoteTab tab, {required bool toMore}) {
    final from = _rows.indexOf(tab);
    // Last in More, or last in the pill (just above "In More").
    _reorder(from, toMore ? _rows.length - 1 : _split);
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final height = MediaQuery.sizeOf(context).height * 0.75;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: RemoteGlass(
          solid: true,
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
          child: SizedBox(
            height: height,
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 8, 4),
                child: Row(children: [
                  Icon(Icons.swap_vert, color: accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(tr('Edit order'),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600)),
                  ),
                  TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(tr('Done'))),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                    tr(
                        'The same order as the tabs on the TV. Drag a tab under "In More" to put it in More.'),
                    style:
                        const TextStyle(fontSize: 12.5, color: Colors.white60)),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  itemCount: _rows.length,
                  onReorderItem: _reorder,
                  proxyDecorator: (child, _, __) =>
                      Material(color: Colors.transparent, child: child),
                  itemBuilder: (context, i) {
                    final tab = _rows[i];
                    if (tab == null) {
                      return Padding(
                        key: const ValueKey('__more__'),
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                        child: Row(children: [
                          const Icon(Icons.more_horiz,
                              size: 18, color: Colors.white54),
                          const SizedBox(width: 8),
                          Text(tr('In More'),
                              style: const TextStyle(
                                  color: Colors.white60,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(width: 10),
                          const Expanded(child: Divider(color: Colors.white24)),
                        ]),
                      );
                    }
                    final inMore = i > _split;
                    return ListTile(
                      key: ValueKey(tab.id),
                      leading: Icon(RemoteSectionTile.iconOf(tab.id),
                          color: inMore ? Colors.white54 : accent),
                      title: Text(RemoteSectionTile.labelOf(tab)),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(
                          tooltip:
                              inMore ? tr('Move to tabs') : tr('Move to More'),
                          icon: Icon(
                              inMore
                                  ? Icons.vertical_align_top
                                  : Icons.vertical_align_bottom,
                              color: Colors.white54),
                          onPressed: () => _move(tab, toMore: !inMore),
                        ),
                        ReorderableDragStartListener(
                          index: i,
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child:
                                Icon(Icons.drag_handle, color: Colors.white70),
                          ),
                        ),
                      ]),
                    );
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
