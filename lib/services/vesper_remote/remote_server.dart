// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as hash;

import '../play_on_tv/play_on_tv_protocol.dart';
import 'remote_protocol.dart';

/// What a remote acts on: the TV app (remote_tv_host.dart). Each call
/// returns once it's done (a key dispatched to the activity), so the ack
/// says how long the TV took.
abstract interface class RemoteTvHost {
  Future<void> key(int code, RemoteKeyAction action);

  /// Every key a remote holds goes up (the session ended mid-hold).
  Future<void> releaseKeys();

  /// Send log: how the keys went in the app (Apple TV's RemoteKeyInjector:
  /// `OK 14, dropped 0, stale cleared 2`), or null.
  String? keyNotes();
  Future<void> action(String id);
  Future<bool> open(String tab);

  /// True when [value] went into field [field] (still the focused one).
  Future<bool> text(String field, String value, {required bool submit});
  Future<void> reorder(List<String> tabs, List<String> more);

  /// What the TV shows now.
  RemoteState state();

  /// [open] remotes are connected now; [phone] has just joined (the TV
  /// shows "Remote: <phone>" when one starts).
  void sessionsChanged(int open, {String? phone});
}

/// Setup through a phone (dev-notes/phone-setup.md): what a phone's setup
/// page acts on (the TV's setup screen, PhoneSetup).
abstract interface class RemoteSetupHost {
  /// The steps, what each has, the choices: sent to the page.
  Map<String, Object?> state();

  /// Applies one step from the page (or notes the page is on it).
  Future<RemoteSetupAnswer> ask(RemoteSetupAsk ask);

  /// [open] setup pages are connected now; [phone] has just joined.
  void phonesChanged(int open, {String? phone});
}

/// Is this phone allowed, asking the viewer when not ([PlayOnTvReceiver]'s
/// question; [asking] runs first, so the phone can say the TV is asking):
/// null = allowed (now), else why not.
typedef RemoteAllow = Future<RemoteJoinResult?> Function(
    String publicKey, String phoneName, void Function() asking);

/// The web remote's key [keyId] (one shown in the TV's QR code, or one a
/// page joined with before); null = not known (forgotten, another TV).
typedef RemoteWebKey = Future<List<int>?> Function(String keyId);

/// The TV half of Vesper Remote: one session per WebSocket on the Play on
/// TV server ([kRemotePath]). See remote_protocol.dart for the design.
class VesperRemoteServer {
  VesperRemoteServer({
    required this.identity,
    required this.name,
    required this.syncAccess,
    required this.allow,
    required this.host,
    this.webKey,
    this.webJoined,
    this.setupKey,
    this.setup,
    this.ready = _always,
    this.remoteReady = _always,
    this.log = _print,
    this.joinTimeout = const Duration(seconds: 90),
  });

  final Future<PlayOnTvIdentity> Function() identity;
  final String Function() name;
  final Future<PlayOnTvSyncAccess?> Function() syncAccess;
  final RemoteAllow allow;
  final RemoteTvHost Function() host;

  /// The web remote ([WebRemoteKey]): null = no web joins here.
  final RemoteWebKey? webKey;

  /// A web remote joined with [keyId]: the TV keeps that key (a QR key is
  /// only waiting until a page uses it).
  final Future<void> Function(String keyId, String name)? webJoined;

  /// Setup through a phone: the setup QR's key [keyId] (null = not a setup
  /// key), and what its page drives (null = no setup open on the TV now).
  final RemoteWebKey? setupKey;
  final RemoteSetupHost? Function()? setup;
  final bool Function() ready;

  /// A remote (not a setup page) also needs this: the TV's host is set.
  final bool Function() remoteReady;
  final void Function(String line) log;

  /// The longest a phone may take to join (the TV's question included).
  final Duration joinTimeout;

  static bool _always() => true;
  static void _print(String line) {
    // ignore: avoid_print
    print(line);
  }

  final _sessions = <_RemoteSession>[];

  /// Remotes connected now (setup pages aren't remotes).
  int get sessions => _sessions.where((s) => s.joined && !s.setup).length;

  /// Setup pages connected now.
  int get setupSessions => _sessions.where((s) => s.joined && s.setup).length;

  Timer? _poll;

  static const _guid = '258EAFA5-E914-47DA-95CA-C5AB0DC85B11';

