import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/channel.dart';
import '../models/xtream_series.dart';
import '../utils/adult_groups.dart';
import '../utils/title_search.dart';
import 'app_database_open.dart';
import 'db_busy.dart';
import 'db_maintenance.dart';
import 'perf_diagnostics.dart';

/// A catalog title as What's New's matching needs it.
typedef TitleCandidate = ({
  String id,
  String playlistId,
  String group,
  String name,
  String searchName,
  String? tmdbId,
  DateTime? releaseDate,
});

/// Local database of VOD/series catalog items, keyed by category — the
/// on-disk replacement for what used to be one JSON file per category.
///
/// The old approach fully deserialized *every* cached category into Dart
/// objects on every single app launch (`PlaylistManager._restoreXtreamCache`),
/// which is fine for a handful of categories but a genuine memory-capacity
/// problem on a large provider catalog (confirmed on real hardware:
/// `lowmemorykiller`/thrashing, not just a CPU-bound freeze). A real
/// database lets a category's items be *queried* on demand — the same
/// on-demand shape `ensureCategoryLoaded` already uses for the network
/// fetch — instead of everything being loaded into memory upfront.
///
/// Live channels and the small category-name/id lists are NOT stored here
/// — they're not the memory problem and stay on `StorageService`'s
/// existing JSON-file cache.
///
/// Every row also carries a `playlist_id` (multi-playlist support) — a
/// category *name* alone isn't a safe scoping key once two different
/// providers can both have, say, a "Sports" category; every query/write
/// below is scoped by `(category_name, playlist_id)` together, not name
/// alone.
/// A title in short ([CatalogDatabase.categoryBriefs]): its row id, id,
/// name, the provider's TMDB id (a number) and year.
typedef CatalogBrief = ({
  int key,
  String id,
  String name,
  int? tmdbId,
  int? year,
});

class CatalogDatabase {
  CatalogDatabase({String? databasePath, this.resetOnFailure = true})
      : _databasePath = databasePath;
  final String? _databasePath;
  Database? _db;

  /// Off for an M3U import's background isolate ([M3uImport]): a failed
  /// open there must fail that import, never delete the catalog the UI
  /// isolate is reading.
  final bool resetOnFailure;

  /// The database file (an M3U import opens the same one from its isolate).
  Future<String> get path async =>
      _databasePath ??
      p.join((await getApplicationDocumentsDirectory()).path, 'nox_catalog.db');

  /// Live favorite lookups, set once by `PlaylistManager` at construction —
  /// every row this class reads back stamps `isFavorite` through these
  /// instead of its own `is_favorite` column. That column drifts: it's
  /// only written at the moment something's favorited/unfavorited
  /// (`setVodFavorite`/`setSeriesFavorite`, called from
  /// `PlaylistManager.toggleFavorite`), but a *cache-hit* category load
  /// (`PlaylistSession.ensureCategoryLoaded` returning already-cached rows)
  /// reads the column as-is with no re-stamp against whatever's actually
  /// favorited right now — confirmed as a real, pre-existing gap during
  /// this feature's own review. Viewer profiles make the column actively
  /// wrong, not just occasionally stale: a bare bit can't represent "is
  /// this favorited" for more than one viewer at once. Null until
  /// `PlaylistManager` wires it (falls back to the column so an unwired
  /// caller — there shouldn't be one — gets the old behavior, not a crash).
  bool Function(String channelId)? isVodFavorite;
  bool Function(String seriesId)? isSeriesFavorite;

  /// One open for everyone: at launch ~165 callers each ran [_open]
  /// (and its index step) at once, all queued behind a 28 s first index
  /// build on an Onn box (LOG-2L5D3S).
  Future<Database>? _opening;

  Future<Database> get _database {
    final existing = _tracked;
    if (existing != null && identical(_trackedOf, _db)) {
      return Future.value(existing);
    }
    final db = _db;
    if (db != null) return Future.value(_track(db));
    return _opening ??=
        _openOnce().then(_track).whenComplete(() => _opening = null);
  }

  /// [_db] with its calls recorded for `MainStall:`'s `catalog busy[...]`
  /// ([DbBusy]); every call goes to [_db] unchanged.
  Database? _tracked;
  Database? _trackedOf;

  Database _track(Database db) {
    if (identical(_trackedOf, db)) return _tracked!;
    _trackedOf = db;
    return _tracked = DbBusy.track('catalog', db);
  }

  Future<Database> _openOnce() async {
    final path = await this.path;
    try {
      _db = await _open(path);
    } catch (e) {
      if (!resetOnFailure) rethrow;
      // Everything in here is re-derivable from the provider, so a
      // database that won't open is worth strictly less than the cost of
      // not opening it: every catalog read for every playlist fails, and
      // it surfaces as categories that load forever rather than as
      // anything that looks like a storage problem. Start over instead.
      debugPrint('CatalogDatabase: reopening from scratch after $e');
      await deleteDatabase(path);
      _db = await _open(path);
    }
    return _db!;
  }

