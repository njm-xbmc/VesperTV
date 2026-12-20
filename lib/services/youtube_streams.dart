import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'sports_helper.dart' show VpnHelperMusicClient;
import '../l10n/l10n.dart';
import '../utils/app_store.dart';
import '../utils/desktop_platform.dart';

/// A YouTube trailer as files our own player can open.
@immutable
class YouTubeTrailerStream {
  const YouTubeTrailerStream({this.hls, this.muxed, this.muxedHeight = 0});

  /// HLS playlist with picture and sound, up to 1080p (Vision Pro client).
  final Uri? hls;

  /// One mp4 with picture and sound, usually 360p (Android client).
  final Uri? muxed;
  final int muxedHeight;

  /// A full-screen trailer (title pages): the HD playlist first.
  Uri? get large => hls ?? muxed;

  /// A small card: the single file starts at once and is plenty for it.
  Uri? get small => muxed ?? hls;
}

/// A song's sound for V-Musik ([YouTubeStreams.resolveAudio]): YouTube's
/// audio-only HLS rendition (AAC ~128 kbit/s in 7 s `.ts` pieces).
///
/// Not the single audio files (itag 140 / 251) the Android and iPhone
/// clients list: since 2025 googlevideo serves only their first ~1-2 MB
/// without a token YouTube's own apps make (measured 2026-12-04: 206 up to
/// byte 1,050,000, then 403), a minute of a song. The Vision Pro client's HLS
/// pieces all answer, to the last one (trailers play the same way).
@immutable
class MusicAudioStream {
  const MusicAudioStream({
    required this.playlist,
    required this.until,
    this.gainDb = 0,
    this.duration,
    this.saverPlaylist,
  });

  /// The audio-only media playlist.
  final Uri playlist;

  /// V-Musik settings > Sound > Audio quality > Data saver: the HE-AAC
  /// rendition (group 233, ~50 kbit/s against ~130: pieces 38 % the size,
  /// measured 2026-12-05), when the master lists it.
  final Uri? saverPlaylist;

  /// When YouTube's links stop answering (~6 h): ask again after.
  final DateTime until;

  /// Loudness levelling: how many dB to turn this song down to YouTube's
  /// target (-14 LKFS), never up (YouTube Music does the same).
  final double gainDb;

  final Duration? duration;

  /// [gainDb] as a player volume (0-1).
  double get volume => math.pow(10, gainDb / 20).toDouble().clamp(0.05, 1.0);

  /// What to play: Data saver's rendition when asked for and listed, else
  /// [playlist]. Picked when a song opens, so a kept lookup serves both.
  Uri playlistFor({required bool saver}) =>
      saver ? (saverPlaylist ?? playlist) : playlist;
}

/// The audio-only rendition of a YouTube HLS master playlist: group 234 (AAC
/// 128k) first, then any but 233 (HE-AAC 48k), then 233. Relative links are
/// read against [base].
@visibleForTesting
({Uri playlist, double? loudness})? audioRenditionOf(String master, Uri base) {
  final renditions = <({String group, Uri uri, double? loudness})>[];
  for (final line in const LineSplitter().convert(master)) {
    if (!line.startsWith('#EXT-X-MEDIA:')) continue;
    final attrs = <String, String>{
      for (final m in RegExp(r'([A-Z0-9-]+)=("[^"]*"|[^,]*)')
          .allMatches(line.substring('#EXT-X-MEDIA:'.length)))
        m.group(1)!: m.group(2)!.replaceAll('"', ''),
    };
    if (attrs['TYPE'] != 'AUDIO') continue;
    final raw = attrs['URI'];
    if (raw == null || raw.isEmpty) continue;
    final uri = base.resolve(raw);
    if (uri.scheme != 'https') continue;
    renditions.add((
      group: attrs['GROUP-ID'] ?? '',
      uri: uri,
      loudness: double.tryParse(attrs['YT-EXT-ABSOLUTE-LOUDNESS'] ?? ''),
    ));
  }
  if (renditions.isEmpty) return null;
  int rank(String group) => switch (group) { '234' => 0, '233' => 2, _ => 1 };
  renditions.sort((a, b) => rank(a.group).compareTo(rank(b.group)));
  return (playlist: renditions.first.uri, loudness: renditions.first.loudness);
}

