// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/widgets/player_controls.dart';

/// LOG-SWFYNR ("ESPN (CLARO TV+)", ClearKey #KODIPROP, test build 1331):
/// a 320x240 H.264 track "no decoder can play" was its DRM. The player says
/// [UNSUPPORTED_DRM: ...] now, and the screen says it's the protection.
void main() {
  setUp(() => L10n.code = 'en');
  const raw = "This video's protection can't be opened on this device "
      '[UNSUPPORTED_DRM: video/avc avc1.64000d 320x240 schemes=playready,widevine]';

  test('the protection, never "probably 4K HDR"', () {
    final text = friendlyPlaybackError(raw);
    expect(text, contains('protection (DRM)'));
    expect(text, isNot(contains('4K')));
  });

  test('not retried (like a decoder error)', () {
    expect(isDecoderPlaybackError(raw), isTrue);
  });

  test('a real decoder error keeps its text', () {
    final text = friendlyPlaybackError(
        'No decoder [UNSUPPORTED_VIDEO: video/hevc hvc1.2.4.L153 3840x2160]');
    expect(text, contains('4K'));
  });

  test('every language has it', () {
    final english = friendlyPlaybackError(raw);
    for (final code in ['fr', 'es', 'it', 'el', 'de', 'pl', 'pt', 'uk']) {
      L10n.code = code;
      expect(friendlyPlaybackError(raw), isNot(english), reason: code);
    }
  });
}