  /// [req] asks to become a remote's socket (the Play on TV server checked
  /// it comes from this network). Answers it; never throws.
  Future<void> accept(HttpRequest req) async {
    final res = req.response;
    final key = req.headers.value('sec-websocket-key');
    if (!WebSocketTransformer.isUpgradeRequest(req) || key == null) {
      res.statusCode = HttpStatus.badRequest;
      await res.close();
      return;
    }
    if (_sessions.length >= 6) {
      res.statusCode = HttpStatus.tooManyRequests;
      await res.close();
      return;
    }
    // The upgrade by hand (WebSocketTransformer's own steps) so the socket
    // gets TCP_NODELAY: a key is one small frame, never held back to be
    // merged with the next.
    res
      ..statusCode = HttpStatus.switchingProtocols
      ..headers.set(HttpHeaders.connectionHeader, 'Upgrade')
      ..headers.set(HttpHeaders.upgradeHeader, 'websocket')
      ..headers.set('Sec-WebSocket-Accept',
          base64.encode(hash.sha1.convert(utf8.encode('$key$_guid')).bytes))
      ..headers.contentLength = 0;
    final Socket socket;
    try {
      socket = await res.detachSocket();
    } catch (e) {
      log('VesperRemote: upgrade failed (${e.runtimeType})');
      return;
    }
    try {
      socket.setOption(SocketOption.tcpNoDelay, true);
    } catch (_) {}
    final ws = WebSocket.fromUpgradedSocket(socket,
        serverSide: true, compression: CompressionOptions.compressionOff);
    final session = _RemoteSession(this, ws);
    _sessions.add(session);
    unawaited(session.run().whenComplete(() {
      _sessions.remove(session);
      _sessionsChanged();
    }));
  }

  /// Every remote leaves (Play on TV off, the app in the background).
  Future<void> closeAll() async {
    for (final s in [..._sessions]) {
      await s.close('closed');
    }
    _sessions.clear();
    _sessionsChanged();
  }

  /// Something on the TV changed: the remotes get the new state soon (at
  /// most every [kRemoteStateGap]).
  void changed() {
    for (final s in _sessions) {
      s.pushSoon();
    }
  }

  /// The setup ended on the TV (Done, the remote took over): its pages
  /// close.
  Future<void> closeSetup() async {
    for (final s in [..._sessions]) {
      if (s.setup) await s.close('setup ended');
    }
  }

  void _setupChanged({String? phone}) {
    try {
      setup?.call()?.phonesChanged(setupSessions, phone: phone);
    } catch (_) {}
  }

  void _sessionsChanged({String? phone}) {
    _setupChanged();
    final open = sessions;
    _poll?.cancel();
    _poll = null;
    // The state is looked at every second while a remote is open (a
    // programme ending, a pause from the TV's own remote): cheap, and
    // nothing runs once the last one leaves.
    if (open > 0) {
      _poll = Timer.periodic(const Duration(seconds: 1), (_) => changed());
    }
    try {
      host().sessionsChanged(open, phone: phone);
    } catch (_) {}
  }
}

class _RemoteSession {
  _RemoteSession(this.server, this.ws);

  final VesperRemoteServer server;
  final WebSocket ws;

  bool joined = false;
  bool _closed = false;

  /// Joined as the web remote: its frames are ChaCha20-Poly1305.
  bool _web = false;

  /// Joined with the setup QR's key: a setup page, not a remote.
  bool setup = false;
  RemoteCipher? _cipher;
  String _phone = '';
  Timer? _quiet;

  /// One message at a time, in order (a key's down before its up).
  Future<void> _chain = Future.value();

  /// Keys this remote holds down, and when each lets go by itself.
  final _held = <int, Timer>{};

  /// How long the TV took with each key (arrived -> dispatched): the Send
  /// log's line when the remote leaves.
  final _handled = RemoteLatency(keep: 500);

  /// The last state sent, and when.
  String? _sentState;
  RemoteNow? _sentNow;
  final _sentAt = Stopwatch();
  Timer? _pushTimer;

  RemoteTvHost get _host => server.host();

  /// Runs [job] after the messages before it; a failure never stops the
  /// ones after.
  void _enqueue(Future<void> Function() job) {
    _chain = _chain.then((_) => job()).catchError((Object e) {
      server.log('VesperRemote: a message failed (${e.runtimeType})');
    });
  }

