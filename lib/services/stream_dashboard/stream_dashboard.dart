// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:video_player_hdr/video_player_hdr.dart';

import '../../l10n/l10n.dart';
import '../../models/channel.dart';
import '../../widgets/data_pool_overlay.dart';
import '../connection_check.dart';
import '../phone_pairing_service.dart' show privateLanIpv4;
import '../stream_meter.dart';
import '../subtitle_tracks.dart';
import 'stream_compare.dart';
import 'stream_history.dart';

/// One player the dashboard follows: the main one or a Multiview screen.
class DashboardPlayer {
  const DashboardPlayer(
      {required this.key,
      required this.channel,
      required this.controller,
      this.playlistName});
  final String key;
  final Channel channel;
  final VideoPlayerHdrController controller;
  final String? playlistName;
}

/// The stream dashboard on the phone (owner, 2026-12-19: "scan the code on
/// our phone and access a data dashboard ... only see the current stream
/// that is playing"). Android first.
///
/// - The TV serves a page on the Wi-Fi ([start]): a QR with a token in the
///   URL fragment (never sent to a server, never the relay), the page asks
///   `/api/state` once a second with it and draws the charts itself.
/// - While a phone looks (a request in the last [_watchingFor]) or the Data
///   pool overlay is on ([overlayOn]), every second the players' StatsBridge
///   numbers go into a 60-minute ring per player ([StreamHistory]), in
///   memory only: nothing on disk, nothing synced. Otherwise nothing runs.
/// - Shown: the channel's and playlist's names, never an address or login.
class StreamDashboard extends ChangeNotifier {
  StreamDashboard._();
  static final instance = StreamDashboard._();

  /// Android only (StatsBridge); mpv's numbers are another reader (notes).
  static bool get supported =>
      debugSupported ?? defaultTargetPlatform == TargetPlatform.android;
  @visibleForTesting
  static bool? debugSupported;

  // ---------------------------------------------------------------- players

  /// The main player, set by the app root.
  DashboardPlayer? Function() mainPlayer = () => null;

  /// Multiview's screens while it is open (MultiviewScreen sets / clears).
  List<DashboardPlayer> Function() tiles = () => const [];

  /// Settings > Advanced > Data pool overlay on: keep the ring filling so a
  /// phone opened later has the last hour.
  bool Function() overlayOn = () => false;

  /// The StatsBridge reading for a player id (tests stand in).
  Future<Map<Object?, Object?>?> Function(int playerId) readStats = _readStats;

  static const _stats = MethodChannel('vespertv/stats');

  static Future<Map<Object?, Object?>?> _readStats(int id) async {
    try {
      return await _stats
          .invokeMapMethod<Object?, Object?>('getStats', {'playerId': id});
    } catch (_) {
      return null;
    }
  }

  final Map<String, _Followed> _followed = {};

  /// The history of a player key ('main', 'tile1'...), for tests.
  @visibleForTesting
  StreamHistory? historyOf(String key) => _followed[key]?.history;

  /// Sources picked in Stream sources, by their address's hash (never the
  /// address): the row's words for the Compare tab ("Source 2 · FHD").
  final Map<int, String> _picked = {};

  /// A pick in the Stream sources drawer ([index] = its row, [quality] = what
  /// the row showed). Kept only while the dashboard collects.
  void notePicked(Channel source, {required int index, String? quality}) {
    if (!collecting) return;
    if (_picked.length > 50) _picked.clear();
    _picked[source.url.hashCode] = [
      tr('Source {n}', {'n': '${index + 1}'}),
      if (quality != null && quality.isNotEmpty) quality,
    ].join(' · ');
  }

  @visibleForTesting
  StreamCompare? compareOf(String key) => _followed[key]?.compare;

  /// Something worth a mark on the main player's timeline (LiveFreezeGuard,
  /// a restart loop, a source switch). Kept only while collecting.
  void note(StreamEventKind kind, String text, {String key = 'main'}) {
    if (!collecting) return;
    final f = _followed[key];
    f?.history.note(StreamEvent(_now(), kind, text));
    // A server source switch (Tuliprox): a new source of the same channel
    // on the Compare tab from here on.
    if (kind == StreamEventKind.source && text.isNotEmpty) {
      f?.serverSource = text;
    }
  }

  // ---------------------------------------------------------------- collect

  int Function() now = () => DateTime.now().millisecondsSinceEpoch;
  int _now() => now();

  /// A phone asked within this: it is looking.
  static const _watchingFor = Duration(seconds: 30);
  int _lastAskMs = -1;

