// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// Owner's photo, 2026-12-19: Deep blue on a phone showed a black box over
// Home. Home's backdrop laid its dark fade (made for a picture behind the
// text) even with no picture at all; over black it never showed.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/home_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/home_rows.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/widgets/baked_backdrop.dart';
import 'package:nox_iptv/widgets/deep_blue_backdrop.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'native_live_zap_test.dart' show ZapStorage;
import 'wide_guide_back_test.dart' show GuidePlaylist;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> open(WidgetTester tester,
      {required bool deepBlue, bool embedded = false}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final storage = ZapStorage();
    await storage.init();
    await storage.setHomeRows([
      for (final kind in HomeRowKind.values)
        kind == HomeRowKind.recentChannels ? kind.id : '-${kind.id}',
    ]);
    final playlist = GuidePlaylist(storage);
    final playback = PlaybackService(storage, playlist);
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = false;
    if (deepBlue) prefs.setDeepBlue(true);
    final viewers = ViewerProfileService(storage, playlist, playback);
    final epg = EpgService(storage);
    final archive = ArchiveService(storage);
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
    await tester.pumpWidget(MultiProvider(providers: [
      Provider<StorageService>.value(value: storage),
      ChangeNotifierProvider<PlaylistManager>.value(value: playlist),
      ChangeNotifierProvider<PlaybackService>.value(value: playback),
      ChangeNotifierProvider<AppPreferences>.value(value: prefs),
      ChangeNotifierProvider<ViewerProfileService>.value(value: viewers),
      ChangeNotifierProvider<EpgService>.value(value: epg),
      ChangeNotifierProvider<ArchiveService>.value(value: archive),
    ], child: MaterialApp(home: HomeScreen(embedded: embedded))));
    await tester.pumpAndSettle();
  }

  testWidgets('phone, Deep blue: the night sky, no dark fade over it',
      (tester) async {
    await open(tester, deepBlue: true);
    expect(find.byType(DeepBlueBackdrop), findsOneWidget);
    expect(find.byType(BakedBackdrop), findsNothing,
        reason: 'no picture behind Home: nothing to darken');
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone, original look: still nothing laid over black',
      (tester) async {
    await open(tester, deepBlue: false);
    expect(find.byType(DeepBlueBackdrop), findsNothing);
    expect(find.byType(BakedBackdrop), findsNothing);
  });

  // Owner's phone, 2026-12-19: inside the TV home (a phone's Home tab) the
  // page drew a second sky sized to its own box, a darker rectangle with
  // edges behind the header. The TV home's full-screen sky shows through.
  testWidgets('phone Home tab, Deep blue: no second sky, see-through page',
      (tester) async {
    await open(tester, deepBlue: true, embedded: true);
    expect(find.byType(DeepBlueBackdrop), findsNothing);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, Colors.transparent);
  });
}