  Future<Database> _open(String path) async {
    final db = await openAppDatabase(
      path,
      version: 12,
      // Write-ahead log: a commit appends to one file instead of copying
      // each page to a rollback journal first and syncing both - fewer
      // flash writes and syncs for a big import (a 1.28M-entry M3U
      // refresh took ~10 min on a Formuler), and reads don't wait for a
      // write in progress. Optional: a failure keeps the old mode.
      onConfigure: (db) async {
        try {
          await db.rawQuery('PRAGMA journal_mode=WAL');
          await db.rawQuery('PRAGMA synchronous=NORMAL');
        } catch (e) {
          debugPrint('CatalogDatabase: WAL skipped: $e');
        }
        // Windows/Linux: an M3U import writes from its own connection
        // (M3uImport, FFI in a background isolate). Without a timeout the
        // other connection's writes failed at once with "database is
        // locked" while an import batch was being committed.
        try {
          await db.rawQuery('PRAGMA busy_timeout=10000');
        } catch (e) {
          debugPrint('CatalogDatabase: busy_timeout skipped: $e');
        }
        // The write-ahead log stayed at the biggest write it ever held
        // (19-23 MB on computers, measured 2026-12-18): cut back at each
        // reset ([afterBigWrite] empties it after a content update).
        await DbMaintenance.limitJournal(db);
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE vod_channels (
            id TEXT PRIMARY KEY,
            playlist_id TEXT NOT NULL,
            category_name TEXT NOT NULL,
            name TEXT NOT NULL,
            search_name TEXT NOT NULL DEFAULT '',
            url TEXT NOT NULL,
            logo_url TEXT,
            subtitle_url TEXT,
            is_favorite INTEGER NOT NULL DEFAULT 0,
            rating TEXT,
            added_at INTEGER,
            series_id INTEGER,
            series_name TEXT,
            series_cover_url TEXT,
            tmdb_id TEXT,
            release_date INTEGER,
            provider_year INTEGER,
            poster_url TEXT,
            backdrop_url TEXT,
            provider_poster_url TEXT,
            provider_backdrop_url TEXT,
            import_mark INTEGER,
            tmdb_checked INTEGER
          )
        ''');
        await db.execute(
            'CREATE INDEX idx_vod_category ON vod_channels(category_name)');
        await db.execute(
            'CREATE INDEX idx_vod_playlist ON vod_channels(playlist_id)');

        await db.execute('''
          CREATE TABLE series_items (
            id TEXT PRIMARY KEY,
            series_id INTEGER NOT NULL,
            playlist_id TEXT NOT NULL,
            category_name TEXT NOT NULL,
            name TEXT NOT NULL,
            search_name TEXT NOT NULL DEFAULT '',
            cover_url TEXT,
            is_favorite INTEGER NOT NULL DEFAULT 0,
            rating TEXT,
            added_at INTEGER,
            tmdb_id TEXT,
            release_date INTEGER,
            provider_year INTEGER,
            poster_url TEXT,
            backdrop_url TEXT,
            provider_backdrop_url TEXT,
            import_mark INTEGER,
            tmdb_checked INTEGER
          )
        ''');
        await db.execute(
            'CREATE INDEX idx_series_category ON series_items(category_name)');
        await db.execute(
            'CREATE INDEX idx_series_playlist ON series_items(playlist_id)');
        await db.execute(_m3uEpisodesTable);
      },
      // v1 -> v2: added series_items.rating.
      // v2 -> v3: added multi-playlist support — playlist_id on both
      // tables, series_items' primary key changed from the bare
      // (not-safely-unique-across-providers) series_id to a real composite
      // string id. Destructive: drop + recreate rather than an ALTER +
      // backfill — this genuinely needed a schema *restructure* (the PK
      // itself changed shape), not just a new column, and this is a fully
      // re-derivable local cache (re-synced from the network the next time
      // each category/playlist loads), not user data.
      // v3 -> v4: added_at on both tables (the "What's New" carousel's sort
      // key). Plain ALTER TABLE ADD COLUMN, NOT drop + recreate — unlike
      // v2 -> v3 there's no structural change here, just one new nullable
      // column, and SQLite defaults an added column to NULL on every
      // existing row for free. A drop + recreate was tried here once and
      // shipped (v3.33.0's initial build): it wiped the *entire* VOD/series
      // cache on every device on first launch, which forced main.dart's
      // bootstrap to block the splash on a full from-scratch network
      // re-fetch of every category, on every platform (phone and TV alike,
      // since CatalogDatabase is shared) — observed directly as a
      // multi-minute stuck splash on real hardware. Existing rows simply
      // get added_at = NULL, which getRecentlyAddedVod/getRecentlyAddedSeries
      // already treat as "nothing to show for this one yet" — exactly the
      // fully-re-derivable-cache reasoning above, just without paying for
      // it by force on every device the moment this ships.
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE series_items ADD COLUMN rating TEXT');
        }
        if (oldVersion < 3) {
          await db.execute('DROP TABLE IF EXISTS vod_channels');
          await db.execute('DROP TABLE IF EXISTS series_items');
          await db.execute('''
            CREATE TABLE vod_channels (
              id TEXT PRIMARY KEY,
              playlist_id TEXT NOT NULL,
              category_name TEXT NOT NULL,
              name TEXT NOT NULL,
              url TEXT NOT NULL,
              logo_url TEXT,
              subtitle_url TEXT,
              is_favorite INTEGER NOT NULL DEFAULT 0,
              rating TEXT,
              series_id INTEGER,
              series_name TEXT,
              series_cover_url TEXT
            )
          ''');
          await db.execute(
              'CREATE INDEX idx_vod_category ON vod_channels(category_name)');
          await db.execute(
              'CREATE INDEX idx_vod_playlist ON vod_channels(playlist_id)');
          await db.execute('''
            CREATE TABLE series_items (
              id TEXT PRIMARY KEY,
              series_id INTEGER NOT NULL,
              playlist_id TEXT NOT NULL,
              category_name TEXT NOT NULL,
              name TEXT NOT NULL,
              cover_url TEXT,
              is_favorite INTEGER NOT NULL DEFAULT 0,
              rating TEXT
            )
          ''');
          await db.execute(
              'CREATE INDEX idx_series_category ON series_items(category_name)');
          await db.execute(
              'CREATE INDEX idx_series_playlist ON series_items(playlist_id)');
        }
        if (oldVersion < 4) {
          // Re-runnable on purpose. A migration that throws takes the
          // whole database open down with it, and every catalog read for
          // every playlist with it — which presents as categories that
          // never finish loading rather than as anything database-shaped.
          // This one can genuinely find the column already there: an
          // earlier build of this same version did a drop + recreate that
          // created the tables *with* `added_at`, and a process killed
          // between that statement and sqflite committing the new version
          // number leaves exactly that state behind.
          await _addColumnIfMissing(db, 'vod_channels', 'added_at', 'INTEGER');
          await _addColumnIfMissing(db, 'series_items', 'added_at', 'INTEGER');
        }
        if (oldVersion < 5) {
          // Channel.tmdbId/releaseDate — see their doc comments. Plain
          // ALTER TABLE ADD COLUMN, same reasoning as v3 -> v4: no
          // structural change, every existing row just gets these as
          // NULL, which the enrichment lookup already treats as "hasn't
          // run for this item yet" rather than anything needing a backfill
          // migration of its own.
          await _addColumnIfMissing(db, 'vod_channels', 'tmdb_id', 'TEXT');
          await _addColumnIfMissing(
              db, 'vod_channels', 'release_date', 'INTEGER');
          await _addColumnIfMissing(db, 'series_items', 'tmdb_id', 'TEXT');
          await _addColumnIfMissing(
              db, 'series_items', 'release_date', 'INTEGER');
        }
        if (oldVersion < 6) {
          // Channel.posterUrl — same reasoning as v4 -> v5 just above.
          await _addColumnIfMissing(db, 'vod_channels', 'poster_url', 'TEXT');
          await _addColumnIfMissing(db, 'series_items', 'poster_url', 'TEXT');
        }
        if (oldVersion < 7) {
          // Channel.backdropUrl — same reasoning as v5 -> v6 just above.
          await _addColumnIfMissing(db, 'vod_channels', 'backdrop_url', 'TEXT');
          await _addColumnIfMissing(db, 'series_items', 'backdrop_url', 'TEXT');
        }
        if (oldVersion < 8) {
          // Channel.providerPosterUrl/providerBackdropUrl and
          // XtreamSeries.providerBackdropUrl (keyless provider HD art) —
          // same plain nullable ADD COLUMN as v6 -> v7.
          await _addColumnIfMissing(
              db, 'vod_channels', 'provider_poster_url', 'TEXT');
          await _addColumnIfMissing(
              db, 'vod_channels', 'provider_backdrop_url', 'TEXT');
          await _addColumnIfMissing(
              db, 'series_items', 'provider_backdrop_url', 'TEXT');
        }
        if (oldVersion < 9) {
          // Preserve the full cache and backfill in bounded batches, never
          // deserialize a provider's entire catalog into memory at startup.
          for (final table in ['vod_channels', 'series_items']) {
            await _addColumnIfMissing(
                db, table, 'search_name', "TEXT NOT NULL DEFAULT ''");
            var after = 0;
            while (true) {
              final rows = await db.rawQuery(
                  'SELECT rowid AS cursor_id, id, name FROM $table WHERE rowid > ? ORDER BY rowid LIMIT 500',
                  [after]);
              if (rows.isEmpty) break;
              final batch = db.batch();
              for (final row in rows) {
                batch.update(table,
                    {'search_name': TitleSearch.key(row['name'] as String)},
                    where: 'id = ?', whereArgs: [row['id']]);
              }
              await batch.commit(noResult: true);
              after = rows.last['cursor_id'] as int;
            }
          }
        }
        if (oldVersion < 10) {
          // M3U movies and episodes moved out of memory (see M3uImport):
          // which import wrote a row, and the episodes of M3U shows.
          await _addColumnIfMissing(
              db, 'vod_channels', 'import_mark', 'INTEGER');
          await _addColumnIfMissing(
              db, 'series_items', 'import_mark', 'INTEGER');
          await db.execute(_m3uEpisodesTable);
        }
        if (oldVersion < 11) {
          // When TMDB was last asked about a title (TmdbEnrichmentService).
          await _addColumnIfMissing(
              db, 'vod_channels', 'tmdb_checked', 'INTEGER');
          await _addColumnIfMissing(
              db, 'series_items', 'tmdb_checked', 'INTEGER');
        }
        if (oldVersion < 12) {
          // The provider's own year (utils/provider_year.dart); filled in
          // at the next content update (PlaylistSession._rowsSig).
          await _addColumnIfMissing(
              db, 'vod_channels', 'provider_year', 'INTEGER');
          await _addColumnIfMissing(
              db, 'series_items', 'provider_year', 'INTEGER');
        }
      },
    );
    // Rows are read and replaced by playlist + category; category alone
    // scanned that category in every playlist (13 playlists, ~1.2M rows,
    // LOG-6LYY3R).
    for (final (table, index, columns) in [
      // Recently added reads one playlist at a time, newest first (see
      // `_newestRows`); a date-only index made SQLite sort every row.
      ('vod_channels', 'idx_vod_playlist_added', 'playlist_id, added_at'),
      ('series_items', 'idx_series_playlist_added', 'playlist_id, added_at'),
      ('vod_channels', 'idx_vod_playlist_cat', 'playlist_id, category_name'),
      ('series_items', 'idx_series_playlist_cat', 'playlist_id, category_name'),
      ('m3u_episodes', 'idx_m3u_episodes_show', 'playlist_id, series_id'),
    ]) {
      // Optional speed-up: a failure must never reach [_database]'s
      // catch, which would delete the whole catalog.
      try {
        await PerfDiagnostics.timed(
            'create $index',
            () => db.execute(
                'CREATE INDEX IF NOT EXISTS $index ON $table($columns)'));
      } catch (e) {
        debugPrint('CatalogDatabase: $index skipped: $e');
      }
    }
    // The single-column category / playlist indexes: every query filters by
    // playlist + category or by playlist (the indexes above cover both), so
    // they only made each saved row cost two more index updates. Dropped
    // only once the covering index is there. Same for the date-only index,
    // replaced by playlist + date (LOG-GT8TZG).
    for (final (table, cover, drop) in [
      (
        'vod_channels',
        'idx_vod_playlist_cat',
        ['idx_vod_category', 'idx_vod_playlist']
      ),
      (
        'series_items',
        'idx_series_playlist_cat',
        ['idx_series_category', 'idx_series_playlist']
      ),
      ('vod_channels', 'idx_vod_playlist_added', ['idx_vod_added']),
      ('series_items', 'idx_series_playlist_added', ['idx_series_added']),
    ]) {
      try {
        final has = await db.rawQuery(
            "SELECT 1 FROM sqlite_master WHERE type = 'index' AND name = ?",
            [cover]);
        if (has.isEmpty) continue;
        for (final index in drop) {
          await db.execute('DROP INDEX IF EXISTS $index');
        }
      } catch (e) {
        debugPrint('CatalogDatabase: $table index cleanup skipped: $e');
      }
    }
    _sigsReady = await _createSigTable(db);
    for (final MapEntry(key: table, value: index) in _searchIndexes.entries) {
      try {
        final has = await db.rawQuery(
            "SELECT 1 FROM sqlite_master WHERE type = 'index' AND name = ?",
            [index]);
        if (has.isNotEmpty) _indexedForSearch.add(table);
      } catch (e) {
        debugPrint('CatalogDatabase: $index not checked: $e');
      }
    }
    for (final MapEntry(key: table, value: index) in _tmdbIndexes.entries) {
      try {
        final has = await db.rawQuery(
            "SELECT 1 FROM sqlite_master WHERE type = 'index' AND name = ?",
            [index]);
        if (has.isNotEmpty) _indexedForTmdb.add(table);
      } catch (e) {
        debugPrint('CatalogDatabase: $index not checked: $e');
      }
    }
    return db;
  }

  static const _searchIndexes = {
    'vod_channels': 'idx_vod_search',
    'series_items': 'idx_series_search',
  };

  /// A title link's lookup by TMDB id ([idsWithTmdb]; Vesper Home opening a
  /// movie): without it every link read the whole table, 11-15 s on the
  /// owner's Homatics (2026-12-18). Made only once a link asks ([idsWithTmdb]
  /// starts it after its answer, never during a write pass), dropped with
  /// the search indexes through a big write: built with them it cost every
  /// device 16-19 s more after each playlist of an Update Content (owner's
  /// box, LOG-VRSNLL), used or not.
  static const _tmdbIndexes = {
    'vod_channels': 'idx_vod_tmdb',
    'series_items': 'idx_series_tmdb',
  };

  /// The tables whose TMDB index this instance made or found.
  final Set<String> _indexedForTmdb = {};

  /// The tables whose search index exists.
  final Set<String> _indexedForSearch = {};

  // ---- Search's indexes -----------------------------------------------------
  // Not made at open (cold start waits for the open): ~60 s after launch or
  // after the first search. They make a rewrite about 3x slower (131k rows:
  // 3.4 s against 1.1 on a PC), so a big catalog write goes without them:
  // [beginBulkWrite] / [endBulkWrite]. A missing one is just made again.

  /// A pass that writes this many rows drops the search indexes.
  int bulkWriteRows = defaultBulkWriteRows;
  static const defaultBulkWriteRows = 5000;

  int _bulkPasses = 0;
  int _bulkRows = 0;
  bool _searchDropped = false;
  bool _searchBuildWanted = false;
  int _searchDrops = 0;
  Future<void>? _searchBuild;

  /// A catalog write pass starts; every call needs its [endBulkWrite]. The
  /// search indexes go once the open passes are about to write
  /// [bulkWriteRows] rows (a pass where nothing changed drops nothing), or
  /// right away with [dropNow] (a writer this instance can't count: the M3U
  /// import's isolate).
  Future<void> beginBulkWrite({bool dropNow = false}) async {
    _bulkPasses++;
    if (dropNow && !_searchDropped) {
      await _dropSearchIndexes(await _database);
    }
  }

  /// A content update's write pass is going on.
  bool get bulkWriting => _bulkPasses > 0;

  /// The last open pass ending makes the indexes again.
  Future<void> endBulkWrite() async {
    if (--_bulkPasses > 0) return;
    final build = _searchDropped || _searchBuildWanted;
    _bulkRows = 0;
    _searchDropped = false;
    _searchBuildWanted = false;
    if (build) await buildSearchIndexes();
    afterBigWrite();
  }

  /// [writeGeneration] when the log was last emptied.
  int _emptiedAt = 0;

  /// The pending [afterBigWrite], tests.
  @visibleForTesting
  Future<void>? debugAfterBigWrite;

  /// After a big write (a content update's end, an M3U import, a playlist's
  /// rows deleted): the write-ahead log goes into the file and is emptied,
  /// on the database's own thread, never waiting for a reader. Nothing when
  /// nothing was written since the last time.
  void afterBigWrite() {
    if (writeGeneration == _emptiedAt) return;
    _emptiedAt = writeGeneration;
    debugAfterBigWrite = () async {
      try {
        await DbMaintenance.truncateWal(await _database, label: 'catalog');
      } catch (e) {
        debugPrint('CatalogDatabase: log not emptied: $e');
      }
    }();
  }

  // ---- size ---------------------------------------------------------------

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
    return DbMaintenance.compact(db, db.path,
        label: 'catalog',
        freeStorage: freeStorage,
        force: force,
        copyInMemory: copyInMemory);
  }

  /// Movie, show and M3U episode rows per playlist id (Storage page: the
  /// turned-off playlists' share).
  Future<Map<String, int>> rowsPerPlaylist() async {
    final db = await _database;
    final out = <String, int>{};
    for (final table in ['vod_channels', 'series_items', 'm3u_episodes']) {
      final rows = await db.rawQuery(
          'SELECT playlist_id, COUNT(*) AS n FROM $table GROUP BY playlist_id');
      for (final r in rows) {
        final id = r['playlist_id'] as String;
        out[id] = (out[id] ?? 0) + (r['n'] as int? ?? 0);
      }
    }
    return out;
  }

  /// Before [rows] rows are written.
  Future<void> _noteBulkRows(Database db, int rows) async {
    if (_bulkPasses == 0 || _searchDropped) return;
    _bulkRows += rows;
    if (_bulkRows >= bulkWriteRows) await _dropSearchIndexes(db);
  }

  Future<void> _dropSearchIndexes(Database db) async {
    // Marked before the first await: a search asked from now on goes
    // without, one asked before is already ahead of the DROP.
    _searchDropped = true;
    _searchDrops++;
    _searchBuild = null;
    _indexedForSearch.clear();
    _indexedForTmdb.clear();
    for (final index in [..._searchIndexes.values, ..._tmdbIndexes.values]) {
      try {
        await db.execute('DROP INDEX IF EXISTS $index');
      } catch (e) {
        debugPrint('CatalogSearch: $index not dropped: $e');
      }
    }
  }

  /// Makes the missing search indexes. During a write pass: when it ends.
  Future<void> buildSearchIndexes() {
    if (_bulkPasses > 0) {
      _searchBuildWanted = true;
      return Future.value();
    }
    return _searchBuild ??=
        _buildSearchIndexes().whenComplete(() => _searchBuild = null);
  }

  Future<void> _buildSearchIndexes() async {
    try {
      final db = await _database;
      for (final MapEntry(key: table, value: index) in _searchIndexes.entries) {
        if (_indexedForSearch.contains(table)) continue;
        if (_searchDropped) return;
        final drops = _searchDrops;
        final watch = Stopwatch()..start();
        // Everything Search reads to pick its titles, so it never opens the
        // rows it doesn't show (see `_searchRows`). The title key leads so
        // no other query can use it: they'd come back in name order.
        await db.execute('CREATE INDEX IF NOT EXISTS $index '
            'ON $table(search_name, playlist_id, category_name)');
        // Dropped again meanwhile: not there.
        if (drops != _searchDrops) return;
        _indexedForSearch.add(table);
        debugPrint('CatalogSearch: index built in '
            '${watch.elapsedMilliseconds} ms ($index)');
      }
    } catch (e) {
      // Search works without; tried again at the next search.
      debugPrint('CatalogSearch: index not built: $e');
    }
  }

  Future<void>? _tmdbBuild;

  /// Makes the TMDB id indexes a title link reads, once, after a link asked
  /// for one (never during a write pass; a drop meanwhile = not kept).
  Future<void> _buildTmdbIndexes() {
    if (_bulkPasses > 0 || _searchDropped) return Future.value();
    return _tmdbBuild ??= () async {
      try {
        final db = await _database;
        for (final MapEntry(key: table, value: index) in _tmdbIndexes.entries) {
          if (_indexedForTmdb.contains(table)) continue;
          if (_bulkPasses > 0 || _searchDropped) return;
          final drops = _searchDrops;
          final watch = Stopwatch()..start();
          await db
              .execute('CREATE INDEX IF NOT EXISTS $index ON $table(tmdb_id)');
          if (drops != _searchDrops) return;
          _indexedForTmdb.add(table);
          debugPrint('CatalogSearch: index built in '
              '${watch.elapsedMilliseconds} ms ($index)');
        }
      } catch (e) {
        debugPrint('CatalogSearch: TMDB index not built: $e');
      }
    }()
        .whenComplete(() => _tmdbBuild = null);
  }

  /// Movie + show rows stored for [playlistId].
  Future<int> searchRowCount(String playlistId) async {
    final db = await _database;
    final rows = await db.rawQuery(
        'SELECT (SELECT COUNT(*) FROM vod_channels WHERE playlist_id = ?) '
        '+ (SELECT COUNT(*) FROM series_items WHERE playlist_id = ?) AS n',
        [playlistId, playlistId]);
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  /// What each Xtream category's last saved download was made from
  /// (`category_sigs`, `PlaylistSession._rowsSig`): Update Content doesn't
  /// rewrite a category that came back the same. Optional: without the
  /// table every category is written, as before.
  bool _sigsReady = false;

  static Future<bool> _createSigTable(Database db) async {
    try {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS category_sigs (
          playlist_id TEXT NOT NULL,
          kind TEXT NOT NULL,
          category_name TEXT NOT NULL,
          sig TEXT NOT NULL,
          PRIMARY KEY (playlist_id, kind, category_name)
        )''');
      return true;
    } catch (e) {
      debugPrint('CatalogDatabase: category_sigs skipped: $e');
      return false;
    }
  }

