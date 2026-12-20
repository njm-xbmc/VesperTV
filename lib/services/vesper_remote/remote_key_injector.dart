// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// KeyMessage / keyEventManager.keyMessageHandler are deprecated, but they are
// still the only way into the focus tree's own dispatch (early handlers, the
// focused node and its parents, late handlers): HeldOkRepeat uses the same.
// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../widgets/hold_to_activate.dart' show isActivateKey;
import 'remote_protocol.dart';

/// Vesper Remote's keys where there is no native way to press them (Apple TV,
/// computers): the phone's Android key codes ([RemoteKeys]) become Flutter
/// key events,
/// handed to [HardwareKeyboard] and then the focus tree, as the Siri
/// Remote's own presses are (the path [HeldOkRepeat] takes for OK's
/// repeats). Android TV boxes press real keys instead (RemoteAssistBridge.kt).
///
/// - A held key repeats as a remote's does: the first repeat after
///   [initialDelay], then one every [interval], until its key-up. OK / Enter
///   are left to [HeldOkRepeat] (already on for Apple TV), which repeats
///   every activate key that goes down; a computer doesn't run it, so there
///   they repeat here after [okDelay] ([repeatOk]).
/// - Back on Apple TV is Menu's way in: a `popRoute` on Flutter's navigation
///   channel, as the tvOS engine sends for Menu (PopScope, the TV home's Back
///   chain and AppleTvMenu's notes all see it as theirs). On a computer it is
///   the keyboard's Esc ([backIsEscape]): a screen's own Esc (side panel,
///   sources, Multiview) comes first, then DesktopBackKey's `maybePop`.
/// - A key HardwareKeyboard still counts as down when the phone presses it
///   (a key-up lost on the way, the Siri Remote's own select left pressed)
///   is let go first, then pressed: it used to be skipped, so every later
///   OK did nothing (owner, iPhone web remote -> Apple TV 1320, LOG-W4Z7VH:
///   "OK doesn't always work"). A key-up only goes out for a key this
///   pressed, with the key HardwareKeyboard holds for it.
class RemoteKeyInjector {
  RemoteKeyInjector({
    HardwareKeyboard? keyboard,
    bool Function(KeyMessage message)? dispatch,
    Future<void> Function()? back,
    this.initialDelay = const Duration(milliseconds: 400),
    this.okDelay = const Duration(milliseconds: 500),
    this.interval = const Duration(milliseconds: 50),
    this.backIsEscape = false,
    this.repeatOk = false,
  })  : _keyboard = keyboard ?? HardwareKeyboard.instance,
        _dispatch = dispatch ?? _toFocusTree,
        _back = back ?? _popRoute;

  final Duration initialDelay;
  final Duration okDelay;
  final Duration interval;
  final bool backIsEscape;
  final bool repeatOk;
  final HardwareKeyboard _keyboard;
  final bool Function(KeyMessage message) _dispatch;
  final Future<void> Function() _back;

  /// Keys this pressed and hasn't released, with their repeat timers.
  final Map<PhysicalKeyboardKey, _Held> _held = {};

  /// Send log ([notes]): OK presses, presses that went nowhere (no key for
  /// the code), and stale downs let go before a press.
  int _oks = 0;
  int _dropped = 0;
  int _staleCleared = 0;

  /// `OK 14, dropped 0, stale cleared 2`, for the "a remote left" line.
  String notes() => 'OK $_oks, dropped $_dropped, stale cleared $_staleCleared';

