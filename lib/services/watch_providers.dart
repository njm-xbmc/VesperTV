// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../utils/app_store.dart';
import '../utils/title_search.dart';
import 'app_database_open.dart';
import 'tmdb_enrichment_service.dart';

/// A catalog title to find on TMDB by name ([WatchProviders.searchMany]):
/// [key] = its cache key (the cleaned title's key and the year).
typedef WatchTitle = ({String key, String title, int? year});

/// What [WatchProviders.searchMany] found: [ids] by [WatchTitle.key] for the
/// titles matched, [notFound] = TMDB has no title that is surely this one,
/// [failed] = TMDB didn't answer (ask again later), [fromCache] / [asked] =
/// how many came from the device's cache / from TMDB.
typedef WatchSearch = ({
  Map<String, int> ids,
  Set<String> notFound,
  Set<String> failed,
  int fromCache,
  int asked,
});

/// Where a title streams in one country: TMDB provider ids by offer type.
/// TMDB's watch provider data comes from JustWatch (credited in Settings).
class WatchOffers {
  const WatchOffers(
      {this.flatrate = const [],
      this.free = const [],
      this.rent = const [],
      this.buy = const []});

  /// Subscription services ("flatrate").
  final List<int> flatrate;

  /// Free and with-ads services.
  final List<int> free;
  final List<int> rent;
  final List<int> buy;

  static const none = WatchOffers();

  bool get isEmpty =>
      flatrate.isEmpty && free.isEmpty && rent.isEmpty && buy.isEmpty;
}

/// The device's cache of [WatchOffers] (never synced or transferred).
abstract class WatchProviderStore {
  /// Fresh answers ([atMs] >= [notBeforeMs]) for [ids].
  Future<Map<int, WatchOffers>> read(String kind, String country, List<int> ids,
      {required int notBeforeMs});
  Future<void> write(
      String kind, String country, Map<int, WatchOffers> offers, int atMs);
  Future<Map<int, String>> names();
  Future<void> writeNames(Map<int, String> names);

  /// Titles found by name ([WatchProviders.searchMany]): [keys] -> the TMDB
  /// id, 0 = searched, no sure match. Fresh ones only.
  Future<Map<String, int>> readFound(String kind, List<String> keys,
      {required int notBeforeMs});
  Future<void> writeFound(String kind, Map<String, int> found, int atMs);

  /// Drops answers older than [notBeforeMs], then the oldest past [maxRows].
  Future<void> prune({required int notBeforeMs, required int maxRows});
}

/// In memory (tests, or when the database can't open).
class MemoryWatchProviderStore implements WatchProviderStore {
  final Map<String, (WatchOffers, int)> rows = {};
  final Map<int, String> _names = {};
  int reads = 0;

  static String _key(String kind, String country, int id) =>
      '$kind|$country|$id';

  @override
  Future<Map<int, WatchOffers>> read(String kind, String country, List<int> ids,
      {required int notBeforeMs}) async {
    reads++;
    return {
      for (final id in ids)
        if (rows[_key(kind, country, id)] case final r?
            when r.$2 >= notBeforeMs)
          id: r.$1
    };
  }

  @override
  Future<void> write(String kind, String country, Map<int, WatchOffers> offers,
      int atMs) async {
    offers.forEach((id, o) => rows[_key(kind, country, id)] = (o, atMs));
  }

  @override
  Future<Map<int, String>> names() async => Map.of(_names);

  @override
  Future<void> writeNames(Map<int, String> names) async => _names.addAll(names);

  /// Titles found by name: kind|key -> (TMDB id or 0, when).
  final Map<String, (int, int)> found = {};
  int foundReads = 0;

  @override
  Future<Map<String, int>> readFound(String kind, List<String> keys,
      {required int notBeforeMs}) async {
    foundReads++;
    return {
      for (final k in keys)
        if (found['$kind|$k'] case final r? when r.$2 >= notBeforeMs) k: r.$1
    };
  }

