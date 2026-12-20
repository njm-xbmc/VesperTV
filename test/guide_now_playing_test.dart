import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:nox_iptv/models/m3u_group.dart';
import 'package:nox_iptv/screens/tv_home_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/real_4k_channels.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/group_colors.dart';
import 'package:nox_iptv/utils/route_observer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

final _a = Channel(
  id: 'p::a.ca',
  rawId: 'a.ca',
  playlistId: 'p',
  name: 'V Sport UHD',
  group: 'Sports',
  url: 'http://host:80/live/u/pw/21.ts',
  logoUrl: 'http://host/logo/a.png',
);
final _b = Channel(
    id: 'q::b.ca',
    rawId: 'b.ca',
    playlistId: 'q',
    name: 'BBC One London',
    group: 'Sports',
    url: 'http://host:80/live/u/pw/22.ts',
    logoUrl: 'http://host/logo/b.png');
final _c = Channel(
    id: 'q::c.ca',
    rawId: 'c.ca',
    playlistId: 'q',
    name: 'CP24',
    group: 'Sports',
    url: 'http://host:80/live/u/pw/23.ts',
    logoUrl: 'http://host/logo/c.png');

final _d = Channel(
    id: 'p::d.ca',
    rawId: 'd.ca',
    playlistId: 'p',
    name: 'Short Channel',
    group: 'Sports',
    url: 'http://host:80/live/u/pw/24.ts');
final _e = Channel(
    id: 'p::e.ca',
    rawId: 'e.ca',
    playlistId: 'p',
    name: 'Tiny Channel',
    group: 'Sports',
    url: 'http://host:80/live/u/pw/25.ts');

const _onNowTitle = 'The Long Evening Match Between Two Old Rivals';
const _nextTitle = 'Highlights';
const _laterTitle = 'Late News';
const _shortTitle = 'Short Show Title';
const _tinyTitle = 'Tiny';

class _Playlist extends PlaylistManager {
  _Playlist(StorageService storage) : super(storage, CatalogDatabase());
  @override
  List<Channel> get channels => [_a, _b, _c, _d, _e];
  @override
  List<M3uGroup> get tvGroups => [
        M3uGroup(
            title: 'Sports', playlistId: 'p', channels: [_a, _b, _c, _d, _e])
      ];
  final _list = [_a, _b, _c, _d, _e];
  @override
  List<Channel> visibleChannels(
          {String? playlistId, String? groupTitle, required String category}) =>
      _list;
  @override
  bool isPlaylistEnabled(String playlistId) => true;
  @override
  List<Channel> catchupLiveChannels() => const [];
}

/// V Sport: a programme on now, then one after it. BBC One: no guide at
/// all (the row's placeholder). CP24: nothing until an hour from now (a
/// hole over now), then a show.
class _Epg extends EpgService {
  _Epg(super.storage);
  final _now = DateTime.now();

  /// Where the narrow blocks start: 5 minutes ago, but never before the
  /// half-hour the guide opens scrolled to. A block starting off the left
  /// edge draws its box from the view's edge (the sticky title), which
  /// leaves less room: for 5 minutes after every :00 and :30 the tag hid
  /// and "a narrow block keeps its title" failed (12:30:29, 2026-12-11).
  late final _narrowStart = () {
    final slot = DateTime(_now.year, _now.month, _now.day, _now.hour,
        _now.minute - _now.minute % 30);
    final fiveAgo = _now.subtract(const Duration(minutes: 5));
    return fiveAgo.isBefore(slot) ? slot : fiveAgo;
  }();
  late final _programmes = <String, List<EpgProgram>>{
    'a.ca': [
      EpgProgram(
          channelId: 'a.ca',
          title: _onNowTitle,
          start: _now.subtract(const Duration(minutes: 20)),
          stop: _now.add(const Duration(minutes: 40))),
      EpgProgram(
          channelId: 'a.ca',
          title: _nextTitle,
          start: _now.add(const Duration(minutes: 40)),
          stop: _now.add(const Duration(minutes: 52))),
    ],
    // 20 minutes (120 px): the tag shrinks beside the title.
    'd.ca': [
      EpgProgram(
          channelId: 'd.ca',
          title: _shortTitle,
          start: _narrowStart,
          stop: _narrowStart.add(const Duration(minutes: 20))),
    ],
    // 10 minutes (60 px): only the title fits.
    'e.ca': [
      EpgProgram(
          channelId: 'e.ca',
          title: _tinyTitle,
          start: _narrowStart,
          stop: _narrowStart.add(const Duration(minutes: 10))),
    ],
    'c.ca': [
      EpgProgram(
          channelId: 'c.ca',
          title: _laterTitle,
          start: _now.add(const Duration(hours: 1)),
          stop: _now.add(const Duration(hours: 2))),
    ],
  };
  @override
  List<EpgProgram> getPrograms(String channelId) =>
      _programmes[channelId] ?? const [];
}

