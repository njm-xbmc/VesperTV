import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../models/archive_library.dart';
import '../models/archive_models.dart';
import '../models/channel.dart';
import '../models/sports.dart';
import '../models/xtream_series.dart';
import '../widgets/top_notice_overlay.dart';
import 'app_preferences.dart';
import 'archive_service.dart';
import 'play_link.dart';
import 'title_link.dart';
import 'epg_service.dart';
import 'episode_alerts.dart';
import 'launcher_search.dart';
import 'multiview_sports.dart';
import 'playback_service.dart';
import 'playlist_manager.dart';
import 'sports_follows.dart';
import 'storage_service.dart';
import 'vesper_ai/watch_list.dart';
import '../utils/desktop_platform.dart' show isAppleTv;
import '../utils/alpha_build.dart';

/// One card on the TV launcher: what it shows ([toMap], read by
/// LauncherChannels.kt) and what it opens (screens/launcher_open.dart):
/// [channel] (an IPTV movie's page, or a live channel to play), [series]
/// (an IPTV show's page), [hubItem] (a Media Hub title to resume),
/// [hubTitle] (a Media Hub title's page), [followed] (a "Notify me" show's
/// page) or [game] (a live game: its [channel] full screen).
class LauncherCard {
  LauncherCard({
    required this.key,
    required this.kind,
    required this.type,
    required this.title,
    this.description,
    this.episodeTitle,
    this.season,
    this.episode,
    this.image,
    this.poster = false,
    this.positionMs,
    this.durationMs,
    this.engagedMs,
    this.channel,
    this.series,
    this.hubItem,
    this.hubTitle,
    this.followed,
    this.showKey,
    this.live = false,
    this.art,
    this.version,
    this.game,
    this.titleLink,
    this.tmdb,
    this.imdb,
  });

  /// The card's own id, also in its link: one per episode, so a show's
  /// card changes (and Projectivy redraws it) when the next episode starts.
  /// Hashed ([LauncherChannels.cardKey]): launchers read it, and a Media Hub
  /// source's address can hold a debrid key.
  final String key;

  /// Watch Next: 'continue', 'next', 'new' or 'watchlist'; a channel row:
  /// 'row'; a launcher search result: 'search' (LauncherSearch.resolve).
  final String kind;

  /// 'movie', 'episode', 'series', 'channel' or 'event' (a live game);
  /// 'search' = the app's Search with [title] typed.
  final String type;
  final String title;
  final String? description;
  final String? episodeTitle;
  final int? season;
  final int? episode;
  final String? image;

  /// [image] is a 2:3 poster (else a 16:9 backdrop or logo).
  final bool poster;
  final int? positionMs;
  final int? durationMs;

  /// When it was last watched (Watch Next's order): see
  /// [LauncherChannels.stampEngaged].
  int? engagedMs;

  final Channel? channel;
  final XtreamSeries? series;
  final ArchiveContinueItem? hubItem;
  final HubTitle? hubTitle;

  /// A vespertv://title link (Vesper Home): its page ([TitleLink]).
  final TitleLink? titleLink;
  final FollowedShow? followed;

  /// The show it belongs to, in [FollowedShow.key]'s form (not sent): a
  /// show already in Continue watching gets no New episode card too.
  final String? showKey;

  /// On now (the launcher's LIVE badge).
  final bool live;

  /// What LauncherArt.kt draws as the card's picture (a live game: logos,
  /// score, clock, channel); [image] is used if it can't.
  final Map<String, Object?>? art;

  /// A hash of [art]: the picture's file name, and part of the card's link so
  /// the launcher redraws it when the score changes.
  final String? version;

  final SportsGame? game;

  /// The title's TMDB / IMDb ids for other apps (Vesper Home matches its
  /// artwork with them: GitHub KC900/vesper-home#9): the movie's, or the
  /// SHOW's for an episode or show card. Only real ids
  /// ([LauncherChannels.realTmdb] / [LauncherChannels.realImdb]); null when
  /// unknown. Mutable: an IPTV card's id can come from the catalog after the
  /// card is built ([LauncherChannels.fillCatalogIds]).
  String? tmdb;
  String? imdb;

  /// What goes on the card's link after `k` / `v` (LauncherChannels.kt
  /// `cardLink`), in the title link's words ([TitleLink]): `type`
  /// (movie / series), `tmdb`, `imdb`, and an episode's `season` /
  /// `episode`. Empty for live channels, games and cards with no known id.
  Map<String, String> get linkIds {
    final t = tmdb, i = imdb;
    if (t == null && i == null) return const {};
    final show = type == 'episode' || type == 'series';
    if (!show && type != 'movie') return const {};
    var s = season, e = episode;
    if (type == 'episode' && (s == null || e == null)) {
      // An IPTV episode's name starts with its code ("S2E4 — Title").
      final code = RegExp(r'^S(\d+)\s*E(\d+)', caseSensitive: false)
          .firstMatch(episodeTitle?.trim() ?? '');
      s ??= int.tryParse(code?.group(1) ?? '');
      e ??= int.tryParse(code?.group(2) ?? '');
    }
    return {
      'type': show ? 'series' : 'movie',
      if (t != null) 'tmdb': t,
      if (i != null) 'imdb': i,
      if (type == 'episode' && s != null && s > 0) 'season': '$s',
      if (type == 'episode' && e != null && e > 0) 'episode': '$e',
    };
  }

