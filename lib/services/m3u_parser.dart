import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:http/http.dart' as http;

import '../models/catchup.dart';
import '../models/channel.dart';
import '../models/stream_drm.dart';
import '../l10n/l10n.dart';
import 'extra_root_certs.dart';
import 'playlist_dns.dart';
import 'tuliprox_session_id.dart';

/// Parses M3U / M3U8 playlists into [Channel] objects.
///
/// Supports the common extended attributes (`tvg-id`, `tvg-logo`,
/// `group-title`), the `#EXTGRP:` fallback tag, an optional external
/// subtitle track via `#EXTVLCOPT:sub-file=`, per-entry stream headers
/// (`#EXTVLCOPT:http-user-agent=` / `http-referrer=` / `http-origin=`,
/// `#EXTHTTP:{json}`, Kodi `#KODIPROP:inputstream.adaptive.stream_headers=`)
/// and Kodi `#KODIPROP` DRM ([StreamDrm]).
class M3uParser {
  /// The same group classification used by the Movies/TV Shows catalogs.
  /// Series takes precedence over movie/VOD in combined group names.
  static String groupCategory(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('series') || lower.contains('show')) return 'series';
    if (lower.contains('vod') || lower.contains('movie')) return 'vod';
    return 'tv';
  }

  /// The tab an entry belongs on ('tv', 'vod' or 'series'). An Xtream
  /// provider's `get.php` list links its movies as `/movie/<user>/<pass>/
  /// <id>.<ext>` and episodes as `/series/…`, whatever their group is
  /// called: LOG-ELUGMN's 1.28M-entry list had 1.08M movies and episodes in
  /// groups without "movie"/"series" in the title, all in Live TV (the
  /// provider has 27k live channels). Any other link goes by its group,
  /// with one exception ([tabOf]): a movie / series group name alone
  /// doesn't take a live link out of Live TV.
  static String entryCategory(String url, String group, [String name = '']) =>
      tabOf(url, name, groupCategory(group));

  /// [entryCategory] with the group's [groupCategory] already worked out
  /// (lists keep it per group title). In a group named like movies or
  /// series, an entry whose link is a live stream ([liveLink]) is a live
  /// channel, unless the link plays a file ([onDemandLink]) or the name is
  /// an episode ("S01E02", "1x02"); a link that says neither keeps the
  /// group's tab (an extension-less film link stays a film). Dwayne,
  /// Discord 2026-12-06, LOG-YJRPX8: an M3U's live groups "UK| APPLE TV+
  /// SERIES RAW", "UK| REALITY SHOW TV RAW" were all in TV Shows, 71
  /// "shows" of one "episode" each; iptv-org's "Movies" / "Series" groups
  /// are live .m3u8 channels too.
  static String tabOf(String url, String name, String groupTab) {
    final xtream = xtreamOnDemandTab(url);
    if (xtream != null) return xtream;
    if (groupTab == 'tv') return 'tv';
    if (onDemandLink(url) || _episodeName.hasMatch(name)) return groupTab;
    return liveLink(url) ? 'tv' : groupTab;
  }

  /// A link that plays a film or an episode: its path ends in a video file
  /// (`.mkv`, `.mp4`...; not `.ts` / `.m3u8`, which live channels use) or
  /// names a movie / series / media-server video path. The query and
  /// fragment don't count.
  static bool onDemandLink(String url) {
    final path = _pathOf(url);
    final dot = path.lastIndexOf('.');
    if (dot > path.lastIndexOf('/') &&
        _fileExtensions.contains(path.substring(dot + 1))) {
      return true;
    }
    for (final marker in _onDemandPaths) {
      if (path.contains(marker)) return true;
    }
    return false;
  }

  /// A link that is a live stream: `.ts` / `.m3u8`, an Xtream live link
  /// (`/live/<user>/<pass>/<id>.<ext>` or the plain `/<user>/<pass>/<id>`)
  /// or Dispatcharr's stream proxy.
  static bool liveLink(String url) {
    final path = _pathOf(url);
    if (path.endsWith('.ts') || path.endsWith('.m3u8')) return true;
    for (final marker in _livePaths) {
      if (path.contains(marker)) return true;
    }
    final scheme = path.indexOf('://');
    final slash = path.indexOf('/', scheme < 0 ? 0 : scheme + 3);
    if (slash < 0) return false;
    final parts = path.substring(slash + 1).split('/');
    return parts.length == 3 &&
        parts[0].isNotEmpty &&
        parts[1].isNotEmpty &&
        _digits.hasMatch(parts[2]);
  }

  static const _livePaths = ['/live/', '/proxy/ts/', '/proxy/hls/'];
  static final RegExp _digits = RegExp(r'^\d+$');

  /// [url] in lower case without its query and fragment.
  static String _pathOf(String url) {
    var end = url.length;
    final query = url.indexOf('?');
    if (query >= 0) end = query;
    final hash = url.indexOf('#');
    if (hash >= 0 && hash < end) end = hash;
    return url.substring(0, end).toLowerCase();
  }

  static const _fileExtensions = {
    'mkv', 'mp4', 'avi', 'mov', 'm4v', 'wmv', 'flv', 'webm', 'mpg', 'mpeg', //
    'divx', 'xvid', 'ogv', '3gp', 'vob', 'm2ts', 'mk3d', 'ogm', 'asf', 'rmvb',
  };

  /// Xtream's own movie / episode folders (also without a file extension),
  /// Jellyfin / Emby (`/Videos/<id>/stream`) and Plex (`/library/parts/`).
  static const _onDemandPaths = [
    '/movie/', '/series/', '/vod/', '/videos/', '/library/parts/', //
  ];

  /// "Show S01E02", "Show.S1 E2", "Show - S01 EP02", "Show 1x02".
  static final RegExp _episodeName = RegExp(
      r'\b[Ss]\d{1,4}[\s._\-]*[Ee][Pp]?\s*\d{1,4}(?!\d)|\b\d{1,2}[xX]\d{1,3}\b');

  static String? xtreamOnDemandTab(String url) {
    for (final (marker, tab) in const [
      ('/movie/', 'vod'),
      ('/series/', 'series'),
    ]) {
      final at = url.indexOf(marker);
      if (at < 0) continue;
      final rest = url.substring(at + marker.length).split('/');
      if (rest.length == 3 &&
          rest[0].isNotEmpty &&
          rest[1].isNotEmpty &&
          _xtreamFile.hasMatch(rest[2])) {
        return tab;
      }
    }
    return null;
  }

  static final RegExp _xtreamFile = RegExp(r'^\d+\.[A-Za-z0-9]+$');

  /// Also upgrades caches written before M3U playback type was stored.
  static Channel withCatalogType(Channel channel) => channel.copyWith(
      onDemand:
          entryCategory(channel.url, channel.group, channel.name) != 'tv');

  /// An `#EXTINF` line's title: after the first comma outside the quoted
  /// attributes. The last comma cut titles that have one ("Saturday Night
  /// Live - S12E09 - Walter Payton, Joe Montana/Debbie Harry" read as "Joe
  /// Montana/Debbie Harry": 90% of a provider's episodes lost their show,
  /// 2026-11-06). Unbalanced quotes fall back to the last comma.
  static String? titleOf(String line) {
    var quoted = false;
    for (var i = 0; i < line.length; i++) {
      final c = line.codeUnitAt(i);
      if (c == 0x22) {
        quoted = !quoted;
      } else if (c == 0x2C && !quoted) {
        return line.substring(i + 1).trim();
      }
    }
    final last = line.lastIndexOf(',');
    return last == -1 ? null : line.substring(last + 1).trim();
  }

  /// A line's `key="value"` attributes, keys lower-cased: what the regex
  /// `([a-zA-Z0-9_-]+)="([^"]*)"` finds, scanned by hand. The regex was two
  /// thirds of the parse (4.0 of 6.4 s for 1.28M entries on a desktop,
  /// a minute or more on a TV box at every launch, LOG-ELUGMN).
  static Map<String, String> attributesOf(String line) {
    final out = <String, String>{};
    var from = 0;
    while (true) {
      final eq = line.indexOf('="', from);
      if (eq < 0) break;
      var start = eq;
      while (start > from && _isKeyChar(line.codeUnitAt(start - 1))) {
        start--;
      }
      if (start == eq) {
        from = eq + 1;
        continue;
      }
      final end = line.indexOf('"', eq + 2);
      if (end < 0) break;
      out[line.substring(start, eq).toLowerCase()] =
          line.substring(eq + 2, end);
      from = end + 1;
    }
    return out;
  }

  static bool _isKeyChar(int c) =>
      (c >= 0x61 && c <= 0x7A) || // a-z
      (c >= 0x41 && c <= 0x5A) || // A-Z
      (c >= 0x30 && c <= 0x39) || // 0-9
      c == 0x5F || // _
      c == 0x2D; // -

  static final RegExp _xcUrlPattern =
      RegExp(r'^https?://[^/]+/(live/)?[^/]+/[^/]+/\d+(\.(ts|m3u8))?$');

  /// The TV guides an `#EXTM3U` line names ([attributesOf] of it):
  /// `url-tvg` (Kodi, TiviMate), `x-tvg-url` or `tvg-url`, each one link or
  /// several separated by commas (M3UPT: two `.xml.xz` guides). Web links
  /// only, in order, without repeats.
  static List<String> guideUrlsOf(Map<String, String> header) => {
        for (final key in const ['url-tvg', 'x-tvg-url', 'tvg-url'])
          for (final part in (header[key] ?? '').split(','))
            if (part
                .trim()
                .startsWith(RegExp(r'https?://', caseSensitive: false)))
              part.trim(),
      }.toList();

  /// The guides named in the `#EXTM3U` line of the list at [url], reading
  /// only its first line: a playlist added before VesperTV kept them, read
  /// once without downloading the whole list again. [userAgent]: the
  /// playlist's (`PlaylistUserAgent`), null = Dart's default.
  static Future<List<String>> fetchHeaderGuideUrls(String url,
      {Duration limit = const Duration(seconds: 30), String? userAgent}) async {
    final client = http.Client();
    try {
      final Stream<List<int>> bytes;
      if (Uri.tryParse(url)?.scheme == 'file') {
        bytes = File.fromUri(Uri.parse(url)).openRead();
      } else {
        final response =
            await client.send(_request(url, userAgent)).timeout(limit);
        if (response.statusCode != 200) {
          throw M3uHttpError(Uri.parse(url).host, response.statusCode);
        }
        bytes = response.stream;
      }
      final lines = bytes
          .transform(const Utf8Decoder(allowMalformed: true))
          .transform(const LineSplitter());
      // The first line that isn't blank; leaving the loop cancels the rest
      // of the download.
      await for (final raw in lines.timeout(limit)) {
        final line = raw.trim();
        if (line.isEmpty) continue;
        return line.startsWith('#EXTM3U')
            ? guideUrlsOf(attributesOf(line))
            : const <String>[];
      }
      return const <String>[];
    } finally {
      client.close();
    }
  }

  /// Catch-up of one entry from its `#EXTINF` attributes, falling back to
  /// the `#EXTM3U` header's (Kodi IPTV Simple conventions): `catchup` /
  /// `catchup-type`, `catchup-days` / `tvg-rec` / `timeshift`,
  /// `catchup-source`. A type without days means 7; days without a type
  /// mean `xc` for an Xtream-style URL, `default` with a source, else
  /// `shift`. Days are clamped to 0..30. On-demand entries get none.
  static ({int days, CatchupKind? kind, String? source}) catchupOf(
      Map<String, String> attrs, Map<String, String> header,
      {required String url, required bool onDemand}) {
    const none = (days: 0, kind: null, source: null);
    if (onDemand) return none;
    String? pick(List<String> keys) {
      for (final map in [attrs, header]) {
        for (final k in keys) {
          final v = map[k]?.trim();
          if (v != null && v.isNotEmpty) return v;
        }
      }
      return null;
    }

    final type = pick(const ['catchup', 'catchup-type'])?.toLowerCase();
    final source = pick(const ['catchup-source']);
    final rawDays = pick(const ['catchup-days', 'tvg-rec', 'timeshift']);
    var days = rawDays == null ? null : int.tryParse(rawDays);
    if (type == null && (days == null || days <= 0)) return none;
    CatchupKind? kind = switch (type) {
      null => null,
      'default' => CatchupKind.defaultKind,
      'append' => CatchupKind.append,
      'shift' => CatchupKind.shift,
      'flussonic' || 'flussonic-hls' || 'fs' => CatchupKind.flussonic,
      'flussonic-ts' || 'fs-ts' => CatchupKind.flussonicTs,
      'xc' => CatchupKind.xc,
      _ => null,
    };
    if (type != null && kind == null) return none;
    kind ??= _xcUrlPattern.hasMatch(url.trim())
        ? CatchupKind.xc
        : source != null
            ? CatchupKind.defaultKind
            : CatchupKind.shift;
    days ??= 7;
    days = days.clamp(0, 30);
    if (days == 0) return none;
    return (days: days, kind: kind, source: source);
  }

  /// [fetchAndParse] on a background isolate. The list comes back through
  /// `Isolate.exit`, so it is handed over, not copied, and the download
  /// buffers and line parsing never touch the UI isolate's memory. A huge
  /// IPTV Editor M3U (user report, 2026-11-04: "not enough memory") used to
  /// do all of it on the main isolate.
  ///
  /// The whole-list passes run there too ([Channel.withUniqueIds], the
  /// [favorites] / [epgOverrides] stamps, [M3uList]'s split): on the UI
  /// isolate they froze a 1.28M-entry list's box for ~11 s after the
  /// download, and again at each launch's cache restore (LOG-ELUGMN).
  ///
  /// [onProgress] gets the bytes received so far, about once a second.
  /// [userAgent]: the playlist's (`PlaylistUserAgent`), null = Dart's.
  static Future<M3uList> fetchAndParseInBackground(String url,
      {required String playlistId,
      String? saveTo,
      Set<String> favorites = const {},
      Map<String, String> epgOverrides = const {},
      void Function(int bytes)? onProgress,
      String? userAgent,
      bool verifyReply = true}) async {
    // The playlist's DNS / WireGuard tunnel for the isolate's download (its
    // tunnel's engine starts here; one that can't fails the load).
    final route = await PlaylistDns.instance.routeFor(playlistId);
    final progress = ReceivePort();
    progress.listen((bytes) => onProgress?.call(bytes as int));
    try {
      return await _runInIsolate(url, playlistId, saveTo, progress.sendPort,
          favorites, epgOverrides, route, userAgent, verifyReply,
          ExtraRootCerts.needed, TuliproxSession.forIsolate(url));
    } catch (e) {
      throw friendlyError(e);
    } finally {
      progress.close();
    }
  }

  /// A background load's failure in the user's words. Translated on the
  /// UI isolate: the background one has no language loaded.
  static Object friendlyError(Object e) => switch (e) {
        M3uHttpError() => M3uLoadError(
            tr('Failed to load playlist from {host} (HTTP {code})',
                {'host': e.host, 'code': e.code}),
            'HTTP ${e.code}'),
        M3uStalledError() => M3uLoadError(
            tr('The server stopped sending the playlist after {mb} MB. Try again later.',
                {'mb': e.bytes >> 20}),
            'the download stopped'),
        M3uNoAnswerError() => M3uLoadError(
            tr('The server did not answer within {s} seconds.',
                {'s': firstByteLimit.inSeconds}),
            'no answer'),
        // Its text ends with the full link, password included.
        http.ClientException() when e.message.contains('before full header') =>
          Exception(tr('The server closed the connection without answering.')),
        http.ClientException() => Exception(e.message),
        // A playlist from a file whose copy is gone (Apple TV may empty its
        // storage while the app is closed).
        PathNotFoundException() => Exception(tr(
            'The playlist file is no longer on this device. Choose it again in Playlist Manager.')),
        _ => e,
      };

  /// Its own function so the isolate's closure only captures what it is
  /// given (a closure made in [fetchAndParseInBackground] would carry that
  /// scope's [onProgress], which can't be sent to another isolate).
  static Future<M3uList> _runInIsolate(
          String url,
          String playlistId,
          String? saveTo,
          SendPort progress,
          Set<String> favorites,
          Map<String, String> epgOverrides,
          PlaylistNetRoute? route,
          String? userAgent,
          bool verifyReply,
          bool roots,
          ({String id, String? host}) tp) =>
      Isolate.run(() async {
        // HttpOverrides.global and the default TLS context are per isolate:
        // the playlist's routing and the extra roots here.
        PlaylistDns.installRoute(route);
        // Tuliprox: the app's X-TP-Session-Id, not a new one.
        TuliproxSession.adopt(tp);
        ExtraRootCerts.installInIsolate(roots);
        var guides = const <String>[];
        ({String? path})? playerApi;
        final channels = Channel.withUniqueIds(await fetchAndParse(url,
            playlistId: playlistId,
            saveTo: saveTo,
            userAgent: userAgent,
            verifyReply: verifyReply,
            onBytes: progress.send,
            onGuides: (urls) => guides = urls,
            onPlayerApi: (path) => playerApi = (path: path)));
        for (final c in channels) {
          c.isFavorite = favorites.contains(c.id);
          c.epgIdOverride = epgOverrides[c.rawId];
        }
        return M3uList(channels, guideUrls: guides, playerApi: playerApi);
      });

  /// How long the server may take to start answering: a provider builds a
  /// big `get.php` list before it sends the first byte.
  static const firstByteLimit = Duration(seconds: 60);

  /// How long the download may go without any data. There is no limit on
  /// the whole download: a 5-minute one cut a ~350k-entry list that was
  /// still arriving (LOG-HKVWLU, 2026-11-06).
  static const stallLimit = Duration(seconds: 60);

  /// Streams the response line-by-line rather than buffering the whole body
  /// into one String — Xtream `get.php` playlists with tens of thousands of
  /// entries can be well over 100MB of text, and materializing that as a
  /// single contiguous allocation is what triggers an OutOfMemoryError on
  /// phones with a capped per-app heap (Android's default ~256MB ceiling).
  ///
  /// [saveTo]: also writes the raw bytes there as they arrive (the M3U
  /// cache, re-parsed on the next start), via `<saveTo>.part` so a failed
  /// load leaves the previous cache in place.
  ///
  /// [onBytes] gets the bytes received so far, at most once a second.
  /// [stall] is [stallLimit] except in tests.
  ///
  /// [onEntry]: gets each entry as it is read, instead of a returned list
  /// ([M3uImport] stores a 1.28M-entry list without holding it); a future
  /// it returns pauses the read until it completes.
  ///
  /// [onGuides]: the guides the `#EXTM3U` line names ([guideUrlsOf]), once
  /// the whole list is read.
  ///
  /// [onPlayerApi]: Tuliprox's Player API path for this playlist user
  /// (response header `X-Tuliprox-Player-Api-Path`, else the `#EXTM3U`
  /// attribute `x-tuliprox-player-api`), null without one; once the whole
  /// list is read.
  ///
  /// [userAgent]: the playlist's User-Agent (`PlaylistUserAgent`); null =
  /// Dart's default, as before.
  ///
  /// [verifyReply]: refuse a web page or a list with no entry
  /// ([M3uBadReplyError]). Off for the saved copy read back at launch: that
  /// one is restored as it is, even empty.
  static Future<List<Channel>> fetchAndParse(String url,
      {required String playlistId,
      String? saveTo,
      String? userAgent,
      bool verifyReply = true,
      void Function(int bytes)? onBytes,
      Duration stall = stallLimit,
      Future<void>? Function(Channel entry)? onEntry,
      void Function(List<String> urls)? onGuides,
      void Function(String? path)? onPlayerApi}) async {
    final part = saveTo == null ? null : File('$saveTo.part');
    final sink = part?.openWrite();
    Future<List<Channel>> parse(Stream<List<int>> bytes,
        {String? headerPath}) async {
      final state = _ParseState(playlistId: playlistId, keep: onEntry == null);
      var received = 0;
      final sinceReport = Stopwatch()..start();
      final lines = bytes
          .timeout(stall, onTimeout: (events) {
            events.addError(M3uStalledError(received));
            events.close();
          })
          .map((chunk) {
            sink?.add(chunk);
            received += chunk.length;
            if (onBytes != null && sinceReport.elapsedMilliseconds >= 1000) {
              sinceReport.reset();
              onBytes(received);
            }
            return chunk;
          })
          .transform(const Utf8Decoder(allowMalformed: true))
          .transform(const LineSplitter());
      // A link that answers a web page (Google Drive's virus-scan warning,
      // a quota or sign-in page) or no entry at all is no playlist: never
      // let it replace a good saved list (M3uBadReplyError).
      var entries = 0;
      var checkedStart = false;
      await for (final line in lines) {
        if (verifyReply && !checkedStart) {
          // A byte order mark in front of the first line (a UTF-8 file
          // saved by Windows tools) is not part of it.
          final first = line.startsWith('\uFEFF') ? line.substring(1) : line;
          if (first.trim().isNotEmpty) {
            checkedStart = true;
            if (first.trimLeft().startsWith('<')) {
              throw const M3uBadReplyError('html');
            }
          }
        }
        final entry = state.consumeLine(line);
        if (entry == null) continue;
        entries++;
        if (onEntry == null) continue;
        final pending = onEntry(entry);
        if (pending != null) await pending;
      }
      if (verifyReply && entries == 0) throw const M3uBadReplyError('empty');
      if (sink != null) {
        await sink.close();
        await part!.rename(saveTo!);
      }
      onGuides?.call(guideUrlsOf(state._headerAttrs));
      onPlayerApi
          ?.call(headerPath ?? state._headerAttrs['x-tuliprox-player-api']);
      return state.channels;
    }

    final client = http.Client();
    try {
      if (Uri.tryParse(url)?.scheme == 'file') {
        return await parse(File.fromUri(Uri.parse(url)).openRead());
      }
      final streamedResponse = await client
          .send(_request(url, userAgent))
          .timeout(firstByteLimit, onTimeout: () => throw M3uNoAnswerError());

      if (streamedResponse.statusCode != 200) {
        throw M3uHttpError(Uri.parse(url).host, streamedResponse.statusCode);
      }
      return await parse(streamedResponse.stream,
          headerPath: streamedResponse.headers['x-tuliprox-player-api-path']);
    } catch (_) {
      if (sink != null) {
        await sink.close().catchError((_) {});
        if (await part!.exists()) await part.delete();
      }
      rethrow;
    } finally {
      client.close();
    }
  }

  /// A GET of [url], with [userAgent] when the playlist has one.
  static http.Request _request(String url, String? userAgent) {
    final request = http.Request('GET', Uri.parse(url));
    if (userAgent != null && userAgent.isNotEmpty) {
      request.headers['User-Agent'] = userAgent;
    }
    // A Tuliprox server's list: this launch's X-TP-Session-Id.
    request.headers.addAll(TuliproxSession.headersFor(url));
    return request;
  }

  /// Parses an already-in-memory M3U string. Kept for convenience (tests,
  /// small local files) — [fetchAndParse] is what avoids buffering large
  /// remote playlists whole.
  static List<Channel> parse(String content, {required String playlistId}) {
    final state = _ParseState(playlistId: playlistId);
    for (final line in content.split(RegExp(r'\r?\n'))) {
      state.consumeLine(line);
    }
    return state.channels;
  }
}

