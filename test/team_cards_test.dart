import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/sports.dart';
import 'package:nox_iptv/screens/home_screen.dart';
import 'package:nox_iptv/screens/sports_screen.dart';
import 'package:nox_iptv/screens/walkthrough/walkthrough_motion.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/focus_look.dart';
import 'package:nox_iptv/utils/time_format.dart';
import 'package:nox_iptv/widgets/team_match_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

SportsLeague _league(String id) => kSportsLeagues.firstWhere((l) => l.id == id,
    orElse: () => kSportsLeagueBank.firstWhere((l) => l.id == id));

SportsTeam _team(String abbr, String? color, String? alt) => SportsTeam(
    id: abbr,
    name: abbr,
    shortName: abbr,
    abbreviation: abbr,
    color: color,
    altColor: alt);

SportsGame _game(SportsTeam away, SportsTeam home, {String league = 'nba'}) =>
    SportsGame(
      id: '${away.id}-${home.id}',
      league: _league(league),
      start: DateTime.utc(2026, 12, 15),
      state: GameState.pre,
      statusText: '',
      home: home,
      away: away,
    );

void main() {
  group('TeamCardColors', () {
    test('76ers and Magic (both blue): the most colourful distinct pair', () {
      // 76ers navy / red, Magic blue / grey: red against blue, not navy
      // against grey (the owner's mockup).
      final phi = _team('PHI', '1d428a', 'e01234');
      final orl = _team('ORL', '0150b5', '9ca0a3');
      final c = TeamCardColors.of(_game(phi, orl))!;
      expect(c.away, const Color(0xFFE01234));
      expect(c.home, const Color(0xFF0150B5));
    });

    test('Heat and Bulls (both red): Miami red, Chicago (at home) black', () {
      final heat = _team('MIA', '98002e', '000000');
      final bulls = _team('CHI', 'ce1141', '000000');
      final c = TeamCardColors.of(_game(heat, bulls))!;
      expect(c.away, const Color(0xFF98002E));
      expect(c.home, const Color(0xFF000000));
    });

    test('the same blue: one team goes white (silver on the card)', () {
      final leafs = _team('TOR', '003e7e', 'ffffff');
      final bolts = _team('TB', '003e7e', 'ffffff');
      final c = TeamCardColors.of(_game(leafs, bolts, league: 'nhl'))!;
      expect(c.away, const Color(0xFF003E7E));
      expect(c.home, const Color(0xFFFFFFFF));
      expect(TeamCardColors.tone(c.home), const Color(0xFF8C939B));
    });

    test('white and yellow teams: white text reads on them through the glass',
        () {
      // The glass's smoke over the colours (paintTeamGlass).
      const smoke = Color(0x520B0C10);
      for (final light in const [
        Color(0xFFFFFFFF), // Lightning's second colour
        Color(0xFFFFEE00), // Dortmund
        Color(0xFFFDB927), // Lakers gold
        Color(0xFFEEE1C6), // Bucks cream
      ]) {
        final seen = Color.alphaBlend(smoke, TeamCardColors.tone(light));
        final contrast = 1.05 / (seen.computeLuminance() + 0.05);
        expect(contrast, greaterThanOrEqualTo(4.5), reason: '$light');
      }
      // A real colour that isn't light stays the team's own.
      expect(TeamCardColors.tone(const Color(0xFFCE1141)),
          const Color(0xFFCE1141));
    });

    test('yellow is toned to a deep gold, black to charcoal', () {
      final gold =
          HSLColor.fromColor(TeamCardColors.tone(const Color(0xFFFFEE00)));
      expect(gold.lightness, lessThanOrEqualTo(0.43));
      expect(TeamCardColors.tone(const Color(0xFF000000)),
          const Color(0xFF34373D));
    });

    test('colours far enough apart stay as they are', () {
      final c = TeamCardColors.of(_game(
          _team('MIL', '00471b', 'eee1c6'), _team('DAL', '0064b1', null)))!;
      expect(c.away, const Color(0xFF00471B));
      expect(c.home, const Color(0xFF0064B1));
    });

    test('no colours in the feed, or not a team game: today\'s look', () {
      expect(
          TeamCardColors.of(
              _game(_team('A', null, null), _team('B', '0064b1', null))),
          isNull);
      expect(
          TeamCardColors.of(_game(
              _team('A', 'ce1141', null), _team('B', '0064b1', null),
              league: 'mma.ufc')),
          isNull);
    });

    test('distance: alike reds are close, red and blue far apart', () {
      const heat = Color(0xFF98002E), bulls = Color(0xFFCE1141);
      expect(TeamCardColors.distance(heat, bulls),
          lessThan(TeamCardColors.similar));
      expect(TeamCardColors.distance(bulls, const Color(0xFF0064B1)),
          greaterThan(TeamCardColors.similar));
    });
  });

  group('cards', () {
    late StorageService storage;
    late AppPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
      prefs = AppPreferences(storage)..isTelevision = true;
    });

    /// Somewhere else for the remote to go.
    late FocusNode elsewhere;

    Future<FocusNode> pump(WidgetTester tester, Widget Function(FocusNode) card,
        {bool quiet = false, bool reduceMotion = false}) async {
      final focus = FocusNode();
      elsewhere = FocusNode();
      addTearDown(focus.dispose);
      addTearDown(elsewhere.dispose);
      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<StorageService>.value(value: storage),
          ChangeNotifierProvider<AppPreferences>.value(value: prefs),
        ],
        child: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: MaterialApp(
            theme: ThemeData(
                extensions: [FocusLook(quiet: quiet)],
                colorScheme: const ColorScheme.dark()),
            home: Scaffold(
              // Like a row of cards: as wide as they need.
              body: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  card(focus),
                  // Somewhere to move the focus to.
                  const SizedBox(width: 10),
                  Focus(focusNode: elsewhere, child: const SizedBox(width: 10)),
                ]),
              ),
            ),
          ),
        ),
      ));
      return focus;
    }

    Finder light() => find.byWidgetPredicate(
        (w) => w is CustomPaint && w.foregroundPainter is WalkthroughEdgeSweep);

    final nba = _game(
        _team('MIA', '98002e', '000000'), _team('CHI', 'ce1141', '000000'));
    final ufc = _game(_team('A', null, null), _team('B', null, null),
        league: 'mma.ufc');

    testWidgets(
        'Sports Trak: colour card for a team game, today\'s for a fight',
        (tester) async {
      await pump(tester, (f) => debugSportsGameCard(nba, focusNode: f));
      expect(find.byType(TeamMatchBackground), findsOneWidget);
      expect(find.byType(TeamCardFace), findsOneWidget);
      await pump(tester, (f) => debugSportsGameCard(ufc, focusNode: f));
      expect(find.byType(TeamMatchBackground), findsNothing);
    });

    SportsGame scored(String a, String b, GameState state,
            {String status = ''}) =>
        SportsGame(
          id: 'scored-$a-$b',
          league: _league('nba'),
          start: DateTime.utc(2026, 12, 15),
          state: state,
          statusText: status,
          away: SportsTeam(
              id: 'MIA',
              name: 'Heat',
              shortName: 'Heat',
              abbreviation: 'MIA',
              color: '98002e',
              altColor: '000000',
              score: a),
          home: SportsTeam(
              id: 'CHI',
              name: 'Bulls',
              shortName: 'Bulls',
              abbreviation: 'CHI',
              color: 'ce1141',
              altColor: '000000',
              score: b),
        );

    String middleOf(WidgetTester tester) => tester
        .widgetList<RichText>(find.descendant(
            of: find.byType(TeamCardFace), matching: find.byType(RichText)))
        .map((t) => t.text.toPlainText())
        .firstWhere((t) => RegExp(r'\d').hasMatch(t));

    testWidgets('Home: a long score and the 12-hour clock fit the card',
        (tester) async {
      TimeFormat.use24h = false;
      addTearDown(() => TimeFormat.use24h = true);
      await pump(
          tester,
          (f) => debugHomeGameCard(
              scored('101', '103', GameState.post, status: 'Final/OT'),
              subtitle: 'NBA',
              focusNode: f));
      expect(tester.takeException(), isNull);
      expect(middleOf(tester), '101 – 103');
      await pump(
          tester,
          (f) => debugHomeGameCard(scored('', '', GameState.pre),
              subtitle: 'NBA', focusNode: f));
      expect(tester.takeException(), isNull);
      expect(middleOf(tester), matches(RegExp(r'^\d{1,2}:\d{2} [AP]M$')));
    });

    testWidgets('a phone\'s narrow Home card keeps everything inside',
        (tester) async {
      for (final (w, h) in const [(130.0, 73.0), (150.0, 84.0)]) {
        await pump(
            tester,
            (f) => debugHomeGameCard(
                scored('118', '121', GameState.live, status: '0:42 - 4th'),
                subtitle: 'NBA',
                focusNode: f,
                width: w,
                height: h));
        expect(tester.takeException(), isNull, reason: '$w x $h');
        expect(find.byType(TeamCardFace), findsOneWidget);
      }
    });

    testWidgets(
        'the baked pictures stay capped, the glass shared by every card',
        (tester) async {
      // 80 different pairs of colours in one row.
      final games = [
        for (var i = 0; i < 80; i++)
          _game(_team('A$i', (0x200000 + i * 0x020305).toRadixString(16), null),
              _team('B$i', (0xC00000 + i * 0x000507).toRadixString(16), null)),
      ];
      await pump(
          tester,
          (f) => Wrap(children: [
                for (final g in games)
                  debugHomeGameCard(g, subtitle: '', focusNode: FocusNode()),
              ]));
      expect(tester.takeException(), isNull);
      final baked = TeamMatchBackground.debugBaked.toList();
      expect(baked.length, lessThanOrEqualTo(TeamMatchBackground.bakedMax));
      expect(baked.where((k) => k.startsWith('glass|')).length, 1);
    });

    testWidgets('Home: colour card for a team game, today\'s for a fight',
        (tester) async {
      await pump(
          tester, (f) => debugHomeGameCard(nba, subtitle: 'NBA', focusNode: f));
      expect(find.byType(TeamMatchBackground), findsOneWidget);
      await pump(
          tester, (f) => debugHomeGameCard(ufc, subtitle: 'UFC', focusNode: f));
      expect(find.byType(TeamMatchBackground), findsNothing);
    });

    testWidgets('the light: once, after the remote rests, gone when it leaves',
        (tester) async {
      final focus =
          await pump(tester, (f) => debugSportsGameCard(nba, focusNode: f));
      expect(light(), findsNothing);
      focus.requestFocus();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(light(), findsNothing, reason: 'not before the remote rests');
      await tester.pump(const Duration(milliseconds: 100));
      expect(light(), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1000));
      expect(light(), findsOneWidget, reason: 'still going round at 1.1 s');
      await tester.pump(TeamCardSweep.duration);
      await tester.pump();
      expect(light(), findsNothing, reason: 'one round');
      await tester.pump(const Duration(seconds: 5));
      expect(light(), findsNothing, reason: 'nothing repeats');
    });

    testWidgets(
        'the light again on a new visit, cut short when the remote leaves',
        (tester) async {
      final focused = ValueNotifier(false);
      addTearDown(focused.dispose);
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(extensions: const [FocusLook(quiet: false)]),
        home: ValueListenableBuilder<bool>(
          valueListenable: focused,
          builder: (_, f, __) => TeamCardSweep(
              focused: f,
              radius: 16,
              child: const SizedBox(width: 200, height: 100)),
        ),
      ));
      for (var visit = 1; visit <= 2; visit++) {
        focused.value = true;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(light(), findsOneWidget, reason: 'visit $visit');
        focused.value = false;
        await tester.pump();
        expect(light(), findsNothing, reason: 'left on visit $visit');
        await tester.pump(const Duration(seconds: 3));
        expect(light(), findsNothing);
      }
    });

    testWidgets('a fast scroll past a card never starts the light',
        (tester) async {
      final focus =
          await pump(tester, (f) => debugSportsGameCard(nba, focusNode: f));
      focus.requestFocus();
      await tester.pump(const Duration(milliseconds: 80));
      elsewhere.requestFocus();
      await tester.pump(const Duration(milliseconds: 100));
      expect(light(), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      expect(light(), findsNothing);
    });

    for (final (name, quiet, reduce) in [
      ('Quiet focus style', true, false),
      ('reduced motion', false, true),
    ]) {
      testWidgets('$name: no light on a focused card', (tester) async {
        final focus = await pump(tester,
            (f) => debugHomeGameCard(nba, subtitle: 'NBA', focusNode: f),
            quiet: quiet, reduceMotion: reduce);
        focus.requestFocus();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(light(), findsNothing);
      });
    }
  });
}
