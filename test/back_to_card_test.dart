// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/m3u_group.dart';
import 'package:nox_iptv/models/xtream_series.dart';
import 'package:nox_iptv/screens/group_catalog_screen.dart';
import 'package:nox_iptv/screens/movie_detail_screen.dart';
import 'package:nox_iptv/screens/series_detail_screen.dart';
import 'package:nox_iptv/screens/tv_home_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/app_update_service.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/launch_update.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/route_observer.dart';
import 'package:nox_iptv/widgets/poster_card.dart';
import 'package:nox_iptv/widgets/tv_text_field_gate.dart';
import 'package:nox_iptv/widgets/update_prompt.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Back from a title page = the card it was opened from, on screen (owner's
/// box, 2026-12-13: the third movie's page, Back landed on the row's first
/// card, scrolled off the screen).

final _movies = [
  for (var i = 1; i <= 26; i++)
    Channel(
        id: 'p::xt_vod_$i',
        rawId: 'xt_vod_$i',
        playlistId: 'p',
        name: 'Film $i',
        group: 'Action',
        onDemand: true,
        url: 'http://host/movie/u/pw/$i.mkv'),
];
final _shows = [
  for (var i = 1; i <= 26; i++)
    XtreamSeries(
        seriesId: i, playlistId: 'p', name: 'Show $i', categoryId: '3'),
];

class _Catalog extends CatalogDatabase {
  @override
  Future<List<Channel>> getVodCategory(String playlistId, String categoryName,
          {int? limit, String? orderBy}) async =>
      _movies;
}

class _Playlist extends PlaylistManager {
  _Playlist(StorageService storage) : super(storage, _Catalog());

  List<Channel> shown = _movies;

  void show(List<Channel> movies) {
    shown = movies;
    notifyListeners();
  }

