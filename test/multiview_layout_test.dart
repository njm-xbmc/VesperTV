import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/widgets/multiview_header_cue.dart';
import 'package:nox_iptv/screens/multiview_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const tv = Size(1920, 1080);

  void expect16x9(Rect r) => expect(r.width / r.height, closeTo(16 / 9, 0.01));

  bool overlap(Rect a, Rect b) =>
      a.intersect(b).width > 0.5 && a.intersect(b).height > 0.5;

  test('1 screen: one centred 16:9 screen', () {
    final r = multiviewSlotRects(tv, 1);
    expect(r.whereType<Rect>(), hasLength(1));
    expect16x9(r[0]!);
    expect(r[0]!.center.dx, closeTo(tv.width / 2, 0.5));
  });

  test('2 screens: side by side, same size, centred, no overlap', () {
    final r = multiviewSlotRects(tv, 2);
    final a = r[0]!, b = r[1]!;
    expect16x9(a);
    expect(a.size, b.size);
    expect(a.top, b.top);
    expect(b.left, greaterThan(a.right));
    expect((a.left + b.right) / 2, closeTo(tv.width / 2, 0.5));
  });

  test('3 screens: two on top, the third centred under them', () {
    final r = multiviewSlotRects(tv, 3);
    expect(r[3], isNull);
    expect(r[2]!.top, greaterThan(r[0]!.bottom));
    expect(r[2]!.center.dx, closeTo(tv.width / 2, 0.5));
  });

  test('4 screens: a 2x2 grid inside the screen', () {
    final r = multiviewSlotRects(tv, 4).whereType<Rect>().toList();
    expect(r, hasLength(4));
    for (final a in r) {
      expect16x9(a);
      expect((Offset.zero & tv).intersect(a), a);
      for (final b in r) {
        if (!identical(a, b)) expect(overlap(a, b), isFalse);
      }
    }
  });

  test('enlarged: the chosen screen big on top, the others small under it', () {
    final r = multiviewSlotRects(tv, 3, enlarged: 1);
    final big = r[1]!;
    for (final i in [0, 2]) {
      expect(r[i]!.top, greaterThan(big.bottom));
      expect(r[i]!.width, lessThan(big.width / 2));
      expect(overlap(r[i]!, big), isFalse);
    }
    expect(r[0]!.left, lessThan(r[2]!.left));
    expect(big.bottom, lessThanOrEqualTo(tv.height));
    expect(r[0]!.bottom, lessThanOrEqualTo(tv.height));
  });

  test('full screen: only that screen, over the whole area', () {
    final r = multiviewSlotRects(tv, 4, fullscreen: 2, enlarged: 0);
    expect(r[2], Offset.zero & tv);
    expect([r[0], r[1], r[3]], everyElement(isNull));
  });

  test('portrait: at most 2 screens, stacked', () {
    const phone = Size(400, 860);
    final r = multiviewSlotRects(phone, 4, portrait: true);
    expect(r.whereType<Rect>(), hasLength(2));
    expect(r[1]!.top, greaterThan(r[0]!.bottom));
    expect(r[0]!.width, lessThanOrEqualTo(phone.width));
  });

  testWidgets('opens on one empty screen', (tester) async {
    tester.view.physicalSize = tv;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(
        {AppConstants.keyMultiviewHideTips: true});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = true;
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider.value(value: storage),
        ChangeNotifierProvider.value(value: prefs),
      ],
      child: const MaterialApp(home: MultiviewScreen()),
    ));
    await tester.pump(const Duration(seconds: 5));
    expect(find.byIcon(Icons.add_circle_outline), findsOneWidget);
  });

  testWidgets('the header cue shows, fades after 5 s, and is back when the '
      'header hides again', (tester) async {
    tester.view.physicalSize = tv;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(
        {AppConstants.keyMultiviewHideTips: true});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = true;
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider.value(value: storage),
        ChangeNotifierProvider.value(value: prefs),
      ],
      child: const MaterialApp(home: MultiviewScreen()),
    ));
    await tester.pump();
    double cue() => tester
        .widget<AnimatedOpacity>(find.descendant(
            of: find.byType(MultiviewHeaderCue),
            matching: find.byType(AnimatedOpacity)))
        .opacity;
    Future<void> wait(Duration d) async {
      await tester.pump(d);
      await tester.pump(const Duration(milliseconds: 500));
    }

    // The header is up at open; the cue takes its place when it hides.
    expect(find.byType(MultiviewHeaderCue), findsNothing);
    await wait(const Duration(seconds: 4));
    expect(cue(), 1);
    await wait(const Duration(seconds: 3));
    expect(cue(), 1);
    await wait(const Duration(seconds: 1));
    expect(cue(), 0);
    // Up opens the header as before; Down leaves it and it hides again.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await wait(const Duration(milliseconds: 300));
    expect(find.byType(MultiviewHeaderCue), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await wait(const Duration(milliseconds: 1600));
    expect(cue(), 1);
    await wait(const Duration(seconds: 5));
    expect(cue(), 0);
  });

  test('1 + 3: one big 16:9 screen, three small stacked on the right', () {
    final r = multiviewSlotRects(tv, 4, main: true);
    final big = r[0]!;
    expect16x9(big);
    for (var i = 1; i < 4; i++) {
      expect(r[i]!.left, greaterThan(big.right - 1));
      expect(overlap(r[i]!, big), isFalse);
    }
    expect(r[1]!.top, lessThan(r[2]!.top));
    expect(r[2]!.top, lessThan(r[3]!.top));
    expect(big.width / r[1]!.width, closeTo(2, 0.1));
  });

  test(
      'picture in picture: screen 1 over everything, the small ones on its '
      'right edge from the bottom up', () {
    final r = multiviewSlotRects(tv, 4, pip: [1, 2, 3]);
    expect(r[0], Offset.zero & tv);
    final small = [r[1]!, r[2]!, r[3]!];
    for (final s in small) {
      expect16x9(s);
      expect(s.width, closeTo(small.first.width, 0.01));
      expect(s.height, closeTo(small.first.height, 0.01));
      expect((Offset.zero & tv).intersect(s), s, reason: 'inside the screen');
      expect(s.right, closeTo(tv.width - 24, 0.5));
      expect(s.width, lessThan(tv.width / 3));
    }
    expect(r[1]!.bottom, closeTo(tv.height - 24, 0.5));
    expect(r[2]!.bottom, lessThan(r[1]!.top));
    expect(r[3]!.bottom, lessThan(r[2]!.top));
    expect(r[3]!.top, greaterThan(0));
  });

  test('picture in picture: only the small screens listed get a place', () {
    final r = multiviewSlotRects(tv, 4, pip: [3]);
    expect(r[0], Offset.zero & tv);
    expect([r[1], r[2]], everyElement(isNull));
    // The first small screen on show takes the bottom place.
    expect(r[3]!.bottom, closeTo(tv.height - 24, 0.5));
    expect(multiviewSlotRects(tv, 4, pip: const []).whereType<Rect>(),
        hasLength(1));
    // Full screen still shows one screen alone.
    final full = multiviewSlotRects(tv, 4, fullscreen: 2, pip: [1, 2, 3]);
    expect(full[2], Offset.zero & tv);
    expect([full[0], full[1], full[3]], everyElement(isNull));
  });

  testWidgets('picture in picture comes back: one screen over the whole area',
      (tester) async {
    tester.view.physicalSize = tv;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      AppConstants.keyMultiviewHideTips: true,
      AppConstants.keyMultiviewPip: true,
    });
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = true;
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider.value(value: storage),
        ChangeNotifierProvider.value(value: prefs),
      ],
      child: const MaterialApp(home: MultiviewScreen()),
    ));
    await tester.pump(const Duration(seconds: 5));
    // No empty boxes over the picture: the big screen alone.
    expect(find.byIcon(Icons.add_circle_outline), findsOneWidget);
    expect(tester.getRect(find.byType(MultiviewCellTile)), Offset.zero & tv);
    expect(find.text('Picture-in-picture'), findsOneWidget);
    expect(find.text('Add screen'), findsOneWidget);
  });

  test('Swap mode rotates playing screens through the big one', () {
    expect(swapRotation([0, 1, 2, 3], 1), [1, 2, 3, 0]);
    expect(swapRotation([0, 1, 2, 3], -1), [3, 0, 1, 2]);
    expect(swapRotation([0, 1, 3], 1), [1, 3, 0]);
    expect(swapRotation([0, 3], -1), [3, 0]);
  });
  group('9 screens', () {
    test('a 3x3 grid of 16:9 places in reading order, inside the screen', () {
      final r = multiviewSlotRects(tv, 9, nine: true);
      expect(r, hasLength(multiviewMaxScreens));
      final rects = r.whereType<Rect>().toList();
      expect(rects, hasLength(9));
      for (var i = 0; i < 9; i++) {
        final a = r[i]!;
        expect16x9(a);
        expect((Offset.zero & tv).intersect(a), a);
        for (var j = 0; j < 9; j++) {
          if (i != j) expect(overlap(a, r[j]!), isFalse);
        }
        expect(a.width, closeTo(r[0]!.width, 0.01));
      }
      // Rows left to right, then the next row.
      expect(r[1]!.left, greaterThan(r[0]!.right));
      expect(r[2]!.left, greaterThan(r[1]!.right));
      expect(r[3]!.top, greaterThan(r[0]!.bottom));
      expect(r[3]!.left, closeTo(r[0]!.left, 0.01));
      expect(r[8]!.top, greaterThan(r[5]!.bottom));
      // A third of the screen, about.
      expect(r[0]!.width, greaterThan(tv.width / 3 - 40));
    });

    test('fewer screens keep their 3x3 places; the rest have none', () {
      final all = multiviewSlotRects(tv, 9, nine: true);
      final five = multiviewSlotRects(tv, 5, nine: true);
      expect(five.whereType<Rect>(), hasLength(5));
      for (var i = 0; i < 5; i++) {
        expect(five[i], all[i]);
      }
      expect(five.sublist(5), everyElement(isNull));
      // Full screen still wins.
      final full = multiviewSlotRects(tv, 9, nine: true, fullscreen: 7);
      expect(full[7], Offset.zero & tv);
      expect(full.whereType<Rect>(), hasLength(1));
    });

    test('every layout gives 9 places (empty ones null)', () {
      expect(multiviewSlotRects(tv, 4), hasLength(multiviewMaxScreens));
      expect(multiviewSlotRects(tv, 4, main: true).sublist(4),
          everyElement(isNull));
    });

    test('arrows walk the grid by place', () {
      const l = LogicalKeyboardKey.arrowLeft,
          r = LogicalKeyboardKey.arrowRight,
          u = LogicalKeyboardKey.arrowUp,
          d = LogicalKeyboardKey.arrowDown;
      expect(nineGridMove(0, 9, r), 1);
      expect(nineGridMove(2, 9, r), isNull, reason: 'no wrap at a row end');
      expect(nineGridMove(3, 9, l), isNull);
      expect(nineGridMove(4, 9, l), 3);
      expect(nineGridMove(1, 9, u), isNull, reason: 'the header');
      expect(nineGridMove(7, 9, u), 4);
      expect(nineGridMove(1, 9, d), 4);
      expect(nineGridMove(7, 9, d), isNull);
      // 5 screens: 0 1 2 / 3 4. Down from 2 lands on 4, Right from 4 stays.
      expect(nineGridMove(2, 5, d), 4);
      expect(nineGridMove(0, 5, d), 3);
      expect(nineGridMove(4, 5, r), isNull);
      expect(nineGridMove(3, 5, d), isNull);
      // 3 screens: one row, Down goes nowhere.
      expect(nineGridMove(1, 3, d), isNull);
      expect(nineGridMove(5, 3, r), isNull, reason: 'not on show');
    });

    test('a screen with no decoder left says so', () {
      const raw = 'PlatformException(VideoError, Video player had error '
          'androidx.media3.exoplayer.ExoPlaybackException: '
          'MediaCodecVideoRenderer error ... [ERROR_CODE_DECODER_INIT_FAILED] '
          'cause: androidx.media3.exoplayer.mediacodec.MediaCodecRenderer\$'
          'DecoderInitializationException: Decoder init failed: '
          'c2.amlogic.avc.decoder, Format(...)';
      expect(isDecoderShortageError(raw), isTrue);
      expect(multiviewTileErrorText(raw), contains('No video decoder left'));
      const http = 'Video player had error ExoPlaybackException: Source '
          'error [HTTP 403 Forbidden] [ERROR_CODE_IO_BAD_HTTP_STATUS]';
      expect(isDecoderShortageError(http), isFalse);
      expect(multiviewTileErrorText(http), contains('couldn\'t play'));
    });

    Future<StorageService> pumpMultiview(
        WidgetTester tester, Map<String, Object> values,
        {Duration settle = const Duration(seconds: 5)}) async {
      tester.view.physicalSize = tv;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues(
          {AppConstants.keyMultiviewHideTips: true, ...values});
      final storage = StorageService();
      await storage.init();
      final prefs = AppPreferences(storage);
      await prefs.init();
      prefs.isTelevision = true;
      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider.value(value: storage),
          ChangeNotifierProvider.value(value: prefs),
        ],
        child: const MaterialApp(home: MultiviewScreen()),
      ));
      await tester.pump(settle);
      return storage;
    }

    testWidgets('comes back remembered, one empty place, Add screen on',
        (tester) async {
      await pumpMultiview(tester, {AppConstants.keyMultiviewNine: true});
      expect(find.text('9 screens'), findsOneWidget);
      expect(find.byIcon(Icons.add_circle_outline), findsOneWidget);
      expect(find.text('Add screen'), findsOneWidget);
      // Its place is the grid's first, a third of the width.
      final tile = tester.getRect(find.byType(MultiviewCellTile));
      expect(tile.width, lessThan(tv.width / 3));
      expect(tile.left, lessThan(tv.width / 3));
    });

    testWidgets(
        'picked from the layout button: the notice, and Don\'t show this '
        'again sticks', (tester) async {
      // While the header still shows (it slides away after 4 s).
      final storage = await pumpMultiview(
          tester, {AppConstants.keyMultiviewPip: true},
          settle: const Duration(seconds: 1));
      await tester.tap(find.text('Picture-in-picture'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      expect(storage.getMultiviewNine(), isTrue);
      expect(storage.getMultiviewPip(), isFalse);
      expect(find.textContaining('9 video decoders'), findsOneWidget);
      await tester.tap(find.text('Don\'t show this again'));
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      expect(storage.getMultiviewNineTipHidden(), isTrue);
      expect(find.textContaining('9 video decoders'), findsNothing);
      // Next press: back to equal screens. Up from the top row = the header.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('9 screens'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      expect(storage.getMultiviewNine(), isFalse);
      expect(find.text('Equal screens'), findsOneWidget);
    });
  });
}
