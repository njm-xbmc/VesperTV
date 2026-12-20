// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';

import '../l10n/l10n.dart';
import 'app_exit.dart';
import 'desktop_window.dart';
import 'music_server/music_server.dart';
import 'storage_service.dart';

/// Windows: V-Musik settings > V-Musik server > Keep running when VesperTV is
/// closed (owner, 2026-12-09: "it stays alive on Windows and run as a small
/// server for iPhone or TvOS users"). While it's on and the server is on:
///
/// * an icon in the notification area (beside the clock): click = open,
///   right-click = a menu with the server's state, Open VesperTV and Quit;
/// * closing the window (its X, Alt+F4, Exit VesperTV, Back's exit) hides
///   it there instead of quitting ([AppExit.hideInstead]); videos stop, the
///   server and V-Musik's own music go on;
/// * Start with Windows: the per-user Run key starts VesperTV hidden there
///   (`--background`, no window at all);
/// * while an iPhone / Apple TV plays ([MusicServer.listening]), the PC
///   doesn't go to sleep (the screen still turns off).
///
/// The icon, the Run key and the sleep request are the Windows runner's
/// (windows/runner/desktop_tray.cpp, channel `vespertv/desktop_tray`); a
/// second VesperTV started meanwhile shows this one and ends (main.cpp).
class DesktopTray {
  DesktopTray._();

  static const _channel = MethodChannel('vespertv/desktop_tray');

  @visibleForTesting
  static bool? debugSupported;

  static bool get supported =>
      debugSupported ?? (!kIsWeb && Platform.isWindows);

  static StorageService? _storage;
  static MusicServer? _server;
  static Future<void> Function()? _stopVideo;
  static Timer? _poll;

  /// The window is in the notification area now.
  static bool hidden = false;

  static bool _iconShown = false;
  static String _status = '';
  static bool _awake = false;

  /// A phone's Vesper Remote is connected: the PC and its screen stay on
  /// (its keys don't count as someone at the PC to Windows). Beside the
  /// server's own request; with or without the icon.
  static Future<void> holdScreen(bool on) async {
    if (!supported) return;
    try {
      await _channel.invokeMethod<void>('keepScreenOn', on);
      debugPrint('DesktopTray: ${on ? 'a remote is connected, the screen '
          'stays on' : 'no remote left, the screen may turn off again'}');
    } catch (e) {
      debugPrint('DesktopTray: keep the screen on: $e');
    }
  }

  /// The setting (this PC only).
  static bool keepRunningChosen(StorageService storage) =>
      storage.getMusicServerBackground();

  /// Closing hides the window now: the setting and a server that's on.
  static bool get keepsRunning =>
      supported &&
      (_storage?.getMusicServerBackground() ?? false) &&
      (_server?.on ?? false);

  /// Before the first frame (DesktopWindow.init): started by Start with
  /// Windows with the setting on = the window stays hidden.
  static Future<bool> startHidden(bool keepRunning) async {
    if (!supported || !keepRunning) return false;
    try {
      hidden = await _channel.invokeMethod<bool>('startedHidden') ?? false;
    } catch (_) {
      hidden = false;
    }
    if (hidden) {
      debugPrint('DesktopTray: started with Windows, in the notification area');
    }
    return hidden;
  }

  /// The app root, once the server exists. [stopVideo]: what closing to the
  /// notification area stops (players, the mini player).
  static void attach({
    required StorageService storage,
    required MusicServer server,
    required Future<void> Function() stopVideo,
  }) {
    if (!supported) return;
    _storage = storage;
    _server = server;
    _stopVideo = stopVideo;
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'open':
          await show();
        case 'quit':
          debugPrint('DesktopTray: Quit from the notification area');
          await AppExit.quit(force: true);
      }
      return null;
    });
    AppExit.hideInstead = hideInsteadOfQuit;
    server.addListener(_changed);
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(seconds: 20), (_) => _changed());
    _changed();
  }

  static void _changed() => unawaited(_update());

  static Future<void> _update() async {
    final want = keepsRunning;
    final listening = want && (_server?.listening ?? false);
    try {
      if (want) {
        final status = listening
            ? tr('V-Musik server: playing')
            : tr('V-Musik server: on');
        if (!_iconShown || status != _status) {
          _status = status;
          _iconShown = await _channel.invokeMethod<bool>('show', {
                'tip': 'VesperTV',
                'status': status,
                'open': tr('Open VesperTV'),
                'quit': tr('Quit'),
              }) ??
              false;
        }
      } else if (_iconShown) {
        await _channel.invokeMethod<void>('hide');
        _iconShown = false;
        _status = '';
      }
      if (listening != _awake) {
        _awake = listening;
        await _channel.invokeMethod<void>('keepAwake', listening);
        debugPrint('DesktopTray: ${listening ? 'someone plays from the '
            'V-Musik server, the PC stays awake' : 'nobody plays, the PC may '
            'sleep again'}');
      }
    } catch (e) {
      debugPrint('DesktopTray: $e');
    }
    // Hidden with nothing to keep it there (the server turned off, a hidden
    // start with the server off): the window comes back.
    if (hidden && !want) await show();
  }

  /// [AppExit.quit] asks this first: true = the window went to the
  /// notification area.
  static Future<bool> hideInsteadOfQuit() async {
    if (!keepsRunning) return false;
    try {
      await _stopVideo?.call();
    } catch (e) {
      debugPrint('DesktopTray: stopping the video failed: $e');
    }
    await windowManager.hide();
    hidden = true;
    debugPrint('DesktopTray: closed to the notification area, the V-Musik '
        'server keeps running');
    await _update();
    return true;
  }

  /// The icon, its menu's Open, or a second launch: the window again, as it
  /// was (full screen or windowed).
  static Future<void> show() async {
    final was = hidden;
    hidden = false;
    try {
      await windowManager.show();
      await windowManager.focus();
      if (!DesktopWindow.windowed.value &&
          !await windowManager.isFullScreen()) {
        await windowManager.setFullScreen(true);
      }
    } catch (e) {
      debugPrint('DesktopTray: showing the window failed: $e');
    }
    if (was) debugPrint('DesktopTray: window shown again');
  }

  /// The setting. Off also takes VesperTV out of Windows' startup.
  static Future<void> setKeepRunning(StorageService storage, bool on) async {
    await storage.setMusicServerBackground(on);
    if (!on) await setStartsWithWindows(false);
    debugPrint('DesktopTray: keep running when closed ${on ? 'on' : 'off'}');
    await _update();
  }

  /// Start with Windows: the per-user Run key names this exe.
  static Future<bool> startsWithWindows() async {
    if (!supported) return false;
    try {
      return await _channel.invokeMethod<bool>('startsWithWindows') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> setStartsWithWindows(bool on) async {
    if (!supported) return false;
    try {
      final ok =
          await _channel.invokeMethod<bool>('setStartsWithWindows', on) ??
              false;
      debugPrint('DesktopTray: start with Windows ${on ? 'on' : 'off'}'
          '${ok ? '' : ' (refused)'}');
      return ok;
    } catch (e) {
      debugPrint('DesktopTray: start with Windows: $e');
      return false;
    }
  }

  @visibleForTesting
  static Future<void> debugUpdate() => _update();

  @visibleForTesting
  static void debugReset() {
    _poll?.cancel();
    _poll = null;
    _server?.removeListener(_changed);
    _storage = null;
    _server = null;
    _stopVideo = null;
    hidden = false;
    _iconShown = false;
    _status = '';
    _awake = false;
    AppExit.hideInstead = null;
  }
}
