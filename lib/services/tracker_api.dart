import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../b2b/b2b_panel.dart';
import '../models/archive_models.dart';

/// App ids from the owner's Trakt / Simkl developer pages (public — they
/// ship in every app; forks must register their own). Empty = that tracker
/// isn't set up in this build and its Connect button says so. Neither needs
/// a secret: the Trakt app (developer.trakt.tv, Production) is a public
/// client — device sign-in and refresh take the client id alone (checked
/// against the live API, 2026-10-19) — and the Simkl app is AUTH V2 of type
/// "TV, devices & command line" (device flow at /oauth2/, no secret).
// B2B: the panel's own Trakt / Simkl apps (VESPER TV app page > Links &
// accounts), else VesperTV's.
String get kTraktClientId =>
    B2BPanel.instance.link('trakt_id') ??
    'tlQvMtQLHSWR4BkAIq5GW-1Wlt3vNR-y3-1EObmeXNo';
String get kSimklClientId =>
    B2BPanel.instance.link('simkl_id') ??
    '3a52e9ae19612f2c38d983b9a46538e09dfd767842eb4e112ea4333e799df56f';

/// Must equal the redirect URI registered on developer.trakt.tv (a
/// Production app needs an https one; the device flow never redirects).
String get kTraktRedirectUri =>
    B2BPanel.instance.link('trakt_redirect') ??
    (B2BPanel.instance.link('trakt_id') != null
        ? 'urn:ietf:wg:oauth:2.0:oob'
        : 'https://vespertv.app/trakt');

/// The device sign-in did not finish: code expired, denied, or used.
class TrackerAuthException implements Exception {
  TrackerAuthException(this.reason);
  final String reason;
  @override
  String toString() => 'TrackerAuthException: $reason';
}

/// What the TV shows while the viewer signs in on their phone: "go to
/// [verificationUrl] and enter [userCode]".
class TrackerDeviceCode {
  const TrackerDeviceCode({
    required this.kind,
    required this.userCode,
    required this.verificationUrl,
    required this.deviceCode,
    required this.expiresIn,
    required this.interval,
    this.qrUrl,
  });

  final TrackerKind kind;
  final String userCode;
  final String verificationUrl;
  final String deviceCode;
  final Duration expiresIn;
  final Duration interval;

  /// The page with the code already filled in, when the service offers
  /// one (Simkl) — the QR code opens it; else [verificationUrl].
  final String? qrUrl;
}

/// A play reported to Trakt/Simkl: a movie, or an episode of a show, by
/// IMDb id (Media Hub) and/or TMDB id (IPTV titles from the provider).
class TrackedItem {
  const TrackedItem.movie(this.imdb, {this.tmdb})
      : season = null,
        episode = null;
  const TrackedItem.episode(this.imdb,
      {this.tmdb, required int this.season, required int this.episode});

  /// The movie's or the show's IMDb id.
  final String? imdb;

  /// The movie's or the show's TMDB id.
  final String? tmdb;
  final int? season;
  final int? episode;

  bool get isEpisode => season != null;
  bool get hasIds => imdb != null || tmdb != null;

  Map<String, dynamic> get ids => {
        if (imdb != null) 'imdb': imdb,
        if (tmdb != null) 'tmdb': int.tryParse(tmdb!) ?? tmdb,
      };

  /// The body both services' scrobble endpoints take (Simkl copied
  /// Trakt's format).
  Map<String, dynamic> toBody() => isEpisode
      ? {
          'show': {'ids': ids},
          'episode': {'season': season, 'number': episode},
        }
      : {
          'movie': {'ids': ids}
        };

  /// The `/sync/history` (and `/remove`) body for this one item.
  Map<String, dynamic> toHistoryBody() => isEpisode
      ? {
          'shows': [
            {
              'ids': ids,
              'seasons': [
                {
                  'number': season,
                  'episodes': [
                    {'number': episode}
                  ],
                }
              ],
            }
          ]
        }
      : {
          'movies': [
            {'ids': ids}
          ]
        };
}

/// A movie or episode paused part-way on a tracker (Trakt `/sync/playback`,
/// Simkl the same): the Media Hub's "Continue watching" and resume points.
class PausedItem {
  const PausedItem({
    required this.type,
    required this.title,
    required this.progress,
    required this.pausedAt,
    this.imdb,
    this.tmdb,
    this.trakt,
    this.year,
    this.season,
    this.episode,
  });

  /// [ArchiveType.movie], or [ArchiveType.series] for an episode ([title]
  /// and the ids are then the show's).
  final ArchiveType type;
  final String title;

  /// Percent, 0-100.
  final double progress;
  final DateTime pausedAt;
  final String? imdb;
  final String? tmdb;
  final String? trakt;
  final String? year;
  final int? season;
  final int? episode;
}