class _Platform extends VideoPlayerPlatform {
  @override
  Future<void> init() async {}
  @override
  Widget buildView(int id) => const SizedBox();
  @override
  Future<void> dispose(int id) async {}
}

/// "Now playing" in the Timeline guide (owner, 2026-12-10): the playing
/// channel's column gets a faint fill (its bar went on 2026-12-11, Kal-el23:
/// "it would look cleaner"); since 2026-12-11 its NOW PLAYING tag sits on
/// that row's programme on now (in the column it ran over Logos only's
/// logo).
class _Playback extends PlaybackService {
  _Playback(super.storage, super.playlist);

  void playing(Channel? c) {
    currentChannel = c;
    notifyListeners();
  }
}

String get _tagText => tr('Now playing').toUpperCase();

void main() {
  setUp(() {
    final previousPlatform = VideoPlayerPlatform.instance;
    VideoPlayerPlatform.instance = _Platform();
    addTearDown(() => VideoPlayerPlatform.instance = previousPlatform);
    addTearDown(() => L10n.code = 'en');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler(
        'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
        (_) async => const StandardMessageCodec().encodeMessage([null]));
    messenger.setMockMethodCallHandler(
        const MethodChannel('vespertv/stats'), (_) async => null);
  });

  Future<_Playback> pumpHome(WidgetTester tester,
      {bool logosOnly = false,
      bool compact = false,
      bool large = false,
      bool fullVideo = false,
      int? transparency,
      Channel? playing,
      String tagColor = '',
      Size size = const Size(1280, 720)}) async {
    tester.view.physicalSize = size;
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
    prefs.guideFullVideo = fullVideo;
    if (transparency != null) prefs.setGuideTransparency(transparency);
    if (logosOnly) prefs.setGuideLogosOnly(true);
    if (compact) prefs.setUiSize('compact');
    if (large) prefs.setUiSize('large');
    if (tagColor.isNotEmpty) prefs.setNowPlayingTagColor(tagColor);
    final playlist = _Playlist(storage);
    final playback = _Playback(storage, playlist);
    playback.currentChannel = playing;
    final epg = _Epg(storage);
    final viewers = ViewerProfileService(storage, playlist, playback);
    await tester.pumpWidget(MultiProvider(
        providers: [
          Provider.value(value: storage),
          ChangeNotifierProvider.value(value: prefs),
          ChangeNotifierProvider<PlaylistManager>.value(value: playlist),
          ChangeNotifierProvider<PlaybackService>.value(value: playback),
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
      playback.currentChannel = null;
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
    return playback;
  }

  Finder tag() => find.text(_tagText);

  /// The programme block (or placeholder) holding [label].
  Finder blockOf(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first;

  /// [f] is drawn inside the block (InkWell) that shows [label].
  bool insideBlock(WidgetTester tester, Finder f, String label) {
    final block = find.ancestor(of: f, matching: find.byType(InkWell)).first;
    if (find
        .descendant(of: block, matching: find.text(label))
        .evaluate()
        .isEmpty) {
      return false;
    }
    final r = tester.getRect(f);
    final b = tester.getRect(block);
    return r.left >= b.left &&
        r.right <= b.right + 0.5 &&
        r.top >= b.top &&
        r.bottom <= b.bottom + 0.5;
  }

  testWidgets('the tag sits on the on-now block of the playing row only',
      (tester) async {
    final playback = await pumpHome(tester, playing: _a);
    expect(tag(), findsOneWidget);
    expect(insideBlock(tester, tag(), _onNowTitle), isTrue);
    expect(find.descendant(of: blockOf(_nextTitle), matching: tag()),
        findsNothing);
    // At the block's right end, centred on it, after the title.
    final t = tester.getRect(tag());
    final b = tester.getRect(blockOf(_onNowTitle));
    expect(b.right - t.right, lessThan(16));
    expect((t.center.dy - b.center.dy).abs(), lessThan(2));
    expect(tester.getRect(find.text(_onNowTitle)).right,
        lessThanOrEqualTo(t.left));

    playback.playing(null);
    await tester.pump();
    expect(tag(), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final layout in ['normal', 'compact', 'large', 'logos', 'full']) {
    testWidgets('no NOW PLAYING in the channel column ($layout)',
        (tester) async {
      await pumpHome(tester,
          playing: _a,
          compact: layout == 'compact',
          large: layout == 'large',
          logosOnly: layout == 'logos',
          fullVideo: layout == 'full');
      // The channel column (its search button spans it).
      final search =
          tester.getRect(find.bySemanticsLabel('Search channels').first);
      expect(tag(), findsOneWidget);
      expect(tester.getRect(tag()).left, greaterThan(search.right + 4));
      expect(insideBlock(tester, tag(), _onNowTitle), isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a row with no guide data: the placeholder wears it',
      (tester) async {
    final playback = await pumpHome(tester, playing: _b);
    expect(tag(), findsOneWidget);
    expect(insideBlock(tester, tag(), 'No program data available'), isTrue);
    expect(tag().evaluate().length, 1);

    // A hole over now: the hole's placeholder.
    playback.playing(_c);
    await tester.pump();
    expect(tag(), findsOneWidget);
    final hole = tester.getRect(
        find.ancestor(of: tag(), matching: find.byType(InkWell)).first);
    final later = tester.getRect(blockOf(_laterTitle));
    expect(hole.right, lessThanOrEqualTo(later.left + 1),
        reason: 'on the hole before the later show, not on the show');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the tag moves with the zap', (tester) async {
    final playback = await pumpHome(tester, playing: _a);
    expect(insideBlock(tester, tag(), _onNowTitle), isTrue);
    playback.playing(_b);
    await tester.pump();
    expect(tag(), findsOneWidget);
    expect(insideBlock(tester, tag(), 'No program data available'), isTrue);
    expect(tester.takeException(), isNull);
  });

  // Owner's Homatics (photo, 2026-12-13): the old channel kept its tag and
  // its column fill after a zap. Not reproduced here: the tree and the
  // pixels move at once, also under a covering page. GuideTagCheck's Send
  // log line tells what the box really does.
  for (final covered in [false, true]) {
    testWidgets('the zap moves the tag, and the log says so (covered=$covered)',
        (tester) async {
      final lines = <String>[];
      final old = debugPrint;
      debugPrint = (m, {wrapWidth}) {
        if (m != null && m.startsWith('GuideTag:')) lines.add(m);
      };
      try {
        final playback = await pumpHome(tester, playing: _a);
        final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
        if (covered) {
          nav.push(MaterialPageRoute<void>(
              builder: (_) => const Material(child: Text('full'))));
          await tester.pumpAndSettle();
        }
        lines.clear();
        playback.playing(_b);
        await tester.pump();
        await tester.pump(const Duration(seconds: 3));
        if (covered) {
          expect(lines, isEmpty, reason: 'nothing on screen to check');
          nav.pop();
          await tester.pumpAndSettle();
          await tester.pump(const Duration(seconds: 3));
        }
        expect(tag(), findsOneWidget);
        expect(insideBlock(tester, tag(), 'No program data available'), isTrue);
        expect(lines, [
          'GuideTag: ok playing=${_b.id} tags=[${_b.id}] columns=[${_b.id}]'
        ]);
        // Same channel notifying again: not another line.
        playback.playing(_b);
        await tester.pump(const Duration(seconds: 3));
        expect(lines, hasLength(1));
        await tester.pump(const Duration(seconds: 8));
      } finally {
        debugPrint = old;
      }
    });
  }

  testWidgets('a row left on the old channel is named as stale',
      (tester) async {
    final playback = await pumpHome(tester, playing: _a);
    final guide = tester.element(find.byType(TvHomeScreen));
    expect(GuideTagCheck.read(guide, _a.id), startsWith('GuideTag: ok'));
    // As if the rows had missed the change to B.
    expect(GuideTagCheck.read(guide, _b.id),
        'GuideTag: STALE playing=${_b.id} tags=[${_a.id}] columns=[${_a.id}]');
    playback.playing(null);
    await tester.pump(const Duration(seconds: 3));
  });

  // Owner, 2026-12-11: "a separate option for the now playing tag".
  testWidgets('the tag wears the theme colour, or its own choice',
      (tester) async {
    await pumpHome(tester, playing: _a);
    Color? colour() => tester.widget<Text>(tag()).style?.color;
    final ctx = tester.element(find.byType(TvHomeScreen));
    expect(colour(), Theme.of(tester.element(tag())).colorScheme.primary,
        reason: 'default');
    final prefs = Provider.of<AppPreferences>(ctx, listen: false);
    prefs.setNowPlayingTagColor('green');
    await tester.pump();
    expect(colour(), GroupColor.of('green'));
    final box = tester.widget<Container>(
        find.byKey(const ValueKey('guide-block-now-playing')));
    expect((box.decoration as BoxDecoration).border!.top.color,
        GroupColor.of('green'));
    // Guide text doesn't change it.
    prefs.setGuideTextColor('red');
    await tester.pump();
    expect(colour(), GroupColor.of('green'));
    prefs.setNowPlayingTagColor('white');
    await tester.pump();
    expect(colour(), Colors.white);
  });

  testWidgets('nothing playing: no tag', (tester) async {
    await pumpHome(tester);
    expect(tag(), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a narrow block keeps its title: the tag shrinks, then hides',
      (tester) async {
    final playback = await pumpHome(tester, playing: _d);
    expect(tag(), findsOneWidget);
    final t = tester.getRect(tag());
    final title = tester.getRect(find.text(_shortTitle));
    expect(title.width, greaterThanOrEqualTo(40));
    expect(title.right, lessThanOrEqualTo(t.left));
    expect(insideBlock(tester, tag(), _shortTitle), isTrue);

    playback.playing(_e);
    await tester.pump();
    expect(tag(), findsNothing, reason: 'too narrow for both: title first');
    expect(find.text(_tinyTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long translation stays inside its block', (tester) async {
    final playback = await pumpHome(tester);
    L10n.code = 'fr';
    expect(_tagText, 'EN COURS DE LECTURE');
    playback.playing(_a);
    await tester.pump();
    expect(insideBlock(tester, tag(), _onNowTitle), isTrue);
    expect(tester.getRect(find.text(_onNowTitle)).right,
        lessThanOrEqualTo(tester.getRect(tag()).left));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Logos only at 960x540: tags never cover a logo', (tester) async {
    addTearDown(() => Real4kChannels.ids.value = const {});
    for (final compact in [false, true]) {
      Real4kChannels.ids.value = {_a.id, _b.id, _c.id};
      await pumpHome(tester,
          logosOnly: true,
          compact: compact,
          playing: _b,
          size: const Size(960, 540));
      final logos = find.byKey(const ValueKey('guide-logo-only'));
      expect(logos, findsWidgets);
      final corner = find.text('4K').evaluate().toList();
      // The playlist names (two playlists in the list).
      final names = [
        ...find.text('p').evaluate(),
        ...find.text('q').evaluate(),
        ...find.text('Playlist').evaluate(),
      ];
      expect(corner, isNotEmpty);
      expect(names, isNotEmpty);
      for (final logo in logos.evaluate()) {
        final l = tester.getRect(find.byWidget(logo.widget));
        for (final t in names) {
          final r = tester.getRect(find.byWidget(t.widget));
          expect(l.overlaps(r), isFalse,
              reason: 'compact=$compact: $r over the logo $l');
        }
        // GitHub #46: a row without a playlist name centres its logo, so
        // the 4K tag may touch the logo's top-right corner, 4 px high at
        // most. The logo never moves for it.
        for (final t in corner) {
          final r = tester.getRect(find.byWidget(t.widget));
          if (!l.overlaps(r)) continue;
          final over = l.intersect(r);
          final reason = 'compact=$compact: $r over the logo $l';
          expect(over.height, lessThanOrEqualTo(4), reason: reason);
          expect(over.top, l.top, reason: reason);
          expect(over.left, greaterThan(l.center.dx), reason: reason);
          expect(l.right - r.right, lessThanOrEqualTo(4), reason: reason);
        }
      }
      // The logos stay where they are when the 4K tags go.
      List<Rect> places() => [
            for (final logo in logos.evaluate())
              tester.getRect(find.byWidget(logo.widget))
          ];
      final tagged = places();
      Real4kChannels.ids.value = const {};
      await tester.pump();
      expect(find.text('4K'), findsNothing);
      expect(places(), tagged, reason: 'compact=$compact');
      // And no NOW PLAYING in the column: the one tag is on a block.
      expect(tag(), findsOneWidget);
      expect(insideBlock(tester, tag(), 'No program data available'), isTrue);
      expect(tester.takeException(), isNull);
    }
  });

  /// The programme block's own box (rounded 6) around [label].
  BoxDecoration boxOf(WidgetTester tester, String label) => tester
      .widgetList<Container>(
          find.ancestor(of: find.text(label), matching: find.byType(Container)))
      .map((c) => c.decoration)
      .whereType<BoxDecoration>()
      .firstWhere((d) => d.borderRadius == BorderRadius.circular(6));

  test('a programme on now keeps a dark box at any guide transparency', () {
    // The original contrast at the default 45 %.
    expect(guideNowFillAlpha(0.55), closeTo(0.45, 1e-9));
    expect(guideNowFillAlpha(1), closeTo(0.45 / 0.55, 1e-9));
    // 100 % used to clear it (0): the box vanished (Kal-el23, 2026-12-11).
    expect(guideNowFillAlpha(0), guideNowFillFloor);
    expect(guideNowFillAlpha(0.2), guideNowFillFloor);
  });

  for (final transparency in [45, 100]) {
    testWidgets('full video at $transparency %: the show on now has its box',
        (tester) async {
      await pumpHome(tester, fullVideo: true, transparency: transparency);
      final now = boxOf(tester, _onNowTitle).color!;
      expect(now.a, greaterThanOrEqualTo(guideNowFillFloor - 1e-6));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the playing channel has no bar on its left edge',
      (tester) async {
    await pumpHome(tester, playing: _a);
    final bars = tester
        .widgetList<DecoratedBox>(find.ancestor(
            of: find.text(_a.name), matching: find.byType(DecoratedBox)))
        .map((d) => d.decoration)
        .whereType<BoxDecoration>()
        .where((d) =>
            d.border is Border &&
            (d.border! as Border).left.width > 0 &&
            (d.border! as Border).top.width == 0);
    expect(bars, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
