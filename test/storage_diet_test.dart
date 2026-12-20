import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/services/app_storage.dart';
import 'package:nox_iptv/services/box_in_use.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/db_maintenance.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:nox_iptv/services/poster_cache_care.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/user_activity.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/widgets/top_notice_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The storage diet (dev-notes/storage.md): the write-ahead logs stay
/// bounded and are emptied after a big write, a compaction runs only when
/// it is worth it and there is room, posters' files keep a byte budget only
/// when asked or low on space, and every opt-in switch starts off.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory dir;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('vesper_diet_');
  });
  tearDown(() async {
    AppStorage.debugReset();
    UserActivity.debugNote(null);
    try {
      await dir.delete(recursive: true);
    } catch (_) {}
  });

  List<Channel> movies(String playlist, int from, int n) => [
        for (var i = from; i < from + n; i++)
          Channel(
            id: '$playlist::xt_vod_$i',
            rawId: 'xt_vod_$i',
            playlistId: playlist,
            name: 'A movie called number $i',
            group: 'Movies',
            url: 'http://example.com/movie/u/p/$i.mkv',
            logoUrl: 'http://example.com/logo/${'x' * 40}$i.jpg',
            onDemand: true,
          )
      ];

  Future<void> update(CatalogDatabase db, String playlist, int n,
      {int from = 0}) async {
    await db.beginBulkWrite();
    try {
      for (var c = 0; c < 4; c++) {
        await db.upsertVodCategory(
            playlist, 'Movies $c', movies(playlist, from + c * n, n),
            sig: 'v$from');
      }
    } finally {
      await db.endBulkWrite();
    }
    await db.debugAfterBigWrite;
  }

  int walOf(String path) {
    final f = File('$path-wal');
    return f.existsSync() ? f.lengthSync() : 0;
  }

  group('write-ahead log', () {
    test('a content update leaves the catalog log empty and limited', () async {
      final path = '${dir.path}/nox_catalog.db';
      final catalog = CatalogDatabase(databasePath: path);
      addTearDown(catalog.close);
      await update(catalog, 'p1', 6000);
      await update(catalog, 'p1', 6000, from: 100);
      expect(walOf(path), 0, reason: 'emptied after the update');
      final db = await databaseFactory.openDatabase(path);
      final limit =
          (await db.rawQuery('PRAGMA journal_size_limit')).first.values.first;
      expect(limit, DbMaintenance.journalLimitBytes);
    });

    test('Android\'s smaller limit is never loosened', () async {
      final db = await databaseFactory.openDatabase('${dir.path}/a.db');
      addTearDown(db.close);
      await db.rawQuery('PRAGMA journal_size_limit=524288');
      await DbMaintenance.limitJournal(db);
      expect(
          (await db.rawQuery('PRAGMA journal_size_limit')).first.values.first,
          524288);
    });

    test('a reader in the middle of a query is never waited for', () async {
      final path = '${dir.path}/g.db';
      final db = await databaseFactory.openDatabase(path);
      addTearDown(db.close);
      await db.rawQuery('PRAGMA journal_mode=WAL');
      await db.execute('CREATE TABLE t (a TEXT)');
      final reader = await databaseFactory.openDatabase(path,
          options: OpenDatabaseOptions(singleInstance: false));
      addTearDown(reader.close);
      await reader.execute('BEGIN');
      await reader.rawQuery('SELECT COUNT(*) FROM t');
      final batch = db.batch();
      for (var i = 0; i < 3000; i++) {
        batch.insert('t', {'a': 'row $i ${'y' * 100}'});
      }
      await batch.commit(noResult: true);
      final w = Stopwatch()..start();
      expect(
          await DbMaintenance.truncateWal(db, label: 't', retries: 0), isFalse);
      expect(w.elapsedMilliseconds, lessThan(2000));
      expect(walOf(path), greaterThan(0));
      await reader.execute('COMMIT');
      expect(
          await DbMaintenance.truncateWal(db, label: 't', retries: 0), isTrue);
      expect(walOf(path), 0);
    });

    test('a guide update ends with its log emptied', () async {
      final path = '${dir.path}/vesper_epg.db';
      final db = await databaseFactory.openDatabase(path);
      addTearDown(db.close);
      await EpgDatabase.configure(db);
      await EpgDatabase.createSchema(db);
      final epg = EpgDatabase(database: db);
      final base = DateTime.utc(2026, 12, 18).millisecondsSinceEpoch;
      final run = epg.startSync('g');
      await epg.syncBatch(run, [
        for (var i = 0; i < 4000; i++)
          (
            channelId: 'c${i % 100}',
            startMs: base + i * 60000,
            stopMs: base + (i + 1) * 60000,
            title: 'Show $i',
            description: 'About show $i ${'z' * 80}',
            image: null,
          )
      ]);
      await epg.finishSync(run);
      expect(walOf(path), greaterThan(0));
      expect(await epg.afterUpdate(), isTrue);
      expect(walOf(path), 0);
      expect(
          (await db.rawQuery('PRAGMA journal_size_limit')).first.values.first,
          DbMaintenance.journalLimitBytes);
    });
  });

  group('compaction', () {
    DbFileStats stats(int pages, int free) => DbFileStats(
        fileBytes: pages * 4096,
        walBytes: 0,
        pages: pages,
        freePages: free,
        pageSize: 4096,
        autoVacuum: 0);

    test('only from a quarter free and 8 MB; the button on any free page', () {
      expect(DbMaintenance.worthCompacting(stats(40000, 9000)), isFalse);
      expect(DbMaintenance.worthCompacting(stats(40000, 10000)), isTrue);
      // A quarter, but under 8 MB.
      expect(DbMaintenance.worthCompacting(stats(4000, 2000)), isFalse);
      expect(
          DbMaintenance.worthCompacting(stats(4000, 1), force: true), isTrue);
      expect(
          DbMaintenance.worthCompacting(stats(4000, 0), force: true), isFalse);
    });

    Future<CatalogDatabase> halfFree() async {
      final catalog = CatalogDatabase(databasePath: '${dir.path}/c.db');
      await update(catalog, 'p1', 3000);
      // Over 8 MB, the idle compaction's least.
      await update(catalog, 'p2', 12000, from: 50000);
      await catalog.clearForPlaylist('p2');
      await catalog.debugAfterBigWrite;
      return catalog;
    }

    test('it frees the pages, and only with twice the room', () async {
      final catalog = await halfFree();
      addTearDown(catalog.close);
      final before = await catalog.fileStats();
      expect(before.freeShare, greaterThan(0.25));
      expect(DbMaintenance.worthCompacting(before), isTrue);
      final (low, _, _) = await catalog.compact(freeStorage: before.usedBytes);
      expect(low, CompactOutcome.lowSpace);
      expect((await catalog.fileStats()).freePages, before.freePages);
      final (tooBig, _, _) = await catalog.compact(
          freeStorage: -1, copyInMemory: true, force: true);
      expect(
          tooBig,
          before.usedBytes > DbMaintenance.memoryCompactMaxBytes
              ? CompactOutcome.tooBig
              : CompactOutcome.done);
      final (done, _, after) = await catalog.compact(
          freeStorage: 10 * before.fileBytes, force: true);
      if (tooBig != CompactOutcome.done) expect(done, CompactOutcome.done);
      expect(after.freePages, 0);
      expect(after.fileBytes, lessThan(before.fileBytes));
      // The rows are still there.
      expect(await catalog.getVodCategoryCount('p1', 'Movies 0'), 3000);
    });

    test('when idle only: never with the remote just used, never a long one',
        () async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      final catalog = await halfFree();
      addTearDown(catalog.close);
      AppStorage.debugAttach(storage: storage, catalog: catalog);
      final before = await catalog.fileStats();

      UserActivity.debugNote(DateTime.now());
      await AppStorage.debugCompactWhenIdle(-1);
      expect((await catalog.fileStats()).freePages, before.freePages,
          reason: 'the remote was just used');

      UserActivity.debugNote(null);
      await storage.setStorageCompactSpeed(1); // 1 byte a second
      await AppStorage.debugCompactWhenIdle(-1);
      expect((await catalog.fileStats()).freePages, before.freePages,
          reason: 'it would take too long: left to Compact now');

      await storage.setStorageCompactSpeed(1 << 30);
      await AppStorage.debugCompactWhenIdle(-1);
      expect((await catalog.fileStats()).freePages, 0);
    });
  });

  group('posters', () {
    final now = DateTime(2026, 12, 18, 12);

    test('no byte budget unless asked or low on space', () {
      expect(
          PosterCacheCare.budgetFor(small: false, freeStorage: 20 << 30), null);
      expect(PosterCacheCare.budgetFor(small: false, freeStorage: -1), null);
      expect(PosterCacheCare.budgetFor(small: false, freeStorage: 1 << 30),
          PosterCacheCare.lowSpaceBudget);
      expect(PosterCacheCare.budgetFor(small: true, freeStorage: 20 << 30),
          PosterCacheCare.smallBudget);
    });

    test('the least recently shown go first, never one just shown', () {
      const mb = 1024 * 1024;
      final entries = [
        (key: 'new', bytes: 30 * mb, touched: now),
        (
          key: 'old',
          bytes: 30 * mb,
          touched: now.subtract(const Duration(days: 9))
        ),
        (
          key: 'mid',
          bytes: 30 * mb,
          touched: now.subtract(const Duration(days: 2))
        ),
        (
          key: 'older',
          bytes: 30 * mb,
          touched: now.subtract(const Duration(days: 20))
        ),
      ];
      expect(PosterCacheCare.toEvict(entries, 60 * mb, now), ['older', 'old']);
      expect(PosterCacheCare.toEvict(entries, 200 * mb, now), isEmpty);
      // Never the one shown a minute ago, even over budget.
      expect(PosterCacheCare.toEvict(entries, 0, now), ['older', 'old', 'mid']);
    });

    test('files the index forgot go once an hour old', () {
      final files = {
        'a.jpg': now.subtract(const Duration(days: 3)),
        'b.jpg': now.subtract(const Duration(days: 3)),
        'c.jpg': now.subtract(const Duration(minutes: 5)),
      };
      expect(PosterCacheCare.orphans({'a.jpg'}, files, now), ['b.jpg']);
    });
  });

  group('settings', () {
    test('every Storage switch starts off and stays on this device', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      expect(storage.getStorageSmallPictures(), isFalse);
      expect(storage.getStorageAutoCompact(), isFalse);
      expect(storage.getStorageShortGuide(), isFalse);
      await storage.setStorageSmallPictures(true);
      await storage.setStorageAutoCompact(true);
      await storage.setStorageShortGuide(true);
      for (final exported in [
        storage.exportForTransfer(),
        storage.exportForSync(),
        storage.exportForBackup(),
      ]) {
        for (final key in [
          AppConstants.keyStorageSmallPictures,
          AppConstants.keyStorageAutoCompact,
          AppConstants.keyStorageShortGuide,
        ]) {
          expect(exported.containsKey(key), isFalse, reason: key);
        }
      }
    });

    test('a playlist\'s cache files are told apart from the others', () {
      expect(
          StorageService.playlistOfCacheFile(
              'xtream_live_channels_1793984736743540.json'),
          '1793984736743540');
      expect(StorageService.playlistOfCacheFile('m3u_source_17.m3u'), '17');
      expect(StorageService.playlistOfCacheFile('recently_played_vp_3.json'),
          isNull);
      expect(StorageService.playlistOfCacheFile('epg_programs.json'), isNull);
    });
  });

  group('low on space', () {
    test('one notice, the first time under 1 GB, never over the player',
        () async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      AppStorage.debugAttach(storage: storage);
      TopNotice.current.value = null;
      await AppStorage.checkLowSpace(3 << 30);
      expect(TopNotice.current.value, isNull, reason: 'plenty of room');

      BoxInUse.playerScreens = 1;
      await AppStorage.checkLowSpace(500 << 20);
      BoxInUse.playerScreens = 0;
      expect(TopNotice.current.value, isNull, reason: 'over the player');
      expect(storage.getStorageLowNoticeShown(), isFalse);

      await AppStorage.checkLowSpace(500 << 20);
      expect(TopNotice.current.value?.text, contains('low on space'));
      expect(storage.getStorageLowNoticeShown(), isTrue);
      TopNotice.current.value = null;
      await AppStorage.checkLowSpace(400 << 20);
      expect(TopNotice.current.value, isNull, reason: 'once per device');
    });
  });

  group('Send log', () {
    test('== Storage: each part in MB, both databases, no folder names',
        () async {
      final catalog = CatalogDatabase(databasePath: '${dir.path}/c.db');
      addTearDown(catalog.close);
      await update(catalog, 'p1', 2000);
      AppStorage.debugAttach(catalog: catalog);
      final text = await AppStorage.diagnostics();
      expect(text, startsWith('== Storage'));
      for (final part in StoragePart.values) {
        expect(text, contains('${part.name}: '));
      }
      expect(text, contains('catalog db: file '));
      expect(text, contains('auto_vacuum'));
      expect(text, isNot(contains(dir.path)));
      expect(text, isNot(contains('Users')));
    });
  });
}