  /// [sig] is the last one saved for the category and it still has [count]
  /// rows (a row count that moved = something else changed them).
  Future<bool> _unchanged(Database db, String kind, String table,
      String playlistId, String categoryName, String sig, int count) async {
    if (!_sigsReady) return false;
    try {
      final saved = await db.rawQuery(
          'SELECT sig FROM category_sigs '
          'WHERE playlist_id = ? AND kind = ? AND category_name = ?',
          [playlistId, kind, categoryName]);
      if (saved.isEmpty || saved.first['sig'] != sig) return false;
      final rows = await db.rawQuery(
          'SELECT COUNT(*) AS n FROM $table '
          'WHERE playlist_id = ? AND category_name = ?',
          [playlistId, categoryName]);
      return rows.first['n'] == count;
    } catch (_) {
      return false;
    }
  }

  /// In the category's write: its new [sig], or none (a write without one
  /// is never skipped next time).
  void _noteSig(Batch batch, String kind, String playlistId,
      String categoryName, String? sig) {
    if (!_sigsReady) return;
    if (sig == null) {
      batch.delete('category_sigs',
          where: 'playlist_id = ? AND kind = ? AND category_name = ?',
          whereArgs: [playlistId, kind, categoryName]);
    } else {
      batch.insert(
          'category_sigs',
          {
            'playlist_id': playlistId,
            'kind': kind,
            'category_name': categoryName,
            'sig': sig,
          },
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  /// A trivial query: how long it waits = the database's queue
  /// ([PerfDiagnostics]).
  Future<void> ping() async => (await _database).rawQuery('SELECT 1');

  /// A bigger page cache while an M3U import writes ~1M rows (its indexes
  /// stay in memory instead of being re-read from flash), then back to
  /// SQLite's default (2 MB). Never fails the import.
  Future<void> bulkWrites(bool on) async {
    try {
      await (await _database)
          .rawQuery('PRAGMA cache_size=${on ? -65536 : -2000}');
    } catch (e) {
      debugPrint('CatalogDatabase: cache_size: $e');
    }
  }

  /// Rows per playlist: `vod_channels` / `series_items` (Send log only).
  Future<Map<String, (int, int)>> rowCounts() async {
    final db = await _database;
    final out = <String, (int, int)>{};
    for (final (i, table) in ['vod_channels', 'series_items'].indexed) {
      final rows = await db.rawQuery(
          'SELECT playlist_id, COUNT(*) AS cnt FROM $table GROUP BY playlist_id');
      for (final r in rows) {
        final id = r['playlist_id'] as String;
        final n = r['cnt'] as int? ?? 0;
        final old = out[id] ?? (0, 0);
        out[id] = i == 0 ? (n, old.$2) : (old.$1, n);
      }
    }
    return out;
  }

  /// `ALTER TABLE ... ADD COLUMN` has no `IF NOT EXISTS` in SQLite, and
  /// adding one that's already there throws. Asking the table what it has
  /// first is the only way to make the step idempotent.
  static Future<void> _addColumnIfMissing(
      Database db, String table, String column, String type) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    final exists = columns.any((c) => c['name'] == column);
    if (exists) return;
    await db.execute('ALTER TABLE $table ADD COLUMN $column $type');
  }

  /// The episodes of an M3U playlist's shows: an M3U list has no show
  /// entries, only episode lines, which [M3uImport] groups into the
  /// `series_items` rows these belong to ([series_id]).
  static const _m3uEpisodesTable = '''
    CREATE TABLE IF NOT EXISTS m3u_episodes (
      id TEXT PRIMARY KEY,
      playlist_id TEXT NOT NULL,
      series_id INTEGER NOT NULL,
      category_name TEXT NOT NULL,
      season INTEGER NOT NULL,
      episode INTEGER NOT NULL,
      name TEXT NOT NULL,
      url TEXT NOT NULL,
      logo_url TEXT,
      subtitle_url TEXT,
      import_mark INTEGER
    )
  ''';

  Map<String, Object?> _channelToRow(String categoryName, Channel c) =>
      vodRow(categoryName, c);

  /// A `vod_channels` row; [importMark] for rows an M3U import writes.
  static Map<String, Object?> vodRow(String categoryName, Channel c,
          {int? importMark}) =>
      {
        'id': c.id,
        'playlist_id': c.playlistId,
        'category_name': categoryName,
        'name': c.name,
        'search_name': TitleSearch.key(c.name),
        'url': c.url,
        'logo_url': c.logoUrl,
        'subtitle_url': c.subtitleUrl,
        'is_favorite': c.isFavorite ? 1 : 0,
        'rating': c.rating,
        'added_at': c.addedAt?.millisecondsSinceEpoch,
        'series_id': c.seriesId,
        'series_name': c.seriesName,
        'series_cover_url': c.seriesCoverUrl,
        'tmdb_id': c.tmdbId,
        'release_date': c.releaseDate?.millisecondsSinceEpoch,
        'provider_year': c.providerYear,
        'poster_url': c.posterUrl,
        'backdrop_url': c.backdropUrl,
        'provider_poster_url': c.providerPosterUrl,
        'provider_backdrop_url': c.providerBackdropUrl,
        'tmdb_checked': c.tmdbCheckedMs,
        if (importMark != null) 'import_mark': importMark,
      };

  Channel _rowToChannel(Map<String, Object?> row) {
    final id = row['id'] as String;
    final playlistId = row['playlist_id'] as String;
    // Strip the playlist prefix back off — same '$playlistId::$rawId'
    // scheme every id is built with (see Channel.playlistId's doc
    // comment); only the first '::' matters, playlist ids don't contain
    // the delimiter themselves.
    final prefix = '$playlistId::';
    final rawId = id.startsWith(prefix) ? id.substring(prefix.length) : id;
    final addedAt = row['added_at'] as int?;
    final releaseDate = row['release_date'] as int?;
    return Channel(
      id: id,
      rawId: rawId,
      playlistId: playlistId,
      name: row['name'] as String,
      group: row['category_name'] as String,
      url: row['url'] as String,
      logoUrl: row['logo_url'] as String?,
      subtitleUrl: row['subtitle_url'] as String?,
      // Every row here is a movie or episode: an M3U one's id doesn't say
      // so the way Xtream's `xt_vod_` does (Channel.isLive).
      onDemand: true,
      isFavorite: isVodFavorite?.call(id) ?? (row['is_favorite'] as int) == 1,
      rating: row['rating'] as String?,
      addedAt:
          addedAt != null ? DateTime.fromMillisecondsSinceEpoch(addedAt) : null,
      seriesId: row['series_id'] as int?,
      seriesName: row['series_name'] as String?,
      seriesCoverUrl: row['series_cover_url'] as String?,
      tmdbId: row['tmdb_id'] as String?,
      releaseDate: releaseDate != null
          ? DateTime.fromMillisecondsSinceEpoch(releaseDate)
          : null,
      providerYear: row['provider_year'] as int?,
      posterUrl: row['poster_url'] as String?,
      backdropUrl: row['backdrop_url'] as String?,
      providerPosterUrl: row['provider_poster_url'] as String?,
      providerBackdropUrl: row['provider_backdrop_url'] as String?,
      tmdbCheckedMs: row['tmdb_checked'] as int?,
    );
  }

  Map<String, Object?> _seriesToRow(String categoryName, XtreamSeries s) =>
      seriesRow(categoryName, s);

  /// A `series_items` row; [importMark] for rows an M3U import writes.
  static Map<String, Object?> seriesRow(String categoryName, XtreamSeries s,
          {int? importMark}) =>
      {
        'id': s.id,
        'series_id': s.seriesId,
        'playlist_id': s.playlistId,
        'category_name': categoryName,
        'name': s.name,
        'search_name': TitleSearch.key(s.name),
        'cover_url': s.coverUrl,
        'is_favorite': s.isFavorite ? 1 : 0,
        'rating': s.rating,
        'added_at': s.addedAt?.millisecondsSinceEpoch,
        'tmdb_id': s.tmdbId,
        'release_date': s.releaseDate?.millisecondsSinceEpoch,
        'provider_year': s.providerYear,
        'poster_url': s.posterUrl,
        'backdrop_url': s.backdropUrl,
        'provider_backdrop_url': s.providerBackdropUrl,
        'tmdb_checked': s.tmdbCheckedMs,
        if (importMark != null) 'import_mark': importMark,
      };

  /// An `m3u_episodes` row: [c] is the episode's own M3U entry.
  static Map<String, Object?> episodeRow(Channel c,
          {required int seriesId,
          required int season,
          required int episode,
          required int importMark}) =>
      {
        'id': c.id,
        'playlist_id': c.playlistId,
        'series_id': seriesId,
        'category_name': c.group,
        'season': season,
        'episode': episode,
        'name': c.name,
        'url': c.url,
        'logo_url': c.logoUrl,
        'subtitle_url': c.subtitleUrl,
        'import_mark': importMark,
      };

  /// One batch of an M3U import ([M3uImport]): rows already in the
  /// database (same id) are replaced in place, so the catalog stays
  /// browsable while a refresh runs.
  Future<void> writeM3uRows(
      {List<Map<String, Object?>> vod = const [],
      List<Map<String, Object?>> series = const [],
      List<Map<String, Object?>> episodes = const []}) async {
    writeGeneration++;
    final db = await _database;
    for (final (table, rows) in [
      ('vod_channels', vod),
      ('series_items', series)
    ]) {
      if (rows.isEmpty) continue;
      final playlistId = rows.first['playlist_id'] as String;
      final kept = await (_m3uKept['$table\u0000$playlistId'] ??=
          _keptValues(db, table, 'playlist_id = ?', [playlistId]));
      if (kept.isEmpty) continue;
      for (final r in rows) {
        final old = kept[r['id']];
        if (old == null) continue;
        for (final column in _keptColumns(table)) {
          if (r.containsKey(column) && r[column] == null) {
            r[column] = old[column];
          }
        }
      }
    }
    final batch = db.batch();
    for (final (table, rows) in [
      ('vod_channels', vod),
      ('series_items', series),
      ('m3u_episodes', episodes),
    ]) {
      _insertMany(batch, table, rows);
    }
    await batch.commit(noResult: true);
  }

  /// An M3U import's kept values, read at its first batch (one per table
  /// and playlist), dropped when it finishes.
  final _m3uKept = <String, Future<Map<String, Map<String, Object?>>>>{};

  /// What a content update must not lose: TMDB's date, poster and backdrop
  /// (Expand catalog's TMDB sort), when TMDB was asked, and get_vod_info's
  /// artwork. A category's rows are rewritten from the provider's list on
  /// every update, which used to drop them all: the TMDB sort looked
  /// everything up again at the next open (owner, 2026-11-26).
  static List<String> _keptColumns(String table) => table == 'vod_channels'
      ? const [
          'release_date',
          'poster_url',
          'backdrop_url',
          'provider_poster_url',
          'provider_backdrop_url',
          'tmdb_checked',
        ]
      : const [
          'release_date',
          'poster_url',
          'backdrop_url',
          'provider_backdrop_url',
          'tmdb_checked',
        ];

  /// [where]'s rows that have any kept value, by id.
  Future<Map<String, Map<String, Object?>>> _keptValues(
      Database db, String table, String where, List<Object?> whereArgs) async {
    final columns = _keptColumns(table);
    final rows = await db.rawQuery(
        'SELECT id, ${columns.join(', ')} FROM $table WHERE $where AND '
        '(${columns.map((c) => '$c IS NOT NULL').join(' OR ')})',
        whereArgs);
    return {for (final r in rows) r['id'] as String: r};
  }

  static DateTime? _date(Object? ms) =>
      ms is int ? DateTime.fromMillisecondsSinceEpoch(ms) : null;

  /// One title's TMDB answer ([TmdbEnrichmentService]) in one write:
  /// what it found, and when it asked ([checkedMs]).
  Future<void> setVodTmdb(String id,
          {DateTime? releaseDate,
          String? posterUrl,
          String? backdropUrl,
          required int checkedMs}) =>
      _setTmdb(
          'vod_channels', id, releaseDate, posterUrl, backdropUrl, checkedMs);

  Future<void> setSeriesTmdb(String id,
          {DateTime? releaseDate,
          String? posterUrl,
          String? backdropUrl,
          required int checkedMs}) =>
      _setTmdb(
          'series_items', id, releaseDate, posterUrl, backdropUrl, checkedMs);

  Future<void> _setTmdb(String table, String id, DateTime? releaseDate,
      String? posterUrl, String? backdropUrl, int checkedMs) async {
    final db = await _database;
    await db.update(
        table,
        {
          if (releaseDate != null)
            'release_date': releaseDate.millisecondsSinceEpoch,
          if (posterUrl != null) 'poster_url': posterUrl,
          if (backdropUrl != null) 'backdrop_url': backdropUrl,
          'tmdb_checked': checkedMs,
        },
        where: 'id = ?',
        whereArgs: [id]);
  }

  /// Many rows per INSERT: one statement per row through the plugin made
  /// storing a 1.28M-entry list take 13 min on a Formuler (LOG-24KKHW).
  /// Kept under SQLite's 999 bound values (Android 11's build).
  static void _insertMany(
      Batch batch, String table, List<Map<String, Object?>> rows) {
    if (rows.isEmpty) return;
    final columns = rows.first.keys.toList();
    final perStatement = (999 ~/ columns.length).clamp(1, 500);
    final one = '(${List.filled(columns.length, '?').join(',')})';
    for (var start = 0; start < rows.length; start += perStatement) {
      final chunk =
          rows.sublist(start, (start + perStatement).clamp(0, rows.length));
      // Rows that don't share the first one's columns go one by one.
      final same = chunk.every(
          (r) => r.length == columns.length && columns.every(r.containsKey));
      if (!same) {
        for (final r in chunk) {
          batch.insert(table, r, conflictAlgorithm: ConflictAlgorithm.replace);
        }
        continue;
      }
      batch.rawInsert(
          'INSERT OR REPLACE INTO $table (${columns.join(',')}) VALUES '
          '${List.filled(chunk.length, one).join(',')}',
          [
            for (final r in chunk)
              for (final c in columns) r[c]
          ]);
    }
  }

  /// After a complete M3U import: drops the playlist's rows that import
  /// didn't write (titles the provider removed). A failed import never
  /// gets here, so it leaves the previous catalog in place.
  Future<void> finishM3uImport(String playlistId, int importMark) async {
    writeGeneration++;
    _m3uKept.removeWhere((k, _) => k.endsWith('\u0000$playlistId'));
    final db = await _database;
    for (final table in ['vod_channels', 'series_items', 'm3u_episodes']) {
      await db.delete(table,
          where:
              'playlist_id = ? AND (import_mark IS NULL OR import_mark != ?)',
          whereArgs: [playlistId, importMark]);
    }
  }

  /// One M3U show's episodes by season, in playlist order within each.
  Future<Map<int, List<Channel>>> getM3uEpisodes(
      String playlistId, int seriesId) async {
    final db = await _database;
    final rows = await db.query('m3u_episodes',
        where: 'playlist_id = ? AND series_id = ?',
        whereArgs: [playlistId, seriesId],
        orderBy: 'season, episode, rowid');
    final out = <int, List<Channel>>{};
    for (final row in rows) {
      final id = row['id'] as String;
      final prefix = '$playlistId::';
      out.putIfAbsent(row['season'] as int, () => []).add(Channel(
            id: id,
            rawId: id.startsWith(prefix) ? id.substring(prefix.length) : id,
            playlistId: playlistId,
            name: row['name'] as String,
            group: row['category_name'] as String,
            url: row['url'] as String,
            logoUrl: row['logo_url'] as String?,
            subtitleUrl: row['subtitle_url'] as String?,
            onDemand: true,
            isFavorite: isVodFavorite?.call(id) ?? false,
          ));
    }
    return out;
  }

  XtreamSeries _rowToSeries(Map<String, Object?> row) {
    final addedAt = row['added_at'] as int?;
    final releaseDate = row['release_date'] as int?;
    final id = row['id'] as String;
    return XtreamSeries(
      seriesId: row['series_id'] as int,
      playlistId: row['playlist_id'] as String,
      name: row['name'] as String,
      categoryId: row['category_name'] as String,
      coverUrl: row['cover_url'] as String?,
      isFavorite:
          isSeriesFavorite?.call(id) ?? (row['is_favorite'] as int) == 1,
      rating: row['rating'] as String?,
      addedAt:
          addedAt != null ? DateTime.fromMillisecondsSinceEpoch(addedAt) : null,
      tmdbId: row['tmdb_id'] as String?,
      releaseDate: releaseDate != null
          ? DateTime.fromMillisecondsSinceEpoch(releaseDate)
          : null,
      providerYear: row['provider_year'] as int?,
      posterUrl: row['poster_url'] as String?,
      backdropUrl: row['backdrop_url'] as String?,
      providerBackdropUrl: row['provider_backdrop_url'] as String?,
      tmdbCheckedMs: row['tmdb_checked'] as int?,
    );
  }

  /// Replaces (not merges) a category's rows — a re-fetch (e.g. "Update
  /// Content") should fully reflect the provider's current item list, not
  /// leave stale rows behind for items the provider removed. Scoped by
  /// `(category_name, playlist_id)` together — deleting by category name
  /// alone would also wipe a different playlist's same-named category.
  /// Bumped by every catalog write, so cached [categoryCounts] know to
  /// re-read.
  int writeGeneration = 0;

  /// Items per category of every playlist, keyed `playlistId` + `\u0000` +
  /// category name — [table] is `vod_channels` or `series_items`. One
  /// grouped query (group counts in the Movies/TV Shows groups column).
  Future<Map<String, int>> categoryCounts(String table) =>
      PerfDiagnostics.timed(
          'categoryCounts $table', () => _categoryCounts(table));

  Future<Map<String, int>> _categoryCounts(String table) async {
    assert(table == 'vod_channels' || table == 'series_items');
    final db = await _database;
    final rows = await db.rawQuery(
        'SELECT playlist_id, category_name, COUNT(*) AS cnt FROM $table GROUP BY playlist_id, category_name');
    return {
      for (final r in rows)
        '${r['playlist_id']}\u0000${r['category_name']}': r['cnt'] as int? ?? 0
    };
  }

  /// Replaces one category's movies. [sig]: what they were made from; when
  /// it's the last write's and the category still has as many rows, nothing
  /// is rewritten (the kept TMDB / artwork values are still copied onto
  /// [items]). True when written.
  Future<bool> upsertVodCategory(
          String playlistId, String categoryName, List<Channel> items,
          {String? sig}) =>
      PerfDiagnostics.timed('upsertVod n=${items.length}',
          () => _upsertVodCategory(playlistId, categoryName, items, sig));

  Future<bool> _upsertVodCategory(String playlistId, String categoryName,
      List<Channel> items, String? sig) async {
    final db = await _database;
    final kept = await _keptValues(db, 'vod_channels',
        'category_name = ? AND playlist_id = ?', [categoryName, playlistId]);
    for (final c in items) {
      if (kept[c.id] case final old?) {
        c.releaseDate ??= _date(old['release_date']);
        c.posterUrl ??= old['poster_url'] as String?;
        c.backdropUrl ??= old['backdrop_url'] as String?;
        c.providerPosterUrl ??= old['provider_poster_url'] as String?;
        c.providerBackdropUrl ??= old['provider_backdrop_url'] as String?;
        c.tmdbCheckedMs ??= old['tmdb_checked'] as int?;
      }
    }
    if (sig != null &&
        await _unchanged(db, 'vod', 'vod_channels', playlistId, categoryName,
            sig, items.length)) {
      return false;
    }
    await _noteBulkRows(db, items.length);
    writeGeneration++;
    final batch = db.batch();
    batch.delete('vod_channels',
        where: 'category_name = ? AND playlist_id = ?',
        whereArgs: [categoryName, playlistId]);
    // Many rows per INSERT, like the M3U import: one statement per movie
    // was half the time of an Xtream Update Content (uzumaki, Linux,
    // 164k movies: 541 ms per 1,610; 2.4x faster measured, 2026-11-23).
    _insertMany(batch, 'vod_channels',
        [for (final c in items) _channelToRow(categoryName, c)]);
    _noteSig(batch, 'vod', playlistId, categoryName, sig);
    await batch.commit(noResult: true);
    return true;
  }

  /// [pruneUnlistedCategories] holds a bigger drop than this many titles
  /// (and than half) back until it is seen again.
  static const bigPrune = 1000;
  static const pruneConfirmAfter = Duration(minutes: 30);

  /// Deletes [playlistId]'s rows in [table] (`vod_channels` /
  /// `series_items`) whose category isn't in [listed] (the provider's whole
  /// category list, just fetched), and those categories' `category_sigs`.
  /// One transaction. An Xtream category replace only rewrites the
  /// categories the provider lists, so a category it stopped listing kept
  /// its rows for ever: a trimmed Dispatcharr (135k movies to 21k) still
  /// showed the old titles in Search (cillfog, 1242, LOG-2VLXYL). [listed]
  /// empty = nothing deleted (a provider answering an empty list is a
  /// fault, not "no categories"). Returns (rows removed, categories).
  /// Favourites, the watch list and history keep their own copies.
  ///
  /// A drop of more than half the titles or categories (and more than
  /// [bigPrune] titles) is held back: a panel restarting mid-answer or a
  /// backup server with a shorter list looks the same, and the rows' TMDB
  /// dates and posters would be gone with them. Search and What's New show
  /// only listed categories anyway. What a later load, [pruneConfirmAfter]
  /// or more after the first, still doesn't list is removed then. [now]:
  /// tests.
  Future<(int, int)> pruneUnlistedCategories(
      String table, String playlistId, Set<String> listed,
      {DateTime? now}) async {
    assert(table == 'vod_channels' || table == 'series_items');
    if (listed.isEmpty) return (0, 0);
    final db = await _database;
    final stored = await db.rawQuery(
        'SELECT category_name, COUNT(*) AS n FROM $table '
        'WHERE playlist_id = ? GROUP BY category_name',
        [playlistId]);
    var gone = [
      for (final r in stored)
        if (!listed.contains(r['category_name'] as String))
          (r['category_name'] as String, r['n'] as int? ?? 0)
    ];
    final kind = table == 'vod_channels' ? 'vod' : 'series';
    final total = stored.fold<int>(0, (n, r) => n + (r['n'] as int? ?? 0));
    final goneRows = gone.fold<int>(0, (n, g) => n + g.$2);
    final big = goneRows > bigPrune &&
        (goneRows * 2 > total || gone.length * 2 > stored.length);
    await db.execute('CREATE TABLE IF NOT EXISTS prune_pending ('
        'playlist_id TEXT NOT NULL, kind TEXT NOT NULL, '
        'names TEXT NOT NULL, seen INTEGER NOT NULL, '
        'PRIMARY KEY (playlist_id, kind))');
    const mine = 'playlist_id = ? AND kind = ?';
    if (big) {
      final at = now ?? DateTime.now();
      final pending = await db
          .query('prune_pending', where: mine, whereArgs: [playlistId, kind]);
      final first = pending.firstOrNull;
      final since = first == null
          ? null
          : at.difference(
              DateTime.fromMillisecondsSinceEpoch(first['seen'] as int));
      if (since == null || since < pruneConfirmAfter) {
        if (first == null) {
          await db.insert('prune_pending', {
            'playlist_id': playlistId,
            'kind': kind,
            'names': jsonEncode([for (final g in gone) g.$1]),
            'seen': at.millisecondsSinceEpoch,
          });
        }
        debugPrint('CatalogPrune: $table held back, the list drops $goneRows '
            'of $total titles: removed if a later load says so too');
        return (0, 0);
      }
      final before = (jsonDecode(first!['names'] as String) as List).toSet();
      gone = [
        for (final g in gone)
          if (before.contains(g.$1)) g
      ];
    }
    await db
        .delete('prune_pending', where: mine, whereArgs: [playlistId, kind]);
    if (gone.isEmpty) return (0, 0);
    writeGeneration++;
    await db.transaction((txn) async {
      // SQLite's variable limit: a few hundred names at a time.
      for (var i = 0; i < gone.length; i += 400) {
        final names = [
          for (final g in gone.skip(i).take(400)) g.$1,
        ];
        final marks = List.filled(names.length, '?').join(', ');
        await txn.rawDelete(
            'DELETE FROM $table WHERE playlist_id = ? '
            'AND category_name IN ($marks)',
            [playlistId, ...names]);
        if (_sigsReady) {
          await txn.rawDelete(
              'DELETE FROM category_sigs WHERE playlist_id = ? AND kind = ? '
              'AND category_name IN ($marks)',
              [playlistId, kind, ...names]);
        }
      }
    });
    afterBigWrite();
    return (gone.fold<int>(0, (n, g) => n + g.$2), gone.length);
  }

  /// [orderBy]: `CatalogSort.orderBy` (the saved Expand catalog sort), so
  /// a [limit]ed browse row keeps the right titles.
  Future<List<Channel>> getVodCategory(String playlistId, String categoryName,
      {int? limit, String? orderBy}) async {
    final db = await _database;
    final rows = await db.query('vod_channels',
        where: 'category_name = ? AND playlist_id = ?',
        whereArgs: [categoryName, playlistId],
        orderBy: orderBy,
        limit: limit);
    return rows.map(_rowToChannel).toList();
  }

  /// The category's *real* item count, ignoring [getVodCategory]'s
  /// `limit` — used so the UI can show a category's true size (a
  /// provider's actual "5,000 movies in this one category" figure)
  /// instead of the display-side render cap, which callers otherwise
  /// have no way to distinguish from the true count (both look like
  /// "here are some items", nothing says "there were more").
  Future<int> getVodCategoryCount(
      String playlistId, String categoryName) async {
    final db = await _database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM vod_channels WHERE category_name = ? AND playlist_id = ?',
        [categoryName, playlistId]);
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Searches the *entire* local catalog by title, not just whatever
  /// happens to be paged into memory this session — confirmed on real
  /// hardware as a genuine gap: `PlaylistManager.allCachedVod`/
  /// `allCachedSeries` (what `SearchScreen` used to search) only ever
  /// held up to 300 items per category (`_maxItemsPerCategory`, applied
  /// when a category is loaded into memory), even though every item past
  /// that cap was already sitting here in the database the whole time. A
  /// title anywhere past position #300 in a large category (some
  /// providers bundle thousands of items under one category) was
  /// invisible to search even though it was fully synced. Querying here
  /// instead searches everything ever persisted, regardless of that cap
  /// or of which categories happen to be "warmed" into memory right now.
  ///
  /// Filtered in SQL, not by pulling every row into Dart and scanning
  /// there — this catalog can be 100k+ items, and `LIKE` lets SQLite do
  /// that scan natively instead of marshaling the whole table across the
  /// platform channel on every keystroke. Stored `search_name` keys share
  /// TitleSearch's Unicode/case/accent and separator folding. Every query
  /// word must appear; user punctuation cannot become SQL wildcards.
  ///
  /// [playlistIds] restricts results to those playlists — the caller
  /// passes only the currently-*enabled* ones, so a disabled playlist's
  /// stale cached rows don't leak into search results.
  Future<List<Channel>> searchVod(String query, List<String> playlistIds,
          {int limit = 200}) =>
      PerfDiagnostics.timed(
          'searchVod', () => _searchVod(query, playlistIds, limit: limit));

  Future<List<Channel>> _searchVod(String query, List<String> playlistIds,
      {int limit = 200}) async {
    final search = TitleSearch(query);
    if (playlistIds.isEmpty || search.isEmpty) return [];
    final rows = await _searchRows('vod_channels', search, playlistIds, limit);
    return rows.map(_rowToChannel).toList();
  }

  /// What's New's search for a whole page of trending titles in one pass:
  /// every row whose name holds all the words of at least one of [titles]
  /// (each a [TitleSearch.terms]), with only what matching needs. A
  /// [searchVod] per title read the whole table each time: ~50 of them,
  /// ~1.1 s each, after a profile switch on 131k movies (owner's Homatics,
  /// LOG-R9AZZH).
  Future<List<TitleCandidate>> vodTitleCandidates(
          List<List<String>> titles, List<String> playlistIds) =>
      PerfDiagnostics.timed('vodTitleCandidates',
          () => _titleCandidates('vod_channels', titles, playlistIds));

  /// See [vodTitleCandidates] — same for series ([TitleCandidate.group] is
  /// the category).
  Future<List<TitleCandidate>> seriesTitleCandidates(
          List<List<String>> titles, List<String> playlistIds) =>
      PerfDiagnostics.timed('seriesTitleCandidates',
          () => _titleCandidates('series_items', titles, playlistIds));

  Future<List<TitleCandidate>> _titleCandidates(
      String table, List<List<String>> titles, List<String> playlistIds) async {
    // Eight words are plenty to narrow a title down, and keep the statement
    // under old Android's limit on parameters.
    final wanted = [
      for (final terms in titles)
        if (terms.isNotEmpty) terms.take(8).toList()
    ];
    if (playlistIds.isEmpty || wanted.isEmpty) return [];
    final db = await _database;
    final placeholders = List.filled(playlistIds.length, '?').join(', ');
    // instr, not LIKE: both sides are already folded, and it is much cheaper.
    // A title of three letters or fewer ("It", "Us") is found inside a third
    // of the catalog, every row of it read into memory (the search per title
    // stopped at 40): only names a little longer than it (a year, a "EN -"
    // or quality prefix) can be that title (matchTrending compares titleKey).
    String test(List<String> terms) {
      final joined = terms.join();
      final words = terms.map((_) => 'instr(search_name, ?) > 0').join(' AND ');
      return joined.runes.length <= 3
          ? '($words AND length(search_name) <= ${joined.length + 16})'
          : '($words)';
    }

    final any = wanted.map(test).join(' OR ');
    final rows = await db.query(
      table,
      columns: const [
        'id',
        'playlist_id',
        'category_name',
        'name',
        'search_name',
        'tmdb_id',
        'release_date',
      ],
      where: 'playlist_id IN ($placeholders) AND ($any)',
      whereArgs: [...playlistIds, for (final terms in wanted) ...terms],
    );
    return rows.map((row) {
      final date = row['release_date'] as int?;
      return (
        id: row['id'] as String,
        playlistId: row['playlist_id'] as String,
        group: row['category_name'] as String,
        name: row['name'] as String,
        searchName: row['search_name'] as String,
        tmdbId: row['tmdb_id'] as String?,
        releaseDate:
            date != null ? DateTime.fromMillisecondsSinceEpoch(date) : null,
      );
    }).toList();
  }

  /// The rows of [table] whose name holds every word of [search], in
  /// playlist and category order, at most [limit]. Two steps in one
  /// statement: the matching rowids come off the search index alone, then
  /// only those rows are read. Reading every row to test its name took
  /// 1.1 s idle and 6.6 s busy on a 131k-movie box (owner's Homatics).
  Future<List<Map<String, Object?>>> _searchRows(String table,
      TitleSearch search, List<String> playlistIds, int limit) async {
    final db = await _database;
    final args = [
      ...search.terms,
      ...playlistIds,
      search.compact,
      _searchCandidates,
    ];
    Future<List<Map<String, Object?>>> ask(bool indexed) => db.rawQuery(
        searchCandidatesSql(table,
            words: search.terms.length,
            playlists: playlistIds.length,
            indexed: indexed),
        args);
    List<Map<String, Object?>> candidates;
    try {
      if (!_indexedForSearch.contains(table)) throw StateError('no index');
      candidates = await ask(true);
    } catch (e) {
      if (_indexedForSearch.remove(table)) {
        // Dropped by another instance (an update with the app closed).
        debugPrint('CatalogSearch: searching without the index: $e');
      }
      // No build from here: a first search right after a launch made them
      // on top of the launch's work (LOG-XDMFCK); main.dart's timer does.
      candidates = await ask(false);
    }
    // Best first before the cut (cillfog, Discord, 2026-12-08: "War" gave
    // 200 hits in catalog order and the show "WAR" wasn't among the first
    // 150), then the rows of the best few only.
    final keep = rankSearchCandidates(
        [for (final c in candidates) (c['r'] as int, c['k'] as String)], search,
        keep: limit * 2);
    if (keep.isEmpty) return const [];
    final rows = <Map<String, Object?>>[];
    for (var i = 0; i < keep.length; i += 500) {
      final part = keep.sublist(i, math.min(i + 500, keep.length));
      rows.addAll(await db.rawQuery(
          'SELECT rowid AS search_rowid, * FROM $table WHERE rowid IN '
          '(${List.filled(part.length, '?').join(', ')})',
          part));
    }
    final place = {for (final (i, id) in keep.indexed) id: i};
    // Among those, a word that starts where the query does beats one found
    // inside another word ("Swat" vs "...takes watch"), as Search ranks.
    final ranked = [
      for (final r in rows)
        (
          row: r,
          word: search.rank(r['name'] as String? ?? '') ?? 4,
          tier: searchTier(r['search_name'] as String, search),
          place: place[r['search_rowid']]!,
        )
    ];
    // The key has no spaces, so "Subway" looks like a tagged "way": a query
    // found only inside a word is never the title itself or its start.
    int tierOf(int tier, int word) => word >= 2 && tier < 2 ? 2 : tier;
    ranked.sort((a, b) {
      final ta = tierOf(a.tier, a.word), tb = tierOf(b.tier, b.word);
      if (ta != tb) return ta - tb;
      if (a.word != b.word) return a.word - b.word;
      return a.place - b.place;
    });
    return [for (final r in ranked.take(limit)) r.row];
  }

  /// How many matches a search ranks (the index's own rows: name keys and
  /// row ids only).
  static const _searchCandidates = 5000;

  /// Tags a provider puts before a title ("4K: War", "SUB - War", "EN| War"):
  /// left out when judging an exact title or one that starts with the
  /// query. Folded and joined, as [TitleSearch.key] has them.
  // Only tags that rarely start a word: the key has no spaces left, so a
  // two-letter language ("en") would cut "Entourage" into "tourage".
  static const _titleTags = [
    '4k',
    'uhd',
    'fhd',
    'hdr',
    'sub',
    'subs',
    'vost',
    'vostfr',
    'multi',
    'imax',
    '3d',
    'latino',
  ];

  static final _trailingYear = RegExp(r'(19|20)\d\d$');

  /// [key] without its provider tags in front and a year at its end.
  static String _coreKey(String key, int queryLength) {
    var core = key;
    for (var pass = 0; pass < 2; pass++) {
      String? cut;
      for (final tag in _titleTags) {
        if (core.startsWith(tag) && core.length - tag.length >= queryLength) {
          if (cut == null || tag.length > cut.length) cut = tag;
        }
      }
      if (cut == null) break;
      core = core.substring(cut.length);
    }
    if (core.length - 4 >= queryLength) {
      core = core.replaceFirst(_trailingYear, '');
    }
    return core;
  }

  /// 0: the title itself ("War", "4K: War (1983)"); 1: it starts with the
  /// words; 2: the words together inside it; 3: the words apart.
  @visibleForTesting
  static int searchTier(String key, TitleSearch search) {
    final q = search.compact;
    final core = _coreKey(key, q.length);
    if (core == q || key == q) return 0;
    if (core.startsWith(q) || key.startsWith(q)) return 1;
    if (key.contains(q)) return 2;
    return 3;
  }

  /// The row ids of [candidates] ((row id, name key)) best first: by
  /// [searchTier], then the shorter name, then catalog order. At most
  /// [keep].
  @visibleForTesting
  static List<int> rankSearchCandidates(
      List<(int, String)> candidates, TitleSearch search,
      {required int keep}) {
    final q = search.compact.length;
    final scored = [
      for (final (id, key) in candidates)
        (searchTier(key, search), _coreKey(key, q).length, id)
    ]..sort((a, b) {
        if (a.$1 != b.$1) return a.$1 - b.$1;
        if (a.$2 != b.$2) return a.$2 - b.$2;
        return a.$3 - b.$3;
      });
    return [for (final s in scored.take(keep)) s.$3];
  }

  /// The candidates of a search: row id and name key of the rows whose name
  /// holds every word, off the search index alone. The arguments: the
  /// words, the playlist ids, the words joined, the limit.
  ///
  /// The ones starting with the words (or after a short tag) come first,
  /// shortest first: the index is in name order, so a plain LIMIT on a
  /// common word kept only the A's and lost "War" itself.
  @visibleForTesting
  static String searchCandidatesSql(String table,
      {required int words, required int playlists, bool indexed = true}) {
    final index = indexed ? ' INDEXED BY ${_searchIndexes[table]}' : '';
    final named = List.filled(words, 'instr(search_name, ?) > 0').join(' AND ');
    final ids = List.filled(playlists, '?').join(', ');
    return 'SELECT rowid AS r, search_name AS k FROM $table$index '
        'WHERE $named AND +playlist_id IN ($ids) '
        'ORDER BY instr(search_name, ?) NOT BETWEEN 1 AND 7, '
        'length(search_name) LIMIT ?';
  }

  /// Looks up specific VOD items by their composite [Channel.id] —
  /// `PlaylistManager`'s curated "What's New" selection persists an
  /// ordered id list (see `AppConstants.keyWhatsNewVodIds`'s doc
  /// comment), not full `Channel` objects, and the matched item's own
  /// category might not even be loaded into memory this session (it was
  /// matched via a full-catalog [searchVod], independent of what's
  /// currently warmed) — this is the DB-level read that list needs to
  /// become real `Channel`s again. Result order is *not* guaranteed to
  /// match [ids]' order (SQL `IN` doesn't promise that) — callers that
  /// care re-order by id themselves.
  Future<List<Channel>> getVodByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final db = await _database;
    final placeholders = List.filled(ids.length, '?').join(', ');
    final rows = await db.query('vod_channels',
        where: 'id IN ($placeholders)', whereArgs: ids);
    return rows.map(_rowToChannel).toList();
  }

  /// Category-name substrings the "What's New" carousel refuses to
  /// surface, however recently something in them was added — an
  /// auto-playing slideshow the user didn't ask to browse into is a
  /// different thing from the category existing at all, so this doesn't
  /// hide the category itself (see `PlaylistSession.hiddenGroups` for
  /// that, a separate, deliberate per-category opt-out) — it just keeps
  /// this one uninvited surface from dipping into it. SQLite's `LIKE` is
  /// already case-insensitive for plain ASCII text like these. The same
  /// words a Kids profile always hides ([adultGroupWords]).
  static String _excludeAdultCategoriesClause() =>
      adultGroupWords.map((_) => 'category_name NOT LIKE ?').join(' AND ');

  static List<String> _excludeAdultCategoriesArgs() =>
      adultGroupWords.map((k) => '%$k%').toList();

  /// The newest [limit] rows of [table] across [playlistIds], adult
  /// categories left out. One query per playlist, each reading the
  /// playlist + added-date index backwards and stopping at [limit], then
  /// merged: a single `playlist_id IN (...)` query made SQLite read and sort
  /// every row of those playlists (277k movies: 3-4.5 s per query on an Onn
  /// box, queued 3-4 deep after every profile switch, rows and search
  /// waiting up to a minute; LOG-GT8TZG).
  Future<List<Map<String, Object?>>> _newestRows(
      String table, List<String> playlistIds, int limit) async {
    final db = await _database;
    final rows = <Map<String, Object?>>[];
    for (final id in playlistIds.toSet()) {
      rows.addAll(await db.query(
        table,
        where: 'playlist_id = ? AND added_at IS NOT NULL'
            ' AND ${_excludeAdultCategoriesClause()}',
        whereArgs: [id, ..._excludeAdultCategoriesArgs()],
        orderBy: 'added_at DESC',
        limit: limit,
      ));
    }
    if (rows.length > 1) {
      rows.sort(
          (a, b) => (b['added_at'] as int).compareTo(a['added_at'] as int));
    }
    return rows.length > limit ? rows.sublist(0, limit) : rows;
  }

  /// The newest movies the provider has, newest first — what the TV
  /// layout's "What's New" carousel shows. Scoped to [playlistIds] (the
  /// currently-enabled ones) exactly like [searchVod]; rows with no
  /// `added_at` are skipped outright rather than sorted as if they were
  /// ancient, so a provider that doesn't report the field contributes
  /// nothing here instead of filling the carousel with arbitrary titles.
  Future<List<Channel>> getRecentlyAddedVod(List<String> playlistIds,
          {int limit = 5}) =>
      PerfDiagnostics.timed(
          'recentVod', () => _getRecentlyAddedVod(playlistIds, limit: limit));

  Future<List<Channel>> _getRecentlyAddedVod(List<String> playlistIds,
      {int limit = 5}) async {
    if (playlistIds.isEmpty) return [];
    final rows = await _newestRows('vod_channels', playlistIds, limit);
    return rows.map(_rowToChannel).toList();
  }

  /// Replaces one category's shows; [sig] as in [upsertVodCategory].
  Future<bool> upsertSeriesCategory(
          String playlistId, String categoryName, List<XtreamSeries> items,
          {String? sig}) =>
      PerfDiagnostics.timed('upsertSeries n=${items.length}',
          () => _upsertSeriesCategory(playlistId, categoryName, items, sig));

  Future<bool> _upsertSeriesCategory(String playlistId, String categoryName,
      List<XtreamSeries> items, String? sig) async {
    final db = await _database;
    final kept = await _keptValues(db, 'series_items',
        'category_name = ? AND playlist_id = ?', [categoryName, playlistId]);
    for (final s in items) {
      if (kept[s.id] case final old?) {
        s.releaseDate ??= _date(old['release_date']);
        s.posterUrl ??= old['poster_url'] as String?;
        s.backdropUrl ??= old['backdrop_url'] as String?;
        s.providerBackdropUrl ??= old['provider_backdrop_url'] as String?;
        s.tmdbCheckedMs ??= old['tmdb_checked'] as int?;
      }
    }
    if (sig != null &&
        await _unchanged(db, 'series', 'series_items', playlistId, categoryName,
            sig, items.length)) {
      return false;
    }
    await _noteBulkRows(db, items.length);
    writeGeneration++;
    final batch = db.batch();
    batch.delete('series_items',
        where: 'category_name = ? AND playlist_id = ?',
        whereArgs: [categoryName, playlistId]);
    _insertMany(batch, 'series_items',
        [for (final s in items) _seriesToRow(categoryName, s)]);
    _noteSig(batch, 'series', playlistId, categoryName, sig);
    await batch.commit(noResult: true);
    return true;
  }

  Future<List<XtreamSeries>> getSeriesCategory(
      String playlistId, String categoryName,
      {int? limit, String? orderBy}) async {
    final db = await _database;
    final rows = await db.query('series_items',
        where: 'category_name = ? AND playlist_id = ?',
        whereArgs: [categoryName, playlistId],
        orderBy: orderBy,
        limit: limit);
    return rows.map(_rowToSeries).toList();
  }

  /// See [searchVod]'s doc comment — same idea for series.
  Future<List<XtreamSeries>> searchSeries(
          String query, List<String> playlistIds, {int limit = 200}) =>
      PerfDiagnostics.timed('searchSeries',
          () => _searchSeries(query, playlistIds, limit: limit));

  Future<List<XtreamSeries>> _searchSeries(
      String query, List<String> playlistIds,
      {int limit = 200}) async {
    final search = TitleSearch(query);
    if (playlistIds.isEmpty || search.isEmpty) return [];
    final rows = await _searchRows('series_items', search, playlistIds, limit);
    return rows.map(_rowToSeries).toList();
  }

  /// See [getVodByIds]'s doc comment — same idea for series.
  /// Row ids of the movies (or, [series], the shows) carrying TMDB id
  /// [tmdbId], at most [limit]: a `vespertv://title` link (TitleLink).
  /// `idx_vod_tmdb` / `idx_series_tmdb` once made (see [_tmdbIndexes]);
  /// before that one scan.
  Future<List<String>> idsWithTmdb(String tmdbId,
      {bool series = false, int limit = 20}) async {
    final db = await _database;
    final rows = await db.query(series ? 'series_items' : 'vod_channels',
        columns: ['id'],
        where: 'tmdb_id = ?',
        whereArgs: [tmdbId],
        limit: limit);
    // Asked once: the next links read the index (made after this answer).
    if (!_indexedForTmdb.contains(series ? 'series_items' : 'vod_channels')) {
      unawaited(_buildTmdbIndexes());
    }
    return [for (final r in rows) r['id'] as String];
  }

  Future<List<XtreamSeries>> getSeriesByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final db = await _database;
    final placeholders = List.filled(ids.length, '?').join(', ');
    final rows = await db.query('series_items',
        where: 'id IN ($placeholders)', whereArgs: ids);
    return rows.map(_rowToSeries).toList();
  }

