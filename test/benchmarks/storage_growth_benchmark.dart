// Run manually (not part of the normal suite):
//   flutter test test/benchmarks/storage_growth_benchmark.dart
//
// How the catalog and guide files grow over content / guide updates, through
// the app's real write paths (CatalogDatabase's category replace with its
// bulk-write search index drop, EpgDatabase's sync / trim / title list), at
// the owner's sizes (LOG-CD29S7): one playlist of 279k movies + 40k shows,
// a guide of ~300k programmes. Prints, after each update: its time, the
// database file, its WAL, and the free pages inside the file; then the
// timings of the reads the app makes (median of several runs).
//
//   BENCH_SCALE=0.25   a quarter of everything (quick runs)
//   BENCH_UPDATES=5    updates after the first load
//   BENCH_ANDROID=1    the main connections get Android's framework limits
//                      (journal_size_limit 512 KB, wal_autocheckpoint 100)
//   BENCH_READER=1     a second connection holds a read snapshot through
//                      each guide update (Android's guide reader in a long
//                      query)
//   BENCH_ONLY=catalog / guide
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/xtream_series.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:nox_iptv/utils/title_search.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _playlist = '1793984736743540';

final _env = Platform.environment;
final double _scale = double.tryParse(_env['BENCH_SCALE'] ?? '') ?? 1;
final int _updates = int.tryParse(_env['BENCH_UPDATES'] ?? '') ?? 5;
final bool _android = _env['BENCH_ANDROID'] == '1';
final bool _reader = _env['BENCH_READER'] == '1';
final String? _only = _env['BENCH_ONLY'];

const _words = [
  'star',
  'night',
  'love',
  'dark',
  'city',
  'last',
  'blood',
  'house',
  'king',
  'war',
  'man',
  'girl',
  'day',
  'life',
  'world',
  'time',
  'river',
  'ghost',
  'road',
  'fire',
  'secret',
  'game',
  'black',
  'summer',
  'dead',
  'heart',
  'storm',
  'little',
  'wild',
  'lost',
  'home',
  'moon',
  'christmas',
  'island',
];

String _title(int id) =>
    '${_words[id % _words.length]} ${_words[(id ~/ 7) % _words.length]} '
    '${_words[(id ~/ 53) % _words.length]} $id (${1970 + id % 56})';

/// The owner's biggest playlist: 38 movie categories, 31 show categories,
/// a few big ones.
List<int> _split(int total, int parts) {
  final weights = [for (var i = 0; i < parts; i++) 1 + (i * 37 % 11)];
  final sum = weights.fold<int>(0, (a, b) => a + b);
  final out = [for (final w in weights) total * w ~/ sum];
  out[0] += total - out.fold<int>(0, (a, b) => a + b);
  return out;
}

Channel _movie(int category, int id, int update) => Channel(
      id: '$_playlist::xt_vod_$id',
      rawId: 'xt_vod_$id',
      playlistId: _playlist,
      name: _title(id),
      group: 'Movies $category',
      url: 'http://provider.example.com:8080/movie/user123/pass456/$id.mkv',
      logoUrl: 'https://image.tmdb.org/t/p/w600_and_h900_bestv2/'
          '${id.toRadixString(36).padLeft(27, 'x')}.jpg',
      onDemand: true,
      rating: '${5 + id % 5}.${id % 10}',
      addedAt: DateTime(2026, 1, 1).add(Duration(minutes: id)),
      tmdbId: '${100000 + id}',
      providerYear: 1970 + id % 56,
    );

XtreamSeries _show(int category, int id) => XtreamSeries(
      seriesId: id,
      playlistId: _playlist,
      name: _title(id + 900000),
      categoryId: 'Shows $category',
      coverUrl: 'https://image.tmdb.org/t/p/w600_and_h900_bestv2/'
          '${id.toRadixString(36).padLeft(27, 'y')}.jpg',
      rating: '${5 + id % 5}.${id % 10}',
      addedAt: DateTime(2026, 1, 1).add(Duration(minutes: id)),
      tmdbId: '${200000 + id}',
    );

class _Files {
  _Files(this.main, this.wal, this.pages, this.free, this.pageSize);
  final int main, wal, pages, free, pageSize;
  @override
  String toString() =>
      'file ${_mb(main)} MB, WAL ${_mb(wal)} MB, free pages $free of $pages '
      '(${(100 * free / math.max(1, pages)).toStringAsFixed(1)} %, '
      '${_mb(free * pageSize)} MB)';
}

String _mb(int bytes) => (bytes / 1048576).toStringAsFixed(1);

