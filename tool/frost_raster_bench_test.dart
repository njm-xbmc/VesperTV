// How long the whole TV home takes to draw on the CPU (Skia's software
// rasterizer), Frost off / Frost / Frost + Refined finish, the remote on a
// guide programme (not part of the test suite):
//   flutter test tool/frost_raster_bench_test.dart
// A software rasterizer pays for every pixel drawn, blended and sampled, as
// a weak box's GPU does (the emulator's raster time doesn't show that): a
// proxy for overdraw, not the box's milliseconds. Same scene as
// tool/frost_tv_screens_test.dart.
// A tool run with flutter test, outside test/: the test-only mocks are its own.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/m3u_group.dart';
import 'package:nox_iptv/screens/tv_home_screen.dart';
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

const reps = int.fromEnvironment('REPS', defaultValue: 15);
const fonts = String.fromEnvironment('FONTS',
    defaultValue: 'C:/src/flutter/bin/cache/artifacts/material_fonts');

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File('$fonts/$f').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Channel _ch(String id, String name, String group) => Channel(
    id: 'p::$id',
    rawId: id,
    playlistId: 'p',
    name: name,
    group: group,
    url: 'http://host:80/live/u/pw/$id.ts');

final _channels = [
  _ch('tsn1', 'TSN 1', 'CA | Sports'),
  _ch('sn1', 'Sportsnet ONE', 'CA | Sports'),
  _ch('cnn', 'CNN', 'CA | Sports'),
  _ch('amc', 'AMC', 'CA | Sports'),
  _ch('hbo', 'HBO', 'CA | Sports'),
  _ch('disc', 'Discovery', 'CA | Sports'),
  _ch('tlc', 'TLC', 'CA | Sports'),
  _ch('food', 'Food Network', 'CA | Sports'),
];

final _schedule = <String, List<(int, int, String)>>{
  'tsn1': [
    (-30, 120, 'NHL: Penguins at Canadiens'),
    (120, 180, 'SportsCentre')
  ],
  'sn1': [(-15, 15, 'NBA Tip-Off'), (15, 165, 'NBA: Raptors at Hornets')],
  'cnn': [
    (-45, 15, 'The Situation Room'),
    (15, 75, 'Anderson Cooper 360°'),
    (75, 135, 'CNN NewsNight')
  ],
  'amc': [(-100, 70, 'Dune: Part Two'), (70, 130, 'The Walking Dead')],
  'hbo': [(-40, 20, 'The Last of Us'), (20, 200, 'Oppenheimer')],
  'disc': [(-30, 30, 'Gold Rush'), (30, 90, 'Deadliest Catch')],
  'tlc': [(-10, 50, '90 Day Fiancé'), (50, 110, 'Dr. Pimple Popper')],
  'food': [(-20, 40, 'Chopped'), (40, 100, 'Beat Bobby Flay')],
};

class _Playlist extends PlaylistManager {
  _Playlist(StorageService storage) : super(storage, CatalogDatabase());
  @override
  List<Channel> get channels => _channels;
  @override
  List<M3uGroup> get tvGroups => [
        M3uGroup(title: 'CA | Sports', playlistId: 'p', channels: _channels),
        for (final g in [
          'US | Sports',
          'US | News',
          'US | Entertainment',
          'UK | Sports',
          'Movies 24/7'
        ])
          M3uGroup(
              title: g, playlistId: 'p', channels: _channels.take(3).toList()),
      ];
  @override
  List<Channel> visibleChannels(
          {String? playlistId, String? groupTitle, required String category}) =>
      _channels;
  @override
  bool isPlaylistEnabled(String playlistId) => true;
  @override
  List<Channel> catchupLiveChannels() => const [];
}

class _Epg extends EpgService {
  _Epg(super.storage);
  final DateTime _base = () {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day, n.hour, n.minute);
  }();

  @override
  List<EpgProgram> getPrograms(String channelId) => [
        for (final (from, to, title)
            in _schedule[channelId] ?? const <(int, int, String)>[])
          EpgProgram(
              channelId: channelId,
              title: title,
              description: 'A programme description that runs a line or two.',
              start: _base.add(Duration(minutes: from)),
              stop: _base.add(Duration(minutes: to))),
      ];

  @override
  EpgProgram? getCurrentProgram(String channelId) {
    final now = DateTime.now();
    for (final p in getPrograms(channelId)) {
      if (p.isNowPlaying(now)) return p;
    }
    return null;
  }

  @override
  EpgProgram? getNextProgram(String channelId) {
    final now = DateTime.now();
    for (final p in getPrograms(channelId)) {
      if (p.start.isAfter(now)) return p;
    }
    return null;
  }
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

  final results = <String>[];
  tearDownAll(() => debugPrint('\nRASTER (1920x1080, ms, median / min of $reps):\n${results.join('\n')}'));
  for (final (name, frost, fullVideo, refined) in [
    ('off_columns', false, false, false),
    ('frost_columns', true, false, false),
    ('bubbles_columns', true, false, true),
    ('off_fullvideo', false, true, false),
    ('frost_fullvideo', true, true, false),
    ('bubbles_fullvideo', true, true, true),
  ]) {
    testWidgets('raster: $name', (tester) async {
      await tester.runAsync(() async {
        await _font('MaterialIcons', ['materialicons-regular.otf']);
        await _font('Roboto', [
          'roboto-regular.ttf',
          'roboto-medium.ttf',
          'roboto-bold.ttf',
          'roboto-black.ttf'
        ]);
      });
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 2;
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
      prefs.guideFullVideo = fullVideo;
      prefs.setFrostTheme(frost);
      prefs.setRefinedFinish(refined);
      final playlist = _Playlist(storage);
      final playback = PlaybackService(storage, playlist);
      final epg = _Epg(storage);
      final viewers = ViewerProfileService(storage, playlist, playback);
      final key = GlobalKey();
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
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: ThemeData(fontFamily: 'Roboto'),
                navigatorObservers: [appRouteObserver],
                home: const TvHomeScreen()),
          )));
      await tester.pumpAndSettle();
      final tabFocus = Focus.of(tester.element(find.text('TV')));
      await tester.tap(find.text('CA | Sports'));
      await tester.pumpAndSettle();
      tabFocus.requestFocus();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      // Into the guide, then down to AMC's row (as the screenshots).
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
      }
      await tester.pump(const Duration(milliseconds: 600));
      final times = <int>[];
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        for (var i = 0; i < reps + 2; i++) {
          final sw = Stopwatch()..start();
          final image = await boundary.toImage(pixelRatio: 2);
          // toImage returns before the pixels exist: reading one waits.
          await image.toByteData();
          sw.stop();
          image.dispose();
          if (i >= 2) times.add(sw.elapsedMicroseconds);
        }
      });
      times.sort();
      results.add('$name: ${(times[times.length ~/ 2] / 1000).toStringAsFixed(1)} / '
          '${(times.first / 1000).toStringAsFixed(1)}');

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
}