  bool get watching =>
      _server != null &&
      _lastAskMs >= 0 &&
      _now() - _lastAskMs < _watchingFor.inMilliseconds;

  bool get collecting => supported && (watching || overlayOn());

  Timer? _tick;

  /// Starts the per-second reading if anything needs it (the overlay went
  /// on, a phone asked); it stops by itself when nothing does.
  void ensureCollecting() {
    if (!collecting || _tick != null) return;
    _tick =
        Timer.periodic(const Duration(seconds: 1), (_) => unawaited(tick()));
  }

  /// One reading of every player (public for tests).
  Future<void> tick() async {
    if (!collecting) {
      _tick?.cancel();
      _tick = null;
      return;
    }
    final players = [
      if (mainPlayer() case final p?) p,
      ...tiles(),
    ];
    final seen = <String>{};
    for (final p in players) {
      seen.add(p.key);
      final f = _followed.putIfAbsent(p.key, _Followed.new);
      await f.read(this, p);
    }
    // A Multiview screen that closed keeps its last hour until Multiview
    // closes; then only the main one is kept.
    if (tiles().isEmpty) {
      _followed.removeWhere((k, _) => k != 'main' && !seen.contains(k));
    }
    if (watching) unawaited(_askConnections());
  }

  // ------------------------------------------------- connections in use

  ({int active, int? max})? _connections;
  int _connectionsAtMs = -1;

  Future<void> _askConnections() async {
    final main = mainPlayer();
    if (main == null || main.channel.playlistId.isEmpty) return;
    if (_connectionsAtMs >= 0 && _now() - _connectionsAtMs < 60000) return;
    _connectionsAtMs = _now();
    try {
      _connections =
          await ConnectionCheck.instance.inUse(main.channel.playlistId);
    } catch (_) {}
  }

  // ---------------------------------------------------------------- server

  HttpServer? _server;
  String? _address;
  String token = '';
  String? _html;
  Timer? _idleStop;

  /// Stops after this long without a phone asking (a QR left open).
  static const idleStop = Duration(minutes: 15);

  bool get running => _server != null;

  /// The QR's target: `http://10.0.0.64:8800/#<token>`.
  String? get qrUrl => _address == null ? null : '$_address/#$token';
  String? get address => _address;

  Future<void> start() async {
    if (!supported || _server != null) return;
    _html ??= await rootBundle.loadString('assets/dashboard/dashboard.html');
    token = _newToken();
    final ip = await privateLanIpv4();
    HttpServer? server;
    for (var port = 8800; port < 8810 && server == null; port++) {
      try {
        server = await HttpServer.bind(InternetAddress.anyIPv4, port);
      } catch (_) {}
    }
    server ??= await HttpServer.bind(InternetAddress.anyIPv4, 0);
    server.autoCompress = true;
    _server = server;
    _address = 'http://${ip?.address ?? '127.0.0.1'}:${server.port}';
    server.listen(_handle, onError: (Object e) {
      debugPrint('StreamDashboard: server error $e');
    });
    _armIdleStop();
    debugPrint('StreamDashboard: open on the Wi-Fi, port ${server.port}');
    notifyListeners();
  }

  Future<void> stop() async {
    final s = _server;
    _server = null;
    _address = null;
    _idleStop?.cancel();
    _lastAskMs = -1;
    await s?.close(force: true);
    // Compare lives as long as the dashboard (the overlay keeps only the
    // charts' hour).
    _picked.clear();
    for (final f in _followed.values) {
      f.compare.clear();
      f.current = null;
    }
    if (!overlayOn()) _followed.clear();
    notifyListeners();
  }

  void _armIdleStop() {
    _idleStop?.cancel();
    _idleStop = Timer(idleStop, () => unawaited(stop()));
  }

