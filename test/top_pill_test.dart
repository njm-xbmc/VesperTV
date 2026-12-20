import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/m3u_group.dart';
import 'package:nox_iptv/screens/tv_home_screen.dart';
import 'package:nox_iptv/widgets/tv_top_pill.dart';
import 'package:nox_iptv/services/held_key_swallow.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/route_observer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Settings > Appearance > Look > Main tabs = Top pill (owner, 2026-11-29:
/// "our left tab becomes a top pill style (similar to our bottom one on
/// phone) with all our left tab options sitting at the top"): no tabs
/// column, the pill on top; Down / Up / Back between the pill and the
/// groups; Vesper AI and Exit in its More.
final _full = Channel(
    id: 'p::full.ca',
    rawId: 'full.ca',
    playlistId: 'p',
    name: 'Full channel',
    group: 'Sports',
    url: 'http://host:80/live/u/pw/21.ts');
final _event = Channel(
    id: 'p::event.ca',
    rawId: 'event.ca',
    playlistId: 'p',
    name: 'Event channel 4K',
    group: 'Sports',
    url: 'http://host:80/live/u/pw/22.ts');

class _Playlist extends PlaylistManager {
  _Playlist(StorageService storage) : super(storage, CatalogDatabase());
  @override
  List<Channel> get channels => [_full, _event];
  @override
  List<M3uGroup> get tvGroups => [
        M3uGroup(title: 'Sports', playlistId: 'p', channels: [_full, _event])
      ];
  @override
  List<Channel> visibleChannels(
          {String? playlistId, String? groupTitle, required String category}) =>
      [_full, _event];
  @override
  bool isPlaylistEnabled(String playlistId) => true;
  @override
  List<Channel> catchupLiveChannels() => const [];
}

/// Half-hour programmes around the clock on the full channel; the event
/// channel has one game, 3 to 4 h from now.
class _Epg extends EpgService {
  _Epg(super.storage);
  final Map<String, List<EpgProgram>> _rows = {};

  @override
  List<EpgProgram> getPrograms(String channelId) =>
      _rows.putIfAbsent(channelId, () {
        final now = DateTime.now();
        final hour = DateTime(now.year, now.month, now.day, now.hour);
        if (channelId == 'event.ca') {
          return [
            EpgProgram(
                channelId: channelId,
                title: 'The big game',
                start: hour.add(const Duration(hours: 3)),
                stop: hour.add(const Duration(hours: 4))),
          ];
        }
        final base = hour.subtract(const Duration(hours: 6));
        return [
          for (var i = 0; i < 36; i++)
            EpgProgram(
                channelId: channelId,
                title: 'Show #$i',
                start: base.add(Duration(minutes: 30 * i)),
                stop: base.add(Duration(minutes: 30 * (i + 1)))),
        ];
      });
}

class _Platform extends VideoPlayerPlatform {
  @override
  Future<void> init() async {}
  @override
  Widget buildView(int id) => const SizedBox();
  @override
  Future<void> dispose(int id) async {}
}

