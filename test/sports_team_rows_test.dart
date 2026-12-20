import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nox_iptv/l10n/l10n.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/sports.dart';
import 'package:nox_iptv/screens/sports_screen.dart';
import 'package:nox_iptv/widgets/team_match_card.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/game_reminders.dart';
import 'package:nox_iptv/services/goals_alerts.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/sports_service.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/route_observer.dart';

class _Storage extends StorageService {
  @override
  Future<void> writeCacheFile(String name, String content) async {}
}

class _Epg extends EpgService {
  _Epg(super.storage);
  @override
  Future<double?> guideCoverageAt(DateTime at) async => null;
  @override
  Future<List<EpgProgram>> findProgrammesByTitle(
          DateTime from, DateTime to, List<String> terms) async =>
      [];
}

class _Feed extends SportsService {
  _Feed(this.games, {this.schedule})
      : super.forTesting(MockClient((_) async => http.Response('{}', 200)));
  final List<SportsGame> games;
  final SportsTeamSchedule? schedule;
  int seasons = 0;
  @override
  Future<SportsTeamSchedule?> teamSeason(SportsLeague league, String teamId,
      {bool forRow = false}) async {
    seasons++;
    return schedule;
  }

  @override
  Future<Map<String, SportsTeam>> teamLooks(SportsLeague league) async => {
        // Schedule events leave the opponents' colours out; the
        // competition's team list has them.
        for (final t in [
          _t('83', 'Barcelona'),
          _t('11', 'Bayern'),
          _t('9', 'Celta'),
        ])
          t.id: SportsTeam(
              id: t.id,
              name: t.name,
              shortName: t.name,
              abbreviation: t.abbreviation,
              color: '0044aa',
              logoUrl: 'https://example.invalid/${t.id}.png'),
      };

  @override
  bool hasReliableSchedule(SportsLeague league, DateTime day) => true;
  @override
  Future<List<SportsGame>> gamesForDay(
      List<SportsLeague> leagues, DateTime day) async {
    final ids = {for (final l in leagues) l.id};
    return day.day == DateTime.now().day
        ? games.where((g) => ids.contains(g.league.id)).toList()
        : [];
  }

  @override
  Future<SportsGameSummary?> gameSummary(SportsGame game,
          {bool fresh = false}) async =>
      null;
  @override
  Future<DateTime?> nextGameStart(SportsLeague league, DateTime day) async =>
      null;
}

SportsTeam _t(String id, String name) =>
    SportsTeam(id: id, name: name, shortName: name, abbreviation: id);
const _madrid = SportsTeam(
    id: '86',
    name: 'Real Madrid',
    shortName: 'Real Madrid',
    abbreviation: 'RMA',
    color: 'ffffff');

SportsGame _g(String id, String leagueId, Duration inTime, SportsTeam away,
        {GameState state = GameState.pre}) =>
    SportsGame(
      id: id,
      league: sportsLeagueById(leagueId)!,
      start: DateTime.now().add(inTime),
      state: state,
      statusText: 'Scheduled',
      home: _madrid,
      away: away,
    );