  @override
  Future<void> writeFound(String kind, Map<String, int> ids, int atMs) async =>
      ids.forEach((k, id) => found['$kind|$k'] = (id, atMs));

  @override
  Future<void> prune({required int notBeforeMs, required int maxRows}) async {
    found.removeWhere((_, r) => r.$2 < notBeforeMs);
    rows.removeWhere((_, r) => r.$2 < notBeforeMs);
    if (rows.length <= maxRows) return;
    final oldest = rows.entries.toList()
      ..sort((a, b) => a.value.$2.compareTo(b.value.$2));
    for (final e in oldest.take(rows.length - maxRows)) {
      rows.remove(e.key);
    }
  }
}

/// [WatchProviderStore] in its own small database file
/// (`vesper_watch_providers.db`): provider ids as text, names apart. About
/// 30 bytes a title; at most [WatchProviders.maxCached] titles.
class SqliteWatchProviderStore implements WatchProviderStore {
  SqliteWatchProviderStore({String? path}) : _path = path;
  final String? _path;
  Future<Database>? _db;

  Future<Database> get _open => _db ??= () async {
        final path = _path ??
            p.join((await getApplicationDocumentsDirectory()).path,
                'vesper_watch_providers.db');
        return openAppDatabase(path, version: 2, onConfigure: (db) async {
          try {
            await db.rawQuery('PRAGMA journal_mode=WAL');
          } catch (_) {}
        }, onUpgrade: (db, from, _) async {
          if (from < 2) await db.execute(_foundTable);
        }, onCreate: (db, _) async {
          await db.execute(_foundTable);
          await db.execute('CREATE TABLE offers (k INTEGER NOT NULL, '
              'c TEXT NOT NULL, id INTEGER NOT NULL, f TEXT, fr TEXT, '
              'r TEXT, b TEXT, at INTEGER NOT NULL, PRIMARY KEY (k, c, id)) '
              'WITHOUT ROWID');
          await db.execute('CREATE INDEX offers_at ON offers(at)');
          await db.execute(
              'CREATE TABLE names (id INTEGER PRIMARY KEY, name TEXT NOT NULL)');
        });
      }();

  /// Titles found by name (version 2): kind, title key, TMDB id (0 = no
  /// sure match), when.
  static const _foundTable = 'CREATE TABLE found (k INTEGER NOT NULL, '
      't TEXT NOT NULL, id INTEGER NOT NULL, at INTEGER NOT NULL, '
      'PRIMARY KEY (k, t)) WITHOUT ROWID';

  @override
  Future<Map<String, int>> readFound(String kind, List<String> keys,
      {required int notBeforeMs}) async {
    if (keys.isEmpty) return const {};
    final db = await _open;
    final out = <String, int>{};
    for (var at = 0; at < keys.length; at += 400) {
      final chunk = keys.sublist(at, math.min(at + 400, keys.length));
      final rows = await db.rawQuery(
          'SELECT t, id FROM found WHERE k = ? AND at >= ? '
          'AND t IN (${List.filled(chunk.length, '?').join(',')})',
          [_k(kind), notBeforeMs, ...chunk]);
      for (final r in rows) {
        out[r['t'] as String] = r['id'] as int;
      }
    }
    return out;
  }

  @override
  Future<void> writeFound(String kind, Map<String, int> found, int atMs) async {
    if (found.isEmpty) return;
    final db = await _open;
    final batch = db.batch();
    found.forEach((t, id) => batch.rawInsert(
        'INSERT OR REPLACE INTO found (k, t, id, at) VALUES (?, ?, ?, ?)',
        [_k(kind), t, id, atMs]));
    await batch.commit(noResult: true);
  }

  static int _k(String kind) => kind == 'series' ? 1 : 0;
  static String _ids(List<int> ids) => ids.join(',');
  static List<int> _list(Object? text) => text is String && text.isNotEmpty
      ? [
          for (final s in text.split(','))
            if (int.tryParse(s) case final n?) n
        ]
      : const [];