/// A show in Trakt's Up Next ([TrackerApi.fetchUpNext]): part-way through,
/// [season] x [episode] next.
class UpNextShow {
  const UpNextShow({
    required this.title,
    this.imdb,
    this.trakt,
    this.year,
    this.lastWatched,
    this.season,
    this.episode,
  });

  final String title;
  final String? imdb;
  final String? trakt;
  final String? year;
  final DateTime? lastWatched;
  final int? season;
  final int? episode;
}

/// One movie or episode an account says was watched, with when (Trakt's
/// `last_watched_at`, Simkl's `watched_at` / `last_watched_at`): what the
/// AI apps' watched history reads ([TrackerHistory.watchedLog]).
class TrackerWatched {
  const TrackerWatched({
    required this.service,
    required this.title,
    required this.at,
    this.year,
    this.season,
    this.episode,
  });

  /// Trakt or Simkl ([TrackerKind.label]).
  final String service;

  /// The movie's or the show's title.
  final String title;
  final DateTime at;
  final String? year;
  final int? season;
  final int? episode;

  bool get isEpisode => season != null && episode != null;
}

/// What an account has watched: episodes per show and movies, each keyed
/// by `imdb:tt…` / `tmdb:123` ([TrackerHistory.keys]), plus [paused].
class TrackerHistory {
  TrackerHistory({
    Map<String, Set<String>>? episodes,
    Set<String>? movies,
    List<PausedItem>? paused,
    List<TrackerWatched>? watchedLog,
  })  : episodes = episodes ?? {},
        movies = movies ?? {},
        paused = paused ?? [],
        watchedLog = watchedLog ?? [];

  /// Dated watches of the last [logDays] days, newest first (titles and
  /// dates only; the sets above say what is watched).
  final List<TrackerWatched> watchedLog;
  static const logDays = 400;

  /// Show key -> watched episodes as `season:number`.
  final Map<String, Set<String>> episodes;
  final Set<String> movies;
  final List<PausedItem> paused;

  static List<String> keys({String? imdb, String? tmdb}) => [
        if (imdb != null && imdb.isNotEmpty) 'imdb:$imdb',
        if (tmdb != null && tmdb.isNotEmpty && tmdb != '0') 'tmdb:$tmdb',
      ];

  static List<String> _keysOf(Object? ids) => ids is Map
      ? keys(imdb: ids['imdb']?.toString(), tmdb: ids['tmdb']?.toString())
      : const [];

  /// [other] added in (several accounts: watched anywhere counts; a pause
  /// on both keeps the newer one).
  void merge(TrackerHistory other) {
    other.episodes
        .forEach((k, v) => episodes.putIfAbsent(k, () => <String>{}).addAll(v));
    movies.addAll(other.movies);
    watchedLog
      ..addAll(other.watchedLog)
      ..sort((a, b) => b.at.compareTo(a.at));
    paused.addAll(other.paused);
    paused.sort((a, b) => b.pausedAt.compareTo(a.pausedAt));
    final seen = <String>{};
    paused.retainWhere((p) => seen.add(
        '${p.type.wire}|${p.imdb ?? p.tmdb ?? p.title}|${p.season}:${p.episode}'));
  }

  bool episodeWatched(List<String> showKeys, int season, int episode) =>
      showKeys.any((k) => episodes[k]?.contains('$season:$episode') ?? false);

  bool movieWatched(List<String> keys) => keys.any(movies.contains);

  PausedItem? pausedEpisode(List<String> showKeys, int season, int episode) =>
      paused
          .where((p) =>
              p.type == ArchiveType.series &&
              p.season == season &&
              p.episode == episode &&
              keys(imdb: p.imdb, tmdb: p.tmdb).any(showKeys.contains))
          .firstOrNull;

  PausedItem? pausedMovie(List<String> movieKeys) => paused
      .where((p) =>
          p.type == ArchiveType.movie &&
          keys(imdb: p.imdb, tmdb: p.tmdb).any(movieKeys.contains))
      .firstOrNull;
}