  // --- Expand catalog on All (owner, 2026-12-11) --------------------------
  //
  // Every title of Movies or TV Shows at once: 247,501 movies for one user
  // (LOG-HEATF2). Never all of them in memory: the grid gets the titles'
  // row ids in the sort's order ([allCatalogKeys], ~1 MB for 250k), then
  // reads the titles it shows a page at a time ([vodByKeys] /
  // [seriesByKeys]). The groups the tab shows go into a temporary table
  // once per open ([setAllCatalogGroups]): hundreds of them are past
  // SQLite's parameter limit on older Androids.

  static const _allGroupsTable = 'all_catalog_groups';
  static const _inAllGroups = 'EXISTS (SELECT 1 FROM $_allGroupsTable g '
      'WHERE g.p = playlist_id AND g.c = category_name)';

  /// An own Movies / TV Shows group's Expand catalog (`UserVodGroups`):
  /// only these titles of the groups ([setAllCatalogGroups]' `ids`).
  static const _allIdsTable = 'all_catalog_ids';
  bool _allIdsOn = false;

  /// [_inAllGroups], and the own group's titles when one is open.
  String _inAll(String table) => _allIdsOn
      ? '$_inAllGroups AND $table.id IN (SELECT id FROM $_allIdsTable)'
      : _inAllGroups;

