// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../widgets/player_swipes.dart';

/// An Android phone's media volume (the phone's volume buttons' volume), for
/// the player's left / right swipes ([PlayerSwipes]). MediaVolume.kt;
/// Android only.
class MediaVolume implements PlayerSwipeVolume {
  MediaVolume._();
  static final instance = MediaVolume._();

  static const _channel = MethodChannel('vespertv/media_volume');

  /// The last level sent: a swipe sends only a new step.
  int? _sent;

  @override
  Future<double?> read() async {
    try {
      final v = await _channel.invokeMethod<double>('get');
      return v;
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('MediaVolume: not read (${e.code})');
      return null;
    }
  }

  @override
  void set(double level) {
    // The phone's volume has steps (15 or so): no call per pixel.
    final step = (level * 1000).round();
    if (step == _sent) return;
    _sent = step;
    unawaited(_channel.invokeMethod<void>('set', {'level': level}).catchError(
        (Object e) => debugPrint('MediaVolume: not set ($e)')));
  }
}
