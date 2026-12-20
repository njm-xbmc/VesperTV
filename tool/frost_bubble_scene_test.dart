// A measuring tool, not part of the suite: a fixed scene of guide bubbles
// (no clock in it), written as a PNG to compare two builds of the glass.
// Run: flutter test tool/frost_bubble_scene_test.dart --dart-define=OUT=<file.png>
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/widgets/frost_glass.dart';

const out = String.fromEnvironment('OUT');

void main() {
  testWidgets('bubble scene', (tester) async {
    if (out.isEmpty) fail('Pass --dart-define=OUT=<file.png>');
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    Widget row(List<FrostKind> kinds, List<double> widths) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            for (var i = 0; i < kinds.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: SizedBox(
                    width: widths[i],
                    height: 58,
                    child: FrostGlass(kind: kinds[i], radius: 9)),
              ),
          ]),
        );
    Widget block(Color background, FrostKind kind) => ColoredBox(
          color: background,
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              row([kind, kind, kind], [180, 120, 90]),
              row([kind, FrostKind.bubbleFocus, kind], [120, 180, 90]),
              row([kind, kind, kind], [90, 180, 120]),
            ]),
          ),
        );
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        key: key,
        child: ColoredBox(
          color: const Color(0xFF000000),
          child: Wrap(children: [
            // The smoked panel over a dark wallpaper, as on the box.
            block(const Color(0xFF16181E), FrostKind.bubble),
            block(const Color(0xFF3A3F4A), FrostKind.bubble),
            // Over video: black and white frames.
            block(const Color(0xFF000000), FrostKind.bubbleOnVideo),
            block(const Color(0xFFFFFFFF), FrostKind.bubbleOnVideo),
          ]),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    final bytes = await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      return (await image.toByteData(format: ui.ImageByteFormat.png))!;
    });
    File(out).writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
