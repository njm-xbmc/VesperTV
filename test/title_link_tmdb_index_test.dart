// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// A title link (Vesper Home opening a movie) looks the title up in the
// playlists by TMDB id. Without an index that read the whole movie table:
// 11-15 s on the owner's Homatics (2026-12-18). The index is made with the
// search indexes (never at open) and dropped through a big write like them.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/xtream_series.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  late Directory temp;
  late String path;
  late CatalogDatabase catalog;
  setUp(() async {
    databaseFactory = databaseFactoryFfi;
    temp = await Directory.systemTemp.createTemp('vesper-tmdbidx-');
    path = '${temp.path}/catalog.db';
    catalog = CatalogDatabase(databasePath: path);
  });
  tearDown(() async {
    await catalog.close();
    await temp.delete(recursive: true);
  });

  Channel movie(String id, String name, {String? tmdb}) => Channel(
      id: 'p::$id',
      rawId: id,
      playlistId: 'p',
      name: name,
      group: 'Movies',
      url: 'https://example.test/film',
      onDemand: true,
      tmdbId: tmdb);

  Future<Set<Object?>> tmdbIndexes() async {
    final db = await databaseFactoryFfi.openDatabase(path);
    return {
      for (final r in await db.rawQuery("SELECT name FROM sqlite_master "
          "WHERE type = 'index' AND name LIKE '%_tmdb'"))
        r['name']
    };
  }

  Future<String> plan(String table) async {
    final db = await databaseFactoryFfi.openDatabase(path);
    final rows = await db.rawQuery(
        'EXPLAIN QUERY PLAN SELECT id FROM $table WHERE tmdb_id = ? LIMIT 20',
        ['603']);
    return rows.map((r) => r['detail']).join(' | ');
  }

  const both = {'idx_vod_tmdb', 'idx_series_tmdb'};

  // Wait for the build a link started (it runs after the link's answer).
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 300));

  test('never at open, never from the idle search build: after a first link',
      () async {
    await catalog.upsertVodCategory('p', 'Movies', [
      movie('1', 'The Matrix', tmdb: '603'),
      movie('2', 'Heat', tmdb: '949'),
      movie('3', 'No id'),
    ]);
    expect(await tmdbIndexes(), isEmpty, reason: 'never at open');
    await catalog.buildSearchIndexes();
    expect(await tmdbIndexes(), isEmpty,
        reason: 'a device that never opens a title link never pays for it');
    expect(await catalog.idsWithTmdb('603'), ['p::1'], reason: 'a scan');
    await settle();
    expect(await tmdbIndexes(), both);
    expect(await plan('vod_channels'), contains('idx_vod_tmdb'));
    expect(await plan('series_items'), contains('idx_series_tmdb'));
    expect(await catalog.idsWithTmdb('949'), ['p::2']);
    expect(await catalog.idsWithTmdb('1'), isEmpty);
  });

  test('a show is found by its TMDB id too', () async {
    await catalog.upsertSeriesCategory('p', 'Shows', [
      XtreamSeries(
          seriesId: 1,
          playlistId: 'p',
          name: 'Game of Thrones',
          categoryId: 'Shows',
          tmdbId: '1399'),
    ]);
    expect(await catalog.idsWithTmdb('1399', series: true), ['p::series_1']);
  });

  test('an update drops it and never builds it back; the next link does',
      () async {
    catalog.bulkWriteRows = 2;
    await catalog.upsertVodCategory(
        'p', 'Movies', [movie('1', 'The Matrix', tmdb: '603')]);
    await catalog.idsWithTmdb('603');
    await settle();
    expect(await tmdbIndexes(), both);
    await catalog.beginBulkWrite();
    await catalog.upsertVodCategory('p', 'B',
        [movie('2', 'Alien', tmdb: '348'), movie('3', 'Aliens', tmdb: '679')]);
    expect(await tmdbIndexes(), isEmpty, reason: 'writes go without it');
    expect(await catalog.idsWithTmdb('348'), ['p::2'],
        reason: 'a link during the write: a scan, no build');
    await settle();
    expect(await tmdbIndexes(), isEmpty, reason: 'not during a write pass');
    await catalog.endBulkWrite();
    expect(await tmdbIndexes(), isEmpty,
        reason: 'the update ending rebuilds the search indexes only');
    expect(await catalog.idsWithTmdb('679'), ['p::3']);
    await settle();
    expect(await tmdbIndexes(), both);
  });
}
