import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/widgets/splash_scene.dart';

/// Renders the splash at a few moments (preview frames, not a golden).
void main() {
  testWidgets('render frames', (tester) async {
    final out = Platform.environment['SPLASH_OUT'];
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.runAsync(() async {
      await tester.pumpWidget(MaterialApp(
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
              key: key,
              child: const Scaffold(
                  backgroundColor: Colors.black,
                  body: SplashScene(below: SizedBox(height: 60))))));
      // Let the asset decode.
      for (var i = 0; i < 20; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
      }
    });
    Future<void> shot(String name) async {
      if (out == null) return;
      await tester.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 1);
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        await File('$out/$name.png').writeAsBytes(data!.buffer.asUint8List());
      });
    }

    await tester.pump(const Duration(milliseconds: 150));
    await shot('a_intro');
    await tester.pump(const Duration(milliseconds: 1000));
    await shot('b_settled');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 450));
    await shot('c_sweep');
    await tester.pump(const Duration(milliseconds: 650));
    await shot('d_flare');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 400));
    await shot('e_streak');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
