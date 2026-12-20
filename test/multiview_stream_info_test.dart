import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/screens/desktop_multiview_screen.dart';
import 'package:nox_iptv/screens/multiview_screen.dart';
import 'package:nox_iptv/screens/settings/settings_catalog.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/stream_meter.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/data_overlay_options.dart';
import 'package:nox_iptv/widgets/data_pool_overlay.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'native_live_zap_test.dart' show ZapController, ZapPlaylist, ZapStorage;

class _VideoPlatform extends VideoPlayerPlatform {
  @override
  Future<void> init() async {}
  @override
  Widget buildView(int textureId) => const SizedBox();
  @override
  Future<void> dispose(int textureId) async {}
}

/// A picture that counts how often it was made (a video view made again =
/// a blink, or a lost native surface).
class _Picture extends StatefulWidget {
  const _Picture();
  static int made = 0;
  @override
  State<_Picture> createState() => _PictureState();
}

class _PictureState extends State<_Picture> {
  @override
  void initState() {
    super.initState();
    _Picture.made++;
  }

  @override
  Widget build(BuildContext context) => const ColoredBox(color: Colors.blue);
}

const _reading = StreamReading(
  downloadBps: 8.2e6,
  meteredMs: 10000,
  totalBytes: 12300000,
  needBps: 6.1e6,
  needSource: StreamNeedSource.measured,
  bufferedMs: 4200,
  rebuffers: 2,
  rebufferMs: 3400,
  video: '1920×1080 · 50 fps · H.264',
);

