import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/sports.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/guide_games.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/xmltv_parser.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/time_format.dart';
import 'package:nox_iptv/widgets/game_poster.dart';
import 'package:nox_iptv/widgets/programme_art_view.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// .r.o.m.a.n. (Discord): "Posters for Sporting Events in the TV Guide",
/// like Teamarr's. The guide's own programme picture first, then a poster
/// VesperTV draws for a game Sports Trak knows the programme shows, then
/// TMDB's picture (owner: "1 first, and we fill those who don't have
/// them").
SportsLeague _league(String id) => kSportsLeagues.firstWhere((l) => l.id == id,
    orElse: () => kSportsLeagueBank.firstWhere((l) => l.id == id));

SportsGame _bullsJazz({GameState state = GameState.pre}) => SportsGame(
      id: '401',
      league: _league('nba'),
      start: DateTime.utc(2026, 12, 16, 1),
      state: state,
      statusText: state == GameState.live ? 'Q3 4:12' : '',
      away: SportsTeam(
          id: 'CHI',
          name: 'Chicago Bulls',
          shortName: 'Bulls',
          abbreviation: 'CHI',
          color: 'ce1141',
          altColor: '000000',
          score: state == GameState.pre ? null : '97'),
      home: SportsTeam(
          id: 'UTA',
          name: 'Utah Jazz',
          shortName: 'Jazz',
          abbreviation: 'UTA',
          color: '002b5c',
          altColor: 'f9a01b',
          score: state == GameState.pre ? null : '101'),
    );

final _channel = Channel(
    id: 'p::tsn1',
    rawId: 'tsn1',
    playlistId: 'p',
    name: 'TSN 1',
    group: 'Sports',
    url: 'http://x/live/u/p/1.ts');

class _Epg extends EpgService {
  _Epg(super.storage, this.image);
  final String? image;
  @override
  Future<String?> programmeImage(String channelId, DateTime start) async =>
      image;
}

