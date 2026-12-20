import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/widgets/detail_header.dart';

/// A detail page's description cut at its lines: the remote can reach it
/// (Up from the buttons), OK opens the whole text, Back comes back to it.
/// Text that fits is no focus stop (Discord user, French UI, TV).
void main() {
  final longText =
      List.filled(60, 'A long plot sentence that goes on.').join(' ');
  const shortText = 'Short plot.';

  late FocusNode back, plot, play;

  setUp(() {
    back = FocusNode(debugLabel: 'back');
    plot = FocusNode(debugLabel: 'plot');
    play = FocusNode(debugLabel: 'play');
  });
  tearDown(() {
    back.dispose();
    plot.dispose();
    play.dispose();
  });

  Widget page(String text) => MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 600,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Focus(focusNode: back, child: const Text('Back')),
                const SizedBox(height: 20),
                DetailDescription(
                  text: text,
                  maxLines: 4,
                  focusNode: plot,
                  title: 'The Movie',
                  onUp: back.requestFocus,
                  onDown: play.requestFocus,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 20),
                CallbackShortcuts(
                  bindings: {
                    const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                        descriptionOr(plot, back).requestFocus(),
                  },
                  child: Focus(
                      focusNode: play,
                      autofocus: true,
                      child: const Text('Play')),
                ),
              ],
            ),
          ),
        ),
      );

  testWidgets('cut text: Up reaches it, OK opens the panel, Back returns',
      (tester) async {
    tester.view.physicalSize = const Size(960, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(page(longText));
    await tester.pumpAndSettle();
    expect(play.hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(plot.hasFocus, isTrue);
    expect(find.text('More'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(find.text('The Movie'), findsOneWidget);
    final scroll = tester
        .widget<SingleChildScrollView>(find.byType(SingleChildScrollView).last);
    final controller = scroll.controller!;
    expect(controller.position.maxScrollExtent, greaterThan(0));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(controller.offset, greaterThan(0));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(controller.offset, 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('The Movie'), findsNothing);
    expect(plot.hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(play.hasFocus, isTrue);
  });

  testWidgets('cut text: a tap opens the panel', (tester) async {
    await tester.pumpWidget(page(longText));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DetailDescription));
    await tester.pumpAndSettle();
    expect(find.text('The Movie'), findsOneWidget);
  });

  testWidgets('text that fits: no focus stop, Up goes past it', (tester) async {
    await tester.pumpWidget(page(shortText));
    await tester.pumpAndSettle();
    expect(plot.canRequestFocus, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(back.hasFocus, isTrue);
    await tester.tap(find.byType(DetailDescription));
    await tester.pumpAndSettle();
    expect(find.text('The Movie'), findsNothing);
  });
}
