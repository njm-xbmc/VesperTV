// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/screens/news/news_screen.dart';
import 'package:nox_iptv/services/news/news_bank.dart';
import 'package:nox_iptv/services/news/news_match.dart';
import 'package:nox_iptv/services/news/news_service.dart';
import 'package:nox_iptv/services/news/news_story.dart';
import 'package:nox_iptv/screens/news/news_story_screen.dart';
import 'package:nox_iptv/widgets/breaking_news_overlay.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:provider/provider.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _rss = '''<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:media="http://search.yahoo.com/mrss/"
     xmlns:dc="http://purl.org/dc/elements/1.1/"
     xmlns:content="http://purl.org/rss/1.0/modules/content/">
<channel><title>Outlet</title>
<item>
  <title>Storm knocks out power to 200,000 in Quebec</title>
  <link>https://example.ca/storm</link>
  <description>&lt;p&gt;Hydro-Québec crews &amp;amp; teams work overnight.&lt;/p&gt;</description>
  <pubDate>Mon, 15 Dec 2026 14:05:00 -0500</pubDate>
  <media:content url="https://img.example.ca/small.jpg" medium="image" width="320"/>
  <media:content url="https://img.example.ca/big.jpg" medium="image" width="1280"/>
</item>
<item>
  <title>Budget vote tonight</title>
  <guid isPermaLink="true">https://example.ca/budget</guid>
  <description>Budget vote tonight</description>
  <dc:date>2026-12-15T18:00:00Z</dc:date>
  <enclosure url="https://img.example.ca/budget.png" type="image/png" length="1"/>
</item>
<item>
  <title>Snow day</title>
  <link>https://example.ca/snow</link>
  <content:encoded><![CDATA[<p><img src="https://img.example.ca/snow.webp"/>Schools closed.</p>]]></content:encoded>
</item>
<item>
  <title>Podcast episode</title>
  <link>https://example.ca/pod</link>
  <enclosure url="https://cdn.example.ca/ep.mp3" type="audio/mpeg" length="1"/>
</item>
</channel></rss>''';

const _atom = '''<?xml version="1.0" encoding="utf-8"?>
<feed xmlns="http://www.w3.org/2005/Atom" xmlns:media="http://search.yahoo.com/mrss/">
  <title>Atom outlet</title>
  <link rel="self" href="https://example.org/feed"/>
  <entry>
    <title type="html">Ceasefire talks resume in Geneva</title>
    <link rel="alternate" href="https://example.org/ceasefire"/>
    <published>2026-12-15T13:00:00+01:00</published>
    <summary type="html">&lt;b&gt;Delegations&lt;/b&gt; meet again.</summary>
    <media:thumbnail url="https://img.example.org/c.jpg"/>
  </entry>
  <entry>
    <title>No link entry</title>
    <updated>2026-12-15T10:00:00Z</updated>
  </entry>
