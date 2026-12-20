// Renders the colour game cards (Home's Today's games and Sports Trak's
// cards, the real widgets) into PNGs at a 960x540 TV, to choose from
// pictures before polishing:
//   flutter test tool/team_cards_sheet_test.dart --dart-define=OUT=<folder>
//     --dart-define=LOGOS=<folder of ESPN logos named like nba_500_tor.png>
// Not part of the test suite (tool/, not test/). Uses the Flutter SDK's
// Roboto + MaterialIcons fonts (the test font draws boxes).
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/sports.dart';
import 'package:nox_iptv/screens/home_screen.dart';
import 'package:nox_iptv/screens/sports_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/sports_channel_matcher.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/time_format.dart';
import 'package:nox_iptv/widgets/team_match_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const out = String.fromEnvironment('OUT');
const logos = String.fromEnvironment('LOGOS');
const fonts = String.fromEnvironment('FONTS',
    defaultValue: 'C:/src/flutter/bin/cache/artifacts/material_fonts');

/// Where the light is on the focused card (0..1 of its round).
final sweepAt = double.tryParse(const String.fromEnvironment('SWEEP')) ?? 0.42;

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File('$fonts/$f').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

SportsLeague _league(String id) => kSportsLeagues.firstWhere((l) => l.id == id,
    orElse: () => kSportsLeagueBank.firstWhere((l) => l.id == id));

SportsTeam _team(
        String path, String abbr, String name, String color, String alt,
        {String? score}) =>
    SportsTeam(
      id: abbr,
      name: name,
      shortName: name,
      abbreviation: abbr,
      logoUrl: 'https://a.espncdn.com/i/teamlogos/$path.png',
      color: color,
      altColor: alt,
      score: score,
    );

final _start = DateTime.utc(2026, 12, 15, 0, 0); // 7:00 PM ET

SportsGame _game(String league, SportsTeam away, SportsTeam home,
        {GameState state = GameState.pre, String status = '', int hour = 0}) =>
    SportsGame(
      id: '${away.abbreviation}-${home.abbreviation}',
      league: _league(league),
      start: _start.add(Duration(hours: hour)),
      state: state,
      statusText: status,
      home: home,
      away: away,
    );

final tor = _team('nba/500/tor', 'TOR', 'Raptors', 'd91244', '000000');
final cha = _team('nba/500/cha', 'CHA', 'Hornets', '008ca8', '1d1060');
final phi = _team('nba/500/phi', 'PHI', '76ers', '1d428a', 'e01234');
final orl = _team('nba/500/orl', 'ORL', 'Magic', '0150b5', '9ca0a3');

SportsGame _all(String which) => switch (which) {
      'tor-cha' => _game('nba', tor, cha),
      'phi-orl' => _game('nba', phi, orl),
      'mil-dal' => _game(
          'nba',
          _team('nba/500/mil', 'MIL', 'Bucks', '00471b', 'eee1c6', score: '54'),
          _team('nba/500/dal', 'DAL', 'Mavericks', '0064b1', 'bbc4ca',
              score: '49'),
          state: GameState.live,
          status: '4:12 - 3rd',
          hour: 1),
      'mia-chi' => _game(
          'nba',
          _team('nba/500/mia', 'MIA', 'Heat', '98002e', '000000', score: '97'),
          _team('nba/500/chi', 'CHI', 'Bulls', 'ce1141', '000000',
              score: '101'),
          state: GameState.post,
          status: 'Final',
          hour: -3),
      'tor-tb' => _game(
          'nhl',
          _team('nhl/500/tor', 'TOR', 'Maple Leafs', '003e7e', 'ffffff',
              score: '3'),
          _team('nhl/500/tb', 'TB', 'Lightning', '003e7e', 'ffffff',
              score: '2'),
          state: GameState.post,
          status: 'Final/OT',
          hour: -2),
      'bvb-fcb' => _game(
          'ger.1',
          _team('soccer/500/124', 'DOR', 'Dortmund', 'ffee00', '272726'),
          _team('soccer/500/132', 'MUN', 'Bayern', 'dc052d', '1a1a1a'),
          hour: -5),
      'pit-mtl' => _game(
          'nhl',
          _team('nhl/500/pit', 'PIT', 'Penguins', '000000', 'fdb71a',
              score: '1'),
          _team('nhl/500/mtl', 'MTL', 'Canadiens', 'c41230', '013a81',
              score: '2'),
          state: GameState.live,
          status: '12:30 - 2nd'),
      // No team colours in the feed: today's look.
      'ufc' => _game(
          'mma.ufc',
          const SportsTeam(
              id: 'a',
              name: 'Islam Makhachev',
              shortName: 'Makhachev',
              abbreviation: 'IM'),
          const SportsTeam(
              id: 'b',
              name: 'Arman Tsarukyan',
              shortName: 'Tsarukyan',
              abbreviation: 'AT'),
          hour: 3),
      _ => throw ArgumentError(which),
    };

