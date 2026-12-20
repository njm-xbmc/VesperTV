// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../services/play_on_tv/play_on_tv.dart';

/// Vesper Remote's shortcuts (owner, 2026-12-15), channel
/// `vespertv/remote_shortcut` (RemoteShortcut.kt, AppDelegate.swift's
/// VesperRemoteShortcut):
///
/// - Android: the app icon's long press "Vesper Remote" ([publish]) and
///   "Add to Home screen" on the remote page ([pin]); iPhone: the icon's
///   quick action (Info.plist).
/// - A launch from one ([takeLaunch]) opens the remote: on Android alone,
///   with nothing else started (main.dart's remote-only start); on an iPhone
///   over the usual start (an iPhone app can't close itself, so a remote-only
///   start would stay remote-only until the next relaunch).
/// - A tap while the app runs ([listen]) pushes the remote page over what's
///   open: music keeps playing, Back returns there.
///
/// The owner's rule: a shortcut never changes Settings > Open on. Nothing
/// here (or in the remote-only start) is ever saved: it's this launch only.
class RemoteShortcut {
  RemoteShortcut._();

  static const _channel = MethodChannel('vespertv/remote_shortcut');

  /// Where the shortcuts exist: a phone or tablet (never a TV box, an Apple
  /// TV or a computer).
  static bool get here =>
      PlayOnTv.canSend && (Platform.isAndroid || Platform.isIOS);

  /// "Add to Home screen" on the page: Android only.
  static bool get canPin => here && Platform.isAndroid;

  @visibleForTesting
  static Future<bool> Function()? debugTakeLaunch;

  /// This launch came from a remote shortcut (asked once).
  static Future<bool> takeLaunch() async {
    final fake = debugTakeLaunch;
    if (fake != null) return fake();
    if (!here) return false;
    try {
      return await _channel.invokeMethod<bool>('takeLaunch') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// The app icon's long-press shortcut (Android; iPhone: Info.plist).
  static Future<void> publish() async {
    if (!here || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<bool>('publish');
    } catch (_) {}
  }

  /// Asks the launcher to put the remote on the Home screen: false when it
  /// can't (Android 7, a launcher without pinned shortcuts).
  static Future<bool> pin() async {
    if (!canPin) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('canPin') ?? false;
      if (!ok) return false;
      return await _channel.invokeMethod<bool>('pin') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// [open] runs for a shortcut tapped while the app runs.
  static void listen(void Function() open) {
    if (!here) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'open') open();
      return null;
    });
  }
}