Future<_Files> _files(Database db, String path) async {
  int first(List<Map<String, Object?>> r) => r.first.values.first as int;
  final pages = first(await db.rawQuery('PRAGMA page_count'));
  final free = first(await db.rawQuery('PRAGMA freelist_count'));
  final size = first(await db.rawQuery('PRAGMA page_size'));
  int len(String p) => File(p).existsSync() ? File(p).lengthSync() : 0;
  return _Files(len(path), len('$path-wal'), pages, free, size);
}

Future<void> _androidLimits(Database db) async {
  if (!_android) return;
  await db.rawQuery('PRAGMA journal_size_limit=524288');
  await db.rawQuery('PRAGMA wal_autocheckpoint=100');
}

Future<int> _median(Future<void> Function() read, {int runs = 7}) async {
  await read(); // warm
  final times = <int>[];
  for (var i = 0; i < runs; i++) {
    final w = Stopwatch()..start();
    await read();
    times.add(w.elapsedMicroseconds);
  }
  times.sort();
  return times[times.length ~/ 2];
}

String _ms(int us) => (us / 1000).toStringAsFixed(1);

// ignore: avoid_print
void _say(String line) => print(line);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('catalog growth over content updates', () async {
    if (_only != null && _only != 'catalog') return;
    final dir = await Directory.systemTemp.createTemp('vesper_storage_');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/nox_catalog.db';
    final catalog = CatalogDatabase(databasePath: path);
    // The same connection the class uses (sqflite: one instance per path).
    await catalog.ping();
    final db = await databaseFactory.openDatabase(path);
    await _androidLimits(db);

    final movieCats = _split((278969 * _scale).round(), 38);
    final showCats = _split((39605 * _scale).round(), 31);
    var nextId = 0;
    final movieIds = [
      for (final n in movieCats) [for (var i = 0; i < n; i++) nextId++]
    ];
    var nextShow = 0;
    final showIds = [
      for (final n in showCats) [for (var i = 0; i < n; i++) nextShow++]
    ];
    final rnd = math.Random(7);

    Future<int> update(int u) async {
      final w = Stopwatch()..start();
      await catalog.beginBulkWrite();
      try {
        for (var c = 0; c < movieIds.length; c++) {
          final ids = movieIds[c];
          if (u > 0) {
            // A provider's day: 0.2 % gone, 0.5 % new, in every category.
            ids.removeWhere((id) => (id * 7 + u) % 500 == 0);
            ids.addAll([
              for (var i = 0; i < math.max(1, ids.length ~/ 200); i++) nextId++
            ]);
          }
          await catalog.upsertVodCategory(
              _playlist, 'Movies $c', [for (final id in ids) _movie(c, id, u)],
              sig: 'v$u');
        }
        for (var c = 0; c < showIds.length; c++) {
          final ids = showIds[c];
          if (u > 0) {
            ids.removeWhere((id) => (id * 7 + u) % 500 == 0);
            ids.addAll([
              for (var i = 0; i < math.max(1, ids.length ~/ 200); i++)
                nextShow++
            ]);
          }
          await catalog.upsertSeriesCategory(
              _playlist, 'Shows $c', [for (final id in ids) _show(c, id)],
              sig: 's$u');
        }
        await catalog.pruneUnlistedCategories('vod_channels', _playlist,
            {for (var c = 0; c < movieIds.length; c++) 'Movies $c'});
      } finally {
        await catalog.endBulkWrite();
      }
      // The log emptied after the update (CatalogDatabase.afterBigWrite).
      await catalog.debugAfterBigWrite;
      return w.elapsedMilliseconds;
    }

    // TMDB fills in dates and pictures between updates (rows get longer).
    Future<void> enrich() async {
      final all = [for (final l in movieIds) ...l];
      for (var i = 0; i < 2000 * _scale; i++) {
        final id = all[rnd.nextInt(all.length)];
        await catalog.setVodTmdb('$_playlist::xt_vod_$id',
            releaseDate: DateTime(1990 + id % 30),
            posterUrl: 'https://image.tmdb.org/t/p/w342/'
                '${id.toRadixString(36).padLeft(27, 'p')}.jpg',
            backdropUrl: 'https://image.tmdb.org/t/p/w1280/'
                '${id.toRadixString(36).padLeft(27, 'b')}.jpg',
            checkedMs: 1);
      }
    }

    final rows = movieCats.fold<int>(0, (a, b) => a + b) +
        showCats.fold<int>(0, (a, b) => a + b);
    _say('CATALOG scale=$_scale android=$_android rows=$rows');
    var ms = await update(0);
    _say('  load      ${ms}ms  ${await _files(db, path)}');
    final times = <int>[];
    for (var u = 1; u <= _updates; u++) {
      await enrich();
      ms = await update(u);
      times.add(ms);
      _say('  update $u  ${ms}ms  ${await _files(db, path)}');
    }
    _say('  updates total ${times.fold<int>(0, (a, b) => a + b)}ms');

    // The reads the app makes.
    final ids = [_playlist];
    final category = await _median(
        () => catalog.getVodCategory(_playlist, 'Movies 3', limit: 300));
    final search = await _median(() => catalog.searchVod('dark river', ids));
    final searchShows =
        await _median(() => catalog.searchSeries('ghost island', ids));
    final recent =
        await _median(() => catalog.getRecentlyAddedVod(ids, limit: 30));
    final whatsNew = await _median(() => catalog.vodTitleCandidates([
          for (var i = 0; i < 40; i++) TitleSearch(_title(i * 997)).terms,
        ], ids));
    _say('  reads (median ms): category300 ${_ms(category)}, '
        'search ${_ms(search)}, searchShows ${_ms(searchShows)}, '
        'recentlyAdded ${_ms(recent)}, whatsNew40 ${_ms(whatsNew)}');
    final cw = Stopwatch()..start();
    final (outcome, before, after) =
        await catalog.compact(freeStorage: -1, force: true);
    _say('  compact now: $outcome ${_mb(before.onDisk)} -> '
        '${_mb(after.onDisk)} MB in ${cw.elapsedMilliseconds} ms');
    await catalog.close();
  }, timeout: const Timeout(Duration(minutes: 60)));

  test('guide growth over guide updates', () async {
    if (_only != null && _only != 'guide') return;
    final dir = await Directory.systemTemp.createTemp('vesper_storage_');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/vesper_epg.db';
    final db = await databaseFactory.openDatabase(path);
    await _androidLimits(db);
    await EpgDatabase.configure(db);
    await EpgDatabase.createSchema(db);
    final epg = EpgDatabase(database: db);

    final channels = (7500 * _scale).round();
    const hour = 3600000;
    final base = DateTime.utc(2026, 12, 18).millisecondsSinceEpoch;
    bool catchup(int c) => c % 10 == 0;
    const url = 'http://provider.example.com/xmltv.php?u=x';

    List<EpgRow> guideAt(int now, int u) => [
          for (var c = 0; c < channels; c++)
            for (var slot = (now - (catchup(c) ? 24 : 2) * hour) ~/ hour;
                slot < (now + 36 * hour) ~/ hour;
                slot++)
              (
                channelId: 'channel$c.ca',
                startMs: slot * hour,
                stopMs: (slot + 1) * hour,
                title: 'Show ${(c * 31 + slot * 7) % 8000}',
                image: null,
                description: 'Episode ${slot % 40}: '
                    '${(c * 7 + slot + ((c + slot) % 10 == 0 ? u : 0)) % 97} '
                    'about a family, a town and a long winter, with a guest '
                    'who arrives late. '
                    '${'More about it. ' * ((c + slot) % 6)}',
              )
        ];

    Database? held;
    final checkpointMs = <int>[];
    Future<int> update(int u, int now) async {
      final w = Stopwatch()..start();
      if (_reader) {
        held = await databaseFactory.openDatabase(path,
            options: OpenDatabaseOptions(singleInstance: false));
        await held!.execute('BEGIN');
        await held!.rawQuery('SELECT COUNT(*) FROM programme');
      }
      final rows = guideAt(now, u);
      final run = epg.startSync(url,
          keepFrom: (id) =>
              now -
              (id.startsWith('channel') &&
                          catchup(int.parse(id.substring(7, id.length - 3)))
                      ? 24
                      : 2) *
                  hour);
      for (var i = 0; i < rows.length; i += 1000) {
        await epg.syncBatch(
            run, rows.sublist(i, math.min(rows.length, i + 1000)));
      }
      await epg.finishSync(run);
      if (held != null) {
        await held!.execute('COMMIT');
        await held!.close();
        held = null;
      }
      await epg.deleteEndedBefore(now - 2 * hour, keep: {
        for (var c = 0; c < channels; c++)
          if (catchup(c)) 'channel$c.ca': now - 24 * hour
      });
      if (await epg.hasTitleIndex()) await epg.rebuildTitleList();
      // EpgService's update end.
      final c = Stopwatch()..start();
      await epg.afterUpdate();
      checkpointMs.add(c.elapsedMilliseconds);
      return w.elapsedMilliseconds;
    }

    var now = base;
    _say('GUIDE scale=$_scale android=$_android reader=$_reader '
        'channels=$channels');
    var ms = await update(0, now);
    final count =
        (await db.rawQuery('SELECT COUNT(*) AS n FROM programme')).first['n'];
    _say('  load      ${ms}ms  $count programmes  ${await _files(db, path)}');
    final times = <int>[];
    for (var u = 1; u <= _updates; u++) {
      now += 6 * hour;
      ms = await update(u, now);
      times.add(ms);
      _say('  update $u  ${ms}ms  ${await _files(db, path)}');
    }
    _say('  updates total ${times.fold<int>(0, (a, b) => a + b)}ms');

    final visible = [for (var c = 0; c < 60; c++) 'channel${c * 3}.ca'];
    final window = await _median(() => epg.programmesFor(visible, now));
    final slice =
        await _median(() => epg.programmesBetween(now, now + 3 * hour));
    final search = await _median(() async {
      final titles =
          await epg.titlesFromList(TitleSearch('show 12').terms, 'show12', now);
      await epg.programmesOfTitles(
          titles.take(60).toList(), now, now + 7 * 24 * hour);
    });
    _say('  reads (median ms): timeline60 ${_ms(window)}, '
        'nowNextSlice ${_ms(slice)}, programmeSearch ${_ms(search)}');
    _say('  log emptied after each update: $checkpointMs ms');
    final cw = Stopwatch()..start();
    final (outcome, before, after) =
        await epg.compact(freeStorage: -1, force: true);
    _say('  compact now: $outcome ${_mb(before.onDisk)} -> '
        '${_mb(after.onDisk)} MB in ${cw.elapsedMilliseconds} ms');
    await db.close();
  }, timeout: const Timeout(Duration(minutes: 60)));

  test('M3U catalog growth over imports', () async {
    if (_only != 'm3u') return;
    final dir = await Directory.systemTemp.createTemp('vesper_storage_');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/nox_catalog.db';
    final catalog = CatalogDatabase(databasePath: path);
    await catalog.ping();
    final db = await databaseFactory.openDatabase(path);
    await _androidLimits(db);
    const m3u = 'm3u1';
    final movies = (120000 * _scale).round();
    final shows = (8000 * _scale).round();
    var gone = <int>{};
    var extra = 0;
    Future<int> import(int u) async {
      final w = Stopwatch()..start();
      final mark = 1000 + u;
      final bulk =
          await catalog.searchRowCount(m3u) >= catalog.bulkWriteRows || u == 0;
      if (bulk) await catalog.beginBulkWrite(dropNow: true);
      try {
        await catalog.bulkWrites(true);
        var vod = <Map<String, Object?>>[];
        var series = <Map<String, Object?>>[];
        var eps = <Map<String, Object?>>[];
        Future<void> flush() async {
          await catalog.writeM3uRows(vod: vod, series: series, episodes: eps);
          vod = [];
          series = [];
          eps = [];
        }

        for (var i = 0; i < movies + extra; i++) {
          if (gone.contains(i)) continue;
          final c = Channel(
              id: '$m3u::ch_$i',
              rawId: 'ch_$i',
              playlistId: m3u,
              name: _title(i),
              group: 'VOD ${i % 60}',
              url: 'http://provider.example.com/movie/u/p/$i.mkv',
              logoUrl: 'http://provider.example.com/logo/'
                  '${i.toRadixString(36).padLeft(20, 'l')}.jpg',
              onDemand: true);
          vod.add(CatalogDatabase.vodRow(c.group, c, importMark: mark));
          if (vod.length >= 2000) await flush();
        }
        for (var s = 0; s < shows; s++) {
          final show = XtreamSeries(
              seriesId: s,
              playlistId: m3u,
              name: _title(s + 500000),
              categoryId: 'Series ${s % 40}');
          series.add(CatalogDatabase.seriesRow(show.categoryId, show,
              importMark: mark));
          for (var e = 0; e < 25; e++) {
            final ep = Channel(
                id: '$m3u::ch_ep_${s}_$e',
                rawId: 'ch_ep_${s}_$e',
                playlistId: m3u,
                name: '${_title(s + 500000)} S01 E$e',
                group: 'Series ${s % 40}',
                url: 'http://provider.example.com/series/u/p/${s}_$e.mkv',
                onDemand: true);
            eps.add(CatalogDatabase.episodeRow(ep,
                seriesId: s, season: 1, episode: e, importMark: mark));
          }
          if (eps.length >= 4000) await flush();
        }
        await flush();
        await catalog.finishM3uImport(m3u, mark);
      } finally {
        await catalog.bulkWrites(false);
        if (bulk) await catalog.endBulkWrite();
      }
      // The next day: 0.2 % gone, 0.5 % new.
      gone = {
        for (var i = 0; i < movies + extra; i++)
          if ((i * 7 + u) % 500 == 0) i
      };
      extra += movies ~/ 200;
      return w.elapsedMilliseconds;
    }

    _say('M3U scale=$_scale android=$_android movies=$movies shows=$shows '
        'episodes=${shows * 25}');
    var ms = await import(0);
    _say('  load      ${ms}ms  ${await _files(db, path)}');
    for (var u = 1; u <= _updates; u++) {
      ms = await import(u);
      _say('  import $u  ${ms}ms  ${await _files(db, path)}');
    }
    await catalog.close();
  }, timeout: const Timeout(Duration(minutes: 60)));
}
