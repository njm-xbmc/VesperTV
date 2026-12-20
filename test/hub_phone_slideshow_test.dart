import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nox_iptv/models/archive_models.dart';
import 'package:nox_iptv/screens/archive_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/archive_api_service.dart';
import 'package:nox_iptv/services/archive_cache.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/hub_digital_releases.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/route_observer.dart';
import 'package:nox_iptv/widgets/hub_spotlight.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Owner, 2026-12-01 (his phone, 1118): "No slide show": Media Hub left the
/// What's New slideshow out on phones ("phones have no hero"), so the
/// phone's Trailer button never showed either. Now: "Yes and a toggle to
/// turn it on or off".
class _Cache extends ArchiveCache {
  @override
  Future<List<ArchiveMeta>> read(
          String sourceKey, ArchiveCatalog catalog) async =>
      const [];

  @override
  Future<DateTime?> fetchedAt(String sourceKey, ArchiveCatalog catalog) async =>
      null;

  @override
  Future<void> write(String sourceKey, ArchiveCatalog catalog,
      List<ArchiveMeta> items) async {}
}

class _Hub extends ArchiveService {
  _Hub(super.storage, {super.api, super.cache});

  @override
  ArchiveSource? get whatsNewSource => HubDigitalReleases.source;

  @override
  Future<List<ArchiveMeta>> whatsNew(ArchiveType type) async => [
        for (var i = 1; i <= 3; i++)
          ArchiveMeta(
              id: 'tt${type.wire}$i',
              type: type,
              name: type == ArchiveType.movie ? 'Film $i' : 'Show $i',
              year: '2026'),
      ];
}

/// A list-only add-on with a few rows (an empty Media Hub shows "Add a source").
const _aio = ArchiveSource(
  manifestUrl: 'https://aio.example/x/manifest.json',
  name: 'AIOMetadata',
  addonId: 'aio',
  listOnly: true,
  catalogs: [
    ArchiveCatalog(
        type: ArchiveType.movie, id: 'tmdb.trending', name: 'TMDB Trending'),
    ArchiveCatalog(
        type: ArchiveType.movie, id: 'tmdb.popular', name: 'TMDB Popular'),
    ArchiveCatalog(type: ArchiveType.movie, id: 'tmdb.top', name: 'TMDB Top'),
    ArchiveCatalog(
        type: ArchiveType.series, id: 'tmdb.trending', name: 'TMDB Trending'),
  ],
);

final _api = ArchiveApiService(client: MockClient((request) async {
  final segs = request.url.pathSegments;
  final at = segs.indexOf('catalog');
  if (at < 0) return http.Response('{}', 404);
  final type = segs[at + 1];
  return http.Response.bytes(
      utf8.encode(jsonEncode({
        'metas': [
          for (var i = 0; i < 3; i++)
            {'id': 'tt${type}row$i', 'type': type, 'name': '$type row $i'}
        ]
      })),
      200);
}));

void main() {
  late AppPreferences prefs;

  Future<void> pump(WidgetTester tester,
      {required Size size, bool television = false, bool on = true}) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      AppConstants.keyArchiveSources: jsonEncode([_aio.toJson()]),
    });
    final storage = StorageService();
    await storage.init();
    prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = television;
    if (!on) prefs.setHubWhatsNew(false);
    final service = _Hub(storage, api: _api, cache: _Cache());
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<ArchiveService>.value(value: service),
        Provider<StorageService>.value(value: storage),
        ChangeNotifierProvider<AppPreferences>.value(value: prefs),
      ],
      child: MaterialApp(
          navigatorObservers: [appRouteObserver],
          theme: ThemeData.dark(),
          home: const ArchiveScreen()),
    ));
    await tester.pumpAndSettle();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      service.dispose();
      prefs.dispose();
    });
  }

  Finder slideshow() => find.byType(HubSpotlight);

  testWidgets('a phone: the slideshow tops the rows, phone-sized',
      (tester) async {
    await pump(tester, size: const Size(390, 844));
    expect(slideshow(), findsOneWidget);
    final spot = tester.widget<HubSpotlight>(slideshow());
    expect(spot.compact, isTrue);
    expect(spot.height, inInclusiveRange(240, 340));
    // The first slide is today's shuffle's.
    expect(spot.items.map((m) => m.name),
        unorderedEquals(['Film 1', 'Film 2', 'Film 3']));
    expect(find.text(spot.items.first.name), findsWidgets);
    // In the rows' list: it scrolls away with them.
    expect(find.ancestor(of: slideshow(), matching: find.byType(ListView)),
        findsWidgets);
    final top = tester.getTopLeft(slideshow()).dy;
    final list =
        find.ancestor(of: slideshow(), matching: find.byType(ListView));
    final position = tester
        .state<ScrollableState>(find
            .descendant(of: list.first, matching: find.byType(Scrollable))
            .first)
        .position;
    expect(position.maxScrollExtent, greaterThan(100));
    position.jumpTo(100);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(slideshow()).dy, closeTo(top - 100, 1),
        reason: 'it scrolls with the page');
  });

  testWidgets('a phone with the switch off: no slideshow', (tester) async {
    await pump(tester, size: const Size(390, 844), on: false);
    expect(slideshow(), findsNothing);
  });

  testWidgets('the switch acts at once, on a TV too', (tester) async {
    await pump(tester, size: const Size(1280, 720), television: true);
    expect(slideshow(), findsOneWidget);
    prefs.setHubWhatsNew(false);
    await tester.pumpAndSettle();
    expect(slideshow(), findsNothing);
    prefs.setHubWhatsNew(true);
    await tester.pumpAndSettle();
    expect(slideshow(), findsOneWidget,
        reason: 'back on: the titles were never asked for while off');
  });
}
