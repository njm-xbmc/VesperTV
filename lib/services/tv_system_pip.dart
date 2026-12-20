// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'device_memory_service.dart' show DeviceTypeService;

/// TV boxes: Android's own picture in picture (TvSystemPip.kt), the
/// fallback for VesperTV's window over other apps (TvPip). Google TV's home
/// screen hides other apps' overlay windows (HVACMike, onn 4K Pro,
/// 2026-12-16), and some Fire TVs have no Display over other apps at all;
/// Android TV's system PiP works on Android 14+ boxes and on Fire OS.
///
/// The player's PiP tile asks [enter]: the whole app goes into the small
/// window and the player shows only its picture ([active]). Back to full
/// size = the player as it was; closed = [onClosed] (the stream stops and
/// the player closes). While it's small the remote's keys never reach
/// VesperTV (Android sends them to its PiP menu), and any that do are
/// swallowed.
class TvSystemPip {
  TvSystemPip._();

  static final instance = TvSystemPip._();

  static const _channel = MethodChannel('vespertv/tv_system_pip');

  /// Tests run on a computer.
  @visibleForTesting
  static bool Function() isAndroid = () => Platform.isAndroid;

  /// The box offers Android's picture in picture (asked once, [check]).
  bool possible = false;

  /// Why it doesn't, for the Send log.
  String? whyNot;

  /// The app is in Android's picture in picture now.
  final ValueNotifier<bool> active = ValueNotifier(false);

  VoidCallback? _onClosed;
  bool _listening = false;
  bool _checked = false;

  /// What the box says, once.
  Future<void> check() async {
    if (_checked) return;
    _checked = true;
    if (!isAndroid() || !DeviceTypeService.television) {
      whyNot = 'not an Android TV box';
      return;
    }
    _listen();
    try {
      final s = await _channel.invokeMapMethod<String, Object?>('status');
      possible = s?['possible'] == true;
      whyNot = s?['why'] as String?;
    } on PlatformException catch (e) {
      whyNot = 'status failed: ${e.message}';
    } on MissingPluginException {
      whyNot = 'not available';
    }
    debugPrint(
        'TvSystemPip: ${possible ? 'offered' : 'not offered ($whyNot)'}');
  }

  /// One handler for the app's life (CLAUDE.md §10: a message Android sends
  /// on its own is kept for the next handler set).
  void _listen() {
    if (_listening) return;
    _listening = true;
    _channel.setMethodCallHandler(_onNative);
  }

  /// Into Android's picture in picture with the video's [aspect]. 'ok' or
  /// why not. [onClosed]: the window was closed (not back to full size).
  Future<String> enter(double aspect, {required VoidCallback onClosed}) async {
    _listen();
    String answer;
    try {
      answer =
          await _channel.invokeMethod<String>('enter', {'aspect': aspect}) ??
              'no answer';
    } on PlatformException catch (e) {
      answer = 'failed: ${e.message}';
    } on MissingPluginException {
      answer = 'not available';
    }
    if (answer == 'ok') {
      _onClosed = onClosed;
      _setActive(true);
    }
    return answer;
  }

  Future<dynamic> _onNative(MethodCall call) async {
    switch (call.method) {
      case 'modeChanged':
        final on = call.arguments == true;
        debugPrint(on
            ? "TvSystemPip: in Android's picture in picture"
            : 'TvSystemPip: back to full screen');
        _setActive(on);
        if (!on) _onClosed = null;
      case 'closed':
        debugPrint("TvSystemPip: Android's picture in picture closed");
        _setActive(false);
        final closed = _onClosed;
        _onClosed = null;
        closed?.call();
    }
    return null;
  }

  void _setActive(bool on) {
    if (active.value == on) return;
    active.value = on;
    if (on) {
      FocusManager.instance.addEarlyKeyEventHandler(_swallow);
    } else {
      FocusManager.instance.removeEarlyKeyEventHandler(_swallow);
    }
  }

  /// Small: nothing in VesperTV reacts to a key.
  static KeyEventResult _swallow(KeyEvent event) => KeyEventResult.handled;

  @visibleForTesting
  Future<void> debugNative(String method, [Object? arguments]) =>
      _onNative(MethodCall(method, arguments));

  @visibleForTesting
  void debugReset() {
    _setActive(false);
    _onClosed = null;
    possible = false;
    whyNot = null;
    _checked = false;
  }
}