  @override
  Future<Map<int, WatchOffers>> read(String kind, String country, List<int> ids,
      {required int notBeforeMs}) async {
    if (ids.isEmpty) return const {};
    final db = await _open;
    final out = <int, WatchOffers>{};
    for (var at = 0; at < ids.length; at += 400) {
      final chunk = ids.sublist(at, math.min(at + 400, ids.length));
      final rows = await db.rawQuery(
          'SELECT id, f, fr, r, b FROM offers WHERE k = ? AND c = ? AND at >= ? '
          'AND id IN (${List.filled(chunk.length, '?').join(',')})',
          [_k(kind), country, notBeforeMs, ...chunk]);
      for (final r in rows) {
        out[r['id'] as int] = WatchOffers(
            flatrate: _list(r['f']),
            free: _list(r['fr']),
            rent: _list(r['r']),
            buy: _list(r['b']));
      }
    }
    return out;
  }

  @override
  Future<void> write(String kind, String country, Map<int, WatchOffers> offers,
      int atMs) async {
    if (offers.isEmpty) return;
    final db = await _open;
    final batch = db.batch();
    offers.forEach((id, o) => batch.rawInsert(
            'INSERT OR REPLACE INTO offers (k, c, id, f, fr, r, b, at) '
            'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
            [
              _k(kind),
              country,
              id,
              _ids(o.flatrate),
              _ids(o.free),
              _ids(o.rent),
              _ids(o.buy),
              atMs
            ]));
    await batch.commit(noResult: true);
  }

  @override
  Future<Map<int, String>> names() async {
    final db = await _open;
    return {
      for (final r in await db.rawQuery('SELECT id, name FROM names'))
        r['id'] as int: r['name'] as String
    };
  }

  @override
  Future<void> writeNames(Map<int, String> names) async {
    if (names.isEmpty) return;
    final db = await _open;
    final batch = db.batch();
    names.forEach((id, name) => batch.rawInsert(
        'INSERT OR REPLACE INTO names (id, name) VALUES (?, ?)', [id, name]));
    await batch.commit(noResult: true);
  }

  @override
  Future<void> prune({required int notBeforeMs, required int maxRows}) async {
    final db = await _open;
    await db.rawDelete('DELETE FROM found WHERE at < ?', [notBeforeMs]);
    await db.rawDelete('DELETE FROM offers WHERE at < ?', [notBeforeMs]);
    final count = Sqflite.firstIntValue(
            await db.rawQuery('SELECT count(*) FROM offers')) ??
        0;
    if (count <= maxRows) return;
    // The answer time past which [maxRows] are left (no rowid here, and
    // Android 7's SQLite has no row values).
    final cut = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT at FROM offers ORDER BY at LIMIT 1 OFFSET ?',
        [count - maxRows]));
    if (cut != null) {
      await db.rawDelete('DELETE FROM offers WHERE at < ?', [cut]);
    }
  }
}

/// What [WatchProviders.lookupMany] found: [offers] by TMDB id (an empty
/// [WatchOffers] = TMDB lists nothing, or has no such title), [failed] =
/// TMDB didn't answer (network, key, rate limit: ask again later),
/// [fromCache] = how many came from the device's cache.
typedef WatchLookup = ({
  Map<int, WatchOffers> offers,
  Set<int> failed,
  int fromCache,
});

/// TMDB's watch providers (`/movie/{id}/watch/providers`,
/// `/tv/{id}/watch/providers`) with the viewer's own TMDB key (owner,
/// 2026-12-18: an AI sorts Movies / TV Shows into service groups). TMDB's
/// data comes from JustWatch. Answers are kept on the device for
/// [keepFor] ([WatchProviderStore]), only the asked country.
///
/// [concurrency] requests at once, started at most [perSecond] a second
/// (TMDB allows about 40); a 429 pauses every request for its Retry-After.
class WatchProviders {
  WatchProviders({
    required this.apiKey,
    WatchProviderStore? store,
    http.Client? client,
    DateTime Function()? now,
    Future<void> Function(Duration)? sleep,
  })  : store = store ?? SqliteWatchProviderStore(),
        _client = client ?? http.Client(),
        _now = now ?? DateTime.now,
        _sleep = sleep ?? ((d) => Future<void>.delayed(d));