/// A playlist server's non-200 answer, thrown by [M3uParser.fetchAndParse]
/// and turned into the translated message on the UI isolate.
class M3uHttpError implements Exception {
  const M3uHttpError(this.host, this.code);
  final String host;
  final int code;

  @override
  String toString() => 'Failed to load playlist from $host (HTTP $code)';
}

/// A failed playlist download in the viewer's words ([toString], like an
/// `Exception`'s), with [reason] kept for Send log (no address in it).
class M3uLoadError implements Exception {
  const M3uLoadError(this.message, this.reason);
  final String message;
  final String reason;

  @override
  String toString() => 'Exception: $message';
}

/// The link answered, but not with a playlist: a web page ([reason]
/// `html`: Google Drive's virus-scan warning, a quota or sign-in page), no
/// entry at all (`empty`), or far fewer than the saved list had (`cut`,
/// scheduled updates only). Nothing is stored from it.
class M3uBadReplyError implements Exception {
  const M3uBadReplyError(this.reason, [this.detail = '']);
  final String reason;
  final String detail;

  /// Shown to the viewer (made on the UI isolate: the thrown copy is
  /// read there, where the language is loaded).
  @override
  String toString() => tr(
      'The link did not give a playlist: a web page or an empty list came back. Try again later.');
}

