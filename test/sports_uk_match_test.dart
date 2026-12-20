// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/sports.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/sports_channel_matcher.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// LOG-HEATF2 (SpringFell, UK, Windows, 1.0.75): "Vesper often says that a
/// match is not on any of my channels, when it is actually on about 20 of
/// them". UK guides name the strand in the title and the teams in the
/// description, write clubs their own way ("Man Utd", "Villa",
/// "Nott'm Forest"), and UK event channels say "PL" for the Premier League.
/// The games are ESPN's own for 2026-12-13 (fetched 2026-12-11).

/// The guide scan as the database does it: [filterSportsTitles] over every
/// row (descriptions kept for cue titles only, like the slice reader).
class _Guide extends EpgService {
  _Guide(super.storage, this.programmes);
  final List<EpgProgram> programmes;

  @override
  Future<List<EpgProgram>> findProgrammesByTitle(
      DateTime from, DateTime to, List<String> terms) async {
    bool cue(String title) =>
        EpgDatabase.sportsCues.any((c) => title.toLowerCase().contains(c));
    final rows = [
      for (final p in programmes)
        (
          channelId: p.channelId,
          startMs: p.start.millisecondsSinceEpoch,
          stopMs: p.stop.millisecondsSinceEpoch,
          title: p.title,
          description: cue(p.title) ? p.description : null,
          image: null,
        )
    ];
    final kept = filterSportsTitles(
        (rows, terms, from.millisecondsSinceEpoch, to.millisecondsSinceEpoch));
    return [
      for (final r in kept)
        EpgProgram(
            channelId: r.channelId,
            title: r.title,
            description: r.description,
            start: DateTime.fromMillisecondsSinceEpoch(r.startMs),
            stop: DateTime.fromMillisecondsSinceEpoch(r.stopMs))
    ];
  }

  @override
  Future<double?> guideCoverageAt(DateTime at) async => null;
}

Channel _ch(String id, String name) => Channel(
    id: 'p::$id',
    rawId: id,
    playlistId: 'p',
    name: name,
    group: 'Sports',
    url: 'http://x/$id.ts');

SportsTeam _team(String id, String name, String short, String abbr) =>
    SportsTeam(id: id, name: name, shortName: short, abbreviation: abbr);

SportsGame _game(String league, String id, String start, SportsTeam home,
        SportsTeam away, [List<String> tv = const []]) =>
    SportsGame(
        id: id,
        league: sportsLeagueById(league)!,
        start: DateTime.parse(start),
        state: GameState.pre,
        statusText: '',
        home: home,
        away: away,
        broadcasts: tv);

EpgProgram _prog(String ch, String start, String stop, String title,
        [String? descr]) =>
    EpgProgram(
        channelId: ch,
        title: title,
        start: DateTime.parse(start),
        stop: DateTime.parse(stop),
        description: descr);

// The fixtures of 2026-12-13, years ahead: a game still "pre" 30 min after its
// kickoff leaves the guide scan, so on the real date these failed from 14:30Z.
final _arsenal = _game(
    'eng.1',
    'a',
    '2046-12-13T14:00Z',
    _team('1', 'Arsenal', 'Arsenal', 'ARS'),
    _team('2', 'AFC Bournemouth', 'Bournemouth', 'BOU'),
    ['Peacock']);
final _brighton = _game(
    'eng.1',
    'b',
    '2046-12-13T14:00Z',
    _team('3', 'Brighton & Hove Albion', 'Brighton', 'BHA'),
    _team('4', 'Everton', 'Everton', 'EVE'),
    ['USA Net']);
final _sunderland = _game(
    'eng.1',
    'c',
    '2046-12-13T14:00Z',
    _team('5', 'Sunderland', 'Sunderland', 'SUN'),
    _team('6', 'Nottingham Forest', 'Nottm Forest', 'NFO'),
    ['Peacock']);
