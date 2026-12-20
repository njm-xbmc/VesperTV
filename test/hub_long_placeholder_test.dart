// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/archive_playback.dart' show archiveRuntime;
import 'package:nox_iptv/services/archive_ready_watch.dart';

/// A debrid's "not ready" clip longer than 90 s (Samsung S22, 1.0.76+1298,
/// LOG-DEDW4W): a "12 GB" stream played 2:00 and Trakt got "stop 100 %".
void main() {
  const gb12 = 12 * 1000 * 1000 * 1000;
  const twoMin = Duration(minutes: 2);
  final watch = ArchiveReadyWatch.instance;

  group('clipReason', () {
    test('a 2:00 clip for a 12 GB stream is a placeholder', () {
      expect(ArchiveReadyWatch.clipReason(twoMin, bytes: gb12),
          '2:00 clip for a 12.0 GB stream');
    });
    test('a 2:00 clip of a 118 min title, size unknown, is a placeholder', () {
      expect(
          ArchiveReadyWatch.clipReason(twoMin,
              runtime: const Duration(minutes: 118)),
          '2:00 clip for a 118 min title');
    });
    test('a real 3-minute short (runtime 3) is never one', () {
      expect(
          ArchiveReadyWatch.clipReason(const Duration(minutes: 3),
              bytes: gb12, runtime: const Duration(minutes: 3)),
          isNull);
      expect(
          ArchiveReadyWatch.clipReason(const Duration(seconds: 50),
              runtime: const Duration(minutes: 1)),
          isNull);
    });
    test('under 90 s is still one, with nothing known', () {
      expect(ArchiveReadyWatch.clipReason(const Duration(seconds: 30)), '');
    });
    test('2:00 with nothing big said, or 5 min and more, is the title', () {
      expect(ArchiveReadyWatch.clipReason(twoMin), isNull);
      expect(ArchiveReadyWatch.clipReason(twoMin, bytes: 200 * 1000 * 1000),
          isNull);
      expect(
          ArchiveReadyWatch.clipReason(const Duration(minutes: 5), bytes: gb12),
          isNull);
      expect(
          ArchiveReadyWatch.clipReason(twoMin,
              runtime: const Duration(minutes: 15)),
          isNull);
    });
  });

  test('a registered Media Hub play uses what the stream said', () {
    watch.register('archive::a', metaId: 'tt1', url: 'u', bytes: gb12);
    expect(watch.isClip('archive::a', twoMin), isTrue);
    watch.register('archive::b',
        metaId: 'tt2', url: 'u', runtime: const Duration(minutes: 3));
    expect(watch.isClip('archive::b', const Duration(minutes: 3)), isFalse);
    // Not a Media Hub play.
    expect(watch.isClip('p::other', twoMin), isFalse);
  });

  test('runtime text', () {
    expect(archiveRuntime('120 min'), const Duration(minutes: 120));
    expect(archiveRuntime('2h 5min'), const Duration(minutes: 125));
    expect(archiveRuntime('45m'), const Duration(minutes: 45));
    expect(archiveRuntime('1h'), const Duration(hours: 1));
    expect(archiveRuntime('90'), const Duration(minutes: 90));
    expect(archiveRuntime(''), isNull);
    expect(archiveRuntime(null), isNull);
    expect(archiveRuntime('N/A'), isNull);
  });
}