/// An M3U list split the way the app reads it: by group (in first-seen
/// order), by tab ([M3uParser.entryCategory], per entry) and each tab's
/// groups. One pass, so it can be built on the background isolate with the
/// parse.
class M3uList {
  M3uList(this.channels, {this.guideUrls = const [], this.playerApi}) {
    final byTitle = <String, String>{};
    for (final c in channels) {
      byGroup.putIfAbsent(c.group, () => []).add(c);
      final tab = M3uParser.tabOf(
          c.url, c.name, byTitle[c.group] ??= M3uParser.groupCategory(c.group));
      byTab[tab]!.add(c);
      groupsOf[tab]!.putIfAbsent(c.group, () => []).add(c);
    }
  }

  final List<Channel> channels;

  /// The guides the list's `#EXTM3U` line names ([M3uParser.guideUrlsOf]);
  /// empty when it wasn't read from the list itself (a saved catalog).
  final List<String> guideUrls;

  /// Tuliprox's Player API path the download named
  /// ([M3uParser.fetchAndParse] onPlayerApi): null when the list wasn't
  /// downloaded (a saved catalog), `(path: null)` when it named none.
  final ({String? path})? playerApi;

  /// Every entry by group title, whatever its tab.
  final Map<String, List<Channel>> byGroup = {};
  final Map<String, List<Channel>> byTab = {'tv': [], 'vod': [], 'series': []};

