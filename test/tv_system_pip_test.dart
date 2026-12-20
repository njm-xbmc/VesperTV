// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/tv_pip.dart';
import 'package:nox_iptv/services/tv_system_pip.dart';

/// Android's own picture in picture as the TV PiP fallback (HVACMike, onn
/// 4K Pro: Google TV's home hides VesperTV's window; some Fire TVs have no
/// Display over other apps).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('which PiP a start uses', () {
    TvPipStyle? pick(TvPipStyle c,
            {bool window = false, bool system = false}) =>
        resolveTvPipStyle(c, windowOk: window, systemOk: system);

    test('Automatic: the window when allowed, else Android', () {
      expect(pick(TvPipStyle.automatic, window: true, system: true),
          TvPipStyle.window);
      expect(pick(TvPipStyle.automatic, system: true), TvPipStyle.system);
      expect(pick(TvPipStyle.automatic), isNull);
    });
    test('a forced style is used when the box has it', () {
      expect(pick(TvPipStyle.window, window: true, system: true),
          TvPipStyle.window);
      expect(pick(TvPipStyle.system, window: true, system: true),
          TvPipStyle.system);
    });
    test(
        "Android's PiP forced on a box without it (Homatics, box 1322) = "
        "VesperTV's window, not no PiP", () {
      expect(pick(TvPipStyle.system, window: true), TvPipStyle.window);
      expect(pick(TvPipStyle.system), isNull);
    });
    test(
        "VesperTV's window forced without Display over other apps = "
        "Android's PiP", () {
      expect(pick(TvPipStyle.window, system: true), TvPipStyle.system);
      expect(pick(TvPipStyle.window), isNull);
    });
  });

  group('TvSystemPip', () {
    final calls = <MethodCall>[];
    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
              const MethodChannel('vespertv/tv_system_pip'), (call) async {
        calls.add(call);
        return call.method == 'enter' ? 'ok' : null;
      });
    });
    tearDown(() => TvSystemPip.instance.debugReset());

    testWidgets('enter: small with the aspect; keys swallowed; full size back',
        (tester) async {
      final got = <KeyEvent>[];
      await tester.pumpWidget(MaterialApp(
        home: Focus(
          autofocus: true,
          onKeyEvent: (_, e) {
            got.add(e);
            return KeyEventResult.handled;
          },
          child: const SizedBox.expand(),
        ),
      ));
      await tester.pump();
      var closed = 0;
      final pip = TvSystemPip.instance;
      expect(await pip.enter(2.0, onClosed: () => closed++), 'ok');
      expect(calls.single.arguments, {'aspect': 2.0});
      expect(pip.active.value, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(got, isEmpty);
      // Back to full size: the player as it was, nothing closed.
      await pip.debugNative('modeChanged', false);
      expect(pip.active.value, isFalse);
      expect(closed, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(got, isNotEmpty);
    });

    test('closed: onClosed runs once, active off', () async {
      var closed = 0;
      final pip = TvSystemPip.instance;
      await pip.enter(16 / 9, onClosed: () => closed++);
      await pip.debugNative('closed');
      await pip.debugNative('closed');
      expect(closed, 1);
      expect(pip.active.value, isFalse);
    });
  });
}
