import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/archive_models.dart';
import 'package:nox_iptv/screens/archive_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/route_observer.dart';
import 'package:nox_iptv/widgets/card_trailer.dart';
import 'package:nox_iptv/widgets/detail_header.dart';
import 'package:nox_iptv/widgets/hd_network_image.dart';
import 'package:nox_iptv/widgets/poster_card.dart';
import 'package:nox_iptv/widgets/wide_card_art.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Kal-el23 (Shield, Bingecat collections, 2026-12-14): the focused card
/// opened wide as a grey box with a film icon. Bingecat sends a guessed
/// MetaHub address (a 404) for a title it has no picture for, and card
/// trailers widened the card whether or not it loaded.
const _source = ArchiveSource(
  manifestUrl: 'https://example.com/manifest.json',
  name: 'Card trailers',
  catalogs: [
    ArchiveCatalog(type: ArchiveType.movie, id: 'popular', name: 'Popular')
  ],
);

class _Rows extends ArchiveService {
  _Rows(super.storage);
  final entries = [
    ArchiveRow(
        source: _source,
        catalog: const ArchiveCatalog(
            type: ArchiveType.movie, id: 'popular', name: 'Popular'),
        items: [
          for (var i = 0; i < 6; i++)
            ArchiveMeta(
                id: 'tt10$i',
                type: ArchiveType.movie,
                name: 'Title $i',
                posterUrl: 'https://img.test/poster$i',
                backgroundUrl: i == 2 ? null : _metahub(i),
                year: '2026')
        ]),
  ];
  @override
  List<ArchiveSource> get enabledSources => [_source];
  @override
  List<ArchiveSource> get sources => [_source];
  @override
  Future<void> open() async {}
  @override
  List<ArchiveRow> rows(ArchiveType type, {bool includeHidden = false}) =>
      entries;
  @override
  bool canSearch(ArchiveType type) => false;
  @override
  bool isFavorite(ArchiveSource source, ArchiveMeta meta) => false;
  @override
  Future<void> loadMore(ArchiveRow row, {bool notify = true}) async {}

  /// The titles whose `/meta/` was asked, and what it answers with (null:
  /// the same address as the list).
  final metaAsked = <String>[];
  final fromMeta = <String, String>{};
  @override
  Future<ArchiveMeta?> meta(ArchiveSource source, ArchiveMeta preview,
      {bool registerIdentities = true}) async {
    metaAsked.add(preview.id);
    return ArchiveMeta(
        id: preview.id,
        type: preview.type,
        name: preview.name,
        backgroundUrl: fromMeta[preview.id] ?? preview.backgroundUrl);
  }
}

class _Video extends VideoPlayerPlatform {
  final created = <String>[];
  final calls = <String>[];
  final events = StreamController<VideoEvent>.broadcast(sync: true);
  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    created.add(options.dataSource.uri!);
    return created.length;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => events.stream;
  @override
  Future<void> dispose(int playerId) async => calls.add('dispose');
  @override
  Future<void> play(int playerId) async => calls.add('play');
  @override
  Future<void> pause(int playerId) async {}
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async =>
      calls.add('volume:$volume');
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Widget buildView(int playerId) => const SizedBox.expand();
}

String _metahub(int i) =>
    'https://images.metahub.space/background/medium/tt10$i/img';

Uri _file(String id) =>
    Uri.parse('https://rr1.googlevideo.com/videoplayback?itag=18&id=$id');

Future<_Rows> _open(WidgetTester tester, {required bool cardTrailers}) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  tester.view.physicalSize = const Size(1280, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final storage = StorageService();
  await storage.init();
  await storage.setCardTrailers(cardTrailers);
  final prefs = AppPreferences(storage);
  await prefs.init();
  addTearDown(prefs.dispose);
  final service = _Rows(storage);
  await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<ArchiveService>.value(value: service),
        ChangeNotifierProvider<AppPreferences>.value(value: prefs),
      ],
      child: MaterialApp(
          navigatorObservers: [appRouteObserver],
          theme: ThemeData.dark(),
          home: const ArchiveScreen())));
  await tester.pump();
  await tester.pump();
  return service;
}

