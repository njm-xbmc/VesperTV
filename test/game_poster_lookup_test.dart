import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/sports.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/guide_games.dart';
import 'package:nox_iptv/services/sports_channel_matcher.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Owner on box build 1341: never a game poster. NBA team channels ("US: NBA
/// ATLANTA HAWKS FHD", guide "NBA Basketball") and event slots ("NHL 02: New
/// York Islanders vs. Colorado Avalanche (Avalanche Broadcast) @ 16 Dec
/// 08:30 PM ET") showed TMDB's "NBA Basketball" picture. The real matcher
/// over a guide like his.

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
    url: 'http://x/live/u/p/$id.ts');

SportsTeam _team(String id, String name, String short, String abbr) =>
    SportsTeam(id: id, name: name, shortName: short, abbreviation: abbr);

EpgProgram _prog(String ch, DateTime start, DateTime stop, String title) =>
    EpgProgram(channelId: ch, title: title, start: start, stop: stop);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StorageService storage;
  late SportsChannelPicks picks;
  final printer = debugPrint;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
    picks = SportsChannelPicks.load(storage);
    SportsChannelMatcher.debugResetLog();
    debugPrint = (String? m, {int? wrapWidth}) {};
  });
  tearDown(() => debugPrint = printer);

  // Years ahead (a "pre" game long past its start leaves the guide scan).
  // 2046-12-16 20:30 ET = 2046-12-17 01:30 UTC.
  final tip = DateTime.utc(2046, 12, 17, 1, 30);
  SportsGame game(String league, String id, SportsTeam away, SportsTeam home,
          {GameState state = GameState.pre}) =>
      SportsGame(
          id: id,
          league: sportsLeagueById(league)!,
          start: tip,
          state: state,
          statusText: '',
          home: home,
          away: away);

  final hawksHeat = game(
      'nba',
      'h',
      _team('1', 'Atlanta Hawks', 'Hawks', 'ATL'),
      _team('14', 'Miami Heat', 'Heat', 'MIA'));
  final islesAvs = game(
      'nhl',
      'n',
      _team('12', 'New York Islanders', 'Islanders', 'NYI'),
      _team('17', 'Colorado Avalanche', 'Avalanche', 'COL'));

  // Ten channels whose guide names the game: Sports Trak's cards keep 8.
  final networks = [
    for (var i = 0; i < 10; i++) _ch('net$i', 'US: SPORTS NET $i HD'),
  ];
  final networkGuide = [
    for (final c in networks)
      _prog(
          c.rawId,
          tip.subtract(const Duration(minutes: 30)),
          tip.add(const Duration(hours: 3)),
          'NBA: Atlanta Hawks at Miami Heat'),
  ];

  Future<GuideGameAnswer> lookup(
      Channel channel,
      DateTime start,
      DateTime stop,
      List<SportsGame> games,
      List<Channel> channels,
      List<EpgProgram> guide) async {
    final matcher = SportsChannelMatcher(_Guide(storage, guide));
    await matcher.prepare(channels);
    return GuideGames.onChannel(channel, start, stop, games, matcher, picks,
        channels: channels);
  }

  test('a team channel whose guide says "NBA Basketball"', () async {
    final hawks = _ch('atl', 'US: NBA ATLANTA HAWKS FHD');
    final start = tip.subtract(const Duration(minutes: 30));
    final stop = tip.add(const Duration(hours: 3));
    final channels = [...networks, hawks];
    final guide = [
      ...networkGuide,
      _prog('atl', start, stop, 'NBA Basketball'),
    ];
    final answer =
        await lookup(hawks, start, stop, [hawksHeat], channels, guide);
    expect(answer.game?.id, 'h', reason: answer.why);
  });

  test('an event slot named for the game', () async {
    final slot = _ch('nhl02',
        'NHL 02: New York Islanders vs. Colorado Avalanche (Avalanche Broadcast) @ 16 Dec 08:30 PM ET');
    final start = tip;
    final stop = tip.add(const Duration(hours: 3));
    final answer =
        await lookup(slot, start, stop, [islesAvs], [slot], const []);
    expect(answer.game?.id, 'n', reason: answer.why);
  });

  test('a sports channel whose guide names both teams, live now', () async {
    final tsn = _ch('tsn', 'CA: TSN 1 HD');
    final live = game(
        'nhl',
        'l',
        _team('12', 'New York Islanders', 'Islanders', 'NYI'),
        _team('17', 'Colorado Avalanche', 'Avalanche', 'COL'),
        state: GameState.live);
    // The guide's block starts at the top of the hour after the puck drop.
    final start = tip.add(const Duration(minutes: 30));
    final stop = tip.add(const Duration(hours: 3));
    final answer = await lookup(tsn, start, stop, [
      live
    ], [
      tsn
    ], [
      _prog('tsn', tip.subtract(const Duration(minutes: 30)), stop,
          'NHL Hockey: Islanders at Avalanche'),
    ]);
    expect(answer.game?.id, 'l', reason: answer.why);
  });

  test('a channel showing something else: no game, and why', () async {
    final news = _ch('news', 'US: CNN HD');
    final start = tip;
    final stop = tip.add(const Duration(hours: 1));
    final answer = await lookup(
        news,
        start,
        stop,
        [hawksHeat],
        [...networks, news],
        [...networkGuide, _prog('news', start, stop, 'News')]);
    expect(answer.game, isNull);
    expect(answer.why, contains('not matched to this channel'));
  });
}
