// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

/// What one database file holds ([DbMaintenance.stats]).
class DbFileStats {
  const DbFileStats({
    required this.fileBytes,
    required this.walBytes,
    required this.pages,
    required this.freePages,
    required this.pageSize,
    required this.autoVacuum,
  });

  /// The main file, its write-ahead log (`-wal`), and the log's index
  /// (`-shm`) are on disk side by side.
  final int fileBytes;
  final int walBytes;
  final int pages;
  final int freePages;
  final int pageSize;

  /// SQLite's `auto_vacuum`: 0 none, 1 full (Android's own SQLite makes new
  /// databases this way: freed pages go back to the system at each commit),
  /// 2 incremental.
  final int autoVacuum;

  int get usedBytes => (pages - freePages) * pageSize;
  int get freeBytes => freePages * pageSize;
  double get freeShare => pages == 0 ? 0 : freePages / pages;
  int get onDisk => fileBytes + walBytes;

  static const empty = DbFileStats(
      fileBytes: 0,
      walBytes: 0,
      pages: 0,
      freePages: 0,
      pageSize: 4096,
      autoVacuum: 0);
}

/// Why a compaction ran or didn't ([DbMaintenance.compact]).
enum CompactOutcome { done, nothingToDo, lowSpace, tooBig, failed }

/// Size care for VesperTV's own SQLite files (the catalog, the guide).
///
/// Measured (test/benchmarks/storage_growth_benchmark.dart, the owner's
/// sizes, 2026-12-18): neither file leaks per update. What grows is the
/// write-ahead log: without a limit it stays at the biggest write it ever
/// held (a guide update's ~90 MB on a computer, 700 MB while Android's guide
/// reader held a snapshot through a first load), and the file itself never
/// gives back pages freed when it shrinks (a removed guide or playlist: the
/// owner's Windows guide was 90 % free pages).
class DbMaintenance {
  DbMaintenance._();

  /// The log is cut back to this when it is reset. Android's framework
  /// already sets 512 KB on its connections: never loosened ([limitJournal]).
  static const journalLimitBytes = 16 * 1024 * 1024;

  /// A compaction is worth it from this share of free pages.
  static const compactShare = 0.25;

  /// ...and this much free space in the file.
  static const compactMinBytes = 8 * 1024 * 1024;

  /// Android / iPhone / Apple TV: SQLite's copy for a VACUUM goes to memory
  /// on Android (its build keeps temporary files in memory), so only a file
  /// this small is compacted there.
  static const memoryCompactMaxBytes = 256 * 1024 * 1024;

  /// Caps the write-ahead log at [journalLimitBytes] once it is reset,
  /// unless the connection already has a smaller limit. Every VesperTV
  /// database runs this in its `onConfigure`. Never fails the open.
  static Future<void> limitJournal(DatabaseExecutor db,
      {int limit = journalLimitBytes}) async {
    try {
      final rows = await db.rawQuery('PRAGMA journal_size_limit');
      final now = _int(rows);
      if (now != null && now >= 0 && now <= limit) return;
      await db.rawQuery('PRAGMA journal_size_limit=$limit');
    } catch (e) {
      debugPrint('DbMaintenance: journal limit skipped: $e');
    }
  }

  static int? _int(List<Map<String, Object?>> rows) {
    if (rows.isEmpty || rows.first.isEmpty) return null;
    final v = rows.first.values.first;
    return v is int ? v : int.tryParse('$v');
  }

  /// Moves the write-ahead log into the file and empties it, after a big
  /// write (a content update's end, a guide update's end). Never waits for
  /// a reader: the connection's busy timeout is 0 for this one statement,
  /// so a reader in the middle of a query leaves the log as it is (and
  /// [retries] try again [retryAfter] later). Runs on the database's own
  /// thread (sqflite), never on the UI isolate. Returns true when emptied.
  static Future<bool> truncateWal(Database db,
      {required String label,
      int retries = 2,
      Duration retryAfter = const Duration(seconds: 20)}) async {
    for (var attempt = 0;; attempt++) {
      final done = await _truncateOnce(db, label);
      if (done != false || attempt >= retries) return done ?? false;
      await Future<void>.delayed(retryAfter);
      if (!db.isOpen) return false;
    }
  }