void main() {
  setUp(() {
    final previousPlatform = VideoPlayerPlatform.instance;
    VideoPlayerPlatform.instance = _Platform();
    addTearDown(() => VideoPlayerPlatform.instance = previousPlatform);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler(
        'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
        (_) async => const StandardMessageCodec().encodeMessage([null]));
    messenger.setMockMethodCallHandler(
        const MethodChannel('vespertv/stats'), (_) async => null);
  });

  Future<void> pumpHome(WidgetTester tester, {String tabs = 'pill'}) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      AppConstants.keyShowClock: false,
    });
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = true;
    prefs.guideViewMode = 'timeline';
    prefs.guideFullVideo = false;
    prefs.setMainTabs(tabs);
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
    final tabFocus = Focus.of(tester.element(find.text('TV')));
    await tester.tap(find.text('Sports'));
    await tester.pumpAndSettle();
    tabFocus.requestFocus();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 16));
    addTearDown(() async {
      await playback.stop();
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

  Future<void> key(WidgetTester tester, LogicalKeyboardKey k) async {
    await tester.sendKeyEvent(k);
    await tester.pumpAndSettle();
  }

  String focusedScope() {
    final primary = FocusManager.instance.primaryFocus!;
    return FocusScope.of(primary.context!).debugLabel ?? '';
  }

  bool inPill() => focusedScope() == 'tv-tabs';

  testWidgets('top pill: no tabs column, Down / Up / Back with the groups',
      (tester) async {
    await pumpHome(tester);
    expect(find.byType(TvTopPill), findsOneWidget);
    // The tabs column's rows are the pill's slots now; Settings is in More.
    // TV is a main slot; Movies / Series are On Demand's choices (its
    // sub-pill, only while one of them is on screen).
    expect(find.byKey(const ValueKey('top-pill-TV')), findsOneWidget);
    expect(find.byKey(const ValueKey('top-pill-ondemand')), findsOneWidget);
    expect(find.byKey(const ValueKey('top-sub-pill-ondemand:Movies')),
        findsNothing);
    expect(find.byKey(const ValueKey('top-pill-more')), findsOneWidget);
    expect(find.byKey(const ValueKey('top-pill-settings')), findsNothing);
    expect(inPill(), isTrue);

    // Down from the TV slot: into the groups.
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(focusedScope(), 'tv-col1');
    // Left: no column there any more.
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect(focusedScope(), 'tv-col1');
    // Up from the top of the groups: the pill.
    for (var i = 0; i < 4 && !inPill(); i++) {
      await key(tester, LogicalKeyboardKey.arrowUp);
    }
    expect(inPill(), isTrue);

    // Back from the groups: the pill too (as it was the tabs column).
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(focusedScope(), 'tv-col1');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(inPill(), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('top pill: Settings, Update Content, Vesper AI and Exit in More',
      (tester) async {
    await pumpHome(tester);
    expect(find.text('Exit VesperTV'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('top-pill-more')));
    await tester.pumpAndSettle();
    expect(find.text('Exit VesperTV'), findsOneWidget);
    expect(find.text('Vesper AI'), findsOneWidget);
    expect(find.text('Sort groups'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Update Content'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  Future<void> focusMore(WidgetTester tester) async {
    tester
        .widget<InkWell>(find.descendant(
            of: find.byKey(const ValueKey('top-pill-more')),
            matching: find.byType(InkWell)))
        .focusNode!
        .requestFocus();
    await tester.pumpAndSettle();
  }

  // OK is Select on an Android remote, Enter on an Apple TV.
  for (final ok in [LogicalKeyboardKey.select, LogicalKeyboardKey.enter]) {
    testWidgets('top pill: holding ${ok.keyLabel} on More only opens it',
        (tester) async {
      await pumpHome(tester);
      await focusMore(tester);
      await tester.sendKeyDownEvent(ok);
      await tester.pump(const Duration(milliseconds: 400));
      for (var i = 0; i < 6; i++) {
        await tester.sendKeyRepeatEvent(ok);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.sendKeyUpEvent(ok);
      await tester.pumpAndSettle();
      expect(find.text('Exit VesperTV'), findsOneWidget);
      expect(HeldKeySwallow.active, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'top pill: ${ok.keyLabel} held as new presses opens More once, '
        'nothing in it fires', (tester) async {
      await pumpHome(tester);
      await focusMore(tester);
      await tester.sendKeyDownEvent(ok);
      await tester.pump(const Duration(milliseconds: 400));
      // Some remotes repeat a held key as release, press, release...
      for (var i = 0; i < 6; i++) {
        await tester.sendKeyUpEvent(ok);
        await tester.sendKeyDownEvent(ok);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.sendKeyUpEvent(ok);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Exit VesperTV'), findsOneWidget);
      expect(HeldKeySwallow.active, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'top pill: a short ${ok.keyLabel} opens More, the next one picks',
        (tester) async {
      await pumpHome(tester);
      await focusMore(tester);
      await key(tester, ok);
      expect(find.text('Exit VesperTV'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
      // The first row (Settings): the menu closes on a new press.
      await key(tester, ok);
      expect(find.text('Exit VesperTV'), findsNothing);
      expect(tester.takeException(), isNull);
      // Settings opened over the home; leave it for the teardown.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    });
  }

  testWidgets('top pill that slides away: folded below, back on Up',
      (tester) async {
    await pumpHome(tester, tabs: 'pill_auto');
    double pillHeight() => tester
        .getSize(find
            .ancestor(
                of: find.byType(TvTopPill),
                matching: find.byType(AnimatedAlign))
            .first)
        .height;
    expect(pillHeight(), greaterThan(30));
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(focusedScope(), 'tv-col1');
    expect(pillHeight(), 0);
    for (var i = 0; i < 4 && !inPill(); i++) {
      await key(tester, LogicalKeyboardKey.arrowUp);
    }
    expect(inPill(), isTrue);
    expect(pillHeight(), greaterThan(30));
    expect(tester.takeException(), isNull);
  });

  testWidgets('left column (default): no pill', (tester) async {
    await pumpHome(tester, tabs: 'column');
    expect(find.byType(TvTopPill), findsNothing);
    // The tabs column is back, 1.0.75's (owner, 2026-12-10): every option
    // a row, no On Demand, no More.
    expect(find.text('On Demand'), findsNothing);
    expect(find.text('More'), findsNothing);
    expect(find.text('Movies'), findsOneWidget);
    expect(find.text('TV Shows'), findsOneWidget);
    expect(find.text('Update Content'), findsOneWidget);
    expect(find.byKey(const ValueKey('top-pill-more')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
