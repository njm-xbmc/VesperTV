// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/models/sports.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/playing_game.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/same_show.dart';
import 'package:nox_iptv/services/sports_channel_matcher.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/widgets/live_source_drawer.dart';
import 'package:nox_iptv/widgets/player_panel_parts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Stream sources > Also on (owner, 2026-12-12, with another app's sheet:
/// "show matching programs sources ... which channels plays the same
/// program").

/// The guide's on-now programmes from a map (the real one reads its slice
/// at start); the search itself is the real one on an in-memory guide.
class _Guide extends EpgService {
  _Guide(super.storage, {required super.database, required this.onNow});

  final Map<String, EpgProgram> onNow;

  @override
  EpgProgram? getCurrentProgram(String channelId) =>
      onNow[normalizeEpgId(channelId)];
}

/// What the viewer may see (hidden, locked, kids, playlists off already
/// left out, as `visibleChannels` does).
class _Playlists extends PlaylistManager {
  _Playlists(StorageService storage, this.visible, {this.playlists = 1})
      : super(storage, CatalogDatabase());

  final List<Channel> visible;
  final int playlists;

  @override
  List<Channel> visibleChannels(
          {String? playlistId, String? groupTitle, required String category}) =>
      visible;

  @override
  List<PlaylistProfile> get profiles => [
        for (var i = 0; i < playlists; i++)
          PlaylistProfile(
              id: 'p$i',
              name: 'List $i',
              mode: 'm3u',
              sortOrder: i,
              createdAt: DateTime(2026)),
      ];

  @override
  String playlistNameFor(String playlistId) => 'List $playlistId';

  @override
  Future<void> ensureLiveChannelsLoaded() async {}
}