  /// True emptied, false a reader was in the way, null failed.
  static Future<bool?> _truncateOnce(Database db, String label) async {
    if (!db.isOpen) return null;
    int? before;
    try {
      before = _int(await db.rawQuery('PRAGMA busy_timeout'));
      await db.rawQuery('PRAGMA busy_timeout=0');
      final w = Stopwatch()..start();
      final rows = await db.rawQuery('PRAGMA wal_checkpoint(TRUNCATE)');
      final busy = rows.isEmpty ? 0 : (rows.first.values.first as int? ?? 0);
      if (busy != 0) {
        debugPrint('DbMaintenance: $label log kept (a read was going on)');
        return false;
      }
      debugPrint('DbMaintenance: $label log emptied in '
          '${w.elapsedMilliseconds} ms');
      return true;
    } catch (e) {
      debugPrint('DbMaintenance: $label checkpoint skipped: $e');
      return null;
    } finally {
      if (before != null && db.isOpen) {
        try {
          await db.rawQuery('PRAGMA busy_timeout=$before');
        } catch (_) {}
      }
    }
  }

  /// The file's pages and the bytes of [path] and its log on disk.
  static Future<DbFileStats> stats(Database db, String path) async {
    try {
      final pages = _int(await db.rawQuery('PRAGMA page_count')) ?? 0;
      final free = _int(await db.rawQuery('PRAGMA freelist_count')) ?? 0;
      final size = _int(await db.rawQuery('PRAGMA page_size')) ?? 4096;
      final vacuum = _int(await db.rawQuery('PRAGMA auto_vacuum')) ?? 0;
      return DbFileStats(
          fileBytes: await _length(path),
          walBytes: await _length('$path-wal') + await _length('$path-shm'),
          pages: pages,
          freePages: free,
          pageSize: size,
          autoVacuum: vacuum);
    } catch (e) {
      debugPrint('DbMaintenance: no stats: $e');
      return DbFileStats(
          fileBytes: await _length(path),
          walBytes: await _length('$path-wal') + await _length('$path-shm'),
          pages: 0,
          freePages: 0,
          pageSize: 4096,
          autoVacuum: 0);
    }
  }

  static Future<int> _length(String path) async {
    try {
      final f = File(path);
      return await f.exists() ? await f.length() : 0;
    } catch (_) {
      return 0;
    }
  }

  /// Whether [stats] is worth compacting: [compactShare] of the file and
  /// [compactMinBytes] free ([force]: any free page, the Storage page's
  /// button).
  static bool worthCompacting(DbFileStats stats, {bool force = false}) {
    if (stats.freePages <= 0) return false;
    if (force) return true;
    return stats.freeShare >= compactShare &&
        stats.freeBytes >= compactMinBytes;
  }

  /// Room a VACUUM needs: its copy of the used pages, and the same again in
  /// the log until it is moved back into the file.
  static int roomNeeded(DbFileStats stats) => 2 * stats.usedBytes;

  /// Rebuilds [db] without its free pages (SQLite's VACUUM), then empties
  /// the log. Only when [worthCompacting], when [freeStorage] (bytes, -1 =
  /// unknown) is over twice what it needs, and on a device whose VACUUM
  /// copy is in memory ([copyInMemory]) only a small file. Runs on the
  /// database's own thread; other queries on this connection wait for it.
  static Future<(CompactOutcome, DbFileStats, DbFileStats)> compact(
    Database db,
    String path, {
    required String label,
    required int freeStorage,
    bool force = false,
    bool copyInMemory = false,
  }) async {
    final before = await stats(db, path);
    if (!worthCompacting(before, force: force)) {
      return (CompactOutcome.nothingToDo, before, before);
    }
    if (freeStorage >= 0 && freeStorage < roomNeeded(before)) {
      debugPrint('DbMaintenance: $label not compacted, '
          '${_mb(freeStorage)} MB free, ${_mb(roomNeeded(before))} MB needed');
      return (CompactOutcome.lowSpace, before, before);
    }
    if (copyInMemory && before.usedBytes > memoryCompactMaxBytes) {
      debugPrint('DbMaintenance: $label not compacted here, '
          '${_mb(before.usedBytes)} MB is too big for a copy in memory');
      return (CompactOutcome.tooBig, before, before);
    }
    final w = Stopwatch()..start();
    try {
      await db.execute('VACUUM');
    } catch (e) {
      debugPrint('DbMaintenance: $label compaction failed: $e');
      return (CompactOutcome.failed, before, before);
    }
    await truncateWal(db, label: label, retries: 3);
    final after = await stats(db, path);
    debugPrint('DbMaintenance: $label compacted ${_mb(before.onDisk)} -> '
        '${_mb(after.onDisk)} MB in ${w.elapsedMilliseconds} ms');
    return (CompactOutcome.done, before, after);
  }

  static String _mb(int bytes) => (bytes / 1048576).toStringAsFixed(1);
}
