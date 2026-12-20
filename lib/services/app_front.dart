// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Send log: who brought VesperTV back to the front (Android, the native
/// AppFront.kt). HVACMike (onn 4K Pro, LOG-RGYBPY): Home with the TV PiP
/// window up, and 2-5 s later VesperTV was in front again by itself; nothing
/// said who started it. Diagnostics only.
///
/// `AppFront: back in front from pip_click action=... flags=0x...` (one of
/// ours, by its `vesper_from` extra), `from referrer <package>` (another
/// app, the launcher), or `no new intent` (the task came back by itself).
class AppFront {
  AppFront._();

  static final instance = AppFront._();

  static const _device = MethodChannel('com.nox.nox_iptv/device_type');

  /// Tests run on a computer.
  @visibleForTesting
  static bool Function() isAndroid = () => Platform.isAndroid;

  AppLifecycleListener? _lifecycle;
  Future<String?>? _reading;
  DateTime? _readAt;

  /// Logs every return to the front (main.dart).
  void attach() {
    if (!isAndroid() || _lifecycle != null) return;
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(forReturn()));
  }

  /// What brought the app back this time: read once per return, whoever
  /// asks first ([attach]'s listener or TvPip), then shared for 3 s.
  Future<String?> forReturn() {
    final at = _readAt;
    final reading = _reading;
    if (reading != null &&
        at != null &&
        DateTime.now().difference(at) < const Duration(seconds: 3)) {
      return reading;
    }
    _readAt = DateTime.now();
    return _reading = _read();
  }

  Future<String?> _read() async {
    if (!isAndroid()) return null;
    // After Android's onResume wrote it (the lifecycle message can arrive
    // first).
    await Future<void>.delayed(const Duration(milliseconds: 50));
    String? note;
    try {
      note = await _device.invokeMethod<String>('takeFrontNote');
    } catch (_) {
      return null;
    }
    if (note != null) debugPrint('AppFront: back in front from $note');
    return note;
  }
}
