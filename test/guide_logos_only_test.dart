import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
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

/// Settings > Appearance > Live TV > Logos only (owner, 2026-12-04: "hide
/// channel names keeping the logos only", "narrower and logo is the way"):
/// the guide shows each channel's logo without its name, the Timeline's
/// channel column narrowed to the logos; a channel without a logo keeps its
/// name.
const _logo = 'https://logos.test/vsport.png';
final _a = Channel(
    id: 'p::a.ca',
    rawId: 'a.ca',
    playlistId: 'p',
    name: 'V Sport UHD',
    group: 'Sports',
    url: 'http://host:80/live/u/pw/21.ts',
    logoUrl: _logo);
final _b = Channel(
    id: 'p::b.ca',
    rawId: 'b.ca',
    playlistId: 'p',
    name: 'BBC One London',
    group: 'Sports',
    url: 'http://host:80/live/u/pw/22.ts');

/// A second playlist's channel: the rows then carry playlist names.
final _other = Channel(
    id: 'q::c.ca',
    rawId: 'c.ca',
    playlistId: 'q',
    name: 'CP24',
    group: 'Sports',
    url: 'http://other:80/live/u/pw/23.ts');

class _Playlist extends PlaylistManager {
  _Playlist(StorageService storage, this._list)
      : super(storage, CatalogDatabase());
  final List<Channel> _list;
  @override
  List<Channel> get channels => _list;
  @override
  List<M3uGroup> get tvGroups =>
      [M3uGroup(title: 'Sports', playlistId: 'p', channels: _list)];
  @override
  List<Channel> visibleChannels(
          {String? playlistId, String? groupTitle, required String category}) =>
      _list;
  @override
  bool isPlaylistEnabled(String playlistId) => true;
  @override
  List<Channel> catchupLiveChannels() => const [];
}

class _Epg extends EpgService {
  _Epg(super.storage);
  @override
  List<EpgProgram> getPrograms(String channelId) => const [];
}

class _Platform extends VideoPlayerPlatform {
  @override
  Future<void> init() async {}
  @override
  Widget buildView(int id) => const SizedBox();
  @override
  Future<void> dispose(int id) async {}
}