  static String _newToken() {
    final r = Random.secure();
    return List.generate(
        16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  }

  /// The page with the TV's words and language in it (JSON in a script:
  /// `</` written as `<\/` so a word can never end the script).
  static String page(String html) {
    String js(Object v) => jsonEncode(v).replaceAll('</', '<\\/');
    return html
        .replaceFirst('/*DASH_WORDS*/{}', js(words()))
        .replaceFirst("/*DASH_LANG*/'en'", js(L10n.code));
  }

  /// The page's words, in the TV's language.
  static Map<String, String> words() => {
        'title': tr('Stream dashboard'),
        'download': tr('Download speed'),
        'needs': tr('Bitrate'),
        'bitrate': tr('Bitrate'),
        'now': tr('Now'),
        'average': tr('Average'),
        'lowest': tr('Lowest'),
        'highest': tr('Highest'),
        'declared': tr('Declared bitrate'),
        'src.m': tr('(measured)'),
        'src.f': tr('(file average)'),
        'src.d': tr('(declared)'),
        'bpp': tr('Bits per pixel'),
        'bppHint': tr(
            'Data per pixel per frame: higher = less compressed. Compare it between copies with the same frame rate, or read it with fps.'),
        'copy': tr('Copy {n}'),
        'tab.live': tr('Live charts'),
        'tab.compare': tr('Compare'),
        'compareEmpty': tr(
            'Switch to another source of this channel to compare them here.'),
        'playing': tr('Playing'),
        'playedFor': tr('Played for {time}'),
        'waitAny': tr('Longest wait for data'),
        'buffer': tr('Buffered'),
        'delivery': tr('Delivery vs real time'),
        'wait': tr('Longest wait for data (60 s)'),
        'rebuffers': tr('Rebuffers'),
        'reconnects': tr('Reconnects'),
        'dropped': tr('Dropped frames'),
        'connections': tr('Connections in use'),
        'picture': tr('Picture'),
        'audio': tr('Audio'),
        'events': tr('What happened'),
        'none': tr('Nothing yet.'),
        'waiting': tr('Waiting for the TV…'),
        'gone': tr('The TV stopped the dashboard. Open it again on the TV.'),
        'nothing': tr('Nothing is playing on the TV.'),
        'minutes': tr('{n} min'),
        'player': tr('Screen'),
        'main': tr('Full screen'),
        'k.channel': tr('Channel'),
        'k.rebuffer': tr('Rebuffer'),
        'k.reconnect': tr('Reconnect'),
        'k.splice': tr('Source switch in the stream'),
        'k.jump': tr('Time jump'),
        'k.freeze': tr('Frozen picture'),
        'k.restart': tr('Restart loop'),
        'k.source': tr('Source switch'),
        'k.picture': tr('Picture changed'),
      };

  Future<void> _handle(HttpRequest req) async {
    final res = req.response;
    res.headers
      ..set('Cache-Control', 'no-store')
      ..set('Referrer-Policy', 'no-referrer')
      ..set('X-Content-Type-Options', 'nosniff')
      ..set('X-Frame-Options', 'DENY');
    try {
      final path = req.uri.path;
      if (path == '/' && req.method == 'GET') {
        res.headers.contentType = ContentType.html;
        res.write(page(_html ?? ''));
        return;
      }
      if (path != '/api/state' || req.method != 'GET') {
        res.statusCode = HttpStatus.notFound;
        return;
      }
      if (req.headers.value('x-dash-token') != token || token.isEmpty) {
        res.statusCode = HttpStatus.unauthorized;
        return;
      }
      final first = !watching;
      _lastAskMs = _now();
      _armIdleStop();
      if (first) ensureCollecting();
      final since = int.tryParse(req.uri.queryParameters['since'] ?? '') ?? 0;
      final key = req.uri.queryParameters['player'] ?? 'main';
      res.headers.contentType = ContentType.json;
      res.write(jsonEncode(state(key, since)));
    } catch (e) {
      debugPrint('StreamDashboard: request failed: $e');
      res.statusCode = HttpStatus.badRequest;
    } finally {
      await res.close();
    }
  }

  /// `/api/state`: the players, then [key]'s info, samples and events
  /// after [sinceMs].
  Map<String, Object?> state(String key, int sinceMs) {
    final players = [
      if (mainPlayer() case final p?) p,
      ...tiles(),
    ];
    final f = _followed[key];
    final p = players.where((p) => p.key == key).firstOrNull;
    final conns = _connections;
    return {
      'now': _now(),
      'players': [
        for (final p in players) {'key': p.key, 'label': p.channel.name},
      ],
      if (p != null)
        'player': {
          'key': p.key,
          'channel': p.channel.name,
          if (p.playlistName != null) 'playlist': p.playlistName,
          'live': p.channel.isLive,
          if (f?.picture != null) 'picture': f!.picture,
          if (f?.audio != null) 'audio': f!.audio,
          if (key == 'main' && conns != null)
            'connections': {'active': conns.active, 'max': conns.max},
          if (f != null) 'waitMs': f.history.longestWaitMs(),
        },
      'samples': [
        for (final s in f?.history.samplesSince(sinceMs) ?? const []) s.toJson()
      ],
      'events': [
        for (final e in f?.history.eventsSince(sinceMs) ?? const []) e.toJson()
      ],
      'compare': f == null || p == null
          ? const []
          : f.compare.toJson(playing: f.current),
    };
  }

  @visibleForTesting
  Future<void> debugReset() async {
    await stop();
    _tick?.cancel();
    _tick = null;
    _followed.clear();
    _connections = null;
    _connectionsAtMs = -1;
    mainPlayer = () => null;
    tiles = () => const [];
    overlayOn = () => false;
    readStats = _readStats;
    now = () => DateTime.now().millisecondsSinceEpoch;
  }

  @visibleForTesting
  void debugAsked() => _lastAskMs = _now();
}

/// One player's reading state.
class _Followed {
  final history = StreamHistory();
  final meter = StreamMeter();
  final compare = StreamCompare();