/// Plain HTTP client for Trakt and Simkl, mapped onto the Media Hub: sign in
/// with a code on the TV (device flow — nothing to type on the remote but
/// the viewer's phone), their lists as catalogs (posters by IMDb id from
/// Stremio's public image service, like [ArchiveCatalogProvider]'s rows),
/// and scrobbling. No state: the login lives on the [ArchiveSource].
class TrackerApi {
  TrackerApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 20);
  static const _trakt = 'https://api.trakt.tv';
  static const _simkl = 'https://api.simkl.com';
  static const _pageSize = 100;

  static String clientId(TrackerKind k) =>
      k == TrackerKind.trakt ? kTraktClientId : kSimklClientId;

  static bool isConfigured(TrackerKind k) => clientId(k).isNotEmpty;

  Map<String, String> _headers(TrackerKind k, [String? token]) => {
        'Content-Type': 'application/json',
        if (k == TrackerKind.trakt) ...{
          'trakt-api-version': '2',
          'trakt-api-key': kTraktClientId,
        } else ...{
          'simkl-api-key': kSimklClientId,
          'app-name': 'vespertv',
          'app-version': '1',
          'User-Agent': 'VesperTV',
        },
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Object? _decode(http.Response r) {
    if (r.body.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(r.bodyBytes));
    } catch (_) {
      return null;
    }
  }

  // ---- sign-in ------------------------------------------------------------

  /// Starts a device sign-in: the code to show on the TV.
  Future<TrackerDeviceCode> startSignIn(TrackerKind k) async {
    final http.Response r;
    if (k == TrackerKind.trakt) {
      r = await _client
          .post(Uri.parse('$_trakt/oauth/device/code'),
              headers: _headers(k),
              body: jsonEncode({'client_id': kTraktClientId}))
          .timeout(_timeout);
    } else {
      // Simkl AUTH V2 device flow (RFC 8628). Write scope: scrobbling.
      r = await _client
          .post(Uri.parse('$_simkl/oauth2/device'),
              headers: _headers(k),
              body: jsonEncode({
                'client_id': kSimklClientId,
                'scope': 'media:read media:write',
              }))
          .timeout(_timeout);
    }
    final j = _decode(r);
    if (r.statusCode != 200 || j is! Map || j['user_code'] == null) {
      throw TrackerAuthException('start ${r.statusCode}');
    }
    final page = j['verification_url'] ?? j['verification_uri'];
    return TrackerDeviceCode(
      kind: k,
      userCode: '${j['user_code']}',
      verificationUrl:
          '${page ?? (k == TrackerKind.trakt ? 'https://auth.trakt.tv/activate' : 'https://simkl.com/pin')}',
      // Simkl: the page with the code filled in — what the QR code opens.
      qrUrl: j['verification_uri_complete']?.toString(),
      deviceCode: '${j['device_code']}',
      expiresIn: Duration(seconds: (j['expires_in'] as num?)?.toInt() ?? 600),
      interval: Duration(seconds: (j['interval'] as num?)?.toInt() ?? 5),
    );
  }

  /// One poll of a running sign-in: the login once approved, null while
  /// it's still pending. Throws [TrackerAuthException] when it can't finish.
  Future<TrackerLogin?> pollSignIn(TrackerDeviceCode code) async {
    final trakt = code.kind == TrackerKind.trakt;
    final r = await _client
        .post(
            Uri.parse(
                trakt ? '$_trakt/oauth/device/token' : '$_simkl/oauth2/token'),
            headers: _headers(code.kind),
            body: jsonEncode(trakt
                ? {'code': code.deviceCode, 'client_id': kTraktClientId}
                : {
                    'grant_type':
                        'urn:ietf:params:oauth:grant-type:device_code',
                    'device_code': code.deviceCode,
                    'client_id': kSimklClientId,
                  }))
        .timeout(_timeout);
    final j = _decode(r);
    if (r.statusCode == 200 && j is Map && j['access_token'] != null) {
      return _withUser(_login(code.kind, Map<String, dynamic>.from(j)));
    }
    // Trakt: 400 pending, 429 slow down (404/409/410/418 = never). Simkl:
    // 400 with authorization_pending / slow_down (expired_token = never).
    if (trakt && (r.statusCode == 400 || r.statusCode == 429)) return null;
    final error = j is Map ? j['error']?.toString() : null;
    if (!trakt && (error == 'authorization_pending' || error == 'slow_down')) {
      return null;
    }
    throw TrackerAuthException('${code.kind.name} ${r.statusCode} $error');
  }

  /// A token response as a login. Both services' tokens expire (Trakt: a
  /// day or more, Simkl V2: 7 days) and refresh with the client id alone.
  TrackerLogin _login(TrackerKind kind, Map<String, dynamic> j) {
    final created = (j['created_at'] as num?)?.toInt() ??
        DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final expiresIn = (j['expires_in'] as num?)?.toInt() ??
        (kind == TrackerKind.trakt ? 86400 : 604800);
    return TrackerLogin(
      kind: kind,
      accessToken: '${j['access_token']}',
      refreshToken: j['refresh_token']?.toString(),
      expiresAtMs: (created + expiresIn) * 1000,
    );
  }

  /// Adds the account's display name (best effort; the login works without).
  Future<TrackerLogin> _withUser(TrackerLogin login) async {
    try {
      final base = login.kind == TrackerKind.trakt ? _trakt : _simkl;
      final r = await _client
          .get(Uri.parse('$base/users/settings'),
              headers: _headers(login.kind, login.accessToken))
          .timeout(_timeout);
      final j = _decode(r);
      final user = j is Map ? j['user'] : null;
      final name =
          user is Map ? (user['username'] ?? user['name'])?.toString() : null;
      if (name == null || name.isEmpty) return login;
      return TrackerLogin(
        kind: login.kind,
        accessToken: login.accessToken,
        refreshToken: login.refreshToken,
        expiresAtMs: login.expiresAtMs,
        userName: name,
      );
    } catch (_) {
      return login;
    }
  }

  /// A fresh token ([login] as is when it has no refresh token — a Simkl
  /// AUTH V1 login never expires).
  Future<TrackerLogin> refresh(TrackerLogin login) async {
    if (login.refreshToken == null) return login;
    final trakt = login.kind == TrackerKind.trakt;
    final r = await _client
        .post(Uri.parse(trakt ? '$_trakt/oauth/token' : '$_simkl/oauth2/token'),
            headers: _headers(login.kind),
            body: jsonEncode({
              'refresh_token': login.refreshToken,
              'client_id': trakt ? kTraktClientId : kSimklClientId,
              'grant_type': 'refresh_token',
              if (trakt) 'redirect_uri': kTraktRedirectUri,
            }))
        .timeout(_timeout);
    final j = _decode(r);
    if (r.statusCode != 200 || j is! Map || j['access_token'] == null) {
      throw TrackerAuthException('refresh ${r.statusCode}');
    }
    final fresh = _login(login.kind, Map<String, dynamic>.from(j));
    return TrackerLogin(
      kind: fresh.kind,
      accessToken: fresh.accessToken,
      // Simkl keeps the same refresh token (window extended).
      refreshToken: fresh.refreshToken ?? login.refreshToken,
      expiresAtMs: fresh.expiresAtMs,
      userName: login.userName,
    );
  }

  // ---- lists as Media Hub rows --------------------------------------------

  /// The rows an account gets. Ids are `{tracker}.{list}`; names are
  /// translated where they're shown.
  static List<ArchiveCatalog> catalogsFor(TrackerKind k) => switch (k) {
        TrackerKind.trakt => const [
            ArchiveCatalog(
                type: ArchiveType.movie,
                id: 'trakt.playback',
                name: 'Continue watching on Trakt'),
            ArchiveCatalog(
                type: ArchiveType.series,
                id: 'trakt.playback',
                name: 'Continue watching on Trakt'),
            ArchiveCatalog(
                type: ArchiveType.movie,
                id: 'trakt.watchlist',
                name: 'Trakt watchlist'),
            ArchiveCatalog(
                type: ArchiveType.series,
                id: 'trakt.watchlist',
                name: 'Trakt watchlist'),
            ArchiveCatalog(
                type: ArchiveType.movie,
                id: 'trakt.trending',
                name: 'Trending on Trakt'),
            ArchiveCatalog(
                type: ArchiveType.series,
                id: 'trakt.trending',
                name: 'Trending on Trakt'),
          ],
        TrackerKind.simkl => const [
            ArchiveCatalog(
                type: ArchiveType.movie,
                id: 'simkl.playback',
                name: 'Continue watching on Simkl'),
            ArchiveCatalog(
                type: ArchiveType.series,
                id: 'simkl.playback',
                name: 'Continue watching on Simkl'),
            ArchiveCatalog(
                type: ArchiveType.series,
                id: 'simkl.watching',
                name: 'Watching on Simkl'),
            ArchiveCatalog(
                type: ArchiveType.movie,
                id: 'simkl.plantowatch',
                name: 'Simkl plan to watch'),
            ArchiveCatalog(
                type: ArchiveType.series,
                id: 'simkl.plantowatch',
                name: 'Simkl plan to watch'),
          ],
      };

  /// One page of an account list. Simkl lists come whole (page 0 only).
  Future<List<ArchiveMeta>> fetchCatalog(
      TrackerLogin login, ArchiveCatalog catalog,
      {int skip = 0}) async {
    final movies = catalog.type == ArchiveType.movie;
    if (catalog.id.endsWith('.playback')) {
      // Paused items, newest first: movies as such, episodes as their show
      // (once per show). IMDb id needed to show and play them here.
      if (skip > 0) return const [];
      final paused = await fetchPaused(login);
      // Trakt's shows: its own Continue Watching (Up Next) + paused ones.
      if (login.kind == TrackerKind.trakt &&
          catalog.type == ArchiveType.series) {
        return _traktContinueShows(login, paused);
      }
      final seen = <String>{};
      return [
        for (final p in paused)
          if (p.type == catalog.type && p.imdb != null && seen.add(p.imdb!))
            ArchiveMeta(
              id: p.imdb!,
              type: p.type,
              name: p.title,
              year: p.year,
              posterUrl:
                  'https://images.metahub.space/poster/medium/${p.imdb}/img',
              backgroundUrl:
                  'https://images.metahub.space/background/medium/${p.imdb}/img',
            ),
      ];
    }
    final Uri uri;
    if (login.kind == TrackerKind.trakt) {
      final page = '${skip ~/ _pageSize + 1}';
      final path = switch (catalog.id) {
        'trakt.trending' => movies ? '/movies/trending' : '/shows/trending',
        _ => movies ? '/sync/watchlist/movies' : '/sync/watchlist/shows',
      };
      uri = Uri.parse('$_trakt$path')
          .replace(queryParameters: {'page': page, 'limit': '$_pageSize'});
    } else {
      if (skip > 0) return const [];
      final status =
          catalog.id == 'simkl.watching' ? 'watching' : 'plantowatch';
      uri = Uri.parse(
          '$_simkl/sync/all-items/${movies ? 'movies' : 'shows'}/$status');
    }
    final r = await _client
        .get(uri, headers: _headers(login.kind, login.accessToken))
        .timeout(_timeout);
    if (r.statusCode == 401) throw TrackerAuthException('401');
    if (r.statusCode != 200) return const [];
    final j = _decode(r);
    // Trakt: a list of {movie|show: {...}}; Simkl: {movies|shows: [...]}.
    final items = j is List
        ? j
        : j is Map
            ? (j[movies ? 'movies' : 'shows'] as List? ?? const [])
            : const [];
    final key = movies ? 'movie' : 'show';
    return [
      for (final it in items)
        if (it is Map && it[key] is Map)
          if (metaFor(Map<String, dynamic>.from(it[key] as Map),
                  movies ? ArchiveType.movie : ArchiveType.series)
              case final m?)
            m,
    ];
  }

  /// At most this many pages of 100 of Trakt's Up Next.
  static const _upNextPages = 10;

  /// Trakt's own Continue Watching for shows (its site and apps since the
  /// 2025-26 redesign): `/sync/progress/up_next_nitro?intent=continue`, the
  /// shows the viewer is part-way through with their next episode, Trakt's
  /// hidden and dropped shows left out. The row used to be only the paused
  /// episodes (`/sync/playback`): a show whose last episode was watched to
  /// the end never showed, so it didn't match Trakt (Critical, Discord,
  /// 2026-12-04). Its page counts are placeholders: pages until an empty
  /// or short one.
  Future<List<UpNextShow>> fetchUpNext(TrackerLogin login) async {
    final out = <UpNextShow>[];
    final starts = <String>{};
    for (var page = 1; page <= _upNextPages; page++) {
      final body = await _getJson(login, '$_trakt/sync/progress/up_next_nitro',
          {'intent': 'continue', 'page': '$page', 'limit': '100'});
      if (body is! List || body.isEmpty) break;
      if (!starts.add(jsonEncode(body.first))) break;
      for (final it in body) {
        if (it is! Map || it['show'] is! Map) continue;
        final show = Map<String, dynamic>.from(it['show'] as Map);
        final ids = show['ids'];
        final title = show['title']?.toString().trim();
        if (ids is! Map || title == null || title.isEmpty) continue;
        final progress = it['progress'];
        final next = progress is Map ? progress['next_episode'] : null;
        int? n(Object? v) => v is num ? v.toInt() : int.tryParse('$v');
        out.add(UpNextShow(
          title: title,
          imdb: ids['imdb']?.toString(),
          trakt: ids['trakt']?.toString(),
          year: show['year']?.toString(),
          lastWatched: progress is Map
              ? DateTime.tryParse('${progress['last_watched_at']}')
              : null,
          season: next is Map ? n(next['season']) : null,
          episode: next is Map ? n(next['number']) : null,
        ));
      }
      if (body.length < 100) break;
    }
    return out;
  }

  /// The Trakt ids of the shows the viewer hid from progress or dropped on
  /// Trakt (`/users/hidden/progress_watched`, `/users/hidden/dropped`):
  /// Up Next leaves them out, so a paused episode doesn't bring them back.
  Future<Set<String>> _traktHiddenShows(TrackerLogin login) async {
    final out = <String>{};
    for (final path in ['progress_watched', 'dropped']) {
      try {
        final rows = await _traktPages(
            login, '$_trakt/users/hidden/$path', {'type': 'show'});
        for (final r in rows) {
          if (r is! Map || r['season'] != null) continue;
          final ids = r['show'] is Map ? (r['show'] as Map)['ids'] : null;
          if (ids is Map) {
            if (ids['trakt'] != null) out.add('trakt:${ids['trakt']}');
            if (ids['imdb'] != null) out.add('imdb:${ids['imdb']}');
          }
        }
      } catch (e) {
        debugPrint('TraktContinue: hidden $path unavailable: $e');
      }
    }
    return out;
  }

  Future<List<ArchiveMeta>> _traktContinueShows(
      TrackerLogin login, List<PausedItem> paused) async {
    List<UpNextShow>? upNext;
    try {
      upNext = await fetchUpNext(login);
    } catch (e) {
      if (e is TrackerAuthException && e.reason == '401') rethrow;
      debugPrint('TraktContinue: up next unavailable ($e): paused episodes '
          'only');
    }
    final inUpNext = {for (final u in upNext ?? const <UpNextShow>[]) u.imdb};
    final pausedOnly = paused
        .where(
            (p) => p.type == ArchiveType.series && !inUpNext.contains(p.imdb))
        .toList();
    final hidden = upNext != null && pausedOnly.isNotEmpty
        ? await _traktHiddenShows(login)
        : const <String>{};
    final shows = continueShows(paused, upNext, hidden: hidden);
    debugPrint('TraktContinue: up next ${upNext?.length ?? 'failed'}, '
        'paused episodes ${paused.where((p) => p.type == ArchiveType.series).length} '
        '(${pausedOnly.length} of shows not in up next, ${hidden.length} '
        'hidden ids) -> ${shows.length} shows');
    return shows;
  }

  /// The Continue watching on Trakt row's shows: Trakt's Up Next ([upNext];
  /// null = unavailable) and the shows of paused episodes ([paused]; a show
  /// just started has a paused episode before any watched one), once each,
  /// latest activity first (Up Next's last watch, the pause). With Up Next
  /// there, a paused show the viewer hid or dropped on Trakt ([hidden]:
  /// `trakt:` / `imdb:` ids) stays out, as on Trakt.
  @visibleForTesting
  static List<ArchiveMeta> continueShows(
      List<PausedItem> paused, List<UpNextShow>? upNext,
      {Set<String> hidden = const {}}) {
    final latest = <String, (DateTime, ArchiveMeta)>{};
    void add(String? imdb, String title, String? year, DateTime at) {
      if (imdb == null || !imdb.startsWith('tt')) return;
      final had = latest[imdb];
      if (had != null && !at.isAfter(had.$1)) return;
      latest[imdb] =
          (at, had?.$2 ?? _posterMeta(imdb, ArchiveType.series, title, year));
    }

    for (final u in upNext ?? const <UpNextShow>[]) {
      add(u.imdb, u.title, u.year, u.lastWatched ?? DateTime(2000));
    }
    final upNextIds = {for (final u in upNext ?? const <UpNextShow>[]) u.imdb};
    for (final p in paused) {
      if (p.type != ArchiveType.series) continue;
      if (!upNextIds.contains(p.imdb) &&
          (hidden.contains('imdb:${p.imdb}') ||
              (p.trakt != null && hidden.contains('trakt:${p.trakt}')))) {
        continue;
      }
      add(p.imdb, p.title, p.year, p.pausedAt);
    }
    final sorted = latest.values.toList()..sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final e in sorted) e.$2];
  }

  static ArchiveMeta _posterMeta(
          String imdb, ArchiveType type, String title, String? year) =>
      ArchiveMeta(
        id: imdb,
        type: type,
        name: title,
        year: year,
        posterUrl: 'https://images.metahub.space/poster/medium/$imdb/img',
        backgroundUrl:
            'https://images.metahub.space/background/medium/$imdb/img',
      );

  /// A tracker title as a Media Hub meta, by IMDb id (no IMDb id = left
  /// out: nothing could play or show it).
  static ArchiveMeta? metaFor(Map<String, dynamic> j, ArchiveType type) {
    final ids = j['ids'];
    final imdb = ids is Map ? ids['imdb']?.toString() : null;
    final title = j['title']?.toString().trim();
    if (imdb == null || !imdb.startsWith('tt') || title == null) return null;
    return ArchiveMeta(
      id: imdb,
      type: type,
      name: title,
      year: j['year']?.toString(),
      posterUrl: 'https://images.metahub.space/poster/medium/$imdb/img',
      backgroundUrl: 'https://images.metahub.space/background/medium/$imdb/img',
    );
  }

  // ---- watched history (read back) ----------------------------------------

  Future<Object?> _getJson(TrackerLogin login, String url,
          [Map<String, String>? query]) async =>
      _decode(await _get(login, url, query));

  Future<http.Response> _get(TrackerLogin login, String url,
      [Map<String, String>? query]) async {
    var uri = Uri.parse(url);
    if (login.kind == TrackerKind.simkl) {
      query = {
        ...?query,
        'client_id': kSimklClientId,
        'app-name': 'vespertv',
        'app-version': '1',
      };
    }
    if (query != null) uri = uri.replace(queryParameters: query);
    final r = await _client
        .get(uri, headers: _headers(login.kind, login.accessToken))
        .timeout(const Duration(seconds: 30));
    if (r.statusCode == 401) throw TrackerAuthException('401');
    if (r.statusCode != 200) {
      throw TrackerAuthException('history ${r.statusCode}');
    }
    return r;
  }

  /// At most this many pages of one Trakt list (62,500 items at 250).
  static const _maxPages = 250;

  /// Every page of a Trakt list. Since 2026-07-03 Trakt's watched lists
  /// (`/sync/watched/{movies,shows}`) answer page 1 of up to 100 items
  /// when no page is asked for (trakt-api discussion #775): an account
  /// with more watched titles than that lost the rest. Pages of up to 250
  /// until Trakt's page count (`X-Pagination-Page-Count`; Trakt may apply a
  /// smaller limit than asked), an empty page, or a page that starts like
  /// one already read (an out-of-range page has come back as old data).
  Future<List<Object?>> _traktPages(TrackerLogin login, String url,
      [Map<String, String>? query]) async {
    final out = <Object?>[];
    final starts = <String>{};
    for (var page = 1; page <= _maxPages; page++) {
      final r =
          await _get(login, url, {...?query, 'page': '$page', 'limit': '250'});
      final body = _decode(r);
      if (body is! List || body.isEmpty) break;
      if (!starts.add(jsonEncode(body.first))) break;
      out.addAll(body);
      final pages = int.tryParse(r.headers['x-pagination-page-count'] ?? '');
      if (pages != null && page >= pages) break;
    }
    return out;
  }

  /// Everything [login] has watched (episodes per show, movies) and its
  /// paused items. Trakt: `/sync/watched/{shows,movies}` (every page;
  /// shows with `extended=progress`, the only way they still list their
  /// seasons since 2026-07-03) + `/sync/playback`;
  /// Simkl: `/sync/all-items` (`extended=full` for the episodes) +
  /// `/sync/playback`.
  Future<TrackerHistory> fetchHistory(TrackerLogin login) async {
    final h = TrackerHistory();
    final since =
        DateTime.now().subtract(const Duration(days: TrackerHistory.logDays));
    void log(Object? owner, Object? at, {int? season, int? episode}) {
      final when = DateTime.tryParse('${at ?? ''}');
      final title = owner is Map ? owner['title']?.toString() : null;
      if (when == null || title == null || when.isBefore(since)) return;
      h.watchedLog.add(TrackerWatched(
        service: login.kind.label,
        title: title,
        at: when,
        year: (owner as Map)['year']?.toString(),
        season: season,
        episode: episode,
      ));
    }

    int? n(Object? v) => v is num ? v.toInt() : int.tryParse('$v');
    void addShow(Object? show, Object? seasons) {
      final keys = TrackerHistory._keysOf(show is Map ? show['ids'] : null);
      if (keys.isEmpty || seasons is! List) return;
      final eps = <String>{};
      for (final s in seasons) {
        if (s is! Map) continue;
        for (final e in (s['episodes'] as List? ?? const [])) {
          if (e is! Map) continue;
          eps.add('${s['number']}:${e['number']}');
          log(show, e['last_watched_at'] ?? e['watched_at'],
              season: n(s['number']), episode: n(e['number']));
        }
      }
      for (final k in keys) {
        h.episodes.putIfAbsent(k, () => <String>{}).addAll(eps);
      }
    }

    void addMovie(Object? movie, Object? at) {
      h.movies
          .addAll(TrackerHistory._keysOf(movie is Map ? movie['ids'] : null));
      log(movie, at);
    }

    if (login.kind == TrackerKind.trakt) {
      // Without extended=progress Trakt now leaves the seasons out, so no
      // episode was ever marked (cillfog, Discord, 2026-11-30).
      final shows = await _traktPages(
          login, '$_trakt/sync/watched/shows', {'extended': 'progress'});
      for (final s in shows) {
        if (s is Map) addShow(s['show'], s['seasons']);
      }
      final movies = await _traktPages(login, '$_trakt/sync/watched/movies');
      for (final m in movies) {
        if (m is Map) addMovie(m['movie'], m['last_watched_at']);
      }
    } else {
      final shows = await _getJson(login, '$_simkl/sync/all-items/shows/all',
          {'extended': 'full', 'include_all_episodes': 'yes'});
      for (final s
          in (shows is Map ? shows['shows'] as List? ?? const [] : const [])) {
        if (s is Map) addShow(s['show'], s['seasons']);
      }
      final movies =
          await _getJson(login, '$_simkl/sync/all-items/movies/completed');
      for (final m in (movies is Map
          ? movies['movies'] as List? ?? const []
          : const [])) {
        if (m is Map) {
          addMovie(m['movie'], m['last_watched_at'] ?? m['watched_at']);
        }
      }
    }
    h.watchedLog.sort((a, b) => b.at.compareTo(a.at));
    h.paused.addAll(await fetchPaused(login));
    h.paused.sort((a, b) => b.pausedAt.compareTo(a.pausedAt));
    return h;
  }

  /// [login]'s paused movies and episodes, newest first.
  Future<List<PausedItem>> fetchPaused(TrackerLogin login) async {
    final out = <PausedItem>[];
    final playback = login.kind == TrackerKind.trakt
        ? await _traktPages(login, '$_trakt/sync/playback')
        : await _getJson(login, '$_simkl/sync/playback');
    for (final p in (playback is List ? playback : const [])) {
      if (p is! Map) continue;
      final episode = p['episode'];
      final isEpisode = episode is Map;
      final owner = (isEpisode ? p['show'] : p['movie']);
      if (owner is! Map) continue;
      final ids = owner['ids'];
      final progress = (p['progress'] as num?)?.toDouble();
      final title = owner['title']?.toString();
      if (progress == null || title == null || ids is! Map) continue;
      int? n(Object? v) => v is num ? v.toInt() : int.tryParse('$v');
      out.add(PausedItem(
        type: isEpisode ? ArchiveType.series : ArchiveType.movie,
        title: title,
        progress: progress,
        pausedAt: DateTime.tryParse('${p['paused_at']}') ?? DateTime(2000),
        imdb: ids['imdb']?.toString(),
        tmdb: ids['tmdb']?.toString(),
        trakt: ids['trakt']?.toString(),
        year: owner['year']?.toString(),
        season: isEpisode ? n(episode['season']) : null,
        // Simkl's docs show both `number` and `episode`.
        episode: isEpisode ? n(episode['number'] ?? episode['episode']) : null,
      ));
    }
    out.sort((a, b) => b.pausedAt.compareTo(a.pausedAt));
    if (login.kind == TrackerKind.trakt) {
      final movies = out.where((p) => p.type == ArchiveType.movie);
      // Send log: what Trakt's paused list held (Continue watching on Trakt
      // shows movies with an IMDb id only).
      debugPrint('TraktPaused: movies ${movies.length} '
          '(${movies.where((p) => p.imdb == null).length} without IMDb), '
          'episodes ${out.length - movies.length} '
          '(${playback is List ? playback.length : 0} items read)');
    }
    return out;
  }

  /// Marks [item] watched (or, with [watched] false, unwatched) on
  /// [login]'s account — the series page's hold-OK toggle. Best effort.
  Future<bool> setWatched(TrackerLogin login, TrackedItem item,
      {required bool watched}) async {
    final base = login.kind == TrackerKind.trakt ? _trakt : _simkl;
    try {
      final r = await _client
          .post(Uri.parse('$base/sync/history${watched ? '' : '/remove'}'),
              headers: _headers(login.kind, login.accessToken),
              body: jsonEncode(item.toHistoryBody()))
          .timeout(_timeout);
      return r.statusCode == 200 || r.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  // ---- scrobbling ----------------------------------------------------------
  Future<bool> setSeasonWatched(
      TrackerLogin login, TrackedItem show, int season, List<int> episodes,
      {required bool watched}) async {
    if (!show.hasIds || episodes.isEmpty) return false;
    final base = login.kind == TrackerKind.trakt ? _trakt : _simkl;
    try {
      final response = await _client
          .post(
            Uri.parse('$base/sync/history${watched ? '' : '/remove'}'),
            headers: _headers(login.kind, login.accessToken),
            body: jsonEncode({
              'shows': [
                {
                  'ids': show.ids,
                  'seasons': [
                    {
                      'number': season,
                      'episodes': [
                        for (final n in episodes.toSet()) {'number': n}
                      ]
                    }
                  ]
                }
              ]
            }),
          )
          .timeout(_timeout);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  /// Tells [login]'s service that [item] started / paused / stopped at
  /// [progress] percent. A stop at 80 %+ marks it watched (both services).
  /// Best effort: a failure is only returned, never thrown.
  Future<bool> scrobble(TrackerLogin login, TrackedItem item, String action,
      double progress) async {
    final base = login.kind == TrackerKind.trakt ? _trakt : _simkl;
    try {
      final r = await _client
          .post(Uri.parse('$base/scrobble/$action'),
              headers: _headers(login.kind, login.accessToken),
              body: jsonEncode({
                ...item.toBody(),
                'progress': double.parse(progress.toStringAsFixed(2))
              }))
          .timeout(_timeout);
      final ok = r.statusCode == 201 ||
          r.statusCode == 200 ||
          // Trakt answers 409 when the same stop was just sent: fine.
          r.statusCode == 409;
      if (action != 'start' || !ok) {
        // Send log: what the tracker said to a pause / stop (Trakt keeps
        // no progress under its minimum: a 30 s test saves nothing).
        debugPrint('TrackerScrobble: ${login.kind.name} $action '
            '${_what(item)} '
            '${progress.toStringAsFixed(1)} % -> HTTP ${r.statusCode}');
      }
      return ok;
    } catch (e) {
      debugPrint('TrackerScrobble: ${login.kind.name} $action failed: '
          '${e.runtimeType}');
      return false;
    }
  }

  /// [item] for the Send log: its ids, never a token.
  static String _what(TrackedItem item) => [
        if (item.imdb != null) item.imdb,
        if (item.imdb == null && item.tmdb != null) 'tmdb ${item.tmdb}',
        if (item.season != null) 'S${item.season}E${item.episode}'
      ].join(' ');

  void close() => _client.close();
}
