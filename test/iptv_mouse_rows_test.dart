// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/m3u_group.dart';
import 'package:nox_iptv/models/xtream_series.dart';
import 'package:nox_iptv/screens/tv_home_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/device_memory_service.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/widgets/desktop_row_scroller.dart';
import 'package:nox_iptv/widgets/poster_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Computers: the TV home's Movies / TV Shows rows drag with the mouse and show
/// arrows at both ends, as Media Hub's rows (owner, 2026-12-18). TV boxes keep
/// the plain row.
///
/// (Setup copied from browse_rows_up_after_right_test.dart.) Up / Down between the TV home's Movies rows after walking along a row
/// (2026-12-12). Up / Down land on the card the row was last on (owner,
/// 1276: "Hit down by accident. I click up again to go back where I was"),
/// else on its first card; that first card can have left the lazy list
/// (~13 Rights), when Up did nothing ("BrowseFocus: row 0 not built"): the
/// row goes back to its start first.

class _Storage extends StorageService {
  @override
  Future<void> writeCacheFile(String name, String content) async {}
}

Channel _movie(String id, String name, String group) => Channel(
    id: 'p::$id',
    rawId: id,
    playlistId: 'p',
    name: name,
    group: group,
    url: 'https://example.com/$id.mp4',
    onDemand: true);

class _Movies extends PlaylistManager {
  _Movies(StorageService storage) : super(storage, CatalogDatabase());

  final groups = [
    for (final g in ['Action', 'Drama', 'Comedy'])
      M3uGroup(title: g, playlistId: 'p', channels: [
        for (var i = 0; i < 26; i++) _movie('$g$i', '$g $i', g),
      ]),
  ];

  @override
  List<M3uGroup> get vodGroups => groups;

  @override
  bool isPlaylistEnabled(String playlistId) => playlistId == 'p';

  @override
  bool canSeeMovie(Channel movie) => true;

  @override
  Future<Map<String, XtreamSeries>> seriesByIds(List<String> ids) async =>
      const {};
}

class _NoGuide extends EpgService {
  _NoGuide(super.storage);

  @override
  List<EpgProgram> getPrograms(String channelId) => [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
            'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
            (_) async => const StandardMessageCodec().encodeMessage([null]));
  });

  Future<void> open(WidgetTester tester, {required bool tv}) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({AppConstants.keyShowClock: false});
    final storage = _Storage();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = tv;
    prefs.keepGroupsOpen = true;
    prefs.setHideWhatsNew(true);
    final playlist = _Movies(storage);
    final playback = PlaybackService(storage, playlist);
    final epg = _NoGuide(storage);
    final viewers = ViewerProfileService(storage, playlist, playback);
    await tester.pumpWidget(MultiProvider(providers: [
      Provider<StorageService>.value(value: storage),
      ChangeNotifierProvider.value(value: prefs),
      ChangeNotifierProvider<PlaylistManager>.value(value: playlist),
      ChangeNotifierProvider.value(value: playback),
      ChangeNotifierProvider<EpgService>.value(value: epg),
      ChangeNotifierProvider.value(value: viewers),
    ], child: const MaterialApp(home: TvHomeScreen(initialTab: 'Movies'))));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      playback.dispose();
      viewers.dispose();
      playlist.dispose();
      prefs.dispose();
      epg.dispose();
      await tester.pump();
    });
  }

  ScrollPosition rowOf(WidgetTester tester, Finder scroller) => tester
      .state<ScrollableState>(find
          .descendant(of: scroller, matching: find.byType(Scrollable))
          .first)
      .position;

  testWidgets('computers: a mouse drag scrolls a row, arrows page it',
      variant: const TargetPlatformVariant({TargetPlatform.windows}),
      (tester) async {
    await open(tester, tv: false);
    final scroller = find.byType(DesktopRowScroller).first;
    expect(scroller, findsOneWidget);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 1));
    addTearDown(mouse.removePointer);

    // Drag a row by a poster.
    final card =
        find.descendant(of: scroller, matching: find.byType(PosterCard)).at(1);
    final from = tester.getCenter(card);
    await mouse.moveTo(from);
    await tester.pump();
    await mouse.down(from);
    for (var moved = 0; moved < 300; moved += 10) {
      await mouse.moveBy(const Offset(-10, 0));
      await tester.pump();
    }
    await mouse.up();
    await tester.pumpAndSettle();
    expect(rowOf(tester, scroller).pixels, greaterThan(250));

    // Hover: the arrow back appears and pages the row back to its start.
    await mouse.moveTo(tester.getCenter(card));
    await tester.pumpAndSettle();
    final back = find.descendant(
        of: scroller, matching: find.byIcon(Icons.chevron_left_rounded));
    expect(back, findsOneWidget);
    for (var i = 0; i < 3 && rowOf(tester, scroller).pixels > 0; i++) {
      final at = tester.getCenter(back);
      await mouse.moveTo(at);
      await tester.pump();
      await mouse.down(at);
      await tester.pump();
      await mouse.up();
      await tester.pumpAndSettle();
    }
    expect(rowOf(tester, scroller).pixels, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TV boxes: the plain row, no mouse scroller', (tester) async {
    DeviceTypeService.television = true;
    addTearDown(() => DeviceTypeService.television = false);
    await open(tester, tv: true);
    expect(find.byType(PosterCard), findsWidgets);
    expect(find.byType(DesktopRowScroller), findsNothing);
  });
}