  /// The groups (category names by playlist id) the All catalog shows.
  /// [ids]: only these titles of them (an own group's Expand catalog: tens
  /// of thousands after a streaming-service sort, written 400 a statement).
  Future<void> setAllCatalogGroups(Map<String, List<String>> groups,
      {List<String>? ids}) async {
    final db = await _database;
    await db.execute('CREATE TEMP TABLE IF NOT EXISTS $_allGroupsTable '
        '(p TEXT NOT NULL, c TEXT NOT NULL, PRIMARY KEY (p, c)) WITHOUT ROWID');
    final batch = db.batch()..rawDelete('DELETE FROM $_allGroupsTable');
    groups.forEach((playlistId, titles) {
      for (final title in titles) {
        batch.rawInsert(
            'INSERT OR IGNORE INTO $_allGroupsTable (p, c) VALUES (?, ?)',
            [playlistId, title]);
      }
    });
    await batch.commit(noResult: true);
    _allIdsOn = false;
    if (ids == null) return;
    await db.execute('CREATE TEMP TABLE IF NOT EXISTS $_allIdsTable '
        '(id TEXT PRIMARY KEY) WITHOUT ROWID');
    await db.rawDelete('DELETE FROM $_allIdsTable');
    for (var at = 0; at < ids.length; at += 10000) {
      final part = db.batch();
      final end = math.min(at + 10000, ids.length);
      for (var from = at; from < end; from += 400) {
        final chunk = ids.sublist(from, math.min(from + 400, end));
        part.rawInsert(
            'INSERT OR IGNORE INTO $_allIdsTable (id) VALUES '
            '${List.filled(chunk.length, '(?)').join(',')}',
            chunk);
      }
      await part.commit(noResult: true);
    }
    _allIdsOn = true;
  }

