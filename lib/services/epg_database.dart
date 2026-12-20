import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../utils/title_search.dart';
import 'app_database_open.dart';
import 'db_maintenance.dart';
import 'perf_diagnostics.dart';
import 'sports_text.dart';

/// One programme row as stored in [EpgDatabase] — times are epoch
/// milliseconds (UTC), so reading a row back never goes through
/// `DateTime.parse` (the old JSON cache paid ~430k of those per cold start).
typedef EpgRow = ({
  String channelId,
  int startMs,
  int stopMs,
  String title,
  String? description,

  /// The guide's own picture for it (`<icon>` / `<image>`, a web link):
  /// set on rows going in only. Rows read back carry null; the picture is
  /// asked one programme at a time ([EpgDatabase.imageAt]).
  String? image,
});

/// On-disk EPG store — replaces the single big JSON cache file that
/// `EpgService.init()` used to fully decode on every cold start (measured
/// ~58 s on a Formuler before the guide appeared). The guide is now only
/// ever *queried* for the channels actually on screen, the same way the
/// VOD/series catalog moved into [CatalogDatabase].
///
/// Only a rolling window is kept (see `AppConstants.epgPastRetention` /
/// `epgFutureWindow`) — the past side is a constant on purpose so a later
/// catch-up feature can simply widen it.
///
/// Fully re-derivable from the EPG URLs, so a database that won't open is
/// deleted and recreated rather than surfaced as an error.
class EpgDatabase {
  EpgDatabase({@visibleForTesting Database? database}) : _db = database;
  Database? _db;
  String? _path;

  Future<Database> get _database async {
    final existing = _db;
    if (existing != null) return existing;
    // Application *support* dir, not the temporary/cache dir the old JSON
    // file lived in: Android may purge the cache dir at any time, which
    // left the guide empty until the next refresh.
    final dir = await getApplicationSupportDirectory();
    final path = p.join(dir.path, 'vesper_epg.db');
    try {
      _db = await _open(path);
    } catch (e) {
      debugPrint('EpgDatabase: reopening from scratch after $e');
      await deleteDatabase(path);
      _db = await _open(path);
    }
    _path = path;
    return _db!;
  }

  // ---- the read connection (Android) ----------------------------------------

  /// Android: the guide's reads go through a second, read-only connection.
  /// sqflite runs one connection's calls one after another, so every guide
  /// read waited behind the update's write batches: the next hours'
  /// programmes took 17.6 s and Android said the database was "locked for
  /// 10 s" (owner's Homatics, 2026-12-04, a 5-guide update). With the
  /// write-ahead log a reader reads the last saved state while a write goes
  /// on, and sqflite gives each connection its own worker thread (main.dart
  /// asks for 4). Off for a database handed in (tests) and elsewhere; a
  /// reader that won't open or fails a read hands back to the main one.
  bool _readerOff = !_androidReader;
  static bool get _androidReader => !kIsWeb && Platform.isAndroid;
  Database? _reader;
  Future<Database?>? _readerOpening;

  Future<Database> get _readDb async {
    final main = await _database;
    if (_readerOff) return main;
    final reader = _reader ?? await (_readerOpening ??= _openReader());
    return reader ?? main;
  }

  /// Tests (Android only has a read connection of its own).
  @visibleForTesting
  set debugReader(Database reader) {
    _reader = reader;
    _readerOff = false;
  }

  @visibleForTesting
  bool get debugReaderOff => _readerOff;

  Future<Database?> _openReader() async {
    try {
      final path = _path;
      if (path == null) {
        _readerOff = true;
        return null;
      }
      final reader = await databaseFactory.openDatabase(path,
          options: OpenDatabaseOptions(readOnly: true, singleInstance: false));
      _reader = reader;
      debugPrint('EpgDatabase: guide reads on their own connection');
      return reader;
    } catch (e) {
      _readerOff = true;
      debugPrint('EpgDatabase: read connection unavailable: $e');
      return null;
    }
  }

  /// [sql] on the read connection; on any error there, once more on the
  /// main one (and the reader is dropped for the rest of the run).
  Future<List<Map<String, Object?>>> _read(String sql,
      [List<Object?>? args]) async {
    final db = await _readDb;
    try {
      return await db.rawQuery(sql, args);
    } catch (e) {
      final main = await _database;
      if (identical(db, main)) rethrow;
      _readerOff = true;
      debugPrint('EpgDatabase: read connection failed ($e): main one');
      return main.rawQuery(sql, args);
    }
  }

  Future<Database> _open(String path) => openAppDatabase(
        path,
        version: 5,
        // Write-ahead log, as CatalogDatabase: a commit appends to one file
        // instead of copying pages to a rollback journal and syncing both.
        // A provider's guide refresh (~255k programmes) took 3.5 min on a
        // Google TV Streamer, 0.5-3 s per 1000-row commit (LOG-QSG4PB).
        // Optional: a failure keeps the old mode.
        onConfigure: configure,
        // The sports index is built lazily, outside cold-start guide loading.
        // 3: stop -> (stop, start), see [createSchema] (built once).
        // 4: `h`, what a row says ([rowHash]): a guide update writes only
        // the rows that changed ([syncBatch]). Adding a column rewrites
        // nothing; old rows have none and are written once more.
        // 5: the guide's own programme pictures ([imageAt]): `img` names a
        // row of `programme_image`, each address stored once.
        onUpgrade: (db, oldVersion, newVersion) =>
            upgradeSchema(db, oldVersion),
        onCreate: (db, version) => createSchema(db),
      );

  /// The main connection's setup (tests open theirs with it too).
  @visibleForTesting
  static Future<void> configure(Database db) async {
    try {
      await db.rawQuery('PRAGMA journal_mode=WAL');
      await db.rawQuery('PRAGMA synchronous=NORMAL');
    } catch (e) {
      debugPrint('EpgDatabase: WAL skipped: $e');
    }
    // Without a limit the log stayed at the biggest update it ever held:
    // 92 MB on a computer, 700 MB when the reader held a snapshot through
    // a first load (test/benchmarks/storage_growth_benchmark.dart).
    await DbMaintenance.limitJournal(db);
  }

  /// After a guide update: the write-ahead log goes into the file and is
  /// emptied, on the database's own thread. A guide read on the Android
  /// read connection in the middle of a query leaves it for a later try.
  Future<bool> afterUpdate() async {
    try {
      return await DbMaintenance.truncateWal(await _database, label: 'guide');
    } catch (e) {
      debugPrint('EpgDatabase: log not emptied: $e');
      return false;
    }
  }

