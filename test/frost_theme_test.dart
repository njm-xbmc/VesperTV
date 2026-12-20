import 'dart:ui' as ui;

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
import 'package:nox_iptv/services/perf_diagnostics.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/route_observer.dart';
import 'package:nox_iptv/widgets/baked_backdrop.dart';
import 'package:nox_iptv/widgets/deep_blue_backdrop.dart';
import 'package:nox_iptv/widgets/frost_bake.dart';
import 'package:nox_iptv/widgets/frost_glass.dart';
import 'package:nox_iptv/widgets/tv_dialog_option.dart';
import 'package:nox_iptv/widgets/video_tap_layer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Settings > Appearance > Look > Frost theme (utils/frost_look.dart): off
/// keeps today's TV home; on draws the columns, the guide and its blocks
/// on baked glass (one small image per kind, never one per row).
Channel _ch(String id, String name) => Channel(
    id: 'p::$id',
    rawId: id,
    playlistId: 'p',
    name: name,
    group: 'Sports',
    url: 'http://host:80/live/u/pw/$id.ts');

final _channels = [_ch('a', 'One'), _ch('b', 'Two'), _ch('c', 'Three')];

class _Playlist extends PlaylistManager {
  _Playlist(StorageService storage) : super(storage, CatalogDatabase());
  @override
  List<Channel> get channels => _channels;
  @override
  List<M3uGroup> get tvGroups =>
      [M3uGroup(title: 'Sports', playlistId: 'p', channels: _channels)];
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
  final _now = DateTime.now();
  @override
  List<EpgProgram> getPrograms(String channelId) => [
        EpgProgram(
            channelId: channelId,
            title: 'Show $channelId',
            start: _now.subtract(const Duration(minutes: 20)),
            stop: _now.add(const Duration(minutes: 40))),
        EpgProgram(
            channelId: channelId,
            title: 'Next $channelId',
            start: _now.add(const Duration(minutes: 40)),
            stop: _now.add(const Duration(minutes: 100))),
      ];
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

  Future<AppPreferences> pumpHome(WidgetTester tester,
      {required bool frost,
      bool fullVideo = false,
      bool refined = false,
      bool phone = false,
      bool television = true}) async {
    tester.view.physicalSize =
        phone ? const Size(390, 844) : const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({AppConstants.keyShowClock: false});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = television && !phone;
    prefs.guideViewMode = 'timeline';
    prefs.guideFullVideo = fullVideo;
    if (frost) prefs.setFrostTheme(true);
    if (refined) prefs.setRefinedFinish(true);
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
    if (phone) {
      // Opens on the guide page; the groups page is built beside it
      // (IndexedStack).
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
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
      return prefs;
    }
    final tabFocus = Focus.of(tester.element(find.text('TV')));
    await tester.tap(find.text('Sports'));
    await tester.pumpAndSettle();
    tabFocus.requestFocus();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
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
    return prefs;
  }

