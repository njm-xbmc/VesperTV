import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The launch's "on in the next hours" slice (EpgService preloads it for
/// every channel): bounded on the (stop, start) index, no ORDER BY
/// (owner, 2026-11-19: 13 s on the Homatics before).
void main() {
  sqfliteFfiInit();

  late Database db;
  late EpgDatabase epg;
  const hour = Duration.millisecondsPerHour;
  final now = DateTime(2026, 11, 19, 12).millisecondsSinceEpoch;

  EpgRow row(String ch, int startH, int lengthH, String title) => (
        channelId: ch,
        startMs: now + startH * hour,
        stopMs: now + (startH + lengthH) * hour,
        title: title,
        image: null, description: null,
      );

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await EpgDatabase.createSchema(db);
    epg = EpgDatabase(database: db);
    await epg.insertBatch([
      row('a', -3, 1, 'ended'),
      row('a', -1, 2, 'on now'),
      row('a', 1, 1, 'next'),
      row('a', 5, 1, 'later'),
      row('b', -20, 30, 'long filler'),
      row('c', 10, 1, 'tonight'),
    ], 'src', 1);
  });

  tearDown(() => db.close());

  test('programmes overlapping the window, every channel', () async {
    final slice = await epg.programmesBetween(now, now + 4 * hour);
    expect(slice.keys.toSet(), {'a', 'b'});
    expect(slice['a']!.map((r) => r.title).toSet(), {'on now', 'next'});
    expect(slice['b']!.single.title, 'long filler');
  });

  test('the schema has the (stop, start) index, not the old stop one',
      () async {
    final names = (await db
            .rawQuery("SELECT name FROM sqlite_master WHERE type = 'index'"))
        .map((r) => r['name'])
        .toSet();
    // Since 2026-12-08 with channel_id and title (Search's programmes).
    expect(names, contains('idx_programme_stop_start_title'));
    expect(names, isNot(contains('idx_programme_stop')));
  });

  test('the slice query runs on the (stop, start) index, no sort', () async {
    final plan = (await db.rawQuery(
            'EXPLAIN QUERY PLAN SELECT channel_id, start, stop, title, '
            'CASE WHEN start <= ? THEN descr END AS descr FROM programme '
            'WHERE stop > ? AND stop < ? AND start < ? '
            'AND (stop > ? OR (stop = ? AND (start > ? '
            'OR (start = ? AND channel_id > ?)))) '
            'ORDER BY stop, start, channel_id LIMIT 3000',
            [now, now, now + 52 * hour, now + 4 * hour, now, now, 0, 0, '']))
        .map((r) => '${r['detail']}')
        .join(' | ');
    expect(plan, contains('idx_programme_stop_start'));
    expect(plan, isNot(contains('TEMP B-TREE')));
  });

  test('a slice of several pages comes whole, each programme once', () async {
    // 7,500 channels ending and starting together: the pages break between
    // rows only the channel id tells apart.
    await epg.insertBatch([
      for (var i = 0; i < 7500; i++)
        (
          channelId: 'p$i',
          startMs: now - hour,
          stopMs: now + hour,
          title: 'on $i',
          image: null, description: i == 7000 ? 'far down' : null,
        )
    ], 'src', 1);
    final slice = await epg.programmesBetween(now, now + 4 * hour);
    final paged = slice.entries.where((e) => e.key.startsWith('p'));
    expect(paged.length, 7500);
    expect(paged.every((e) => e.value.length == 1), isTrue);
    expect(slice['p7000']!.single.description, 'far down');
  });

  test('descriptions only for what is on now', () async {
    await epg.insertBatch([
      (
        channelId: 'd',
        startMs: now - hour,
        stopMs: now + hour,
        title: 'on',
        image: null, description: 'about the show on now',
      ),
      (
        channelId: 'd',
        startMs: now + hour,
        stopMs: now + 2 * hour,
        title: 'next',
        image: null, description: 'about the next one',
      ),
    ], 'src2', 1);
    final d = (await epg.programmesBetween(now, now + 4 * hour))['d']!;
    expect({for (final r in d) r.title: r.description},
        {'on': 'about the show on now', 'next': null});
  });

  test('pages: every row once, across page boundaries', () async {
    await epg.insertBatch([
      for (var i = 0; i < 7000; i++)
        (
          channelId: 'p$i',
          startMs: now - hour,
          stopMs: now + hour + (i % 3) * 60000,
          title: 't$i',
          image: null, description: null,
        ),
    ], 'src3', 1);
    final slice = await epg.programmesBetween(now, now + 4 * hour);
    expect(slice.keys.where((k) => k.startsWith('p')).length, 7000);
    expect(slice.values.every((l) => l.length == l.toSet().length), isTrue);
  });

  test('channels with guide data still answers from the new index', () async {
    expect(await epg.channelIdsWithData(now), {'a', 'b', 'c'});
  });

  // LOG-XDMFCK (owner's work Fire Stick, 2026-12-08): 20.7 s at launch, 7-14
  // s every 15 minutes. Two steps now (index, then descriptions of what's on
  // now); the answer must be the old single query's, row for row.
  test('two steps answer exactly what the single query did', () async {
    final r = math.Random(11);
    final rows = <EpgRow>[];
    for (var ch = 0; ch < 120; ch++) {
      var at = now - 30 * hour + r.nextInt(hour);
      while (at < now + 80 * hour) {
        final len = (1 + r.nextInt(8)) * hour ~/ (1 + r.nextInt(3));
        rows.add((
          channelId: 'k$ch',
          startMs: at,
          stopMs: at + len,
          title: 'T${r.nextInt(50)}',
          image: null, description: r.nextBool() ? 'about ${r.nextInt(999)}' : null,
        ));
        at += len;
      }
    }
    // A programme starting exactly now, one ending exactly now, one 3 days long.
    rows.addAll([
      (
        channelId: 'x',
        startMs: now,
        stopMs: now + hour,
        title: 'starts',
        image: null, description: 'd1'
      ),
      (
        channelId: 'y',
        startMs: now - hour,
        stopMs: now,
        title: 'ends',
        image: null, description: 'd2'
      ),
      (
        channelId: 'z',
        startMs: now - 24 * hour,
        stopMs: now + 48 * hour,
        title: 'long',
        image: null, description: 'd3'
      ),
    ]);
    await epg.insertBatch(rows, 'src2', 1);
    for (final (from, to) in [
      (now, now + 4 * hour),
      (now + 90 * 60000, now + 7 * hour),
    ]) {
      final old = await db.rawQuery(
          'SELECT channel_id, start, stop, title, '
          'CASE WHEN start <= ? THEN descr END AS descr FROM programme '
          'WHERE stop > ? AND stop < ? AND start < ? '
          'ORDER BY stop, start, channel_id',
          [from, from, to + 2 * Duration.millisecondsPerDay, to]);
      final want = <String, List<String>>{};
      for (final o in old) {
        (want[o['channel_id'] as String] ??= [])
            .add('${o['start']}-${o['stop']} ${o['title']} ${o['descr']}');
      }
      final got = await epg.programmesBetween(from, to);
      expect({
        for (final e in got.entries)
          e.key: [
            for (final p in e.value)
              '${p.startMs}-${p.stopMs} ${p.title} ${p.description}'
          ]
      }, want);
    }
  });

  test('the slice reads the index alone, descriptions by key', () async {
    String plan(List<Map<String, Object?>> rows) =>
        rows.map((r) => '${r['detail']}').join(' | ');
    final keys = plan(await db.rawQuery(
        'EXPLAIN QUERY PLAN SELECT channel_id, start, stop, title FROM '
        'programme WHERE stop > ? AND stop < ? AND start < ? '
        'ORDER BY stop, start, channel_id',
        [now, now + 52 * hour, now + 4 * hour]));
    expect(keys, contains('COVERING INDEX idx_programme_stop_start_title'));
    expect(keys, isNot(contains('TEMP B-TREE')));
  });
}
