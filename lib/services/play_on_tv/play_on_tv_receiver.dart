// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../vesper_remote/remote_protocol.dart';
import '../vesper_remote/remote_server.dart';
import 'play_on_tv_protocol.dart';

/// Plays what a message asks for (resolves it in this TV's playlists, the
/// PIN, the player): play_on_tv_host.dart. [via] is 'wifi' or 'sync'.
typedef PlayOnTvHandler = Future<PlayOnTvAnswer>
    Function(PlayOnTvMessage message, {required String via});

/// "Allow <phone> to play on this TV?" on screen: true = Allow, false =
/// Don't allow, null = no answer (nothing is remembered).
typedef PlayOnTvAsk = Future<bool?> Function(String phoneName);

/// A file of the web remote's page ([kWebRemotePagePath]...): its bytes and
/// type, null = none by that name.
typedef WebRemoteFile = Future<({List<int> bytes, ContentType type})?> Function(
    String path);

/// The web remote's page on the TV's own server (WebRemotePage).
const String kWebRemotePagePath = '/remote';

/// Setup through a phone's page (dev-notes/phone-setup.md).
const String kPhoneSetupPagePath = '/setup';

/// The phones allowed on this TV (device-only storage).
abstract interface class PlayOnTvTrust {
  List<PlayOnTvAllowed> load();
  Future<void> save(List<PlayOnTvAllowed> allowed);
}

/// The TV half of Play on TV (play_on_tv_protocol.dart): while VesperTV is
/// open on a TV box, an Apple TV or a computer with Play on TV on, it
///
/// - answers discovery probes on UDP [discoveryPort] (phones on the Wi-Fi),
/// - runs a small HTTP server ([httpPort], any port when taken) for the
///   Wi-Fi messages, and
/// - holds one long-poll on the relay for its own place on the sync (when
///   the sync lives on VesperTV's relay): messages from the sync's phones
///   anywhere.
///
/// [stop] closes all three (the app going to the background): nothing runs
/// while idle but that one poll, no timers.
class PlayOnTvReceiver {
  PlayOnTvReceiver({
    required this.identity,
    required this.name,
    this.kind = 'tv',
    this.features = _noFeatures,
    required this.trust,
    required this.syncAccess,
    this.profileAccesses = _noAccesses,
    this.viewerOnScreen = _anyViewer,
    this.onOtherProfile,
    required this.handler,
    required this.askAllow,
    this.askRemote,
    this.ready = _always,
    this.onNotReady,
    this.askTimeout = const Duration(seconds: 75),
    required this.appHeaders,
    this.discoveryPort = kPlayOnTvDiscoveryPort,
    this.httpPort = kPlayOnTvHttpPort,
    InternetAddress? bindAddress,
    http.Client? client,
    this.log = _print,
  })  : _bind = bindAddress ?? InternetAddress.anyIPv4,
        _client = client ?? http.Client();

  final Future<PlayOnTvIdentity> Function() identity;

  /// This TV's name on the phones ("Homatics Box R 4K Plus"), and 'tv' or
  /// 'computer'.
  final String Function() name;
  final String kind;

  /// What this TV takes now ([kPlayOnTvMusicFeature]); null = send no list
  /// (tests: an older build).
  final List<String>? Function() features;
  final PlayOnTvTrust trust;
  final Future<PlayOnTvSyncAccess?> Function() syncAccess;

  /// The profile syncs this TV listens on ([PlayOnTvSyncAccess.viewer]
  /// set; the app gives the one of the profile on screen): its profiles' own
  /// syncs and profiles shared here from another home. Each gets its own
  /// relay poll beside the household's; a change (another profile) is
  /// picked up at the next poll of any sync, a sync gone ends its poll.
  final Future<List<PlayOnTvSyncAccess>> Function() profileAccesses;

  /// Whether [viewer] is the profile on screen now: what comes through a
  /// profile's own sync plays only for that profile (never switches the
  /// TV's profile, which could leave a Kids profile or skip a PIN).
  final bool Function(String viewer) viewerOnScreen;