  Future<void> run() async {
    final hello = await _hello();
    if (hello == null) {
      await close('no identity');
      return;
    }
    final done = Completer<void>();
    var gotJoin = false;
    final joinTimer = Timer(server.joinTimeout, () {
      if (!joined) unawaited(close('join timeout'));
    });
    _armQuiet();
    ws.listen((data) {
      _armQuiet();
      if (!gotJoin) {
        if (data is! String) {
          unawaited(close('not a join'));
          return;
        }
        gotJoin = true;
        _enqueue(() => _join(hello, data));
        return;
      }
      if (!joined || data is! List<int>) return;
      final arrived = Stopwatch()..start();
      _enqueue(() => _frame(data, arrived));
    }, onDone: () {
      if (!done.isCompleted) done.complete();
    }, onError: (Object _) {
      if (!done.isCompleted) done.complete();
    }, cancelOnError: true);
    ws.add(jsonEncode(hello.toJson()));
    await done.future;
    joinTimer.cancel();
    await _end();
  }

  Future<RemoteHello?> _hello() async {
    try {
      final me = await server.identity();
      PlayOnTvSyncAccess? access;
      try {
        access = await server.syncAccess();
      } catch (_) {}
      return RemoteHello(
        id: me.id,
        name: server.name(),
        publicKey: me.publicKeyText,
        syncTag: access?.keys.tagFor(me.id) ?? '',
        challenge: randomPlayOnTvId(),
      );
    } catch (_) {
      return null;
    }
  }

  void _say(RemoteJoinResult r) {
    if (_closed) return;
    try {
      ws.add(jsonEncode({'j': r.name}));
    } catch (_) {}
  }

  Future<void> _join(RemoteHello hello, String text) async {
    final join = () {
      try {
        return RemoteJoin.fromJson(jsonDecode(text));
      } catch (_) {
        return null;
      }
    }();
    if (join == null) return _refuse(RemoteJoinResult.refused, 'bad join');
    final me = await server.identity();
    List<int>? base;
    Map<String, Object?>? who;
    if (join.mode == 'sync') {
      PlayOnTvSyncAccess? access;
      try {
        access = await server.syncAccess();
      } catch (_) {}
      if (access != null) {
        who = await openPlayOnTvJson(access.keys.key, join.sealed,
            RemoteAad.join('sync', me.id, hello.challenge));
        if (who != null) base = access.keys.key;
      }
      if (base == null) {
        return _refuse(RemoteJoinResult.refused, 'not this TV\'s sync');
      }
    } else if (join.mode == 'pair') {
      final pk = decodePlayOnTvB64(join.publicKey);
      if (pk == null || pk.length != 32) {
        return _refuse(RemoteJoinResult.refused, 'bad key');
      }
      final key = await me.pairKey(pk);
      who = await openPlayOnTvJson(
          key, join.sealed, RemoteAad.join('pair', me.id, hello.challenge));
      if (who == null) return _refuse(RemoteJoinResult.refused, 'bad seal');
      base = key;
    } else if (join.mode == 'web') {
      // The web remote: the QR's key, no question (scanning the TV's screen
      // = being in the room).
      final kid = join.keyId;
      // The setup QR's key first: a setup page, never an allowed phone.
      final setupKey = kid == null ? null : await server.setupKey?.call(kid);
      if (setupKey != null) setup = true;
      final key =
          setupKey ?? (kid == null ? null : await server.webKey?.call(kid));
      if (key == null) {
        return _refuse(RemoteJoinResult.refused, 'unknown web key');
      }
      who = await openRemoteWebJson(
          key, join.sealed, RemoteAad.join('web', me.id, hello.challenge));
      if (who == null) return _refuse(RemoteJoinResult.refused, 'bad seal');
      base = key;
      _web = true;
    } else {
      return _refuse(RemoteJoinResult.refused, 'unknown mode');
    }
    if (who == null) return _refuse(RemoteJoinResult.refused, 'bad seal');
    final name = who['n'] is String ? (who['n'] as String).trim() : '';
    _phone = name.length > 60 ? name.substring(0, 60) : name;
    if (!server.ready() || (!setup && !server.remoteReady())) {
      return _refuse(RemoteJoinResult.notready, 'not ready');
    }
    if (join.mode == 'pair') {
      final verdict = await server.allow(
          join.publicKey!, _phone, () => _say(RemoteJoinResult.asking));
      if (verdict != null) return _refuse(verdict, verdict.name);
    }
    if (_closed) return;
    if (setup && server.setup?.call() == null) {
      return _refuse(RemoteJoinResult.refused, 'no setup open');
    }
    if (_web && !setup) {
      try {
        await server.webJoined?.call(join.keyId!, _phone);
      } catch (_) {}
    }
    final session =
        await deriveRemoteSessionKey(base, hello.challenge, join.nonce);
    _cipher = RemoteCipher(session,
        sending: RemoteDirection.toPhone,
        receiving: RemoteDirection.toTv,
        web: _web);
    joined = true;
    _say(RemoteJoinResult.ok);
    if (setup) {
      server.log('PhoneSetup: a setup page joined '
          '(${server.setupSessions} open)');
      server._setupChanged(phone: _phone.isEmpty ? 'Phone' : _phone);
      await _pushState();
      return;
    }
    server.log(
        'VesperRemote: a ${_web ? 'web remote' : who['k'] ?? 'phone'} joined '
        '(${join.mode}, ${server.sessions} open)');
    server._sessionsChanged(phone: _phone.isEmpty ? 'Phone' : _phone);
    await _pushState();
  }

