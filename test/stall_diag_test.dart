import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/db_busy.dart';
import 'package:nox_iptv/services/slow_calls.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// claude/stall-diag (2026-12-19, LOG-FZA7RM): MainStall names the Dart
/// callbacks that held the UI thread (`slow=[...]`), and a catalog wait
/// says what the catalog was busy with (`catalog busy[...]`).

void _busy(int ms) {
  final sw = Stopwatch()..start();
  while (sw.elapsedMilliseconds < ms) {}
}

Future<T> _inZone<T>(Future<T> Function() body) {
  final done = Completer<T>();
  runZoned(() async {
    try {
      done.complete(await body());
    } catch (e, s) {
      done.completeError(e, s);
    }
  },
      zoneSpecification: const ZoneSpecification(
        run: SlowCalls.run,
        runUnary: SlowCalls.runUnary,
        runBinary: SlowCalls.runBinary,
        registerCallback: SlowCalls.registerCallback,
        registerUnaryCallback: SlowCalls.registerUnaryCallback,
        registerBinaryCallback: SlowCalls.registerBinaryCallback,
        createTimer: SlowCalls.createTimer,
        createPeriodicTimer: SlowCalls.createPeriodicTimer,
      ));
  return done.future;
}

void _slowTick() => _busy(320);

void main() {
  setUp(() {
    SlowCalls.take();
    SlowCalls.debugDisarm();
  });

  test('a slow timer is named by where it was made', () async {
    await _inZone(() async {
      final fired = Completer<void>();
      Timer(Duration.zero, () {
        _slowTick();
        fired.complete();
      });
      await fired.future;
    });
    final slow = SlowCalls.take();
    expect(slow, hasLength(1));
    expect(slow.single, startsWith('timer stall_diag_test.dart:'));
    expect(slow.single,
        matches(RegExp(r'^timer stall_diag_test\.dart:\d+ main\.')));
    expect(slow.single, matches(RegExp(r' 3\d\dms$')));
    expect(SlowCalls.take(), isEmpty, reason: 'a new window');
  });

  test('async work is named only after a stall armed it', () async {
    await _inZone(() async {
      await Future<void>.value();
      _busy(300);
    });
    expect(SlowCalls.take().single, startsWith('call '),
        reason: 'not armed: no registration stacks (their cost)');
  });

  test('a slow callback, quick ones left out, inner slow work is its own',
      () async {
    SlowCalls.arm();
    await _inZone(() async {
      // A future callback doing 300 ms of work.
      await Future<void>.value();
      _busy(300);
      // Quick callbacks: not noted.
      for (var i = 0; i < 20; i++) {
        await Future<void>.value();
      }
    });
    final slow = SlowCalls.take();
    expect(slow, hasLength(1));
    expect(slow.single, startsWith('async stall_diag_test.dart:'),
        reason: 'named by the async function it ran in');
  });

  test('a periodic timer too', () async {
    await _inZone(() async {
      final ticks = Completer<void>();
      var n = 0;
      Timer.periodic(const Duration(milliseconds: 1), (t) {
        if (++n == 2) {
          _busy(280);
          t.cancel();
          ticks.complete();
        }
      });
      await ticks.future;
    });
    expect(SlowCalls.take().single, startsWith('timer stall_diag_test.dart:'));
  });

  group('DbBusy', () {
    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });
    setUp(DbBusy.debugReset);

    test('summaries name the statement and table, never values', () {
      expect(DbBusy.summarize("SELECT id FROM vod_channels WHERE name = 'X'"),
          'select vod_channels');
      expect(DbBusy.summarize('INSERT OR REPLACE INTO series (a) VALUES (?)'),
          'insert series');
      expect(DbBusy.summarize('UPDATE vod_channels SET x = 1'),
          'update vod_channels');
      expect(DbBusy.summarize('CREATE INDEX i ON vod_channels(a)'),
          'create vod_channels');
      expect(DbBusy.summarize('PRAGMA journal_mode=WAL'), 'pragma');
    });

    test(
        'a call out is listed with where it came from, then gone; answers '
        'unchanged', () async {
      final raw = await openDatabase(inMemoryDatabasePath);
      addTearDown(raw.close);
      final db = DbBusy.track('catalog', raw);
      expect(identical(DbBusy.track('catalog', db), db), isTrue);
      await db.execute('CREATE TABLE vod_channels (id INTEGER, name TEXT)');
      final batch = db.batch()
        ..insert('vod_channels', {'id': 1, 'name': 'a'})
        ..insert('vod_channels', {'id': 2, 'name': 'b'});
      await batch.commit(noResult: true);
      expect(DbBusy.describe('catalog'), isNull, reason: 'nothing out');

      // A transaction held open, and a read queued behind it.
      final release = Completer<void>();
      final held = db.transaction((txn) async {
        await txn.rawQuery('SELECT 1');
        await release.future;
      });
      final read = db.query('vod_channels', orderBy: 'id');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final line = DbBusy.describe('catalog')!;
      expect(line, startsWith('catalog busy[transaction in '));
      expect(line, contains('query vod_channels'));
      expect(line, isNot(contains("'a'")));
      release.complete();
      await held;
      expect(await read, [
        {'id': 1, 'name': 'a'},
        {'id': 2, 'name': 'b'}
      ]);
      expect(DbBusy.describe('catalog'), isNull);
    });

    test('a batch commit says how many operations', () async {
      final raw = await openDatabase(inMemoryDatabasePath);
      addTearDown(raw.close);
      final db = DbBusy.track('catalog', raw);
      await db.execute('CREATE TABLE t (a)');
      final b = db.batch();
      for (var i = 0; i < 3; i++) {
        b.rawInsert('INSERT INTO t (a) VALUES (?)', [i]);
      }
      final commit = b.commit();
      expect(DbBusy.describe('catalog'), contains('batch 3 insert t'));
      await commit;
      expect(await db.rawQuery('SELECT COUNT(*) AS n FROM t'), [
        {'n': 3}
      ]);
    });
  });
}
