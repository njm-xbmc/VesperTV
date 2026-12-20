import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/archive_models.dart';
import 'package:nox_iptv/screens/home_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/home_rows.dart';
import 'package:nox_iptv/services/hub_digital_releases.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/widgets/hub_spotlight.dart';
import 'package:nox_iptv/widgets/tv_top_pill.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'native_live_zap_test.dart' show ZapStorage;
import 'wide_guide_back_test.dart' show GuidePlaylist;

/// Owner, 2026-11-29: "add an option to show it on home" (Media Hub's What's
/// New slideshow).
class _Hub extends ArchiveService {
  _Hub(super.storage);

  @override
  ArchiveSource? get whatsNewSource => HubDigitalReleases.source;

  @override
  Future<List<ArchiveMeta>> whatsNew(ArchiveType type) async => [
        for (var i = 1; i <= 2; i++)
          ArchiveMeta(
              id: '${type.wire}$i',
              type: type,
              name: type == ArchiveType.movie ? 'Film $i' : 'Show $i',
              year: '2026',
              backgroundUrl: 'https://img.example/$i.jpg'),
      ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<PlaybackService> open(WidgetTester tester,
      {required bool on, TopPillSpec? pill}) async {
    SharedPreferences.setMockInitialValues({});
    final storage = ZapStorage();
    await storage.init();
    await storage.setHomeRows([
      for (final kind in HomeRowKind.values)
        kind == HomeRowKind.recentChannels ? kind.id : '-${kind.id}',
    ]);
    await storage.setHomeWhatsNew(on);
    final playlist = GuidePlaylist(storage);
    final playback = PlaybackService(storage, playlist);
    final prefs = AppPreferences(storage);
    await prefs.init();
    final viewers = ViewerProfileService(storage, playlist, playback);
    final epg = EpgService(storage);
    final archive = _Hub(storage);
    await playback.recordWatched(playlist.live);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
            'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
            (_) async => const StandardMessageCodec().encodeMessage([null]));
    addTearDown(() {
      viewers.dispose();
      playback.dispose();
      playlist.dispose();
      epg.dispose();
      archive.dispose();
      prefs.dispose();
    });
    await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<StorageService>.value(value: storage),
          ChangeNotifierProvider<PlaylistManager>.value(value: playlist),
          ChangeNotifierProvider<PlaybackService>.value(value: playback),
          ChangeNotifierProvider<AppPreferences>.value(value: prefs),
          ChangeNotifierProvider<ViewerProfileService>.value(value: viewers),
          ChangeNotifierProvider<EpgService>.value(value: epg),
          ChangeNotifierProvider<ArchiveService>.value(value: archive),
        ],
        child: MaterialApp(
            home: Builder(
                builder: (context) => Scaffold(
                    body: TextButton(
                        onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                                builder: (_) => HomeScreen(topPill: pill))),
                        child: const Text('Open Home')))))));
    await tester.tap(find.text('Open Home'));
    await tester.pumpAndSettle();
    return playback;
  }

  String? focused() => FocusManager.instance.primaryFocus?.debugLabel;

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  testWidgets('switched on: Home opens on the slideshow, films and shows',
      (tester) async {
    await open(tester, on: true);
    expect(find.byType(HubSpotlight), findsOneWidget);
    // Full width: the slideshow spans Home, nothing beside it.
    expect(
        tester.getSize(find.byType(HubSpotlight)).width,
        greaterThan(tester.view.physicalSize.width /
            tester.view.devicePixelRatio *
            0.85));
    expect(focused(), 'home-spotlight-play');
    final spot = tester.widget<HubSpotlight>(find.byType(HubSpotlight));
    expect(find.text(spot.items.first.name), findsOneWidget);
    expect(spot.items.map((m) => m.type), [
      ArchiveType.movie,
      ArchiveType.series,
      ArchiveType.movie,
      ArchiveType.series,
    ], reason: 'films and shows take turns, a film first');
    // Their order is today's shuffle.
    expect(spot.items.map((m) => m.name),
        unorderedEquals(['Film 1', 'Show 1', 'Film 2', 'Show 2']));

    // Down = the rows (the usual hero), Up = the slideshow again.
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(find.byType(HubSpotlight), findsNothing);
    expect(focused(), isNot('home-spotlight-play'));
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(find.byType(HubSpotlight), findsOneWidget);
    expect(focused(), 'home-spotlight-play');
    // Up again = the profiles; Down from them = the slideshow.
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(focused(), 'home profile 0');
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(focused(), 'home-spotlight-play');
  });

  testWidgets(
      'Play / Pause on the pill above the slideshow plays nothing: the card '
      'left in the rows is not what the remote is on', (tester) async {
    final playback = await open(tester,
        on: true,
        pill: TopPillSpec(
            items: (_) => [
                  TvPillItem(
                      id: 'Home',
                      icon: Icons.home,
                      label: 'Home',
                      selected: true,
                      onTap: (_) {}),
                ]));
    expect(focused(), 'home-spotlight-play');
    // Slideshow -> profiles -> the pill.
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(focused(), 'top-pill-Home');
    for (final key in [
      LogicalKeyboardKey.mediaPlayPause,
      LogicalKeyboardKey.mediaPlay,
    ]) {
      await press(tester, key);
      expect(playback.currentChannel, isNull,
          reason: '${key.debugName} started the card under the slideshow');
      expect(find.byType(HubSpotlight), findsOneWidget);
      expect(focused(), 'top-pill-Home');
    }
  });

  // Owner, 2026-12-01: the slideshow on phones too ("Yes and a toggle").
  testWidgets('a phone: the slideshow is the first thing in the page',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, on: true);
    expect(find.byType(HubSpotlight), findsOneWidget);
    final spot = tester.widget<HubSpotlight>(find.byType(HubSpotlight));
    expect(spot.compact, isTrue);
    expect(spot.height, inInclusiveRange(240, 340));
    expect(
        find.ancestor(
            of: find.byType(HubSpotlight),
            matching: find.byType(SingleChildScrollView)),
        findsOneWidget,
        reason: 'it scrolls with the page');
  });

  // Pictures were faded twice per slide change (2026-12-15): Home's own
  // backdrop must stay empty while the slideshow is up, whatever slide shows.
  testWidgets('a slide change draws no picture outside the slideshow',
      (tester) async {
    await open(tester, on: true);
    int outside() => find
        .byType(CachedNetworkImage)
        .evaluate()
        .where((e) => find
            .descendant(
                of: find.byType(HubSpotlight),
                matching: find.byWidget(e.widget))
            .evaluate()
            .isEmpty)
        .length;
    expect(outside(), 0);
    await tester.pump(HubSpotlight.advanceEvery);
    await tester.pump(const Duration(milliseconds: 200));
    expect(outside(), 0, reason: 'Home\'s backdrop built art for a slide');
  });

  testWidgets('off (the default): no slideshow, Home as before',
      (tester) async {
    await open(tester, on: false);
    expect(find.byType(HubSpotlight), findsNothing);
    expect(focused(), isNot('home-spotlight-play'));
  });
}