ChannelMatch _on(String name) => ChannelMatch(
    Channel(
        id: 'p::$name',
        rawId: name,
        playlistId: 'p',
        name: name,
        group: 'Sports',
        url: 'http://example.invalid/$name.ts'),
    MatchReason.guide,
    90);

void main() {
  testWidgets('team cards sheet', (tester) async {
    if (out.isEmpty || logos.isEmpty) {
      fail('Pass --dart-define=OUT=<folder> --dart-define=LOGOS=<folder>');
    }
    final images = <String, MemoryImage>{};
    await tester.runAsync(() async {
      await _font('MaterialIcons', ['materialicons-regular.otf']);
      await _font('Roboto', [
        'roboto-regular.ttf',
        'roboto-medium.ttf',
        'roboto-bold.ttf',
        'roboto-black.ttf'
      ]);
      for (final f in Directory(logos).listSync().whereType<File>()) {
        final name = f.uri.pathSegments.last;
        if (!name.endsWith('.png')) continue;
        images[name] = MemoryImage(f.readAsBytesSync());
      }
    });
    // "https://a.espncdn.com/combiner/i?img=/i/teamlogos/nba/500/tor.png&w=.."
    // -> nba_500_tor.png
    TeamCardFace.debugImage = (url) {
      final m = RegExp(r'teamlogos/([^&]+)\.png').firstMatch(url);
      final key = '${m?.group(1)?.replaceAll('/', '_')}.png';
      return images[key] ?? MemoryImage(Uint8List(0));
    };
    TeamCardSweep.debugAt = sweepAt;
    addTearDown(() {
      TeamCardFace.debugImage = null;
      TeamCardSweep.debugAt = null;
    });

    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await tester.runAsync(storage.init);
    final prefs = AppPreferences(storage)..isTelevision = true;

    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    const gold = Color(0xFFE8B931);
    final theme = ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'Roboto',
      colorScheme: const ColorScheme.dark(primary: gold, secondary: gold),
      scaffoldBackgroundColor: const Color(0xFF0B0B0F),
    );

    Future<void> shoot(String name, Widget Function(FocusNode) page) async {
      final focus = FocusNode(debugLabel: 'focused card');
      final key = GlobalKey();
      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<StorageService>.value(value: storage),
          ChangeNotifierProvider<AppPreferences>.value(value: prefs),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: RepaintBoundary(
            key: key,
            child: Scaffold(body: page(focus)),
          ),
        ),
      ));
      focus.requestFocus();
      // Images decode outside the fake clock.
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 150)));
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$out/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
        image.dispose();
      });
      focus.dispose();
    }

    Widget title(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(40, 14, 40, 8),
          child: Text(text,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: gold,
                  letterSpacing: 0.2)),
        );

    // The owner's clock (his mockup: "7:00 PM").
    TimeFormat.use24h = false;
    addTearDown(() {
      TimeFormat.use24h = true;
    });

    Widget homeRow(List<(String, String)> games, FocusNode focus,
            {int focused = -1}) =>
        SizedBox(
          height: 99 + 48 + 12,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 33),
            clipBehavior: Clip.none,
            children: [
              for (final (i, (id, sub)) in games.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  child: SizedBox(
                    width: 176,
                    child: debugHomeGameCard(_all(id),
                        subtitle: sub,
                        focusNode: i == focused ? focus : FocusNode()),
                  ),
                ),
            ],
          ),
        );

    Widget trakRow(List<(String, String?)> games) => SizedBox(
          height: 132 + 4 + 8 + 6 + 22,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 32),
            clipBehavior: Clip.none,
            children: [
              for (final (id, channel) in games)
                debugSportsGameCard(_all(id),
                    focusNode: FocusNode(),
                    match: channel == null ? null : _on(channel)),
            ],
          ),
        );

    // The owner's pick (2026-12-14): Glass with the ghost logos at 18 %.
    {
      await shoot(
          'team_cards',
          (focus) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(40, 16, 40, 0),
                    child: Text('Glass + ghost logos 18 %',
                        style: TextStyle(
                            fontSize: 13,
                            letterSpacing: 1.2,
                            color: Colors.white38)),
                  ),
                  title("Today's games  (Home)"),
                  homeRow([
                    ('phi-orl', 'NBA · CA: TSN West 4K'),
                    ('mil-dal', 'NBA · US: NBA TV HD'),
                    ('mia-chi', 'NBA · US: NBA Miami Heat FHD'),
                    ('tor-tb', 'NHL · CA: Sportsnet Ontario'),
                    ('bvb-fcb', 'Bundesliga · DE: Sky Sport 1'),
                  ], focus, focused: 0),
                  title('Sports Trak'),
                  trakRow([
                    ('mil-dal', 'US: NBA TV HD'),
                    ('mia-chi', 'US: NBA Miami Heat FHD'),
                    ('tor-tb', 'CA: Sportsnet Ontario'),
                  ]),
                ],
              ));
    }
  });
}
