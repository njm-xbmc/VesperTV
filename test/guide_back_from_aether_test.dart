import 'package:flutter/material.dart';
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/m3u_group.dart';
import 'package:nox_iptv/screens/tv_home_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/desktop_mini_player.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/route_observer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Owner, TestFlight 1278 (Apple TV, ESPN 4K on AetherEngine): Back from
/// full screen opened the groups with Favourites focused, not the guide's
/// row (LOG-CSS4JW: "restore: nothing playing, tabs column"). mpv had let
/// go of the preview's stream for AetherEngine, so nothing played yet when
/// the guide came back; the preview opens the channel again a moment later.
final _a = Channel(
    id: 'p::a.ca',
    rawId: 'a.ca',
    playlistId: 'p',
    name: 'Alpha channel',
    group: 'News',
    url: 'http://host:80/live/u/pw/11.ts');
final _b = Channel(
    id: 'p::b.ca',
    rawId: 'b.ca',
    playlistId: 'p',
    name: 'Bravo channel',
    group: 'News',
    url: 'http://host:80/live/u/pw/12.ts');
final _c = Channel(
    id: 'p::c.ca',
    rawId: 'c.ca',
    playlistId: 'p',
    name: 'Charlie channel',
    group: 'News',
    url: 'http://host:80/live/u/pw/13.ts');
final _all = [_a, _b, _c];

class _Playlist extends PlaylistManager {
  _Playlist(StorageService storage) : super(storage, CatalogDatabase());
  @override
  List<Channel> get channels => _all;
  @override
  List<M3uGroup> get tvGroups =>
      [M3uGroup(title: 'News', playlistId: 'p', channels: _all)];
  @override
  List<Channel> visibleChannels(
          {String? playlistId, String? groupTitle, required String category}) =>
      _all;
  @override
  bool isPlaylistEnabled(String playlistId) => true;
}

class _Epg extends EpgService {
  _Epg(super.storage);
  @override
  List<EpgProgram> getPrograms(String channelId) {
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day, now.hour);
    return [
      for (var i = -2; i < 6; i++)
        EpgProgram(
            channelId: channelId,
            title: '$channelId #$i',
            start: base.add(Duration(minutes: 30 * i)),
            stop: base.add(Duration(minutes: 30 * (i + 1)))),
    ];
  }
}

void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
            'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
            (_) async => const StandardMessageCodec().encodeMessage([null]));
  });
  tearDown(() => DesktopMiniPlayer.instance.clear());

  /// The TV home on the computers' / Apple stack (media_kit), Timeline
  /// guide, the remote on Bravo's row.
  Future<void> pumpHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({AppConstants.keyShowClock: false});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = true;
    prefs.guideViewMode = 'timeline';
    final playlist = _Playlist(storage);
    final playback = PlaybackService(storage, playlist);
    final epg = _Epg(storage);
    final viewers = ViewerProfileService(storage, playlist, playback);
    await tester.pumpWidget(MultiProvider(
        providers: [
          Provider.value(value: storage),
          ChangeNotifierProvider.value(value: prefs),
          ChangeNotifierProvider<PlaylistManager>.value(value: playlist),
          ChangeNotifierProvider.value(value: playback),
          ChangeNotifierProvider<EpgService>.value(value: epg),
          ChangeNotifierProvider.value(value: viewers),
          ChangeNotifierProvider(create: (_) => ArchiveService(storage)),
        ],
        child: MaterialApp(
            navigatorObservers: [appRouteObserver],
            home: const TvHomeScreen())));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 16));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 20));
      playback.dispose();
      viewers.dispose();
      playlist.dispose();
      prefs.dispose();
      epg.dispose();
      await tester.pump();
    });
  }

  /// The guide's row the remote is on: the channel id of the programme
  /// block holding focus, null when focus isn't in the guide.
  String? focusedRow() {
    final ctx = FocusManager.instance.primaryFocus?.context;
    if (ctx == null) return null;
    String? found;
    void visit(Element e) {
      if (found != null) return;
      final w = e.widget;
      if (w is Text) {
        final t = w.data ?? '';
        final m = RegExp(r'^(\w\.ca) #').firstMatch(t);
        if (m != null) found = m.group(1);
      }
      e.visitChildren(visit);
    }

    (ctx as Element).visitChildren(visit);
    return found;
  }

  /// Full screen opened from the guide, then Back. [aether]: AetherEngine
  /// had the stream, nothing plays when the guide shows again.
  Future<void> fullScreenAndBack(WidgetTester tester,
      {required bool aether}) async {
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(nav.push(MaterialPageRoute<void>(
        builder: (_) => const Scaffold(backgroundColor: Colors.black))));
    await tester.pumpAndSettle();
    if (aether) DesktopMiniPlayer.instance.returningFromFullScreen(_b);
    nav.pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  /// The guide shows News (its channels: Alpha, Bravo, Charlie).
  Future<void> openNews(WidgetTester tester) async {
    await tester.tap(find.text('News'));
    await tester.pumpAndSettle();
  }

  testWidgets('Back lands on the channel coming back, not the groups',
      (tester) async {
    await pumpHome(tester);
    await openNews(tester);
    expect(focusedRow(), isNull);
    await fullScreenAndBack(tester, aether: true);
    expect(focusedRow(), 'b.ca',
        reason: 'the guide focuses the channel the preview reopens');
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets(
      'a page opened right after the pop keeps the focus (Vesper Remote\'s '
      'Settings tile, Remote buttons: pop to the home, then push)',
      (tester) async {
    // Favourites (empty) shown: the guide's first restore finds no row and
    // tries again on the next frames, when the new page is already up.
    await pumpHome(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(nav.push(MaterialPageRoute<void>(
        builder: (_) => const Scaffold(backgroundColor: Colors.black))));
    await tester.pumpAndSettle();
    DesktopMiniPlayer.instance.returningFromFullScreen(_b);
    final pageButton = FocusNode(debugLabel: 'page');
    addTearDown(pageButton.dispose);
    // GuideKey.openSection: pops to the home, the home opens the page.
    nav.pop();
    unawaited(nav.push(MaterialPageRoute<void>(
        builder: (_) => Scaffold(
            body: TextButton(
                focusNode: pageButton,
                autofocus: true,
                onPressed: () {},
                child: const Text('Settings page'))))));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(pageButton.hasPrimaryFocus, isTrue,
        reason: 'the guide never takes the focus back under the page');
    expect(focusedRow(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('nothing coming back: no row (the old path, LOG-CSS4JW)',
      (tester) async {
    await pumpHome(tester);
    await openNews(tester);
    await fullScreenAndBack(tester, aether: false);
    expect(focusedRow(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('Android: its own player, the hand-off is never asked',
      (tester) async {
    await pumpHome(tester);
    await openNews(tester);
    await fullScreenAndBack(tester, aether: true);
    expect(focusedRow(), isNull,
        reason: 'only the media_kit stack reads the channel coming back');
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
