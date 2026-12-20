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

/// Brazilian games: Portuguese titles, team names with accents, and clubs
/// that share a name.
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

  SportsGame game(String league, String id, String home, String homeShort,
          String away, String awayShort) =>
      _game(league, id, '2046-12-13T19:00Z', _team('h$id', home, homeShort, ''),
          _team('a$id', away, awayShort, ''));
  EpgProgram on(String ch, String title) =>
      _prog(ch, '2046-12-13T19:00Z', '2046-12-13T21:00Z', title);

  test('clubs sharing a name keep their own guide listings', () async {
    final mg =
        game('bra.1', 'mg', 'Atlético-MG', 'Atlético-MG', 'Bahia', 'Bahia');
    final go = game('bra.2', 'go', 'Atlético Goianiense', 'Atlético-GO',
        'Vila Nova', 'Vila Nova');
    final pr = game(
        'bra.1', 'pr', 'Athletico-PR', 'Athletico-PR', 'Vitória', 'Vitória');
    final out = await match([
      mg,
      go,
      pr
    ], [
      _ch('one', 'BR: Canal Um'),
      _ch('two', 'BR: Canal Dois'),
      _ch('three', 'BR: Canal Tres'),
    ], [
      on('one', 'Atlético Mineiro x Bahia - Brasileirão'),
      on('two', 'Série B: Atlético-GO x Vila Nova'),
      on('three', 'Athletico Paranaense x Vitória'),
    ]);
    expect(ids(out, mg), {'one'});
    expect(ids(out, go), {'two'});
    expect(ids(out, pr), {'three'});
  });

  test('the competition in Portuguese, without the teams', () async {
    final copa = game('bra.copa_do_brazil', 'c', 'Remo', 'Remo', 'CRB', 'CRB');
    final b = game('bra.2', 'b', 'Sport', 'Sport', 'Ceará', 'Ceará');
    final baiano = game('bra.camp.baiano', 'x', 'Jacuipense', 'Jacuipense',
        'Juazeirense', 'Juazeirense');
    final out = await match([
      copa,
      b,
      baiano
    ], [
      _ch('one', 'BR: Canal Um'),
      _ch('two', 'BR: Canal Dois'),
      _ch('three', 'BR: Canal Tres'),
      _ch('it', 'IT: Canale Sport'),
    ], [
      on('one', 'Copa do Brasil'),
      on('two', 'Campeonato Brasileiro Série B / Brasileirão Série B'),
      on('three', 'Baianão ao vivo'),
      // Italy's: never a Brazilian game.
      on('it', 'Serie B: Palermo - Bari'),
    ]);
    expect(ids(out, copa), {'one'});
    expect(ids(out, b), {'two'});
    expect(ids(out, baiano), {'three'});
  });

  test('clubs named with three letters or a common word', () async {
    final crb = game('bra.2', 'crb', 'Goiás', 'Goiás', 'CRB', 'CRB');
    final abc =
        game('bra.copa_do_nordeste', 'abc', 'ABC', 'ABC', 'Sport', 'Sport');
    final capital = game(
        'bra.copa_do_brazil', 'cap', 'Capital', 'Capital', 'Sport', 'Sport');
    final ssa = game('bra.camp.baiano', 'ssa', 'Bahia', 'Bahia', 'SSA', 'SSA');
    final out = await match([
      crb,
      abc,
      capital,
      ssa
    ], [
      _ch('one', 'BR: Canal Um'),
      _ch('two', 'BR: Canal Dois'),
      _ch('three', 'BR: Canal Tres'),
      _ch('four', 'BR: Canal Quatro'),
      _ch('news', 'US: Canal News'),
      _ch('abcsport', 'AU: ABC SPORT HD'),
      _ch('capsport', 'UK: Capital Sport'),
    ], [
      on('one', 'Goiás x CRB'),
      on('two', 'ABC X Sport'),
      on('three', 'Capital x Sport'),
      on('four', 'Bahia x SSA'),
      on('news', 'ABC News: Sport'),
    ]);
    expect(ids(out, crb), {'one'});
    expect(ids(out, abc), {'two'});
    expect(ids(out, capital), {'three'});
    expect(ids(out, ssa), {'four'});
  });

  test('women, youth and games of other clubs are not this game', () async {
    final copa = game('bra.copa_do_brazil', 'c', 'Remo', 'Remo', 'CRB', 'CRB');
    final out = await match([
      copa
    ], [
      for (var i = 0; i < 6; i++) _ch('c$i', 'BR: Canal Q$i'),
    ], [
      on('c0', 'Copa do Brasil Sub-20'),
      on('c1', 'Copa do Brasil Sub 17: Palmeiras'),
      on('c2', 'Copa do Brasil Feminina'),
      on('c3', 'Copa do Brasil: Vasco x Flamengo'),
      on('c4', 'Copa do Brasil - Remo x CRB'),
      on('c5', 'Futebol: Copa do Brasil'),
    ]);
    expect(ids(out, copa), {'c4', 'c5'});
  });
}