Channel _ch(String name, String epg, {String playlist = 'p0'}) => Channel(
    id: '$playlist::$name',
    rawId: epg,
    playlistId: playlist,
    name: name,
    group: 'US',
    url: 'http://x/${Uri.encodeComponent(name)}.ts');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the title rule', () {
    test('tags, episodes and episode titles left out; folded', () {
      final plain = sameShowParts('Forensic Files')!;
      expect(plain.key, 'forensic files');
      expect(plain.episode, isNull);
      for (final t in [
        '(New) Forensic Files',
        'NEW: Forensic Files',
        'Live: Forensic Files',
        'FORENSIC FILES',
        'Forensic Files S2 E4',
        'Forensic Files S02E04',
        'Forensic Files - The Magic Bullet',
        'Forensic Files (Episode 4)',
      ]) {
        expect(sameShowParts(t)?.key, 'forensic files', reason: t);
      }
      expect(sameShowParts('Forensic Files S2 E4')!.episode, 's2e4');
      expect(sameShowParts('Forensic Files S02E04')!.episode, 's2e4');
      expect(sameShowParts('Forensic Files - The Magic Bullet')!.episode,
          't:the magic bullet');
      expect(sameShowParts('Télématin')!.key, 'telematin');
      // A dash inside a word is the title's own.
      expect(sameShowParts('Spider-Man')!.key, 'spider man');
    });

    test('fillers, generic listings and games never match', () {
      for (final t in [
        'Paid Programming',
        'To Be Announced',
        'No information',
        'No program data available',
        'Off Air',
        'TBA',
        'News',
        'Movie',
        '',
        'Canadiens vs Maple Leafs',
        'NHL: Lakers @ Celtics',
      ]) {
        expect(sameShowParts(t), isNull, reason: t);
      }
    });
  });

  group('on a guide', () {
    late Database db;
    late StorageService storage;
    final now = DateTime.now();

    setUp(() async {
      sqfliteFfiInit();
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
      db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      await EpgDatabase.createSchema(db);
    });
    tearDown(() async {
      await db.close();
      PlayingGame.forget('p0::US| CRIME 24/7');
    });

    Future<_Guide> guide(List<(String, String, int, int)> rows) async {
      final g = EpgDatabase(database: db);
      final run = g.startSync('g');
      final out = <String, EpgProgram>{};
      await g.syncBatch(run, [
        for (final (ch, title, from, to) in rows)
          (
            channelId: ch,
            startMs: now.add(Duration(minutes: from)).millisecondsSinceEpoch,
            stopMs: now.add(Duration(minutes: to)).millisecondsSinceEpoch,
            title: title,
            image: null, description: null,
          )
      ]);
      await g.finishSync(run);
      await g.rebuildTitleList();
      for (final (ch, title, from, to) in rows) {
        if (from <= 0 && to > 0) {
          out[ch] = EpgProgram(
              channelId: ch,
              title: title,
              start: now.add(Duration(minutes: from)),
              stop: now.add(Duration(minutes: to)));
        }
      }
      return _Guide(storage, database: g, onNow: out);
    }

    final playing = _ch('US| CRIME 24/7', 'crime');

    Future<SameShowResult> find(_Guide epg, List<Channel> visible,
            {int playlists = 1}) =>
        SameShow.find(playing,
            playlist: _Playlists(storage, visible, playlists: playlists),
            epg: epg,
            storage: storage);

    test('the channels showing the same show now; copies and others out',
        () async {
      final epg = await guide([
        ('crime', 'Forensic Files S2 E4', -20, 10),
        ('tubi', '(New) Forensic Files S2 E4', -20, 10),
        ('prime', 'Forensic Files - The Magic Bullet', -5, 25),
        ('amc', 'FORENSIC FILES', -50, 40),
        ('later', 'Forensic Files', 60, 90),
        ('crimehd', 'Forensic Files S2 E4', -20, 10),
        ('extra', 'Forensic Files Extra', -10, 20),
        ('hidden', 'Forensic Files', -10, 20),
      ]);
      final visible = [
        playing,
        _ch('US| TUBI', 'tubi'),
        _ch('US| PRIME', 'prime'),
        _ch('US| AMC', 'amc'),
        _ch('US| LATER', 'later'),
        // The playing channel's copy (its Sources) and the same guide feed.
        _ch('US| CRIME 24/7 HD', 'crimehd'),
        _ch('US| CRIME ALT', 'crime'),
        _ch('US| EXTRA', 'extra'),
        // 'hidden' is not in what the viewer may see.
      ];
      final found = await find(epg, visible);
      expect(found.game, isFalse);
      expect([
        for (final e in found.entries) e.channel.name
      ], [
        'US| TUBI',
        'US| AMC',
        'US| PRIME'
      ], reason: 'the same episode first, then A to Z');
      expect(found.entries.first.sameEpisode, isTrue);
      expect(found.entries[1].sameEpisode, isFalse);
      expect(found.entries.first.programme!.stop.isAfter(now), isTrue);
      expect(found.entries.first.playlist, '', reason: 'one playlist');
    });

    test('the playlist name with 2+ playlists', () async {
      final epg = await guide([
        ('crime', 'Forensic Files', -20, 10),
        ('tubi', 'Forensic Files', -20, 10),
      ]);
      final found = await find(
          epg, [playing, _ch('US| TUBI', 'tubi', playlist: 'p1')],
          playlists: 2);
      expect(found.entries.single.playlist, 'List p1');
    });

    test('a filler or generic programme on now: nothing', () async {
      for (final title in ['No information', 'Paid Programming', 'News']) {
        await db.delete('programme');
        final epg = await guide([
          ('crime', title, -20, 10),
          ('tubi', title, -20, 10),
        ]);
        final found = await find(epg, [playing, _ch('US| TUBI', 'tubi')]);
        expect(found.entries, isEmpty, reason: title);
      }
    });

    test('a game: the game\'s channels, as This game lists them', () async {
      final epg = await guide([('crime', 'Forensic Files', -20, 10)]);
      final tsn = _ch('TSN 1', 'tsn1'), tsnHd = _ch('TSN 1 HD', 'tsn1hd');
      final copy = _ch('US| CRIME 24/7 HD', 'crimehd');
      PlayingGame.record(playing.id, (
        game: SportsGame(
          id: 'g1',
          league: const SportsLeague(
              id: 'nhl',
              espnPath: 'hockey/nhl',
              name: 'Hockey',
              shortName: 'NHL',
              logoUrl: ''),
          start: now,
          state: GameState.live,
          statusText: '2nd',
          home: const SportsTeam(
              id: 'mtl',
              name: 'Montreal Canadiens',
              shortName: 'Canadiens',
              abbreviation: 'MTL'),
          away: const SportsTeam(
              id: 'tor',
              name: 'Toronto Maple Leafs',
              shortName: 'Maple Leafs',
              abbreviation: 'TOR'),
        ),
        sources: [
          ChannelMatch(playing, MatchReason.pick, 1000),
          ChannelMatch(copy, MatchReason.pick, 900),
          ChannelMatch(tsn, MatchReason.pick, 800),
          ChannelMatch(tsnHd, MatchReason.pick, 700),
        ],
      ));
      final found = await find(epg, [playing, tsn, tsnHd, copy]);
      expect(found.game, isTrue);
      expect([for (final e in found.entries) e.channel.name], ['TSN 1'],
          reason: 'the playing one, its copy and TSN 1\'s copy out');
    });

    // The owner's Homatics: a 60k-channel playlist.
    test('60,000 channels, 2,000 showing it: fast, the index made once',
        () async {
      final rows = <(String, String, int, int)>[
        ('crime', 'Forensic Files', -20, 10),
        for (var i = 0; i < 2000; i++) ('ff$i', 'Forensic Files', -20, 10),
        for (var i = 0; i < 20000; i++) ('o$i', 'Other show $i', -20, 10),
      ];
      final epg = await guide(rows);
      final visible = [
        playing,
        for (var i = 0; i < 2000; i++) _ch('FF channel $i', 'ff$i'),
        for (var i = 0; i < 58000; i++) _ch('Channel $i', 'o${i % 20000}'),
      ];
      final first = Stopwatch()..start();
      final found = await find(epg, visible);
      first.stop();
      final again = Stopwatch()..start();
      await find(epg, visible);
      again.stop();
      expect(found.entries, hasLength(2000));
      // ignore: avoid_print
      print('SameShow 60k: first ${first.elapsedMilliseconds} ms, '
          'again ${again.elapsedMilliseconds} ms');
      expect(first.elapsedMilliseconds, lessThan(1500));
      expect(again.elapsedMilliseconds, lessThan(first.elapsedMilliseconds));
    });
  });

  group('by channel name', () {
    late Database db;
    late StorageService storage;
    final now = DateTime.now();

    setUp(() async {
      sqfliteFfiInit();
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
      db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      await EpgDatabase.createSchema(db);
    });
    tearDown(() => db.close());

    Future<_Guide> noGuide([Map<String, EpgProgram> onNow = const {}]) async =>
        _Guide(storage, database: EpgDatabase(database: db), onNow: onNow);

    Future<List<String>> names(Channel playing, List<Channel> visible,
        {_Guide? epg}) async {
      final found = await SameShow.find(playing,
          playlist: _Playlists(storage, visible),
          epg: epg ?? await noGuide(),
          storage: storage);
      return [for (final e in found.entries) e.channel.name];
    }

    String when(int fromMin) {
      final t = now.toUtc().add(Duration(minutes: fromMin));
      const m = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
      return '${t.day} ${m[t.month - 1]} $h:${t.minute.toString().padLeft(2, '0')} '
          '${t.hour >= 12 ? 'PM' : 'AM'} GMT';
    }

    test('the name rule: tags, 24/7, TV and quality words off', () {
      for (final n in [
        '24/7 Seinfeld',
        'Seinfeld 24/7',
        'US| SEINFELD 24/7',
        'UK: Seinfeld 24-7 HD',
        'Seinfeld TV',
        'US| Seinfeld 24/7 [FHD]',
      ]) {
        expect(sameShowOfName(n)?.key, 'seinfeld', reason: n);
      }
      for (final n in [
        'News',
        'US| MOVIES 24/7',
        'TSN+ 07: NO EVENT',
        '24/7'
      ]) {
        expect(sameShowOfName(n), isNull, reason: n);
      }
    });

    test('a 24/7 channel with no guide is found from a playing guide show',
        () async {
      final playing = _ch('US| TBS', 'tbs');
      final epg = await noGuide({
        'tbs': EpgProgram(
            channelId: 'tbs',
            title: 'Seinfeld S3 E1',
            start: now.subtract(const Duration(minutes: 5)),
            stop: now.add(const Duration(minutes: 20))),
      });
      final found = await names(
          playing,
          [
            playing,
            _ch('24/7 Seinfeld', 'x1'),
            _ch('US| SEINFELD 24/7 HD', 'x2'),
            _ch('UK: Seinfeld 24/7', 'x3'),
            _ch('US| Friends 24/7', 'x4'),
          ],
          epg: epg);
      // One row per channel (the HD copy of x1's name is a copy of x2's
      // only with the same region tag: three distinct channels here).
      expect(found.toSet(),
          {'24/7 Seinfeld', 'US| SEINFELD 24/7 HD', 'UK: Seinfeld 24/7'});
    });

    test('the playing channel has no guide: its own name says the show',
        () async {
      final playing = _ch('US| Seinfeld 24/7', 'p');
      final found = await names(playing, [
        playing,
        _ch('US| Seinfeld 24/7 HD', 'p2'), // its copy: Sources, not here
        _ch('Seinfeld TV', 'q'),
        _ch('Friends 24/7', 'r'),
      ]);
      expect(found, ['Seinfeld TV']);
    });

    test('a name event on now counts, one later or idle never', () async {
      final playing = _ch('US| Seinfeld 24/7', 'p');
      final found = await names(playing, [
        playing,
        _ch('NEWS 03: Seinfeld @ ${when(-30)}', 'e1'),
        _ch('NEWS 04: Seinfeld @ ${when(180)}', 'e2'),
        _ch('NEWS 05: Friends @ ${when(-30)}', 'e3'),
        _ch('TSN+ 07: NO EVENT', 'e4'),
      ]);
      expect(found.length, 1);
      expect(found.single, startsWith('NEWS 03'));
    });

    test('a generic name never matches, a generic playing name finds nothing',
        () async {
      final playing = _ch('US| NEWS', 'p');
      expect(
          await names(playing, [playing, _ch('UK: News 24/7', 'q')]), isEmpty);
    });

    test('guide rows come first, then name rows; copies once', () async {
      final guideRows = <(String, String, int, int)>[];
      final g = EpgDatabase(database: db);
      final run = g.startSync('g');
      await g.syncBatch(run, [
        (
          channelId: 'tubi',
          startMs:
              now.subtract(const Duration(minutes: 5)).millisecondsSinceEpoch,
          stopMs: now.add(const Duration(minutes: 25)).millisecondsSinceEpoch,
          title: 'Seinfeld',
          image: null, description: null,
        )
      ]);
      await g.finishSync(run);
      await g.rebuildTitleList();
      expect(guideRows, isEmpty);
      final playing = _ch('US| TBS', 'tbs');
      final epg = _Guide(storage, database: g, onNow: {
        'tbs': EpgProgram(
            channelId: 'tbs',
            title: 'Seinfeld',
            start: now.subtract(const Duration(minutes: 5)),
            stop: now.add(const Duration(minutes: 20))),
      });
      final found = await names(
          playing,
          [
            playing,
            _ch('US| Tubi', 'tubi'),
            _ch('UK| Seinfeld 24/7', 'a'),
            _ch('UK| Seinfeld 24/7 FHD', 'a2'),
            _ch('US| Tubi Seinfeld 24/7', 'tubi'),
          ],
          epg: epg);
      expect(found.first, 'US| Tubi', reason: 'guide rows first');
      expect(found.where((n) => n.startsWith('UK|')), hasLength(1));
      expect(found, hasLength(3),
          reason: 'the Tubi pair share a guide id: both guide rows');
      expect(found.last, 'UK| Seinfeld 24/7', reason: 'name rows last');
    });
  });

  group('the drawer\'s tabs', () {
    final sources = [
      LiveSourceEntry(
          channel: _ch('US| CRIME 24/7', 'crime'), playlist: '', current: true),
      LiveSourceEntry(
          channel: _ch('US| CRIME 24/7 HD', 'crimehd'),
          playlist: '',
          current: false),
    ];
    SameShowResult same(int n) => SameShowResult([
          for (var i = 0; i < n; i++)
            SameShowEntry(
                channel: _ch('Channel $i', 'c$i'),
                playlist: '',
                sameEpisode: i == 0),
        ]);

    Future<(Future<int?>, List<Channel>, List<int>)> open(WidgetTester tester,
        {int n = 3,
        bool withSame = true,
        Size size = const Size(960, 540)}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final picked = <Channel>[];
      final asked = <int>[0];
      late Future<int?> result;
      await tester.pumpWidget(MaterialApp(
          home: Builder(
              builder: (context) => TextButton(
                  onPressed: () => result = showLiveSourceDrawer(context,
                      entries: sources,
                      sameShow: withSame
                          ? () async {
                              asked[0]++;
                              return same(n);
                            }
                          : null,
                      onSameShow: picked.add),
                  child: const Text('open')))));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return (result, picked, asked);
    }

    testWidgets('Right = Also on (asked then), OK watches, Left = Sources',
        (tester) async {
      final (result, picked, asked) = await open(tester);
      expect(find.text('Also on'), findsOneWidget);
      expect(find.text('US| CRIME 24/7 HD'), findsOneWidget);
      expect(asked[0], 0, reason: 'not before the tab opens');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(asked[0], 1);
      expect(find.text('Channel 0'), findsOneWidget);
      expect(find.text('SAME EPISODE'), findsOneWidget);
      // Left = back to Sources (the drawer stays), Right again = no new ask.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text('US| CRIME 24/7 HD'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(asked[0], 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(picked.single.name, 'Channel 1');
      expect(await result, isNull, reason: 'no source picked');
      expect(find.byKey(const ValueKey('live-source-drawer')), findsNothing);
    });

    testWidgets('Left on Sources still closes; no tabs without Also on',
        (tester) async {
      var (result, _, _) = await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('live-source-drawer')), findsNothing);
      expect(await result, isNull);

      (result, _, _) = await open(tester, withSame: false);
      // One tab (Multiview's drawer): its name.
      expect(find.text('Stream sources'), findsOneWidget);
      expect(find.text('Also on'), findsNothing);
      // Right does nothing then.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('live-source-drawer')), findsOneWidget);
    });

    // Owner on 1283 (phone photos): "use the same kind of menu texture as
    // our left drawer. Especially on phone".
    for (final size in [const Size(390, 844), const Size(960, 540)]) {
      testWidgets(
          "the left drawer's look at ${size.width.toInt()} wide: its width, "
          'see-through, underlined tabs, the gold box', (tester) async {
        await open(tester, size: size);
        final drawer =
            tester.getRect(find.byKey(const ValueKey('live-source-drawer')));
        expect(
            drawer.width,
            closeTo(
                PlayerPanel.widthOn(tester.element(find.text('Sources'))), 1));
        expect(drawer.width, lessThan(size.width * 0.9),
            reason: 'never the whole phone');
        expect(drawer.right, size.width);
        final surface = tester
            .widget<Material>(find.byKey(const ValueKey('live-source-drawer')))
            .color!;
        expect(surface.a, lessThan(0.7), reason: 'see-through');
        expect(find.byType(PlayerPanelTabs), findsOneWidget);
        expect(find.byType(PlayerPanelRow), findsWidgets);
        expect(find.text('CURRENT STREAM'), findsOneWidget);
        expect(find.byType(PlayerPanelHint), findsOneWidget);
        // The row picked (the current stream) is the gold box.
        final picked =
            tester.widgetList<PlayerPanelRow>(find.byType(PlayerPanelRow));
        expect(picked.where((r) => r.selected), hasLength(1));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a tap on the tab (touch); 60 rows, then Load more',
        (tester) async {
      final (_, picked, _) = await open(tester, n: 75);
      await tester.tap(find.text('Also on'));
      await tester.pumpAndSettle();
      expect(find.text('Channel 0'), findsOneWidget);
      for (var i = 0; i < 60; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      }
      await tester.pumpAndSettle();
      expect(find.text('Load more (15 more)'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Channel 60'), findsOneWidget);
      expect(picked, isEmpty);
    });

    testWidgets('empty: says so', (tester) async {
      await open(tester, n: 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('No other channel shows this now.'), findsOneWidget);
    });
  });
}