  /// The app's (main.dart); null in tests that don't set one.
  static WatchProviders? instance;

  final String? Function() apiKey;
  final WatchProviderStore store;
  final http.Client _client;
  final DateTime Function() _now;
  final Future<void> Function(Duration) _sleep;

  static const keepFor = Duration(days: 30);
  static const maxCached = 300000;
  static const concurrency = 8;
  static const perSecond = 40;
  static const _base = 'https://api.themoviedb.org/3';

  /// 429 answers seen (the job's status shows them).
  int rateLimited = 0;

  bool get hasKey => (apiKey() ?? '').trim().isNotEmpty;

  /// The viewer's country: the device locale's, else US.
  static String country() =>
      (PlatformDispatcher.instance.locale.countryCode ?? '').length == 2
          ? PlatformDispatcher.instance.locale.countryCode!.toUpperCase()
          : 'US';

  Map<int, String>? _names;
  final Map<int, String> _newNames = {};

  /// TMDB's name of provider [id] ("Netflix"), once a lookup has seen it.
  String nameOf(int id) => _names?[id] ?? _newNames[id] ?? 'Provider $id';

  Future<void> _loadNames() async {
    if (_names != null) return;
    try {
      _names = await store.names();
    } catch (_) {
      _names = {};
    }
  }

  DateTime? _pausedUntil;
  DateTime _nextSlot = DateTime.fromMillisecondsSinceEpoch(0);
  static const _gap = Duration(microseconds: 1000000 ~/ perSecond);

  /// Waits for this request's start time: at most [perSecond] a second, and
  /// none while a 429 pause lasts.
  Future<void> _slot() async {
    while (true) {
      final now = _now();
      final paused = _pausedUntil;
      if (paused != null && paused.isAfter(now)) {
        await _sleep(paused.difference(now));
        continue;
      }
      final at = _nextSlot.isAfter(now) ? _nextSlot : now;
      _nextSlot = at.add(_gap);
      final wait = at.difference(now);
      if (wait > Duration.zero) await _sleep(wait);
      return;
    }
  }