  /// A phone asked through [viewer]'s sync while another profile is on
  /// screen (at most one call in 10 s).
  final void Function(String phoneName, String viewer)? onOtherProfile;
  final PlayOnTvHandler handler;
  final PlayOnTvAsk askAllow;

  /// The same question for a Vesper Remote ("Allow <phone> to control
  /// VesperTV on this TV?"); null = [askAllow]'s. The answer goes in the
  /// same allowed list: one permission for both.
  final PlayOnTvAsk? askRemote;

  /// Vesper Remote's sessions on this server ([kRemotePath]); null = no
  /// remote here (set by the app before [start]).
  VesperRemoteServer? remote;

  /// The web remote's page and its files ([kWebRemotePagePath]); null = not
  /// served (set by the app with [remote]).
  WebRemoteFile? webFile;

  /// Whether VesperTV can play now: past the splash, a profile chosen.
  final bool Function() ready;

  /// A phone asked while not [ready] (at most one call in 10 s).
  final void Function(String phoneName)? onNotReady;

  /// The longest a question counts as open, whatever [askAllow] does.
  final Duration askTimeout;
  final Map<String, String> appHeaders;
  final int discoveryPort, httpPort;
  final InternetAddress _bind;
  final http.Client _client;
  final void Function(String line) log;

  static void _print(String line) => debugPrint(line);
  static List<String>? _noFeatures() => const [];
  static bool _always() => true;
  static Future<List<PlayOnTvSyncAccess>> _noAccesses() async => const [];
  static bool _anyViewer(String _) => true;

  RawDatagramSocket? _udp;
  HttpServer? _http;
  bool _running = false;
  int _generation = 0;

  /// Why the relay poll last didn't run (logged once per change).
  String? _relayIdle;

  /// The relay polls running: sync id -> its generation.
  final Map<String, int> _polls = {};

  /// The sync ids being polled now (tests).
  @visibleForTesting
  Set<String> get polling => _polls.keys.toSet();

  /// The HTTP server's port while running (null = not listening).
  int? get port => _http?.port;

  bool get running => _running;

  /// Message ids already handled (the relay path; the Wi-Fi path is
  /// bound to one-time challenges).
  final _seen = <String>[];

  /// Challenges handed out by `hello`: one use, 60 s.
  final _challenges = <String, DateTime>{};

  /// Requests per address in the current minute.
  final _hits = <String, int>{};
  int _hitsMinute = 0;

  /// A phone the viewer said no to, by key: not asked again for 10 min.
  final _blocked = <String, DateTime>{};
  bool _asking = false;
  final _askTimes = <DateTime>[];
  DateTime? _toldNotReady;
  DateTime? _toldOtherProfile;

  Future<void> start() async {
    if (_running) return;
    _running = true;
    final gen = ++_generation;
    HttpServer? server;
    RawDatagramSocket? udp;
    try {
      server = await _bindHttp();
    } catch (e) {
      log('PlayOnTv: Wi-Fi listener failed (${e.runtimeType})');
    }
    try {
      udp = await RawDatagramSocket.bind(_bind, discoveryPort);
    } catch (e) {
      // Taken (another app) or not allowed: the phones still reach this TV
      // through its sync label's address and the relay.
      log('PlayOnTv: discovery port $discoveryPort unavailable '
          '(${e.runtimeType})');
    }
    // Stopped (the app went to the background) while binding: close them.
    if (gen != _generation) {
      udp?.close();
      await server?.close(force: true);
      return;
    }
    _http = server;
    _udp = udp;
    server?.listen((req) => unawaited(_serve(req)), onError: (_) {});
    if (udp != null) _listenUdp(udp);
    log('PlayOnTv: listening (Wi-Fi port ${_http?.port ?? 'none'}, '
        'discovery ${_udp == null ? 'off' : 'on'})');
    unawaited(_relayLoop(gen));
  }

  Future<void> stop() async {
    if (!_running) return;
    _running = false;
    _generation++;
    _udp?.close();
    _udp = null;
    final server = _http;
    _http = null;
    await remote?.closeAll();
    await server?.close(force: true);
    log('PlayOnTv: stopped listening');
  }