  Future<void> _refuse(RemoteJoinResult r, String why) async {
    server.log('VesperRemote: join refused ($why)');
    _say(r);
    await close(why);
  }

  void _armQuiet() {
    _quiet?.cancel();
    _quiet = Timer(kRemoteQuietLimit, () => unawaited(close('quiet')));
  }

  Future<void> _frame(List<int> data, Stopwatch arrived) async {
    final cipher = _cipher;
    if (cipher == null || _closed) return;
    final opened = await cipher.open(data);
    if (opened == null) {
      server.log('VesperRemote: a frame did not open (dropped)');
      return;
    }
    final message = RemoteMessage.fromJson(opened.json);
    if (message == null) return;
    // A setup page: pings, bye and its steps only (no keys).
    if (setup) {
      switch (message) {
        case RemotePing(:final phoneMicros):
          await _send(RemotePong(phoneMicros, arrived.elapsedMicroseconds));
        case RemoteBye():
          await close('bye');
        case RemoteSetupAsk():
          final host = server.setup?.call();
          if (host == null) {
            await _send(RemoteSetupAnswer(message.q, ok: false));
            await close('no setup open');
            return;
          }
          RemoteSetupAnswer answer;
          try {
            answer = await host.ask(message);
          } catch (e) {
            server.log('PhoneSetup: ${message.step} failed (${e.runtimeType})');
            answer = RemoteSetupAnswer(message.q, ok: false);
          }
          await _send(answer);
          pushSoon();
        default:
          return;
      }
      return;
    }
    switch (message) {
      case RemotePing(:final phoneMicros):
        await _send(RemotePong(phoneMicros, arrived.elapsedMicroseconds));
        return;
      case RemoteBye():
        await close('bye');
        return;
      case RemoteKey(:final code, :final action):
        if (RemoteKeys.allowed(code)) {
          await _key(code, action);
          final took = arrived.elapsedMicroseconds;
          // Counted as its own round trip: p50 / p90 of the TV's part.
          _handled.add(took, took);
        }
      case RemoteAction(:final id):
        if (RemoteActions.allowed.contains(id)) {
          await _run(() => _host.action(id));
        }
      case RemoteOpen(:final tab):
        await _run(() => _host.open(tab));
        pushSoon();
      case RemoteText(:final field, :final value, :final submit):
        await _run(() => _host.text(field, value, submit: submit));
      case RemoteReorder(:final tabs, :final more):
        await _run(() => _host.reorder(tabs, more));
        pushSoon();
      case RemoteAck() ||
            RemotePong() ||
            RemoteStateMessage() ||
            RemoteSetupAsk() ||
            RemoteSetupAnswer() ||
            RemoteSetupState():
        return;
    }
    await _send(RemoteAck(opened.seq, arrived.elapsedMicroseconds));
  }

  Future<void> _run(Future<Object?> Function() job) async {
    try {
      await job();
    } catch (e) {
      server.log('VesperRemote: a message failed (${e.runtimeType})');
    }
  }