/// Data saver's rendition of a YouTube HLS master playlist: the audio-only
/// group 233 (HE-AAC, `mp4a.40.5`, ~50 kbit/s), or null when it isn't
/// listed (then the song plays [audioRenditionOf]'s). Every master checked on
/// 2026-12-05 listed exactly 233 and 234.
@visibleForTesting
Uri? audioSaverRenditionOf(String master, Uri base) {
  for (final line in const LineSplitter().convert(master)) {
    if (!line.startsWith('#EXT-X-MEDIA:') ||
        !line.contains('TYPE=AUDIO') ||
        !line.contains('GROUP-ID="233"')) {
      continue;
    }
    final raw = RegExp(r'URI="([^"]*)"').firstMatch(line)?.group(1);
    if (raw == null || raw.isEmpty) continue;
    final uri = base.resolve(raw);
    if (uri.scheme == 'https') return uri;
  }
  return null;
}

/// How many dB to turn a song down: YouTube's target minus its measured
/// loudness, never above 0 (quiet songs stay as they are).
@visibleForTesting
double loudnessGainDb(Map? audioConfig, {double? fallbackLoudness}) {
  num? read(Object? v) => v is num ? v : num.tryParse('${v ?? ''}');
  final loudness = read(audioConfig?['perceptualLoudnessDb']) ??
      read(audioConfig?['trackAbsoluteLoudnessLkfs']) ??
      fallbackLoudness;
  if (loudness == null) return 0;
  final target = read(audioConfig?['loudnessTargetLkfs']) ?? -14;
  return math.min(0, target - loudness).toDouble();
}

/// Plays YouTube trailers in our own player instead of YouTube's web
/// player, which took 6-7 s to start on the Homatics (owner, 2026-11-26,
/// measured; "1 but not muted"). Asks YouTube's player API the way YouTube's
/// own apps do and hands back the trailer's file addresses. Adapted from
/// ARVIO's InAppYouTubeExtractor (Apache-2.0, github.com/ProdigyV21/ARVIO).
///
/// No API key: the player API answers without one. The Vision Pro client
/// needs YouTube's anonymous visitor id, read from `sw.js_data` and kept
/// an hour. This goes against YouTube's terms and breaks when YouTube
/// changes its apps: callers fall back to the official embed when it
/// returns null. Never on App Store builds or Apple TV ([supported]).
class YouTubeStreams {
  YouTubeStreams({http.Client? client, DateTime Function()? now})
      // The VPN helper (Android, when installed) for the player API: the
      // bot check refuses most VPN addresses.
      : _client = client ?? VpnHelperMusicClient(http.Client()),
        _now = now ?? DateTime.now;

  static final instance = YouTubeStreams();

  /// Android and computers only (owner: keep it out of the Apple builds).
  static bool get supported => !appStoreBuild && !isAppleTv;

  final http.Client _client;
  final DateTime Function() _now;
  final _cache = <String, ({DateTime until, YouTubeTrailerStream? stream})>{};
  final _pending = <String, Future<YouTubeTrailerStream?>>{};

  /// A card's file ([resolveSmall]) while the lookup still runs: the Android
  /// client's single file answers first (~250 ms; Vision Pro's playlist
  /// takes ~600-750 ms on the Homatics).
  final _early = <String, Completer<Uri?>>{};
  String? _visitor;
  DateTime? _visitorUntil;
  Future<String?>? _visitorLoad;