Finder get _logoImage => find
    .byWidgetPredicate((w) => w is CachedNetworkImage && w.imageUrl == _logo);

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
      {required bool logosOnly,
      String mode = 'timeline',
      String nameWidth = 'normal',
      bool numbers = true,
      String uiSize = 'normal',
      bool secondPlaylist = false}) async {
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
    prefs.guideViewMode = mode;
    prefs.guideFullVideo = false;
    expect(prefs.guideLogosOnly, isFalse, reason: 'off by default');
    if (logosOnly) prefs.setGuideLogosOnly(true);
    expect(prefs.guideNameWidth, 'normal', reason: 'normal by default');
    prefs.setGuideNameWidth(nameWidth);
    if (!numbers) prefs.setGuideChannelNumbers(false);
    prefs.setUiSize(uiSize);
    final playlist = _Playlist(storage, [_a, _b, if (secondPlaylist) _other]);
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
    return prefs;
  }

  /// The guide's channel column (its search button spans it, less 4 px
  /// each side).
  double column(WidgetTester tester) =>
      tester.getRect(find.bySemanticsLabel('Search channels').first).width + 8;

  testWidgets('Timeline: the logo, bigger, no name; the column narrows',
      (tester) async {
    await pumpHome(tester, logosOnly: true);
    expect(tester.getSize(_logoImage), const Size(84, 42),
        reason: 'two thirds of a 64 px row, twice as wide');
    // No name beside the logo; while it loads (never, in a test) the name
    // stands in its box.
    expect(find.text('V Sport UHD'), findsOneWidget);
    expect(find.descendant(of: _logoImage, matching: find.text('V Sport UHD')),
        findsOneWidget);
    expect(find.text('BBC One London'), findsOneWidget,
        reason: 'no logo: the name stays');
    // Padding 8 + number 26.4 + 10 + logo 84 + 8.
    expect(column(tester), closeTo(136.4, 0.1));
    // A logo that doesn't load shows the name in its place.
    final image = tester.widget<CachedNetworkImage>(_logoImage);
    final fallback =
        image.errorWidget!(tester.element(_logoImage), _logo, Exception('404'));
    expect(fallback, isA<Align>());
    expect(((fallback as Align).child as GuideChannelName).channel, _a);
    expect(tester.takeException(), isNull);
  });

  // 1303 on the owner's Homatics (2026-12-14): back from Media Hub (and Vimu)
  // the Timeline's channel column was blank, the 4K tag still drawn: its
  // posters had pushed the logos out of the image cache and they were
  // loading again, and a loading logo drew nothing. The name stands in.
  testWidgets('Logos only: a logo that never answers shows the name',
      (tester) async {
    for (final mode in ['timeline', 'live']) {
      await pumpHome(tester, logosOnly: true, mode: mode);
      await tester.pump(const Duration(seconds: 30));
      expect(
          find.descendant(of: _logoImage, matching: find.text('V Sport UHD')),
          findsOneWidget,
          reason: '$mode: still loading, the name in the logo\'s place');
      final image = tester.widget<CachedNetworkImage>(_logoImage);
      final ctx = tester.element(_logoImage);
      final loading = image.placeholder!(ctx, _logo);
      final failed = image.errorWidget!(ctx, _logo, Exception('404'));
      if (mode == 'timeline') {
        expect(((loading as Align).child as GuideChannelName).channel, _a);
        expect(((failed as Align).child as GuideChannelName).channel, _a);
      } else {
        expect(((loading as Align).child as Text).data, 'V Sport UHD');
        expect(((failed as Align).child as Text).data, 'V Sport UHD');
      }
      expect(image.fadeInDuration, Duration.zero,
          reason: 'no fade per row while scrolling');
      expect(image.fadeOutDuration, Duration.zero);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the loading name is one line where two do not fit',
      (tester) async {
    for (final (size, lines) in [('compact', false), ('normal', true)]) {
      await pumpHome(tester, logosOnly: true, uiSize: size);
      final name = tester.widget<GuideChannelName>(find.descendant(
          of: _logoImage, matching: find.byType(GuideChannelName)));
      expect(name.twoLines, lines, reason: size);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 30));
    }
  });

  testWidgets('without Logos only a loading logo still shows nothing',
      (tester) async {
    await pumpHome(tester, logosOnly: false, mode: 'live');
    final image = tester.widget<CachedNetworkImage>(_logoImage);
    expect(image.placeholder, isNull, reason: 'the name is beside it already');
    expect(image.fadeInDuration, const Duration(milliseconds: 500));
  });

  // Discord suggestion "Center Channel Logo in Guide" (2026-12-07): a square
  // logo sat at the left of its box, and the box at the left of the column.
  testWidgets('Timeline: the logo sits in the middle of its column',
      (tester) async {
    await pumpHome(tester, logosOnly: true, numbers: false);
    final search =
        tester.getRect(find.bySemanticsLabel('Search channels').first);
    expect(tester.getCenter(_logoImage).dx, closeTo(search.center.dx, 0.1));
    expect(tester.widget<CachedNetworkImage>(_logoImage).alignment,
        Alignment.center);
    expect(tester.takeException(), isNull);
  });

  /// The logo's row: the channel cell of the row's height.
  Rect row(WidgetTester tester, double height) => tester.getRect(find
      .ancestor(
          of: _logoImage,
          matching: find
              .byWidgetPredicate((w) => w is SizedBox && w.height == height))
      .first);

  // GitHub #46: the room for a playlist name was kept on every row, so every
  // logo sat low.
  testWidgets(
      'Timeline: without a playlist name the logo is centred in its row',
      (tester) async {
    await pumpHome(tester, logosOnly: true);
    expect(tester.getSize(_logoImage).height, 42);
    expect(tester.getCenter(_logoImage).dy,
        closeTo(row(tester, 64).center.dy, 0.1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Timeline, Compact UI: the logo is centred, its size unchanged',
      (tester) async {
    await pumpHome(tester, logosOnly: true, uiSize: 'compact');
    expect(tester.getSize(_logoImage).height, 20, reason: '40 - 18 - 2');
    expect(tester.getCenter(_logoImage).dy,
        closeTo(row(tester, 40).center.dy, 0.1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Timeline: under a playlist name the logo keeps the room above',
      (tester) async {
    await pumpHome(tester, logosOnly: true, secondPlaylist: true);
    expect(find.text('Playlist'), findsWidgets, reason: 'the rows are tagged');
    // Centred in what is left under the 18 px.
    expect(tester.getCenter(_logoImage).dy,
        closeTo(row(tester, 64).center.dy + 9, 0.1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Timeline, off (the default): names and the usual column',
      (tester) async {
    await pumpHome(tester, logosOnly: false);
    expect(find.text('V Sport UHD'), findsOneWidget);
    expect(find.text('BBC One London'), findsOneWidget);
    expect(tester.getSize(_logoImage), const Size(56, 32));
    expect(column(tester), closeTo(264, 0.1));
  });

  testWidgets("live list: a wider logo, the programme in the name's place",
      (tester) async {
    await pumpHome(tester, logosOnly: true, mode: 'live');
    // No name beside the logo (only in its box while it loads).
    expect(find.text('V Sport UHD'), findsOneWidget);
    expect(find.descendant(of: _logoImage, matching: find.text('V Sport UHD')),
        findsOneWidget);
    expect(find.text('BBC One London'), findsOneWidget);
    final logo = tester.getSize(
        find.ancestor(of: _logoImage, matching: find.byType(SizedBox)).first);
    expect(logo, const Size(80, 40));
    expect(tester.widget<CachedNetworkImage>(_logoImage).alignment,
        Alignment.center);
    // Its programme line (no guide here) in the name's place, the other
    // channel's under its name.
    expect(find.text('No program data'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  // Discord suggestion (owner's photo, 2026-12-04): "EPL | Chelsea vs
  // Liverpool | Dec 5 @ 1..." cut even on two lines.
  testWidgets('Channel name width: Wide and Wider widen the column',
      (tester) async {
    await pumpHome(tester, logosOnly: false, nameWidth: 'wide');
    expect(column(tester), closeTo(343, 0.1), reason: '264 x 1.3');
    expect(find.text('V Sport UHD'), findsOneWidget);
  });

  testWidgets('Channel name width: Wider', (tester) async {
    await pumpHome(tester, logosOnly: false, nameWidth: 'wider');
    expect(column(tester), closeTo(422, 0.1), reason: '264 x 1.6');
  });

  testWidgets('Channel name width: Logos only keeps its narrow column',
      (tester) async {
    await pumpHome(tester, logosOnly: true, nameWidth: 'wider');
    expect(column(tester), closeTo(136.4, 0.1));
  });

  test('guideColumnWidth: never past 45 % of the screen, never narrower', () {
    expect(guideColumnWidth(264, 'normal', 1280), 264);
    expect(guideColumnWidth(264, 'wide', 1280), 343);
    expect(guideColumnWidth(264, 'wider', 1280), 422);
    expect(guideColumnWidth(332, 'wider', 1280), 531);
    // A phone's 160 px column on a 390 px screen: 45 % = 175.5.
    expect(guideColumnWidth(160, 'wider', 390), 176);
    expect(guideColumnWidth(160, 'wide', 300), 160);
    expect(guideColumnWidth(264, 'unknown', 1280), 264);
  });
}