  Map<String, Object?> toMap() => {
        'key': key,
        'kind': kind,
        'type': type,
        'title': title,
        'description': description,
        'episodeTitle': episodeTitle,
        'season': season,
        'episode': episode,
        'image': image,
        'aspect': poster ? 'poster' : 'wide',
        'position': positionMs,
        'duration': durationMs,
        'engaged': engagedMs,
        if (live) 'live': true,
        if (art != null) 'art': art,
        if (version != null) 'v': version,
        if (linkIds case final ids when ids.isNotEmpty) 'link': ids,
      };
}

/// Settings > Interface > TV home screen (Android TV, on by default): what's
/// in progress and the Watch list in the launcher's Watch Next row, the
/// favourite channels as our own app channel, "Favourite channels", and the
/// live games one of the viewer's channels carries, "Live now in Sports"
/// (its own switch; sent again every few minutes while the app is away, see
/// [_liveTick]). Android
/// TV launchers read these from the system (TvProvider): Projectivy, the
/// stock Android TV home, Projectivy on a Fire TV stick. Native side:
/// android/.../LauncherChannels.kt, channel `vespertv/launcher`.
///
/// A launcher shows only what the app sends, and only while the app is
/// away, so this publishes when the app is hidden (and once after startup),
/// for the active viewer, the same titles as Home's rows. A launcher reads
/// on its own schedule (Projectivy: about a minute after you come back to
/// it), so a card can be a minute late.
///
/// A card opens the app with its key ([openPending]): resolved again
/// against the active viewer's data, never against what was sent.
class LauncherChannels {
  LauncherChannels._();
  static final instance = LauncherChannels._();

  static const _channel = MethodChannel('vespertv/launcher');

  /// Watch Next cards of each kind we send (Android TV may keep fewer).
  static const maxContinue = 10;
  static const maxWatchList = 10;
  static const maxNew = 5;
  static const maxFavourites = 30;
  static const maxLive = 15;

  /// How often the live row is sent again while the app is away and games
  /// are on (LauncherLiveExpiry.kt empties it after 20 min without one).
  static const liveRefresh = Duration(minutes: 3);

  StorageService? _storage;
  PlaybackService? _playback;
  PlaylistManager? _playlist;
  ArchiveService? _hub;
  AppPreferences? _prefs;
  EpisodeAlerts? _alerts;
  EpgService? _epg;

  /// main.dart: true once a card can open (UI up, viewer chosen).
  bool Function() canOpen = () => false;

  /// Opens a card on the app's navigator (screens/launcher_open.dart).
  Future<void> Function(LauncherCard card)? open;

  bool _publishing = false;
  bool _again = false;
  String? _lastSent;
  DateTime? _openedAt;

  /// The live row as last sent (a card's game and channel for [openPending]).
  List<LauncherCard> _live = const [];
  Timer? _liveTimer;
  bool _hidden = false;

  /// Android TV launchers, and Apple TV's Top Shelf (the area above the
  /// home screen's top row when VesperTV sits there; native side
  /// `VesperTopShelf` in tvos/Runner/AppDelegate.swift + the TopShelf
  /// extension, dev-notes/apple-tv-parity-plan.md point 5).
  bool get _supported =>
      _storage != null &&
      (Platform.isAndroid || isAppleTv) &&
      (_prefs?.isTelevision ?? false);

  /// Tests: stands in for an Android device.
  @visibleForTesting
  bool? debugAndroid;

  /// Links reach every Android device (a channel's own link, [PlayLink],
  /// works on phones too); the launcher rows and cards are for TVs.
  bool get _takesLinks =>
      _storage != null && ((debugAndroid ?? Platform.isAndroid) || _supported);