  /// The sync changed (linked, stopped, moved): the relay poll follows.
  void syncChanged() {
    if (!_running) return;
    unawaited(_relayLoop(_generation));
  }

  // ------------------------------------------------------------- discovery

  void _listenUdp(RawDatagramSocket socket) {
    var answered = 0, second = 0;
    socket.listen((event) {
      if (event != RawSocketEvent.read) return;
      final d = socket.receive();
      if (d == null || !isLocalAddress(d.address)) return;
      if (!PlayOnTvBeacon.isProbe(d.data)) return;
      // At most 20 answers a second: never a flood source.
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      if (now != second) {
        second = now;
        answered = 0;
      }
      if (++answered > 20) return;
      unawaited(_beacon().then((b) {
        try {
          socket.send(b.encode(), d.address, d.port);
        } catch (_) {}
      }));
      // A socket error (network gone) must not end up uncaught.
    }, onError: (Object _) {});
  }

  Future<PlayOnTvBeacon> _beacon() async {
    final me = await identity();
    final access = await _access();
    return PlayOnTvBeacon(
        id: me.id,
        name: name(),
        kind: kind,
        port: _http?.port ?? 0,
        syncTag: access?.keys.tagFor(me.id) ?? '',
        features: features());
  }

  Future<PlayOnTvSyncAccess?> _access() async {
    try {
      return await syncAccess();
    } catch (_) {
      return null;
    }
  }

  // ------------------------------------------------------------------ Wi-Fi

  Future<HttpServer> _bindHttp() async {
    HttpServer server;
    try {
      server = await HttpServer.bind(_bind, httpPort);
    } on SocketException {
      server = await HttpServer.bind(_bind, 0);
    }
    server.idleTimeout = const Duration(seconds: 10);
    return server;
  }

  Future<void> _serve(HttpRequest req) async {
    final res = req.response;
    res.headers.set('Cache-Control', 'no-store');
    try {
      final from = req.connectionInfo?.remoteAddress;
      if (from == null || !isLocalAddress(from)) {
        return await _reply(res, 403, null);
      }
      if (!_count(from.address)) return await _reply(res, 429, null);
      if (req.uri.path == kRemotePath) {
        final remote = this.remote;
        if (remote == null) return await _reply(res, 404, null);
        // A socket from here on: the server answers it (or the upgrade).
        return await remote.accept(req);
      }
      final path = req.uri.path;
      if (req.method == 'GET' &&
          (path == kWebRemotePagePath ||
              path.startsWith('$kWebRemotePagePath/') ||
              path == kPhoneSetupPagePath ||
              path == '$kPhoneSetupPagePath/')) {
        return await _webRemoteFile(req, path);
      }
      if (req.method == 'GET' && req.uri.path == '/vtv-play/hello') {
        return await _reply(res, 200, await _hello());
      }
      if (req.method == 'POST' && req.uri.path == '/vtv-play/send') {
        final body = await _readBody(req, 32 * 1024);
        if (body == null) return await _reply(res, 413, null);
        final answer = await _lanMessage(body, from.address);
        return await _reply(res, 200, answer.toJson());
      }
      await _reply(res, 404, null);
    } catch (e) {
      log('PlayOnTv: Wi-Fi request failed (${e.runtimeType})');
      try {
        await _reply(res, 500, null);
      } catch (_) {}
    }
  }

  /// The web remote's page, manifest and icon: only with the remote on
  /// this TV (Play on TV's switch: nothing listens while it's off).
  Future<void> _webRemoteFile(HttpRequest req, String path) async {
    final res = req.response;
    final file = remote == null ? null : await webFile?.call(path);
    if (file == null) return _reply(res, 404, null);
    res
      ..statusCode = 200
      ..headers.contentType = file.type
      ..headers.set('X-Content-Type-Options', 'nosniff')
      ..headers.set('X-Frame-Options', 'DENY')
      ..headers.set('Referrer-Policy', 'no-referrer');
    if (file.type.subType == 'html') {
      // Inline script and style only; the socket back to this TV; covers
      // and logos from wherever the TV's playlists have them.
      res.headers.set(
          'Content-Security-Policy',
          "default-src 'none'; script-src 'unsafe-inline'; "
              "style-src 'unsafe-inline'; img-src 'self' http: https: data:; "
              "connect-src 'self' ws:; manifest-src 'self'; "
              "base-uri 'none'; form-action 'none'; frame-ancestors 'none'");
    }
    res.add(file.bytes);
    await res.close();
  }

