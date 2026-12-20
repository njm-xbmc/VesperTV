import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Owner, 2026-12-04: "it feels like the app has slow down on launch" (a
/// 5-guide update, ~211,000 programmes, 8.5 min on the Homatics, the guide's
/// reads waiting behind it), then "You can make the EPG lighter". Every
/// update rewrote every row; now only new and changed rows are written and
/// the ones a guide stopped sending are deleted at the end.
void main() {
  sqfliteFfiInit();

  late Database db;
  late EpgDatabase epg;

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await EpgDatabase.createSchema(db);
    epg = EpgDatabase(database: db);
  });

  tearDown(() => db.close());

  const hour = 3600000;
  EpgRow row(String ch, int h, {String? title, String? desc, int len = 1}) => (
        channelId: ch,
        startMs: h * hour,
        stopMs: (h + len) * hour,
        title: title ?? '$ch $h',
        image: null, description: desc ?? 'About $ch at $h',
      );

  /// A guide: [channels] x hours [from, to).
  List<EpgRow> guide(List<String> channels, int from, int to) => [
        for (final ch in channels)
          for (var h = from; h < to; h++) row(ch, h)
      ];

  /// One update of [url] with [rows], in batches of [batch].
  Future<EpgSyncRun> update(String url, List<EpgRow> rows,
      {int batch = 7}) async {
    final run = epg.startSync(url);
    for (var i = 0; i < rows.length; i += batch) {
      await epg.syncBatch(run,
          rows.sublist(i, i + batch > rows.length ? rows.length : i + batch));
    }
    await epg.finishSync(run);
    return run;
  }

  Future<Map<String, String>> stored() async {
    final rows = await db.rawQuery(
        'SELECT channel_id, start, stop, title, descr, source_url FROM programme '
        'ORDER BY channel_id, start');
    return {
      for (final r in rows)
        '${r['channel_id']}@${(r['start'] as int) ~/ hour}':
            '${(r['stop'] as int) ~/ hour}|${r['title']}|${r['descr']}|${r['source_url']}'
    };
  }

  test('the same guide again writes nothing', () async {
    final rows = guide(['a', 'b', 'c'], 0, 10);
    final first = await update('g1', rows);
    expect(first.written, 30);
    final before = await stored();
    final again = await update('g1', rows);
    expect((again.written, again.unchanged, again.removed), (0, 30, 0));
    expect(await stored(), before);
  });

  test('only the changed, new and gone rows are touched', () async {
    await update('g1', guide(['a', 'b'], 0, 10));
    // The window moved 2 hours (0-1 gone past, 10-11 new), a@5 got a new
    // title, b@7 runs 2 hours and b@8 is gone.
    final next = [
      for (var h = 2; h < 12; h++)
        h == 5 ? row('a', 5, title: 'Breaking news') : row('a', h),
      for (var h = 2; h < 12; h++)
        if (h == 7) row('b', 7, len: 2) else if (h != 8) row('b', h),
    ];
    final run = await update('g1', next);
    // New: a@10, a@11, b@10, b@11; changed: a@5, b@7.
    expect((run.written, run.unchanged), (6, 13));
    // Gone: a@0, a@1, b@0, b@1 (past) and b@8.
    expect(run.removed, 5);
    final s = await stored();
    expect(s['a@5'], startsWith('6|Breaking news|'));
    expect(s['b@7'], startsWith('9|b 7|'));
    expect(s.containsKey('b@8'), isFalse);
    expect(s.containsKey('a@0'), isFalse);
    expect(s.keys.where((k) => k.startsWith('a@')), hasLength(10));
  });

  test('rows gone past are left to the trim, not deleted one by one', () async {
    await update('g1', guide(['a', 'b'], 0, 10));
    // The reader keeps what ends after hour 2: 0 and 1 aren't sent again.
    final run = epg.startSync('g1', keepFrom: (_) => 2 * hour);
    await epg.syncBatch(run, guide(['a', 'b'], 2, 12));
    await epg.finishSync(run);
    expect((run.written, run.removed), (4, 0));
    expect((await stored()).containsKey('a@0'), isTrue,
        reason: 'until the trim');
    // The trim keeps a row ending right at its cutoff (the next one takes it).
    await epg.deleteEndedBefore(2 * hour + 1);
    final s = await stored();
    expect(s.containsKey('a@0'), isFalse);
    expect(s.containsKey('a@1'), isFalse);
    expect(s.keys.where((k) => k.startsWith('a@')), hasLength(10));
  });

  test("a channel the guide no longer fills goes; another guide's rows stay",
      () async {
    await update('g1', guide(['a', 'b'], 0, 4));
    await update('g2', guide(['x'], 0, 4));
    final run = await update('g1', guide(['a'], 0, 4));
    expect(run.channelsGone, 1);
    expect(run.removed, 4);
    final s = await stored();
    expect(s.keys.where((k) => k.startsWith('b@')), isEmpty);
    expect(s.keys.where((k) => k.startsWith('x@')), hasLength(4));
    expect(s['x@0'], endsWith('|g2'));
  });

  test("another guide's row on the same channel and hour is taken over",
      () async {
    await update('g2', [row('a', 3, title: 'From g2')]);
    final run = await update('g1', guide(['a'], 0, 5));
    expect(run.written, 5, reason: 'a@3 was g2s: written as g1s');
    final s = await stored();
    expect(s['a@3'], '4|a 3|About a at 3|g1');
    // And g2 dropping it later leaves g1's row alone.
    await update('g2', [row('z', 1)]);
    expect((await stored())['a@3'], endsWith('|g1'));
  });

  test('rows from before the update (no value) are written once more',
      () async {
    final rows = guide(['a', 'b'], 0, 5);
    await epg.insertBatch(rows, 'g1', 1); // the old way: no value stored
    final first = await update('g1', rows);
    expect((first.written, first.removed), (10, 0));
    final second = await update('g1', rows);
    expect((second.written, second.unchanged), (0, 10));
  });

  test('a guide listed by time, not by channel, gives the same result',
      () async {
    final byChannel = guide(['a', 'b', 'c'], 0, 6);
    final byTime = [...byChannel]..sort((x, y) => x.startMs != y.startMs
        ? x.startMs.compareTo(y.startMs)
        : x.channelId.compareTo(y.channelId));
    await update('g1', byChannel, batch: 4);
    final before = await stored();
    final again = await update('g1', byTime, batch: 4);
    expect((again.written, again.removed), (0, 0));
    expect(await stored(), before);
    // A moved programme in a time-ordered guide.
    final moved = [
      for (final r in byTime)
        if (r.channelId == 'b' && r.startMs == 2 * hour)
          row('b', 2, title: 'Late film', len: 1)
        else
          r
    ];
    final run = await update('g1', moved, batch: 3);
    expect((run.written, run.removed), (1, 0));
    expect((await stored())['b@2'], startsWith('3|Late film|'));
  });

  test('the value changes with the end, the title and the description', () {
    final base = EpgDatabase.rowHash(10, 'News', 'Today');
    expect(EpgDatabase.rowHash(10, 'News', 'Today'), base);
    expect(EpgDatabase.rowHash(11, 'News', 'Today'), isNot(base));
    expect(EpgDatabase.rowHash(10, 'News!', 'Today'), isNot(base));
    expect(EpgDatabase.rowHash(10, 'News', 'today'), isNot(base));
    expect(EpgDatabase.rowHash(10, 'News', null), isNot(base));
    expect(EpgDatabase.rowHash(10, 'News', ''),
        isNot(EpgDatabase.rowHash(10, 'News', null)));
    expect(EpgDatabase.rowHash(10, 'NewsT', 'oday'), isNot(base),
        reason: 'title and description kept apart');
  });

  test('a guide database from before gets the value column, rows kept',
      () async {
    final old = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath,
        options: OpenDatabaseOptions(singleInstance: false));
    addTearDown(old.close);
    await old.execute('''
      CREATE TABLE programme (
        channel_id TEXT NOT NULL, start INTEGER NOT NULL, stop INTEGER NOT NULL,
        title TEXT NOT NULL, descr TEXT, source_url TEXT NOT NULL,
        gen INTEGER NOT NULL, PRIMARY KEY (channel_id, start)) WITHOUT ROWID''');
    await old.execute(
        "INSERT INTO programme VALUES ('a', 0, 1, 'Old', NULL, 'g1', 5)");
    await EpgDatabase.upgradeSchema(old, 3);
    final r = (await old.rawQuery('SELECT title, h FROM programme')).single;
    expect(r['title'], 'Old');
    expect(r['h'], isNull);
    final epgOld = EpgDatabase(database: old);
    final run = epgOld.startSync('g1');
    await epgOld.syncBatch(run, [
      (channelId: 'a', startMs: 0, stopMs: 1, title: 'Old', image: null, description: null)
    ]);
    await epgOld.finishSync(run);
    expect(run.written, 1, reason: 'no value yet: written once');
  });
}
