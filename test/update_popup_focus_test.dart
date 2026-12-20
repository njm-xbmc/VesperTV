import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/m3u_group.dart';
import 'package:nox_iptv/screens/tv_home_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/app_update_service.dart';
import 'package:nox_iptv/services/launch_update.dart';
import 'package:nox_iptv/widgets/update_prompt.dart';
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
import 'package:video_player_hdr/video_player_hdr.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// An update found while a player covered the TV home: the popup has the
/// remote on the way back, and the guide / list has it again afterwards
/// (cillfog, LOG-HT8W49).
final _all = [
  for (var i = 0; i < 60; i++)
    Channel(
        id: 'p::news$i.ca',
        rawId: 'news$i.ca',
        playlistId: 'p',
        name: 'News $i ${'with a very long channel name ' * 3}',
        group: 'News',
        url: 'http://host:80/live/u/pw/${100 + i}.ts'),
];

/// Far down the group: the way back to it takes a scroll and a few frames.
final _news = _all[40];
final _sports = Channel(
    id: 'p::sports.ca',
    rawId: 'sports.ca',
    playlistId: 'p',
    name: 'Sports channel',
    group: 'Sports',
    url: 'http://host:80/live/u/pw/12.ts');

class _Playlist extends PlaylistManager {
  _Playlist(StorageService storage) : super(storage, CatalogDatabase());

  /// False: the live lists are still loading, as soon after a launch.
  bool loaded = true;
  List<Channel> get news => loaded ? _all : _all.sublist(0, 10);
  void finishLoading() {
    loaded = true;
    notifyListeners();
  }

  @override
  List<Channel> get channels => [..._all, _sports];
  @override
  List<M3uGroup> get tvGroups => [
        M3uGroup(title: 'News', playlistId: 'p', channels: news),
        M3uGroup(title: 'Sports', playlistId: 'p', channels: [_sports]),
      ];
  @override
  List<Channel> visibleChannels(
          {String? playlistId, String? groupTitle, required String category}) =>
      switch (groupTitle) {
        'News' => news,
        'Sports' => [_sports],
        _ => [...news, _sports],
      };
  @override
  bool isPlaylistEnabled(String playlistId) => true;
  @override
  List<Channel> catchupLiveChannels() => const [];
}

/// Half-hour programmes from 30 h ago to 6 h ahead.
class _Epg extends EpgService {
  _Epg(super.storage);
  final Map<String, List<EpgProgram>> _rows = {};

  @override
  List<EpgProgram> getPrograms(String channelId) =>
      _rows.putIfAbsent(channelId, () {
        final now = DateTime.now();
        final base = DateTime(now.year, now.month, now.day, now.hour)
            .subtract(const Duration(hours: 30));
        return [
          for (var i = 0; i < 72; i++)
            EpgProgram(
                channelId: channelId,
                title: '$channelId #$i',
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

class _FakePlayer extends VideoPlayerHdrController {
  _FakePlayer(String url) : super.networkUrl(Uri.parse(url));
  @override
  Future<void> initialize(
      {VideoViewType viewType = VideoViewType.textureView}) async {
    value = value.copyWith(
        isInitialized: true,
        duration: const Duration(minutes: 30),
        size: const Size(1920, 1080));
  }

  @override
  Future<void> play() async => value = value.copyWith(isPlaying: true);
  @override
  Future<void> pause() async => value = value.copyWith(isPlaying: false);
  @override
  Future<void> seekTo(Duration position) async {}
  @override
  int get textureId => 9;
  @override
  bool isVideoTrackSupportAvailable() => false;
  @override
  bool isAudioTrackSupportAvailable() => false;
}

void main() {
  late PlaybackService playback;
  late _Playlist playlist;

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

  Future<void> pumpHome(WidgetTester tester,
      {required String view, Size size = const Size(1280, 720), bool television = true}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      AppConstants.keyShowClock: false,
      AppConstants.keyHideCatchupGroup: true,
    });
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = television;
    prefs.guideViewMode = view;
    prefs.guideFullVideo = false;
    playlist = _Playlist(storage);
    playback = PlaybackService(storage, playlist)
      ..createController = (url, {closedCaptionFile, httpHeaders = const {}}) =>
          _FakePlayer(url);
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
    final tabFocus =
        television ? Focus.of(tester.element(find.text('TV'))) : null;
    // A phone opens on the Favourites page: back to the groups first.
    if (find.text('News').evaluate().isEmpty) {
      await tester.tap(find.byIcon(Icons.arrow_back).first);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('News').first);
    await tester.pumpAndSettle();
    tabFocus?.requestFocus();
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

  bool inDialog() =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<UpdatePromptDialog>() !=
      null;

  for (final view in ['timeline', 'list']) {
    testWidgets('$view: back from full screen, the popup has the remote, then '
        'the channel again', (tester) async {
      final found = Completer<UpdateInfo?>();
    LaunchUpdate.reset();
      LaunchUpdate.debugCheck = () => found.future;
      addTearDown(() => LaunchUpdate.debugCheck = null);
      await pumpHome(tester, view: view);
      await playback.play(_news);
      await tester.pump(const Duration(seconds: 1));
      if (view == 'list') {
        // The playing row on screen, as when it was picked from the list.
        Scrollable.of(tester.element(find.textContaining('News 1 ')))
            .position
            .jumpTo(40 * 83 - 100.0);
        await tester.pumpAndSettle();
      } else {
        // The launch's resumed player over the home, the live lists still
        // loading: the guide gets the channel after Back, with retries.
        (tester.state(find.byType(TvHomeScreen)) as dynamic)
            .guideLayoutBehindPlayer();
        playlist.loaded = false;
      }
      final home = tester.element(find.byType(TvHomeScreen));
      unawaited(Navigator.of(home).push(MaterialPageRoute<void>(
          builder: (_) => const Scaffold(
              body: Focus(autofocus: true, child: Text('player'))))));
      await tester.pumpAndSettle();
      found.complete(const UpdateInfo(
          version: '9.9.9',
          releaseNotes: '',
          downloadUrl: 'https://example.test/a.apk',
          apkSizeBytes: 1));
      await tester.pumpAndSettle();
      expect(find.byType(UpdatePromptDialog), findsNothing);
      await tester.binding.handlePopRoute();
      // Frame by frame, as the box does it.
      for (var i = 0; i < 50; i++) {
        if (i == 15) playlist.finishLoading();
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(UpdatePromptDialog), findsOneWidget);
      expect(inDialog(), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(inDialog(), isTrue, reason: 'on Later');
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(find.byType(UpdatePromptDialog), findsNothing);
      final focused = FocusManager.instance.primaryFocus!;
      expect(
          find.descendant(
              of: find.byElementPredicate((e) => e == focused.context),
              matching: find.textContaining(RegExp('News 40 |news40[.]'))),
          findsWidgets,
          reason: 'on the channel again: ${focused.debugLabel}');
      await playback.stop();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 20));
    });
  }
}