  void attach({
    required StorageService storage,
    required PlaybackService playback,
    required PlaylistManager playlist,
    required ArchiveService hub,
    required AppPreferences prefs,
    EpisodeAlerts? alerts,
    EpgService? epg,
  }) {
    _storage = storage;
    _playback = playback;
    _playlist = playlist;
    _hub = hub;
    _prefs = prefs;
    _alerts = alerts;
    _epg = epg;
    if (!_takesLinks) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'link') unawaited(openPending());
    });
  }

  /// A card opened the app in the last minute: startup's "resume last
  /// channel" stays out of its way (main.dart).
  bool get openedRecently =>
      _openedAt != null &&
      DateTime.now().difference(_openedAt!) < const Duration(minutes: 1);

  /// A card's link is waiting to be opened.
  Future<bool> get hasPendingLink async {
    if (!_takesLinks) return false;
    try {
      return await _channel.invokeMethod<bool>('hasLink') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// vespertv://play ([PlayLink]): that channel full screen, or a notice.
  Future<void> _openChannelLink(Uri uri) async {
    final playlist = _playlist;
    if (playlist == null) return;
    _openedAt = DateTime.now();
    final channel = await PlayLink.resolve(uri, playlist);
    if (channel == null) {
      debugPrint('Launcher: channel link, no such channel for this viewer');
      TopNotice.show(tr('Channel not found for this link'));
      return;
    }
    debugPrint('Launcher: open channel link');
    await open?.call(LauncherCard(
        key: 'play',
        kind: 'search',
        type: 'channel',
        title: channel.name,
        channel: channel));
  }

  /// Opens the card the app was started with (or brought back by), when the
  /// app can show it; otherwise it waits for the next call (main.dart calls
  /// again once the UI is up and a viewer is picked).
  Future<void> openPending() async {
    if (!_takesLinks || !canOpen()) return;
    String? link;
    try {
      link = await _channel.invokeMethod<String>('takeLink');
    } catch (_) {
      return;
    }
    final uri = link == null ? null : Uri.tryParse(link);
    if (uri != null && uri.host == PlayLink.host) {
      await _openChannelLink(uri);
      return;
    }
    if (uri != null && uri.host == TitleLink.host) {
      _openedAt = DateTime.now();
      final title = TitleLink.parse(uri);
      if (title == null) {
        debugPrint('Launcher: title link without a usable id or type');
        TopNotice.show(tr('Title not found for this link'));
        return;
      }
      debugPrint('Launcher: open title link (${title.describe()})');
      await open?.call(LauncherCard(
          key: 'title',
          kind: 'search',
          type: 'title',
          title: '',
          titleLink: title));
      return;
    }
    if (!_supported) return;
    if (uri != null && uri.path == '/find') {
      // The launcher's search (LauncherSearch): a picked result, or a
      // search typed there for VesperTV.
      _openedAt = DateTime.now();
      final card = await LauncherSearch.instance.resolve(uri);
      if (card == null) {
        debugPrint('Launcher: search result ${uri.queryParameters['t']} '
            'no longer here');
        return;
      }
      debugPrint('Launcher: open search ${card.type}');
      await open?.call(card);
      return;
    }
    final key = uri?.queryParameters['k'];
    if (key == null) return;
    _openedAt = DateTime.now();
    final isLive = key.startsWith('live:');
    if (key.startsWith('fav:') || isLive) {
      await _playlist?.ensureLiveChannelsLoaded();
    }
    LauncherCard? card;
    for (final c in [...watchNextCards(), ...favouriteCards(), ..._live]) {
      if (c.key == key) card = c;
    }
    if (card == null && isLive) {
      // Sent by an earlier run of the app: the games as of now.
      try {
        for (final c in await liveCards()) {
          if (c.key == key) card = c;
        }
      } catch (_) {}
      // The game is over (or no channel carries it now): Sports Trak.
      card ??= LauncherCard(key: key, kind: 'row', type: 'event', title: '');
    }
    if (card == null) {
      // Watched to the end, removed, or another viewer's card.
      debugPrint('Launcher: card ${key.split(':').first} no longer here');
      return;
    }
    debugPrint('Launcher: open ${card.kind} ${card.type}');
    await open?.call(card);
  }

  /// The app went to the background: the launcher is about to show. A
  /// moment later, so the player's last position is saved first (Apple TV:
  /// sooner, tvOS suspends a hidden app within seconds).
  void appHidden() {
    if (!_supported) return;
    _hidden = true;
    unawaited(Future<void>.delayed(
        isAppleTv
            ? const Duration(milliseconds: 300)
            : const Duration(seconds: 2),
        publish));
  }

  /// The app is on screen again: the live row needn't follow the scores
  /// (no launcher shows them) until it's hidden.
  void appShown() => _hidden = false;

  /// Sends the cards. Unchanged since the last send = nothing to do, unless
  /// [force] (the setting was switched).
  Future<void> publish({bool force = false}) async {
    final storage = _storage;
    if (storage == null || !_supported) return;
    if (_publishing) {
      _again = true;
      return;
    }
    _publishing = true;
    try {
      final Map<String, Object?> payload;
      // Not on Apple TV: Android re-sends the scores every few minutes
      // with the app closed, which tvOS can't do (they'd go stale).
      final liveRow = !isAppleTv &&
          storage.getLauncherRows() &&
          storage.getLauncherLive() &&
          MultiviewSports.leagues(storage).isNotEmpty;
      if (!storage.getLauncherRows()) {
        _live = const [];
        payload = {'watchNext': const [], 'channels': const []};
      } else {
        await _playlist?.ensureLiveChannelsLoaded();
        final watchNext = watchNextCards();
        await _fillCatalogIds(watchNext);
        final previous = _decodeState(storage.getLauncherState());
        final state = stampEngaged(
            watchNext, previous, DateTime.now().millisecondsSinceEpoch);
        await storage.setLauncherState(jsonEncode(state));
        if (liveRow) {
          try {
            await liveCards();
          } catch (e) {
            // Scores feed down: the row as last sent.
            debugPrint('Launcher: live games failed: $e');
          }
        } else {
          _live = const [];
        }
        payload = {
          'watchNext': [for (final c in watchNext) c.toMap()],
          'channels': [
            {
              'id': 'favourites',
              'name': tr('Favourite channels'),
              'items': [for (final c in favouriteCards()) c.toMap()],
            },
            // Left out, the native side deletes the row (switched off, or
            // no Sports Trak leagues).
            if (liveRow)
              {
                'id': 'live',
                'name': tr('Live now in Sports'),
                'items': [for (final c in _live) c.toMap()],
              },
          ],
        };
      }
      final sent = jsonEncode(payload);
      if (force || sent != _lastSent) {
        final report = await _channel.invokeMethod<Map>(
            'publish',
            isAppleTv
                ? topShelf(
                    watchNext: [
                      for (final c in (payload['watchNext'] as List))
                        c as Map<String, Object?>
                    ],
                    favourites: [
                      for (final row in (payload['channels'] as List))
                        if ((row as Map)['id'] == 'favourites')
                          for (final c in (row['items'] as List))
                            c as Map<String, Object?>
                    ],
                  )
                : payload);
        if (report?['error'] == null) _lastSent = sent;
        // Send log: counts only, never titles.
        debugPrint('Launcher: $report');
      } else if (_live.isNotEmpty) {
        // Nothing changed: the live cards are still current.
        await _channel.invokeMethod<void>('liveAlive');
      }
      await _scheduleLive(liveRow ? storage : null);
    } catch (e) {
      debugPrint('Launcher: publish failed: $e');
    } finally {
      _publishing = false;
      if (_again) {
        _again = false;
        unawaited(publish());
      }
    }
  }

  static Map<String, List<int>> _decodeState(String? raw) {
    if (raw == null) return {};
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return {};
      return {
        for (final e in map.entries)
          if (e.value is List && (e.value as List).length == 2)
            '${e.key}': [
              for (final v in e.value as List) (v as num).toInt(),
            ],
      };
    } catch (_) {
      return {};
    }
  }

  /// Watch Next is sorted by when each card was last watched, which nothing
  /// else here stores. Per card: the time from the last send while its
  /// position hasn't moved, now when it has (it was watched). New cards keep
  /// the app's order, a millisecond apart. Cards that come with their own
  /// time (the Watch list's date added) keep it. Returns the new state:
  /// key -> [position, time].
  @visibleForTesting
  static Map<String, List<int>> stampEngaged(
      List<LauncherCard> cards, Map<String, List<int>> previous, int now) {
    final state = <String, List<int>>{};
    var i = 0;
    for (final c in cards) {
      final position = c.positionMs ?? -1;
      if (c.engagedMs == null) {
        final before = previous[c.key];
        c.engagedMs =
            before != null && before[0] == position ? before[1] : now - i;
      }
      state[c.key] = [position, c.engagedMs!];
      i++;
    }
    return state;
  }

  /// Only plain public images go to the launcher (other apps load them; the
  /// launcher's search too, LauncherSearch): a media server's image link carries its access key (Jellyfin / Emby
  /// `api_key`, Plex `X-Plex-Token`), and a playlist's can carry its login.
  static String? safeImage(String? url) {
    if (url == null || url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    const secret = {
      'api_key',
      'apikey',
      'x-plex-token',
      'token',
      'access_token',
      'key',
      'username',
      'user',
      'password',
      'pass',
    };
    for (final k in uri.queryParameters.keys) {
      if (secret.contains(k.toLowerCase())) return null;
    }
    return url;
  }

  /// A Media Hub title's art: its own images when they're public, else
  /// Cinemeta's by IMDb id (a media server's own images carry its key).
  static ({String? image, bool poster}) hubArt(
      {String? background, String? poster, String? imdb}) {
    final wide = safeImage(background);
    if (wide != null) return (image: wide, poster: false);
    final tall = safeImage(poster);
    if (tall != null) return (image: tall, poster: true);
    if (imdb != null && RegExp(r'^tt\d+$').hasMatch(imdb)) {
      return (
        image: 'https://images.metahub.space/background/medium/$imdb/img',
        poster: false
      );
    }
    return (image: null, poster: false);
  }

  /// An IPTV title's art: its backdrop, else its poster / logo.
  static ({String? image, bool poster}) _iptvArt(
      String? backdrop, String? cover) {
    final wide = safeImage(backdrop);
    if (wide != null) return (image: wide, poster: false);
    final tall = safeImage(cover);
    return (image: tall, poster: tall != null);
  }

  /// [prefix] (readable in the Send log) + a hash of what the card is.
  static String cardKey(String prefix, String identity) =>
      '$prefix:${sha1.convert(utf8.encode(identity)).toString().substring(0, 16)}';

  /// [v] as a TMDB id (a positive whole number, as text), or null.
  static String? realTmdb(Object? v) {
    final n = int.tryParse('${v ?? ''}'.trim());
    return n != null && n > 0 ? '$n' : null;
  }

  /// [v] as an IMDb id (`tt` + digits), or null.
  static String? realImdb(Object? v) {
    final id = '${v ?? ''}'.trim().toLowerCase();
    return RegExp(r'^tt\d+$').hasMatch(id) ? id : null;
  }

  /// A Media Hub title's ids: its IMDb id, and TMDB's when the add-on names
  /// the title by it (`tmdb:1399`).
  static ({String? tmdb, String? imdb}) hubIds(ArchiveMeta meta) => (
        tmdb: realTmdb(RegExp(r'^tmdb:(\d+)').firstMatch(meta.id)?.group(1)),
        imdb: realImdb(meta.imdb),
      );

  /// The catalog's TMDB ids for IPTV cards that don't carry one (an
  /// episode card's show: episodes never have it; a movie remembered before
  /// its id was known). One lookup per send ([PlaylistManager
  /// .catalogTmdbIds]); the provider's own ids only.
  Future<void> _fillCatalogIds(List<LauncherCard> cards) async {
    final playlist = _playlist;
    if (playlist == null) return;
    await fillCatalogIds(
        cards,
        (vod, series) =>
            playlist.catalogTmdbIds(vodIds: vod, seriesIds: series));
  }

  /// [_fillCatalogIds] with its lookup given (tests).
  @visibleForTesting
  static Future<void> fillCatalogIds(
      List<LauncherCard> cards,
      Future<Map<String, String>> Function(
              List<String> vodIds, List<String> seriesIds)
          lookup) async {
    String? vodOf(LauncherCard c) {
      final ch = c.channel;
      return c.type == 'movie' && ch != null && !ch.isLive ? ch.id : null;
    }

    String? seriesOf(LauncherCard c) {
      if (c.series case final s?) return s.id;
      final f = c.followed;
      if (f == null || f.isMediaHub) return null;
      final playlistId = f.playlistId, seriesId = f.seriesId;
      if (playlistId == null || seriesId == null) return null;
      return XtreamSeries(
              seriesId: seriesId,
              playlistId: playlistId,
              name: '',
              categoryId: '')
          .id;
    }

    final missing = [
      for (final c in cards)
        if (c.tmdb == null && c.hubItem == null && c.hubTitle == null) c
    ];
    final vod = {
      for (final c in missing)
        if (vodOf(c) case final id?) id
    };
    final series = {
      for (final c in missing)
        if (seriesOf(c) case final id?) id
    };
    if (vod.isEmpty && series.isEmpty) return;
    Map<String, String> found;
    try {
      found = await lookup(vod.toList(), series.toList());
    } catch (e) {
      debugPrint('Launcher: catalog ids failed: $e');
      return;
    }
    for (final c in missing) {
      final id = vodOf(c) ?? seriesOf(c);
      c.tmdb = realTmdb(found[id]);
    }
  }

  /// Continue watching (playlists' movies and episodes, next episodes,
  /// Media Hub titles, in Home's order), new episodes of "Notify me" shows,
  /// then the Watch list's movies and shows.
  List<LauncherCard> watchNextCards() {
    final storage = _storage, playback = _playback, hub = _hub;
    if (storage == null || playback == null || hub == null) return [];
    final continuing =
        _continueCards(storage, playback, hub).take(maxContinue).toList();
    final shows = {
      for (final c in continuing)
        if (c.showKey != null) c.showKey!
    };
    return [
      ...continuing,
      ..._newEpisodeCards(hub, shows).take(maxNew),
      ..._watchListCards(storage, hub).take(maxWatchList),
    ];
  }

  /// The episode noted after [after] in a show (PlaybackService
  /// ._rememberNextEpisode), if [after] is still the last one left there.
  static Channel? _nextEpisode(Object? entry, {required String after}) {
    if (entry is! Map || entry['after'] != after || entry['next'] is! Map) {
      return null;
    }
    try {
      return Channel.fromJson(Map<String, dynamic>.from(entry['next'] as Map));
    } catch (_) {
      return null;
    }
  }

  LauncherCard _episodeCard(Channel c, String kind, XtreamSeries series,
      {int? positionMs, int? durationMs}) {
    final art = _iptvArt(c.anyBackdropUrl, c.seriesCoverUrl ?? c.logoUrl);
    return LauncherCard(
      key: cardKey(kind == 'next' ? 'nx' : 'cw', c.id),
      kind: kind,
      type: 'episode',
      title: c.seriesName ?? c.name,
      episodeTitle: c.name,
      image: art.image,
      poster: art.poster,
      positionMs: positionMs,
      durationMs: durationMs,
      series: series,
      showKey: FollowedShow.iptvKey(series.playlistId, series.seriesId),
      tmdb: realTmdb(series.tmdbId),
    );
  }

  /// Same titles as Home's Continue Watching row (HomeScreen._continueRow).
  List<LauncherCard> _continueCards(
      StorageService storage, PlaybackService playback, ArchiveService hub) {
    final cards = <({int at, LauncherCard card})>[];
    final played = playback.recentlyPlayed;
    ({int? position, int? duration}) progress(String id) =>
        storage.isResumeFraction(id)
            ? (position: null, duration: null)
            : (
                position: storage.getLastPosition(id),
                duration: storage.getLastDuration(id) > 0
                    ? storage.getLastDuration(id)
                    : null,
              );

    final nextEpisodes = storage.getNextEpisodes();
    final seenSeries = <String>{};
    for (var i = 0; i < played.length; i++) {
      final c = played[i];
      if (c.isLive || c.playlistId == ArchiveService.playlistId) continue;
      // A group locked with the PIN, even opened: not on the home screen.
      if (_playlist?.isChannelUnderLock(c) ?? false) continue;
      final isEpisode = c.rawId.startsWith('xt_ep_');
      if (isEpisode && c.seriesId != null) {
        final show = '${c.playlistId}:${c.seriesId}';
        final series = XtreamSeries(
          seriesId: c.seriesId!,
          playlistId: c.playlistId,
          name: c.seriesName ?? c.name,
          categoryId: '',
          coverUrl: c.seriesCoverUrl,
        );
        if (storage.isFullyWatched(c.id)) {
          // Watched to the end: the episode after it, when the show's
          // queue named one. Not started yet, so no position.
          final next = _nextEpisode(nextEpisodes[show], after: c.id);
          if (next == null ||
              storage.getLastPosition(next.id) > 0 ||
              !seenSeries.add(show)) {
            continue;
          }
          cards.add((at: i, card: _episodeCard(next, 'next', series)));
          continue;
        }
        if (storage.getLastPosition(c.id) <= 0 || !seenSeries.add(show)) {
          continue;
        }
        final p = progress(c.id);
        cards.add((
          at: i,
          card: _episodeCard(c, 'continue', series,
              positionMs: p.position, durationMs: p.duration)
        ));
      } else if (!isEpisode) {
        if (storage.getLastPosition(c.id) <= 0 ||
            storage.isFullyWatched(c.id)) {
          continue;
        }
        final p = progress(c.id);
        final art = _iptvArt(c.anyBackdropUrl, c.posterUrl ?? c.logoUrl);
        cards.add((
          at: i,
          card: LauncherCard(
            key: cardKey('cw', c.id),
            kind: 'continue',
            type: 'movie',
            title: c.name,
            image: art.image,
            poster: art.poster,
            positionMs: p.position,
            durationMs: p.duration,
            channel: c,
            tmdb: realTmdb(c.tmdbId),
            imdb: realImdb(c.imdbId),
          )
        ));
      }
    }

    // Media Hub: placed where its last play sits among the playlists'.
    for (final entry in [
      ...hub.continueWatching(ArchiveType.movie),
      ...hub.continueWatching(ArchiveType.series)
    ]) {
      final source = entry.source, meta = entry.meta, ep = entry.episode;
      // A show with no episode list has no place to resume from.
      if (meta.type == ArchiveType.series && ep == null) continue;
      final vod = 'arc_vod_${source.key}_${meta.id}';
      final epPrefix = 'arc_ep_${source.key}_${meta.id}';
      var at = played
          .indexWhere((c) => c.rawId == vod || c.rawId.startsWith(epPrefix));
      if (at < 0) at = played.length;
      final id = ep == null
          ? ArchiveService.channelId(source, meta.id, episode: false)
          : ArchiveService.channelId(source, ep.id, episode: true);
      final p = entry.resume ? progress(id) : (position: null, duration: null);
      final art = hubArt(
          background: meta.backgroundUrl,
          poster: meta.posterUrl,
          imdb: meta.imdb);
      final ids = hubIds(meta);
      cards.add((
        at: at,
        card: LauncherCard(
          key: cardKey('hub', id),
          // Not started yet = the next episode after the last one watched.
          kind: ep != null && !entry.resume ? 'next' : 'continue',
          type: ep == null ? 'movie' : 'episode',
          title: meta.name,
          description: meta.description,
          episodeTitle: ep == null || ep.title.isEmpty ? null : ep.title,
          season: ep?.season,
          episode: ep?.episode,
          image: art.image,
          poster: art.poster,
          positionMs: p.position,
          durationMs: p.duration,
          hubItem: entry,
          showKey: FollowedShow.hubKey(source.manifestUrl, meta.id),
          tmdb: ids.tmdb,
          imdb: ids.imdb,
        )
      ));
    }
    cards.sort((a, b) => a.at.compareTo(b.at));
    return [for (final e in cards) e.card];
  }

  /// The Watch list's movies and shows still to watch (live channels have
  /// Favourites; a title marked done is watched).
  List<LauncherCard> _watchListCards(
      StorageService storage, ArchiveService hub) {
    final cards = <LauncherCard>[];
    for (final i in WatchList.instance.load(storage)) {
      if ((i.channel?.isLive ?? false) || i.isDone) continue;
      if (i.hub case final h?) {
        final source = hub.enabledSources
            .where((s) => s.manifestUrl == h.sourceUrl)
            .firstOrNull;
        if (source == null || source.underOther) continue;
      }
      final art = i.hub != null
          ? hubArt(
              background: i.backdropUrl,
              poster: i.posterUrl,
              imdb: i.hub!.meta.imdb)
          : _iptvArt(i.backdropUrl, i.posterUrl);
      final ids = i.hub != null
          ? hubIds(i.hub!.meta)
          : (
              tmdb: realTmdb(i.series?.tmdbId ?? i.channel?.tmdbId),
              imdb: realImdb(i.channel?.imdbId),
            );
      cards.add(LauncherCard(
        key: cardKey('wl', i.id),
        kind: 'watchlist',
        type: i.isShow ? 'series' : 'movie',
        title: i.title,
        description: i.hub?.meta.description,
        image: art.image,
        poster: art.poster,
        engagedMs: i.added.millisecondsSinceEpoch,
        channel: i.channel,
        series: i.series,
        hubTitle: i.hub,
        tmdb: ids.tmdb,
        imdb: ids.imdb,
      ));
    }
    return cards;
  }

  /// "Notify me" shows with a new episode (Home's New episodes row), newest
  /// first, unless the show is already in Continue watching.
  List<LauncherCard> _newEpisodeCards(ArchiveService hub, Set<String> shows) {
    final alerts = _alerts;
    if (alerts == null) return [];
    final cards = <LauncherCard>[];
    final noticed = <String>{};
    for (final n in alerts.notices) {
      final show = alerts.show(n.showKey);
      if (show == null ||
          shows.contains(n.showKey) ||
          !noticed.add(n.showKey)) {
        continue;
      }
      if (show.isMediaHub) {
        final source = hub.enabledSources
            .where((s) => s.manifestUrl == show.sourceUrl)
            .firstOrNull;
        if (source == null || source.underOther || show.meta == null) continue;
      } else if (show.playlistId == null || show.seriesId == null) {
        continue;
      }
      final art = show.isMediaHub
          ? hubArt(
              background: show.backdropUrl,
              poster: show.posterUrl,
              imdb: show.imdbId)
          : _iptvArt(show.backdropUrl, show.posterUrl);
      cards.add(LauncherCard(
        key: cardKey('ne', '${n.showKey}|${n.season}|${n.episode}'),
        kind: 'new',
        type: 'episode',
        title: n.title,
        description: n.count > 1
            ? tr('{count} new episodes - {code} is available',
                {'count': '${n.count}', 'code': n.code})
            : tr('{code} is available', {'code': n.code}),
        episodeTitle: n.episodeTitle,
        season: n.season,
        episode: n.episode,
        image: art.image,
        poster: art.poster,
        engagedMs: n.at.millisecondsSinceEpoch,
        followed: show,
        showKey: n.showKey,
        tmdb: realTmdb(show.tmdbId),
        imdb: realImdb(show.imdbId),
      ));
    }
    return cards;
  }

  /// Next look at the live row: every [liveRefresh] while games are on,
  /// else a minute after the next one starts (at least [liveRefresh], at
  /// most an hour away). [storage] null = no live row, no timer.
  Future<void> _scheduleLive(StorageService? storage) async {
    _liveTimer?.cancel();
    _liveTimer = null;
    if (storage == null) return;
    var wait = const Duration(hours: 1);
    if (_live.isNotEmpty) {
      wait = liveRefresh;
    } else {
      try {
        final next = await MultiviewSports.nextStart(storage);
        if (next != null) {
          final until =
              next.difference(DateTime.now()) + const Duration(minutes: 1);
          if (until < wait) wait = until < liveRefresh ? liveRefresh : until;
        }
      } catch (_) {}
    }
    _liveTimer?.cancel();
    _liveTimer = Timer(wait, () => unawaited(_liveTick()));
  }

  /// Away: the cards again (scores, clocks, games starting or over). On
  /// screen: only "still current" (no launcher shows them; leaving the app
  /// sends fresh ones).
  Future<void> _liveTick() async {
    if (_hidden) {
      await publish();
      return;
    }
    if (_live.isNotEmpty) {
      try {
        await _channel.invokeMethod<void>('liveAlive');
      } catch (_) {}
    }
    final storage = _storage;
    final on = storage != null &&
        storage.getLauncherRows() &&
        storage.getLauncherLive();
    await _scheduleLive(on ? storage : null);
  }

  /// Live now in Sports: games on right now in the viewer's Sports Trak
  /// leagues (+ followed teams') that one of their channels carries, in
  /// Home's order (My Teams, the starred league, the rest), each on its best
  /// channel (the viewer's pick first, as everywhere).
  Future<List<LauncherCard>> liveCards() async {
    final storage = _storage, playlist = _playlist, epg = _epg;
    if (storage == null || playlist == null || epg == null) return const [];
    final games = await MultiviewSports.liveGames(
        storage: storage, playlist: playlist, epg: epg);
    final sorted = MultiviewSports.sortTodaysGames(games,
        follows: SportsFollows.load(storage),
        favoriteLeagueId: storage.getSportsFavoriteLeague());
    final hideScores = storage.getSportsHideScores();
    return _live = [
      for (final g in sorted.take(maxLive)) liveCard(g, hideScores: hideScores)
    ];
  }

  /// One live game's card: the matchup as its title; the score (unless
  /// Sports Trak hides scores), clock, league and channel as its
  /// description; the same drawn as its picture.
  @visibleForTesting
  static LauncherCard liveCard(LiveGameChannel g, {required bool hideScores}) {
    final game = g.game, channel = g.channel;
    final a = game.first, b = game.second;
    final scored = !hideScores &&
        !game.isEventOnly &&
        (a.score?.isNotEmpty ?? false) &&
        (b.score?.isNotEmpty ?? false);
    final status = game.statusText.trim();
    String side(SportsTeam t) =>
        t.abbreviation.isNotEmpty ? t.abbreviation : t.shortName;
    final art = <String, Object?>{
      'live': tr('LIVE'),
      'league': game.league.shortName,
      'status': status,
      'channel': channel.name,
      if (game.isEventOnly) ...{
        'event': game.title,
        'logo': safeImage(game.league.logoUrl),
      } else
        'teams': [
          for (final t in [a, b])
            {
              'name': side(t),
              'logo': safeImage(t.logoUrl),
              'color': t.color,
              'score': scored ? t.score : null,
            }
        ],
    };
    return LauncherCard(
      key: cardKey('live', '${game.league.id}:${game.id}'),
      kind: 'row',
      type: 'event',
      title: game.title,
      description: [
        if (scored) '${side(a)} ${a.score} – ${b.score} ${side(b)}',
        if (status.isNotEmpty) status,
        game.league.name,
        channel.name,
      ].join(' · '),
      image: safeImage(channel.logoUrl),
      live: true,
      art: art,
      version: sha1
          .convert(utf8.encode(jsonEncode(art)))
          .toString()
          .substring(0, 16),
      channel: channel,
      game: game,
    );
  }

  /// The favourite live channels in the app's order (Home's Favourites row).
  /// Apple TV's Top Shelf rows from the launcher cards ([LauncherCard.toMap]):
  /// Continue watching (in progress + next episodes), New episodes, Watch
  /// list, Favourite channels; empty rows left out. Each item opens the app
  /// on `vespertv://launcher?k=<key>` ([openPending] reads `k` like an
  /// Android launcher link).
  @visibleForTesting
  static Map<String, Object?> topShelf({
    required List<Map<String, Object?>> watchNext,
    required List<Map<String, Object?>> favourites,
  }) {
    Map<String, Object?> item(Map<String, Object?> c) {
      final season = c['season'] as int?, episode = c['episode'] as int?;
      final position = c['position'] as int?, duration = c['duration'] as int?;
      final image = c['image'] as String?;
      return {
        'id': c['key'],
        'title': season != null && episode != null
            ? '${c['title']} · S${season}E$episode'
            : c['title'],
        if (image != null && image.isNotEmpty) 'image': image,
        'shape': c['type'] == 'channel'
            ? 'square'
            : c['aspect'] == 'poster'
                ? 'poster'
                : 'wide',
        if (position != null && duration != null && duration > 0)
          'progress': (position / duration).clamp(0.0, 1.0),
        'link': Uri(
            scheme: kAlphaBuild ? 'vespertv-alpha' : 'vespertv',
            host: 'launcher',
            queryParameters: {'k': '${c['key']}'}).toString(),
      };
    }

    List<Map<String, Object?>> kinds(Set<String> wanted) => [
          for (final c in watchNext)
            if (wanted.contains(c['kind'])) item(c)
        ];
    final rows = [
      (tr('Continue Watching'), kinds({'continue', 'next'})),
      (tr('New episodes'), kinds({'new'})),
      (tr('Watch list'), kinds({'watchlist'})),
      (tr('Favourite channels'), [for (final c in favourites) item(c)]),
    ];
    return {
      'rows': [
        for (final (title, items) in rows)
          if (items.isNotEmpty) {'title': title, 'items': items}
      ],
    };
  }

  List<LauncherCard> favouriteCards() {
    final playlist = _playlist, prefs = _prefs;
    if (playlist == null || prefs == null) return [];
    return [
      for (final c in playlist
          .orderedFavoriteLiveChannels(mixPlaylists: prefs.mixFavoritePlaylists)
          // A group locked with the PIN, even opened: not on the home
          // screen.
          .where((c) => !playlist.isChannelUnderLock(c))
          .take(maxFavourites))
        LauncherCard(
          key: cardKey('fav', c.id),
          kind: 'row',
          type: 'channel',
          title: c.name,
          image: safeImage(c.logoUrl),
          channel: c,
        ),
    ];
  }
}