</feed>''';

NewsStory _s(String outlet, String title, DateTime at) => NewsStory(
    outletId: outlet,
    title: title,
    link: 'https://$outlet/$title',
    published: at);

Channel _ch(String id, String name) => Channel(
    id: 'p::xt_live_$id',
    rawId: 'xt_live_$id',
    name: name,
    url: 'http://x/$id',
    group: 'News',
    playlistId: 'p');

const _bankJson = '''{
 "version": 1,
 "countries": {
  "CA": {"name": "Canada", "lang": "en",
   "googleNews": {"hl": "en-CA", "gl": "CA", "ceid": "CA:en"},
   "outlets": [
    {"id": "cbc", "name": "CBC News", "channels": ["CBC News Network"],
     "feeds": {"top": "https://cbc.test/top", "world": "https://cbc.test/world"}},
    {"id": "bad", "name": "No top", "feeds": {"world": "https://bad.test"}}
   ],
   "regions": {
    "QC": {"name": "Québec", "outlets": [
      {"id": "lapresse", "name": "La Presse", "lang": "fr",
       "feeds": {"top": "https://lapresse.test/top"}}]},
    "NU": {"name": "Nunavut"},
    "ON": {"name": "Ontario", "outlets": [
      {"id": "cbc-on", "name": "CBC Toronto",
       "feeds": {"top": "https://cbc-on.test/top"}}]}
   }
  },
  "US": {"name": "United States",
   "googleNews": {"hl": "en-US", "gl": "US", "ceid": "US:en"},
   "outlets": [{"id": "npr", "name": "NPR", "feeds": {"top": "https://npr.test/top"}}],
   "regions": {"VT": {"name": "Vermont"}}}
 }
}''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('feed parser', () {
    test('RSS: title, link, plain summary, the widest media:content, date', () {
      final s = NewsFeedParser.parse(_rss, outletId: 'cbc');
      expect(s, hasLength(4));
      expect(s[0].title, 'Storm knocks out power to 200,000 in Quebec');
      expect(s[0].link, 'https://example.ca/storm');
      expect(s[0].summary, 'Hydro-Québec crews & teams work overnight.');
      expect(s[0].imageUrl, 'https://img.example.ca/big.jpg');
      expect(s[0].published, DateTime.utc(2026, 12, 15, 19, 5));
    });

    test('RSS: guid link, repeated headline dropped, image enclosure, dc:date',
        () {
      final s = NewsFeedParser.parse(_rss, outletId: 'cbc')[1];
      expect(s.link, 'https://example.ca/budget');
      expect(s.summary, '');
      expect(s.imageUrl, 'https://img.example.ca/budget.png');
      expect(s.published, DateTime.utc(2026, 12, 15, 18));
    });

    test('RSS: <img> in content:encoded; an audio enclosure is no picture', () {
      final s = NewsFeedParser.parse(_rss, outletId: 'cbc');
      expect(s[2].imageUrl, 'https://img.example.ca/snow.webp');
      expect(s[2].summary, 'Schools closed.');
      expect(s[3].imageUrl, isNull);
    });

    test('Atom: alternate link, media:thumbnail, offset date', () {
      final s = NewsFeedParser.parse(_atom, outletId: 'atom');
      expect(s, hasLength(2));
      expect(s[0].link, 'https://example.org/ceasefire');
      expect(s[0].imageUrl, 'https://img.example.org/c.jpg');
      expect(s[0].summary, 'Delegations meet again.');
      expect(s[0].published, DateTime.utc(2026, 12, 15, 12));
      expect(s[1].link, '');
      expect(s[1].published, DateTime.utc(2026, 12, 15, 10));
    });

    test('a web page or junk is no feed (never scraped)', () {
      expect(
          NewsFeedParser.parse('<html><body>hi</body></html>', outletId: 'x'),
          isEmpty);
      expect(NewsFeedParser.parse('not xml', outletId: 'x'), isEmpty);
    });
  });

  group('breaking news', () {
    final now = DateTime.utc(2026, 12, 15, 15);
    test('3 outlets, same story, within 30 min = breaking', () {
      final found = findBreaking({
        'cbc': [
          _s('cbc', 'Earthquake strikes northern Japan, tsunami warning issued',
              now.subtract(const Duration(minutes: 10)))
        ],
        'ctv': [
          _s('ctv', 'Powerful earthquake strikes Japan; tsunami warning',
              now.subtract(const Duration(minutes: 20)))
        ],
        'global': [
          _s('global', 'Hockey night recap', now),
          _s('global', 'Tsunami warning after earthquake in northern Japan',
              now.subtract(const Duration(minutes: 5))),
        ],
      }, now: now);
      expect(found, hasLength(1));
      expect(found.first.outlets, 3);
      expect(found.first.lead.outletId, 'global');
    });

    test('2 outlets is not breaking; nor one outlet twice', () {
      expect(
          findBreaking({
            'cbc': [
              _s('cbc', 'Earthquake strikes northern Japan', now),
              _s('cbc', 'Northern Japan earthquake strikes', now),
            ],
            'ctv': [_s('ctv', 'Earthquake strikes northern Japan', now)],
          }, now: now),
          isEmpty);
    });

    test('spread over more than 30 min, out of the top 3, or old = not', () {
      Map<String, List<NewsStory>> tops(List<Duration> ago) => {
            for (final (i, a) in ago.indexed)
              'o$i': [
                _s('o$i', 'Earthquake strikes northern Japan', now.subtract(a))
              ]
          };
      expect(
          findBreaking(
              tops(const [
                Duration(minutes: 1),
                Duration(minutes: 20),
                Duration(minutes: 45)
              ]),
              now: now),
          isEmpty);
      expect(
          findBreaking(
              tops(const [
                Duration(hours: 3),
                Duration(hours: 3),
                Duration(hours: 3)
              ]),
              now: now),
          isEmpty);
      final deep = {
        for (final o in ['a', 'b', 'c'])
          o: [
            for (var i = 0; i < 3; i++) _s(o, '${o}lead$i ${o}item$i', now),
            _s(o, 'Earthquake strikes northern Japan', now),
          ]
      };
      expect(findBreaking(deep, now: now), isEmpty);
    });

    test('different stories that share common words stay apart', () {
      expect(
          sameStory(significantWords('Prime minister visits flood zone'),
              significantWords('Prime minister announces new budget')),
          isFalse);
      expect(
          sameStory(significantWords('Séisme au Québec : la région secouée'),
              significantWords('Un séisme secoue la région de Québec')),
          isTrue);
    });
  });

  group('Watch live', () {
    final story = NewsStory(
        outletId: 'cbc',
        title: 'White House briefing on the border deal',
        link: 'https://x');

    test('an event-named news channel with no guide comes first', () {
      final channels = [
        _ch('1', 'CA| CBC News Network HD'),
        _ch('2', 'NEWS 03: White House briefing @ 15 Dec 02:00 PM ET'),
        _ch('3', 'NEWS 04: NO EVENT'),
        _ch('4', 'Cooking 24/7'),
      ];
      final m = newsChannelsFor(story, channels,
          outlet: const NewsOutlet(
              id: 'cbc',
              name: 'CBC News',
              feeds: {'top': 'x'},
              channels: ['CBC News Network']));
      expect(m.map((x) => x.channel.name).toList(), [
        'NEWS 03: White House briefing @ 15 Dec 02:00 PM ET',
        'CA| CBC News Network HD',
      ]);
      expect(m.first.why, 'name');
    });

    test('a 24/7 channel with the programme in its name; a guide title on now',
        () {
      final channels = [
        _ch('1', '24/7 White House Briefing Room'),
        _ch('2', 'World News Live'),
      ];
      final m = newsChannelsFor(story, channels,
          nowTitle: (c) => c.name == 'World News Live'
              ? 'Border deal: White House briefing'
              : null);
      expect(m.map((x) => x.why).toList(), ['name', 'guide']);
    });

    test('idle event slots never; whole words only for outlets', () {
      final m = newsChannelsFor(
          NewsStory(outletId: 'abc', title: 'Quiet day', link: 'x'),
          [
            _ch('1', 'ABC NEWS 01: NO EVENT'),
            _ch('2', 'ABCD Kids'),
            _ch('3', 'US: ABC News Live')
          ],
          outlet: const NewsOutlet(
              id: 'abc', name: 'ABC News', feeds: {'top': 'x'}));
      expect(m.map((x) => x.channel.name).toList(), ['US: ABC News Live']);
    });
  });

  group('region picker and outlets', () {
    late NewsService news;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      news = NewsService(storage)..debugSetBank(NewsBank.parse(_bankJson)!);
    });

    test('a broken outlet (no top feed) is left out of the bank', () {
      expect(news.bank.countries['CA']!.outlets.map((o) => o.id), ['cbc']);
    });

    test('country + region: national, the region\'s own, Google News',
        () async {
      await news
          .setPrefs(const NewsPrefs(countries: ['CA'], regions: ['CA:QC']));
      expect(news.outlets().map((o) => o.id).toList(),
          ['cbc', 'lapresse', 'gnews-ca']);
    });

    test('a region with no outlet reads Google News for that place', () async {
      await news
          .setPrefs(const NewsPrefs(countries: ['CA'], regions: ['CA:NU']));
      final regional = news.outlets()[1];
      expect(regional.id, 'gnews-ca-nu');
      expect(regional.feeds['top'],
          contains('/rss/headlines/section/geo/Nunavut?hl=en-CA&gl=CA'));
    });

    test('hiding an outlet, topics, and the choices survive a reload',
        () async {
      await news.setPrefs(
          const NewsPrefs(countries: ['CA'], topics: ['world', 'top']));
      await news.hideOutlet('cbc');
      expect(news.outlets().map((o) => o.id), ['gnews-ca']);
      final p = NewsPrefs.parse(news.prefs.encode());
      expect(p.country, 'CA');
      expect(p.hiddenOutlets, {'cbc'});
      expect(p.shownTopics, ['top', 'world']);
    });

    test('several regions, one from across the border, no outlet twice',
        () async {
      await news.setPrefs(const NewsPrefs(
          countries: ['CA'], regions: ['CA:QC', 'CA:ON', 'US:VT', 'CA:QC']));
      expect(news.pickedRegions().map((r) => r.key).toList(),
          ['CA:QC', 'CA:ON', 'US:VT']);
      expect(news.outlets().map((o) => o.id).toList(),
          ['cbc', 'lapresse', 'cbc-on', 'gnews-us-vt', 'gnews-ca']);
      expect(news.regionNameOf('lapresse'), 'Québec');
      expect(news.regionNameOf('cbc-on'), 'Ontario');
      expect(news.regionNameOf('gnews-us-vt'), 'Vermont');
      expect(news.regionNameOf('cbc'), isNull);
      expect(news.outletsOf('CA:ON').map((o) => o.id), ['cbc-on']);
    });

    test('the old single region becomes the list', () {
      final p = NewsPrefs.parse('{"country":"CA","region":"QC"}');
      expect(p.regions, ['CA:QC']);
      final noCountry = NewsPrefs.parse('{"region":"ON"}');
      expect(noCountry.regions, [':ON']);
      expect(NewsPrefs.parse(p.encode()).regions, ['CA:QC']);
    });

    test('a region of the device country (no country picked) resolves',
        () async {
      await news.setPrefs(const NewsPrefs(countries: ['CA'], regions: [':ON']));
      expect(news.pickedRegions().single.key, 'CA:ON');
    });

    test('pick / unpick a region keeps the others', () async {
      await news
          .setPrefs(const NewsPrefs(countries: ['CA'], regions: ['CA:QC']));
      final ca = news.bank.countries['CA']!;
      await news.pickRegion(ca, ca.regions['ON']!, true);
      expect(news.prefs.regions, ['CA:QC', 'CA:ON']);
      await news.pickRegion(ca, ca.regions['QC']!, false);
      expect(news.prefs.regions, ['CA:ON']);
    });
  });

  group('News tab', () {
    late NewsService news;
    late AppPreferences prefs;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      prefs = AppPreferences(storage);
      await prefs.init();
      news = NewsService(storage)..debugSetBank(NewsBank.parse(_bankJson)!);
      await news
          .setPrefs(const NewsPrefs(countries: ['CA'], regions: ['CA:QC']));
      news.debugFetch = (url) async => _rss;
    });

    testWidgets('outlet chips, topic chips, stories; the remote walks them',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(960, 540));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ChangeNotifierProvider.value(
          value: prefs, child: MaterialApp(home: NewsScreen(service: news))));
      await tester.pumpAndSettle();
      expect(find.text('CBC News'), findsWidgets);
      expect(find.text('La Presse'), findsOneWidget);
      expect(find.text('Top stories'), findsOneWidget);
      // One country + one region = 2 places: the chip row is there.
      expect(find.text('Canada'), findsWidgets);
      // One story per outlet's top feed, deduplicated by link.
      expect(find.text('Storm knocks out power to 200,000 in Quebec'),
          findsWidgets);

      String? focused() => FocusManager.instance.primaryFocus?.debugLabel;
      expect(focused(), 'news-outlets');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(focused(), 'news-topics');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(focused(), 'news-list');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(focused(), 'news-topics');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(focused(), 'news-header');
    });

    // GitHub #58 (Samsung Fold 7 folded): the TV's list + preview squeezed
    // every title to a word. A narrow phone: the list alone, full width.
    testWidgets('a narrow phone: one column, no preview, no remote hints',
        (tester) async {
      tester.view.physicalSize = const Size(400, 860);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ChangeNotifierProvider.value(
          value: prefs, child: MaterialApp(home: NewsScreen(service: news))));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final title = find.text('Storm knocks out power to 200,000 in Quebec');
      expect(title, findsOneWidget, reason: 'in the list only, no preview');
      expect(tester.getSize(title.first).width, greaterThan(150),
          reason: 'the title gets the width, not a word per line');
      expect(find.textContaining('Hold OK'), findsNothing);
      expect(find.text('Refresh'), findsNothing, reason: 'icon only');
    });
  });

  test(
      'the bundled feed bank and the site copy parse, every outlet has a top feed',
      () async {
    final bundled =
        NewsBank.parse(await rootBundle.loadString(NewsBank.assetPath))!;
    for (final code in [
      'CA',
      'US',
      'GB',
      'FR',
      'ES',
      'IT',
      'GR',
      'DE',
      'PL',
      'UA',
      'PT'
    ]) {
      final c = bundled.countries[code];
      expect(c, isNotNull, reason: code);
      expect(c!.outlets, isNotEmpty, reason: code);
      expect(c.googleOutlet, isNotNull, reason: code);
    }
    expect(bundled.countries['CA']!.regions, hasLength(13));
    expect(bundled.countries['US']!.regions, hasLength(51));
    final ids = <String>{};
    for (final c in bundled.countries.values) {
      for (final o in [
        ...c.outlets,
        for (final r in c.regions.values) ...r.outlets
      ]) {
        expect(ids.add(o.id), isTrue, reason: 'duplicate ${o.id}');
        expect(o.feeds['top'], startsWith('http'));
      }
    }
  });

  group('Breaking pop-up and Play / Pause', () {
    late StorageService storage;
    late NewsService news;
    late AppPreferences prefs;
    final story = BreakingStory([
      NewsStory(
          outletId: 'cbc',
          title: 'Earthquake strikes northern Japan',
          link: 'https://cbc.test/quake',
          published: DateTime.now().toUtc()),
    ]);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
      news = NewsService(storage)..debugSetBank(NewsBank.parse(_bankJson)!);
      NewsService.instance = news;
      prefs = AppPreferences(storage);
      await prefs.init();
    });
    tearDown(() => NewsService.instance = null);

    Future<int> pump(WidgetTester tester, GlobalKey<NavigatorState> nav,
        {required bool popup}) async {
      var paused = 0;
      await tester.pumpWidget(ChangeNotifierProvider.value(
          value: prefs,
          child: MaterialApp(
            navigatorKey: nav,
            builder: (context, child) => Stack(children: [
              child!,
              BreakingNewsOverlay(storage: storage, navigatorKey: nav),
            ]),
            home: Focus(
              autofocus: true,
              onKeyEvent: (_, e) {
                if (e is KeyDownEvent &&
                    e.logicalKey == LogicalKeyboardKey.mediaPlayPause) {
                  paused++;
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: const Scaffold(body: Text('player')),
            ),
          )));
      if (popup) {
        BreakingNewsOverlay.debugShow(story);
        await tester.pump();
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.mediaPlayPause);
      await tester.pumpAndSettle();
      return paused;
    }

    testWidgets('with the pop-up: Play / Pause opens it, nothing pauses',
        (tester) async {
      final nav = GlobalKey<NavigatorState>();
      final focusBefore = <String?>[];
      final paused = await pump(tester, nav, popup: true);
      expect(paused, 0);
      expect(find.byType(NewsStoryScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('breaking-news')), findsNothing);
      expect(focusBefore, isEmpty);
      // The story stays on top of the News tab with its tag.
      expect(news.pinned().single.link, 'https://cbc.test/quake');
      // The pop-up is gone: Play / Pause is the app's again.
      nav.currentState!.pop();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.mediaPlayPause);
      await tester.pump();
      expect(BreakingNewsOverlay.takePlayPause(), isFalse);
    });

    testWidgets('without the pop-up: Play / Pause pauses as before',
        (tester) async {
      final paused =
          await pump(tester, GlobalKey<NavigatorState>(), popup: false);
      expect(paused, 1);
      expect(find.byType(NewsStoryScreen), findsNothing);
      expect(BreakingNewsOverlay.takePlayPause(), isFalse);
    });

    testWidgets('the pop-up never takes focus', (tester) async {
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(MaterialApp(
        navigatorKey: nav,
        builder: (context, child) => Stack(children: [
          child!,
          BreakingNewsOverlay(storage: storage, navigatorKey: nav),
        ]),
        home: const Scaffold(
            body:
                TextButton(autofocus: true, onPressed: null, child: Text('x'))),
      ));
      await tester.pump();
      final before = FocusManager.instance.primaryFocus;
      BreakingNewsOverlay.debugShow(story);
      await tester.pump();
      expect(find.byKey(const ValueKey('breaking-news')), findsOneWidget);
      expect(FocusManager.instance.primaryFocus, before);
      await tester.pump(const Duration(seconds: 16));
      expect(find.byKey(const ValueKey('breaking-news')), findsNothing);
      await tester.pump(const Duration(minutes: 2));
    });
  });

  test('pinned Breaking news stays an hour', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final news = NewsService(storage);
    final at = DateTime(2026, 12, 15, 12);
    news.pinBreaking(NewsStory(outletId: 'a', title: 'T', link: 'https://a/t'),
        now: at);
    expect(news.pinned(now: at.add(const Duration(minutes: 59))), hasLength(1));
    expect(news.pinned(now: at.add(const Duration(minutes: 61))), isEmpty);
  });

  testWidgets('2+ regions: a region chip row, its outlets, the region tag',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    final news = NewsService(storage)..debugSetBank(NewsBank.parse(_bankJson)!);
    await news.setPrefs(
        const NewsPrefs(countries: ['CA'], regions: ['CA:QC', 'CA:ON']));
    news.debugFetch = (url) async => url.contains('cbc-on')
        ? _rss.replaceAll('example.ca/', 'example.ca/on-')
        : _rss;
    await tester.binding.setSurfaceSize(const Size(960, 540));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ChangeNotifierProvider.value(
        value: prefs, child: MaterialApp(home: NewsScreen(service: news))));
    await tester.pumpAndSettle();
    expect(find.text('Québec'), findsWidgets);
    expect(find.text('Ontario'), findsWidgets);
    // Up from the outlets = the place chips (All, Canada, Québec, Ontario),
    // Right twice = Québec.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'news-regions');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    // Québec's outlets only: La Presse, no CBC Toronto chip.
    expect(find.text('La Presse'), findsOneWidget);
    expect(find.text('CBC Toronto'), findsNothing);
    expect(find.textContaining('La Presse · Québec'), findsWidgets);
  });

  for (final size in const [Size(960, 540), Size(1920, 1080)]) {
    testWidgets(
        'chip rows keep the focused chip whole, page inside the screen '
        '(${size.width.toInt()}x${size.height.toInt()})', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      final prefs = AppPreferences(storage);
      await prefs.init();
      final news = NewsService(storage)
        ..debugSetBank(NewsBank.parse(_bankJson)!);
      await news.setPrefs(
          const NewsPrefs(countries: ['CA'], regions: ['CA:QC', 'CA:ON']));
      news.debugFetch = (url) async => _rss;
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ChangeNotifierProvider.value(
          value: prefs, child: MaterialApp(home: NewsScreen(service: news))));
      await tester.pumpAndSettle();
      final screen = Offset.zero & size;
      void checkFocusedChipWhole() {
        final rows = find.byType(SingleChildScrollView).evaluate().toList();
        for (final e in rows) {
          final box = e.renderObject! as RenderBox;
          final rowRect = box.localToGlobal(Offset.zero) & box.size;
          expect(screen.contains(rowRect.topLeft), isTrue);
          expect(rowRect.right, lessThanOrEqualTo(size.width));
        }
        expect(tester.takeException(), isNull);
        // The focused chip sits whole inside its row (never cut at an edge).
        final focused = find.byWidgetPredicate((w) =>
            w.runtimeType.toString() == '_Chip' && (w as dynamic).focused);
        for (final e in focused.evaluate()) {
          final chip = e.renderObject! as RenderBox;
          final chipRect = chip.localToGlobal(Offset.zero) & chip.size;
          final row = find
              .ancestor(
                  of: find.byWidget(e.widget),
                  matching: find.byType(SingleChildScrollView))
              .evaluate()
              .toList();
          if (row.isEmpty) continue;
          final rb = row.first.renderObject! as RenderBox;
          final rowRect = rb.localToGlobal(Offset.zero) & rb.size;
          expect(chipRect.left, greaterThanOrEqualTo(rowRect.left - 0.5));
          expect(chipRect.right, lessThanOrEqualTo(rowRect.right + 0.5));
        }
      }

      Rect? chipRect(String label) {
        final f = find.text(label);
        if (f.evaluate().isEmpty) return null;
        return tester.getRect(f.first);
      }

      // Walk the outlet row right to its end, then back to its start.
      checkFocusedChipWhole();
      for (var i = 0; i < 12; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        await tester.pump();
        checkFocusedChipWhole();
      }
      for (var i = 0; i < 12; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump();
        await tester.pump();
        checkFocusedChipWhole();
      }
      // Back at the first chip: the row rests at its start, nothing cut.
      final all = chipRect('All');
      expect(all, isNotNull);
      expect(all!.left, greaterThanOrEqualTo(0));
      final label = chipRect('La Presse');
      if (label != null) {
        expect(label.right, lessThanOrEqualTo(size.width));
      }
    });
  }

  group('several countries', () {
    late NewsService news;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      news = NewsService(storage)..debugSetBank(NewsBank.parse(_bankJson)!);
    });

    test('the old single country migrates into the list', () {
      final p = NewsPrefs.parse('{"country":"CA","hidden":["x"]}');
      expect(p.countries, ['CA']);
      expect(p.hiddenOutlets, {'x'});
      final again = NewsPrefs.parse(p.encode());
      expect(again.countries, ['CA']);
      expect(NewsPrefs.parse('{"countries":["US","CA","US"]}').countries,
          ['US', 'CA']);
      expect(NewsPrefs.parse('{}').countries, isEmpty);
      // A build from before several countries still reads the main one.
      expect(
          jsonDecode(
              const NewsPrefs(countries: ['US', 'CA']).encode())['country'],
          'US');
    });

    test('pick / unpick countries; outlets of each, no outlet twice', () async {
      await news.setPrefs(const NewsPrefs(countries: ['CA']));
      await news.pickCountry(news.bank.countries['US']!, true);
      expect(news.prefs.countries, ['CA', 'US']);
      expect(news.outlets().map((o) => o.id).toList(),
          ['cbc', 'npr', 'gnews-ca', 'gnews-us']);
      expect(news.regionNameOf('npr'), 'United States');
      expect(news.regionNameOf('cbc'), 'Canada');
      expect(news.outletsOf('US').map((o) => o.id), ['npr', 'gnews-us']);
      await news.pickCountry(news.bank.countries['US']!, false);
      expect(news.prefs.countries, ['CA']);
      expect(news.regionNameOf('cbc'), isNull);
    });

    test('the chips: countries then regions, only with 2+ in total', () async {
      await news.setPrefs(const NewsPrefs(countries: ['CA']));
      expect(news.chips(), isEmpty);
      await news.setPrefs(
          const NewsPrefs(countries: ['CA', 'US'], regions: ['CA:QC']));
      expect(news.chips().map((c) => c.name).toList(),
          ['Canada', 'United States', 'Québec']);
    });

    test('a topic mixes every country\'s feed, a shared story once', () async {
      String feedOf(String t, String link) => '<rss version="2.0"><channel>'
          '<item><title>$t</title><link>$link</link></item></channel></rss>';
      news.debugFetch = (url) async {
        if (url.contains('cbc.test')) {
          return '<rss version="2.0"><channel>'
              '<item><title>Shared</title><link>https://s.test/1</link></item>'
              '<item><title>Only CA</title><link>https://s.test/ca</link></item>'
              '</channel></rss>';
        }
        if (url.contains('npr.test')) {
          return '<rss version="2.0"><channel>'
              '<item><title>Shared</title><link>https://s.test/1</link></item>'
              '<item><title>Only US</title><link>https://s.test/us</link></item>'
              '</channel></rss>';
        }
        return feedOf('x', 'https://x.test/${url.hashCode}');
      };
      await news.setPrefs(const NewsPrefs(countries: ['CA', 'US']));
      await news.load(null, 'top');
      final titles = news.stories(null, 'top')!.map((s) => s.title).toList();
      expect(titles.where((t) => t == 'Shared'), hasLength(1));
      expect(titles, containsAll(['Only CA', 'Only US']));
    });

    test('Breaking looks at every picked country\'s outlets', () async {
      news.debugFetch = (url) async => _rss;
      await news.setPrefs(const NewsPrefs(countries: ['CA', 'US']));
      final tops = await news.tops();
      expect(tops.keys, containsAll(['cbc', 'npr']));
      expect(tops.keys.any((k) => k.startsWith('gnews-')), isFalse);
    });
  });

  testWidgets(
      'the chip row: All, each country, each region; the outlets follow',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    final news = NewsService(storage)..debugSetBank(NewsBank.parse(_bankJson)!);
    await news
        .setPrefs(const NewsPrefs(countries: ['CA', 'US'], regions: ['CA:QC']));
    news.debugFetch = (url) async => _rss;
    await tester.binding.setSurfaceSize(const Size(960, 540));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ChangeNotifierProvider.value(
        value: prefs, child: MaterialApp(home: NewsScreen(service: news))));
    await tester.pumpAndSettle();
    expect(find.text('Canada'), findsWidgets);
    expect(find.text('United States'), findsWidgets);
    expect(find.text('Québec'), findsWidgets);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    // On the United States chip: NPR's chip, no CBC.
    expect(find.text('NPR'), findsWidgets);
    expect(find.text('CBC News'), findsNothing);
  });

  testWidgets(
      '60k channels: the story page shows in its first frame, '
      'Watch live fills in later and is kept for the story', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    final news = NewsService(storage)..debugSetBank(NewsBank.parse(_bankJson)!);
    await news.setPrefs(const NewsPrefs(countries: ['CA']));
    NewsChannelIndex.debugReset();
    NewsStoryScreen.debugChannels = [
      for (var i = 0; i < 60000; i++) _ch('$i', 'Channel number $i HD'),
      _ch('cbc', 'CA| CBC News Network HD'),
    ];
    addTearDown(() => NewsStoryScreen.debugChannels = null);
    final story = NewsStory(
        outletId: 'cbc',
        title: 'Storm knocks out power in Quebec',
        link: 'https://cbc.test/storm');
    Future<void> open() => tester.pumpWidget(ChangeNotifierProvider.value(
        value: prefs,
        child:
            MaterialApp(home: NewsStoryScreen(story: story, service: news))));
    await open();
    expect(find.text('Storm knocks out power in Quebec'), findsOneWidget);
    expect(find.byKey(const ValueKey('news-watch-0')), findsNothing);
    var frames = 0;
    while (find.byKey(const ValueKey('news-watch-0')).evaluate().isEmpty &&
        frames < 2000) {
      await tester.pump(const Duration(milliseconds: 1));
      frames++;
    }
    expect(find.text('CA| CBC News Network HD'), findsOneWidget);
    // Opened again: the kept answer, in its first frames.
    await tester.pumpWidget(const SizedBox());
    await open();
    await tester.pump();
    expect(find.text('CA| CBC News Network HD'), findsOneWidget);
  });

  test('60k channels: the index and the match let the event loop run',
      () async {
    NewsChannelIndex.debugReset();
    final channels = [
      for (var i = 0; i < 60000; i++) _ch('$i', 'Channel number $i HD'),
      _ch('n',
          'NEWS 03: Storm knocks out power in Quebec @ 15 Dec 02:00 PM ET'),
    ];
    var ticks = 0;
    final ticker = Timer.periodic(Duration.zero, (_) => ticks++);
    final clock = Stopwatch()..start();
    final m = await newsChannelsForAsync(
        NewsStory(
            outletId: 'x',
            title: 'Storm knocks out power in Quebec',
            link: 'https://x'),
        channels);
    ticker.cancel();
    expect(m.single.why, 'name');
    expect(ticks, greaterThan(5),
        reason:
            'other work ran between slices (${clock.elapsedMilliseconds} ms)');
    // The same list again: the kept index, no folding.
    final again = Stopwatch()..start();
    await newsChannelsForAsync(
        NewsStory(outletId: 'x', title: 'Other story', link: 'https://y'),
        channels);
    expect(again.elapsedMilliseconds, lessThan(clock.elapsedMilliseconds));
  });
}
