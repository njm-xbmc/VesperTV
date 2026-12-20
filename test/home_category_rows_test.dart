// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/m3u_group.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/models/xtream_series.dart';
import 'package:nox_iptv/screens/home_screen.dart';
import 'package:nox_iptv/screens/tv_home_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/home_categories.dart';
import 'package:nox_iptv/services/home_rows.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/sync_merge.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Critical on Discord (2026-12-16): any Movies / TV Shows category on Home
/// as its own row (a provider's "Recordings" series category).
class _DirStorage extends StorageService {
  _DirStorage(this.dir);
  final Directory dir;
  @override
  Future<String> rawCachePath(String name, String ext) async =>
      '${dir.path}/$name.$ext';
  @override
  Future<String?> cacheFilePath(String name) async {
    final f = File('${dir.path}/$name.json');
    return await f.exists() ? f.path : null;
  }

  @override
  Future<void> writeCacheFile(String name, String content) =>
      File('${dir.path}/$name.json').writeAsString(content);

  @override
  Future<String?> readCacheFile(String name) async {
    final f = File('${dir.path}/$name.json');
    return await f.exists() ? f.readAsString() : null;
  }

  @override
  Future<void> deleteCacheFile(String name) async {
    final f = File('${dir.path}/$name.json');
    if (await f.exists()) await f.delete();
  }
}

const _recordings = HomeCategory('p', 'series', 'SERIES | Recordings');
const _films = HomeCategory('p', 'vod', 'MOVIES | New');

/// Home / the TV home with fixed categories and no catalog.
class _Fake extends PlaylistManager {
  _Fake(StorageService storage)
      : _store = storage,
        super(storage, CatalogDatabase());

  final StorageService _store;

  /// The category's titles; empty = the playlist hasn't loaded yet.
  var shows = <XtreamSeries>[];

  static final film = Channel(
      id: 'p::m1',
      rawId: 'm1',
      playlistId: 'p',
      name: 'A film',
      group: 'Films',
      url: 'https://example.com/m1.mp4');

  @override
  List<M3uGroup> get vodGroups => [
        M3uGroup(
            title: 'Films', playlistId: 'p', channels: [film], type: 'vod')
      ];

  @override
  List<Channel> visibleChannels(
          {String? playlistId, String? groupTitle, required String category}) =>
      category == 'vod' ? [film] : const [];

  @override
  String homeCategoriesSig() =>
      '${_store.getHomeCategories().join('|')}:${shows.length}';

  @override
  Future<HomeCategoryTitles?> homeCategoryTitles(HomeCategory category,
          {int limit = 30}) async =>
      shows.isEmpty
          ? null
          : HomeCategoryTitles(category, 'Recordings', series: shows);