  /// The file's size, its log and its free pages (Storage page, Send log).
  Future<DbFileStats> fileStats() async {
    final db = await _database;
    return DbMaintenance.stats(db, db.path);
  }

  /// SQLite's VACUUM (Storage page): see [DbMaintenance.compact].
  Future<(CompactOutcome, DbFileStats, DbFileStats)> compact(
      {required int freeStorage,
      bool force = false,
      bool copyInMemory = false}) async {
    final db = await _database;
    _invalidateSports();
    return DbMaintenance.compact(db, db.path,
        label: 'guide',
        freeStorage: freeStorage,
        force: force,
        copyInMemory: copyInMemory);
  }

  /// Programmes stored, and those that ended before [beforeMs] (kept for
  /// catch-up channels): the Shorter TV guide's estimate.
  Future<(int, int)> programmeCounts(int beforeMs) async {
    final db = await _database;
    final all = await db.rawQuery('SELECT COUNT(*) AS n FROM programme');
    final past = await db.rawQuery(
        'SELECT COUNT(*) AS n FROM programme WHERE stop < ?', [beforeMs]);
    return (all.first['n'] as int? ?? 0, past.first['n'] as int? ?? 0);
  }

  /// From [oldVersion] to the current schema.
  @visibleForTesting
  static Future<void> upgradeSchema(Database db, int oldVersion) async {
    if (oldVersion < 3) {
      await db.execute('CREATE INDEX IF NOT EXISTS '
          'idx_programme_stop_start ON programme(stop, start)');
      await db.execute('DROP INDEX IF EXISTS idx_programme_stop');
    }
    if (oldVersion < 4) {
      await db.execute('ALTER TABLE programme ADD COLUMN h INTEGER');
    }
    if (oldVersion < 5) {
      await db.execute('ALTER TABLE programme ADD COLUMN img INTEGER');
      await createImageTable(db);
    }
  }

  /// The guide's programme pictures (`<icon>` / `<image>`, Teamarr's game
  /// posters): each address once (a show's picture repeats on every airing;
  /// a 700k-programme guide with one per row would otherwise keep the same
  /// links hundreds of times over), named by a programme's `img`. Rows no
  /// programme names any more go after each trim ([_dropUnusedImages]).
  @visibleForTesting
  static Future<void> createImageTable(DatabaseExecutor db) => db.execute(
      'CREATE TABLE IF NOT EXISTS programme_image '
      '(id INTEGER PRIMARY KEY, url TEXT NOT NULL UNIQUE)');

  @visibleForTesting
  static Future<void> createSchema(Database db) async {
    // (channel_id, start) is the natural key and also exactly the
    // lookup every read does — WITHOUT ROWID stores rows in that
    // order, so "programmes for these channels" is an index range
    // scan with no extra table lookup.
    await db.execute('''
            CREATE TABLE programme (
              channel_id TEXT NOT NULL,
              start INTEGER NOT NULL,
              stop INTEGER NOT NULL,
              title TEXT NOT NULL,
              descr TEXT,
              source_url TEXT NOT NULL,
              gen INTEGER NOT NULL,
              h INTEGER,
              img INTEGER,
              PRIMARY KEY (channel_id, start)
            ) WITHOUT ROWID
          ''');
    await createImageTable(db);
    // (stop, start): the launch's "on in the next hours" slice is answered
    // inside the index (13 s on the Homatics with stop alone, owner
    // 2026-11-19); "stop > x" queries use it like the old stop index.
    // + channel_id, title (2026-12-08): Search's programmes sieve the
    // titles inside it too ([titlesMatching]); channel_id before title keeps
    // the slice's ORDER BY stop, start, channel_id answered by the index. A guide from before gets it from
    // [buildSearchIndex], off the launch.
    await db.execute(
        'CREATE INDEX $_searchIndex ON programme(stop, start, channel_id, title)');
    await db.execute(
        'CREATE INDEX idx_programme_source ON programme(source_url, gen)');
    await createTitleList(db);
  }

  Future<void> open() async => _database;

  /// Search's programme titles (LOG-63BD76, owner's work Fire Stick,
  /// 2026-12-08: one keystroke's LIKE sieve over the window's index entries
  /// took 26 s). `title_list`: each title once, folded with no spaces
  /// ([TitleSearch.key], what Search ranks by) and its last stop; remade
  /// after every guide update ([rebuildTitleList]). A keystroke reads only
  /// it, then the chosen titles' airings through (title, stop).
  @visibleForTesting
  static Future<void> createTitleList(DatabaseExecutor db) async {
    await db.execute('CREATE TABLE IF NOT EXISTS title_list ('
        'title TEXT PRIMARY KEY, joined TEXT NOT NULL, '
        'last_stop INTEGER NOT NULL) WITHOUT ROWID');
    await db.execute('CREATE INDEX IF NOT EXISTS $_titleIndex '
        'ON programme(title, stop)');
  }

  static const _titleIndex = 'idx_programme_title';

  /// `title_list` holds the guide (made since this build, and filled).
  bool _titleListReady = false;

  bool get titleListReady => _titleListReady;

  /// Remakes `title_list` from the programmes, on the main connection (an
  /// update's own work: [EpgService] calls it at the end of one, and
  /// [buildSearchIndex] once for a guide from before). The titles are
  /// folded off the UI isolate. Readers keep the old list until it commits.
  ///
  /// After the first time only the titles new since the last update come
  /// into Dart (to be folded): the rest is SQL on the connection (titles
  /// gone are removed, each title's last stop read again through (title,
  /// stop)). Reading and folding the whole list on the UI isolate cost
  /// ~74 ms on a PC, 1-3 s on a Fire Stick, after every update.
  Future<void> rebuildTitleList() async {
    try {
      final db = await _database;
      final watch = Stopwatch()..start();
      await createTitleList(db);
      // New titles only (all of them the first time), folded off the UI
      // isolate when there are many.
      final rows = await db.rawQuery(
          'SELECT p.title, MAX(p.stop) AS s FROM programme p '
          'WHERE NOT EXISTS (SELECT 1 FROM title_list t WHERE t.title = p.title) '
          'GROUP BY p.title');
      final titles = [for (final r in rows) r['title'] as String];
      final keys = titles.length < 2000
          ? foldTitleKeys(titles)
          : await compute(foldTitleKeys, titles);
      final read = watch.elapsedMilliseconds;
      await db.transaction((txn) async {
        await txn.execute('DELETE FROM title_list WHERE NOT EXISTS '
            '(SELECT 1 FROM programme p WHERE p.title = title_list.title)');
        await txn.execute('UPDATE title_list SET last_stop = (SELECT '
            'MAX(stop) FROM programme p WHERE p.title = title_list.title)');
        var batch = txn.batch();
        for (var i = 0; i < titles.length; i++) {
          // Replace: another remake (the one-time build beside an update's
          // end) may have added it since the read above.
          batch.insert(
              'title_list',
              {
                'title': titles[i],
                'joined': keys[i],
                'last_stop': rows[i]['s'],
              },
              conflictAlgorithm: ConflictAlgorithm.replace);
          if (i % 2000 == 1999) {
            await batch.commit(noResult: true);
            batch = txn.batch();
          }
        }
        await batch.commit(noResult: true);
      });
      _titleListReady =
          (await db.rawQuery('SELECT 1 FROM title_list LIMIT 1')).isNotEmpty;
      debugPrint('EpgDatabase: title list +${titles.length} new titles in '
          '${watch.elapsedMilliseconds} ms (new read + fold $read ms)');
    } catch (e) {
      debugPrint('EpgDatabase: title list not made: $e');
    }
  }