  /// The source playing now on the Compare tab, and the server's own
  /// source name after a switch inside the stream ([StreamDashboard.note]).
  SourceSummary? current;
  String? serverSource;
  String? _sourceSig;
  int? _lastAt;
  int? _prevDropped;
  int? _prevRendered, _prevRenderedAt;
  double? _fpsEma;

  /// Frames per second from the player's rendered-frames counter, for a
  /// stream that says nothing (no declared rate, no timestamps read: owner's
  /// TVA Sports on box 1366): frames shown per second while it plays,
  /// smoothed over ~5 s, snapped to a usual rate when close (25 / 29.97 /
  /// 30 / 50 / 59.94 / 60...).
  double? _countFps(int at, int? rendered, bool playing) {
    final was = _prevRendered, wasAt = _prevRenderedAt;
    _prevRendered = rendered;
    _prevRenderedAt = at;
    if (rendered == null || was == null || wasAt == null) return _shownFps;
    final dt = at - wasAt, frames = rendered - was;
    if (!playing || dt <= 0 || dt > 5000 || frames <= 0) return _shownFps;
    final rate = frames * 1000 / dt;
    if (rate > 240) return _shownFps;
    final a = 1 - exp(-dt / 5000);
    _fpsEma = _fpsEma == null ? rate : _fpsEma! + a * (rate - _fpsEma!);
    return _shownFps;
  }

  double? get _shownFps {
    final f = _fpsEma;
    if (f == null) return null;
    for (final usual in const [23.976, 24, 25, 29.97, 30, 50, 59.94, 60]) {
      if ((f - usual).abs() <= usual * 0.03) return usual.toDouble();
    }
    return double.parse(f.toStringAsFixed(1));
  }

  int? _playerId;
  String? _channelId;
  int? _bytes;
  Map<String, int> _counters = {};
  Map<String, Object?>? picture;
  Map<String, Object?>? audio;
  String? _pictureSig;