  /// Per category of [playlistIds]: its titles and how many carry a TMDB id
  /// (an AI's streaming-service sort counts and estimates with it). One
  /// pass over the table.
  Future<List<({String playlistId, String category, int total, int withTmdb})>>
      categoryTitleCounts(
          {required bool series, required List<String> playlistIds}) async {
    if (playlistIds.isEmpty) return const [];
    final db = await _database;
    final table = series ? 'series_items' : 'vod_channels';
    final rows = await db.rawQuery(
        'SELECT playlist_id AS p, category_name AS c, count(*) AS n, '
        "sum(CASE WHEN tmdb_id IS NOT NULL AND tmdb_id NOT IN ('', '0') "
        'THEN 1 ELSE 0 END) AS t FROM $table WHERE playlist_id IN '
        '(${List.filled(playlistIds.length, '?').join(', ')}) '
        'GROUP BY playlist_id, category_name',
        playlistIds);
    return [
      for (final r in rows)
        (
          playlistId: r['p'] as String,
          category: r['c'] as String,
          total: r['n'] as int,
          withTmdb: (r['t'] as int?) ?? 0,
        )
    ];
  }

  /// One category's titles in short (an AI's listing, the streaming-service
  /// sort), in saved order: after row id [afterKey], skipping [offset], at
  /// most [limit].
  Future<List<CatalogBrief>> categoryBriefs({
    required bool series,
    required String playlistId,
    required String category,
    int afterKey = 0,
    int offset = 0,
    required int limit,
  }) async {
    final db = await _database;
    final table = series ? 'series_items' : 'vod_channels';
    final rows = await db.rawQuery(
        'SELECT rowid AS k, id, name, tmdb_id, provider_year, release_date '
        'FROM $table WHERE playlist_id = ? AND category_name = ? '
        'AND rowid > ? ORDER BY rowid LIMIT ? OFFSET ?',
        [playlistId, category, afterKey, limit, offset]);
    return [
      for (final r in rows)
        (
          key: r['k'] as int,
          id: r['id'] as String,
          name: r['name'] as String,
          tmdbId: _tmdbNumber(r['tmdb_id']),
          year: r['provider_year'] as int? ??
              (r['release_date'] is int
                  ? DateTime.fromMillisecondsSinceEpoch(
                          r['release_date'] as int)
                      .year
                  : null),
        )
    ];
  }