/// dvilla116 (Discord): a club in its league, a cup and the Champions
/// League; only that club's games, in a row of its own.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Storage storage;
  late AppPreferences prefs;
  late PlaylistManager playlist;
  late PlaybackService playback;
  var started = false;

  final schedule = SportsTeamSchedule(
    league: sportsLeagueById('esp.1')!,
    team: _madrid,
    games: [
      _g('l1', 'esp.1', const Duration(days: 2), _t('83', 'Barcelona')),
      _g('c1', 'uefa.champions', const Duration(days: 4), _t('11', 'Bayern')),
      _g('k1', 'esp.copa_del_rey', const Duration(days: 6), _t('9', 'Celta')),
      // Past the 7 days, and long finished: not in the row.
      _g('l2', 'esp.1', const Duration(days: 9), _t('1', 'Sevilla')),
      _g('l0', 'esp.1', const Duration(days: -3), _t('2', 'Getafe'),
          state: GameState.post),
    ],
  );

  Future<void> setUpWith(Map<String, Object> values) async {
    started = true;
    L10n.code = 'en';
    SharedPreferences.setMockInitialValues({
      // No soccer league added: the row comes from the team's schedule.
      AppConstants.keySportsLeagues: ['nhl'],
      AppConstants.keySportsFollowedTeams: ['esp.1|86'],
      ...values,
    });
    storage = _Storage();
    await storage.init();
    prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = true;
    playlist = PlaylistManager(storage, CatalogDatabase());
    playback = PlaybackService(storage, playlist);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler(
        'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
        (_) async => const StandardMessageCodec().encodeMessage([null]));
    messenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => Directory.systemTemp.path);
  }

  tearDown(() {
    if (!started) return;
    started = false;
    playback.dispose();
    playlist.dispose();
    prefs.dispose();
  });

  Future<_Feed> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final feed = _Feed(const [], schedule: schedule);
    await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<StorageService>.value(value: storage),
          ChangeNotifierProvider<AppPreferences>.value(value: prefs),
          ChangeNotifierProvider<PlaylistManager>.value(value: playlist),
          ChangeNotifierProvider<EpgService>(create: (_) => _Epg(storage)),
          ChangeNotifierProvider<PlaybackService>.value(value: playback),
          ChangeNotifierProvider<GoalsAlerts>(
              create: (_) => GoalsAlerts(storage)),
          ChangeNotifierProvider<GameReminders>(
              create: (_) => GameReminders(storage)),
          ChangeNotifierProvider<ViewerProfileService>(
              create: (_) => ViewerProfileService(storage, playlist, playback)),
        ],
        child: MaterialApp(
          navigatorObservers: [appRouteObserver],
          home: SportsScreen(home: true, service: feed),
        )));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    return feed;
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    await tester.runAsync(
        () async => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(seconds: 31));
  }

  Iterable<String> cards(WidgetTester tester) => tester
      .widgetList<Focus>(find.byType(Focus))
      .map((f) => f.focusNode?.debugLabel)
      .whereType<String>()
      .where((l) => l.startsWith('sports-card-'));

  test('the row: the next 7 days in every competition, live first', () {
    final now = DateTime.now();
    final live = _g('x', 'esp.1', const Duration(hours: -1), _t('3', 'Betis'),
        state: GameState.live);
    final games = sportsTeamRowGames([...schedule.games, live], now);
    expect([for (final g in games) g.id], ['x', 'l1', 'c1', 'k1']);
  });

  testWidgets('a LaLiga + UCL + Copa team: its 3 games, no league added',
      (tester) async {
    await setUpWith({
      AppConstants.keySportsTeamRows: ['esp.1|86'],
    });
    await open(tester);
    expect(find.text('Real Madrid'), findsWidgets);
    expect(
        cards(tester).toSet(),
        containsAll([
          'sports-card-esp.1:l1',
          'sports-card-uefa.champions:c1',
          'sports-card-esp.copa_del_rey:k1',
        ]));
    expect(cards(tester).any((c) => c.endsWith(':l2')), isFalse);
    // Every card in the team's colours (the opponents' from the team list),
    // with its day and its own competition.
    expect(find.byType(TeamMatchBackground), findsNWidgets(3));
    final now = DateTime.now();
    for (final g in schedule.games.take(3)) {
      expect(find.text(sportsCardDay(g.start, now)!.toUpperCase()),
          findsOneWidget);
    }
    expect(find.text('Champions League'), findsOneWidget);
    expect(find.text('LaLiga'), findsWidgets);
    expect(find.text('Spanish Copa del Rey'), findsOneWidget);
    expect(cards(tester).any((c) => c.endsWith(':l0')), isFalse);
    await close(tester);
  });

  test('card day: none today, Tomorrow, then the date', () {
    final now = DateTime(2026, 12, 16, 10);
    expect(sportsCardDay(DateTime(2026, 12, 16, 22), now), isNull);
    expect(sportsCardDay(DateTime(2026, 12, 17, 19, 30), now), 'Tomorrow');
    expect(sportsCardDay(DateTime(2026, 12, 19, 19), now), 'Sat, Dec 19');
  });

  test("ESPN's team list: colours, code, logo by id", () {
    final looks = parseEspnTeamLooks('{"sports":[{"leagues":[{"teams":['
        '{"team":{"id":"29","displayName":"Columbus Blue Jackets",'
        '"abbreviation":"CBJ","color":"002654","alternateColor":"ce1126",'
        '"logos":[{"href":"https://x/cbj.png"}]}}]}]}]}');
    expect(looks['29']?.color, '002654');
    expect(looks['29']?.altColor, 'ce1126');
    expect(looks['29']?.abbreviation, 'CBJ');
    expect(looks['29']?.logoUrl, 'https://x/cbj.png');
  });

  test('looks fill only what is missing', () {
    final g = _g('l1', 'esp.1', const Duration(days: 2), _t('83', 'Barca'));
    final filled = sportsGameWithLooks(g, {
      '83': const SportsTeam(
          id: '83',
          name: 'FC Barcelona',
          shortName: 'Barca',
          abbreviation: 'BAR',
          color: 'a50044'),
      '86': const SportsTeam(
          id: '86',
          name: 'x',
          shortName: 'x',
          abbreviation: 'X',
          color: '000000'),
    });
    expect(filled.away.color, 'a50044');
    expect(filled.away.name, 'Barca');
    expect(filled.home.color, 'ffffff');
  });

  testWidgets('Show on its own row off: no row, no schedule read',
      (tester) async {
    await setUpWith({});
    final feed = await open(tester);
    expect(cards(tester), isEmpty);
    expect(feed.seasons, 0);
    await close(tester);
  });
}
