// A measuring tool, not part of the suite: how far each bubble's shadow
// reaches. Run: flutter test tool/frost_bubble_margin_test.dart
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/widgets/frost_glass.dart';

void main() {
  testWidgets('bubble shadow reach', (tester) async {
    const pad = 48.0, dpr = 2.0;
    for (final kind in [
      FrostKind.bubble,
      FrostKind.bubbleOnVideo,
      FrostKind.bubbleFocus,
      FrostKind.focus,
    ]) {
      for (final size in const [Size(300, 58), Size(120, 40)]) {
        final radius = kind == FrostKind.focus ? 8.0 : 9.0;
        final w = ((size.width + 2 * pad) * dpr).round();
        final h = ((size.height + 2 * pad) * dpr).round();
        final bytes = await tester.runAsync(() async {
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder)
            ..scale(dpr)
            ..translate(pad, pad);
          paintFrostGlass(canvas, size, kind, radius);
          final image = await recorder.endRecording().toImage(w, h);
          return (await image.toByteData())!;
        });
        int alpha(int x, int y) => bytes!.getUint8((y * w + x) * 4 + 3);
        // The strongest alpha at each distance (logical px) past a side.
        int maxBeyond(String side, double d) {
          var m = 0;
          final left = (pad * dpr).round(), top = (pad * dpr).round();
          final right = left + (size.width * dpr).round();
          final bottom = top + (size.height * dpr).round();
          final dd = (d * dpr).round();
          for (var y = 0; y < h; y++) {
            for (var x = 0; x < w; x++) {
              final out = switch (side) {
                'left' => x < left - dd,
                'right' => x >= right + dd,
                'top' => y < top - dd,
                _ => y >= bottom + dd,
              };
              if (out && alpha(x, y) > m) m = alpha(x, y);
            }
          }
          return m;
        }

        final line = StringBuffer('$kind ${size.width.toInt()}x'
            '${size.height.toInt()}: ');
        for (final side in ['left', 'right', 'top', 'bottom']) {
          final reach = <String>[];
          for (final d in [
            4.0,
            6.0,
            8.0,
            10.0,
            12.0,
            14.0,
            16.0,
            20.0,
            24.0,
            28.0,
            32.0
          ]) {
            reach.add('${d.toInt()}:${maxBeyond(side, d)}');
          }
          line.write('$side ${reach.join(' ')}; ');
        }
        // ignore: avoid_print
        print(line);
      }
    }
  });
}
