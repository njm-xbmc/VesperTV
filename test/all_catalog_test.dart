// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/screens/group_catalog_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/search_title_groups.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/catalog_sort.dart';
import 'package:nox_iptv/widgets/glass_filter_chip.dart';
import 'package:nox_iptv/widgets/poster_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Owner, 2026-12-11: "All doesn't have an expand catalog so a user could
/// filter and see all movies". One user has 247,501 movies: the All catalog
/// reads its titles a page at a time from the catalog database.

Channel _movie(String playlistId, String group, int n, String name,
        {DateTime? released}) =>
    Channel(
        id: '$playlistId::xt_vod_$n',
        rawId: 'xt_vod_$n',
        playlistId: playlistId,
        name: name,
        group: group,
        url: 'http://x/$n.mp4',
        onDemand: true,
        releaseDate: released);

/// An in-memory All catalog: [count] movies, row id = index + 1, every
/// tenth from 1984.
class _PagedCatalog extends CatalogDatabase {
  _PagedCatalog(this.count);
  final int count;
  final pageRequests = <int>[];
  Map<String, List<String>>? groups;

  String nameOf(int key) =>
      key % 10 == 0 ? 'Film $key (1984)' : 'Film $key (2001)';

  @override
  Future<void> setAllCatalogGroups(Map<String, List<String>> groups,
          {List<String>? ids}) async =>
      this.groups = groups;

  @override
  Future<Int32List> allCatalogKeys(
          {required bool series, String? orderBy}) async =>
      Int32List.fromList([
        for (var i = 1; i <= count; i++) orderBy == null ? i : count + 1 - i
      ]);

  @override
  Future<List<Channel?>> vodByKeys(List<int> keys) async {
    pageRequests.add(keys.length);
    return [for (final k in keys) _movie('p', 'G', k, nameOf(k))];
  }

  @override
  Future<({Int32List keys, Uint16List years})> allCatalogYears(
          {required bool series,
          required int? Function(String name) yearOfName}) async =>
      (
        keys: Int32List.fromList([for (var i = 1; i <= count; i++) i]),
        years: Uint16List.fromList(
            [for (var i = 1; i <= count; i++) yearOfName(nameOf(i)) ?? 0]),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Owner's Homatics, box 1265: All's first page crashed the app
  // ("int[] cannot be cast to java.util.List" in sqflite's Java thread):
  // the page's keys were an Int32List view, which the platform channel
  // sends as int[]. The ffi SQLite here takes it, so check the arguments.
  test('page reads send the keys as a plain list (Android sqflite)', () {
    final keys = Int32List.sublistView(Int32List.fromList([9, 3, 7, 1]), 1, 3);
    final args = CatalogDatabase.sqlKeyArgs(keys);
    expect(args, isNot(isA<TypedData>()));
    expect(args, [3, 7]);
  });

  group('the catalog database', () {
    late CatalogDatabase catalog;
    setUp(() async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final temp = await Directory.systemTemp.createTemp('vesper_all_');
      addTearDown(() => temp.delete(recursive: true));
      catalog = CatalogDatabase(databasePath: '${temp.path}/catalog.db');
      addTearDown(catalog.close);
      await catalog.upsertVodCategory('p', 'Action', [
        _movie('p', 'Action', 1, 'Zulu (1964)'),
        _movie('p', 'Action', 2, 'alien'),
        _movie('p', 'Action', 3, 'Heat', released: DateTime(1995, 12, 15)),
      ]);
      await catalog.upsertVodCategory('p', 'Hidden', [
        _movie('p', 'Hidden', 4, 'Secret'),
      ]);
      await catalog.upsertVodCategory('q', 'Drama', [
        _movie('q', 'Drama', 5, 'Brazil [1985]'),
      ]);
      await catalog.setAllCatalogGroups({
        'p': ['Action'],
        'q': ['Drama'],
      });
    });

    Future<List<String>> namesIn(CatalogSort sort) async {
      final keys =
          await catalog.allCatalogKeys(series: false, orderBy: sort.orderBy);
      return [for (final c in await catalog.vodByKeys(keys)) c!.name];
    }

    test('every shown group, in the sort, never a hidden group', () async {
      expect(await namesIn(CatalogSort.none),
          ['Zulu (1964)', 'alien', 'Heat', 'Brazil [1985]']);
      expect(await namesIn(CatalogSort.aToZ),
          ['alien', 'Brazil [1985]', 'Heat', 'Zulu (1964)']);
      expect(await namesIn(CatalogSort.zToA),
          ['Zulu (1964)', 'Heat', 'Brazil [1985]', 'alien']);
    });

    test('a page keeps its places for rows gone since', () async {
      final keys = await catalog.allCatalogKeys(series: false);
      await catalog.upsertVodCategory('p', 'Action', [
        _movie('p', 'Action', 1, 'Zulu (1964)'),
      ]);
      // A category's update writes its rows again (new row ids): the old
      // keys find nothing there, the other playlist's title is still read.
      final page = await catalog.vodByKeys(keys);
      expect(page, hasLength(4));
      expect(
          [for (final c in page) c?.name], [null, null, null, 'Brazil [1985]']);
    });

    test('the year index: the name, else the provider, else TMDB', () async {
      final index = await catalog.allCatalogYears(
          series: false, yearOfName: searchTitleYear);
      final keys = await catalog.allCatalogKeys(series: false);
      final byName = {
        for (final (i, c) in (await catalog.vodByKeys(keys)).indexed)
          c!.name: index.years[index.keys.indexOf(keys[i])]
      };
      expect(byName, {
        'Zulu (1964)': 1964,
        'alien': 0,
        'Heat': 1995,
        'Brazil [1985]': 1985,
      });
    });

    test('the keys come in chunks, in the sort order', () async {
      // Android reads results through a 2 MB window: never one huge row.
      CatalogDatabase.allKeysChunk = 2;
      addTearDown(() => CatalogDatabase.allKeysChunk = 50000);
      expect(await namesIn(CatalogSort.aToZ),
          ['alien', 'Brazil [1985]', 'Heat', 'Zulu (1964)']);
      expect(await namesIn(CatalogSort.zToA),
          ['Zulu (1964)', 'Heat', 'Brazil [1985]', 'alien']);
      CatalogDatabase.allKeysChunk = 3;
      expect(await namesIn(CatalogSort.none),
          ['Zulu (1964)', 'alien', 'Heat', 'Brazil [1985]']);
    });

    test('two sorts asked at once each get their own order', () async {
      final both = await Future.wait([
        catalog.allCatalogKeys(
            series: false, orderBy: CatalogSort.aToZ.orderBy),
        catalog.allCatalogKeys(
            series: false, orderBy: CatalogSort.zToA.orderBy),
      ]);
      expect(both[0].reversed, both[1]);
      expect(both[0], hasLength(4));
    });

    test('another open replaces the groups', () async {
      await catalog.setAllCatalogGroups({
        'p': ['Hidden'],
      });
      expect(await namesIn(CatalogSort.none), ['Secret']);
    });
  });