  /// YouTube answered "Sign in to confirm you're not a bot": it has flagged
  /// this connection (a VPN, a data-centre address). LOG-FYXL6N (SHIELD,
  /// 2026-11-26): every client refused every trailer there, while the
  /// owner's PC got them; the VPS's address got the same answers, and no
  /// other client (Quest, TV, web, embedded, YouTube Music) got past it
  /// without signing in. Lookups then pause [_botPause] instead of asking
  /// for every card, and the viewer is told once ([takeBotNotice]).
  bool get botCheck => _botUntil?.isAfter(_now()) ?? false;
  DateTime? _botUntil;
  bool _botSeen = false, _botTold = false;

  /// Short: a viewer who turns the VPN off gets trailers back soon.
  static const _botPause = Duration(minutes: 2);

  /// Refused with "not a bot" for every client is, more often than not, a
  /// STALE visitor id, not a flagged connection (the owner's Homatics,
  /// 2026-12-09: the box's id, kept for hours, was refused for every video
  /// while his phone on the same Wi-Fi played them, and a fresh id from
  /// `sw.js_data` made VISION OS and ANDROID answer for songs and trailers
  /// alike; only a few videos pass without any id). So before a refusal
  /// pauses all of YouTube (trailers and V-Musik) and tells the viewer the
  /// connection was refused, a fresh visitor id is fetched and the video
  /// asked once more ([_refreshVisitor]: at most once per [_refreshGap], one
  /// refresh at a time, shared by the lookups that waited on it). Refusals
  /// are also partly random per request (2026-12-09 from the PC: one fresh
  /// id, 32 requests, one refused on a video that passed right before and
  /// after), so inside the gap the video is asked once more on the same id.
  static const _refreshGap = Duration(minutes: 2);
  DateTime? _visitorRefreshedAt;
  Future<bool>? _refreshing;

  /// True when a lookup that was refused with [used] asks again with a
  /// different visitor id: a fresh one now, or one an earlier lookup already
  /// fetched. False: refreshed lately or YouTube gave no id (the lookup
  /// still asks once more, on the id it has).
  Future<bool> _refreshVisitor(String? used) {
    final running = _refreshing;
    if (running != null) return running;
    if (_visitor != null && _visitor != used) return Future.value(true);
    final at = _visitorRefreshedAt;
    if (at != null && _now().difference(at) < _refreshGap) {
      return Future.value(false);
    }
    _visitorRefreshedAt = _now();
    _visitorUntil = null;
    return _refreshing = () async {
      final fresh = await _visitorId();
      return fresh != null;
    }()
        .whenComplete(() => _refreshing = null);
  }

  /// True once per block (again after a trailer came through in between):
  /// the caller shows [youTubeBotCheckMessage].
  bool takeBotNotice() {
    if (!_botSeen || _botTold) return false;
    _botTold = true;
    return true;
  }

  /// YouTube's reason is the bot check ("Sign in to confirm your age" is
  /// not: that video needs an account anywhere).
  @visibleForTesting
  static bool isBotCheck(String reason) =>
      reason.toLowerCase().contains('not a bot');

  static const _webAgent = 'Mozilla/5.0 (Linux; Android 12; Android TV) '
      'AppleWebKit/537.36 (KHTML, like Gecko) Chrome/133.0.0.0 Safari/537.36';