  static int? _tmdbNumber(Object? raw) {
    final n = int.tryParse('${raw ?? ''}'.trim());
    return n == null || n <= 0 ? null : n;
  }

  /// The row ids of every title in [setAllCatalogGroups]' groups, in
  /// [orderBy]'s order (`CatalogSort.orderBy`; null = the order they were
  /// saved in, the provider's). Sorted once into a TEMP table (its `pos`
  /// follows the sort), then read back [allKeysChunk] at a time: Android
  /// reads results through a 2 MB CursorWindow, and one `group_concat` row
  /// of 250k ids came close to it. Each chunk's numbers are read off the UI
  /// isolate. No window functions: Android 7-10's SQLite is older than 3.25.
  Future<Int32List> allCatalogKeys({required bool series, String? orderBy}) {
    // One at a time: a new sort while one is read must not drop its table.
    final run = _allKeysRun
        .catchError((_) => Int32List(0))
        .then((_) => _allCatalogKeys(series: series, orderBy: orderBy));
    _allKeysRun = run;
    return run;
  }

  Future<Int32List> _allKeysRun = Future.value(Int32List(0));

  Future<Int32List> _allCatalogKeys(
      {required bool series, String? orderBy}) async {
    final db = await _database;
    final table = series ? 'series_items' : 'vod_channels';
    final order = orderBy == null ? 'rowid' : '$orderBy, rowid';
    await db.execute('DROP TABLE IF EXISTS $_allKeysTable');
    await db.execute('CREATE TEMP TABLE $_allKeysTable '
        '(pos INTEGER PRIMARY KEY, k INTEGER NOT NULL)');
    await db.execute('INSERT INTO $_allKeysTable (k) '
        'SELECT rowid FROM $table WHERE ${_inAll(table)} ORDER BY $order');
    final total = Sqflite.firstIntValue(
            await db.rawQuery('SELECT count(*) FROM $_allKeysTable')) ??
        0;
    final keys = Int32List(total);
    var filled = 0;
    for (var from = 0; from < total; from += allKeysChunk) {
      final rows = await db.rawQuery(
          'SELECT group_concat(k) AS keys FROM (SELECT k FROM $_allKeysTable '
          'WHERE pos > ? AND pos <= ? ORDER BY pos)',
          [from, from + allKeysChunk]);
      final joined = rows.firstOrNull?['keys'] as String?;
      if (joined == null || joined.isEmpty) continue;
      final chunk = await compute(_parseKeys, joined);
      keys.setRange(filled, filled + chunk.length, chunk);
      filled += chunk.length;
    }
    await db.execute('DROP TABLE IF EXISTS $_allKeysTable');
    return filled == total ? keys : Int32List.sublistView(keys, 0, filled);
  }

  static const _allKeysTable = 'all_catalog_keys';

  /// Row ids per read in [allCatalogKeys] (~350 KB of text).
  @visibleForTesting
  static int allKeysChunk = 50000;

  /// The movies of [keys] (row ids), in [keys]' order; null for a row gone
  /// since the keys were read.
  Future<List<Channel?>> vodByKeys(List<int> keys) async => [
        for (final row in await _rowsByKeys('vod_channels', keys))
          row == null ? null : _rowToChannel(row)
      ];

  /// [vodByKeys] for shows.
  Future<List<XtreamSeries?>> seriesByKeys(List<int> keys) async => [
        for (final row in await _rowsByKeys('series_items', keys))
          row == null ? null : _rowToSeries(row)
      ];