void main() {
  sqfliteFfiInit();

  group('programme pictures from the guide', () {
    String t(DateTime d) {
      String two(int v) => v.toString().padLeft(2, '0');
      final u = d.toUtc();
      return '${u.year}${two(u.month)}${two(u.day)}'
          '${two(u.hour)}${two(u.minute)}${two(u.second)} +0000';
    }

    final now = DateTime.utc(2026, 12, 16, 20);

    Future<List<EpgRow>> parse(String inner) async {
      final start = now.subtract(const Duration(minutes: 10));
      final stop = now.add(const Duration(minutes: 50));
      final xml = '<?xml version="1.0"?><tv>'
          '<channel id="a.ca"><icon src="http://logo/a.png"/></channel>'
          '<programme start="${t(start)}" stop="${t(stop)}" channel="a.ca">'
          '<title>Bulls vs Jazz</title>$inner</programme></tv>';
      final rows = <EpgRow>[];
      await parseXmltv(Stream.value(utf8.encode(xml)),
          XmltvParseSetup(sourceUrl: 'http://g/x.xml', now: now, noTitle: '-'),
          onRows: (r) async => rows.addAll(r));
      return rows;
    }

    test('a programme <icon> is read (not the channel icon)', () async {
      expect((await parse('')).single.image, isNull);
      expect(
          (await parse('<icon src="https://teamarr/p/1.png"/>')).single.image,
          'https://teamarr/p/1.png');
    });

    test('<image>: a backdrop / still before the icon, a poster after it',
        () async {
      expect(
          (await parse('<image type="poster">https://i/poster.jpg</image>'
                  '<icon src="https://i/icon.png"/>'
                  '<image type="backdrop">https://i/back.jpg</image>'))
              .single
              .image,
          'https://i/back.jpg');
      expect(
          (await parse('<image type="poster">https://i/poster.jpg</image>'
                  '<icon src="https://i/icon.png"/>'))
              .single
              .image,
          'https://i/icon.png');
      expect(
          (await parse('<image type="poster">https://i/poster.jpg</image>'))
              .single
              .image,
          'https://i/poster.jpg');
    });

    test('web links only, length-capped', () async {
      expect((await parse('<icon src="file:///etc/x.png"/>')).single.image,
          isNull);
      expect((await parse('<icon src="/rel/x.png"/>')).single.image, isNull);
      expect(
          (await parse('<icon src="https://x/${'a' * 1200}.png"/>'))
              .single
              .image,
          isNull);
    });
  });

  group('the guide database keeps them', () {
    late Database db;
    late EpgDatabase epg;

    setUp(() async {
      db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      await EpgDatabase.createSchema(db);
      epg = EpgDatabase(database: db);
    });

    tearDown(() => db.close());

    const hour = 3600000;
    EpgRow row(String ch, int h, {String? image}) => (
          channelId: ch,
          startMs: h * hour,
          stopMs: (h + 1) * hour,
          title: '$ch $h',
          description: null,
          image: image,
        );

    Future<EpgSyncRun> update(List<EpgRow> rows) async {
      final run = epg.startSync('g');
      await epg.syncBatch(run, rows);
      await epg.finishSync(run);
      return run;
    }

    test('stored once per address, read back per programme', () async {
      await update([
        row('a', 1, image: 'https://p/show.jpg'),
        row('a', 2, image: 'https://p/show.jpg'),
        row('b', 1),
      ]);
      expect(await epg.imageAt('a', hour), 'https://p/show.jpg');
      expect(await epg.imageAt('a', 2 * hour), 'https://p/show.jpg');
      expect(await epg.imageAt('b', hour), isNull);
      final images = await db.rawQuery('SELECT * FROM programme_image');
      expect(images, hasLength(1));
    });

    test('a light update keeps it; a changed picture rewrites the row',
        () async {
      final rows = [row('a', 1, image: 'https://p/1.jpg'), row('b', 1)];
      await update(rows);
      final again = await update(rows);
      expect((again.written, again.unchanged), (0, 2));
      expect(await epg.imageAt('a', hour), 'https://p/1.jpg');
      final changed =
          await update([row('a', 1, image: 'https://p/2.jpg'), row('b', 1)]);
      expect((changed.written, changed.unchanged), (1, 1));
      expect(await epg.imageAt('a', hour), 'https://p/2.jpg');
    });

    test('a row without a picture keeps the value it had before pictures', () {
      expect(EpgDatabase.rowHash(hour, 'x', 'y'),
          EpgDatabase.rowHash(hour, 'x', 'y', null));
      expect(EpgDatabase.rowHash(hour, 'x', 'y', 'https://p/1.jpg'),
          isNot(EpgDatabase.rowHash(hour, 'x', 'y')));
    });

    test('trimmed with the rows', () async {
      await update([row('a', 1, image: 'https://p/old.jpg')]);
      await epg.deleteEndedBefore(5 * hour);
      expect(await db.rawQuery('SELECT * FROM programme_image'), isEmpty);
    });

    test('schema 4 -> 5 adds the column and the table', () async {
      final old = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath,
          options: OpenDatabaseOptions(singleInstance: false));
      addTearDown(old.close);
      await old.execute('CREATE TABLE programme (channel_id TEXT NOT NULL, '
          'start INTEGER NOT NULL, stop INTEGER NOT NULL, title TEXT NOT NULL, '
          'descr TEXT, source_url TEXT NOT NULL, gen INTEGER NOT NULL, '
          'h INTEGER, PRIMARY KEY (channel_id, start)) WITHOUT ROWID');
      await EpgDatabase.upgradeSchema(old, 4);
      final e = EpgDatabase(database: old);
      await e.insertBatch([row('a', 1, image: 'https://p/x.jpg')], 'g', 1);
      expect(await e.imageAt('a', hour), 'https://p/x.jpg');
    });
  });

  group('GuideGames', () {
    test('the games a programme can be showing', () {
      final g = _bullsJazz();
      final start = g.start.subtract(const Duration(minutes: 10));
      expect(GuideGames.during([g], start, start.add(const Duration(hours: 3))),
          [g]);
      // The pre-game show that ends as the game starts.
      expect(
          GuideGames.during(
              [g], g.start.subtract(const Duration(minutes: 30)), g.start),
          isEmpty);
      // The top-of-the-hour block after the tip-off: the game.
      expect(
          GuideGames.during([g], g.start.add(const Duration(hours: 1)),
              g.start.add(const Duration(hours: 2))),
          [g]);
      // The post-game show.
      expect(
          GuideGames.during([g], g.start.add(const Duration(hours: 3)),
              g.start.add(const Duration(hours: 4))),
          isEmpty);
      // A long sports block starting hours before.
      expect(
          GuideGames.during([g], g.start.subtract(const Duration(hours: 3)),
              g.start.add(const Duration(hours: 3))),
          [g]);
    });
  });

  group('ProgrammePictureBuilder', () {
    late StorageService storage;

    setUp(() async {
      GuideGames.instance.debugReset();
      ProgrammePictureBuilder.debugReset();
      TimeFormat.use24h = false;
    });

    Future<void> pump(WidgetTester tester,
        {String? image,
        Map<String, Object> prefs = const {},
        bool playlist = false}) async {
      SharedPreferences.setMockInitialValues(prefs);
      storage = StorageService();
      await storage.init();
      final game = _bullsJazz(state: GameState.live);
      tester.view.physicalSize = const Size(960, 540);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<StorageService>.value(value: storage),
          ChangeNotifierProvider<EpgService>.value(value: _Epg(storage, image)),
          if (playlist)
            ChangeNotifierProvider<PlaylistManager>.value(
                value: PlaylistManager(storage, CatalogDatabase())),
        ],
        child: MaterialApp(
          home: Center(
            child: SizedBox(
              width: 320,
              height: 180,
              child: ProgrammePictureBuilder(
                channel: _channel,
                start: game.start,
                stop: game.start.add(const Duration(hours: 3)),
                title: 'NBA: Bulls at Jazz',
                builder: (context, picture) => switch (picture) {
                  ProgrammePicture(imageUrl: final url?) =>
                    ProgrammeImageFill(url: url, fallback: const Text('logo')),
                  ProgrammePicture(game: final g?) => GamePoster(game: g),
                  _ => const Text('logo'),
                },
              ),
            ),
          ),
        ),
      ));
      await tester.pump();
    }

    testWidgets('a matched game: the drawn poster with both teams',
        (tester) async {
      await pump(tester);
      final game = _bullsJazz(state: GameState.live);
      GuideGames.instance.debugSet(_channel.id, game.start, game);
      await tester.pump();
      expect(find.byType(GamePoster), findsOneWidget);
      expect(find.text('CHI'), findsWidgets);
      expect(find.text('UTA'), findsWidgets);
      expect(find.text('Chicago Bulls at Utah Jazz'), findsOneWidget);
      expect(find.textContaining('97'), findsOneWidget);
    });

    testWidgets('Hide scores: no score', (tester) async {
      await pump(tester, prefs: {AppConstants.keySportsHideScores: true});
      final game = _bullsJazz(state: GameState.live);
      GuideGames.instance.debugSet(_channel.id, game.start, game);
      await tester.pump();
      expect(find.byType(GamePoster), findsOneWidget);
      expect(find.textContaining('97'), findsNothing);
      expect(find.textContaining('101'), findsNothing);
    });

    testWidgets('no game: the place keeps its own look (TMDB / logo)',
        (tester) async {
      await pump(tester);
      expect(find.byType(GamePoster), findsNothing);
      expect(find.text('logo'), findsOneWidget);
    });

    testWidgets('Sports Trak off: no poster', (tester) async {
      await pump(tester, prefs: {AppConstants.keySportsOff: true});
      final game = _bullsJazz(state: GameState.live);
      GuideGames.instance.debugSet(_channel.id, game.start, game);
      await tester.pump();
      expect(find.byType(GamePoster), findsNothing);
    });

    testWidgets("the guide's picture wins; one that fails gives way",
        (tester) async {
      await pump(tester, image: 'https://teamarr/p/1.png');
      final game = _bullsJazz(state: GameState.live);
      GuideGames.instance.debugSet(_channel.id, game.start, game);
      await tester.pump();
      expect(find.byType(ProgrammeImageFill), findsOneWidget);
      expect(find.byType(GamePoster), findsNothing);
      ProgrammePictureBuilder.failed('https://teamarr/p/1.png');
      await tester.pump();
      await tester.pump();
      expect(find.byType(ProgrammeImageFill), findsNothing);
      expect(find.byType(GamePoster), findsOneWidget);
    });

    testWidgets('TMDB waits for the game lookup, and shows after a miss',
        (tester) async {
      final answer = Completer<SportsGame?>();
      final before = GuideGames.debugFind;
      GuideGames.debugFind = (_, __, ___) => answer.future;
      addTearDown(() => GuideGames.debugFind = before);
      await pump(tester, playlist: true);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      // Looking: neither the poster nor TMDB's picture.
      expect(find.byType(ProgrammeArtBuilder), findsNothing);
      expect(find.text('logo'), findsOneWidget);
      answer.complete(null);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(find.byType(ProgrammeArtBuilder), findsOneWidget);
      expect(find.byType(GamePoster), findsNothing);
    });

    testWidgets('a lookup that finds the game: the poster, never TMDB',
        (tester) async {
      final before = GuideGames.debugFind;
      GuideGames.debugFind = (_, __, ___) async => _bullsJazz();
      addTearDown(() => GuideGames.debugFind = before);
      await pump(tester, playlist: true);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(find.byType(GamePoster), findsOneWidget);
      expect(find.byType(ProgrammeArtBuilder), findsNothing);
    });
  });
}
