// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/news/news_speech.dart';
import 'package:nox_iptv/services/vesper_ai/voice_input.dart';
import 'package:nox_iptv/utils/route_observer.dart';
import 'package:nox_iptv/widgets/news_read_button.dart';

/// News "Read it" (Kal-el23, Discord): a story read aloud.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('split', () {
    test('cut after sentence ends, never empty, all under the max', () {
      const sentence = 'The council voted on the new bridge today. ';
      final article = List.filled(220, sentence).join(); // ~9500 chars
      expect(article.length, greaterThan(9000));
      final parts = NewsSpeech.split(article);
      expect(parts.length, greaterThanOrEqualTo(3));
      for (final p in parts) {
        expect(p.length, lessThanOrEqualTo(NewsSpeech.maxPart));
        expect(p.trim(), isNotEmpty);
        expect(p.endsWith('.'), isTrue, reason: 'cut at a sentence end');
      }
      // Nothing lost but the spaces between parts.
      expect(parts.join(' ').replaceAll(' ', '').length,
          article.trim().replaceAll(' ', '').length);
    });

    test('short text = one part; blank = none', () {
      expect(NewsSpeech.split('Hello. World!'), ['Hello. World!']);
      expect(NewsSpeech.split('   \n  '), isEmpty);
    });

    test('no sentence end: at a word, else hard', () {
      final words = List.filled(50, 'word').join(' ');
      final parts = NewsSpeech.split(words, max: 40);
      expect(parts.every((p) => p.length <= 40 && !p.contains('  ')), isTrue);
      expect(parts.every((p) => !p.startsWith('ord')), isTrue);
      final hard = NewsSpeech.split('x' * 100, max: 40);
      expect(hard.map((p) => p.length), [40, 40, 20]);
    });

    test('a quote after the full stop stays with its sentence', () {
      final parts =
          NewsSpeech.split('${'a' * 30} said "No." Then ${'b' * 30}.', max: 50);
      expect(parts.first, endsWith('"No."'));
    });
  });

  test("the outlet's language, else the country's, else the app's", () {
    expect(NewsSpeech.languageFor('de', 'en'), 'de');
    expect(NewsSpeech.languageFor('', 'fr'), 'fr');
    expect(NewsSpeech.languageFor(null, null), VoiceInput.language);
    // The app's own locale when it's that language (en -> en-US).
    expect(NewsSpeech.languageFor('en', null), VoiceInput.language);
  });

  group('the button', () {
    final calls = <MethodCall>[];
    setUp(() {
      calls.clear();
      VoiceInput.debugNative = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('vespertv/voice'),
              (call) async {
        calls.add(call);
        return null;
      });
    });
    tearDown(() async {
      await NewsSpeech.instance.stop('test');
      VoiceInput.debugNative = null;
    });

    Future<void> pump(WidgetTester tester) => tester.pumpWidget(MaterialApp(
          navigatorObservers: [appRouteObserver],
          home: Scaffold(
            body: NewsReadButton(
                storyKey: 's1', text: () => 'Hello there.', lang: 'en'),
          ),
        ));

    testWidgets('Read it -> Stop reading -> back when the device is done',
        (tester) async {
      await pump(tester);
      expect(find.text('Read it'), findsOneWidget);
      await tester.tap(find.text('Read it'));
      await tester.pump();
      expect(find.text('Stop reading'), findsOneWidget);
      final call = calls.firstWhere((c) => c.method == 'speakNews');
      final id = (call.arguments as Map)['id'] as int;
      expect((call.arguments as Map)['parts'], ['Hello there.']);
      // An old reading's end changes nothing.
      NewsSpeech.instance.debugSpeech('finished news ${id - 1}');
      await tester.pump();
      expect(find.text('Stop reading'), findsOneWidget);
      NewsSpeech.instance.debugSpeech('finished news $id');
      await tester.pump();
      expect(find.text('Read it'), findsOneWidget);
    });

    testWidgets('Stop reading stops the device', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Read it'));
      await tester.pump();
      await tester.tap(find.text('Stop reading'));
      await tester.pump();
      expect(calls.last.method, 'stopSpeaking');
      expect(find.text('Read it'), findsOneWidget);
    });

    testWidgets('a page opening over it (a player) stops the reading',
        (tester) async {
      await pump(tester);
      await tester.tap(find.text('Read it'));
      await tester.pump();
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(MaterialPageRoute<void>(builder: (_) => const SizedBox()));
      await tester.pumpAndSettle();
      expect(NewsSpeech.instance.reading.value, isNull);
      expect(calls.last.method, 'stopSpeaking');
    });

    testWidgets('leaving the page stops it', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Read it'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      expect(NewsSpeech.instance.reading.value, isNull);
    });
  });
}