  Future<WatchOffers> _fetch(
      String kind, int id, String country, String key) async {
    final uri = Uri.parse(
            '$_base/${kind == 'series' ? 'tv' : 'movie'}/$id/watch/providers')
        .replace(queryParameters: {'api_key': key});
    for (var attempt = 0;; attempt++) {
      await _slot();
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 15));
      switch (response.statusCode) {
        case 200:
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          if (data is! Map) throw const FormatException('not an object');
          return _offersOf(data['results'], country);
        case 404:
          return WatchOffers.none;
        case 429 when attempt < 4:
          rateLimited++;
          final seconds =
              int.tryParse(response.headers['retry-after'] ?? '') ?? 2;
          final until = _now().add(Duration(seconds: seconds.clamp(1, 60)));
          final paused = _pausedUntil;
          if (paused == null || until.isAfter(paused)) _pausedUntil = until;
        default:
          throw Exception('TMDB HTTP ${response.statusCode}');
      }
    }
  }

  WatchOffers _offersOf(Object? results, String country) {
    if (results is! Map) return WatchOffers.none;
    final here = results[country];
    if (here is! Map) return WatchOffers.none;
    List<int> ids(List<String> keys) {
      final out = <int>[];
      for (final key in keys) {
        final list = here[key];
        if (list is! List) continue;
        for (final e in list) {
          if (e is! Map) continue;
          final id = e['provider_id'];
          final name = e['provider_name'];
          if (id is! int) continue;
          if (name is String && name.isNotEmpty && _names?[id] != name) {
            _newNames[id] = name;
          }
          if (!out.contains(id)) out.add(id);
        }
      }
      return out;
    }

    return WatchOffers(
      flatrate: ids(const ['flatrate']),
      free: ids(const ['free', 'ads']),
      rent: ids(const ['rent']),
      buy: ids(const ['buy']),
    );
  }

  /// [ids]' offers in [country]: the cache first, then TMDB, [concurrency]
  /// at a time. [stop] true: no further request starts. Without a TMDB key
  /// only the cache answers (the rest is [WatchLookup.failed]).
  Future<WatchLookup> lookupMany(String kind, Iterable<int> ids, String country,
      {bool Function()? stop}) async {
    await _loadNames();
    final wanted = ids.toSet().toList();
    final nowMs = _now().millisecondsSinceEpoch;
    Map<int, WatchOffers> cached;
    try {
      cached = await store.read(kind, country, wanted,
          notBeforeMs: nowMs - keepFor.inMilliseconds);
    } catch (e) {
      debugPrint('WatchProviders: cache unreadable ($e)');
      cached = {};
    }
    final offers = <int, WatchOffers>{...cached};
    final failed = <int>{};
    final pending = [
      for (final id in wanted)
        if (!cached.containsKey(id)) id
    ];
    final key = (apiKey() ?? '').trim();
    if (pending.isNotEmpty && key.isEmpty) {
      failed.addAll(pending);
      pending.clear();
    }
    final fresh = <int, WatchOffers>{};
    var next = 0;
    Future<void> worker() async {
      while (next < pending.length && !(stop?.call() ?? false)) {
        final id = pending[next++];
        try {
          final o = await _fetch(kind, id, country, key);
          fresh[id] = o;
          offers[id] = o;
        } catch (_) {
          failed.add(id);
        }
      }
    }

    await Future.wait([
      for (var i = 0; i < math.min(concurrency, pending.length); i++) worker()
    ]);
    // A stop left some unasked: they are neither answered nor failed.
    for (final id in pending.skip(next)) {
      failed.add(id);
    }
    if (fresh.isNotEmpty) {
      try {
        await store.write(kind, country, fresh, _now().millisecondsSinceEpoch);
      } catch (e) {
        debugPrint('WatchProviders: cache not saved ($e)');
      }
    }
    if (_newNames.isNotEmpty) {
      final names = Map.of(_newNames);
      _newNames.clear();
      _names = {...?_names, ...names};
      try {
        await store.writeNames(names);
      } catch (_) {}
    }
    return (offers: offers, failed: failed, fromCache: cached.length);
  }

  // --- Titles without a provider TMDB id: found by name ------------------------

  /// [name] as TMDB is searched for it: the provider's decorations off
  /// (`TmdbEnrichmentService.searchTitleOf`), the year from the name, else
  /// [year] (the provider's own).
  static WatchTitle titleOf(String name, int? year) {
    final clean = TmdbEnrichmentService.searchTitleOf(name);
    final y = clean.year ?? TmdbEnrichmentService.yearInName(name) ?? year;
    final title = clean.title.isEmpty ? name.trim() : clean.title;
    return (
      key: '${TmdbEnrichmentService.titleKey(title)}|${y ?? ''}',
      title: title,
      year: y,
    );
  }

  /// The TMDB id among [results] (a search's first answers) that is surely
  /// [t]: the same title or original title, the year within one when both
  /// are known (`TmdbEnrichmentService.sameTitle`). Two or more that pass
  /// and no year (or no single exact year) to tell them apart = none.
  static int? pickMatch(List<Object?> results, String kind, WatchTitle t) {
    final series = kind == 'series';
    final passing = <int, int?>{};
    for (final r in results.take(searchDepth)) {
      if (r is! Map) continue;
      final id = r['id'];
      if (id is! int || id <= 0) continue;
      final title = '${(series ? r['name'] : r['title']) ?? ''}';
      if (title.isEmpty) continue;
      final original = (series ? r['original_name'] : r['original_title'])
          ?.toString();
      final year = DateTime.tryParse(
              '${(series ? r['first_air_date'] : r['release_date']) ?? ''}')
          ?.year;
      if (TmdbEnrichmentService.sameTitle(
          tmdbId: '$id',
          tmdbTitle: title,
          originalTitle: original,
          tmdbYear: year,
          name: t.title,
          otherDate: t.year == null ? null : DateTime(t.year!))) {
        passing[id] = year;
      }
    }
    if (passing.length == 1) return passing.keys.single;
    if (passing.isEmpty || t.year == null) return null;
    final exact = [
      for (final e in passing.entries)
        if (e.value == t.year) e.key
    ];
    return exact.length == 1 ? exact.single : null;
  }

  /// How many of a search's answers [pickMatch] looks at.
  static const searchDepth = 5;

  Future<List<Object?>> _search(String kind, WatchTitle t, String key) async {
    final uri = Uri.parse(
            '$_base/search/${kind == 'series' ? 'tv' : 'movie'}')
        .replace(queryParameters: {
      'api_key': key,
      'query': t.title,
      'include_adult': 'false',
    });
    for (var attempt = 0;; attempt++) {
      await _slot();
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 15));
      switch (response.statusCode) {
        case 200:
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          if (data is! Map) throw const FormatException('not an object');
          final results = data['results'];
          return results is List ? results : const [];
        case 404:
          return const [];
        case 429 when attempt < 4:
          rateLimited++;
          final seconds =
              int.tryParse(response.headers['retry-after'] ?? '') ?? 2;
          final until = _now().add(Duration(seconds: seconds.clamp(1, 60)));
          final paused = _pausedUntil;
          if (paused == null || until.isAfter(paused)) _pausedUntil = until;
        default:
          throw Exception('TMDB HTTP ${response.statusCode}');
      }
    }
  }

  /// Finds [titles] (no TMDB id from the provider) on TMDB by name: the
  /// device's cache first (30 days, "no match" too), then TMDB's search,
  /// [concurrency] at a time and paced like [lookupMany]. The ids found are
  /// for the watch providers only: never written into the catalog (its
  /// tmdb_id is the provider's own: Trakt, Simkl and Skip intro trust it).
  Future<WatchSearch> searchMany(String kind, Iterable<WatchTitle> titles,
      {bool Function()? stop}) async {
    final byKey = {for (final t in titles) t.key: t};
    final nowMs = _now().millisecondsSinceEpoch;
    Map<String, int> cached;
    try {
      cached = await store.readFound(kind, byKey.keys.toList(),
          notBeforeMs: nowMs - keepFor.inMilliseconds);
    } catch (e) {
      debugPrint('WatchProviders: search cache unreadable ($e)');
      cached = {};
    }
    final ids = <String, int>{};
    final notFound = <String>{};
    final failed = <String>{};
    cached.forEach((k, id) => id > 0 ? ids[k] = id : notFound.add(k));
    final pending = [
      for (final k in byKey.keys)
        if (!cached.containsKey(k)) k
    ];
    final key = (apiKey() ?? '').trim();
    if (pending.isNotEmpty && key.isEmpty) {
      failed.addAll(pending);
      pending.clear();
    }
    final fresh = <String, int>{};
    var next = 0;
    Future<void> worker() async {
      while (next < pending.length && !(stop?.call() ?? false)) {
        final k = pending[next++];
        try {
          final id = pickMatch(await _search(kind, byKey[k]!, key), kind,
              byKey[k]!);
          fresh[k] = id ?? 0;
          if (id == null) {
            notFound.add(k);
          } else {
            ids[k] = id;
          }
        } catch (_) {
          failed.add(k);
        }
      }
    }

    await Future.wait([
      for (var i = 0; i < math.min(concurrency, pending.length); i++) worker()
    ]);
    for (final k in pending.skip(next)) {
      failed.add(k);
    }
    if (fresh.isNotEmpty) {
      try {
        await store.writeFound(kind, fresh, _now().millisecondsSinceEpoch);
      } catch (e) {
        debugPrint('WatchProviders: search cache not saved ($e)');
      }
    }
    return (
      ids: ids,
      notFound: notFound,
      failed: failed,
      fromCache: cached.length,
      asked: fresh.length,
    );
  }

  /// Drops stale answers and keeps the cache under [maxCached] titles.
  Future<void> prune() async {
    try {
      await store.prune(
          notBeforeMs: _now().millisecondsSinceEpoch - keepFor.inMilliseconds,
          maxRows: maxCached);
    } catch (e) {
      debugPrint('WatchProviders: prune failed ($e)');
    }
  }
}