  /// Each tab's groups. One title can be on two tabs: an Xtream live and
  /// movie category of the same name ("EN | KIDS") each keep their own
  /// entries.
  final Map<String, Map<String, List<Channel>>> groupsOf = {
    'tv': {},
    'vod': {},
    'series': {},
  };
}

/// No data for [M3uParser.stallLimit] in the middle of a download.
class M3uStalledError implements Exception {
  const M3uStalledError(this.bytes);
  final int bytes;

  @override
  String toString() => 'Playlist download stalled after $bytes bytes';
}

/// No answer within [M3uParser.firstByteLimit].
class M3uNoAnswerError implements Exception {
  @override
  String toString() => 'No answer from the playlist server';
}

/// Holds the mutable state needed to parse M3U one line at a time, so the
/// same logic can drive either a fully-buffered string ([M3uParser.parse])
/// or a live stream ([M3uParser.fetchAndParse]).
class _ParseState {
  _ParseState({required this.playlistId, this.keep = true});

  final String playlistId;

  /// Whether [channels] collects the entries ([consumeLine] returns each
  /// one either way).
  final bool keep;
  final List<Channel> channels = [];
  Map<String, String> _attrs = {};
  Map<String, String> _headerAttrs = const {};
  String? _pendingName;
  String? _pendingSubtitleUrl;