  @override
  bool get hasCatalogDb => true;
  @override
  Future<List<Channel>> searchVisibleVod(String query, List<String> playlistIds,
          {int limit = 200, bool? hiddenGroups}) async =>
      _movies;
  @override
  Future<List<XtreamSeries>> searchVisibleSeries(
          String query, List<String> playlistIds,
          {int limit = 200, bool? hiddenGroups}) async =>
      _shows;
  @override
  List<M3uGroup> get vodGroups => [
        for (final g in ['Action', 'Drama'])
          M3uGroup(title: g, playlistId: 'p', channels: shown)
      ];
  @override
  List<M3uGroup> get seriesGroups => [
        for (final g in ['Action', 'Drama'])
          M3uGroup(title: g, playlistId: 'p', channels: _movies)
      ];
  @override
  List<XtreamSeries> visibleSeries(
          {String? playlistId, String? categoryName}) =>
      _shows;
  @override
  Future<void> ensureCategoriesLoaded(
      String playlistId, Iterable<String> categoryNames, String tabCategory,
      {bool gentle = false}) async {}
  @override
  Future<void> ensureFavoriteCatalogLoaded() async {}
  @override
  List<Channel> get favoriteMovies => shown;
  @override
  List<XtreamSeries> get favoriteSeries => _shows;
  @override
  bool isPlaylistEnabled(String playlistId) => true;
  @override
  bool canSeeMovie(Channel movie) => true;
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
    final previous = VideoPlayerPlatform.instance;
    VideoPlayerPlatform.instance = _Platform();
    addTearDown(() => VideoPlayerPlatform.instance = previous);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
            'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
            (_) async => const StandardMessageCodec().encodeMessage([null]));
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey k) async {
    await tester.sendKeyEvent(k);
    await settle(tester);
  }

  Future<_Playlist> pump(WidgetTester tester, {Widget? page}) async {
    tester.view.physicalSize = const Size(960, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({AppConstants.keyShowClock: false});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = true;
    prefs.guideViewMode = 'list';
    prefs.setMainTabs('pill');
    prefs.hideWhatsNew = true;
    prefs.setShowFavouritesTab(true);
    final playlist = _Playlist(storage);
    final playback = PlaybackService(storage, playlist);
    final epg = EpgService(storage);
    final viewers = ViewerProfileService(storage, playlist, playback);
    await tester.pumpWidget(MultiProvider(
        providers: [
          Provider.value(value: storage),
          Provider<CatalogDatabase>.value(value: _Catalog()),
          ChangeNotifierProvider.value(value: prefs),
          ChangeNotifierProvider<PlaylistManager>.value(value: playlist),
          ChangeNotifierProvider.value(value: playback),
          ChangeNotifierProvider<EpgService>.value(value: epg),
          ChangeNotifierProvider.value(value: viewers),
          ChangeNotifierProvider(create: (_) => ArchiveService(storage)),
        ],
        child: MaterialApp(
            navigatorObservers: [appRouteObserver],
            home: page ?? const TvHomeScreen())));
    await settle(tester);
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
    return playlist;
  }

  Future<void> onTab(WidgetTester tester, String tab) async {
    await tester.tap(find.text('On Demand'));
    await settle(tester);
    await tester.tap(find.text(tab).last);
    await settle(tester);
  }

  String? onCard() => FocusManager.instance.primaryFocus?.context
      ?.findAncestorWidgetOfExactType<PosterCard>()
      ?.title;

  /// The focused card is inside the screen.
  void expectShown(WidgetTester tester) {
    final box = FocusManager.instance.primaryFocus!.rect;
    expect(box.left, greaterThanOrEqualTo(-1));
    expect(box.right, lessThanOrEqualTo(961));
    expect(box.top, greaterThanOrEqualTo(-1));
  }

  Finder card(String title) =>
      find.byWidgetPredicate((w) => w is PosterCard && w.title == title,
          skipOffstage: true);

  /// From the row's first card [steps] along, its page, Back.
  Future<String> openAndBack(WidgetTester tester, int steps,
      {void Function()? meanwhile}) async {
    for (var i = 0; i < steps; i++) {
      await key(tester, LogicalKeyboardKey.arrowRight);
    }
    final opened = onCard()!;
    await key(tester, LogicalKeyboardKey.select);
    expect(
        find.byType(MovieDetailScreen).evaluate().isNotEmpty ||
            find.byType(SeriesDetailScreen).evaluate().isNotEmpty,
        isTrue,
        reason: 'the page of $opened');
    meanwhile?.call();
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(MovieDetailScreen), findsNothing);
    expect(find.byType(SeriesDetailScreen), findsNothing);
    return opened;
  }

  Future<void> focusFirst(WidgetTester tester, String title,
      {int row = 0}) async {
    Focus.of(tester.element(find
            .descendant(
                of: card(title).at(row), matching: find.byType(AnimatedScale))
            .first))
        .requestFocus();
    await settle(tester);
    expect(onCard(), title);
  }

  for (final (tab, first) in [
    ('Movies', 'Film 1'),
    ('Series', 'Show 1'),
    ('Favourites', 'Film 1')
  ]) {
    for (final steps in [2, 15]) {
      testWidgets('$tab: $steps cards along, its page, Back = that card',
          (tester) async {
        await pump(tester);
        await onTab(tester, tab);
        await focusFirst(tester, first);
        final opened = await openAndBack(tester, steps);
        expect(opened, isNot(first));
        expect(onCard(), opened);
        expectShown(tester);
        // Not stuck: the next card, and back.
        await key(tester, LogicalKeyboardKey.arrowRight);
        expect(onCard(), isNot(opened));
        await key(tester, LogicalKeyboardKey.arrowLeft);
        expect(onCard(), opened);
        expect(tester.takeException(), isNull);
      });
    }
  }

  // cillfog (LOG-HT8W49): a new build came out during a movie; on leaving it
  // the update popup opened and the remote stayed on the page behind it.
  testWidgets('an update found behind a movie page: the popup has the remote, '
      'then the card again', (tester) async {
    final found = Completer<UpdateInfo?>();
    LaunchUpdate.reset();
    LaunchUpdate.debugCheck = () => found.future;
    addTearDown(() => LaunchUpdate.debugCheck = null);
    await pump(tester);
    await onTab(tester, 'Movies');
    await focusFirst(tester, 'Film 1');
    bool inDialog() =>
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<UpdatePromptDialog>() !=
        null;
    for (var i = 0; i < 2; i++) {
      await key(tester, LogicalKeyboardKey.arrowRight);
    }
    final opened = onCard()!;
    await key(tester, LogicalKeyboardKey.select);
    await tester.pump(const Duration(seconds: 5));
    found.complete(const UpdateInfo(
        version: '9.9.9',
        releaseNotes: '',
        downloadUrl: 'https://example.test/a.apk',
        apkSizeBytes: 1));
    await settle(tester);
    expect(find.byType(UpdatePromptDialog), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(UpdatePromptDialog), findsOneWidget);
    expect(inDialog(), isTrue);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect(inDialog(), isTrue, reason: 'on Later');
    await key(tester, LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(find.byType(UpdatePromptDialog), findsNothing);
    expect(onCard(), opened);
  });

  testWidgets('an update found while the row changed behind the page: the popup, '
      'then its first card', (tester) async {
    final found = Completer<UpdateInfo?>();
    LaunchUpdate.reset();
    LaunchUpdate.debugCheck = () => found.future;
    addTearDown(() => LaunchUpdate.debugCheck = null);
    final playlist = await pump(tester);
    await onTab(tester, 'Movies');
    await focusFirst(tester, 'Film 1');
    bool inDialog() =>
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<UpdatePromptDialog>() !=
        null;
    for (var i = 0; i < 15; i++) {
      await key(tester, LogicalKeyboardKey.arrowRight);
    }
    final opened = onCard()!;
    await key(tester, LogicalKeyboardKey.select);
    playlist.show(_movies.reversed.toList());
    await tester.pump(const Duration(seconds: 5));
    found.complete(const UpdateInfo(
        version: '9.9.9',
        releaseNotes: '',
        downloadUrl: 'https://example.test/a.apk',
        apkSizeBytes: 1));
    await settle(tester);
    expect(find.byType(UpdatePromptDialog), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(UpdatePromptDialog), findsOneWidget);
    expect(inDialog(), isTrue);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect(inDialog(), isTrue, reason: 'on Later');
    await key(tester, LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(find.byType(UpdatePromptDialog), findsNothing);
    expect(opened, 'Film 16');
    expect(onCard(), 'Film 26');
    expectShown(tester);
  });

  testWidgets("the section's search: the result it was opened from",
      (tester) async {
    await pump(tester);
    await onTab(tester, 'Movies');
    await tester.tap(find.byKey(const ValueKey('tv-tab-search')));
    await settle(tester);
    await key(tester, LogicalKeyboardKey.select);
    await tester.enterText(
        find.descendant(
            of: find.byKey(const ValueKey('tv-tab-search-field')),
            matching: find.byType(TextField)),
        'film');
    expect(
        TvTextFieldGate.isEditing(FocusManager.instance.primaryFocus), isTrue);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    expect(onCard(), 'Film 1');
    final opened = await openAndBack(tester, 10);
    expect(opened, 'Film 11');
    expect(onCard(), opened);
    expectShown(tester);
    expect(find.byKey(const ValueKey('tv-tab-search-field')), findsOneWidget,
        reason: 'the search is still open');
  });

  testWidgets('the row changed behind the page: its first card, on screen',
      (tester) async {
    final playlist = await pump(tester);
    await onTab(tester, 'Movies');
    await focusFirst(tester, 'Film 1');
    final opened = await openAndBack(tester, 15,
        meanwhile: () => playlist.show(_movies.reversed.toList()));
    expect(opened, 'Film 16');
    expect(onCard(), 'Film 26');
    expectShown(tester);
  });

  testWidgets('Expand catalog: the title it was opened from', (tester) async {
    await pump(tester,
        page: const GroupCatalogScreen(
            category: 'vod', playlistId: 'p', title: 'Action'));
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(onCard(), isNotNull);
    await key(tester, LogicalKeyboardKey.arrowDown);
    final opened = await openAndBack(tester, 2);
    expect(onCard(), opened);
    expectShown(tester);
  });
}
