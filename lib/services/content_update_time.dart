// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
import 'dart:math';

import '../utils/time_format.dart';
import 'storage_service.dart';

/// Playlist Manager > Update content at a set time (Android, off by
/// default). Critical (Discord, a Shield, 2 TVs + a phone + a home server on
/// one sync; his Tuliprox refreshes ~04:00): "update my content at 04:30
/// every morning". One household time (synced); each device adds its own
/// [offsetOf] minutes. The alarm and the waiting while the box is in use are
/// native (`ContentTimeAlarm.kt`); this side keeps the value and its rules.
class ContentUpdateTime {
  ContentUpdateTime._();

  /// A device's minutes after the household's time are 0..[maxOffset].
  static const maxOffset = 10;

  /// "4:30", "04:30", "4:30 am", "16h30", "1630" -> "04:30" / "16:30";
  /// "off", "", "none", null -> null. Anything else throws [FormatException].
  static String? normalize(Object? raw) {
    final t = '${raw ?? ''}'.trim().toLowerCase();
    if (t.isEmpty ||
        const ['off', 'none', 'never', 'false', 'no'].contains(t)) {
      return null;
    }
    final m = RegExp(r'^(\d{1,2})(?:[:h.]?(\d{2}))?\s*(am|pm|a\.m\.|p\.m\.)?$')
        .firstMatch(t);
    if (m == null) throw FormatException('Not a time: $raw');
    var h = int.parse(m[1]!);
    final min = int.parse(m[2] ?? '0');
    final ampm = m[3];
    if (ampm != null) {
      if (h < 1 || h > 12) throw FormatException('Not a time: $raw');
      final pm = ampm.startsWith('p');
      h = h % 12 + (pm ? 12 : 0);
    }
    if (h > 23 || min > 59) throw FormatException('Not a time: $raw');
    return '${h.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')}';
  }

  /// (hour, minute) of a saved "HH:mm"; null when off or unreadable.
  static (int, int)? parts(String? hhmm) {
    if (hhmm == null) return null;
    try {
      final n = normalize(hhmm);
      if (n == null) return null;
      return (int.parse(n.substring(0, 2)), int.parse(n.substring(3)));
    } on FormatException {
      return null;
    }
  }

  /// This device's minutes, picked once at random and kept (device-only).
  static Future<int> offsetOf(StorageService storage, {Random? random}) async {
    final kept = storage.getContentTimeOffset();
    if (kept != null && kept >= 0 && kept <= maxOffset) return kept;
    final picked = (random ?? Random()).nextInt(maxOffset + 1);
    await storage.setContentTimeOffset(picked);
    return picked;
  }

  /// The next run after [now]: today's time + [offset] minutes when still
  /// ahead, else the next day's. Worked out on each date's wall clock, so a
  /// DST change keeps 04:30 at 04:30 (the same rule as the native alarm).
  static DateTime nextRun(String hhmm, int offset, DateTime now) {
    final (h, m) = parts(hhmm)!;
    DateTime on(int dayShift) =>
        DateTime(now.year, now.month, now.day + dayShift, h, m + offset);
    for (var shift = -1; shift <= 2; shift++) {
      final at = on(shift);
      if (at.isAfter(now.add(const Duration(seconds: 30)))) return at;
    }
    return on(1);
  }

  /// The time as the clock setting shows it ("04:30" / "4:30 AM").
  static String label(String hhmm) {
    final (h, m) = parts(hhmm)!;
    return TimeFormat.hm.format(DateTime(2000, 1, 1, h, m));
  }

  /// Every quarter hour, for the picker (a time set elsewhere is added).
  static List<String> choices({String? current}) {
    final out = <String>[
      for (var q = 0; q < 24 * 4; q++)
        '${(q ~/ 4).toString().padLeft(2, '0')}:'
            '${(q % 4 * 15).toString().padLeft(2, '0')}',
    ];
    if (current != null && !out.contains(current)) {
      out
        ..add(current)
        ..sort();
    }
    return out;
  }
}
