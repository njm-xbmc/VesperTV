// Run manually: flutter test test/benchmarks/epg_sync_benchmark.dart
// Synthetic desktop timings (a PC's SSD): compare the two ways, never a
// substitute for the Homatics' own Send log.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  // About the owner's 5 guides: 8000 channels x 26 programmes in the 38 h
  // window, a description each.
  const channels = 8000, perChannel = 26;
  final base = DateTime.utc(2026, 12, 4).millisecondsSinceEpoch;
  List<EpgRow> guide(int shiftHours) => [
        for (var c = 0; c < channels; c++)
          for (var p = shiftHours; p < shiftHours + perChannel; p++)
            (
              channelId: 'channel.$c',
              startMs: base + p * 90 * 60000,
              stopMs: base + (p + 1) * 90 * 60000,
              title: 'Programme $p on $c',
              image: null, description: 'A description of programme $p on channel $c, '
                      'long enough to look like a real guide entry with a few '
                      'sentences about who is in it and what happens. ' *
                  2,
            )
      ];

  Future<(Database, EpgDatabase)> open(String name) async {
    final dir = await Directory.systemTemp.createTemp('epgbench');
    addTearDown(() => dir.delete(recursive: true));
    final db = await databaseFactoryFfi.openDatabase('${dir.path}/$name.db');
    addTearDown(db.close);
    await db.rawQuery('PRAGMA journal_mode=WAL');
    await db.rawQuery('PRAGMA synchronous=NORMAL');
    await EpgDatabase.createSchema(db);
    return (db, EpgDatabase(database: db));
  }

  Future<int> timed(Future<void> Function() f) async {
    final w = Stopwatch()..start();
    await f();
    return w.elapsedMilliseconds;
  }

  test('old rewrite vs only what changed', () async {
    final first = guide(0);
    final shifted = guide(2); // 2 x 90 min later: 2 new, 2 gone per channel

    final (_, oldDb) = await open('old');
    Future<void> oldUpdate(List<EpgRow> rows, int gen) async {
      for (var i = 0; i < rows.length; i += 1000) {
        await oldDb.insertBatch(
            rows.sublist(i, i + 1000 > rows.length ? rows.length : i + 1000),
            'g',
            gen);
      }
      await oldDb.deleteStaleFromSource('g', gen);
    }

    final o1 = await timed(() => oldUpdate(first, 1));
    final o2 = await timed(() => oldUpdate(first, 2));
    final o3 = await timed(() => oldUpdate(shifted, 3));

    final (_, newDb) = await open('new');
    late EpgSyncRun r1, r2, r3;
    Future<EpgSyncRun> newUpdate(List<EpgRow> rows, {int? keepFrom}) async {
      // The reader's window: what ended before [keepFrom] it no longer sent.
      final run = newDb.startSync('g',
          keepFrom: keepFrom == null ? null : (_) => keepFrom);
      for (var i = 0; i < rows.length; i += 1000) {
        await newDb.syncBatch(run,
            rows.sublist(i, i + 1000 > rows.length ? rows.length : i + 1000));
      }
      await newDb.finishSync(run);
      return run;
    }

    final n1 = await timed(() async => r1 = await newUpdate(first));
    final n2 = await timed(() async => r2 = await newUpdate(first));
    final n3 = await timed(() async =>
        r3 = await newUpdate(shifted, keepFrom: base + 2 * 90 * 60000));
    debugPrint('rows ${first.length}\n'
        'first update:   old $o1 ms, new $n1 ms ($r1)\n'
        'same guide:     old $o2 ms, new $n2 ms ($r2)\n'
        'window +3 h:    old $o3 ms, new $n3 ms ($r3)');
  }, timeout: const Timeout(Duration(minutes: 20)));

  // 2026-12-08 (LOG-63BD76): Search's (title, stop) index, one more index
  // every update writes. Same updates with and without it.
  test('what the title index adds to an update', () async {
    final first = guide(0);
    final shifted = guide(2);
    Future<(int, int, int)> run(bool titleIndex) async {
      final (db, epg) = await open(titleIndex ? 'with' : 'without');
      if (!titleIndex) await db.execute('DROP INDEX idx_programme_title');
      Future<void> update(List<EpgRow> rows, {int? keepFrom}) async {
        final run = epg.startSync('g',
            keepFrom: keepFrom == null ? null : (_) => keepFrom);
        for (var i = 0; i < rows.length; i += 1000) {
          await epg.syncBatch(run,
              rows.sublist(i, i + 1000 > rows.length ? rows.length : i + 1000));
        }
        await epg.finishSync(run);
      }

      return (
        await timed(() => update(first)),
        await timed(() => update(first)),
        await timed(() => update(shifted, keepFrom: base + 2 * 90 * 60000)),
      );
    }

    final without = await run(false);
    final with_ = await run(true);
    debugPrint('rows ${first.length}, without / with the title index:\n'
        'first update: ${without.$1} / ${with_.$1} ms\n'
        'same guide:   ${without.$2} / ${with_.$2} ms\n'
        'window +3 h:  ${without.$3} / ${with_.$3} ms');
  }, timeout: const Timeout(Duration(minutes: 20)));
}