  /// The entry's `#KODIPROP:inputstream.adaptive.*` values (names without
  /// that prefix, lower-cased) and its stream headers. Kept until the URL
  /// line, not cleared by `#EXTINF`: playlists put these lines before or
  /// after it. Null until an entry has one (big lists have none).
  Map<String, String>? _kodiProps;
  Map<String, String>? _streamHeaders;
  int _autoId = 0;

  /// One String per distinct group title: every entry's title is its own
  /// substring of its line otherwise, repeated across tens of thousands of
  /// entries in a big playlist.
  final Map<String, String> _groupTitles = {};

  /// The entry this line completes, if any.
  Channel? consumeLine(String rawLine) {
    final line = rawLine.trim();
    if (line.isEmpty) return null;

    if (line.startsWith('#EXTM3U')) {
      // Header-level attributes (catch-up defaults for every entry).
      _headerAttrs = M3uParser.attributesOf(line);
    } else if (line.startsWith('#EXTINF')) {
      _attrs = M3uParser.attributesOf(line);
      _pendingName = M3uParser.titleOf(line) ?? 'Unnamed Channel';
      _pendingSubtitleUrl = null;
    } else if (line.startsWith('#EXTVLCOPT:sub-file=')) {
      _pendingSubtitleUrl = line.split('=').skip(1).join('=').trim();
    } else if (line.startsWith('#EXTVLCOPT:')) {
      _noteVlcOption(line.substring('#EXTVLCOPT:'.length));
    } else if (line.startsWith('#KODIPROP:')) {
      _noteKodiProp(line.substring('#KODIPROP:'.length));
    } else if (line.startsWith('#EXTHTTP:')) {
      _noteHttpJson(line.substring('#EXTHTTP:'.length));
    } else if (line.startsWith('#EXTGRP:')) {
      _attrs['group-title'] = line.substring('#EXTGRP:'.length).trim();
    } else if (line.startsWith('#')) {
      // Unsupported directive (#EXTM3U, #EXT-X-*, ...) — ignore.
      return null;
    } else {
      // A bare, non-comment line is the stream URL that finishes the
      // pending #EXTINF entry.
      Channel? entry;
      if (_pendingName != null) {
        _autoId++;
        final tvgId = _attrs['tvg-id'];
        final rawId =
            (tvgId != null && tvgId.isNotEmpty) ? tvgId : 'ch_$_autoId';
        final groupTitle = _attrs['group-title'];
        final onDemand =
            M3uParser.entryCategory(line, groupTitle ?? '', _pendingName!) !=
                'tv';
        final catchup = M3uParser.catchupOf(_attrs, _headerAttrs,
            url: line, onDemand: onDemand);
        entry = Channel(
            id: '$playlistId::$rawId',
            rawId: rawId,
            playlistId: playlistId,
            onDemand: onDemand,
            name: _pendingName!,
            group: (groupTitle != null && groupTitle.isNotEmpty)
                ? _groupTitles.putIfAbsent(groupTitle, () => groupTitle)
                : 'Uncategorized',
            url: line,
            logoUrl: _attrs['tvg-logo'],
            subtitleUrl: _pendingSubtitleUrl,
            playlistHeaders: _entryHeaders(),
            catchupDays: catchup.days,
            catchupKind: catchup.kind,
            catchupSource: catchup.source,
            // Dispatcharr's and most playlist tools' channel number.
            number: onDemand ? null : Channel.numberFrom(_attrs['tvg-chno']));
        if (keep) channels.add(entry);
      }
      _pendingName = null;
      _attrs = {};
      _pendingSubtitleUrl = null;
      _kodiProps = null;
      _streamHeaders = null;
      return entry;
    }
    return null;
  }