PosterCard _focused(WidgetTester tester) =>
    tester.widget<PosterCard>(find.byWidgetPredicate(
        (w) => w is PosterCard && (w.focusNode?.hasFocus ?? false)));

Future<void> _right(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
  await tester.pump();
  await tester.pump();
}

void main() {
  late _Video video;
  // Every picture asked for, and the ones that answer 404.
  final asked = <String>[];
  final dead = <String>{};

  setUp(() {
    asked.clear();
    dead.clear();
    HubBackdrops.clear();
    WideCardArt.debugLoad = (url) async {
      if (!url.contains('/logo/')) asked.add(url);
      return !dead.contains(url);
    };
    WideCardArt.debugStatus = (url) => dead.contains(url) ? 404 : null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => Directory.systemTemp.path);
    final previous = VideoPlayerPlatform.instance;
    video = _Video();
    VideoPlayerPlatform.instance = video;
    CardTrailer.debugFind = (meta) async => _file(meta.id);
    addTearDown(() {
      VideoPlayerPlatform.instance = previous;
      CardTrailer.debugFind = null;
      HubBackdrops.clear();
      DeadArt.now = DateTime.now;
      WideCardArt.debugLoad = (_) async => true;
      WideCardArt.debugStatus = null;
    });
  });

  // To the first card (Title 0), and [steps] further.
  Future<void> go(WidgetTester tester, [int steps = 0]) async {
    for (var i = 0; i <= steps; i++) {
      await _right(tester);
    }
  }

  Future<void> rest(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pump();
    await tester.pump();
  }

  Future<void> away(WidgetTester tester) async {
    await _right(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
  }

  Future<void> end(WidgetTester tester, _Rows service) async {
    await tester.pumpWidget(const SizedBox());
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await video.events.close();
    service.dispose();
  }

  testWidgets("a 404 backdrop: the add-on's own /meta/ picture instead",
      (tester) async {
    dead.add(_metahub(0));
    final service = await _open(tester, cardTrailers: false);
    service.fromMeta['tt100'] = 'https://img.test/meta0';
    await go(tester);
    await rest(tester);
    expect(asked, [_metahub(0), 'https://img.test/meta0']);
    expect(service.metaAsked, ['tt100']);
    expect(_focused(tester).wideImageUrl, 'https://img.test/meta0');

    // Next focus: the good one at once, nothing dead asked again.
    await away(tester);
    asked.clear();
    await rest(tester);
    expect(asked, ['https://img.test/meta0']);
    expect(service.metaAsked, ['tt100']);
    await end(tester, service);
  });

  testWidgets('a title sent without a backdrop gets the /meta/ one',
      (tester) async {
    final service = await _open(tester, cardTrailers: false);
    service.fromMeta['tt102'] = 'https://img.test/meta2';
    await go(tester, 2);
    await rest(tester);
    expect(_focused(tester).title, 'Title 2');
    expect(_focused(tester).wideImageUrl, 'https://img.test/meta2');
    await end(tester, service);
  });

  testWidgets('nothing loads, no trailers: a poster, and nothing is asked '
      'again for the run', (tester) async {
    dead.add(_metahub(0));
    final service = await _open(tester, cardTrailers: false);
    await go(tester);
    await rest(tester);
    expect(_focused(tester).wideWidth, isNull);
    expect(asked, [_metahub(0)], reason: '/meta/ gave the same address');
    // The page's backdrop behind the rows: the poster, not the dead picture.
    expect(tester.widget<DetailBackdrop>(find.byType(DetailBackdrop)).url,
        'https://img.test/poster0');

    asked.clear();
    service.metaAsked.clear();
    DeadArt.now = () => DateTime.now().add(const Duration(hours: 3));
    await away(tester);
    await rest(tester);
    expect(asked, isEmpty, reason: 'a 404 stays a 404');
    expect(service.metaAsked, isEmpty);
    expect(_focused(tester).wideWidth, isNull);
    await end(tester, service);
  });

  testWidgets('a failure that was not a 404 is tried again later',
      (tester) async {
    dead.add(_metahub(0));
    WideCardArt.debugStatus = (_) => null;
    final service = await _open(tester, cardTrailers: false);
    await go(tester);
    await rest(tester);
    expect(_focused(tester).wideWidth, isNull);
    dead.clear();
    DeadArt.now = () => DateTime.now().add(const Duration(minutes: 11));
    await away(tester);
    await rest(tester);
    expect(_focused(tester).wideImageUrl, _metahub(0));
    await end(tester, service);
  });

  testWidgets('card trailers and no picture: a poster until the trailer '
      'plays, then wide with the same player', (tester) async {
    dead.add(_metahub(0));
    final service = await _open(tester, cardTrailers: true);
    await go(tester);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(_focused(tester).wideWidth, isNull, reason: 'nothing to show yet');
    // The trailer starts at 1.2 s (CardTrailerSlot.widenAfter).
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pump();
    await tester.pump();
    expect(video.created, hasLength(1), reason: 'the hidden video loads');
    expect(_focused(tester).wideWidth, isNull);
    video.events.add(VideoEvent(
        eventType: VideoEventType.initialized,
        duration: const Duration(minutes: 2),
        size: const Size(640, 360)));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    video.events.add(VideoEvent(
        eventType: VideoEventType.isPlayingStateUpdate, isPlaying: true));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(_focused(tester).wideWidth, isNotNull);
    expect(_focused(tester).wideImageUrl, isNull);
    expect(video.created, hasLength(1), reason: 'not started again');
    // Under the video: the whole poster, not a grey box.
    expect(
        find.byWidgetPredicate((w) =>
            w is HdNetworkImage &&
            w.url == 'https://img.test/poster0' &&
            w.fit == BoxFit.contain),
        findsOneWidget);
    await end(tester, service);
  });

  testWidgets('a backdrop that fails in the card itself shows the whole '
      'poster', (tester) async {
    Widget card({required bool wideStyle}) => MaterialApp(
        home: Scaffold(
            body: PosterCard(
                title: 'Steps',
                imageUrl: 'https://img.test/p.jpg',
                wideStyle: wideStyle,
                backdropUrl: wideStyle ? 'https://img.test/b.jpg' : null,
                wideWidth: wideStyle ? null : PosterCard.wideCardWidth,
                wideImageUrl: wideStyle ? null : 'https://img.test/b.jpg',
                onFocusGained: () {},
                onTap: () {})));
    for (final wideStyle in [false, true]) {
      HubBackdrops.clear();
      await tester.pumpWidget(card(wideStyle: wideStyle));
      final art = find.byWidgetPredicate(
          (w) => w is HdNetworkImage && w.url == 'https://img.test/b.jpg');
      final image = tester.widget<HdNetworkImage>(art);
      final fallback = image.errorWidget!(tester.element(art));
      expect(fallback.toString(), contains('_PosterWhole'),
          reason: 'wideStyle=$wideStyle');
      expect(DeadArt.contains('https://img.test/b.jpg'), isTrue);
      // Drawn again, the dead backdrop isn't asked for.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(card(wideStyle: wideStyle));
      expect(art, findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  test('what the Send log says about an address, never the address', () {
    expect(describeArtAddress('/ui/media/x.jpg?t=secret'), 'relative');
    expect(describeArtAddress('//cdn.test/x.jpg'), 'no scheme');
    expect(describeArtAddress('nothing'), 'not a link');
    expect(describeArtAddress('data:image/png;base64,AA'), 'scheme data');
    expect(describeArtAddress('https://a.test/token/pic.avif?k=1'), 'a.test');
  });
}