  Future<List<Map<String, Object?>?>> _rowsByKeys(
      String table, List<int> keys) async {
    if (keys.isEmpty) return const [];
    final db = await _database;
    final rows = await db.rawQuery(
        'SELECT rowid AS k, * FROM $table WHERE rowid IN '
        '(${List.filled(keys.length, '?').join(', ')})',
        sqlKeyArgs(keys));
    final byKey = {for (final r in rows) r['k'] as int: r};
    return [for (final k in keys) byKey[k]];
  }

  /// [keys] as SQL arguments: a plain list. [keys] is often a view of an
  /// Int32List, which the platform channel sends as a Java int[], and
  /// sqflite on Android casts its arguments to a List: the app crashed on
  /// All's first page (owner's Homatics, box 1265). The PC's ffi SQLite takes
  /// either, so only a box showed it.
  @visibleForTesting
  static List<Object?> sqlKeyArgs(List<int> keys) => List<Object?>.of(keys);

  /// Each title's year in [setAllCatalogGroups]' groups, for the Year menu:
  /// row ids ascending ([keys]) and their years (0 = none): the year in the
  /// name ([yearOfName], `searchTitleYear`), else the provider's, else the
  /// TMDB release date's, like a group's Expand catalog. Read 5,000 rows at
  /// a time, the names checked off the UI isolate.
  Future<({Int32List keys, Uint16List years})> allCatalogYears(
      {required bool series,
      required int? Function(String name) yearOfName}) async {
    final db = await _database;
    final table = series ? 'series_items' : 'vod_channels';
    final keys = <int>[];
    final years = <int>[];
    var after = -1;
    while (true) {
      final rows = await db.rawQuery(
          'SELECT rowid AS k, name, provider_year, release_date FROM $table '
          'WHERE rowid > ? AND ${_inAll(table)} ORDER BY rowid LIMIT 5000',
          [after]);
      if (rows.isEmpty) break;
      final names = [for (final r in rows) r['name'] as String];
      final nameYears = await compute(_namesToYears, (names, yearOfName));
      for (var i = 0; i < rows.length; i++) {
        final r = rows[i];
        final released = r['release_date'] as int?;
        final year = nameYears[i] ??
            r['provider_year'] as int? ??
            (released == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(released).year);
        keys.add(r['k'] as int);
        years.add(year == null || year < 0 || year > 65535 ? 0 : year);
      }
      after = rows.last['k'] as int;
      if (rows.length < 5000) break;
    }
    return (keys: Int32List.fromList(keys), years: Uint16List.fromList(years));
  }

  /// See [getRecentlyAddedVod]'s doc comment — same idea for series.
  Future<List<XtreamSeries>> getRecentlyAddedSeries(List<String> playlistIds,
          {int limit = 5}) =>
      PerfDiagnostics.timed('recentSeries',
          () => _getRecentlyAddedSeries(playlistIds, limit: limit));

  Future<List<XtreamSeries>> _getRecentlyAddedSeries(List<String> playlistIds,
      {int limit = 5}) async {
    if (playlistIds.isEmpty) return [];
    final rows = await _newestRows('series_items', playlistIds, limit);
    return rows.map(_rowToSeries).toList();
  }

  /// See [getVodCategoryCount]'s doc comment — same idea for series.
  Future<int> getSeriesCategoryCount(
      String playlistId, String categoryName) async {
    final db = await _database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM series_items WHERE category_name = ? AND playlist_id = ?',
        [categoryName, playlistId]);
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Every favorited movie regardless of whether its category has been
  /// opened this session — unlike the old in-memory-scan approach, this
  /// sees the whole catalog since it's a direct query, not a scan of
  /// whatever's currently paged into memory. [playlistIds] restricts to
  /// currently-*enabled* playlists — see [searchVod]'s doc comment.
  Future<List<Channel>> getAllFavoriteVod(List<String> playlistIds) async {
    if (playlistIds.isEmpty) return [];
    final db = await _database;
    final placeholders = List.filled(playlistIds.length, '?').join(', ');
    final rows = await db.query('vod_channels',
        where: 'is_favorite = 1 AND playlist_id IN ($placeholders)',
        whereArgs: playlistIds);
    return rows.map(_rowToChannel).toList();
  }

  /// Every movie of [playlistIds] that has the provider's TMDB id, as
  /// (channel id, TMDB id): Trakt / Simkl marks for the whole catalog
  /// (`TrackerSync.syncCatalog`), loaded categories or not.
  Future<List<(String, String)>> vodTmdbIds(List<String> playlistIds) async {
    if (playlistIds.isEmpty) return const [];
    final db = await _database;
    final placeholders = List.filled(playlistIds.length, '?').join(', ');
    final rows = await db.query('vod_channels',
        columns: ['id', 'tmdb_id'],
        where: "playlist_id IN ($placeholders) AND tmdb_id IS NOT NULL "
            "AND tmdb_id NOT IN ('', '0')",
        whereArgs: playlistIds);
    return [
      for (final r in rows)
        if (r['id'] is String && r['tmdb_id'] != null)
          (r['id'] as String, '${r['tmdb_id']}'),
    ];
  }

  Future<List<XtreamSeries>> getAllFavoriteSeries(
      List<String> playlistIds) async {
    if (playlistIds.isEmpty) return [];
    final db = await _database;
    final placeholders = List.filled(playlistIds.length, '?').join(', ');
    final rows = await db.query('series_items',
        where: 'is_favorite = 1 AND playlist_id IN ($placeholders)',
        whereArgs: playlistIds);
    return rows.map(_rowToSeries).toList();
  }

  /// Caches one item's TMDB-fetched real release date — see
  /// `Channel.releaseDate`'s doc comment. Written once per item (the
  /// lookup never needs to repeat once cached), not folded into
  /// [upsertVodCategory]'s wholesale replace, since enrichment runs as its
  /// own separate, slower, network-bound pass well after the catalog sync
  /// itself has already populated this row.
  Future<void> setVodReleaseDate(String id, DateTime date) async {
    final db = await _database;
    await db.update(
        'vod_channels', {'release_date': date.millisecondsSinceEpoch},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setSeriesReleaseDate(String id, DateTime date) async {
    final db = await _database;
    await db.update(
        'series_items', {'release_date': date.millisecondsSinceEpoch},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setVodPosterUrl(String id, String url) async {
    final db = await _database;
    await db.update('vod_channels', {'poster_url': url},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setSeriesPosterUrl(String id, String url) async {
    final db = await _database;
    await db.update('series_items', {'poster_url': url},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setVodBackdropUrl(String id, String url) async {
    final db = await _database;
    await db.update('vod_channels', {'backdrop_url': url},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setSeriesBackdropUrl(String id, String url) async {
    final db = await _database;
    await db.update('series_items', {'backdrop_url': url},
        where: 'id = ?', whereArgs: [id]);
  }

  /// Provider HD art from `get_vod_info` — see
  /// `Channel.providerPosterUrl`. Null arguments leave that column alone.
  Future<void> setVodProviderImages(String id,
      {String? posterUrl, String? backdropUrl}) async {
    final values = <String, Object?>{
      if (posterUrl != null) 'provider_poster_url': posterUrl,
      if (backdropUrl != null) 'provider_backdrop_url': backdropUrl,
    };
    if (values.isEmpty) return;
    final db = await _database;
    await db.update('vod_channels', values, where: 'id = ?', whereArgs: [id]);
  }

  /// See `XtreamSeries.providerBackdropUrl`.
  Future<void> setSeriesProviderBackdropUrl(String id, String url) async {
    final db = await _database;
    await db.update('series_items', {'provider_backdrop_url': url},
        where: 'id = ?', whereArgs: [id]);
  }

  /// Caches a TMDB id [TmdbEnrichmentService] resolved itself (via a title
  /// search) for an item the provider never tagged with one — see
  /// `Channel.tmdbId`'s doc comment. Same "write once, separate from the
  /// wholesale category replace" reasoning as [setVodReleaseDate].
  /// Forgets the TMDB id, date, poster and backdrop stamped on a title (a
  /// wrong What's New match): the provider's own art and order come back.
  Future<void> clearVodTmdb(String id) => _clearTmdb('vod_channels', id);

  /// [clearVodTmdb] for a show.
  Future<void> clearSeriesTmdb(String id) => _clearTmdb('series_items', id);

  Future<void> _clearTmdb(String table, String id) async {
    final db = await _database;
    await db.update(
        table,
        {
          'tmdb_id': null,
          'release_date': null,
          'poster_url': null,
          'backdrop_url': null,
        },
        where: 'id = ?',
        whereArgs: [id]);
  }

  Future<void> setVodTmdbId(String id, String tmdbId) async {
    final db = await _database;
    await db.update('vod_channels', {'tmdb_id': tmdbId},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setSeriesTmdbId(String id, String tmdbId) async {
    final db = await _database;
    await db.update('series_items', {'tmdb_id': tmdbId},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setVodFavorite(String id, bool value) async {
    final db = await _database;
    await db.update('vod_channels', {'is_favorite': value ? 1 : 0},
        where: 'id = ?', whereArgs: [id]);
  }

  /// Keyed by the composite `XtreamSeries.id` now, not the bare (not
  /// safely-unique-across-providers) `seriesId` int.
  Future<void> setSeriesFavorite(String id, bool value) async {
    final db = await _database;
    await db.update('series_items', {'is_favorite': value ? 1 : 0},
        where: 'id = ?', whereArgs: [id]);
  }

  /// Deletes every row belonging to one playlist — used when that playlist
  /// is removed entirely (`PlaylistManager.removePlaylist`), so its cached
  /// catalog doesn't linger for a disabled/deleted playlist.
  /// A big M3U's rows (~1M episodes) took minutes to delete in one
  /// statement on a Formuler, and every other query (the next playlist's
  /// update) waited behind it. The episodes table is emptied at once when
  /// no other playlist has rows there (SQLite drops its pages instead of
  /// deleting row by row); otherwise rows go in small chunks the queue
  /// can run other work between.
  Future<void> clearForPlaylist(String playlistId) async {
    writeGeneration++;
    final db = await _database;
    final others = await db.rawQuery(
        'SELECT 1 FROM m3u_episodes WHERE playlist_id != ? LIMIT 1',
        [playlistId]);
    if (others.isEmpty) {
      await db.delete('m3u_episodes');
    } else {
      await _deleteInChunks(db, 'm3u_episodes', playlistId);
    }
    await _deleteInChunks(db, 'vod_channels', playlistId);
    await _deleteInChunks(db, 'series_items', playlistId);
    // What its categories were made from: nothing to compare with now.
    for (final table in ['category_sigs', 'prune_pending']) {
      try {
        await db
            .delete(table, where: 'playlist_id = ?', whereArgs: [playlistId]);
      } catch (_) {
        // The table isn't there (an older file, or never made).
      }
    }
    afterBigWrite();
  }

  static Future<void> _deleteInChunks(
      Database db, String table, String playlistId) async {
    while (await db.rawDelete(
            'DELETE FROM $table WHERE rowid IN (SELECT rowid FROM $table '
            'WHERE playlist_id = ? LIMIT 20000)',
            [playlistId]) >
        0) {}
  }

  Future<void> clearAll() async {
    final db = await _database;
    await db.delete('vod_channels');
    await db.delete('series_items');
    await db.delete('m3u_episodes');
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
    _indexedForSearch.clear();
    _indexedForTmdb.clear();
  }
}

List<int?> _namesToYears((List<String>, int? Function(String)) input) =>
    [for (final name in input.$1) input.$2(name)];

Int32List _parseKeys(String joined) {
  final parts = joined.split(',');
  final keys = Int32List(parts.length);
  for (var i = 0; i < parts.length; i++) {
    keys[i] = int.parse(parts[i]);
  }
  return keys;
}