  /// Whether the (title, stop) index is there: a guide update then remakes
  /// the title list at its end (made with the search index otherwise).
  Future<bool> hasTitleIndex() async {
    try {
      return (await _read(
              "SELECT 1 FROM sqlite_master WHERE type = 'index' AND name = ?",
              [_titleIndex]))
          .isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Whether `title_list` exists and holds titles (checked once a run).
  Future<bool> checkTitleList() async {
    if (_titleListReady) return true;
    try {
      // The table first: a query on a missing one looks like a broken read
      // connection to [_read], which then drops it for the rest of the run.
      _titleListReady = (await _read("SELECT 1 FROM sqlite_master "
                  "WHERE type = 'table' AND name = 'title_list'"))
              .isNotEmpty &&
          (await _read('SELECT 1 FROM title_list LIMIT 1')).isNotEmpty;
    } catch (_) {
      _titleListReady = false;
    }
    return _titleListReady;
  }

  /// Up to [limit] titles airing until at least [fromMs] whose folded key
  /// holds every one of [terms] (folded words, [TitleSearch.terms]); those
  /// starting with [compact] first, then the shorter. One pass over
  /// `title_list`'s short strings, never the programmes.
  Future<List<String>> titlesFromList(
      List<String> terms, String compact, int fromMs,
      {int limit = 1000}) async {
    if (terms.isEmpty) return const [];
    final has = List.filled(terms.length, 'instr(joined, ?) > 0').join(' AND ');
    final rows = await _read(
        'SELECT title FROM title_list WHERE last_stop > ? AND $has '
        'ORDER BY substr(joined, 1, ?) = ? DESC, length(title) LIMIT ?',
        [fromMs, ...terms, compact.length, compact, limit]);
    return [for (final r in rows) r['title'] as String];
  }

  /// The airings of [titles] on between [fromMs] and [toMs], soonest first,
  /// at most [limit], through (title, stop): a few seeks per title.
  Future<List<EpgRow>> programmesOfTitles(
      List<String> titles, int fromMs, int toMs,
      {int limit = 300}) async {
    if (titles.isEmpty || toMs <= fromMs) return const [];
    final marks = List.filled(titles.length, '?').join(',');
    final rows = await _read(
        'SELECT p.channel_id, p.start, p.stop, p.title, p.descr FROM '
        '(SELECT channel_id, start FROM programme INDEXED BY $_titleIndex '
        'WHERE title IN ($marks) AND stop > ? AND start < ? '
        'ORDER BY start, channel_id LIMIT ?) k '
        'JOIN programme p ON p.channel_id = k.channel_id AND p.start = k.start '
        'ORDER BY p.start, p.channel_id',
        [...titles, fromMs, toMs, limit]);
    return [
      for (final r in rows)
        (
          channelId: r['channel_id'] as String,
          startMs: r['start'] as int,
          stopMs: r['stop'] as int,
          title: r['title'] as String,
          image: null, description: r['descr'] as String?,
        )
    ];
  }

  /// The longest programme a window query expects (its stop bound past the
  /// window's end): 2 days.
  static const _longest = 2 * Duration.millisecondsPerDay;

  // ---- Search's index ---------------------------------------------------------

  /// (stop, start, channel_id, title): [titlesMatching] reads the titles of a window inside
  /// the index. Without the title each row of the window was looked up in
  /// the table: ~320 ms per keystroke on a PC for a 154k-programme guide,
  /// ~5 ms with it (test/benchmarks/programme_search_benchmark.dart).
  static const _searchIndex = 'idx_programme_stop_start_title';
  bool _searchIndexReady = false;
  Future<void>? _searchIndexBuild;

  /// A guide saved before 2026-12-08 has (stop, start) only: builds the
  /// wider one once and drops the old (same first columns: every query that
  /// used it uses the new one). Seconds on a big guide on a box, on the main
  /// connection: [EpgService] calls it after the launch, never during a
  /// guide update.
  Future<void> buildSearchIndex() => _searchIndexBuild ??= () async {
        try {
          final db = await _database;
          final has = await db.rawQuery(
              "SELECT 1 FROM sqlite_master WHERE type = 'index' AND name = ?",
              [_searchIndex]);
          if (has.isEmpty) {
            final watch = Stopwatch()..start();
            await db.execute('CREATE INDEX IF NOT EXISTS $_searchIndex '
                'ON programme(stop, start, channel_id, title)');
            await db.execute('DROP INDEX IF EXISTS idx_programme_stop_start');
            debugPrint('EpgDatabase: search index built in '
                '${watch.elapsedMilliseconds} ms');
          }
          _searchIndexReady = true;
          // Search's title list, once for a guide from before it.
          if (!await checkTitleList()) {
            final watch = Stopwatch()..start();
            await createTitleList(db);
            debugPrint('EpgDatabase: title index built in '
                '${watch.elapsedMilliseconds} ms');
            await rebuildTitleList();
          }
        } catch (e) {
          _searchIndexBuild = null;
          debugPrint('EpgDatabase: search index not built: $e');
        }
      }();

  /// Whether [buildSearchIndex] is done (or the guide was made with it).
  bool get searchIndexReady => _searchIndexReady;

  @visibleForTesting
  bool? debugReadsApart;

  /// Whether Search can ask while a guide update writes: guide reads have
  /// their own connection (Android) and the search index is there (never
  /// built beside an update: building writes).
  Future<bool> canSearchBesideWrites() async {
    try {
      final apart =
          debugReadsApart ?? !identical(await _readDb, await _database);
      if (!apart) return false;
      if (!_searchIndexReady) {
        _searchIndexReady = (await _read(
                "SELECT 1 FROM sqlite_master WHERE type = 'index' AND name = ?",
                [_searchIndex]))
            .isNotEmpty;
      }
      return _searchIndexReady;
    } catch (e) {
      debugPrint('EpgDatabase: no search beside the update: $e');
      return false;
    }
  }

  /// Every programme for [channelIds] that hasn't ended before [minStopMs],
  /// ordered by channel then start. Chunked to stay under SQLite's bound
  /// parameter limit.
  Future<Map<String, List<EpgRow>>> programmesFor(
      List<String> channelIds, int minStopMs) async {
    final result = <String, List<EpgRow>>{};
    const chunk = 500;
    for (var i = 0; i < channelIds.length; i += chunk) {
      final ids = channelIds.sublist(
          i, i + chunk > channelIds.length ? channelIds.length : i + chunk);
      final placeholders = List.filled(ids.length, '?').join(',');
      final rows = await _read(
        'SELECT channel_id, start, stop, title, descr FROM programme '
        'WHERE channel_id IN ($placeholders) AND stop > ? '
        'ORDER BY channel_id, start',
        [...ids, minStopMs],
      );
      for (final r in rows) {
        final id = r['channel_id'] as String;
        (result[id] ??= []).add((
          channelId: id,
          startMs: r['start'] as int,
          stopMs: r['stop'] as int,
          title: r['title'] as String,
          image: null, description: r['descr'] as String?,
        ));
      }
    }
    return result;
  }

  /// Every channel's programmes overlapping [fromMs, toMs) — the small
  /// "now / next" slice `EpgService` preloads for *all* channels at startup
  /// (a few rows per channel instead of the whole window).
  Future<Map<String, List<EpgRow>>> programmesBetween(
      int fromMs, int toMs) async {
    // 13-16 s on the Homatics with ~8000 channels (owner, 2026-11-19), and
    // the time was the data, not the search: so descriptions only for
    // what's on at [fromMs] (the info cards and the player bar show them;
    // a guide row loads its own full rows). Bounded on stop too (programmes
    // up to 2 days long).
    //
    // Two steps (owner's work Fire Stick, LOG-XDMFCK, 2026-12-08: 20.7 s at
    // launch and 7-14 s every 15 minutes, 6,092 channels, 239k
    // programmes). One query naming `descr` read the table row of every
    // programme in the stop window before testing its start (~13k reads
    // scattered over the table: 330 ms on a PC). Now the slice comes off
    // the (stop, start, channel_id, title) index alone, then the
    // descriptions of only the programmes on now, looked up in the table's
    // own order (8 + 30 ms on that PC; test/benchmarks/epg_slice_benchmark).
    //
    // In pages, in the index's own order: each reply is decoded on the UI
    // isolate, and a guide row's query gets its turn between two of them.
    final maxStop = toMs + _longest;
    const page = 3000;
    final rows = <Map<String, Object?>>[];
    Map<String, Object?>? last;
    while (true) {
      final next = await _read(
          'SELECT channel_id, start, stop, title FROM programme '
          'WHERE stop > ? AND stop < ? AND start < ? '
          '${last == null ? '' : 'AND (stop > ? OR (stop = ? AND (start > ? '
              'OR (start = ? AND channel_id > ?)))) '}'
          'ORDER BY stop, start, channel_id LIMIT $page',
          [
            last == null ? fromMs : (last['stop'] as int) - 1,
            maxStop,
            toMs,
            if (last != null) ...[
              last['stop'],
              last['stop'],
              last['start'],
              last['start'],
              last['channel_id'],
            ],
          ]);
      rows.addAll(next);
      if (next.length < page) break;
      last = next.last;
    }
    final described = <String, String>{};
    for (final r in await _read(
        'SELECT p.channel_id, p.start, p.descr FROM '
        '(SELECT channel_id, start FROM programme '
        'WHERE stop > ? AND stop < ? AND start <= ? '
        'ORDER BY channel_id, start) k '
        'JOIN programme p ON p.channel_id = k.channel_id AND p.start = k.start '
        'WHERE p.descr IS NOT NULL',
        [fromMs, maxStop, fromMs])) {
      described['${r['channel_id']}\u0000${r['start']}'] = r['descr'] as String;
    }
    final result = <String, List<EpgRow>>{};
    for (final r in rows) {
      final id = r['channel_id'] as String;
      final start = r['start'] as int;
      (result[id] ??= []).add((
        channelId: id,
        startMs: start,
        stopMs: r['stop'] as int,
        title: r['title'] as String,
        image: null, description: start <= fromMs ? described['$id\u0000$start'] : null,
      ));
    }
    return result;
  }

  /// Programmes starting in [fromMs, toMs) whose title contains any of
  /// [terms] (case-insensitive) — the Sports tab's "find this game in the
  /// guide" lookup, one scan for a whole day of games rather than one per
  /// game. Chunked to stay under SQLite's bound parameter limit.
  Future<List<EpgRow>> programmesStartingWithTitle(
      int fromMs, int toMs, List<String> terms) async {
    if (terms.isEmpty || toMs <= fromMs) return const [];
    final watch = Stopwatch()..start();
    final result = <EpgRow>[];
    const sliceMs = 6 * Duration.millisecondsPerHour;
    var scans = 0;
    for (var slice = fromMs ~/ sliceMs * sliceMs;
        slice < toMs;
        slice += sliceMs) {
      final rows = await _sportsSlice(slice);
      // Literal terms, not SQL wildcards. Expensive title matching runs away
      // from both the UI isolate and sqflite's guide connection.
      result.addAll(
          await compute(filterSportsTitles, (rows, terms, fromMs, toMs)));
      scans++;
      await Future<void>.delayed(Duration.zero);
    }
    debugPrint('EpgDatabase: title scan ${terms.length} terms '
        '($scans slices) -> ${result.length} rows '
        'in ${watch.elapsedMilliseconds} ms');
    return result;
  }

  /// Up to [limit] distinct titles on between [fromMs] and [toMs] that match
  /// any of the [patterns] (`programmeSievePatterns`: LIKE, or GLOB when it
  /// starts with `*` or `[`): Search's
  /// programmes, asked as the viewer types, on the read connection. Ranked
  /// in Dart afterwards (`rankProgrammeTitles`). DISTINCT hands each title
  /// out as it is first seen, so the LIMIT ends the scan early.
  Future<List<String>> titlesMatching(
      List<String> patterns, int fromMs, int toMs,
      {int limit = 1000}) async {
    if (patterns.isEmpty || toMs <= fromMs) return const [];
    final matches = [
      for (final p in patterns)
        p.startsWith('*') || p.startsWith('[') ? 'title GLOB ?' : 'title LIKE ?'
    ].join(' OR ');
    // Bounded on stop like the next-hours slice (programmes up to 2 days
    // long): a short window then scans that much of the index, not every
    // programme to the guide's end.
    final rows = await _read(
        'SELECT DISTINCT title FROM programme '
        'WHERE stop > ? AND stop < ? AND start < ? AND ($matches) LIMIT ?',
        [fromMs, toMs + _longest, toMs, ...patterns, limit]);
    return [
      for (final r in rows)
        if (r['title'] case final String t) t
    ];
  }

  /// The airings of [titles] on between [fromMs] and [toMs], soonest first,
  /// at most [limit].
  Future<List<EpgRow>> programmesTitled(
      List<String> titles, int fromMs, int toMs,
      {int limit = 300}) async {
    if (titles.isEmpty || toMs <= fromMs) return const [];
    final marks = List.filled(titles.length, '?').join(',');
    // The airings are picked inside the search index (title is in it, the
    // key too), then only those rows are read for their descriptions: one
    // query read every row of the window first (~330 ms for a 154k guide on
    // a PC, 2026-12-08).
    final rows = await _read(
        'SELECT p.channel_id, p.start, p.stop, p.title, p.descr FROM '
        '(SELECT channel_id, start FROM programme '
        'WHERE stop > ? AND stop < ? AND start < ? AND title IN ($marks) '
        'ORDER BY start, channel_id LIMIT ?) k '
        'JOIN programme p ON p.channel_id = k.channel_id AND p.start = k.start '
        'ORDER BY p.start, p.channel_id',
        [fromMs, toMs + _longest, toMs, ...titles, limit]);
    return [
      for (final r in rows)
        (
          channelId: r['channel_id'] as String,
          startMs: r['start'] as int,
          stopMs: r['stop'] as int,
          title: r['title'] as String,
          image: null, description: r['descr'] as String?,
        )
    ];
  }

  Future<void>? _sportsIndex;
  final Map<int, (Future<List<EpgRow>>, DateTime)> _sportsSlices = {};

  void _invalidateSports() => _sportsSlices.clear();

  Future<List<EpgRow>> _sportsSlice(int from) {
    final now = DateTime.now();
    _sportsSlices.removeWhere(
        (_, entry) => now.difference(entry.$2) > const Duration(minutes: 15));
    final hit = _sportsSlices[from];
    if (hit != null) return hit.$1;
    // Bound title-only cache memory. Pending readers retain their own future.
    while (_sportsSlices.length >= 6) {
      _sportsSlices.remove(_sportsSlices.keys.first);
    }
    final future = _readSportsSlice(from);
    _sportsSlices[from] = (future, now);
    return future;
  }

  /// Titles whose description Sports Trak reads too: UK guides title the
  /// strand ("Live Premier League Football", "Super Sunday") and name the
  /// teams only in the description (LOG-HEATF2). Only these keep their
  /// description in the slice cache, its first 300 characters (the teams
  /// come first; a slice is ~18k rows on a 200k-programme guide). SQLite's
  /// LIKE ignores ASCII case.
  static const sportsCues = [
    'live',
    'league',
    'football',
    'soccer',
    'match',
    'cup',
    'premiership',
    'championship',
    'super sunday',
    'monday night',
    'friday night',
    'derby',
    'rugby',
    'efl',
    'spfl',
  ];
  static final _sportsCueSql =
      sportsCues.map((c) => "title LIKE '%$c%'").join(' OR ');

  Future<List<EpgRow>> _readSportsSlice(int from) async {
    try {
      final db = await _database;
      await (_sportsIndex ??= db.execute(
          'CREATE INDEX IF NOT EXISTS idx_programme_start ON programme(start)'));
      // The reader opened before the index: it sees it on its next query.
      final rows = <EpgRow>[];
      final to = from + 6 * Duration.millisecondsPerHour;
      var start = from;
      String? channel;
      // Keyset pagination keeps each DB turn small and avoids OFFSET rescans.
      while (true) {
        final batch = await _read(
          'SELECT channel_id, start, stop, title, '
          'CASE WHEN $_sportsCueSql THEN substr(descr, 1, 300) END AS descr '
          'FROM programme '
          'INDEXED BY idx_programme_start WHERE start >= ? AND start < ? '
          '${channel == null ? '' : 'AND (start > ? OR (start = ? AND channel_id > ?)) '}'
          'ORDER BY start, channel_id LIMIT 1000',
          [
            start,
            to,
            if (channel != null) ...[start, start, channel]
          ],
        );
        for (final r in batch) {
          rows.add((
            channelId: r['channel_id'] as String,
            startMs: r['start'] as int,
            stopMs: r['stop'] as int,
            title: r['title'] as String,
            image: null, description: r['descr'] as String?
          ));
        }
        if (batch.length < 1000) break;
        start = batch.last['start'] as int;
        channel = batch.last['channel_id'] as String;
        await Future<void>.delayed(Duration.zero);
      }
      return rows;
    } catch (_) {
      _sportsIndex = null;
      _sportsSlices.remove(from);
      rethrow;
    }
  }

  /// One line for Send log: how big the guide is (programmes, channels, the
  /// time span) and how long counting it took. Run once, a while after
  /// startup, so it never competes with the splash.
  Future<void> logStats() async {
    try {
      final watch = Stopwatch()..start();
      final r = (await _read('SELECT COUNT(*) AS n, '
              'COUNT(DISTINCT channel_id) AS c, MIN(start) AS a, '
              'MAX(stop) AS b FROM programme'))
          .first;
      String day(Object? ms) => ms is int
          ? DateTime.fromMillisecondsSinceEpoch(ms)
              .toIso8601String()
              .substring(0, 16)
          : '-';
      debugPrint('EpgDatabase: guide ${r['n']} programmes, ${r['c']} '
          'channels, ${day(r['a'])} to ${day(r['b'])} '
          '(counted in ${watch.elapsedMilliseconds} ms)');
    } catch (e) {
      debugPrint('EpgDatabase: stats failed: $e');
    }
  }

  /// Distinct channel ids that still have any programme ending after
  /// [minStopMs] — the "does this channel have EPG at all" answer for
  /// callers that need it for every channel at once (auto-pair).
  Future<Set<String>> channelIdsWithData(int minStopMs) async {
    final rows = await _read(
        'SELECT DISTINCT channel_id FROM programme WHERE stop > ?',
        [minStopMs]);
    return {for (final r in rows) r['channel_id'] as String};
  }

  /// Each channel's last programme end and the guide (address) that sent
  /// it: when the stored guide runs out (`GuideRunsOut`). One pass over the
  /// table in its own order (channel, start): no sort.
  Future<List<({String source, int stop})>> lastStopPerChannel() async {
    final rows = await _read('SELECT source_url AS s, MAX(stop) AS m '
        'FROM programme GROUP BY channel_id');
    return [
      for (final r in rows)
        (source: r['s'] as String? ?? '', stop: (r['m'] as num?)?.toInt() ?? 0)
    ];
  }

  /// How many programmes are on at [atMs] — one per channel with guide
  /// data then.
  Future<int> countAiringAt(int atMs) async {
    final rows = await _read(
        'SELECT COUNT(*) AS n FROM programme WHERE stop > ? AND start <= ?',
        [atMs, atMs]);
    return rows.first['n'] as int? ?? 0;
  }

  Future<bool> isEmpty() async {
    final rows = await _read('SELECT 1 FROM programme LIMIT 1');
    return rows.isEmpty;
  }

  /// Writes one batch of parsed rows in a single transaction. A re-sent
  /// programme (same channel + start) replaces the old row and takes the
  /// new [gen], which is what [deleteStaleFromSource] keys off.
  ///
  /// Two *different* sources covering the same channel + start overwrite
  /// each other's row ("last refresh wins") — harmless for display, and
  /// either source's next refresh puts its own version back.
  ///
  /// Keep batches small (~1000 rows): sqflite has one connection, so a
  /// long commit would stall the guide's reads behind it.
  Future<void> insertBatch(List<EpgRow> rows, String sourceUrl, int gen) =>
      PerfDiagnostics.timed('epg insert n=${rows.length}',
          () => _insertBatch(rows, sourceUrl, gen));

  Future<void> _insertBatch(
      List<EpgRow> rows, String sourceUrl, int gen) async {
    if (rows.isEmpty) return;
    final db = await _database;
    final images = await _imageIds(db, rows, {});
    final batch = db.batch();
    for (final r in rows) {
      final img = images[r.image];
      batch.rawInsert(
        'INSERT OR REPLACE INTO programme '
        '(channel_id, start, stop, title, descr, source_url, gen'
        '${img == null ? '' : ', img'}) '
        'VALUES (?, ?, ?, ?, ?, ?, ?${img == null ? '' : ', ?'})',
        [
          r.channelId,
          r.startMs,
          r.stopMs,
          r.title,
          r.description,
          sourceUrl,
          gen,
          if (img != null) img,
        ],
      );
    }
    await batch.commit(noResult: true);
    _invalidateSports();
  }

  // ---- a guide update that writes only what changed ------------------------

  /// What a programme row says besides its key (channel + start): its end,
  /// title and description, as a 64-bit FNV-1a. A stored row with the same
  /// value and source is left alone by a guide update ([syncBatch]).
  @visibleForTesting
  static int rowHash(int stopMs, String title, String? description,
      [String? image]) {
    var h = -3750763034362895579; // FNV-1a 64 offset basis (as signed)
    const prime = 1099511628211;
    h = (h ^ (stopMs & 0xffffffff)) * prime;
    h = (h ^ (stopMs >> 32)) * prime;
    for (final c in title.codeUnits) {
      h = (h ^ c) * prime;
    }
    h = (h ^ 0x1f) * prime;
    if (description == null) {
      h = (h ^ 0x1e) * prime;
    } else {
      for (final c in description.codeUnits) {
        h = (h ^ c) * prime;
      }
    }
    // Only a row with a picture adds it: rows without one keep the value
    // they had before pictures were read (no rewrite of every guide).
    if (image != null) {
      h = (h ^ 0x1d) * prime;
      for (final c in image.codeUnits) {
        h = (h ^ c) * prime;
      }
    }
    return h;
  }

  /// [rows]' picture addresses -> their `programme_image` ids, adding the
  /// new ones; [known] (a guide update's own) is checked and filled first.
  static Future<Map<String?, int>> _imageIds(DatabaseExecutor db,
      Iterable<EpgRow> rows, Map<String, int> known) async {
    final wanted = <String>{
      for (final r in rows)
        if (r.image case final url? when !known.containsKey(url)) url
    }.toList();
    const chunk = 400;
    for (var i = 0; i < wanted.length; i += chunk) {
      final part = wanted.sublist(
          i, i + chunk > wanted.length ? wanted.length : i + chunk);
      final add = db.batch();
      for (final url in part) {
        add.rawInsert(
            'INSERT OR IGNORE INTO programme_image (url) VALUES (?)', [url]);
      }
      await add.commit(noResult: true);
      for (final r in await db.rawQuery(
          'SELECT id, url FROM programme_image WHERE url IN '
          '(${List.filled(part.length, '?').join(',')})',
          part)) {
        known[r['url'] as String] = r['id'] as int;
      }
    }
    return {
      for (final r in rows)
        if (r.image case final url? when known.containsKey(url))
          url: known[url]!,
    };
  }

  /// The guide's own picture for [channelId]'s programme starting at
  /// [startMs] (normalized id), or null. One key lookup: asked only where
  /// a programme's picture shows (the preview box, a recording card).
  Future<String?> imageAt(String channelId, int startMs) async {
    try {
      final rows = await _read(
          'SELECT i.url FROM programme p JOIN programme_image i '
          'ON i.id = p.img WHERE p.channel_id = ? AND p.start = ?',
          [channelId, startMs]);
      return rows.isEmpty ? null : rows.first['url'] as String?;
    } catch (e) {
      debugPrint('EpgDatabase: no programme picture: $e');
      return null;
    }
  }

  /// Picture rows no programme names any more (after a trim). Nothing to
  /// do, and nothing read, for a guide without pictures.
  Future<void> _dropUnusedImages(DatabaseExecutor db) async {
    try {
      final any = await db.rawQuery('SELECT 1 FROM programme_image LIMIT 1');
      if (any.isEmpty) return;
      await db.rawDelete('DELETE FROM programme_image WHERE id NOT IN '
          '(SELECT img FROM programme WHERE img IS NOT NULL)');
    } catch (e) {
      debugPrint('EpgDatabase: pictures not trimmed: $e');
    }
  }

  /// A stored row of this guide without a value (written before [rowHash]):
  /// never equal to a real one, so it's written again.
  static const _noHash = 0x7fffffffffffffff;

  /// Starts one guide's update ([syncBatch] per batch of rows as they're
  /// read, [finishSync] after the whole guide was read).
  ///
  /// Every update used to rewrite every row with a new generation number
  /// and then delete the rows of older ones: ~211,000 rows for the owner's
  /// 5 guides, 8.5 minutes on the Homatics at 0.5-2 s per 1000 rows, the
  /// guide's own reads waiting behind it (owner, 2026-12-04: "it feels like
  /// the app has slow down on launch", then "You can make the EPG
  /// lighter"). Most of a guide is the same from one update to the next:
  /// now only new and changed rows are written, and the ones the guide
  /// stopped sending are deleted at the end.
  ///
  /// [keepFrom]: the oldest programme end the guide's reader keeps for a
  /// channel (`XmltvParseSetup.minStopMsFor`). Stored rows ending before it
  /// are left to the trim after the update ([deleteEndedBefore]: one sweep)
  /// instead of being deleted one by one as not sent again.
  EpgSyncRun startSync(String sourceUrl,
          {int Function(String channelId)? keepFrom}) =>
      EpgSyncRun._(sourceUrl, keepFrom);

  /// One batch of [run]'s rows: a channel met for the first time in this
  /// update gets its stored rows of this guide read once (start and value
  /// only, by the table's own key), then each row is compared: same value
  /// = nothing written; new, changed or another guide's = written.
  Future<void> syncBatch(EpgSyncRun run, List<EpgRow> rows) =>
      PerfDiagnostics.timed(
          'epg sync n=${rows.length}', () => _syncBatch(run, rows));

  Future<void> _syncBatch(EpgSyncRun run, List<EpgRow> rows) async {
    if (rows.isEmpty) return;
    final db = await _database;
    final fresh = <String>{
      for (final r in rows)
        if (!run._stored.containsKey(r.channelId)) r.channelId
    }.toList();
    const chunk = 500;
    for (var i = 0; i < fresh.length; i += chunk) {
      final ids =
          fresh.sublist(i, i + chunk > fresh.length ? fresh.length : i + chunk);
      for (final id in ids) {
        run._stored[id] = <int, int>{};
      }
      // `+source_url`: by the channels' key range, not the guide's index
      // (which would walk every row of the guide for each batch).
      final stored = await db.rawQuery(
          'SELECT channel_id, start, stop, h FROM programme WHERE channel_id IN '
          '(${List.filled(ids.length, '?').join(',')}) AND +source_url = ?',
          [...ids, run.sourceUrl]);
      for (final r in stored) {
        final id = r['channel_id'] as String;
        final keepFrom = run._keepFrom?.call(id);
        // Gone past: the reader won't send it, the trim deletes it.
        if (keepFrom != null && (r['stop'] as int) <= keepFrom) continue;
        run._stored[id]![r['start'] as int] = r['h'] as int? ?? _noHash;
      }
    }
    final images = await _imageIds(db, rows, run._images);
    final batch = db.batch();
    var writes = 0;
    for (final r in rows) {
      final newest = run._newest[r.channelId];
      if (newest == null || r.startMs > newest) {
        run._newest[r.channelId] = r.startMs;
      }
      final h = rowHash(r.stopMs, r.title, r.description, r.image);
      final was = run._stored[r.channelId]!.remove(r.startMs);
      if (was == h) {
        run.unchanged++;
        continue;
      }
      final img = images[r.image];
      batch.rawInsert(
        'INSERT OR REPLACE INTO programme '
        '(channel_id, start, stop, title, descr, source_url, gen, h'
        '${img == null ? '' : ', img'}) '
        'VALUES (?, ?, ?, ?, ?, ?, 0, ?${img == null ? '' : ', ?'})',
        [
          r.channelId,
          r.startMs,
          r.stopMs,
          r.title,
          r.description,
          run.sourceUrl,
          h,
          if (img != null) img,
        ],
      );
      writes++;
    }
    if (writes == 0) return;
    await batch.commit(noResult: true);
    run.written += writes;
    _invalidateSports();
  }

  /// After [run]'s guide was read to the end: deletes the rows it stored
  /// before and didn't send again (rescheduled, gone past, dropped), and
  /// every row of the channels it filled before and no longer does
  /// (dropped from the guide, hidden, filled by an earlier guide now).
  /// Never another guide's rows. Not called when the guide failed: its
  /// rows stay as they were.
  ///
  /// [partial]: the guide was not read to its end (a download cut short
  /// without an error): only rows before each channel's last sent start
  /// are deleted (rescheduled ones; past the cut nothing is known), and no
  /// channel is dropped. [keepGone]: given the channels this guide filled
  /// before and didn't send now, the ones whose rows stay: a guide that
  /// comes back with most of its channels missing is the provider's
  /// hiccup, not a lineup change (owner's Homatics, 2026-12-10). Returns
  /// the channels that kept their rows without being sent (partial: all of
  /// them).
  Future<Set<String>> finishSync(EpgSyncRun run,
          {bool partial = false,
          Set<String> Function(Set<String> gone)? keepGone}) =>
      PerfDiagnostics.timed('epg sync finish',
          () => _finishSync(run, partial: partial, keepGone: keepGone));

  Future<Set<String>> _finishSync(EpgSyncRun run,
      {required bool partial,
      required Set<String> Function(Set<String> gone)? keepGone}) async {
    final db = await _database;
    final before = await channelIdsFromSource(run.sourceUrl);
    final all = before.difference(run._stored.keys.toSet());
    final kept = partial ? all : keepGone?.call(all) ?? const <String>{};
    final batch = db.batch();
    const chunk = 500;
    run._stored.forEach((channel, left) {
      final newest = run._newest[channel];
      final starts = partial
          ? [
              for (final start in left.keys)
                if (newest != null && start <= newest) start
            ]
          : left.keys.toList();
      for (var i = 0; i < starts.length; i += chunk) {
        final part = starts.sublist(
            i, i + chunk > starts.length ? starts.length : i + chunk);
        batch.rawDelete(
            'DELETE FROM programme WHERE channel_id = ? AND start IN '
            '(${List.filled(part.length, '?').join(',')}) AND source_url = ?',
            [channel, ...part, run.sourceUrl]);
      }
    });
    final gone = all.difference(kept).toList();
    for (var i = 0; i < gone.length; i += chunk) {
      final part =
          gone.sublist(i, i + chunk > gone.length ? gone.length : i + chunk);
      batch.rawDelete(
          'DELETE FROM programme WHERE channel_id IN '
          '(${List.filled(part.length, '?').join(',')}) AND source_url = ?',
          [...part, run.sourceUrl]);
    }
    final results = await batch.commit();
    for (final n in results) {
      if (n is int) run.removed += n;
    }
    run.channelsGone = gone.length;
    run.channelsKept = kept.length;
    _invalidateSports();
    return kept;
  }

  /// The (normalized) channel ids [sourceUrl] has programmes for: the
  /// channels it fills, when this run didn't load it (a guide loaded on its
  /// own after a restart must leave them to it). Read from the source index
  /// alone (WITHOUT ROWID: it holds the channel id).
  Future<Set<String>> channelIdsFromSource(String sourceUrl) async {
    final db = await _database;
    final rows = await db.rawQuery(
        'SELECT DISTINCT channel_id FROM programme WHERE source_url = ?',
        [sourceUrl]);
    return {for (final r in rows) r['channel_id'] as String};
  }

  /// After a *successful* refresh of [sourceUrl]: drops every row that
  /// source wrote in an earlier refresh but didn't re-send this time
  /// (channel removed from the feed, programme rescheduled). Never touches
  /// another source's rows. A failed/aborted refresh skips this, so the
  /// previous data survives a network error.
  Future<void> deleteStaleFromSource(String sourceUrl, int gen) async {
    final db = await _database;
    _invalidateSports();
    await db.delete('programme',
        where: 'source_url = ? AND gen <> ?', whereArgs: [sourceUrl, gen]);
  }

  /// Rolling-window trim: drops programmes that ended before [minStopMs].
  /// Deletes programmes that ended before [minStopMs], except channels in
  /// [keep] (normalized id -> their own oldest kept end), which only lose
  /// rows older than that — catch-up channels keep days of past.
  Future<void> deleteEndedBefore(int minStopMs,
          {Map<String, int> keep = const {}}) =>
      PerfDiagnostics.timed('epg trim keep=${keep.length}',
          () => _deleteEndedBefore(minStopMs, keep: keep));

  /// A trivial query: how long it waits = the guide database's queue.
  Future<void> ping() async => (await _database).rawQuery('SELECT 1');

  /// [ping] on the read connection (Android), only once it is open; false
  /// when there is none (never opened here for a ping).
  Future<bool> pingReader() async {
    final reader = _reader;
    if (_readerOff || reader == null || !reader.isOpen) return false;
    await reader.rawQuery('SELECT 1');
    return true;
  }

  Future<void> _deleteEndedBefore(int minStopMs,
      {Map<String, int> keep = const {}}) async {
    final db = await _database;
    _invalidateSports();
    if (keep.isEmpty) {
      await db.delete('programme', where: 'stop < ?', whereArgs: [minStopMs]);
      await _dropUnusedImages(db);
      return;
    }
    await db.transaction((txn) async {
      await txn.execute('CREATE TEMP TABLE IF NOT EXISTS catchup_keep '
          '(channel_id TEXT PRIMARY KEY, min_stop INTEGER) WITHOUT ROWID');
      await txn.delete('catchup_keep');
      final batch = txn.batch();
      for (final e in keep.entries) {
        batch
            .insert('catchup_keep', {'channel_id': e.key, 'min_stop': e.value});
      }
      await batch.commit(noResult: true);
      await txn.rawDelete(
          'DELETE FROM programme WHERE stop < ? AND '
          'stop < COALESCE((SELECT min_stop FROM catchup_keep k '
          'WHERE k.channel_id = programme.channel_id), ?)',
          [minStopMs, minStopMs]);
      await txn.delete('catchup_keep');
    });
    await _dropUnusedImages(db);
  }

  Future<void> clearAll() async {
    final db = await _database;
    _invalidateSports();
    await db.delete('programme');
    await _dropUnusedImages(db);
  }
}

/// One guide's update ([EpgDatabase.startSync]): its stored rows, read a
/// channel at a time as the guide reaches it, and what the update did.
class EpgSyncRun {
  EpgSyncRun._(this.sourceUrl, this._keepFrom);

  final String sourceUrl;
  final int Function(String channelId)? _keepFrom;

  /// Channel -> its rows of this guide not sent again yet (start -> value).
  /// A channel in here was in this update.
  final Map<String, Map<int, int>> _stored = {};

  /// Channel -> the latest programme start this update sent for it.
  final Map<String, int> _newest = {};

  /// Picture address -> its `programme_image` id, as this update met them.
  final Map<String, int> _images = {};

  /// Rows written (new or changed), left as they were, deleted.
  int written = 0;
  int unchanged = 0;
  int removed = 0;

  /// Channels this guide filled before and no longer does.
  int channelsGone = 0;

  /// Channels this guide filled before, didn't send now, and kept their
  /// rows ([EpgDatabase.finishSync]).
  int channelsKept = 0;

  /// The channels this update sent programmes for.
  Set<String> get channels => _stored.keys.toSet();

  @override
  String toString() => '$written written, $unchanged unchanged, $removed '
      'removed${channelsGone == 0 ? '' : ' ($channelsGone channel(s) gone)'}'
      '${channelsKept == 0 ? '' : ', $channelsKept missing channel(s) kept'}';
}

/// Isolate entry point. A term written like [sportsNormalize]'s phrases
/// ([isFoldedSportsTerm]: team names) matches whole words of the folded
/// title, or of the folded description a cue title kept
/// ([EpgDatabase.sportsCues]): "Brighton & Hove Albion", "Atlético" and
/// "Nott'm" now find their terms, "man u" never finds "Manuel". Other terms
/// (team codes, Greek stems) keep the literal case-insensitive substring.
List<EpgRow> filterSportsTitles((List<EpgRow>, List<String>, int, int) input) {
  final (rows, terms, from, to) = input;
  // Folded terms by their first word: a text is read word by word, and
  // only a term starting with one of its words is checked (hundreds of
  // terms, a few words per title).
  final folded = <String, List<String>>{};
  final literal = <String>[];
  for (final t in terms) {
    if (t.isEmpty) continue;
    if (isFoldedSportsTerm(t)) {
      (folded[t.split(' ').first] ??= []).add(' $t ');
    } else {
      literal.add(t.toLowerCase());
    }
  }
  bool hit(String? text) {
    if (text == null || text.isEmpty) return false;
    if (literal.isNotEmpty) {
      final lower = text.toLowerCase();
      if (literal.any(lower.contains)) return true;
    }
    if (folded.isEmpty) return false;
    final norm = sportsNormalize(text);
    var at = 1;
    while (at < norm.length) {
      final end = norm.indexOf(' ', at);
      final starting = folded[norm.substring(at, end)];
      if (starting != null && starting.any((t) => norm.startsWith(t, at - 1))) {
        return true;
      }
      at = end + 1;
    }
    return false;
  }

  return [
    for (final r in rows)
      if (r.startMs >= from &&
          r.startMs < to &&
          r.stopMs > from &&
          (hit(r.title) || hit(r.description)))
        r
  ];
}

/// [TitleSearch.key] of each title (folded, no spaces): an isolate's job for
/// a big guide.
List<String> foldTitleKeys(List<String> titles) =>
    [for (final t in titles) TitleSearch.key(t)];
