import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../l10n/l10n.dart';
import '../models/archive_models.dart';
import 'tracker_api.dart';

/// What the spotlight says about a title beside its genre and year: a new
/// season, the network, the day it came out ([HubDigitalReleases.noteOf]).
class HubReleaseNote {
  const HubReleaseNote({this.date, this.season, this.network});

  /// Movies: the day it came out on digital. Shows: the season's first day.
  final String? date;

  /// Shows: the season that premiered (1 = a new series).
  final int? season;

  /// Shows: where it airs ("Netflix", "Prime Video").
  final String? network;
}

/// Media Hub > Movies / TV Shows > **What's New** (and its spotlight
/// slideshow): films that came out on DIGITAL (rent, buy or a streaming
/// service) in the last 30 days, never ones only in theatres, and shows
/// whose new season (or first one) started in the last 30 days; most watched
/// first (owner, 2026-11-29: "a what's new to media hub but we'd need to
/// target the digital releases not what's in theater", "Build it for tv
/// show also").
///
/// Trakt's public calendars (`calendars/all/streaming/…` for films,
/// `calendars/all/shows/premieres/…` for shows) list exactly those with no
/// key from the viewer: they only need the app's own Trakt client id, which
/// ships for Trakt sign-in (owner: "can't this be used instead of having a
/// user adding a TMDB API key?"; Cinemeta's `dvdRelease` is empty for every
/// recent film). Each title is an IMDb-id title like a Trakt list's, so its
/// page comes from Cinemeta and Play asks every stream add-on
/// ([ArchiveService] treats [source] as a list-only source).
///
/// **First digital release only** (owner, 2026-11-30: "spiderman brand new
/// day is many months old ... Im trying to find a more accurate way"): the
/// streaming calendar also lists a film reaching another service or country
/// months later (Spider-Man: Brand New Day on 2026-11-13, out on digital in
/// the US on 2026-10-06; The Housemaid on 2026-11-05, digital since
/// February). Its most watched films (+ the DVD calendar's) are checked
/// against their own release dates (`movies/{id}/releases`): a film counts
/// when its FIRST digital release in the viewer's country (else the US, else
/// anywhere) is in the window; the best known first (owner, same night:
/// newest first put "titles nobody knows" on the slideshow). With the
/// viewer's TMDB key the
/// films come from TMDB instead (`discover/movie`, digital release type in
/// the viewer's region, the same first-digital rule on each title's
/// release dates); Trakt again if TMDB fails. Shows stay on Trakt's
/// premieres (their date is the season's first day already).
class HubDigitalReleases {
  HubDigitalReleases({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// The rows' source: never saved, never in the Media Hub sources list.
  static const url = 'vesper:digital-releases';
  static const movieCatalogId = 'trakt.digital';
  static const showCatalogId = 'trakt.premieres';

  static ArchiveSource get source => ArchiveSource(
        manifestUrl: url,
        name: 'Trakt',
        description: tr('Movies out on digital in the last 30 days'),
        listOnly: true,
        catalogs: [
          ArchiveCatalog(
              type: ArchiveType.movie,
              id: movieCatalogId,
              name: tr("What's New")),
          ArchiveCatalog(
              type: ArchiveType.series,
              id: showCatalogId,
              name: tr("What's New")),
        ],
      );

  static bool isSource(ArchiveSource s) => s.manifestUrl == url;

  /// Whether the rows can be offered: the app's Trakt client id is set.
  static bool get available => TrackerApi.isConfigured(TrackerKind.trakt);

  /// How far back a release counts as new (Trakt allows 33 days).
  static const days = 30;

  /// Titles in a row.
  static const maxTitles = 40;

  /// The spotlight slideshow ([slidesOf]): [slideCount] titles, the newest
  /// of the [slidePool] best known.
  static const slideCount = 10;
  static const slidePool = 20;

  /// Films whose release dates are checked (the most watched candidates).
  /// Measured 2026-11-30: 40 kept 6 (old hits filled the top), 60 after
  /// [theatresBefore] kept 20.
  static const checkTitles = 60;

  /// A film in theatres longer ago than this before the window can't be a
  /// first digital release now: skipped without asking (The Housemaid,
  /// KPop Demon Hunters...). Straight-to-streaming films have no earlier date.
  static const theatresBefore = Duration(days: 180);

  /// Release-date lookups at once.
  static const _parallel = 6;

  final _memo = <ArchiveType, ({String day, List<ArchiveMeta> items})>{};

  static final _notes = <String, HubReleaseNote>{};

  /// The spotlight's extra line for [id] (an IMDb id), once its list loaded
  /// this run.
  static HubReleaseNote? noteOf(String id) => _notes[id];

  /// The slideshow's pick (Media Hub, Home) from [items], the [type] row in
  /// its order (best known first): of its first [slidePool] (never a title
  /// nobody knows) the [slideCount] with the newest day ([HubReleaseNote]),
  /// shuffled once a day: the same all day, another order and, as titles
  /// come out, other titles the next (owner, 2026-12-16: the same slides for
  /// two weeks, the month's biggest on top for all their 30 days). The rows
  /// keep their own order.
  static List<ArchiveMeta> slidesOf(List<ArchiveMeta> items, ArchiveType type,
      {DateTime? now}) {
    String date(ArchiveMeta m) => noteOf(m.id)?.date ?? m.released ?? '';
    final pool = items.take(slidePool).toList();
    final newest = [for (var i = 0; i < pool.length; i++) i]..sort((a, b) {
        final byDate = date(pool[b]).compareTo(date(pool[a]));
        return byDate != 0 ? byDate : a.compareTo(b);
      });
    // By id before the shuffle: votes moving during the day reorder the row,
    // not the slides.
    final picked = [for (final i in newest.take(slideCount)) pool[i]]
      ..sort((a, b) => a.id.compareTo(b.id));
    // FNV-1a: the same seed for the same day in every run.
    var seed = 0x811c9dc5;
    for (final unit in '${dayOf(now)}|${type.wire}'.codeUnits) {
      seed = ((seed ^ unit) * 0x01000193) & 0xffffffff;
    }
    return picked..shuffle(math.Random(seed));
  }

  /// The day [slidesOf] shuffles by: a page kept open past midnight asks
  /// again.
  static String dayOf([DateTime? now]) => _date(now ?? DateTime.now());

  /// The [type] row, asked once a day (the row cache keeps it across
  /// starts). [tmdbKey]: the viewer's TMDB key (films from TMDB);
  /// [country]: the viewer's (the device's by default).
  Future<List<ArchiveMeta>> fetch(ArchiveType type,
      {DateTime? now, String? tmdbKey, String? country}) async {
    final today = now ?? DateTime.now();
    final key = tmdbKey?.trim() ?? '';
    final useTmdb = type == ArchiveType.movie && key.isNotEmpty;
    final day = '${_date(today)}|${useTmdb ? 'tmdb' : 'trakt'}';
    if (_memo[type] case final memo? when memo.day == day) return memo.items;
    final region =
        (country ?? PlatformDispatcher.instance.locale.countryCode ?? 'US')
            .toUpperCase();
    List<ArchiveMeta>? items;
    if (useTmdb) {
      try {
        items = await _tmdbFilms(key, today, region);
        if (items.isEmpty) items = null;
      } catch (e) {
        debugPrint('HubDigital: TMDB unavailable ($e), Trakt instead');
      }
    }
    items ??= type == ArchiveType.movie
        ? await _traktFilms(today, region)
        : await _traktShows(today);
    _memo[type] = (day: day, items: items);
    return items;
  }

  Future<Object?> _trakt(String path) async {
    final response =
        await _client.get(Uri.parse('https://api.trakt.tv/$path'), headers: {
      'Content-Type': 'application/json',
      'trakt-api-version': '2',
      'trakt-api-key': kTraktClientId,
    }).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw StateError('Trakt $path: HTTP ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<List<ArchiveMeta>> _traktShows(DateTime today) async {
    final start = _date(today.subtract(const Duration(days: days)));
    final decoded = await _trakt(
        'calendars/all/shows/premieres/$start/${days + 1}?extended=full');
    final entries = decoded is List ? decoded : const <Object?>[];
    final items = pickShows(entries);
    debugPrint('HubDigital: series calendar=${entries.length} '
        'titles=${items.length}');
    return items;
  }

  /// The streaming + DVD calendars' most watched films, each checked for its
  /// first digital release.
  Future<List<ArchiveMeta>> _traktFilms(DateTime today, String region) async {
    final start = _date(today.subtract(const Duration(days: days)));
    final window = '$start/${days + 1}?extended=full';
    final streaming = await _trakt('calendars/all/streaming/$window');
    Object? dvd;
    try {
      dvd = await _trakt('calendars/all/dvd/$window');
    } catch (_) {
      // The streaming calendar alone still names most of them.
    }
    final entries = <Object?>[
      if (streaming is List) ...streaming,
      if (dvd is List) ...dvd,
    ];
    final candidates = candidatesOf(entries, today);
    var failed = 0;
    final firsts = <String, String?>{};
    await _each(candidates, (c) async {
      try {
        final releases = await _trakt('movies/${c.traktId}/releases');
        firsts[c.meta.id] =
            firstDigital(releases is List ? releases : const [], region);
      } catch (_) {
        failed++;
      }
    });
    if (candidates.isNotEmpty && failed == candidates.length) {
      // No release dates at all (Trakt busy): the calendar as it is.
      debugPrint('HubDigital: movie release dates unavailable, calendar dates');
      return pick(entries, today);
    }
    final items = [
      for (final c in candidates)
        if (firsts[c.meta.id] case final date?)
          (
            date,
            c.votes.toDouble(),
            metaOf(c.movie, ArchiveType.movie, released: date)!
          ),
    ];
    final picked = bestKnownFirst(items, today);
    debugPrint('HubDigital: movie trakt calendar=${entries.length} '
        'checked=${candidates.length} failed=$failed new=${picked.length} '
        '(first digital, $region)');
    return picked;
  }

  /// TMDB with the viewer's key: films with a digital release in [region]
  /// in the window, then each title's own first digital date.
  /// TMDB votes a film needs to be listed.
  static const minTmdbVotes = 20;

  Future<List<ArchiveMeta>> _tmdbFilms(
      String key, DateTime today, String region) async {
    final start = _date(today.subtract(const Duration(days: days)));
    final found = <Map<String, dynamic>>[];
    for (var page = 1; page <= 3 && found.length < checkTitles; page++) {
      final response = await _client
          .get(Uri.https('api.themoviedb.org', '/3/discover/movie', {
            'api_key': key,
            'region': region,
            'with_release_type': '4',
            'release_date.gte': start,
            'release_date.lte': _date(today),
            'sort_by': 'popularity.desc',
            // Leaves out films almost nobody has rated (owner: "titles
            // nobody knows").
            'vote_count.gte': '$minTmdbVotes',
            'include_adult': 'false',
            'language': L10n.code,
            'page': '$page',
          }))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw StateError('TMDB discover: HTTP ${response.statusCode}');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final results = decoded is Map ? decoded['results'] : null;
      for (final r in results is List ? results : const []) {
        if (r is Map && r['id'] is num) found.add(Map.from(r));
      }
      final pages = decoded is Map ? (decoded['total_pages'] as num?) : null;
      if (pages != null && page >= pages) break;
    }
    final items = <(String, double, ArchiveMeta)>[];
    await _each(found.take(checkTitles).toList(), (r) async {
      try {
        final response = await _client
            .get(Uri.https('api.themoviedb.org', '/3/movie/${r['id']}', {
              'api_key': key,
              'language': L10n.code,
              'append_to_response': 'release_dates,external_ids',
            }))
            .timeout(const Duration(seconds: 15));
        if (response.statusCode != 200) return;
        final d = jsonDecode(utf8.decode(response.bodyBytes));
        if (d is! Map) return;
        final dates = d['release_dates'] is Map
            ? (d['release_dates'] as Map)['results']
            : null;
        final first =
            firstTmdbDigital(dates is List ? dates : const [], region);
        if (first == null) return;
        final meta = tmdbMetaOf(Map<String, dynamic>.from(d), first);
        if (meta == null) return;
        // TMDB's popularity: what people look at now (vote counts favour
        // older films).
        items.add((first, ((d['popularity'] as num?) ?? 0).toDouble(), meta));
      } catch (_) {
        // One title missing; the others still make the row.
      }
    });
    final picked = bestKnownFirst(items, today);
    debugPrint('HubDigital: movie tmdb found=${found.length} '
        'new=${picked.length} (first digital, $region)');
    return picked;
  }

  /// [run] for every item, [_parallel] at a time.
  static Future<void> _each<T>(
      List<T> list, Future<void> Function(T item) run) async {
    var next = 0;
    Future<void> worker() async {
      while (next < list.length) {
        await run(list[next++]);
      }
    }

    await Future.wait([
      for (var i = 0; i < _parallel && i < list.length; i++) worker(),
    ]);
  }

  /// The calendars' films worth checking: this year's and last year's, not in
  /// theatres before [theatresBefore] ahead of the window, an IMDb id, once
  /// each, the [checkTitles] most watched.
  @visibleForTesting
  static List<
      ({
        Map<String, dynamic> movie,
        ArchiveMeta meta,
        int votes,
        String traktId
      })> candidatesOf(List<Object?> entries, DateTime today) {
    final seen = <String>{};
    final oldest = _date(
        today.subtract(const Duration(days: days)).subtract(theatresBefore));
    final out = <({
      Map<String, dynamic> movie,
      ArchiveMeta meta,
      int votes,
      String traktId
    })>[];
    for (final e in entries) {
      if (e is! Map || e['movie'] is! Map) continue;
      final movie = Map<String, dynamic>.from(e['movie'] as Map);
      final year = (movie['year'] as num?)?.toInt();
      if (year == null || year < today.year - 1) continue;
      final theatres = '${movie['released'] ?? ''}';
      if (theatres.length >= 10 &&
          theatres.substring(0, 10).compareTo(oldest) < 0) {
        continue;
      }
      final ids = movie['ids'];
      final trakt = ids is Map ? ids['trakt'] ?? ids['slug'] : null;
      final meta = metaOf(movie, ArchiveType.movie);
      if (trakt == null || meta == null || !seen.add(meta.id)) continue;
      out.add((
        movie: movie,
        meta: meta,
        votes: (movie['votes'] as num?)?.toInt() ?? 0,
        traktId: '$trakt',
      ));
    }
    out.sort((a, b) => b.votes.compareTo(a.votes));
    return out.take(checkTitles).toList();
  }

  /// A film's first digital release (Trakt `movies/{id}/releases`): in
  /// [country], else the US, else the earliest anywhere; null = none.
  @visibleForTesting
  static String? firstDigital(List<Object?> releases, String country) {
    String? earliest(bool Function(String c) where) {
      String? best;
      for (final r in releases) {
        if (r is! Map || r['release_type'] != 'digital') continue;
        final c = '${r['country'] ?? ''}'.toLowerCase();
        final date = '${r['release_date'] ?? ''}';
        if (date.length < 10 || !where(c)) continue;
        final day = date.substring(0, 10);
        if (best == null || day.compareTo(best) < 0) best = day;
      }
      return best;
    }

    final mine = country.toLowerCase();
    return earliest((c) => c == mine) ??
        earliest((c) => c == 'us') ??
        earliest((_) => true);
  }

  /// The same from TMDB's `release_dates` (type 4 = digital).
  @visibleForTesting
  static String? firstTmdbDigital(List<Object?> results, String country) {
    String? earliest(bool Function(String c) where) {
      String? best;
      for (final r in results) {
        if (r is! Map || !where('${r['iso_3166_1'] ?? ''}'.toUpperCase())) {
          continue;
        }
        final dates = r['release_dates'];
        for (final d in dates is List ? dates : const []) {
          if (d is! Map || d['type'] != 4) continue;
          final date = '${d['release_date'] ?? ''}';
          if (date.length < 10) continue;
          final day = date.substring(0, 10);
          if (best == null || day.compareTo(best) < 0) best = day;
        }
      }
      return best;
    }

    final mine = country.toUpperCase();
    return earliest((c) => c == mine) ??
        earliest((c) => c == 'US') ??
        earliest((_) => true);
  }

  /// Films whose first digital day is in the window, the best known first
  /// (Trakt watchers / TMDB popularity; the newer first on a tie),
  /// [maxTitles] at most; their note and NEW tag count from that day.
  @visibleForTesting
  static List<ArchiveMeta> bestKnownFirst(
      List<(String, double, ArchiveMeta)> items, DateTime today) {
    final start = _date(today.subtract(const Duration(days: days)));
    final end = _date(today);
    final kept = [
      for (final it in items)
        if (it.$1.compareTo(start) >= 0 && it.$1.compareTo(end) <= 0) it,
    ]..sort((a, b) {
        final byScore = b.$2.compareTo(a.$2);
        return byScore != 0 ? byScore : b.$1.compareTo(a.$1);
      });
    return [
      for (final (date, _, meta) in kept.take(maxTitles))
        () {
          _notes[meta.id] = HubReleaseNote(date: date);
          return meta;
        }(),
    ];
  }

  /// A TMDB film (`movie/{id}` with external ids) as a Media Hub title;
  /// null without an IMDb id.
  @visibleForTesting
  static ArchiveMeta? tmdbMetaOf(Map<String, dynamic> d, String digital) {
    final ids = d['external_ids'];
    final imdb = (ids is Map ? ids['imdb_id'] : d['imdb_id'])?.toString();
    final name = (d['title'] ?? d['original_title'])?.toString().trim();
    if (imdb == null || !RegExp(r'^tt\d+$').hasMatch(imdb)) return null;
    if (name == null || name.isEmpty) return null;
    final genres = d['genres'];
    final runtime = d['runtime'];
    final release = '${d['release_date'] ?? ''}';
    return ArchiveMeta(
      id: imdb,
      imdbId: imdb,
      type: ArchiveType.movie,
      name: name,
      posterUrl: 'https://images.metahub.space/poster/medium/$imdb/img',
      backgroundUrl: 'https://images.metahub.space/background/medium/$imdb/img',
      logoUrl: 'https://images.metahub.space/logo/medium/$imdb/img',
      year: release.length >= 4 ? release.substring(0, 4) : null,
      description: d['overview'] is String && '${d['overview']}'.isNotEmpty
          ? d['overview'] as String
          : null,
      genres: [
        for (final g in genres is List ? genres : const [])
          if (g is Map && g['name'] is String) g['name'] as String,
      ],
      runtime: runtime is num && runtime > 0 ? '$runtime min' : null,
      released: digital,
      popularity: (d['popularity'] as num?)?.toDouble(),
    );
  }

  /// The calendar's films as the row: this year's and last year's only (a
  /// streaming service adding an old film is not a new release), IMDb id
  /// needed (the stream add-ons look titles up by it), most watched first.
  @visibleForTesting
  static List<ArchiveMeta> pick(List<Object?> entries, DateTime today) {
    final seen = <String>{};
    final films = <(int, ArchiveMeta)>[];
    for (final e in entries) {
      if (e is! Map || e['movie'] is! Map) continue;
      final movie = Map<String, dynamic>.from(e['movie'] as Map);
      final year = (movie['year'] as num?)?.toInt();
      if (year == null || year < today.year - 1) continue;
      final digital = '${e['released'] ?? ''}';
      final meta = metaOf(movie, ArchiveType.movie, released: digital);
      if (meta == null || !seen.add(meta.id)) continue;
      _notes[meta.id] = HubReleaseNote(date: meta.released);
      films.add(((movie['votes'] as num?)?.toInt() ?? 0, meta));
    }
    films.sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final (_, m) in films.take(maxTitles)) m];
  }

  /// The season premieres as the row: one card per show (its first premiere
  /// in the window), most watched first. New series and new seasons alike.
  @visibleForTesting
  static List<ArchiveMeta> pickShows(List<Object?> entries) {
    final seen = <String>{};
    final shows = <(int, ArchiveMeta)>[];
    for (final e in entries) {
      if (e is! Map || e['show'] is! Map) continue;
      final show = Map<String, dynamic>.from(e['show'] as Map);
      final aired = '${e['first_aired'] ?? ''}';
      final meta = metaOf(show, ArchiveType.series, released: aired);
      if (meta == null || !seen.add(meta.id)) continue;
      final episode = e['episode'];
      _notes[meta.id] = HubReleaseNote(
        date: meta.released,
        season: episode is Map ? (episode['season'] as num?)?.toInt() : null,
        network: show['network'] is String && '${show['network']}'.isNotEmpty
            ? show['network'] as String
            : null,
      );
      shows.add(((show['votes'] as num?)?.toInt() ?? 0, meta));
    }
    shows.sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final (_, m) in shows.take(maxTitles)) m];
  }

  /// One calendar film or show (`extended=full`) as a Media Hub title; null
  /// without an IMDb id. [released] is the day it came out on digital / the
  /// season began: the NEW tag counts from it.
  @visibleForTesting
  static ArchiveMeta? metaOf(Map<String, dynamic> item, ArchiveType type,
      {String? released}) {
    final ids = item['ids'];
    final imdb = ids is Map ? ids['imdb']?.toString() : null;
    final name = item['title']?.toString().trim();
    if (imdb == null || !RegExp(r'^tt\d+$').hasMatch(imdb)) return null;
    if (name == null || name.isEmpty) return null;
    final genres = item['genres'];
    final runtime = item['runtime'];
    return ArchiveMeta(
      id: imdb,
      imdbId: imdb,
      type: type,
      name: name,
      // Keyless pictures by IMDb id, as the Trakt rows use.
      posterUrl: 'https://images.metahub.space/poster/medium/$imdb/img',
      backgroundUrl: 'https://images.metahub.space/background/medium/$imdb/img',
      logoUrl: 'https://images.metahub.space/logo/medium/$imdb/img',
      year: item['year']?.toString(),
      description: item['overview'] is String ? item['overview'] : null,
      genres: [
        for (final g in genres is List ? genres : const [])
          if (g is String && g.isNotEmpty) genreName(g),
      ],
      runtime: runtime is num && runtime > 0 ? '$runtime min' : null,
      released: released != null && released.length >= 10
          ? released.substring(0, 10)
          : null,
      popularity: (item['votes'] as num?)?.toDouble(),
    );
  }

  /// Trakt's genre slug as a name: "science-fiction" -> "Science Fiction".
  static String genreName(String slug) => slug
      .split('-')
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