/// AMD's Discord suggestion (2026-12-06, owner: "This is for a data pool /
/// stream info on a multiview screen"): the Data pool overlay's lines on
/// every Multiview screen.
void main() {
  group('the box on a screen', () {
    test('text size follows the screen: 14 on a big one, 9 on a small one', () {
      expect(MultiviewStreamInfo.fontSizeFor(540), 14);
      expect(MultiviewStreamInfo.fontSizeFor(253), 10.5);
      expect(MultiviewStreamInfo.fontSizeFor(130), 9);
      expect(MultiviewStreamInfo.fontSizeFor(0), 9);
    });

    test('clear of the name bar at the top, the sound badge bottom right', () {
      expect(
          MultiviewStreamInfo.paddingFor(DataOverlayOptions.topLeft).top, 28);
      expect(
          MultiviewStreamInfo.paddingFor(DataOverlayOptions.bottomLeft).bottom,
          6);
      expect(
          MultiviewStreamInfo.paddingFor(DataOverlayOptions.bottomRight).bottom,
          34);
      expect(
          MultiviewStreamInfo.paddingFor(DataOverlayOptions.bottomLeft,
                  bottomInset: MultiviewStreamInfo.barLift)
              .bottom,
          6 + MultiviewStreamInfo.barLift);
    });

    testWidgets(
        'a picture-in-picture screen: in its corner, shrunk to fit, '
        'small text', (tester) async {
      double? fontSize;
      await tester.pumpWidget(MaterialApp(
        home: Center(
          child: SizedBox(
            width: 230,
            height: 130,
            child: MultiviewStreamInfo(
              corner: DataOverlayOptions.bottomRight,
              builder: (size) {
                fontSize = size;
                return DataPoolOverlayPanel(
                    reading: _reading,
                    items: const {
                      ...DataOverlayOptions.defaultItems,
                      DataOverlayOptions.video,
                    },
                    transparency: 50,
                    fontSize: size);
              },
            ),
          ),
        ),
      ));
      expect(fontSize, 9);
      final screen = tester.getRect(find.byType(MultiviewStreamInfo));
      final box = tester.getRect(find.byType(DataPoolOverlayPanel));
      final text = tester.widget<Text>(find.text('Download speed'));
      expect(text.style?.fontSize, 9);
      // Six lines at 9 px don't fit 90 px: scaled down, inside the room.
      expect(box.height, lessThanOrEqualTo(130 - 6 - 34 + 0.01));
      expect(box.right, closeTo(screen.right - 6, 0.5));
      expect(box.bottom, closeTo(screen.bottom - 34, 0.5));
      expect(box.left, greaterThanOrEqualTo(screen.left + 6 - 0.01));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the picture stays when the box comes and goes',
        (tester) async {
      _Picture.made = 0;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      Future<void> show({required bool info}) => tester.pumpWidget(MaterialApp(
            home: SizedBox(
              width: 480,
              height: 270,
              child: MultiviewCellTile(
                focusNode: focus,
                channel: Channel(
                    id: 'p::tsn',
                    rawId: 'tsn',
                    playlistId: 'p',
                    name: 'TSN 1',
                    group: 'Sports',
                    url: 'http://host/1.ts'),
                video: const _Picture(),
                active: true,
                onTap: () {},
                onLongPress: null,
                widthBoost: 1,
                fill: true,
                info: info ? const Text('stream info box') : null,
              ),
            ),
          ));
      await show(info: false);
      await show(info: true);
      expect(find.text('stream info box'), findsOneWidget);
      await show(info: false);
      expect(find.text('stream info box'), findsNothing);
      expect(_Picture.made, 1, reason: 'never made again');
      await tester.pump(const Duration(seconds: 5));
    });
  });

  testWidgets(
      'Android Multiview: OK > Show stream info puts each screen\'s numbers '
      'on it, Hide stream info takes them off', (tester) async {
    final previous = VideoPlayerPlatform.instance;
    VideoPlayerPlatform.instance = _VideoPlatform();
    addTearDown(() => VideoPlayerPlatform.instance = previous);
    var asked = <Object?>[];
    var bytes = 0;
    const stats = MethodChannel('vespertv/stats');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(stats, (call) async {
      if (call.method != 'getStats') return null;
      asked.add((call.arguments as Map?)?['playerId']);
      bytes += 1000000;
      return {
        'nowMs': asked.length * 1000,
        'bytes': bytes,
        'bufferedMs': 4200,
        'width': 1920,
        'height': 1080,
        'frameRate': 50.0,
        'mime': 'video/avc',
        'rebuffers': 1,
        'rebufferMs': 2500,
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(stats, null));
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(
        {AppConstants.keyMultiviewHideTips: true});
    final storage = ZapStorage();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = true;
    expect(prefs.dataOverlayMultiview, isFalse, reason: 'off by default');
    final playlist = ZapPlaylist(storage);
    final playback = PlaybackService(storage, playlist);
    final epg = EpgService(storage);
    final channel = Channel(
        id: 'p::tsn',
        rawId: 'tsn',
        playlistId: 'p',
        name: 'TSN 1',
        group: 'Sports',
        url: 'http://host/live/u/p/1.ts');
    final controller = ZapController();
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        ChangeNotifierProvider.value(value: prefs),
        ChangeNotifierProvider<PlaylistManager>.value(value: playlist),
        ChangeNotifierProvider.value(value: playback),
        ChangeNotifierProvider.value(value: epg),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => MultiviewScreen(
                        handover: (channel: channel, controller: controller)))),
                child: const Text('Open Multiview'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open Multiview'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(DataPoolOverlayPanel), findsNothing);

    // The top bar's button, white while off.
    expect(find.widgetWithText(TextButton, 'Stream info'), findsOneWidget);

    // OK on the screen > Show stream info.
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Hide stream info'), findsNothing);
    await tester.tap(find.text('Show stream info'));
    await tester.pump(const Duration(seconds: 1));
    expect(prefs.dataOverlayMultiview, isTrue);
    expect(storage.getDataOverlayMultiview(), isTrue, reason: 'remembered');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(DataPoolOverlayPanel), findsOneWidget);
    expect(find.text('Download speed'), findsOneWidget);
    expect(find.text('Buffered'), findsOneWidget);
    expect(find.text('4.2 s'), findsOneWidget);
    expect(asked, isNotEmpty);
    expect(asked.toSet(), {55}, reason: 'the screen\'s own player');

    // The box sits on the screen, in the overlay's corner (top left).
    final screen = tester.getRect(find.byType(MultiviewCellTile));
    final box = tester.getRect(find.byType(DataPoolOverlayPanel));
    expect(box.left, closeTo(screen.left + 6, 1));
    expect(box.top, closeTo(screen.top + 28, 1));

    // OK again > Hide stream info.
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Hide stream info'));
    await tester.pump(const Duration(seconds: 1));
    expect(prefs.dataOverlayMultiview, isFalse);
    expect(find.byType(DataPoolOverlayPanel), findsNothing);
    // Off: no more polls each second (Multiview's own Send-log line still
    // asks every 10 s).
    asked = [];
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(asked.length, lessThanOrEqualTo(1),
        reason: 'no box polls while it is off');
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets(
      'Settings > Advanced > Data pool overlay: its own switch; the lines '
      'show when only Multiview\'s is on', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    late List<SettingsCategory> categories;
    Future<List<String>> ids() async {
      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider.value(value: storage),
          ChangeNotifierProvider.value(value: prefs),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(builder: (context) {
              categories =
                  SettingsCatalog(context, refresh: () {}).build().toList();
              return const SizedBox();
            }),
          ),
        ),
      ));
      return [
        for (final c in categories)
          for (final s in c.sections)
            if (s.title == 'Data pool overlay')
              for (final i in s.items) i.id,
      ];
    }

    var rows = await ids();
    expect(
        rows, ['data_overlay', 'data_overlay_multiview', 'stream_dashboard']);
    final toggle = categories
        .expand((c) => c.items)
        .whereType<SettingsToggle>()
        .firstWhere((i) => i.id == 'data_overlay_multiview');
    expect(toggle.value, isFalse);
    toggle.onChanged(true);
    expect(prefs.dataOverlayMultiview, isTrue);
    expect(prefs.dataOverlay, isFalse, reason: 'the player\'s stays off');
    rows = await ids();
    expect(rows, containsAll(['data_overlay_corner', 'data_overlay_download']));
  });

  group('computers / iPhone / Apple TV', () {
    Future<AppPreferences> pump(WidgetTester tester,
        {required bool tv, Size size = const Size(1600, 900)}) async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      await storage.setMultiviewMain(false);
      await storage.setMultiviewQuad(true);
      await storage.setMultiviewHideTips(true);
      await storage.setMultiviewPip(false);
      final playlist = PlaylistManager(storage, CatalogDatabase());
      final prefs = AppPreferences(storage);
      await prefs.init();
      prefs.isTelevision = tv;
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider.value(value: storage),
          ChangeNotifierProvider.value(value: prefs),
          ChangeNotifierProvider<PlaylistManager>.value(value: playlist),
          ChangeNotifierProvider<EpgService>(
              create: (_) => EpgService(storage)),
          ChangeNotifierProvider<PlaybackService>(
              create: (_) => PlaybackService(storage, playlist)),
        ],
        child: const MaterialApp(home: DesktopMultiviewScreen()),
      ));
      await tester.pump();
      return prefs;
    }

    Finder button() => find.widgetWithText(TextButton, 'Stream info');

    for (final tv in [true, false]) {
      testWidgets(
          '${tv ? 'a remote (Apple TV)' : 'a mouse (computers)'}: the top '
          "bar's Stream info turns it on and off", (tester) async {
        final prefs = await pump(tester, tv: tv);
        expect(button(), findsOneWidget);
        expect(find.byIcon(Icons.analytics_outlined), findsOneWidget);
        await tester.tap(button());
        await tester.pump();
        expect(prefs.dataOverlayMultiview, isTrue);
        expect(find.byIcon(Icons.analytics), findsOneWidget,
            reason: 'the button says it is on');
        await tester.tap(button());
        await tester.pump();
        expect(prefs.dataOverlayMultiview, isFalse);
        expect(tester.takeException(), isNull);
        await tester.pump(const Duration(seconds: 5));
      });
    }

    testWidgets(
        'a portrait iPhone: the top bar fits (it slides), Stream info works',
        (tester) async {
      final prefs = await pump(tester, tv: false, size: const Size(390, 844));
      expect(tester.takeException(), isNull, reason: 'no overflow');
      await tester.ensureVisible(button());
      await tester.pump();
      // (The test font's letters are twice as wide as a real font's: the
      // button is wider than the whole strip here, so only its start shows.)
      final rect = tester.getRect(button());
      expect(rect.left, inInclusiveRange(0, 390 - 100));
      await tester.tap(button());
      await tester.pump();
      expect(prefs.dataOverlayMultiview, isTrue);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets(
        'a narrow top bar scrolls: the remote reaches Stream info and it '
        'shows', (tester) async {
      await pump(tester, tv: true, size: const Size(700, 400));
      expect(tester.takeException(), isNull, reason: 'no overflow');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(FocusManager.instance.primaryFocus?.debugLabel,
          'desktop-multiview-header-first');
      bool onInfo() {
        final focused = FocusManager.instance.primaryFocus?.context;
        return focused != null &&
            find
                .descendant(
                    of: find.byElementPredicate((e) => e == focused),
                    matching: find.text('Stream info'))
                .evaluate()
                .isNotEmpty;
      }

      for (var i = 0; i < 6 && !onInfo(); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
      }
      expect(onInfo(), isTrue);
      final rect = tester.getRect(button());
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(700));
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