  Future<void> read(StreamDashboard d, DashboardPlayer p) async {
    final id = SubtitleTracks.playerIdOf(p.controller);
    final at = d._now();
    if (p.channel.id != _channelId) {
      _channelId = p.channel.id;
      history.note(StreamEvent(at, StreamEventKind.channel, p.channel.name));
    }
    // Another copy / another address of it (a Sources pick, a Dispatcharr
    // or Tuliprox split): the server's name from before is gone.
    final srcSig = '${p.channel.id}|${p.channel.url.hashCode}';
    if (srcSig != _sourceSig) {
      _sourceSig = srcSig;
      serverSource = null;
    }
    if (id != _playerId) {
      _playerId = id;
      meter.reset();
      _bytes = null;
      _counters = {};
      _pictureSig = null;
      _prevDropped = null;
      _prevRendered = null;
      _prevRenderedAt = null;
      _fpsEma = null;
    }
    final m = await d.readStats(id);
    if (m == null) return;
    final reading = AndroidDataPoolOverlay.read(meter, m, p.controller.value,
        onDemand: !p.channel.isLive,
        fileSizeBytes: p.channel.mediaFileInfo?.sizeBytes);
    int? n(String k) => (m[k] as num?)?.toInt();
    final bytes = n('bytes');
    final delta = bytes == null || _bytes == null ? 0 : max(0, bytes - _bytes!);
    _bytes = bytes ?? _bytes;
    // Counters -> marks (each rise once).
    void rose(String k, StreamEventKind kind, String Function(int by) text) {
      final v = n(k);
      if (v == null) return;
      final was = _counters[k];
      _counters[k] = v;
      if (was != null && v > was) {
        history.note(StreamEvent(at, kind, text(v - was)));
      }
    }

    final before = Map.of(_counters);
    int by(String k) {
      final v = n(k), was = before[k];
      if (v == null || was == null) return 0;
      return v >= was ? v - was : v;
    }

    final rbmWas = _counters['rebufferMs'];
    rose('rebuffers', StreamEventKind.rebuffer, (by) {
      final ms = (n('rebufferMs') ?? 0) - (rbmWas ?? 0);
      return ms > 0 ? '${(ms / 1000).toStringAsFixed(1)} s' : '';
    });
    if (n('rebufferMs') case final v?) _counters['rebufferMs'] = v;
    rose('reconnects', StreamEventKind.reconnect,
        (_) => (m['lastReconnect'] as String?) ?? '');
    rose('loadErrors', StreamEventKind.reconnect,
        (_) => (m['lastLoadError'] as String?) ?? '');
    rose('tsSplices', StreamEventKind.splice, (by) => '$by');
    rose('tsJumps', StreamEventKind.jump, (by) => '$by');
    // The picture: a mark when it changes (after the first reading).
    final w = n('width'), h = n('height');
    double? known(String k) => switch ((m[k] as num?)?.toDouble()) {
          final v? when v > 0 => v,
          _ => null,
        };
    final value = p.controller.value;
    final counted =
        _countFps(at, n('rendered'), value.isPlaying && !value.isBuffering);
    final fps = known('frameRate') ?? known('ptsFps') ?? counted;
    final codec = DataPoolOverlay.videoCodec(
        m['codecs'] as String?, m['mime'] as String?);
    final hdr = (m['streamHdr'] as String?) ?? (m['decoderHdr'] as String?);
    picture = {
      if (w != null && h != null && w > 0) 'size': '$w×$h',
      if (fps != null && fps > 0)
        'fps': fps.toStringAsFixed(fps == fps.roundToDouble() ? 0 : 2),
      if (codec != null) 'codec': codec,
      if (hdr != null) 'hdr': hdr,
      if (n('dropped') != null) 'dropped': n('dropped'),
      if (n('rendered') != null) 'rendered': n('rendered'),
    };
    final sig = '${picture!['size']}|${picture!['fps']}|$codec|$hdr';
    if (_pictureSig != null && sig != _pictureSig && w != null && w > 0) {
      history.note(StreamEvent(
          at,
          StreamEventKind.picture,
          [
            picture!['size'],
            picture!['fps'] == null ? null : '${picture!['fps']} fps',
            codec,
            hdr
          ].whereType<String>().join(' · ')));
    }
    if (w != null && w > 0) _pictureSig = sig;
    audio = reading.audio == null ? null : {'text': reading.audio};
    final need = reading.needBps;
    final declared = n('bitrate');
    final bpp = need != null &&
            w != null &&
            h != null &&
            fps != null &&
            w > 0 &&
            h > 0 &&
            fps > 0
        ? need / (w * h * fps)
        : null;
    history.add(StreamSample(
      atMs: at,
      downloadBps: reading.downloadBps,
      averageBps: reading.averageBps,
      needBps: need,
      needSource: switch (reading.needSource) {
        StreamNeedSource.measured => 'm',
        StreamNeedSource.file => 'f',
        StreamNeedSource.declared => 'd',
        null => null,
      },
      declaredBps:
          declared != null && declared > 0 ? declared.toDouble() : null,
      bitsPerPixel: bpp,
      bufferedMs: reading.bufferedMs,
      bytes: delta,
      dropped: reading.dropped,
      rebuffers: reading.rebuffers,
      rebufferMs: reading.rebufferMs,
      reconnects: reading.reconnects,
      connections: reading.connections,
    ));
    // Compare: this second goes to the source playing.
    final droppedNow = n('dropped');
    final droppedBy = droppedNow == null || _prevDropped == null
        ? 0
        : (droppedNow >= _prevDropped!
            ? droppedNow - _prevDropped!
            : droppedNow);
    _prevDropped = droppedNow ?? _prevDropped;
    final server = serverSource;
    final src = compare.sourceFor(
      channelName: p.channel.name,
      sourceKey: '$srcSig|${server ?? ''}',
      label: server == null ? p.channel.name : '${p.channel.name} · $server',
      playlist: p.playlistName,
      group: p.channel.group,
      picked: d._picked[p.channel.url.hashCode],
      atMs: at,
    );
    final since =
        _lastAt == null || !identical(src, current) ? 0 : at - _lastAt!;
    current = src;
    _lastAt = at;
    src.add(
      atMs: at,
      sinceMs: since,
      bitrate: need,
      download: reading.downloadBps,
      bitsPerPixel: bpp,
      bytes: delta,
      rebuffersBy: by('rebuffers'),
      rebufferMsBy: by('rebufferMs'),
      reconnectsBy: by('reconnects') + by('loadErrors'),
      droppedBy: droppedBy,
      picture: picture,
      audio: reading.audio,
    );
  }
}
