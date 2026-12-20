// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nox_iptv/l10n/l10n.dart';
import 'package:nox_iptv/widgets/remote_touch_pad.dart';
import 'package:nox_iptv/widgets/vesper_remote_parts.dart';

/// Owner, 2026-12-16: a touch pad instead of the D-pad on Vesper Remote,
/// like the Siri Remote / Google TV's remote app. Same keys as the D-pad.
void main() {
  late List<String> sent;
  late TouchPadGestures pad;

  setUp(() {
    L10n.code = 'en';
    sent = [];
    pad = TouchPadGestures(
        onKey: (zone, down) => sent.add('${zone.name}${down ? 'v' : '^'}'));
  });

  test('swipe right = one Right press', () {
    pad.down(const Offset(100, 100), 0);
    pad.move(const Offset(115, 102), 20);
    pad.move(const Offset(135, 104), 40);
    pad.up(60);
    expect(sent, ['rightv', 'right^']);
  });

  test('a longer swipe: one more press per step travelled', () {
    pad.down(const Offset(100, 100), 0);
    for (var y = 100.0; y >= 100 - 30 - 2 * TouchPadGestures.step; y -= 5) {
      pad.move(Offset(101, y), 0);
    }
    pad.up(50);
    expect(sent, ['upv', 'up^', 'upv', 'up^', 'upv', 'up^']);
  });

  test('tap = OK down + up', () {
    pad.down(const Offset(100, 100), 0);
    pad.move(const Offset(104, 103), 30);
    pad.tick(60);
    pad.up(120);
    expect(sent, ['okv', 'ok^']);
  });

  test('long press = OK held until the finger lifts', () {
    pad.down(const Offset(100, 100), 0);
    pad.tick(300);
    expect(sent, isEmpty);
    pad.tick(TouchPadGestures.longPressMs);
    expect(sent, ['okv']);
    pad.tick(900);
    pad.move(const Offset(160, 100), 950);
    pad.up(1200);
    expect(sent, ['okv', 'ok^']);
  });

  test('swipe right then keep still = ONE Right held until the lift', () {
    final at = <String, int>{};
    var now = 0;
    final held = <RemotePadZone>[];
    pad = TouchPadGestures(
        onKey: (zone, down) {
          sent.add('${zone.name}${down ? 'v' : '^'}');
          at['${zone.name}${down ? 'v' : '^'}'] = now;
        },
        onHold: held.add);
    pad.down(const Offset(100, 100), now);
    now = 20;
    pad.move(const Offset(130, 101), now);
    // Still, with a little jitter: no more presses.
    for (now = 50; now <= 900; now += 30) {
      pad.move(Offset(130 + (now % 3).toDouble(), 102), now);
      pad.tick(now);
    }
    expect(sent, ['rightv']);
    expect(held, [RemotePadZone.right]);
    pad.up(now);
    expect(sent, ['rightv', 'right^']);
    expect(at['right^']! - at['rightv']!, greaterThanOrEqualTo(550));
  });

  test('a swipe kept down 250 ms then lifted = one complete press at the lift',
      () {
    pad.down(const Offset(100, 100), 0);
    pad.move(const Offset(140, 100), 20);
    for (var ms = 50; ms <= 250; ms += 30) {
      pad.tick(ms);
    }
    // Nothing down while the finger is on the glass: no key repeats on the TV.
    expect(sent, isEmpty);
    pad.up(270);
    expect(sent, ['rightv', 'right^']);
  });

  test('a 3-step swipe = 3 complete presses, none left down', () {
    pad.down(const Offset(100, 100), 0);
    pad.move(const Offset(130, 100), 10);
    expect(sent, isEmpty);
    pad.move(const Offset(175, 100), 20);
    pad.move(const Offset(220, 100), 30);
    expect(sent, ['rightv', 'right^', 'rightv', 'right^']);
    pad.up(40);
    expect(sent, ['rightv', 'right^', 'rightv', 'right^', 'rightv', 'right^']);
  });

  test('a quick swipe = one press, let go at the lift', () {
    final held = <RemotePadZone>[];
    pad = TouchPadGestures(
        onKey: (zone, down) => sent.add('${zone.name}${down ? 'v' : '^'}'),
        onHold: held.add);
    pad.down(const Offset(100, 100), 0);
    pad.move(const Offset(140, 100), 40);
    pad.tick(90);
    pad.up(120);
    expect(sent, ['rightv', 'right^']);
    expect(held, isEmpty);
  });

  test('held: drifting on keeps the hold, a swipe back presses the other way',
      () {
    pad.down(const Offset(100, 100), 0);
    pad.move(const Offset(130, 100), 10);
    pad.tick(400);
    pad.move(const Offset(200, 100), 450); // further the same way: held still
    expect(sent, ['rightv']);
    pad.move(const Offset(150, 100), 500); // back the other way
    // Let go; the step back is decided, sent as a press at the lift.
    expect(sent, ['rightv', 'right^']);
    pad.up(520);
    expect(sent, ['rightv', 'right^', 'leftv', 'left^']);
  });

  test('a cancelled long press lets OK go; a cancelled swipe sends nothing',
      () {
    pad.down(const Offset(0, 0), 0);
    pad.tick(500);
    pad.cancel();
    expect(sent, ['okv', 'ok^']);
    sent.clear();
    pad.down(const Offset(0, 0), 0);
    pad.move(const Offset(5, 0), 10);
    pad.cancel();
    expect(sent, isEmpty);
  });

  testWidgets('the widget: a swipe on the pad sends Right', (tester) async {
    final keys = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: RemoteTouchPad(
          size: 240,
          onDown: (z) => keys.add('${z.name}v'),
          onUp: (z) => keys.add('${z.name}^'),
        ),
      ),
    ));
    final c = tester.getCenter(find.byType(RemoteTouchPad));
    final g = await tester.startGesture(c);
    await g.moveBy(const Offset(20, 0));
    await g.moveBy(const Offset(20, 0));
    await g.up();
    await tester.pump(const Duration(milliseconds: 400));
    expect(keys, ['rightv', 'right^']);
    expect(RemotePadZone.values, contains(RemotePadZone.right));
  });
}
