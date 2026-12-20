// A phone's swipes over the full-screen player (owner, 2026-12-18): up /
// down = channel, left / right = volume, a swipe right from the left fifth =
// the side panel.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/widgets/player_swipes.dart';

class _Volume implements PlayerSwipeVolume {
  double level = 0.5;
  final sets = <double>[];

  @override
  Future<double?> read() async => level;

  @override
  void set(double v) {
    sets.add(v);
    level = v;
  }
}

void main() {
  late List<int> zaps;
  late int opened;
  late int closed;
  late _Volume volume;

  Future<void> pump(WidgetTester tester,
      {bool panelOpen = false, bool live = true, Widget? over}) async {
    tester.view.physicalSize = const Size(800, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    zaps = [];
    opened = 0;
    closed = 0;
    volume = _Volume();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PlayerSwipes(
          onZap: live ? zaps.add : null,
          volume: volume,
          onPanelSwipe: live && !panelOpen ? () => opened++ : null,
          onPanelClose: () => closed++,
          panelOpen: panelOpen,
          child: Stack(children: [
            const Positioned.fill(child: ColoredBox(color: Colors.black)),
            if (over != null) over,
          ]),
        ),
      ),
    ));
  }

  testWidgets('swipe up = the next channel, down = the previous',
      (tester) async {
    await pump(tester);
    await tester.dragFrom(const Offset(400, 300), const Offset(0, -120));
    await tester.pumpAndSettle();
    expect(zaps, [1]);
    await tester.dragFrom(const Offset(400, 100), const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(zaps, [1, -1]);
    // A small move is not a swipe.
    await tester.dragFrom(const Offset(400, 200), const Offset(0, -30));
    await tester.pumpAndSettle();
    expect(zaps, [1, -1]);
  });

  testWidgets('a quick flick changes the channel too', (tester) async {
    await pump(tester);
    await tester.flingFrom(const Offset(400, 250), const Offset(0, -50), 2000);
    await tester.pumpAndSettle();
    expect(zaps, [1]);
  });

  testWidgets('not live: no channel swipes', (tester) async {
    await pump(tester, live: false);
    await tester.dragFrom(const Offset(400, 300), const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(zaps, isEmpty);
  });

  testWidgets('left / right outside the left fifth = volume, with a bar',
      (tester) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('player-swipe-volume')), findsOneWidget);
    final gesture = await tester.startGesture(const Offset(400, 200));
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(160, 0));
    await tester.pump();
    // 160 + 40 px of 800 x 0.8 = +31 % (the drag slop eats a little).
    expect(volume.level, greaterThan(0.7));
    expect(find.text('${(volume.level * 100).round()}%'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(opened, 0);
    // Down again, never under 0.
    await tester.dragFrom(const Offset(700, 200), const Offset(-600, 0));
    await tester.pump();
    expect(volume.level, 0);
    expect(find.text('0%'), findsOneWidget);
    // The bar goes away by itself.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final bar = tester.widget<AnimatedOpacity>(find.ancestor(
        of: find.byKey(const ValueKey('player-swipe-volume')),
        matching: find.byType(AnimatedOpacity)));
    expect(bar.opacity, 0);
  });

  testWidgets('a swipe right from the left fifth opens the side panel',
      (tester) async {
    await pump(tester);
    await tester.dragFrom(const Offset(80, 200), const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(opened, 1);
    expect(volume.sets, isEmpty);
  });

  testWidgets('the panel open: a swipe left closes it, no volume',
      (tester) async {
    await pump(tester, panelOpen: true);
    await tester.dragFrom(const Offset(500, 200), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(closed, 1);
    expect(volume.sets, isEmpty);
    // No channel swipes under an open panel either.
    await tester.dragFrom(const Offset(600, 300), const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(zaps, isEmpty);
  });

  testWidgets('a control on top keeps its own drag (the seek bar)',
      (tester) async {
    var seek = 0.0;
    await pump(tester,
        over: Positioned(
          left: 100,
          right: 100,
          bottom: 20,
          child: StatefulBuilder(
            builder: (context, setState) =>
                Slider(value: seek, onChanged: (v) => setState(() => seek = v)),
          ),
        ));
    final slider = tester.getCenter(find.byType(Slider));
    await tester.dragFrom(slider, const Offset(150, 0));
    await tester.pumpAndSettle();
    expect(seek, greaterThan(0.5));
    expect(volume.sets, isEmpty);
  });
}
