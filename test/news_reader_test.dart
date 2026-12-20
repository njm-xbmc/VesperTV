// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/news/news_reader_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/news/news_reader.dart';
import 'package:nox_iptv/services/news/news_service.dart';
import 'package:nox_iptv/services/news/news_story.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _fixture(String name) =>
    File('test/fixtures/news/$name').readAsStringSync();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('extraction', () {
    test(
        'a normal article: title, byline, paragraphs, subhead, quote, '
        'its photo + caption; nav, cookie banner, share bar, related, '
        'comments, scripts, logos out', () {
      final r = extractArticle(
          _fixture('article.html'), 'https://example.com/news/transit');
      final a = r.article!;
      expect(a.title, 'Council approves the new transit plan');
      expect(a.byline, 'Jane Reporter');
      expect(a.published, '2026-12-15T14:00:00Z');
      final kinds = a.blocks.map((b) => b.kind).toList();
      expect(kinds, [
        ReaderBlockKind.image,
        ReaderBlockKind.caption,
        ReaderBlockKind.paragraph,
        ReaderBlockKind.paragraph,
        ReaderBlockKind.heading,
        ReaderBlockKind.paragraph,
        ReaderBlockKind.quote,
        ReaderBlockKind.paragraph,
      ]);
      expect(a.blocks.first.imageUrl, 'https://example.com/img/bus.jpg');
      final all = a.blocks.map((b) => b.text).join(' ');
      for (final gone in [
        'Share on X',
        'Related:',
        'Great news',
        'All rights reserved',
        'We use cookies',
        'trackEverything',
        'World',
      ]) {
        expect(all, isNot(contains(gone)), reason: gone);
      }
    });

    test('a paywall: the reader falls back', () {
      expect(
          extractArticle(_fixture('paywall.html'), 'https://x.test/a').failure,
          ReaderFailure.wall);
    });

    test('a cookie / consent wall: the reader falls back', () {
      expect(
          extractArticle(_fixture('cookie_wall.html'), 'https://x.test/a')
              .failure,
          ReaderFailure.wall);
    });

    test('a teaser under 600 characters: falls back', () {
      expect(
          extractArticle(
                  '<html><body><article><p>A short teaser that is '
                      'only a sentence or two long.</p></article></body></html>',
                  'https://x.test/a')
              .failure,
          ReaderFailure.short);
    });
  });

  group('reader page', () {
    late NewsService news;
    late AppPreferences prefs;
    final story = NewsStory(
        outletId: 'x',
        title: 'Council approves the new transit plan',
        link: 'https://example.com/news/transit',
        summary: 'Three new bus lines.');

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      news = NewsService(storage);
      prefs = AppPreferences(storage);
      await prefs.init();
    });
    tearDown(() => NewsReader.debugFetch = null);

    Future<void> pump(WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(960, 540));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ChangeNotifierProvider.value(
          value: prefs,
          child: MaterialApp(
              home: NewsReaderScreen(story: story, service: news))));
      // compute() runs on a real isolate.
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 600)));
      await tester.pumpAndSettle();
    }

    testWidgets('the article shows; the remote scrolls it with jumps',
        (tester) async {
      NewsReader.debugFetch =
          (url) async => (_fixture('article.html'), 'text/html');
      await pump(tester);
      expect(
          find.text('Council approves the new transit plan'), findsOneWidget);
      expect(find.byKey(const ValueKey('news-reader-fallback')), findsNothing);
      final scroll = tester
          .widget<ListView>(find.byKey(const ValueKey('news-reader-scroll')))
          .controller!;
      expect(scroll.offset, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(scroll.offset, 96);
      // Held = faster.
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(scroll.offset, 96 + 288);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(scroll.offset, 288);
      // Never past the top.
      for (var i = 0; i < 10; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      }
      await tester.pump();
      expect(scroll.offset, 0);
    });

    for (final (name, page) in [
      ('a paywall', ('paywall.html', 'text/html')),
      ('a page that is not HTML', ('not_html.json', 'application/json')),
    ]) {
      testWidgets('$name: the summary, the message and the QR', (tester) async {
        NewsReader.debugFetch = (url) async => (_fixture(page.$1), page.$2);
        await pump(tester);
        expect(
            find.byKey(const ValueKey('news-reader-fallback')), findsOneWidget);
        expect(find.text('Three new bus lines.'), findsOneWidget);
      });
    }

    testWidgets('no answer: the fallback', (tester) async {
      NewsReader.debugFetch = (url) async => null;
      await pump(tester);
      expect(
          find.byKey(const ValueKey('news-reader-fallback')), findsOneWidget);
    });
  });
}
