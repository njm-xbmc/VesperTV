// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/sports.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/sports_channel_matcher.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SpringFell (UK, Windows, 2026-12-11): "Glasgow Warriors versus Pau, for
/// instance. Tonight at 9pm. It is on Premier Sports and probably a French
/// channel, but none are shown." ESPN lists it in the Champions Cup (271937)
/// at 20:00Z, away team "Pau" (SEC): three letters, so it had no name phrase
/// at all; French guides write "Section Paloise", UK guides title the strand
/// and name the teams in the description. The other game at the same time is
/// Stade Francais Paris v Northampton Saints.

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

final _glasgow = _game(
    'rugby.champions-cup',
    '600001',
    '2026-12-11T20:00Z',
    _team('g', 'Glasgow Warriors', 'Glasgow Warriors', 'GLA'),
    _team('p', 'Pau', 'Pau', 'SEC'));
final _stade = _game(
    'rugby.champions-cup',
    '600002',
    '2026-12-11T20:00Z',
    _team('s', 'Stade Francais Paris', 'Stade Francais Paris', 'STA'),
    _team('n', 'Northampton Saints', 'Northampton Saints', 'NOR'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StorageService storage;
  late SportsChannelPicks picks;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
    picks = SportsChannelPicks.load(storage);
    SportsChannelMatcher.debugResetLog();
  });

  Future<Map<String, List<ChannelMatch>>> match(List<SportsGame> games,
      List<Channel> channels, List<EpgProgram> guide) async {
    final matcher = SportsChannelMatcher(_Guide(storage, guide));
    await matcher.prepare(channels);
    return matcher.matchDay(games, picks, limit: 30);
  }

  Set<String> ids(Map<String, List<ChannelMatch>> out, SportsGame g) =>
      {for (final m in out[SportsChannelPicks.eventKey(g)]!) m.channel.rawId};

  test('a UK strand title with the teams in the description, "Section Paloise"',
      () async {
    final out = await match([
      _glasgow,
      _stade
    ], [
      _ch('ps1', 'UK: Premier Sports 1 HD'),
    ], [
      _prog(
          'ps1',
          '2026-12-11T19:30Z',
          '2026-12-11T22:00Z',
          'Live Investec Champions Cup Rugby',
          'Glasgow Warriors v Section Paloise (Kick-off 8pm).'),
    ]);
    expect(ids(out, _glasgow), {'ps1'});
    expect(ids(out, _stade), isEmpty);
  });

  test('a "Rugby" strand title keeps its description (guide cue)', () async {
    final out = await match([
      _glasgow
    ], [
      _ch('ps2', 'UK: Premier Sports 2 HD'),
    ], [
      _prog('ps2', '2026-12-11T19:30Z', '2026-12-11T22:00Z', 'Investec Rugby',
          'Glasgow Warriors v Section Paloise.'),
    ]);
    expect(ids(out, _glasgow), {'ps2'});
  });

  test('a French guide title "Glasgow / Pau"', () async {
    final out = await match([
      _glasgow,
      _stade
    ], [
      _ch('c360', 'Canal+ Sport 360 FHD'),
    ], [
      _prog('c360', '2026-12-11T20:00Z', '2026-12-11T22:00Z',
          'Rugby - Champions Cup : Glasgow / Pau'),
    ]);
    expect(ids(out, _glasgow), {'c360'});
    expect(ids(out, _stade), isEmpty);
  });

  test('event channels: "Pau", "Section Paloise" and the other game', () async {
    final out = await match([
      _glasgow,
      _stade
    ], [
      _ch('e1', 'UK | Rugby 03 | Glasgow Warriors v Pau'),
      _ch('e2', 'Rugby 05: Glasgow v Section Paloise'),
      _ch('e3', 'Rugby 07: Stade Francais v Northampton'),
      _ch('e4', 'Rugby 08: Stade Francais Paris v Saints'),
    ], const []);
    expect(ids(out, _glasgow), {'e1', 'e2'});
    expect(ids(out, _stade), {'e3', 'e4'});
  });

  test('"pau" is a whole word: never Paul, pause or Paulista', () async {
    final out = await match([
      _glasgow
    ], [
      _ch('x1', 'UK | Rugby 01 | Glasgow Warriors v Paul'),
      _ch('x2', 'UK | Rugby 02 | Glasgow Warriors v Pause'),
      _ch('x3', 'UK | Rugby 03 | Glasgow Warriors v Paulista'),
      _ch('x4', 'UK | Rugby 04 | Glasgow Warriors v Section Rugby'),
    ], [
      _prog('x1', '2026-12-11T20:00Z', '2026-12-11T22:00Z',
          'Live Champions Cup Rugby', 'Glasgow Warriors v Paul Gascoigne.'),
    ]);
    expect(ids(out, _glasgow), isEmpty);
  });

  test('WNBA Sky is not a name: Sky Sports channels are no Chicago game',
      () async {
    final sky = _game(
        'wnba',
        '700001',
        '2026-12-11T20:00Z',
        _team('c', 'Chicago Sky', 'Sky', 'CHI'),
        _team('i', 'Indiana Fever', 'Fever', 'IND'));
    final out = await match([
      sky
    ], [
      _ch('sk1', 'UK: Sky Sports Main Event'),
      _ch('sk2', 'UK: Sky Sports Fever Pitch'),
      _ch('ev', 'UK | Basketball 01 | Chicago Sky v Indiana Fever'),
    ], [
      _prog('sk1', '2026-12-11T19:30Z', '2026-12-11T22:00Z', 'Fever Pitch',
          'Sky Sports presents Fever Pitch.'),
    ]);
    expect(ids(out, sky), {'ev'});
  });

  test('both teams are required: Glasgow alone, or Pau alone, is no match',
      () async {
    final out = await match([
      _glasgow
    ], [
      _ch('a1', 'UK | Rugby 01 | Glasgow v Edinburgh'),
      _ch('a2', 'FR | Rugby 02 | Pau v Toulouse'),
    ], const []);
    expect(ids(out, _glasgow), isEmpty);
  });

  test('another game of the league in a description is not this game',
      () async {
    final out = await match([
      _glasgow,
      _stade
    ], [
      _ch('ps1', 'UK: Premier Sports 1 HD'),
    ], [
      _prog(
          'ps1',
          '2026-12-11T19:30Z',
          '2026-12-11T22:00Z',
          'Live Investec Champions Cup Rugby',
          'Stade Francais v Northampton Saints, then Glasgow and Pau.'),
    ]);
    expect(ids(out, _glasgow), isEmpty);
  });

  test('Top 14 and URC: the clubs by their French / short names', () async {
    final toulouse = _game(
        'rugby.top14',
        '610001',
        '2026-12-11T20:00Z',
        _team('t', 'Stade Toulousain', 'Stade Toulousain', 'STA'),
        _team('r', 'La Rochelle', 'La Rochelle', 'STA'));
    final urc = _game(
        'rugby.urc',
        '620001',
        '2026-12-11T20:00Z',
        _team('b', 'Benetton Treviso', 'Benetton Treviso', 'BEN'),
        _team('z', 'Zebre', 'Zebre', 'ZEB'));
    final out = await match([
      toulouse,
      urc
    ], [
      _ch('f1', 'Rugby 01: Toulouse v Stade Rochelais'),
      _ch('f2', 'Rugby 02: Benetton v Zebre Parma'),
    ], const []);
    expect(ids(out, toulouse), {'f1'});
    expect(ids(out, urc), {'f2'});
  });
}