/// One brand per streaming service (owner, 2026-12-18): TMDB lists plan
/// variants ("Netflix Standard with Ads") and channels resold through Amazon,
/// Apple TV or Roku ("Paramount+ Amazon Channel") as providers of their own;
/// a viewer thinks of one Netflix, one Paramount+.
class StreamingBrands {
  StreamingBrands._();

  /// Folded name -> brand.
  static const Map<String, String> _brands = {
    'netflix': 'Netflix',
    'netflix kids': 'Netflix',
    'amazon prime video': 'Prime Video',
    'amazon prime': 'Prime Video',
    'prime video': 'Prime Video',
    'disney plus': 'Disney+',
    'hbo max': 'Max',
    'max': 'Max',
    'paramount plus': 'Paramount+',
    'paramount plus with showtime': 'Paramount+',
    'paramount plus premium': 'Paramount+',
    'paramount plus essential': 'Paramount+',
    'apple tv plus': 'Apple TV+',
    'apple tv': 'Apple TV+',
    'peacock': 'Peacock',
    'peacock premium': 'Peacock',
    'peacock premium plus': 'Peacock',
    'hulu': 'Hulu',
    'starz': 'Starz',
    'mgm plus': 'MGM+',
    'amc plus': 'AMC+',
    'britbox': 'BritBox',
    'crunchyroll': 'Crunchyroll',
    'crave': 'Crave',
    'showtime': 'Showtime',
    'discovery plus': 'discovery+',
    'espn plus': 'ESPN+',
    'tubi tv': 'Tubi',
    'tubi': 'Tubi',
    'pluto tv': 'Pluto TV',
    'fubotv': 'fuboTV',
    'fubo tv': 'fuboTV',
    'canal plus': 'Canal+',
    'now tv': 'NOW',
    // App Store builds never name YouTube (check_binary.py); TMDB's own
    // name comes through as it is there.
    if (!kAppStoreBinary) 'youtube premium': 'YouTube Premium',
    'sling tv': 'Sling TV',
  };

  static final _reseller = RegExp(
      r'\s+(amazon|apple tv|apple tv plus|roku premium|roku)\s+channels?$',
      caseSensitive: false);
  static final _withAds = RegExp(r'\s+(standard|basic|premium)?\s*with\s+ads$',
      caseSensitive: false);

  /// "+" reads as "plus", then [TitleSearch.fold].
  static String fold(String name) =>
      TitleSearch.fold(name.replaceAll('+', ' plus '));

  /// The one brand of TMDB's provider name [name]: a plan with ads and a
  /// channel resold through Amazon / Apple TV / Roku are the service itself;
  /// an unknown name comes back trimmed of those words.
  static String brand(String name) {
    var cleaned = name.trim();
    for (var i = 0; i < 3; i++) {
      final next =
          cleaned.replaceFirst(_reseller, '').replaceFirst(_withAds, '').trim();
      if (next == cleaned || next.isEmpty) break;
      cleaned = next;
    }
    return _brands[fold(cleaned)] ?? cleaned;
  }
}