final _coventry = _game(
    'eng.1',
    'd',
    '2046-12-13T16:30Z',
    _team('7', 'Coventry City', 'Coventry', 'COV'),
    _team('8', 'Aston Villa', 'Aston Villa', 'AVL'),
    ['USA Net', 'Universo']);
final _palace = _game(
    'eng.1',
    'e',
    '2046-12-13T19:00Z',
    _team('9', 'Crystal Palace', 'C Palace', 'CRY'),
    _team('10', 'Manchester United', 'Man Utd', 'MAN'),
    ['USA Net']);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StorageService storage;
  late SportsChannelPicks picks;
  final logs = <String>[];
  final printer = debugPrint;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
    picks = SportsChannelPicks.load(storage);
    SportsChannelMatcher.debugResetLog();
    logs.clear();
    debugPrint = (String? m, {int? wrapWidth}) {
      if (m != null) logs.add(m);
    };
  });
  tearDown(() => debugPrint = printer);

  Future<Map<String, List<ChannelMatch>>> match(List<SportsGame> games,
      List<Channel> channels, List<EpgProgram> guide) async {
    final matcher = SportsChannelMatcher(_Guide(storage, guide));
    await matcher.prepare(channels);
    return matcher.matchDay(games, picks, limit: 30);
  }

  Set<String> ids(Map<String, List<ChannelMatch>> out, SportsGame g) =>
      {for (final m in out[SportsChannelPicks.eventKey(g)]!) m.channel.rawId};

  ChannelMatch? found(
          Map<String, List<ChannelMatch>> out, SportsGame g, String id) =>
      out[SportsChannelPicks.eventKey(g)]!
          .where((m) => m.channel.rawId == id)
          .firstOrNull;

  group('the guide', () {
    test('a strand title with the teams in its description', () async {
      final out = await match([
        _arsenal,
        _palace
      ], [
        _ch('skyf', 'UK: Sky Sports Football HD'),
        _ch('skyme', 'UK: Sky Sports Main Event FHD'),
      ], [
        _prog('skyf', '2046-12-13T13:30Z', '2046-12-13T16:00Z',
            'Live Premier League', 'Arsenal v Bournemouth (Kick-off 2pm).'),
        _prog(
            'skyme',
            '2046-12-13T18:00Z',
            '2046-12-13T21:15Z',
            'Live Premier League Football',
            'Crystal Palace v Manchester United (Kick-off 7.00pm).'),
      ]);
      expect(ids(out, _arsenal), {'skyf'});
      expect(ids(out, _palace), {'skyme'});
      final m = found(out, _palace, 'skyme')!;
      expect(m.reason, MatchReason.guide);
      expect(m.gameEvidence, isTrue);
    });

    test('a description naming two games, or the build-up, is no proof',
        () async {
      final out = await match([
        _arsenal,
        _brighton
      ], [
        _ch('skyf', 'UK: Sky Sports Football HD'),
        _ch('news', 'UK: Sky Sports News HD'),
      ], [
        _prog(
            'skyf',
            '2046-12-13T13:30Z',
            '2046-12-13T16:00Z',
            'Live Premier League',
            'Arsenal v Bournemouth and Brighton v Everton, all the goals.'),
        // A description on a title that isn't a sports cue is never read.
        _prog('news', '2046-12-13T13:30Z', '2046-12-13T16:00Z',
            'Sky Sports News', 'Arsenal v Bournemouth reaction.'),
      ]);
      expect(ids(out, _arsenal), isEmpty);
      expect(ids(out, _brighton), isEmpty);
    });

    test('"&", an apostrophe and the short name in titles', () async {
      final out = await match([
        _brighton,
        _sunderland,
        _coventry,
        _palace
      ], [
        _ch('tnt1', 'UK: TNT Sports 1 HD'),
        _ch('tnt2', 'UK: TNT Sports 2 HD'),
        _ch('skypl', 'UK: Sky Sports Premier League HD'),
        _ch('skypl2', 'UK: Sky Sports Premier League FHD'),
      ], [
        _prog('tnt1', '2046-12-13T13:30Z', '2046-12-13T16:00Z',
            'Premier League: Brighton & Hove Albion v Everton'),
        _prog('tnt2', '2046-12-13T13:30Z', '2046-12-13T16:00Z',
            "Premier League: Sunderland v Nott'm Forest"),
        _prog('skypl', '2046-12-13T16:00Z', '2046-12-13T18:45Z',
            'Super Sunday: Live Coventry v Villa'),
        _prog('skypl2', '2046-12-13T18:30Z', '2046-12-13T21:00Z',
            'Live: Crystal Palace v Man Utd'),
      ]);
      expect(ids(out, _brighton), {'tnt1'});
      expect(ids(out, _sunderland), {'tnt2'});
      expect(ids(out, _coventry), {'skypl'});
      expect(ids(out, _palace), {'skypl2'});
    });
  });

  group('channel names', () {
    test('event channels named the UK way', () async {
      final out = await match([
        _arsenal,
        _brighton,
        _sunderland,
        _coventry,
        _palace
      ], [
        _ch('ev1', 'EPL 01: Arsenal v Bournemouth 13/12 14:00'),
        _ch('ev2', 'UK | PL 02 | Brighton v Everton | 3PM'),
        _ch('ev5', "EPL 07: Nott'm Forest vs Sunderland"),
        _ch('ev6', 'EPL 08: Coventry v Villa'),
        _ch('ev7', 'UK: Premier League 04 - Crystal Palace v Manchester Utd'),
        _ch('ev4', 'EPL 06: Man United vs Crystal Palace'),
      ], const []);
      expect(ids(out, _arsenal), {'ev1'});
      expect(ids(out, _sunderland), {'ev5'});
      expect(ids(out, _coventry), {'ev6'});
      expect(ids(out, _palace), {'ev7', 'ev4'});
      expect(found(out, _palace, 'ev4')!.reason, MatchReason.name);
      // "PL" beside "UK" is the Premier League, not Poland (was 70).
      expect(found(out, _brighton, 'ev2')!.score, greaterThanOrEqualTo(100));
    });

    test('nicknames stay whole words: Villarreal, Manuel', () async {
      final villarreal = _game(
          'esp.1',
          'v',
          '2046-12-13T20:00Z',
          _team('20', 'Villarreal', 'Villarreal', 'VIL'),
          _team('21', 'Getafe', 'Getafe', 'GET'));
      final out = await match([
        _coventry,
        _palace,
        villarreal
      ], [
        _ch('a', 'LaLiga 01: Villarreal v Coventry'),
        _ch('b', 'Football 09: Manuel v Crystal Palace'),
        _ch('c', 'LaLiga 02: Villa v Getafe'),
        _ch('d', 'LaLiga 03: Villarreal v Getafe'),
      ], const []);
      expect(ids(out, _coventry), isEmpty);
      expect(ids(out, _palace), isEmpty);
      expect(ids(out, villarreal), {'d'});
    });

    test('Polish channels stay Polish', () async {
      final legia = _game(
          'pol.1',
          'l',
          '2046-12-13T17:00Z',
          _team('30', 'Legia Warszawa', 'Legia', 'LEG'),
          _team('31', 'Lech Poznan', 'Lech', 'LPO'));
      final out = await match([
        legia,
        _arsenal
      ], [
        _ch('pl1', 'PL: Legia v Lech'),
        _ch('pl2', 'PL: Arsenal v Bournemouth'),
        _ch('uk3', 'PL 03: Arsenal v Bournemouth'),
      ], const []);
      // Ekstraklasa ranks its own country first.
      expect(found(out, legia, 'pl1')!.score, 120);
      // On an English game "PL:" is still a Polish channel ...
      expect(found(out, _arsenal, 'pl2')!.score, 70);
      // ... and "PL 03" the Premier League's.
      expect(found(out, _arsenal, 'uk3')!.score, 100);
    });
  });

  group('the guide scan', () {
    List<EpgRow> scan(List<EpgRow> rows, List<String> terms) =>
        filterSportsTitles((rows, terms, 0, 1 << 50));
    EpgRow row(String title, [String? descr]) => (
          channelId: 'c',
          startMs: 1000,
          stopMs: 2000,
          title: title,
          image: null, description: descr
        );

    test('folded terms are whole words, codes are literal', () {
      final rows = [
        row('Premier League: Brighton & Hove Albion v Everton'),
        row('Atlético Madrid v Sevilla'),
        row('Manuel Neuer: the film'),
        row('ARS v BOU'),
        row('Live Premier League', 'Arsenal v Bournemouth'),
      ];
      String titles(List<String> terms) =>
          scan(rows, terms).map((r) => r.title).join(' | ');
      expect(titles(['brighton hove albion']), rows[0].title);
      expect(titles(['atletico']), rows[1].title);
      expect(titles(['man u']), isEmpty);
      expect(titles(['ARS v BOU']), rows[3].title);
      expect(titles(['arsenal']), rows[4].title);
    });

    test('the slice keeps descriptions of cue titles only', () async {
      sqfliteFfiInit();
      final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      addTearDown(db.close);
      await db.execute('CREATE TABLE programme (channel_id TEXT, '
          'start INTEGER, stop INTEGER, title TEXT, descr TEXT, '
          'source_url TEXT, gen INTEGER, h INTEGER, '
          'PRIMARY KEY(channel_id,start)) WITHOUT ROWID');
      await db.execute('CREATE INDEX idx_programme_stop ON programme(stop)');
      final from = DateTime.utc(2026, 12, 13, 12).millisecondsSinceEpoch;
      final epg = EpgDatabase(database: db);
      await epg.insertBatch([
        (
          channelId: 'skyf',
          startMs: from,
          stopMs: from + 3600000,
          title: 'LIVE PREMIER LEAGUE',
          image: null, description: 'Arsenal v Bournemouth'
        ),
        (
          channelId: 'news',
          startMs: from,
          stopMs: from + 3600000,
          title: 'Sky Sports News',
          image: null, description: 'Arsenal v Bournemouth reaction'
        ),
      ], 'test', 1);
      final rows = await epg
          .programmesStartingWithTitle(from, from + 3600000, ['arsenal']);
      expect(rows.map((r) => r.channelId), ['skyf']);
      expect(rows.single.description, 'Arsenal v Bournemouth');
    });
  });

  group('Send log', () {
    test('one summary per day and league set, not per poll', () async {
      final matcher = SportsChannelMatcher(_Guide(storage, const []));
      await matcher.prepare([_ch('ev1', 'EPL 01: Arsenal v Bournemouth')]);
      await matcher.matchDay([_arsenal, _palace], picks);
      await matcher.matchDay([_arsenal, _palace], picks);
      final lines = logs.where((l) => l.startsWith('SportsMatch:')).toList();
      expect(lines.where((l) => !l.contains(': none for ')), hasLength(1));
      expect(
          lines.first, contains('2046-12-13 eng.1 2 games, 1 with channels'));
      expect(lines.first, contains('notFound 1'));
      final none = lines.where((l) => l.contains(': none for ')).toList();
      expect(none, hasLength(1));
      expect(none.single,
          contains('none for Crystal Palace v Manchester United 19:00Z eng.1'));
      expect(none.single, contains('broadcasts USA Net'));
    });

    test('at most 10 "none for" lines a run', () async {
      final games = [
        for (var i = 0; i < 12; i++)
          _game(
              'eng.1',
              'g$i',
              '2046-12-13T15:00Z',
              _team('h$i', 'Home Club $i', 'Home $i', 'H$i'),
              _team('a$i', 'Away Club $i', 'Away $i', 'A$i')),
      ];
      final matcher = SportsChannelMatcher(_Guide(storage, const []));
      await matcher.prepare([_ch('x', 'UK: Sky Sports Main Event')]);
      await matcher.matchDay(games, picks);
      expect(logs.where((l) => l.contains('SportsMatch: none for ')),
          hasLength(10));
    });
  });
}