  // Ruben2020 (Windows, 2026-12-18): the tabs strip a mouse leaves behind
  // drew its icons off centre on a Frost panel (8 + 12 px row padding in a
  // 46 px strip).
  for (final frost in [true, false]) {
    testWidgets(
        'computers: the collapsed tabs strip centres its icons'
        ' (frost $frost)', (tester) async {
      await pumpHome(tester, frost: frost, television: false);
      await tester.tap(find.text('Sports'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('One').first);
      await tester.pumpAndSettle();
      final row = find.byKey(const ValueKey('tab-row-TV'));
      expect(row, findsOneWidget);
      final icon = find.descendant(of: row, matching: find.byType(Icon)).first;
      final strip = tester.getRect(row);
      expect(strip.width, lessThan(60), reason: 'the tabs column collapsed');
      final column = tester.getRect(frost
          ? find.ancestor(of: row, matching: find.byType(FrostGlass)).first
          : row);
      // A squeezed Icon keeps its box centred but paints its glyph from
      // the box's left edge: the icon must get its whole size.
      final size = tester.widget<Icon>(icon).size ??
          IconTheme.of(tester.element(icon)).size!;
      expect(tester.getSize(icon).width, size);
      expect(tester.getCenter(icon).dx, closeTo(column.center.dx, 1));
      expect(tester.takeException(), isNull);
    });
  }

  // Owner (2026-12-18): on a computer the guide's channel search took the
  // whole preview row (mini player gone); now a small box above the
  // programme description, the video stays.
  testWidgets('computers: the guide search is a small box, the video stays',
      (tester) async {
    await pumpHome(tester, frost: false, television: false);
    await tester.tap(find.text('Sports'));
    await tester.pumpAndSettle();
    final previewBefore = find.byType(VideoTapLayer).evaluate().length +
        find.text('Click to watch').evaluate().length;
    await tester.tap(find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Search channels'));
    await tester.pumpAndSettle();
    final field = find.byType(TextField);
    expect(field, findsOneWidget);
    expect(tester.getSize(field).height, lessThan(48));
    expect(
        find.byType(VideoTapLayer).evaluate().length +
            find.text('Click to watch').evaluate().length,
        previewBefore,
        reason: 'the preview box is still there');
    await tester.enterText(field, 'Two');
    await tester.pumpAndSettle();
    // 'One' can still name the focused channel in the info panel.
    expect(find.text('Three'), findsNothing);
    expect(find.text('Two'), findsWidgets);
    expect(tester.takeException(), isNull);
  }, variant: const TargetPlatformVariant({TargetPlatform.windows}));

  test('per profile, off until turned on', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    expect(storage.getFrostTheme(), isFalse);
    await storage.setFrostTheme(true);
    expect(storage.getFrostTheme(), isTrue);
    final prefs = AppPreferences(storage);
    await prefs.init();
    expect(prefs.frostTheme, isTrue);
  });

  testWidgets('off: no frost glass or backdrop anywhere', (tester) async {
    await pumpHome(tester, frost: false);
    expect(find.byType(FrostGlass), findsNothing);
    expect(find.byType(FrostBackdrop), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('on: glass panels, the glow and guide blocks from a few images',
      (tester) async {
    await pumpHome(tester, frost: true);
    expect(find.byType(FrostBackdrop), findsOneWidget);
    expect(find.byType(BakedBackdrop), findsOneWidget,
        reason: 'no wallpaper here: the theme glow, baked');
    final kinds = {
      for (final g in tester.widgetList<FrostGlass>(find.byType(FrostGlass)))
        g.kind
    };
    expect(kinds, containsAll([FrostKind.panel, FrostKind.block]));
    expect(FrostGlass.debugBaked, lessThan(16),
        reason: 'one image per kind and corner size, never one per row');
    expect(tester.takeException(), isNull);
  });

  // Owner, 2026-12-17: "Yes same thing frost over the selected home
  // wallpaper" (phones had none).
  testWidgets('portrait phone: off = no frost, on = the glow + glass panels',
      (tester) async {
    await pumpHome(tester, frost: false, phone: true);
    expect(find.byType(FrostGlass), findsNothing);
    expect(find.byType(FrostBackdrop), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('portrait phone on: the guide page on a glass panel',
      (tester) async {
    await pumpHome(tester, frost: true, phone: true);
    expect(find.byType(FrostBackdrop), findsOneWidget);
    final kinds = {
      for (final g in tester.widgetList<FrostGlass>(find.byType(FrostGlass)))
        g.kind
    };
    expect(kinds, contains(FrostKind.panel));
    // Groups page + guide page, each on its own panel.
    expect(
        tester
            .widgetList<FrostGlass>(find.byType(FrostGlass, skipOffstage: false))
            .where((g) => g.kind == FrostKind.panel && g.bake)
            .length,
        greaterThanOrEqualTo(2));
    expect(tester.takeException(), isNull);
  });

  // El Capitain on 1303 (2026-12-14): a hold menu cost one more TV home
  // build with Frost on (0.25 vs 0.12 per press).
  for (final fullVideo in [false, true]) {
    testWidgets(
        'a hold menu costs no extra TV home build (full video $fullVideo)',
        (tester) async {
      final builds = <bool, int>{};
      for (final frost in [false, true]) {
        await pumpHome(tester, frost: frost, fullVideo: fullVideo);
        final before = PerfDiagnostics.homeBuilds;
        await tester.longPress(find.text('Show a').first);
        await tester.pumpAndSettle();
        expect(find.byType(TvDialogOption), findsWidgets,
            reason: 'the hold menu is open');
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 2));
        builds[frost] = PerfDiagnostics.homeBuilds - before;
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 20));
      }
      expect(builds[true], builds[false], reason: 'TV home builds: $builds');
    });
  }

  testWidgets('over full-screen video: no glow drawn behind the video',
      (tester) async {
    await pumpHome(tester, frost: true, fullVideo: true);
    expect(find.byType(FrostBackdrop), findsNothing,
        reason: "the video's black box covers the whole screen");
    expect(find.byType(FrostGlass), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  group('drawn cheaply', () {
    Future<RenderObject> glass(
        WidgetTester tester, FrostKind kind, double radius, Size size) async {
      await tester.pumpWidget(MediaQuery(
          data: const MediaQueryData(devicePixelRatio: 2),
          child: Center(
              child: SizedBox.fromSize(
                  size: size, child: FrostGlass(kind: kind, radius: radius)))));
      return tester.renderObject(find.descendant(
          of: find.byType(FrostGlass), matching: find.byType(CustomPaint)));
    }

    testWidgets('a TiviMate block and the flat focus: a plain rounded fill',
        (tester) async {
      for (final (kind, color) in const [
        (FrostKind.block, Color(0x14FFFFFF)),
        (FrostKind.blockOnVideo, Color(0x1FFFFFFF)),
        (FrostKind.focusFlat, Color(0xFAFFFFFF)),
      ]) {
        final box = await glass(tester, kind, 5, const Size(300, 58));
        expect(box, paints..rrect(color: color), reason: '$kind');
        expect(box, paintsExactlyCountTimes(#drawImageRect, 0),
            reason: '$kind: no image');
      }
    });

    testWidgets('a panel: its rim from the image, the inside a plain fill',
        (tester) async {
      final box =
          await glass(tester, FrostKind.smoked, 18, const Size(900, 400));
      expect(box, paintsExactlyCountTimes(#drawImageRect, 8),
          reason: 'four corners and four edges, no middle');
      expect(box, paints..rect(color: const Color(0x9E0C0D11)));
    });

    testWidgets('a bubble: three slices of one image at its height',
        (tester) async {
      final box = await glass(tester, FrostKind.bubble, 9, const Size(300, 58));
      expect(box, paintsExactlyCountTimes(#drawImageRect, 3));
    });
  });

  // Prez (2026-12-14): "the bake never on a D-pad step".
  testWidgets('every glass image is baked before the first remote press',
      (tester) async {
    FrostGlass.debugForget();
    await pumpHome(tester, frost: true, refined: true);
    final baked = FrostGlass.debugBaked;
    expect(baked, greaterThan(8), reason: 'the warm list and the bubbles');
    for (final key in [
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowUp,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
      expect(FrostGlass.debugBaked, baked, reason: 'after $key');
    }
    expect(tester.takeException(), isNull);
  });

  group('the backdrop and the still panels as one picture (FrostBake)', () {
    FrostBake bakeOf(WidgetTester tester) => FrostBakeScope.maybeOf(
        tester.element(find.byType(FrostBakedBackdrop)))!;

    List<RenderFrostBakePanel> panels(WidgetTester tester) => tester
        .renderObjectList<RenderFrostBakePanel>(find.byType(FrostBakePanel))
        .where((p) => p.hasSize && !p.size.isEmpty)
        .toList();

    // Past the slide and FrostBake.settle (+ its second look).
    Future<void> settle(WidgetTester tester) async {
      await tester.pumpAndSettle();
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
    }

    Future<ui.Image> shot(WidgetTester tester) async {
      RenderObject? r = tester.renderObject(find.byType(TvHomeScreen));
      while (r != null && r is! RenderRepaintBoundary) {
        r = r.parent;
      }
      final boundary = r! as RenderRepaintBoundary;
      return (await tester.runAsync(() => boundary.toImage()))!;
    }

    testWidgets('baked once still; the panels then draw nothing',
        (tester) async {
      await pumpHome(tester, frost: true);
      await settle(tester);
      final bake = bakeOf(tester);
      expect(bake.ready, isTrue, reason: bake.debugState);
      expect(bake.debugBakes, 1);
      expect(panels(tester), isNotEmpty);
      for (final p in panels(tester)) {
        expect(p.debugBaked, isTrue);
      }
      expect(
          find.descendant(
              of: find.byType(FrostBakedBackdrop),
              matching: find.byType(RawImage)),
          findsNWidgets(2),
          reason: 'the picture, over the hidden live backdrop');
      expect(tester.takeException(), isNull);
    });

    for (final depth in [0, 1, 2]) {
      testWidgets(
          'looks like the live backdrop and panels '
          '(${['tabs', 'groups', 'guide'][depth]})', (tester) async {
        await pumpHome(tester, frost: true);
        for (var i = 0; i < depth; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pumpAndSettle();
        }
        await settle(tester);
        final bake = bakeOf(tester);
        expect(bake.ready, isTrue, reason: bake.debugState);
        final baked = await shot(tester);
        FrostBake.debugLive = true;
        addTearDown(() => FrostBake.debugLive = false);
        bake.debugRefresh();
        await tester.pump();
        expect(panels(tester).every((p) => !p.debugBaked), isTrue);
        final live = await shot(tester);
        final a = (await tester.runAsync(() => baked.toByteData()))!;
        final b = (await tester.runAsync(() => live.toByteData()))!;
        expect(a.lengthInBytes, b.lengthInBytes);
        var worst = 0, differ = 0;
        for (var i = 0; i < a.lengthInBytes; i++) {
          final d = (a.getUint8(i) - b.getUint8(i)).abs();
          if (d > 0) differ++;
          if (d > worst) worst = d;
        }
        expect(worst, lessThanOrEqualTo(2),
            reason: 'depth $depth: $differ bytes differ');
      });
    }

    testWidgets('once made, nothing stays scheduled (no frames, no timer)',
        (tester) async {
      await pumpHome(tester, frost: true);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settle(tester);
      final bake = bakeOf(tester);
      expect(bake.ready, isTrue, reason: bake.debugState);
      expect(bake.debugState, contains('timer=null'));
      expect(tester.binding.hasScheduledFrame, isFalse);
      final bakes = bake.debugBakes;
      // A long rest: no frame asked for, nothing made again.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(seconds: 1));
        expect(tester.binding.hasScheduledFrame, isFalse, reason: 'second $i');
      }
      expect(bake.debugBakes, bakes);
      expect(bake.debugState, contains('timer=null'));
    });

    testWidgets('a remote press in the groups or the guide bakes nothing',
        (tester) async {
      await pumpHome(tester, frost: true);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settle(tester);
      final bake = bakeOf(tester);
      expect(bake.ready, isTrue);
      final bakes = bake.debugBakes, glass = FrostGlass.debugBaked;
      for (final key in [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowUp,
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pump(const Duration(milliseconds: 50));
        expect(bake.ready, isTrue, reason: 'after $key');
      }
      await settle(tester);
      expect(bake.debugBakes, bakes);
      expect(FrostGlass.debugBaked, glass);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a column slide: the live look at once, baked once landed',
        (tester) async {
      await pumpHome(tester, frost: true);
      await settle(tester);
      final bake = bakeOf(tester);
      expect(bake.ready, isTrue);
      final bakes = bake.debugBakes;
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(bake.ready, isFalse, reason: 'the first frame of the slide');
      expect(bake.showing, isFalse);
      // Through the slide, frame by frame: nothing made while it moves.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(bake.debugBakes, bakes);
      }
      await settle(tester);
      expect(bake.debugBakes, bakes + 1);
      expect(bake.ready, isTrue);
      expect(tester.takeException(), isNull);
    });

    Future<void> remadeAfter(WidgetTester tester,
        void Function(AppPreferences prefs) change, String what) async {
      final prefs = await pumpHome(tester, frost: true);
      await settle(tester);
      final bake = bakeOf(tester);
      final bakes = bake.debugBakes;
      expect(bake.ready, isTrue, reason: what);
      change(prefs);
      await tester.pump();
      expect(bake.ready, isFalse, reason: '$what: dropped at once');
      await settle(tester);
      expect(bake.debugBakes, bakes + 1, reason: what);
      expect(bake.ready, isTrue, reason: what);
      expect(tester.takeException(), isNull);
    }

    testWidgets('made again for another palette', (tester) async {
      await remadeAfter(
          tester,
          (prefs) => prefs.setPalette(AppConstants.cyberpunkPalettes
              .firstWhere((p) => p != prefs.palette)),
          'palette');
    });

    testWidgets('made again with Refined finish', (tester) async {
      await remadeAfter(
          tester, (prefs) => prefs.setRefinedFinish(true), 'Refined finish');
    });

    testWidgets('made again for another interface size', (tester) async {
      await remadeAfter(
          tester, (prefs) => prefs.setUiSize('large'), 'interface size');
    });

    testWidgets('made again for a new wallpaper picture', (tester) async {
      await pumpHome(tester, frost: true);
      await settle(tester);
      final bake = bakeOf(tester);
      final bakes = bake.debugBakes;
      final picture = (await tester.runAsync(() async {
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawColor(const Color(0xFF203040), BlendMode.src);
        return recorder.endRecording().toImage(16, 9);
      }))!;
      bake.reportBackdrop(picture, Colors.amber, Colors.purple);
      await tester.pump();
      expect(bake.ready, isFalse);
      await settle(tester);
      expect(bake.debugBakes, bakes + 1);
      expect(bake.ready, isTrue);
    });

    testWidgets('Apple TV, iPhone / iPad and computers: plain panels, no bake',
        (tester) async {
      await pumpHome(tester, frost: true);
      await settle(tester);
      expect(FrostBake.supported, isFalse);
      final bake = bakeOf(tester);
      expect(bake.debugBakes, 0);
      expect(bake.ready, isFalse);
      expect(bake.debugState, contains('enabled=false'));
      expect(panels(tester), isNotEmpty, reason: 'Frost itself stays');
      expect(panels(tester).every((p) => !p.debugBaked), isTrue);
      expect(tester.takeException(), isNull);
    },
        variant: const TargetPlatformVariant({
          TargetPlatform.iOS,
          TargetPlatform.macOS,
          TargetPlatform.windows,
          TargetPlatform.linux,
        }));

    testWidgets('full video: nothing baked', (tester) async {
      await pumpHome(tester, frost: true, fullVideo: true);
      await settle(tester);
      expect(find.byType(FrostBakedBackdrop), findsNothing);
      expect(
          FrostBakeScope.maybeOf(tester.element(find.byType(FrostGlass).first))!
              .debugBakes,
          0);
    });

    testWidgets('a panel moved without notice: drawn live, baked again',
        (tester) async {
      tester.view.physicalSize = const Size(800, 450);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bake = FrostBake();
      var left = 40.0;
      late StateSetter move;
      await tester.pumpWidget(MediaQuery(
        data: const MediaQueryData(size: Size(800, 450)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: FrostBakeScope(
            bake: bake,
            child: StatefulBuilder(builder: (context, setState) {
              move = setState;
              bake.update(enabled: true, signature: 'still');
              return Stack(children: [
                Positioned.fill(
                    child: RepaintBoundary(
                        child: FrostBakedBackdrop(
                            bake: bake,
                            primary: Colors.amber,
                            secondary: Colors.purple))),
                Positioned(
                    left: left,
                    top: 40,
                    width: 300,
                    height: 200,
                    child: const FrostGlass(
                        kind: FrostKind.panel, radius: 18, bake: true)),
              ]);
            }),
          ),
        ),
      ));
      // No AppPreferences here: say what the backdrop shows.
      bake.reportBackdrop(null, Colors.amber, Colors.purple);
      await settle(tester);
      expect(bake.ready, isTrue);
      expect(bake.debugBakes, 1);
      final panel = tester
          .renderObject<RenderFrostBakePanel>(find.byType(FrostBakePanel));
      expect(panel.debugBaked, isTrue);
      // Moved without a new signature.
      move(() => left = 120);
      await tester.pump();
      await tester.pump();
      expect(bake.ready, isFalse, reason: 'the picture goes after that frame');
      expect(panel.debugBaked, isFalse);
      await settle(tester);
      expect(bake.debugBakes, 2);
      expect(bake.ready, isTrue);
      expect(panel.debugBaked, isTrue);
      // Down before the test ends: the panel leaving would ask for a new
      // picture (the TV home disposes its bake first).
      await tester.pumpWidget(const SizedBox());
      bake.dispose();
    });
  });

  // Deep blue (owner, 2026-12-18): the original look on a night sky, never
  // with Frost or OLED black.
  group('Deep blue on the TV home', () {
    Finder sky() =>
        find.byKey(const ValueKey('deep-blue-sky'), skipOffstage: false);

    testWidgets('on: the night sky behind the columns, no Frost glass',
        (tester) async {
      final prefs = await pumpHome(tester, frost: false);
      expect(sky(), findsNothing);
      prefs.setDeepBlue(true);
      await tester.pumpAndSettle();
      expect(sky(), findsOneWidget);
      expect(find.byType(ShootingStars), findsOneWidget);
      expect(find.byType(FrostBakedBackdrop), findsNothing);
      // Frost on: Deep blue goes; off: nothing comes back by itself.
      prefs.setFrostTheme(true);
      await tester.pumpAndSettle();
      expect(sky(), findsNothing);
      expect(prefs.deepBlue, isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('full-video guide: no sky, no shooting stars (the video is '
        'the background)', (tester) async {
      final prefs = await pumpHome(tester, frost: false, fullVideo: true);
      prefs.setDeepBlue(true);
      await tester.pumpAndSettle();
      expect(sky(), findsNothing);
      expect(find.byType(ShootingStars), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
        'tabs and groups: no wash behind a row the remote is not on '
        '(like the guide\'s channel names)', (tester) async {
      int washed() => tester
          .widgetList<Material>(find.byType(Material))
          .where((m) =>
              m.color != null &&
              m.color!.a > 0 &&
              m.color!.a < 0.05 &&
              m.color!.r > 0.9)
          .length;
      final prefs = await pumpHome(tester, frost: false);
      final before = washed();
      expect(before, greaterThan(0), reason: 'the original look washes rows');
      prefs.setDeepBlue(true);
      await tester.pumpAndSettle();
      expect(washed(), 0);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('at rest nothing ticks between shooting stars',
        (tester) async {
      final prefs = await pumpHome(tester, frost: false);
      prefs.setDeepBlue(true);
      await tester.pumpAndSettle();
      // The shortest gap is 10 s: the first 9 s are quiet.
      for (var i = 0; i < 9; i++) {
        await tester.pump(const Duration(seconds: 1));
        expect(tester.binding.hasScheduledFrame, isFalse, reason: 'second $i');
      }
      await tester.pumpWidget(const SizedBox());
    });
  });
}