  /// `http-user-agent="…"`, `http-referrer=…`, `http-origin=…`,
  /// `http-cookie=…` (VLC's options; TiviMate and OTT Navigator read them
  /// as the stream's headers). Other VLC options are ignored.
  void _noteVlcOption(String option) {
    final at = option.indexOf('=');
    if (at <= 0) return;
    final name = switch (option.substring(0, at).trim().toLowerCase()) {
      'http-user-agent' => 'User-Agent',
      'http-referrer' || 'http-referer' => 'Referer',
      'http-origin' => 'Origin',
      'http-cookie' => 'Cookie',
      _ => null,
    };
    if (name == null) return;
    final value = _unquote(option.substring(at + 1));
    if (value.isNotEmpty) (_streamHeaders ??= {})[name] = value;
  }

  /// `inputstream.adaptive.<name>=<value>`: DRM ([StreamDrm.fromKodiProps])
  /// and `stream_headers` / `manifest_headers` / `common_headers`
  /// (`Name=value&…`, values URL-encoded).
  void _noteKodiProp(String prop) {
    final at = prop.indexOf('=');
    if (at <= 0) return;
    var name = prop.substring(0, at).trim().toLowerCase();
    const prefix = 'inputstream.adaptive.';
    if (!name.startsWith(prefix)) return;
    name = name.substring(prefix.length);
    final value = prop.substring(at + 1).trim();
    if (name.endsWith('_headers')) {
      final headers = StreamDrm.parseHeaderQuery(value);
      for (final e in headers.entries) {
        (_streamHeaders ??= {})[_headerName(e.key)] = e.value;
      }
      return;
    }
    (_kodiProps ??= {})[name] = value;
  }