  Future<void> _key(int code, RemoteKeyAction action) async {
    switch (action) {
      case RemoteKeyAction.down:
        _held.remove(code)?.cancel();
        // An up that never comes (the phone's page vanished mid-hold) lets
        // go by itself.
        _held[code] = Timer(kRemoteHoldLimit, () {
          _held.remove(code);
          _enqueue(() => _run(() => _host.key(code, RemoteKeyAction.up)));
        });
        await _run(() => _host.key(code, RemoteKeyAction.down));
      case RemoteKeyAction.up:
        _held.remove(code)?.cancel();
        await _run(() => _host.key(code, RemoteKeyAction.up));
      case RemoteKeyAction.press:
        await _run(() => _host.key(code, RemoteKeyAction.press));
    }
  }

  Future<void> _send(RemoteMessage m) async {
    final cipher = _cipher;
    if (cipher == null || _closed) return;
    try {
      final sealed = await cipher.seal(m.toJson());
      if (_closed) return;
      ws.add(sealed.frame);
    } catch (_) {}
  }

  /// The state goes out soon: now if the last one went [kRemoteStateGap]
  /// ago, else when that gap is over.
  void pushSoon() {
    if (!joined || _closed || _pushTimer != null) return;
    final since = _sentAt.isRunning ? _sentAt.elapsed : kRemoteStateGap;
    final wait =
        since >= kRemoteStateGap ? Duration.zero : kRemoteStateGap - since;
    _pushTimer = Timer(wait, () {
      _pushTimer = null;
      _enqueue(_pushState);
    });
  }

  /// Sends the TV's state when it differs from the last one sent. A file's
  /// place moves every second: it's sent again only when it isn't where
  /// the phone works it out to be (paused, a seek), so a playing movie
  /// doesn't cost a message every half second.
  Future<void> _pushState() async {
    if (!joined || _closed) return;
    if (setup) return _pushSetup();
    final RemoteState state;
    try {
      state = _host.state();
    } catch (_) {
      return;
    }
    final json = state.toJson();
    final now = state.now;
    final shape = Map<String, Object?>.of(json);
    if (shape['now'] case final Map<String, Object?> n) {
      shape['now'] = Map<String, Object?>.of(n)..remove('p');
    }
    final text = jsonEncode(shape);
    final elapsed = _sentAt.isRunning ? _sentAt.elapsedMilliseconds : 0;
    final last = _sentNow;
    final drifted = now != null &&
        last != null &&
        now.durationMs > 0 &&
        (now.positionMs - (last.positionMs + (last.paused ? 0 : elapsed)))
                .abs() >
            3000;
    if (text == _sentState && !drifted) return;
    _sentState = text;
    _sentNow = now;
    _sentAt
      ..reset()
      ..start();
    await _send(RemoteStateMessage(state));
  }

  /// A setup page's state, when it changed.
  Future<void> _pushSetup() async {
    final host = server.setup?.call();
    if (host == null) return;
    final Map<String, Object?> state;
    try {
      state = host.state();
    } catch (_) {
      return;
    }
    final text = jsonEncode(state);
    if (text == _sentState) return;
    _sentState = text;
    await _send(RemoteSetupState(state));
  }

  Future<void> close(String why) async {
    if (_closed) return;
    _closed = true;
    try {
      await ws.close(WebSocketStatus.normalClosure, why);
    } catch (_) {}
  }

  Future<void> _end() async {
    _closed = true;
    _quiet?.cancel();
    _pushTimer?.cancel();
    if (_held.isNotEmpty) {
      for (final t in _held.values) {
        t.cancel();
      }
      _held.clear();
      try {
        await _host.releaseKeys();
      } catch (_) {}
    }
    if (joined && setup) {
      server.log('PhoneSetup: a setup page left');
    } else if (joined) {
      String? notes;
      try {
        notes = _host.keyNotes();
      } catch (_) {}
      server.log('VesperRemote: a remote left after ${_handled.count} keys'
          '${notes == null ? '' : ' ($notes)'}, '
          'the TV took p50 ${RemoteLatency.ms(_handled.p50)} ms, '
          'p90 ${RemoteLatency.ms(_handled.p90)} ms a key');
    }
  }
}