  void arrive() {
    shows = [
      XtreamSeries(
          seriesId: 1,
          playlistId: 'p',
          name: 'Evening news',
          categoryId: 'SERIES | Recordings')
    ];
    notifyListeners();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
            'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
            (_) async => const StandardMessageCodec().encodeMessage([null]));
  });

  test('newest first; hidden, gone and switched-off categories have no row',
      () async {
    SharedPreferences.setMockInitialValues({});
    final temp = await Directory.systemTemp.createTemp('vesper_catrows_');
    addTearDown(() => temp.delete(recursive: true));
    final storage = _DirStorage(temp);
    await storage.init();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final catalog = CatalogDatabase(databasePath: '${temp.path}/catalog.db');
    addTearDown(catalog.close);
    final manager = PlaylistManager(storage, catalog);
    addTearDown(manager.dispose);
    final file = File('${temp.path}/p.m3u');
    await file.writeAsString([
      '#EXTM3U',
      '#EXTINF:-1 group-title="MOVIES | New",Old film',
      'http://x/1.mkv',
      '#EXTINF:-1 group-title="SERIES | Recordings",News S01 E01',
      'http://x/2.mkv',
      '',
    ].join('\n'));
    await manager.addPlaylist(PlaylistProfile(
        id: 'p',
        name: 'Home',
        mode: 'm3u',
        m3uUrl: Uri.file(file.path).toString(),
        sortOrder: 0,
        createdAt: DateTime(2026)));
    await manager.loadPlaylist('p');

    // The provider's dates, as an Xtream list carries them.
    await catalog.upsertVodCategory('p', 'MOVIES | New', [
      for (var i = 1; i <= 40; i++)
        Channel(
            id: 'p::xt_vod_$i',
            rawId: 'xt_vod_$i',
            playlistId: 'p',
            name: 'Film $i',
            group: 'MOVIES | New',
            url: 'http://x/$i.mkv',
            onDemand: true,
            addedAt: DateTime(2026, 1, 1).add(Duration(days: i % 41))),
    ]);
    await catalog.upsertSeriesCategory('p', 'SERIES | Recordings', [
      for (final (i, name) in ['Old show', 'New episode', 'Middle'].indexed)
        XtreamSeries(
            seriesId: i + 1,
            playlistId: 'p',
            name: name,
            categoryId: 'SERIES | Recordings',
            addedAt: DateTime(2026, [1, 3, 2][i], 1)),
    ]);

    expect(manager.homeCategories, isEmpty);
    await manager.setCategoryOnHome(_recordings, true);
    await manager.setCategoryOnHome(_films, true);
    await manager.setCategoryOnHome(_films, true);
    expect([for (final c in manager.homeCategories) c.encoded],
        [_recordings.encoded, _films.encoded]);
    expect(manager.categoryOnHome('p', 'vod', 'MOVIES | New'), isTrue);

    final shows = (await manager.homeCategoryTitles(_recordings))!;
    expect(shows.label, 'SERIES | Recordings');
    expect([for (final s in shows.series) s.name],
        ['New episode', 'Middle', 'Old show']);
    final films = (await manager.homeCategoryTitles(_films))!;
    expect(films.channels.length, 30);
    expect(films.channels.first.name, 'Film 40');
    expect(films.channels.last.name, 'Film 11');

    // A category the provider no longer lists: no row, no error.
    const gone = HomeCategory('p', 'series', 'SERIES | Gone');
    expect(await manager.homeCategoryTitles(gone), isNull);
    expect(
        await manager
            .homeCategoryTitles(const HomeCategory('other', 'vod', 'X')),
        isNull);

    // Hidden in the groups column: no row; shown again: the row is back.
    final before = manager.homeCategoriesSig();
    await manager.setGroupHidden('p', 'SERIES | Recordings', true,
        type: 'series');
    expect(manager.homeCategoriesSig(), isNot(before));
    expect(await manager.homeCategoryTitles(_recordings), isNull);
    await manager.setGroupHidden('p', 'SERIES | Recordings', false,
        type: 'series');
    expect(manager.homeCategoriesSig(), before);

    // Another profile has its own choice.
    await storage.setActiveViewerId('kid');
    expect(manager.homeCategories, isEmpty);
    await storage.setActiveViewerId(AppConstants.mainViewerId);

    // The playlist turned off for this profile: no row.
    await manager.setPlaylistShown('p', false);
    expect(await manager.homeCategoryTitles(_recordings), isNull);
    await manager.setPlaylistShown('p', true);

    await manager.setCategoryOnHome(_recordings, false);
    await manager.setCategoryOnHome(_films, false);
    expect(manager.homeCategories, isEmpty);
    expect(storage.getHomeCategories(), isEmpty);
  });

  test('the row sits under the Media Hub rows, also for a saved order', () {
    final fresh = HomeRows.parse(null);
    expect(fresh.order.indexOf(HomeRowKind.iptvRows),
        fresh.order.indexOf(HomeRowKind.hubRows) + 1);
    final saved = HomeRows.parse(['hub_rows', 'games', 'continue']);
    expect(saved.order.take(3),
        [HomeRowKind.hubRows, HomeRowKind.iptvRows, HomeRowKind.games]);
    expect(saved.hidden, isNot(contains(HomeRowKind.iptvRows)));
  });

  test('a sync under another playlist id keeps the choice', () {
    Map<String, Object?> setup(String id, List<String> categories) => {
          AppConstants.keyPlaylists: {
            't': 's',
            'v': '[{"id":"$id","mode":"xtream",'
                '"xtreamServer":"http://p.example","xtreamUsername":"u"}]'
          },
          AppConstants.keyHomeCategories: {'t': 'l', 'v': categories},
        };
    final out = matchSyncPlaylists(
        setup('111', ['111::series::A :: B']), setup('222', const []));
    expect((out[AppConstants.keyHomeCategories] as Map)['v'],
        ['222::series::A :: B']);
    final decoded = HomeCategory.decode('222::series::A :: B')!;
    expect((decoded.playlistId, decoded.type, decoded.title),
        ('222', 'series', 'A :: B'));
    expect(HomeCategory.decode('222::tv::News'), isNull);
    expect(HomeCategory.decode('rubbish'), isNull);
  });

  Future<(StorageService, _Fake)> pump(WidgetTester tester, Widget home,
      {void Function(StorageService storage)? before}) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({AppConstants.keyShowClock: false});
    final storage = StorageService();
    await storage.init();
    before?.call(storage);
    final playlist = _Fake(storage);
    final playback = PlaybackService(storage, playlist);
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = true;
    final viewers = ViewerProfileService(storage, playlist, playback);
    final epg = EpgService(storage);
    await tester.pumpWidget(MultiProvider(providers: [
      Provider<StorageService>.value(value: storage),
      ChangeNotifierProvider<PlaylistManager>.value(value: playlist),
      ChangeNotifierProvider<PlaybackService>.value(value: playback),
      ChangeNotifierProvider<AppPreferences>.value(value: prefs),
      ChangeNotifierProvider<ViewerProfileService>.value(value: viewers),
      ChangeNotifierProvider<EpgService>.value(value: epg),
    ], child: MaterialApp(home: home)));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      playback.dispose();
      viewers.dispose();
      playlist.dispose();
      prefs.dispose();
      epg.dispose();
      await tester.pump();
    });
    return (storage, playlist);
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
  }

  Future<void> holdOk(WidgetTester tester, Finder finder) async {
    Focus.of(tester.element(finder.first)).requestFocus();
    await settle(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
    await settle(tester);
  }

  testWidgets('the row comes when the playlist does; Remove from Home',
      (tester) async {
    final (storage, playlist) = await pump(tester, const HomeScreen(),
        before: (storage) {
      storage.setHomeRows([
        HomeRowKind.iptvRows.id,
        for (final kind in HomeRowKind.values)
          if (kind != HomeRowKind.iptvRows) '-${kind.id}',
      ]);
      storage.setHomeCategories([_recordings.encoded]);
    });
    await settle(tester);
    expect(find.text('Evening news'), findsNothing);
    playlist.arrive();
    await settle(tester);
    expect(find.text('Recordings'), findsWidgets);
    expect(find.text('Evening news'), findsWidgets);

    await holdOk(tester, find.text('Evening news').last);
    expect(find.text('Remove from Home'), findsOneWidget);
    await tester.tap(find.text('Remove from Home'));
    await settle(tester);
    expect(storage.getHomeCategories(), isEmpty);
    expect(find.text('Evening news'), findsNothing);
  });

  testWidgets('hold OK on a Movies category: Show on Home, then Remove',
      (tester) async {
    final (storage, _) = await pump(tester, const TvHomeScreen(),
        before: (storage) =>
            storage.setHomeRows(['-${HomeRowKind.iptvRows.id}']));
    await settle(tester);
    await tester.pump(const Duration(seconds: 16));
    await tester.tap(find.text('Movies').first);
    await settle(tester);

    await holdOk(tester, find.text('Films'));
    await tester.tap(find.text('Show on Home'));
    await settle(tester);
    expect(storage.getHomeCategories(), ['p::vod::Films']);
    // Adding one brings the hidden row back.
    expect(HomeRows.load(storage).hidden,
        isNot(contains(HomeRowKind.iptvRows)));

    await holdOk(tester, find.text('Films'));
    expect(find.text('Show on Home'), findsNothing);
    await tester.tap(find.text('Remove from Home'));
    await settle(tester);
    expect(storage.getHomeCategories(), isEmpty);
  });
}