  /// The clients asked, all at once. Quest (ANDROID_VR) answers "Sign in to
  /// confirm you're not a bot" since 2026-11 and is left out.
  static const _clients = [
    (
      key: 'visionos',
      id: '101',
      version: '1.02',
      agent: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 15_7_3) '
          'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.0 Safari/605.1.15',
      context: <String, Object>{
        'clientName': 'VISIONOS',
        'clientVersion': '1.02',
        'deviceMake': 'Apple',
        'deviceModel': 'RealityDevice17,1',
        'osName': 'visionOS',
        'osVersion': '26.5.23O471',
        'platform': 'MOBILE',
      },
    ),
    (
      key: 'android',
      id: '3',
      version: '20.10.35',
      agent:
          'com.google.android.youtube/20.10.35 (Linux; U; Android 14; en_US) gzip',
      context: <String, Object>{
        'clientName': 'ANDROID',
        'clientVersion': '20.10.35',
        'osName': 'Android',
        'osVersion': '14',
        'platform': 'MOBILE',
        'androidSdkVersion': 34,
      },
    ),
    (
      key: 'ios',
      id: '5',
      version: '20.10.1',
      agent:
          'com.google.ios.youtube/20.10.1 (iPhone16,2; U; CPU iOS 17_4 like Mac OS X)',
      context: <String, Object>{
        'clientName': 'IOS',
        'clientVersion': '20.10.1',
        'deviceModel': 'iPhone16,2',
        'osName': 'iPhone',
        'osVersion': '17.4.0.21E219',
        'platform': 'MOBILE',
      },
    ),
  ];

  /// The trailer's files, or null (no stream, or YouTube refused us).
  /// Answers are kept 20 minutes (links last hours), "none" 2 minutes; one
  /// lookup per video at a time.
  Future<YouTubeTrailerStream?> resolve(String videoId) {
    if (!RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(videoId)) {
      return Future.value();
    }
    final cached = _cache[videoId];
    if (cached != null && cached.until.isAfter(_now())) {
      return Future.value(cached.stream);
    }
    if (botCheck) return Future.value();
    return _pending.putIfAbsent(videoId, () async {
      final watch = Stopwatch()..start();
      final early = _early[videoId] = Completer<Uri?>();
      final outcome = <String>[];
      final reasons = <String>{};
      YouTubeTrailerStream? stream;
      // The id this lookup really asked with (read again for each try: one
      // read before the try could be an id that ran out meanwhile).
      var used = await _visitorId();
      try {
        stream = await _resolve(videoId, used, early, outcome, reasons)
            .timeout(const Duration(seconds: 8));
      } catch (_) {
        stream = null;
      }
      if (stream == null && reasons.any(isBotCheck)) {
        // Always one more try (see [_refreshGap]): on a fresh id when
        // allowed, else on the same one.
        final fresh = await _refreshVisitor(used);
        reasons.clear();
        outcome.add(fresh ? 'new visitor id' : 'again');
        used = await _visitorId();
        try {
          stream = await _resolve(videoId, used, early, outcome, reasons)
              .timeout(const Duration(seconds: 8));
        } catch (_) {
          stream = null;
        }
        if (stream != null) {
          debugPrint(fresh
              ? 'YouTube: visitor id refreshed after a bot check'
              : 'YouTube: asked again after a bot check');
        }
      }
      final bot = stream == null && reasons.any(isBotCheck);
      _noteBotCheck(refused: bot, answered: stream != null);
      if (!early.isCompleted) early.complete(stream?.small);
      _early.remove(videoId);
      if (_cache.length >= 64) _cache.remove(_cache.keys.first);
      // A bot refusal isn't "this video has no stream": never kept as one
      // (the [botCheck] pause gates a really blocked connection).
      if (bot) {
        _cache.remove(videoId);
      } else {
        _cache[videoId] = (
          until:
              _now().add(stream == null ? const Duration(minutes: 2) : _keep),
          stream: stream,
        );
      }
      final said = reasons.isEmpty
          ? ''
          : '; YouTube: ${reasons.map((r) => '"$r"').join(', ')}';
      debugPrint(stream == null
          ? 'Trailer: no YouTube stream for $videoId '
              '(${watch.elapsedMilliseconds} ms; ${outcome.join(', ')}$said)'
          : 'Trailer: YouTube stream ${stream.hls != null ? 'hls' : ''}'
              '${stream.hls != null && stream.muxed != null ? '+' : ''}'
              '${stream.muxed != null ? 'mp4 ${stream.muxedHeight}p' : ''} '
              'in ${watch.elapsedMilliseconds} ms (${outcome.join(', ')})');
      if (bot) {
        debugPrint("Trailer: YouTube's bot check refuses this connection "
            '(a VPN?); no trailer lookups for ${_botPause.inMinutes} min');
      }
      return stream;
    }).whenComplete(() => _pending.remove(videoId));
  }

  static const _keep = Duration(minutes: 20);

  /// A small card's file ([YouTubeTrailerStream.small]): the single file as
  /// soon as one client has it, without waiting for the others.
  Future<Uri?> resolveSmall(String videoId) {
    final cached = _cache[videoId];
    if (cached != null && cached.until.isAfter(_now())) {
      return Future.value(cached.stream?.small);
    }
    final full = resolve(videoId);
    return _early[videoId]?.future ?? full.then((s) => s?.small);
  }

  /// A link that failed to play: ask YouTube again next time.
  void forget(String videoId) => _cache.remove(videoId);

  void _noteBotCheck({required bool refused, required bool answered}) {
    if (refused) {
      _botSeen = true;
      _botUntil = _now().add(_botPause);
    } else if (answered) {
      _botSeen = _botTold = false;
      _botUntil = null;
    }
  }

  final _audio = <String, MusicAudioStream?>{};
  final _audioMissUntil = <String, DateTime>{};
  final _audioPending = <String, Future<MusicAudioStream?>>{};

  /// A song's sound (V-Musik), or null: no stream, the song needs an
  /// account, or YouTube's bot check refused this connection ([botCheck]).
  /// Kept until 15 minutes before YouTube's links run out; "none" 2
  /// minutes; one lookup per song at a time.
  Future<MusicAudioStream?> resolveAudio(String videoId) {
    // App Store builds: no V-Musik, and no YouTube player API in the binary.
    if (kAppStoreBinary) return Future.value();
    if (!RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(videoId)) {
      return Future.value();
    }
    final kept = _audio[videoId];
    if (kept != null && kept.until.isAfter(_now())) return Future.value(kept);
    final miss = _audioMissUntil[videoId];
    if (miss != null && miss.isAfter(_now())) return Future.value();
    if (botCheck) return Future.value();
    return _audioPending.putIfAbsent(videoId, () async {
      final watch = Stopwatch()..start();
      var outcome = 'no answer';
      String? reason;
      MusicAudioStream? stream;
      String? used;
      Future<void> attempt() async {
        outcome = 'no answer';
        reason = null;
        stream = null;
        try {
          final client = _clients.firstWhere((c) => c.key == 'visionos');
          used = await _visitorId();
          final answer = await _player(videoId, client, used)
              .timeout(const Duration(seconds: 8));
          outcome = answer.status;
          reason = answer.reason;
          final data = answer.data;
          final master =
              _https((data?['streamingData'] as Map?)?['hlsManifestUrl']);
          if (data != null && master != null) {
            final response = await _client.get(master, headers: {
              'user-agent': client.agent,
            }).timeout(const Duration(seconds: 6));
            outcome = 'master HTTP ${response.statusCode}';
            final text = response.statusCode == 200
                ? utf8.decode(response.bodyBytes)
                : '';
            final rendition =
                text.isEmpty ? null : audioRenditionOf(text, master);
            if (rendition != null) {
              final config = (data['playerConfig'] as Map?)?['audioConfig'];
              final lasts = int.tryParse(
                      '${(data['streamingData'] as Map?)?['expiresInSeconds'] ?? ''}') ??
                  6 * 3600;
              final seconds = int.tryParse(
                  '${(data['videoDetails'] as Map?)?['lengthSeconds'] ?? ''}');
              stream = MusicAudioStream(
                playlist: rendition.playlist,
                saverPlaylist: audioSaverRenditionOf(text, master),
                until:
                    _now().add(Duration(seconds: math.max(600, lasts - 900))),
                gainDb: loudnessGainDb(config is Map ? config : null,
                    fallbackLoudness: rendition.loudness),
                duration: seconds == null || seconds <= 0
                    ? null
                    : Duration(seconds: seconds),
              );
            } else if (response.statusCode == 200) {
              outcome = 'no audio-only rendition';
            }
          }
        } catch (e) {
          outcome = '${e.runtimeType}';
        }
      }

      bool refused() {
        final why = reason;
        return stream == null && why != null && isBotCheck(why);
      }

      await attempt();
      if (refused()) {
        // Always one more try (see [_refreshGap]).
        final fresh = await _refreshVisitor(used);
        await attempt();
        if (stream != null) {
          debugPrint(fresh
              ? 'YouTube: visitor id refreshed after a bot check'
              : 'YouTube: asked again after a bot check');
        }
      }
      final bot = refused();
      _noteBotCheck(refused: bot, answered: stream != null);
      if (_audio.length >= 200) _audio.remove(_audio.keys.first);
      final song = stream;
      if (song == null) {
        // A bot refusal isn't "no audio for this song": the next press asks
        // again (the [botCheck] pause gates a really blocked connection).
        if (!bot) {
          _audioMissUntil[videoId] = _now().add(const Duration(minutes: 2));
        }
      } else {
        _audio[videoId] = song;
        _audioMissUntil.remove(videoId);
      }
      debugPrint(song == null
          ? 'Music: no YouTube audio for $videoId '
              '(${watch.elapsedMilliseconds} ms; $outcome'
              '${reason == null ? '' : '; YouTube: "$reason"'})'
          : 'Music: YouTube audio for $videoId in '
              '${watch.elapsedMilliseconds} ms '
              '(gain ${song.gainDb.toStringAsFixed(1)} dB)');
      return song;
    }).whenComplete(() => _audioPending.remove(videoId));
  }

  /// A song whose links stopped working (403 after hours, a dead piece):
  /// the next [resolveAudio] asks YouTube again.
  void forgetAudio(String videoId) {
    _audio.remove(videoId);
    _audioMissUntil.remove(videoId);
  }

  /// Starts the visitor id lookup early (the first trailer is then one
  /// round trip shorter).
  void warmUp() => unawaited(_visitorId());

  Future<YouTubeTrailerStream?> _resolve(String videoId, String? visitor,
      Completer<Uri?> early, List<String> outcome, Set<String> reasons) async {
    Uri? hls;
    Uri? muxed;
    var muxedHeight = 0;
    await Future.wait([
      for (final c in _clients)
        _player(videoId, c, visitor).then((answer) {
          outcome.add('${c.key} ${answer.status}');
          if (answer.reason case final reason?) reasons.add(reason);
          final streaming = answer.data?['streamingData'];
          if (streaming is! Map) return;
          hls ??= _https(streaming['hlsManifestUrl']);
          for (final f in streaming['formats'] is List
              ? streaming['formats'] as List
              : const []) {
            if (f is! Map) continue;
            final url = _https(f['url']);
            final mime = '${f['mimeType'] ?? ''}';
            final height =
                f['height'] is num ? (f['height'] as num).toInt() : 0;
            // Ciphered formats (no url) need YouTube's player code: skipped.
            if (url == null || !mime.startsWith('video/mp4') || height > 1080) {
              continue;
            }
            if (height > muxedHeight) {
              muxed = url;
              muxedHeight = height;
            }
          }
          if (muxed != null && !early.isCompleted) early.complete(muxed);
        }, onError: (Object e) {
          outcome.add('${c.key} ${e.runtimeType}');
        })
    ]);
    if (hls == null && muxed == null) return null;
    return YouTubeTrailerStream(
        hls: hls, muxed: muxed, muxedHeight: muxedHeight);
  }

  static Uri? _https(Object? raw) {
    if (raw is! String) return null;
    final uri = Uri.tryParse(raw);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
        ? uri
        : null;
  }

  Future<({String status, String? reason, Map? data})> _player(
      String videoId,
      ({
        String key,
        String id,
        String version,
        String agent,
        Map<String, Object> context
      }) client,
      String? visitor) async {
    final response = await _client
        .post(
          Uri.https('www.youtube.com', '/youtubei/v1/player',
              {'prettyPrint': 'false'}),
          headers: {
            'content-type': 'application/json',
            'origin': 'https://www.youtube.com',
            'accept-language': 'en-US,en;q=0.9',
            'x-youtube-client-name': client.id,
            'x-youtube-client-version': client.version,
            'user-agent': client.agent,
            if (visitor != null) 'x-goog-visitor-id': visitor,
          },
          body: jsonEncode({
            'videoId': videoId,
            'contentCheckOk': true,
            'racyCheckOk': true,
            'context': {
              'client': {
                ...client.context,
                'hl': 'en',
                'gl': 'US',
                'userAgent': client.agent,
                if (visitor != null) 'visitorData': visitor,
              }
            },
            'playbackContext': {
              'contentPlaybackContext': {'html5Preference': 'HTML5_PREF_WANTS'}
            },
          }),
        )
        .timeout(const Duration(seconds: 4));
    if (response.statusCode != 200) {
      return (status: 'HTTP ${response.statusCode}', reason: null, data: null);
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map) return (status: 'no answer', reason: null, data: null);
    final playability = data['playabilityStatus'] as Map?;
    final status = '${playability?['status'] ?? 'OK'}';
    final reason = '${playability?['reason'] ?? ''}'.trim();
    return (
      status: status,
      reason: status == 'OK' || reason.isEmpty
          ? null
          : reason.length > 80
              ? reason.substring(0, 80)
              : reason,
      data: status == 'OK' ? data : null,
    );
  }

  /// YouTube's anonymous visitor id (`sw.js_data`, the service worker's
  /// configuration): kept an hour (a box's kept for 6 went bad), retried
  /// after a minute when missing; [_refreshVisitor] asks for a new one.
  Future<String?> _visitorId() {
    final until = _visitorUntil;
    if (until != null && until.isAfter(_now())) return Future.value(_visitor);
    return _visitorLoad ??= () async {
      String? visitor;
      try {
        final response = await _client.get(
            Uri.https('www.youtube.com', '/sw.js_data', {'hl': 'en'}),
            headers: {
              'user-agent': _webAgent,
              'referer': 'https://www.youtube.com/sw.js',
              'accept-language': 'en-US,en;q=0.9',
            }).timeout(const Duration(seconds: 3));
        if (response.statusCode == 200) {
          visitor =
              visitorFromServiceWorkerData(utf8.decode(response.bodyBytes));
        }
      } catch (_) {/* Most clients answer without one. */}
      _visitor = visitor;
      _visitorUntil = _now().add(visitor == null
          ? const Duration(minutes: 1)
          : const Duration(hours: 1));
      return visitor;
    }()
        .whenComplete(() => _visitorLoad = null);
  }

  /// `)]}'` then JSON: the visitor id is [0][2][0][0][13].
  @visibleForTesting
  static String? visitorFromServiceWorkerData(String body) {
    try {
      var text = body.trimLeft();
      if (text.startsWith(")]}'")) text = text.substring(4);
      final root = jsonDecode(text);
      final value = ((((root as List)[0] as List)[2] as List)[0] as List)[0];
      final visitor = (value as List)[13];
      return visitor is String && visitor.isNotEmpty ? visitor : null;
    } catch (_) {
      return null;
    }
  }
}

/// What the viewer reads when YouTube's bot check stopped a trailer
/// ([YouTubeStreams.takeBotNotice]).
String youTubeBotCheckMessage() => tr(
    "YouTube won't play trailers on this connection: it asks to confirm you're not a bot. Using a VPN? Try another server, or turn it off.");