  // ------------------------------------------------------------ web remote

  /// QR keys shown on the TV, not used by a page yet ([newWebRemote]).
  final _webPending = <String, ({List<int> key, DateTime at})>{};

  /// How long a QR key waits for its page.
  static const webPendingFor = Duration(minutes: 15);

  /// A new key for the web remote's QR code ([WebRemoteKey]). It waits in
  /// memory for [webPendingFor] (a handful at most); the first page that
  /// joins with it makes it an allowed phone.
  WebRemoteKey newWebRemote(String tvId) {
    _dropOldWebKeys();
    while (_webPending.length >= 4) {
      _webPending.remove(_webPending.keys.first);
    }
    final key = WebRemoteKey.create(tvId);
    _webPending[key.keyId] = (key: key.key, at: DateTime.now());
    return key;
  }

  void _dropOldWebKeys() {
    final now = DateTime.now();
    _webPending.removeWhere((_, p) => now.difference(p.at) > webPendingFor);
  }

  /// Forget allowed phones: the QR keys not used yet go too.
  void forgetWebPending() => _webPending.clear();

  /// [VesperRemoteServer.webKey]: a key a page joined with before (the
  /// allowed list), else a QR key still waiting.
  Future<List<int>?> webRemoteKey(String keyId) async {
    for (final a in trust.load()) {
      final web = WebRemoteKey.fromStored(a.key);
      if (web != null && web.keyId == keyId) return web.key;
    }
    _dropOldWebKeys();
    return _webPending[keyId]?.key;
  }

  /// [VesperRemoteServer.webJoined]: a waiting QR key joins the allowed list.
  Future<void> webRemoteJoined(String keyId, String name) async {
    final pending = _webPending.remove(keyId);
    if (pending == null) return;
    final stored =
        WebRemoteKey(tvId: '', keyId: keyId, key: pending.key).stored;
    final list = trust.load()..removeWhere((a) => a.key == stored);
    list.add(PlayOnTvAllowed(
        key: stored,
        name: name.isEmpty ? 'Web remote' : name,
        since: DateTime.now()));
    while (list.length > 20) {
      list.removeAt(0);
    }
    await trust.save(list);
    log('PlayOnTv: a web remote joined (${list.length} allowed)');
  }

  Future<void> _reply(
      HttpResponse res, int status, Map<String, Object?>? json) async {
    res.statusCode = status;
    if (json != null) {
      res.headers.contentType = ContentType.json;
      res.write(jsonEncode(json));
    }
    await res.close();
  }

  bool _count(String address) {
    final minute = DateTime.now().millisecondsSinceEpoch ~/ 60000;
    if (minute != _hitsMinute) {
      _hitsMinute = minute;
      _hits.clear();
    }
    final n = (_hits[address] ?? 0) + 1;
    _hits[address] = n;
    return n <= 60;
  }

