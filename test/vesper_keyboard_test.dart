import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/device_defaults.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/vesper_ai/voice_input.dart';
import 'package:nox_iptv/widgets/tv_text_field_gate.dart';
import 'package:nox_iptv/widgets/vesper_keyboard.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// VesperTV's own on-screen keyboard (Hisense U8QG Google TV, r/VesperTV
/// 2026-12-10: the TV's Gboard came up and never got the remote).
/// The remote's Back (Android KEYCODE_BACK), as in
/// live_source_drawer_back_release_test.
const _back = PhysicalKeyboardKey.escape;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FocusNode field, field2, below;
  late int pagePops;
  late TextEditingController controller;
  late AppPreferences prefs;
  late List<String> changes;
  late List<String> submitted;

  tearDown(() {
    TvTextFieldGate.debugKeyboardShown = null;
    TvTextFieldGate.debugFireOs = null;
    TvTextFieldGate.debugResetOffer();
  });

  Future<void> open(
    WidgetTester tester, {
    required bool own,
    bool obscure = false,
    List<TextInputFormatter>? formatters,
    int? maxLength,
    TextInputAction action = TextInputAction.done,
    bool pushed = true,
  }) async {
    await tester.pumpWidget(const SizedBox()); // a fresh app each time
    field = FocusNode(debugLabel: 'field');
    field2 = FocusNode(debugLabel: 'field2');
    pagePops = 0;
    below = FocusNode(debugLabel: 'below');
    controller = TextEditingController();
    changes = [];
    submitted = [];
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    prefs = AppPreferences(storage)..isTelevision = true;
    if (own) prefs.setTvKeyboard(true);
    // The page's own Back (a root page's would be AppExit.back): it must
    // never run on the press that closes the keyboard.
    final page = PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => pagePops++,
      child: Scaffold(
          body: Column(children: [
        TvTextFieldGate(
          focusNode: field,
          builder: (context, readOnly) => TextField(
            controller: controller,
            focusNode: field,
            readOnly: readOnly,
            obscureText: obscure,
            inputFormatters: formatters,
            maxLength: maxLength,
            textInputAction: action,
            onChanged: changes.add,
            onSubmitted: submitted.add,
          ),
        ),
        TvTextFieldGate(
          focusNode: field2,
          builder: (context, readOnly) =>
              TextField(focusNode: field2, readOnly: readOnly),
        ),
        TextButton(focusNode: below, onPressed: () {}, child: const Text('B')),
      ])),
    );
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: prefs,
      child: MaterialApp(
        home: pushed
            ? Builder(
                builder: (context) => Scaffold(
                      body: TextButton(
                          onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => page)),
                          child: const Text('open')),
                    ))
            : page,
      ),
    ));
    if (pushed) {
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }
    field.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(TvTextFieldGate.isEditing(field), isTrue);
  }

  Future<void> press(WidgetTester tester, String key) async {
    expect(VesperKeyboard.current!.debugFocus(key), isTrue, reason: key);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump();
  }

  Future<void> type(WidgetTester tester, String text) async {
    for (final c in text.split('')) {
      await press(tester, c == ' ' ? 'space' : c);
    }
  }

  /// The remote is never stuck: a real, mounted node has focus, and an
  /// arrow moves it off the field at once.
  Future<void> expectNotStuck(WidgetTester tester, FocusNode on) async {
    final now = FocusManager.instance.primaryFocus;
    expect(now, isNotNull);
    expect(now, isNot(isA<FocusScopeNode>()));
    expect(now!.context?.mounted, isTrue);
    expect(now, same(on));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(on.hasPrimaryFocus, isFalse, reason: 'Down left the field');
    expect(FocusManager.instance.primaryFocus?.context?.mounted, isTrue);
  }

  /// The remote's Back key, then the time Android 16's popRoute for the
  /// same press may take (the keyboard's route waits for it).
  Future<void> backKey(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.goBack, physicalKey: _back);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
  }

  String? lastInputType(WidgetTester tester) {
    final clients = tester.testTextInput.log
        .where((c) => c.method == 'TextInput.setClient')
        .toList();
    if (clients.isEmpty) return null;
    final config = (clients.last.arguments as List)[1] as Map;
    return (config['inputType'] as Map)['name'] as String?;
  }

  testWidgets('off: OK opens the TV keyboard as before', (tester) async {
    await open(tester, own: false);
    expect(VesperKeyboard.isOpen, isFalse);
    expect(lastInputType(tester), isNot('TextInputType.none'));
  });

  testWidgets('on: OK opens VesperTV keyboard, Android gets no keyboard',
      (tester) async {
    await open(tester, own: true);
    expect(VesperKeyboard.isOpen, isTrue);
    expect(lastInputType(tester), 'TextInputType.none');
    expect(find.text('?123'), findsOneWidget);
    expect(controller.text, isEmpty,
        reason: 'the OK that opened it types nothing');
  });

  testWidgets('typing, shift, symbols, backspace, cursor keys', (tester) async {
    await open(tester, own: true);
    await type(tester, 'ab');
    await press(tester, 'shift');
    await type(tester, 'cd'); // one capital, then lower case
    expect(controller.text, 'abCd');
    await press(tester, 'shift');
    await press(tester, 'shift'); // caps lock
    await type(tester, 'ef');
    await press(tester, 'shift'); // off
    await type(tester, 'g');
    expect(controller.text, 'abCdEFg');
    await press(tester, 'page');
    await press(tester, ':');
    await press(tester, '/');
    await press(tester, 'page');
    await press(tester, '.com');
    expect(controller.text, 'abCdEFg:/.com');
    await press(tester, 'backspace');
    expect(controller.text, 'abCdEFg:/.co');
    await press(tester, 'left');
    await press(tester, 'left');
    await type(tester, 'x');
    expect(controller.text, 'abCdEFg:/.xco');
    await press(tester, 'right');
    await press(tester, 'backspace');
    expect(controller.text, 'abCdEFg:/.xo');
    expect(changes.last, 'abCdEFg:/.xo', reason: 'onChanged follows typing');
    expect(VesperKeyboard.current!.debugShownText, 'abCdEFg:/.xo');
  });

  testWidgets('input formatters and max length apply', (tester) async {
    await open(tester,
        own: true,
        formatters: [FilteringTextInputFormatter.digitsOnly],
        maxLength: 3);
    await type(tester, '1a2 34');
    expect(controller.text, '123');
  });

  testWidgets('a password shows dots', (tester) async {
    await open(tester, own: true, obscure: true);
    await type(tester, 'pw1');
    expect(controller.text, 'pw1');
    expect(VesperKeyboard.current!.debugShownText, '•••');
  });

  testWidgets('hold OK on a letter types its capital, Backspace repeats',
      (tester) async {
    await open(tester, own: true);
    VesperKeyboard.current!.debugFocus('k');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
    await tester.pump();
    expect(controller.text, 'K');
    await type(tester, 'abc');
    VesperKeyboard.current!.debugFocus('backspace');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
    await tester.pump();
    expect(controller.text, 'Ka');
  });

  testWidgets('arrows move over the keys, field keeps focus', (tester) async {
    await open(tester, own: true);
    final kb = VesperKeyboard.current!;
    expect(kb.debugPlace, (1, 0)); // q
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(kb.debugPlace, (2, 0)); // a
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(kb.debugPlace, (0, 0)); // 1
    await tester.pump();
    expect(field.hasPrimaryFocus, isTrue);
    expect(below.hasFocus, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump();
    expect(controller.text, '1');
  });

  // Owner, 2026-12-10: "a left - right - right - left wrap and up down
  // down up".
  testWidgets('Left on a row start wraps to its end', (tester) async {
    await open(tester, own: true);
    final kb = VesperKeyboard.current!;
    expect(kb.debugPlace, (1, 0)); // q
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    expect(kb.debugPlace, (1, 9)); // p
  });

  testWidgets('Right on a row end wraps to its start', (tester) async {
    await open(tester, own: true);
    final kb = VesperKeyboard.current!;
    kb.debugFocus('p');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(kb.debugPlace, (1, 0)); // q
    kb.debugFocus('done'); // the bottom row's last, a wide key
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(kb.debugPlace, (4, 0)); // ?123
  });

  testWidgets('Up on the top row wraps to the bottom row', (tester) async {
    await open(tester, own: true);
    final kb = VesperKeyboard.current!;
    kb.debugFocus('1');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(kb.debugPlace, (4, 0), reason: '?123 under the 1');
    kb.debugFocus('0');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(kb.debugPlace, (4, 7), reason: 'Done under the 0');
  });

  testWidgets('Down on the bottom row wraps to the top row', (tester) async {
    await open(tester, own: true);
    final kb = VesperKeyboard.current!;
    kb.debugFocus('done');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(kb.debugPlace, (0, 9)); // 0
    kb.debugFocus('page');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(kb.debugPlace, (0, 0)); // 1
  });

  testWidgets('a held arrow stops at the edge, a new press wraps',
      (tester) async {
    await open(tester, own: true);
    final kb = VesperKeyboard.current!;
    expect(kb.debugPlace, (1, 0)); // q
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    for (var i = 0; i < 15; i++) {
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
    }
    expect(kb.debugPlace, (1, 9), reason: 'the repeats stop at p');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(kb.debugPlace, (1, 0), reason: 'a new press wraps');
    // Held Down from the top: to the bottom row and stays there.
    kb.debugFocus('1');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    for (var i = 0; i < 8; i++) {
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    expect(kb.debugPlace.$1, 4, reason: 'stopped on the bottom row');
  });

  testWidgets('the panel is small on a 960x540 TV', (tester) async {
    tester.view.physicalSize = const Size(960, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, own: true);
    await tester.pump();
    final panel = find.byWidgetPredicate((w) =>
        w is Container &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).color == const Color(0xFF141418));
    expect(panel, findsOneWidget);
    final size = tester.getSize(panel);
    // ignore: avoid_print
    print('VesperKeyboard panel at 960x540: $size');
    expect(size.width, lessThan(960 * 0.65));
    expect(size.height, lessThan(540 * 0.5));
    expect(tester.takeException(), isNull, reason: 'no overflow');
    // Large interface size: a little bigger, still not the whole width.
    VesperKeyboard.closeNow();
    await tester.pumpAndSettle();
    prefs.setUiSize('large');
    await tester.pump();
    field.unfocus();
    await tester.pumpAndSettle();
    field.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(VesperKeyboard.isOpen, isTrue);
    final large = tester.getSize(panel);
    // ignore: avoid_print
    print('VesperKeyboard panel at 960x540, Large: $large');
    expect(large.width, greaterThan(size.width));
    expect(large.width, lessThan(960 * 0.8));
    expect(tester.takeException(), isNull, reason: 'no overflow');
  });

  testWidgets("Done runs the field's action and closes", (tester) async {
    await open(tester, own: true, action: TextInputAction.search);
    await type(tester, 'news');
    await press(tester, 'done');
    await tester.pumpAndSettle();
    expect(submitted, ['news']);
    expect(VesperKeyboard.isOpen, isFalse);
    expect(TvTextFieldGate.isEditing(field), isFalse);
    await expectNotStuck(tester, field);
  });

  testWidgets(
      "Done on a field that closes its own panel returns the text (Media Hub "
      'search, box 1323)', (tester) async {
    await tester.pumpWidget(const SizedBox());
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    prefs = AppPreferences(storage)..isTelevision = true;
    prefs.setTvKeyboard(true);
    final node = FocusNode(debugLabel: 'search');
    String? result = 'none';
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: prefs,
      child: MaterialApp(
        home: Builder(
            builder: (context) => Scaffold(
                  body: TextButton(
                      onPressed: () async {
                        result = await showDialog<String>(
                            context: context,
                            builder: (dialog) => Dialog(
                                  child: TvTextFieldGate(
                                    focusNode: node,
                                    builder: (context, readOnly) => TextField(
                                      focusNode: node,
                                      readOnly: readOnly,
                                      textInputAction: TextInputAction.search,
                                      onSubmitted: (v) =>
                                          Navigator.of(dialog).pop(v),
                                    ),
                                  ),
                                ));
                      },
                      child: const Text('open')),
                )),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    node.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(VesperKeyboard.isOpen, isTrue);
    await type(tester, 'war');
    await press(tester, 'done');
    await tester.pumpAndSettle();
    expect(result, 'war');
    expect(find.byType(Dialog), findsNothing);
    expect(VesperKeyboard.isOpen, isFalse);
  });

  testWidgets('Back key closes only the keyboard; the next Back is the page',
      (tester) async {
    await open(tester, own: true);
    await type(tester, 'hi');
    await backKey(tester);
    expect(VesperKeyboard.isOpen, isFalse);
    expect(TvTextFieldGate.isEditing(field), isFalse);
    expect(pagePops, 0, reason: "the page's Back never ran");
    expect(find.byType(TvTextFieldGate), findsNWidgets(2),
        reason: 'the page stays');
    expect(controller.text, 'hi');
    expect(field.hasPrimaryFocus, isTrue);
    // A second Back: what Back does on that page.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(pagePops, 1);
    await expectNotStuck(tester, field);
  });

  testWidgets('a held Back closes the keyboard, then nothing until released',
      (tester) async {
    await open(tester, own: true);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.goBack,
        physicalKey: _back);
    for (var i = 0; i < 5; i++) {
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.goBack,
          physicalKey: _back);
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.goBack, physicalKey: _back);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(VesperKeyboard.isOpen, isFalse);
    expect(pagePops, 0);
    expect(find.byType(TvTextFieldGate), findsNWidgets(2));
    await expectNotStuck(tester, field);
  });

  testWidgets('Android 16: the Back key and its popRoute close only it',
      (tester) async {
    await open(tester, own: true);
    await type(tester, 'hi');
    // Android 16 sends popRoute for the same press the app took.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.goBack,
        physicalKey: _back);
    await tester.pump(const Duration(milliseconds: 10));
    await tester.binding.handlePopRoute();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.goBack, physicalKey: _back);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(VesperKeyboard.isOpen, isFalse);
    expect(pagePops, 0, reason: "the page's Back never ran");
    expect(field.hasPrimaryFocus, isTrue);
    expect(find.byType(TvTextFieldGate), findsNWidgets(2));
    // The next Back is the page's.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(pagePops, 1);
    await expectNotStuck(tester, field);
  });

  testWidgets('a system Back (popRoute) also closes only the keyboard',
      (tester) async {
    await open(tester, own: true);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(VesperKeyboard.isOpen, isFalse);
    expect(TvTextFieldGate.isEditing(field), isFalse);
    expect(find.byType(TvTextFieldGate), findsNWidgets(2));
    await expectNotStuck(tester, field);
  });

  testWidgets('root page: Back closing the keyboard never reaches its Back',
      (tester) async {
    await open(tester, own: true, pushed: false);
    await backKey(tester);
    expect(VesperKeyboard.isOpen, isFalse);
    expect(pagePops, 0, reason: 'no AppExit / warm exit');
    await expectNotStuck(tester, field);
  });

  testWidgets('arrows leave the field at once after Back', (tester) async {
    await open(tester, own: true);
    await type(tester, 'abc'); // the field has a cursor now
    await backKey(tester);
    var before = controller.selection;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(field2.hasPrimaryFocus, isTrue, reason: 'Down');
    expect(controller.selection, before, reason: 'no cursor move eaten');
    // Back up, then Up from the field below.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(field.hasPrimaryFocus, isTrue, reason: 'Up');
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    await type(tester, 'd');
    await backKey(tester);
    before = controller.selection;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(controller.selection, before, reason: 'Right: no cursor move');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(controller.selection, before, reason: 'Left: no cursor move');
    expect(FocusManager.instance.primaryFocus?.context?.mounted, isTrue);
  });

  testWidgets('OK reopens ours; an Enter right after a close does not',
      (tester) async {
    await open(tester, own: true);
    await backKey(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.numpadEnter);
    await tester.pumpAndSettle();
    expect(VesperKeyboard.isOpen, isFalse);
    expect(TvTextFieldGate.isEditing(field), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(VesperKeyboard.isOpen, isTrue);
    expect(lastInputType(tester), 'TextInputType.none',
        reason: 'never the TV keyboard while the setting is on');
  });

  testWidgets('Next: the next field gets focus, keyboard closed',
      (tester) async {
    await open(tester, own: true, action: TextInputAction.next);
    await type(tester, 'name');
    await press(tester, 'done');
    await tester.pumpAndSettle();
    expect(VesperKeyboard.isOpen, isFalse);
    expect(field2.hasPrimaryFocus, isTrue);
    expect(TvTextFieldGate.isEditing(field2), isFalse,
        reason: 'the next field never opens a keyboard by itself');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(pagePops, 1, reason: 'Back right after = the page');
    await expectNotStuck(tester, field2);
  });

  group('the offer', () {
    /// Google TV's Gboard as the gate sees it: up from TextInput.show until
    /// a second TextInput.hide after the input connection closed (+568: the
    /// hide that comes as the connection closes alone left it up).
    bool gboardUp(WidgetTester tester) {
      final log = tester.testTextInput.log.map((c) => c.method).toList();
      final shown = log.lastIndexOf('TextInput.show');
      if (shown < 0) return false;
      final closed = log.lastIndexOf('TextInput.clearClient');
      if (closed < shown) return true;
      return log.sublist(closed).where((m) => m == 'TextInput.hide').length < 2;
    }

    /// [total] in small steps, a frame each: timers and frames both run.
    Future<void> wait(WidgetTester tester, Duration total) async {
      for (var t = Duration.zero;
          t < total;
          t += const Duration(milliseconds: 100)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    /// The TV keyboard came up after OK, then two separate presses that do
    /// nothing in it (it isn't taking the remote).
    Future<void> stuck(WidgetTester tester) async {
      await wait(tester, TvTextFieldGate.openingGrace);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await wait(tester, const Duration(milliseconds: 500));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    }

    /// The offer's quiet wait, the keyboard closing, the dialog opening.
    Future<void> settle(WidgetTester tester) async {
      await wait(tester, const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }

    final offer = find.text("The TV's keyboard isn't taking the remote.");

    setUp(() => TvTextFieldGate.debugFireOs = false);

    testWidgets('2 keys with the TV keyboard up: Use = VesperTV keyboard',
        (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => gboardUp(tester);
      await open(tester, own: false);
      await stuck(tester);
      await settle(tester);
      expect(offer, findsOneWidget);
      // OK on Use (autofocused).
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(prefs.tvKeyboard, isTrue);
      expect(VesperKeyboard.isOpen, isTrue);
      expect(field.hasPrimaryFocus, isTrue);
      expect(VesperKeyboard.current!.debugPlace, (1, 0),
          reason: 'on its first letter');
      expect(controller.text, isEmpty, reason: 'that OK typed nothing');
      await type(tester, 'ok');
      expect(controller.text, 'ok');
    });

    testWidgets('a TV keyboard that types is never offered against',
        (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => gboardUp(tester);
      await open(tester, own: false);
      // It forwards cursor arrows to the app, and it types.
      tester.testTextInput.enterText('es');
      await tester.pumpAndSettle();
      await stuck(tester);
      await settle(tester);
      expect(offer, findsNothing);
      expect(TvTextFieldGate.isEditing(field), isTrue);
    });

    testWidgets('one key is not enough', (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => gboardUp(tester);
      await open(tester, own: false);
      await wait(tester, TvTextFieldGate.openingGrace);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await settle(tester);
      expect(offer, findsNothing);
      expect(TvTextFieldGate.isEditing(field), isTrue);
    });

    testWidgets("keys in the TV keyboard's first moment say nothing",
        (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => gboardUp(tester);
      await open(tester, own: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await wait(tester, const Duration(milliseconds: 500));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await settle(tester);
      expect(offer, findsNothing);
    });

    // Order A: a stuck / held Left first (Evilmaggot, onn 4K Pro,
    // 2026-12-14). None of these streams may open the offer.
    group('a held or stuck key never opens it', () {
      Future<void> afterGrace(WidgetTester tester) async {
        TvTextFieldGate.debugKeyboardShown = () async => gboardUp(tester);
        await open(tester, own: false);
        await wait(tester, TvTextFieldGate.openingGrace);
      }

      testWidgets('repeats without a release', (tester) async {
        await afterGrace(tester);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowLeft);
        for (var i = 0; i < 60; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowLeft);
        }
        await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowLeft);
        await settle(tester);
        expect(offer, findsNothing);
        expect(TvTextFieldGate.isEditing(field), isTrue);
      });

      testWidgets('a hold sent as presses (a release made up before each)',
          (tester) async {
        await afterGrace(tester);
        for (var i = 0; i < 40; i++) {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowLeft);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowLeft);
          await tester.pump(const Duration(milliseconds: 40));
          expect(offer, findsNothing, reason: 'press $i');
        }
        await settle(tester);
        expect(offer, findsNothing);
      });

      testWidgets('new presses in a row, 200 ms apart', (tester) async {
        await afterGrace(tester);
        for (var i = 0; i < 25; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
          await tester.pump(const Duration(milliseconds: 200));
          expect(offer, findsNothing, reason: 'press $i');
        }
        await settle(tester);
        expect(offer, findsNothing);
      });

      testWidgets('separate presses: it waits until they stop', (tester) async {
        await afterGrace(tester);
        for (var i = 0; i < 12; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
          await wait(tester, const Duration(milliseconds: 500));
          expect(offer, findsNothing, reason: 'press $i');
        }
        await settle(tester);
        expect(offer, findsOneWidget, reason: 'once the remote is quiet');
      });

      testWidgets('a hold starting while it waits drops it', (tester) async {
        await afterGrace(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await wait(tester, const Duration(milliseconds: 500));
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump(const Duration(milliseconds: 400));
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowLeft);
        await settle(tester);
        expect(offer, findsNothing);
      });
    });

    // Order B: the offer first, with the TV keyboard still up.
    testWidgets('it opens only once the TV keyboard is gone', (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => gboardUp(tester);
      await open(tester, own: false);
      await stuck(tester);
      var upWhileOffered = false;
      for (var i = 0; i < 40 && offer.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (offer.evaluate().isNotEmpty) upWhileOffered = gboardUp(tester);
      }
      expect(offer, findsOneWidget);
      expect(upWhileOffered, isFalse,
          reason: 'a dialog under the TV keyboard has no remote');
    });

    testWidgets('a TV keyboard that never closes: no offer, remote works',
        (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async =>
          tester.testTextInput.log.any((c) => c.method == 'TextInput.show');
      await open(tester, own: false);
      await stuck(tester);
      await settle(tester);
      expect(offer, findsNothing);
      expect(TvTextFieldGate.isEditing(field), isFalse);
      await expectNotStuck(tester, field);
    });

    testWidgets('the rest of a held press never reaches it', (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => gboardUp(tester);
      await open(tester, own: false);
      await stuck(tester);
      await wait(tester, const Duration(milliseconds: 400));
      // Down (Use to Keep) goes down and its release is lost: no repeats yet.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
      await settle(tester);
      expect(offer, findsOneWidget);
      // The remote catches up: repeats, then the release.
      for (var i = 0; i < 10; i++) {
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump(const Duration(milliseconds: 200));
      // Still on Use: OK takes it.
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(prefs.tvKeyboard, isTrue);
      expect(VesperKeyboard.isOpen, isTrue);
    });

    testWidgets('Back gets out of it during a Left flood', (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => gboardUp(tester);
      await open(tester, own: false);
      await stuck(tester);
      await settle(tester);
      expect(offer, findsOneWidget);
      for (var i = 0; i < 20; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(offer, findsNothing);
      expect(pagePops, 0, reason: 'Back closed the offer, not the page');
      expect(prefs.tvKeyboard, isFalse);
      expect(TvTextFieldGate.isEditing(field), isFalse);
      expect(field.hasPrimaryFocus, isTrue);
      await expectNotStuck(tester, field);
    });

    testWidgets('Back while it waits: typing ends, no offer', (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => gboardUp(tester);
      await open(tester, own: false);
      await stuck(tester);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(offer, findsNothing);
      expect(TvTextFieldGate.isEditing(field), isFalse);
      await expectNotStuck(tester, field);
    });

    testWidgets('no answer: it closes itself, and stays away', (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => gboardUp(tester);
      await open(tester, own: false);
      await stuck(tester);
      await settle(tester);
      expect(offer, findsOneWidget);
      await tester.pump(TvTextFieldGate.offerTimeout);
      await tester.pumpAndSettle();
      expect(offer, findsNothing);
      expect(prefs.tvKeyboardAsked, isTrue);
      expect(field.hasPrimaryFocus, isTrue);
      await expectNotStuck(tester, field);
    });

    testWidgets('Keep: never offered again on this device', (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => gboardUp(tester);
      await open(tester, own: false);
      await stuck(tester);
      await settle(tester);
      expect(offer, findsOneWidget);
      await tester.tap(find.text('Keep the TV keyboard'));
      await tester.pumpAndSettle();
      expect(offer, findsNothing);
      expect(pagePops, 0);
      expect(prefs.tvKeyboard, isFalse);
      expect(prefs.tvKeyboardAsked, isTrue);
      expect(VesperKeyboard.isOpen, isFalse);
      expect(field.hasPrimaryFocus, isTrue);
      // A new run of the app: the answer is kept.
      TvTextFieldGate.debugResetOffer();
      await wait(tester, const Duration(milliseconds: 500));
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(TvTextFieldGate.isEditing(field), isTrue);
      await stuck(tester);
      await settle(tester);
      expect(offer, findsNothing);
    });

    testWidgets('a keyboard picked by hand in Settings: never offered',
        (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => gboardUp(tester);
      await open(tester, own: false);
      prefs.setTvKeyboard(false); // Settings > Device fixes: TV keyboard
      expect(prefs.tvKeyboardAsked, isTrue);
      await stuck(tester);
      await settle(tester);
      expect(offer, findsNothing);
    });

    testWidgets('never on Fire OS', (tester) async {
      TvTextFieldGate.debugFireOs = true;
      TvTextFieldGate.debugKeyboardShown = () async => true;
      await open(tester, own: false);
      await stuck(tester);
      await settle(tester);
      expect(offer, findsNothing);
    });

    testWidgets("never when Android can't tell", (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => null;
      await open(tester, own: false);
      await stuck(tester);
      await settle(tester);
      expect(offer, findsNothing);
    });

    testWidgets('keyboard closed (false): no offer, typing ends as before',
        (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => false;
      await open(tester, own: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(offer, findsNothing);
      expect(field2.hasFocus, isTrue);
    });
  });

  testWidgets("VesperTV's keyboard: Back gets out during a Left flood",
      (tester) async {
    await open(tester, own: true);
    expect(VesperKeyboard.isOpen, isTrue);
    for (var i = 0; i < 30; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump(const Duration(milliseconds: 30));
    }
    await backKey(tester);
    expect(VesperKeyboard.isOpen, isFalse);
    expect(pagePops, 0, reason: 'Back closed only the keyboard');
    expect(field.hasPrimaryFocus, isTrue);
  });

  // A Fire Stick user (2026-12-14): VesperTV's keyboard had no microphone,
  // so the remote's voice button searched Amazon instead.
  group('voice typing', () {
    const voice = MethodChannel('vespertv/voice');
    const voiceEvents = EventChannel('vespertv/voice/events');
    late List<String> calls;
    late bool canListen;
    MockStreamHandlerEventSink? heard;

    setUp(() {
      calls = [];
      canListen = true;
      heard = null;
      VoiceInput.debugNative = true;
      VoiceInput.instance.debugReset();
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(voice, (call) async {
        calls.add(call.method);
        return switch (call.method) {
          'available' => canListen,
          'hasPermission' => true,
          _ => null,
        };
      });
    });

    tearDown(() {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(voice, null);
      messenger.setMockStreamHandler(voiceEvents, null);
      VoiceInput.debugNative = null;
      VoiceInput.instance.debugReset();
    });

    /// Inside the test: a stream set up in setUp runs outside the test's
    /// fake clock, so its events would never come.
    void mockEvents() {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockStreamHandler(
          voiceEvents,
          MockStreamHandler.inline(onListen: (_, sink) {
            heard = sink;
          }, onCancel: (_) {
            heard = null;
          }));
    }

    Future<void> say(WidgetTester tester, String type,
        {String text = '', String? code}) async {
      heard!.success({'type': type, 'text': text, 'code': code});
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pump(const Duration(milliseconds: 10));
    }

    Future<void> mic(WidgetTester tester) async {
      expect(VesperKeyboard.current!.debugFocus('voice'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
    }

    testWidgets('a microphone key types what is said at the cursor',
        (tester) async {
      mockEvents();
      await open(tester, own: true);
      await mic(tester);
      expect(calls, contains('start'));
      expect(find.text('Listening...'), findsOneWidget);
      await say(tester, 'partial', text: 'hello');
      expect(controller.text, isEmpty, reason: 'a partial is only shown');
      await say(tester, 'final', text: 'hello world');
      await say(tester, 'end');
      expect(controller.text, 'hello world');
      expect(changes.last, 'hello world', reason: "the field's onChanged");
      expect(find.text('Listening...'), findsNothing);
      expect(field.hasPrimaryFocus, isTrue);
      expect(VesperKeyboard.isOpen, isTrue);
    });

    testWidgets('after a word a space comes first', (tester) async {
      mockEvents();
      await open(tester, own: true);
      await type(tester, 'ok');
      await mic(tester);
      await say(tester, 'final', text: ' tv ');
      await say(tester, 'end');
      expect(controller.text, 'ok tv');
    });

    testWidgets('pressed again: done talking', (tester) async {
      mockEvents();
      await open(tester, own: true);
      await mic(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump();
      expect(calls, contains('stop'));
    });

    testWidgets('Back while listening: the keyboard closes, listening ends',
        (tester) async {
      mockEvents();
      await open(tester, own: true);
      await mic(tester);
      await backKey(tester);
      expect(VesperKeyboard.isOpen, isFalse);
      expect(calls, contains('cancel'));
      expect(pagePops, 0);
      expect(field.hasPrimaryFocus, isTrue);
    });

    testWidgets('nothing heard: says so, types nothing', (tester) async {
      mockEvents();
      await open(tester, own: true);
      await mic(tester);
      await say(tester, 'error', code: 'nomatch');
      await say(tester, 'end');
      expect(find.text('I did not hear anything.'), findsOneWidget);
      expect(controller.text, isEmpty);
    });

    testWidgets('no speech recognizer (Fire TV): no microphone key',
        (tester) async {
      canListen = false;
      mockEvents();
      await open(tester, own: true);
      expect(VesperKeyboard.current!.debugFocus('voice'), isFalse);
      expect(VesperKeyboard.current!.debugFocus('space'), isTrue);
    });

    testWidgets('Fire TV: no microphone key, whatever a recognizer says',
        (tester) async {
      DeviceDefaults.fingerprint =
          const DeviceFingerprint(manufacturer: 'Amazon', model: 'AFTKM');
      addTearDown(() => DeviceDefaults.fingerprint = const DeviceFingerprint());
      mockEvents();
      await open(tester, own: true);
      expect(VesperKeyboard.current!.debugFocus('voice'), isFalse);
      expect(calls, isNot(contains('available')));
    });

    testWidgets('a password: no microphone key', (tester) async {
      mockEvents();
      await open(tester, own: true, obscure: true);
      expect(VesperKeyboard.current!.debugFocus('voice'), isFalse);
    });

    testWidgets('the offer names the microphone key where the box listens',
        (tester) async {
      TvTextFieldGate.debugFireOs = false;
      TvTextFieldGate.debugKeyboardShown = () async {
        final log = tester.testTextInput.log.map((c) => c.method).toList();
        final shown = log.lastIndexOf('TextInput.show');
        final closed = log.lastIndexOf('TextInput.clearClient');
        return shown >= 0 && closed < shown;
      };
      mockEvents();
      await open(tester, own: false);
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      expect(find.textContaining('its microphone key types what you say'),
          findsOneWidget);
    });
  });
}