  group('the screen', () {
    Future<_PagedCatalog> open(WidgetTester tester, int count) async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      final prefs = AppPreferences(storage);
      await prefs.init();
      prefs.isTelevision = true;
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final catalog = _PagedCatalog(count);
      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider.value(value: storage),
          Provider<CatalogDatabase>.value(value: catalog),
          ChangeNotifierProvider.value(value: prefs),
          ChangeNotifierProvider<PlaylistManager>(
              create: (_) => PlaylistManager(storage, catalog)),
        ],
        child: const MaterialApp(
          home: GroupCatalogScreen.all(category: 'vod', title: 'All', groups: {
            'p': ['G']
          }),
        ),
      ));
      await tester.pumpAndSettle();
      return catalog;
    }

    testWidgets('250,000 titles: only the pages on screen are read',
        (tester) async {
      final catalog = await open(tester, 250000);
      expect(find.textContaining('250000 titles'), findsOneWidget);
      expect(find.byType(PosterCard), findsWidgets);
      final read = catalog.pageRequests.fold<int>(0, (a, b) => a + b);
      expect(read, lessThanOrEqualTo(4 * 60), reason: 'a few pages, not all');
      expect(catalog.groups, {
        'p': ['G']
      });
    });

    testWidgets('scrolling far reads the pages there', (tester) async {
      final catalog = await open(tester, 250000);
      final before = catalog.pageRequests.length;
      final scroll =
          tester.state<ScrollableState>(find.byType(Scrollable).last);
      scroll.position.jumpTo(scroll.position.maxScrollExtent / 2);
      await tester.pumpAndSettle();
      expect(catalog.pageRequests.length, greaterThan(before));
      expect(find.byType(PosterCard), findsWidgets);
      final read = catalog.pageRequests.fold<int>(0, (a, b) => a + b);
      expect(read, lessThanOrEqualTo(8 * 60));
    });

    testWidgets('Year keeps the titles of a decade', (tester) async {
      await open(tester, 1000);
      await tester.tap(find.widgetWithText(GlassFilterChip, 'Year'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1980s'));
      await tester.pump();
      // The choice is worked out in an isolate: real time for it.
      for (var i = 0;
          i < 20 && find.textContaining('100 titles').evaluate().isEmpty;
          i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.textContaining('100 titles'), findsOneWidget);
      expect(find.text('Film 10 (1984)'), findsWidgets);
    });
  });
}
