import 'package:flutter/services.dart';

import '../utils/desktop_platform.dart';

/// Real device memory info from Android's ActivityManager — see
/// MainActivity.kt's doc comment for why this needs a small native call
/// (Flutter has no built-in way to ask "how much RAM does this device
/// have").
class DeviceMemoryInfo {
  const DeviceMemoryInfo(
      {required this.totalMemBytes,
      required this.isLowRamDevice,
      this.availMemBytes,
      this.lowMemory});

  final int totalMemBytes;

  /// Free RAM right now and Android's own "the system is low" flag
  /// (Send log diagnostics).
  final int? availMemBytes;
  final bool? lowMemory;

  /// Android's own official "is this a memory-constrained device" flag
  /// (`ActivityManager.isLowRamDevice()`) — accounts for OEM-specific
  /// thresholds better than a flat GB cutoff would on its own.
  final bool isLowRamDevice;

  double get totalMemGB => totalMemBytes / (1024 * 1024 * 1024);
}

class DeviceMemoryService {
  static const _channel = MethodChannel('com.nox.nox_iptv/device_memory');

  /// Null on any failure (non-Android platform, channel not implemented,
  /// unexpected native exception) — callers must fall back to a safe,
  /// conservative default rather than guess or crash.
  static Future<DeviceMemoryInfo?> getMemoryInfo() async {
    try {
      final result =
          await _channel.invokeMapMethod<String, dynamic>('getMemoryInfo');
      if (result == null) return null;
      return DeviceMemoryInfo(
        totalMemBytes: result['totalMemBytes'] as int,
        isLowRamDevice: result['isLowRamDevice'] as bool,
        availMemBytes: result['availMemBytes'] as int?,
        lowMemory: result['lowMemory'] as bool?,
      );
    } catch (_) {
      return null;
    }
  }

  /// Why the app's last processes ended, newest first (Android 11+; empty
  /// elsewhere). Send log only: a low-memory kill leaves no line in the
  /// app's own log.
  static Future<List<String>> lastExits() async {
    try {
      return await _channel.invokeListMethod<String>('lastExits') ?? const [];
    } catch (_) {
      return const [];
    }
  }

  /// Send log: `free=812MB of 1918MB low=false`, or null when unknown.
  static Future<String?> describeFree() async {
    final info = await getMemoryInfo();
    final avail = info?.availMemBytes;
    if (avail == null) return null;
    return 'free=${avail >> 20}MB of ${info!.totalMemBytes >> 20}MB '
        'low=${info.lowMemory ?? false}';
  }
}

/// Whether this device is a television — asked natively because screen
/// size can't answer it. See MainActivity.kt: the "auto" layout mode used
/// to compare MediaQuery's width against a fixed logical-pixel threshold,
/// and a 1080p TV at 2x density reports 960dp, so every TV box and Fire
/// Stick fell under it and got the phone layout on first launch.
class DeviceTypeService {
  static const _channel = MethodChannel('com.nox.nox_iptv/device_type');

  /// False on any failure, so a device that can't answer falls back to the
  /// previous size-based behaviour rather than forcing a TV layout onto a
  /// phone.
  static Future<bool> isTelevision() async {
    // Apple TV has no Kotlin channel; it is always a TV.
    if (isAppleTv) return television = true;
    try {
      return television =
          await _channel.invokeMethod<bool>('isTelevision') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// The last [isTelevision] answer, for synchronous callers (asked at
  /// startup in main.dart before anything plays).
  static bool television = false;

  /// The name the user gave this device in Android's settings, null when
  /// there is none or it can't be read (before Android 7.1, errors).
  static Future<String?> deviceName() async {
    try {
      final name = await _channel.invokeMethod<String>('deviceName');
      return name == null || name.trim().isEmpty ? null : name.trim();
    } catch (_) {
      return null;
    }
  }

  /// Android's API level (25 = Android 7.1 / Fire OS 6), 0 when unknown.
  static Future<int> sdkInt() async {
    try {
      return await _channel.invokeMethod<int>('sdkInt') ?? 0;
    } catch (_) {
      return 0;
    }
  }
}