  /// The Flutter key for an Android key code; null = not a key here.
  static ({LogicalKeyboardKey logical, PhysicalKeyboardKey physical})? keyOf(
      int code) {
    if (code >= 7 && code <= 16) {
      final n = code - 7;
      return (
        logical: LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + n),
        physical: n == 0
            ? PhysicalKeyboardKey.digit0
            : PhysicalKeyboardKey(
                PhysicalKeyboardKey.digit1.usbHidUsage + n - 1),
      );
    }
    return switch (code) {
      RemoteKeys.up => (
          logical: LogicalKeyboardKey.arrowUp,
          physical: PhysicalKeyboardKey.arrowUp
        ),
      RemoteKeys.down => (
          logical: LogicalKeyboardKey.arrowDown,
          physical: PhysicalKeyboardKey.arrowDown
        ),
      RemoteKeys.left => (
          logical: LogicalKeyboardKey.arrowLeft,
          physical: PhysicalKeyboardKey.arrowLeft
        ),
      RemoteKeys.right => (
          logical: LogicalKeyboardKey.arrowRight,
          physical: PhysicalKeyboardKey.arrowRight
        ),
      // OK = Enter, as the Siri Remote's Select reaches the app (flutter-tvos
      // engine): on Apple TV Flutter's default shortcuts activate buttons on
      // Enter only (WidgetsApp._defaultAppleOsShortcuts has no Select), so a
      // phone's Select opened only the screens with their own Select key
      // check (owner, 1321: Media Hub cards, the More menu, half of
      // Settings ignored the phone's OK; the Homatics takes Select).
      RemoteKeys.ok => (
          logical: LogicalKeyboardKey.enter,
          physical: PhysicalKeyboardKey.enter
        ),
      RemoteKeys.enter => (
          logical: LogicalKeyboardKey.enter,
          physical: PhysicalKeyboardKey.enter
        ),
      RemoteKeys.del => (
          logical: LogicalKeyboardKey.backspace,
          physical: PhysicalKeyboardKey.backspace
        ),
      RemoteKeys.playPause => (
          logical: LogicalKeyboardKey.mediaPlayPause,
          physical: PhysicalKeyboardKey.mediaPlayPause
        ),
      126 => (
          logical: LogicalKeyboardKey.mediaPlay,
          physical: PhysicalKeyboardKey.mediaPlay
        ),
      127 => (
          logical: LogicalKeyboardKey.mediaPause,
          physical: PhysicalKeyboardKey.mediaPause
        ),
      RemoteKeys.rewind => (
          logical: LogicalKeyboardKey.mediaRewind,
          physical: PhysicalKeyboardKey.mediaRewind
        ),
      RemoteKeys.fastForward => (
          logical: LogicalKeyboardKey.mediaFastForward,
          physical: PhysicalKeyboardKey.mediaFastForward
        ),
      RemoteKeys.channelUp => (
          logical: LogicalKeyboardKey.channelUp,
          physical: PhysicalKeyboardKey.channelUp
        ),
      RemoteKeys.channelDown => (
          logical: LogicalKeyboardKey.channelDown,
          physical: PhysicalKeyboardKey.channelDown
        ),
      RemoteKeys.info => (
          logical: LogicalKeyboardKey.info,
          physical: PhysicalKeyboardKey.info
        ),
      RemoteKeys.guide => (
          logical: LogicalKeyboardKey.guide,
          physical: PhysicalKeyboardKey.programGuide
        ),
      RemoteKeys.menu => (
          logical: LogicalKeyboardKey.contextMenu,
          physical: PhysicalKeyboardKey.contextMenu
        ),
      _ => null,
    };
  }

  static const _escape = (
    logical: LogicalKeyboardKey.escape,
    physical: PhysicalKeyboardKey.escape
  );

  ({LogicalKeyboardKey logical, PhysicalKeyboardKey physical})? _keyFor(
          int code) =>
      code == RemoteKeys.back && backIsEscape ? _escape : keyOf(code);

  void down(int code) {
    if (code == RemoteKeys.back && !backIsEscape) {
      unawaited(_back());
      return;
    }
    final key = _keyFor(code);
    if (key == null) {
      _dropped++;
      return;
    }
    if (code == RemoteKeys.ok) _oks++;
    // Ours and still down: the phone sends no second down before its up, so
    // that up was lost. Let it go, then press again.
    final ours = _held.remove(key.physical);
    if (ours != null) {
      ours.timer?.cancel();
      _release(ours);
      _staleCleared++;
      debugPrint('VesperRemote: ${key.logical.debugName} was still down '
          '(its key-up was lost): released, pressed again');
    } else if (_keyboard.physicalKeysPressed.contains(key.physical)) {
      // Down in HardwareKeyboard but not ours (the Siri Remote's own press,
      // or a key-up the engine never sent): a key-up clears it first.
      final stale = _keyboard.lookUpLayout(key.physical);
      if (stale != null) {
        _send(KeyUpEvent(
            physicalKey: key.physical, logicalKey: stale, timeStamp: _now()));
      }
      _staleCleared++;
      debugPrint('VesperRemote: ${key.logical.debugName} was left down in '
          'the app: cleared, pressed');
    }
    final down = KeyDownEvent(
        physicalKey: key.physical, logicalKey: key.logical, timeStamp: _now());
    final held = _Held(down);
    _held[key.physical] = held;
    _send(down);
    // Back happens once however long it's held.
    if (key.logical == LogicalKeyboardKey.escape) return;
    // OK / Enter: HeldOkRepeat repeats every activate key that goes down.
    if (!isActivateKey(key.logical)) {
      held.timer = Timer(initialDelay, () => _repeat(held));
    } else if (repeatOk) {
      held.timer = Timer(okDelay, () => _repeat(held));
    }
  }

  void up(int code) {
    if (code == RemoteKeys.back && !backIsEscape) return;
    final key = _keyFor(code);
    if (key == null) return;
    final held = _held.remove(key.physical);
    if (held == null) return;
    held.timer?.cancel();
    _release(held);
  }

  void press(int code) {
    down(code);
    up(code);
  }

  /// Every key this holds goes up (the phone left, a held key timed out).
  void releaseAll() {
    final all = _held.values.toList();
    _held.clear();
    for (final held in all) {
      held.timer?.cancel();
      _release(held);
    }
  }

  @visibleForTesting
  int get holding => _held.length;

  void _repeat(_Held held) {
    if (!identical(_held[held.down.physicalKey], held)) return;
    // Its state went away (the app went to the background, a dialog took
    // the keyboard...): nothing more, the key counts as up.
    if (_keyboard.lookUpLayout(held.down.physicalKey) != held.down.logicalKey) {
      _held.remove(held.down.physicalKey);
      return;
    }
    _send(KeyRepeatEvent(
        physicalKey: held.down.physicalKey,
        logicalKey: held.down.logicalKey,
        timeStamp: _now()));
    held.timer = Timer(interval, () => _repeat(held));
  }

  void _release(_Held held) {
    // Only a key still down in HardwareKeyboard (a key-up for a key it
    // doesn't hold is an error there), with the logical key it holds: one
    // that disagrees with ours was skipped before and stayed down for good.
    final logical = _keyboard.lookUpLayout(held.down.physicalKey);
    if (logical == null) return;
    _send(KeyUpEvent(
        physicalKey: held.down.physicalKey,
        logicalKey: logical,
        timeStamp: _now()));
  }

  void _send(KeyEvent event) {
    _keyboard.handleKeyEvent(event);
    _dispatch(KeyMessage(<KeyEvent>[event], null));
  }

  static Duration _now() =>
      Duration(microseconds: DateTime.now().microsecondsSinceEpoch);

  static bool _toFocusTree(KeyMessage message) =>
      ServicesBinding.instance.keyEventManager.keyMessageHandler
          ?.call(message) ??
      false;

  /// Back as Menu sends it: `popRoute` on the navigation channel.
  static Future<void> _popRoute() async {
    final data = SystemChannels.navigation.codec
        .encodeMethodCall(const MethodCall('popRoute'));
    ui.channelBuffers.push(SystemChannels.navigation.name, data, (_) {});
  }
}

class _Held {
  _Held(this.down);
  final KeyDownEvent down;
  Timer? timer;
}