  /// `#EXTHTTP:{"User-Agent":"…","Referer":"…","cookie":"…"}`.
  void _noteHttpJson(String raw) {
    Object? json;
    try {
      json = jsonDecode(raw.trim());
    } catch (_) {
      return;
    }
    if (json is! Map) return;
    for (final e in json.entries) {
      final value = e.value;
      if (value is! String || value.isEmpty) continue;
      (_streamHeaders ??= {})[_headerName('${e.key}')] = value;
    }
  }

  /// The usual names in their usual spelling: the Android player reads the
  /// user agent only from `User-Agent`.
  static String _headerName(String name) => switch (name.trim().toLowerCase()) {
        'user-agent' || 'useragent' => 'User-Agent',
        'referer' || 'referrer' => 'Referer',
        'origin' => 'Origin',
        'cookie' => 'Cookie',
        _ => name.trim(),
      };

  static String _unquote(String value) {
    var v = value.trim();
    if (v.length >= 2 &&
        ((v.startsWith('"') && v.endsWith('"')) ||
            (v.startsWith("'") && v.endsWith("'")))) {
      v = v.substring(1, v.length - 1).trim();
    }
    return v;
  }

  /// The finished entry's headers, with its DRM under
  /// [StreamDrm.headerKey]; const {} for the usual entry without any.
  Map<String, String> _entryHeaders() {
    final props = _kodiProps;
    final drm = props == null ? null : StreamDrm.fromKodiProps(props);
    final format = StreamDrm.formatFromManifestType(props?['manifest_type']);
    final headers = _streamHeaders;
    if (drm == null && format == null) return headers ?? const {};
    return {
      ...?headers,
      if (drm != null) StreamDrm.headerKey: drm.encode(),
      if (format != null) StreamDrm.formatKey: format,
    };
  }
}
