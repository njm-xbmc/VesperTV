import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/archive_models.dart';
import 'package:nox_iptv/screens/archive_screen.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/hub_digital_releases.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/route_observer.dart';
import 'package:nox_iptv/widgets/hub_spotlight.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Owner's photo of Netflix's home, 2026-11-29: "That's how Netflix does it.
/// And it's a slide show. Build it for tv show also and add an option to
/// show it on home".
List<ArchiveMeta> _films(int n) => [
      for (var i = 1; i <= n; i++)
        ArchiveMeta(
            id: 'film$i',
            type: ArchiveType.movie,
            name: 'Film $i',
            year: '2026',
            genres: const ['Drama'],
            description: 'About film $i')
    ];

String? get _focused => FocusManager.instance.primaryFocus?.debugLabel;

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
  await tester.pump();
}

void main() {
  group('the slideshow', () {
    late List<String> played, opened;
    late FocusNode play;

    Future<void> pump(WidgetTester tester, {bool ticking = true}) async {
      played = [];
      opened = [];
      play = FocusNode(debugLabel: 'play');
      addTearDown(play.dispose);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: TickerMode(
            enabled: ticking,
            child: HubSpotlight(
              items: _films(3),
              height: 360,
              playFocusNode: play,
              onPlay: (m) => played.add(m.name),
              onOpen: (m) => opened.add(m.name),
            ),
          ),
        ),
      ));
      play.requestFocus();
      await tester.pump();
    }

    testWidgets("a slide: title, Netflix's line, the plot, Play / More info",
        (tester) async {
      await pump(tester);
      expect(find.text('Film 1'), findsOneWidget);
      expect(find.text('Movie · Drama · 2026'), findsOneWidget);
      expect(find.text('About film 1'), findsOneWidget);
      expect(find.text('Play'), findsOneWidget);
      expect(find.text('More info'), findsOneWidget);
      await _press(tester, LogicalKeyboardKey.enter);
      expect(played, ['Film 1']);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_focused, 'spotlight-more', reason: 'Play -> More info');
      await _press(tester, LogicalKeyboardKey.enter);
      expect(opened, ['Film 1']);
    });

    testWidgets('Left on Play / Right on More info change the slide',
        (tester) async {
      await pump(tester);
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text('Film 3'), findsOneWidget, reason: 'wraps around');
      expect(_focused, 'play');
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('Film 1'), findsOneWidget);
      expect(_focused, 'spotlight-more');
    });

    // Owner, 2026-12-17 (his phone, Home's What's New): "A swipe motion
    // should scroll left or right on the what's new titles".
    testWidgets('a phone: a sideways swipe changes the slide, up / down scrolls',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ListView(controller: scroll, children: [
            HubSpotlight(
              items: _films(3),
              height: 300,
              onPlay: (_) {},
              onOpen: (_) {},
            ),
            const SizedBox(height: 2000),
          ]),
        ),
      ));
      await tester.pump();
      final slide = find.byType(HubSpotlight);
      await tester.drag(slide, const Offset(-120, 0));
      await tester.pumpAndSettle();
      expect(find.text('Film 2'), findsOneWidget, reason: 'swipe left = next');
      await tester.drag(slide, const Offset(120, 0));
      await tester.pumpAndSettle();
      expect(find.text('Film 1'), findsOneWidget,
          reason: 'swipe right = previous');
      await tester.drag(slide, const Offset(120, 0));
      await tester.pumpAndSettle();
      expect(find.text('Film 3'), findsOneWidget, reason: 'wraps around');
      await tester.drag(slide, const Offset(-15, 0));
      await tester.pumpAndSettle();
      expect(find.text('Film 3'), findsOneWidget, reason: 'a small slip stays');
      await tester.drag(slide, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(100), reason: 'the page scrolls');
      expect(find.text('Film 3'), findsOneWidget);
    });

    testWidgets('moves on by itself, not while covered', (tester) async {
      await pump(tester);
      await tester.pump(HubSpotlight.advanceEvery);
      await tester.pumpAndSettle();
      expect(find.text('Film 2'), findsOneWidget);

      // A fresh slideshow on a covered page (TickerMode off).
      await tester.pumpWidget(const SizedBox());
      await pump(tester, ticking: false);
      await tester.pump(HubSpotlight.advanceEvery * 2);
      await tester.pumpAndSettle();
      expect(find.text('Film 1'), findsOneWidget);
    });

    test('a show says which season and where', () {
      // HubDigitalReleases.pickShows keeps the season + network.
      final shows = HubDigitalReleases.pickShows([
        {
          'first_aired': '2026-11-11T01:00:00.000Z',
          'episode': {'season': 3, 'number': 1},
          'show': {
            'title': 'The Rings of Power',
            'year': 2022,
            'ids': {'imdb': 'tt7631058'},
            'network': 'Prime Video',
            'genres': ['fantasy'],
            'votes': 16884,
          },
        },
      ]);
      expect(HubSpotlight.metaLine(shows.single),
          'TV Show · New season 3 · Prime Video');
    });
  });

  group('Media Hub', () {
    testWidgets('the spotlight tops Movies; Down = the rows, Up = back to it',
        (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      final service = _Hub(storage);
      await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider<ArchiveService>.value(value: service),
          Provider<StorageService>.value(value: storage),
        ],
        child: MaterialApp(
            navigatorObservers: [appRouteObserver],
            theme: ThemeData.dark(),
            home: const ArchiveScreen()),
      ));
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(find.byType(HubSpotlight), findsOneWidget);

      // Right from the rail = the spotlight's Play.
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_focused, 'hub-spotlight-play');
      // Down = the first row; the usual hero comes back.
      await _press(tester, LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_focused, 'archive-card');
      expect(find.byType(HubSpotlight), findsNothing);
      // Up from the first row = the spotlight again.
      await _press(tester, LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(find.byType(HubSpotlight), findsOneWidget);
      expect(_focused, 'hub-spotlight-play');
      // Left on Play (first) = the rail, as from a row's first card.
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      expect(_focused, 'hub-spotlight-play',
          reason: 'with several slides, Left is the previous slide');
    });
  });
}

const _addon = ArchiveSource(
  manifestUrl: 'https://example.com/manifest.json',
  name: 'Addon',
  catalogs: [
    ArchiveCatalog(type: ArchiveType.movie, id: 'popular', name: 'Popular')
  ],
);

class _Hub extends ArchiveService {
  _Hub(super.storage);

  late final popular = ArchiveRow(
    source: _addon,
    catalog: const ArchiveCatalog(
        type: ArchiveType.movie, id: 'popular', name: 'Popular'),
    items: [
      for (var i = 0; i < 6; i++)
        ArchiveMeta(id: 'p$i', type: ArchiveType.movie, name: 'Title $i')
    ],
  );
  @override
  List<ArchiveSource> get enabledSources => [HubDigitalReleases.source, _addon];
  @override
  List<ArchiveSource> get sources => [_addon];
  @override
  ArchiveSource? get whatsNewSource => HubDigitalReleases.source;
  @override
  Future<List<ArchiveMeta>> whatsNew(ArchiveType type) async =>
      type == ArchiveType.movie ? _films(3) : const [];
  @override
  Future<void> open() async {}
  @override
  List<ArchiveRow> rows(ArchiveType type, {bool includeHidden = false}) =>
      [popular];
  @override
  bool canSearch(ArchiveType type) => false;
  @override
  bool isFavorite(ArchiveSource source, ArchiveMeta meta) => false;
  @override
  Future<void> loadMore(ArchiveRow row, {bool notify = true}) async {}
}