  static Future<String?> _readBody(HttpRequest req, int limit) async {
    final bytes = <int>[];
    await for (final chunk in req) {
      bytes.addAll(chunk);
      if (bytes.length > limit) return null;
    }
    try {
      return utf8.decode(bytes);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, Object?>> _hello() async {
    final me = await identity();
    final access = await _access();
    final now = DateTime.now();
    _challenges.removeWhere((_, t) => now.difference(t).inSeconds > 60);
    if (_challenges.length >= 64) {
      _challenges.remove(_challenges.keys.first);
    }
    final challenge = randomPlayOnTvId();
    _challenges[challenge] = now;
    return {
      'v': kPlayOnTvVersion,
      'id': me.id,
      'n': name(),
      'k': kind,
      'pub': me.publicKeyText,
      if (access != null) 'st': access.keys.tagFor(me.id),
      'c': challenge,
      if (features() case final list?) 'f': list,
    };
  }

  Future<PlayOnTvAnswer> _lanMessage(String body, String address) async {
    final Map<String, Object?> req;
    try {
      req = (jsonDecode(body) as Map).cast<String, Object?>();
    } catch (_) {
      return const PlayOnTvAnswer(PlayOnTvResult.failed);
    }
    final challenge = req['c'];
    final issued = challenge is String ? _challenges.remove(challenge) : null;
    if (issued == null ||
        DateTime.now().difference(issued) > const Duration(seconds: 60)) {
      log('PlayOnTv: Wi-Fi message with an unknown or old challenge');
      return const PlayOnTvAnswer(PlayOnTvResult.refused);
    }
    final me = await identity();
    final mode = req['m'];
    if (mode == 'sync') {
      final access = await _access();
      final opened = access == null
          ? null
          : await openPlayOnTvJson(access.keys.key, req['b'],
              PlayOnTvAad.lan('sync', me.id, challenge as String));
      final message = PlayOnTvMessage.fromJson(opened);
      if (message == null) {
        log('PlayOnTv: Wi-Fi message not from this TV\'s sync');
        return const PlayOnTvAnswer(PlayOnTvResult.refused);
      }
      return _handle(message, via: 'wifi', trust: 'sync');
    }
    if (mode != 'pair') return const PlayOnTvAnswer(PlayOnTvResult.failed);
    final phoneKey = decodePlayOnTvB64(req['pk']);
    if (phoneKey == null || phoneKey.length != 32) {
      return const PlayOnTvAnswer(PlayOnTvResult.failed);
    }
    final key = await me.pairKey(phoneKey);
    final message = PlayOnTvMessage.fromJson(await openPlayOnTvJson(
        key, req['b'], PlayOnTvAad.lan('pair', me.id, challenge as String)));
    if (message == null) return const PlayOnTvAnswer(PlayOnTvResult.refused);
    final keyText = req['pk'] as String;
    final allowed = trust.load();
    if (!allowed.any((a) => a.key == keyText)) {
      if (!ready()) return _notReady(message.fromName);
      final verdict = await _askFor(keyText, message.fromName);
      if (verdict != null) return verdict;
    }
    return _handle(message, via: 'wifi', trust: 'allowed');
  }

  /// Vesper Remote's join: null = [key]'s phone is allowed (asked now when
  /// it wasn't: [asking] runs first), else why not.
  Future<RemoteJoinResult?> allowRemote(
      String key, String phoneName, void Function() asking) async {
    if (trust.load().any((a) => a.key == key)) return null;
    asking();
    final verdict = await _askFor(key, phoneName, remote: true);
    return switch (verdict?.result) {
      null => null,
      PlayOnTvResult.busy => RemoteJoinResult.busy,
      PlayOnTvResult.notready => RemoteJoinResult.notready,
      _ => RemoteJoinResult.refused,
    };
  }

  /// Asks the viewer about a phone not allowed yet. Null = allowed now.
  Future<PlayOnTvAnswer?> _askFor(String key, String phoneName,
      {bool remote = false}) async {
    final now = DateTime.now();
    final until = _blocked[key];
    if (until != null && now.isBefore(until)) {
      return const PlayOnTvAnswer(PlayOnTvResult.refused);
    }
    _askTimes.removeWhere((t) => now.difference(t).inMinutes >= 10);
    if (_asking) return const PlayOnTvAnswer(PlayOnTvResult.busy);
    // A few questions per 10 minutes at most: nobody on the network can
    // keep the TV asking.
    if (_askTimes.length >= 5) {
      return const PlayOnTvAnswer(PlayOnTvResult.busy);
    }
    _askTimes.add(now);
    _asking = true;
    bool? ok;
    try {
      log('PlayOnTv: asking the viewer about a new phone');
      // Its own future: [askAllow]'s may be a Future<bool>, whose timeout
      // can't give null.
      final ask = (remote ? askRemote : null) ?? askAllow;
      Future<bool?> question() async =>
          await ask(phoneName.isEmpty ? 'Phone' : phoneName);
      ok = await question().timeout(askTimeout, onTimeout: () => null);
    } catch (_) {
      ok = null;
    } finally {
      _asking = false;
    }
    // Taken down without an answer: nothing is remembered. Who's watching?
    // taking over counts as not ready, and not as a question either.
    if (ok == null) {
      log('PlayOnTv: the question got no answer');
      if (ready()) return const PlayOnTvAnswer(PlayOnTvResult.refused);
      _askTimes.remove(now);
      return _notReady(phoneName);
    }
    if (!ok) {
      _blocked[key] = DateTime.now().add(const Duration(minutes: 10));
      log('PlayOnTv: the viewer did not allow the phone');
      return const PlayOnTvAnswer(PlayOnTvResult.refused);
    }
    final list = trust.load()..removeWhere((a) => a.key == key);
    list.add(PlayOnTvAllowed(key: key, name: phoneName, since: DateTime.now()));
    // A handful at most: the oldest goes first.
    while (list.length > 20) {
      list.removeAt(0);
    }
    await trust.save(list);
    log('PlayOnTv: phone allowed (${list.length} allowed)');
    return null;
  }

  PlayOnTvAnswer _notReady(String phoneName) {
    log('PlayOnTv: not ready (no profile chosen yet)');
    final now = DateTime.now();
    final last = _toldNotReady;
    if (last == null || now.difference(last).inSeconds >= 10) {
      _toldNotReady = now;
      onNotReady?.call(phoneName);
    }
    return const PlayOnTvAnswer(PlayOnTvResult.notready);
  }

  Future<PlayOnTvAnswer> _handle(PlayOnTvMessage message,
      {required String via, required String trust, String? viewer}) async {
    if (_seen.contains(message.id)) {
      return const PlayOnTvAnswer(PlayOnTvResult.refused);
    }
    _seen.add(message.id);
    if (_seen.length > 200) _seen.removeAt(0);
    if (!ready()) return _notReady(message.fromName);
    if (viewer != null && !viewerOnScreen(viewer)) {
      log('PlayOnTv: through a profile\'s sync, another profile on screen');
      final now = DateTime.now();
      final last = _toldOtherProfile;
      if (last == null || now.difference(last).inSeconds >= 10) {
        _toldOtherProfile = now;
        onOtherProfile?.call(message.fromName, viewer);
      }
      return const PlayOnTvAnswer(PlayOnTvResult.otherprofile);
    }
    log('PlayOnTv: ${message.item.kind.name} from a ${message.fromKind} '
        'via $via ($trust)');
    try {
      final answer = await handler(message, via: via);
      log('PlayOnTv: answered ${answer.result.name}');
      return answer;
    } catch (e) {
      log('PlayOnTv: play failed (${e.runtimeType})');
      return const PlayOnTvAnswer(PlayOnTvResult.failed);
    }
  }

  // ------------------------------------------------------------------ relay

  /// Every sync this TV is on gets its own long poll on the relay (the
  /// household's and each profile sync's): starts the ones not running.
  Future<void> _relayLoop(int gen) async {
    final all = await _allAccesses();
    if (!_running || gen != _generation) return;
    if (all.isEmpty) {
      _idle('not syncing');
      return;
    }
    if (all.every((a) => a.relayRoot == null)) {
      _idle('the sync is not on VesperTV\'s server');
      return;
    }
    for (final a in all) {
      if (a.relayRoot == null || _polls[a.syncId] == gen) continue;
      unawaited(_poll(gen, a.syncId));
    }
  }

  Future<List<PlayOnTvSyncAccess>> _allAccesses() async {
    final home = await _access();
    List<PlayOnTvSyncAccess> profiles;
    try {
      profiles = await profileAccesses();
    } catch (_) {
      profiles = const [];
    }
    return [
      if (home != null) home,
      for (final p in profiles)
        if (p.syncId != home?.syncId) p,
    ];
  }

  /// One sync's poll, until it stops being a sync of this TV, the relay
  /// refuses it or the receiver stops.
  Future<void> _poll(int gen, String syncId) async {
    _polls[syncId] = gen;
    var failures = 0;
    try {
      while (_running && gen == _generation && _polls[syncId] == gen) {
        final access = (await _allAccesses())
            .where((a) => a.syncId == syncId)
            .firstOrNull;
        final root = access?.relayRoot;
        if (access == null || root == null) return;
        Duration? wait;
        try {
          final res = await _client
              .get(Uri.parse('$root/${access.syncId}/play'),
                  headers: access.headers(appHeaders))
              .timeout(const Duration(seconds: 75));
          // A message taken just before a restart is still played.
          if (!_running) return;
          if (res.statusCode == 200 || res.statusCode == 204) {
            if (_relayIdle != null || failures > 0) {
              log('PlayOnTv: listening through the '
                  '${access.viewer == null ? 'sync' : 'profile\'s sync'}');
            }
            _relayIdle = null;
          }
          if (res.statusCode == 200) {
            failures = 0;
            final item = jsonDecode(utf8.decode(res.bodyBytes));
            if (item is Map && item['id'] is String) {
              unawaited(_relayMessage(access, root, item));
            }
            if (gen != _generation) return;
          } else if (res.statusCode == 204) {
            failures = 0;
          } else if (res.statusCode == 403 ||
              res.statusCode == 404 ||
              res.statusCode == 410) {
            // Not a place of this sync (yet): the next sync, or a change of
            // sync, starts it again (syncChanged).
            _idle('the relay refused the poll (${res.statusCode})');
            return;
          } else if (res.statusCode == 503) {
            wait = const Duration(seconds: 60);
          } else {
            failures++;
          }
        } catch (_) {
          failures++;
        }
        if (wait == null && failures > 0) {
          wait = Duration(seconds: min(60, 2 << min(failures, 5)));
        }
        if (wait != null) await Future<void>.delayed(wait);
        // Another profile on screen, a profile sync joined: its poll starts.
        unawaited(_relayLoop(gen));
      }
    } finally {
      if (_polls[syncId] == gen) _polls.remove(syncId);
    }
  }

  /// Logged once per reason: the sync's every change asks again.
  void _idle(String why) {
    if (_relayIdle == why) return;
    _relayIdle = why;
    log('PlayOnTv: no relay path ($why)');
  }

  Future<void> _relayMessage(
      PlayOnTvSyncAccess access, String root, Map item) async {
    final id = item['id'] as String;
    final message = PlayOnTvMessage.fromJson(await openPlayOnTvJson(
        access.keys.key, item['b'], PlayOnTvAad.relay(access.slot)));
    final answer = message == null
        ? const PlayOnTvAnswer(PlayOnTvResult.refused)
        : await _handle(message,
            via: 'sync', trust: 'sync', viewer: access.viewer);
    try {
      final sealed = await sealPlayOnTvJson(access.keys.key, answer.toJson(),
          PlayOnTvAad.answer(message?.id ?? id));
      await _client
          .post(Uri.parse('$root/${access.syncId}/play/reply'),
              headers: {
                ...access.headers(appHeaders),
                'content-type': 'application/json'
              },
              body: jsonEncode({'id': id, 'b': sealed}))
          .timeout(const Duration(seconds: 20));
    } catch (e) {
      log('PlayOnTv: answer through the relay failed (${e.runtimeType})');
    }
  }
}

/// Loopback, private (10/8, 172.16/12, 192.168/16), link-local or IPv6
/// unique-local / link-local: someone on this network, never the internet.
bool isLocalAddress(InternetAddress a) {
  if (a.isLoopback || a.isLinkLocal) return true;
  final b = a.rawAddress;
  if (a.type == InternetAddressType.IPv4 && b.length == 4) {
    return b[0] == 10 ||
        (b[0] == 172 && b[1] >= 16 && b[1] <= 31) ||
        (b[0] == 192 && b[1] == 168);
  }
  if (a.type == InternetAddressType.IPv6 && b.length == 16) {
    // An IPv4 client on a dual-stack socket: ::ffff:a.b.c.d.
    final mapped =
        b.sublist(0, 10).every((x) => x == 0) && b[10] == 0xff && b[11] == 0xff;
    if (mapped) {
      return isLocalAddress(InternetAddress.fromRawAddress(b.sublist(12)));
    }
    return (b[0] & 0xfe) == 0xfc;
  }
  return false;
}
