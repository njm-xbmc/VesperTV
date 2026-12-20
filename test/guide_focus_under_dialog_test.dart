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

/// User report (Android box, after the sidebar's Exit VesperTV): "VesperTV opens
/// but nothing reacts". A fresh start offers the update again; the prompt
/// opened on Back from the resumed full screen, and the guide's focus restore
/// landed a few frames later on the row under it: every key went to the guide
/// behind the dimmed prompt, which could never be closed. Reproduced on the
/// Android TV emulator (cold start and same-process relaunch alike).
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

  /// The launch update prompt over the guide (its Later button focused).
  Future<NavigatorState> openPrompt(WidgetTester tester) async {
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(showDialog<void>(
        context: nav.context,
        builder: (_) => AlertDialog(
              title: const Text('An update is available'),
              actions: [
                TextButton(
                    autofocus: true,
                    onPressed: () => nav.pop(),
                    child: const Text('Later')),
              ],
            )));
    await tester.pumpAndSettle();
    return nav;
  }

  /// The guide's restore of the playing row, as Back from full screen runs
  /// it; on the box it landed a few frames after the prompt opened (the row
  /// wasn't built yet at the launch).
  Future<void> guideRestore(WidgetTester tester) async {
    final guide = tester.allStates.firstWhere(
        (s) => s.runtimeType.toString() == '_TimelineGuideState') as dynamic;
    expect(guide.restoreFocusToChannel(_b.id), isTrue);
    for (var i = 0; i < 6; i++) {
      // Its row focus waits for a frame (a post-frame callback).
      tester.binding.scheduleFrame();
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
  }

  bool dialogHasFocus() {
    final ctx = FocusManager.instance.primaryFocus?.context;
    if (ctx == null) return false;
    return ctx.findAncestorWidgetOfExactType<AlertDialog>() != null;
  }

  testWidgets('the guide restore never takes the remote from a dialog',
      (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('News'));
    await tester.pumpAndSettle();
    await openPrompt(tester);
    expect(dialogHasFocus(), isTrue);
    await guideRestore(tester);
    expect(dialogHasFocus(), isTrue,
        reason: 'focus went under the dialog: '
            '${FocusManager.instance.primaryFocus}');
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('Later: the held-back restore lands on the playing row',
      (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('News'));
    await tester.pumpAndSettle();
    // The preview plays Bravo (media_kit: the mini player's channel).
    DesktopMiniPlayer.instance.returningFromFullScreen(_b);
    await openPrompt(tester);
    await guideRestore(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('An update is available'), findsNothing);
    expect(focusedRow(), 'b.ca');
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
