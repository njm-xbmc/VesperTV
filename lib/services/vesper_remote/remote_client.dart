// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../play_on_tv/play_on_tv_protocol.dart';
import 'remote_protocol.dart';

/// Where the phone's remote is with its TV.
enum RemoteStatus {
  /// Not connected (no TV picked, or the page closed).
  idle,
  connecting,

  /// The TV asks its viewer about this phone ("Allow …?").
  asking,
  connected,

  /// Lost the TV: trying again by itself.
  lost,

  /// The TV said no (the viewer, or an unknown phone).
  refused,
  busy,
  notready,

  /// Play on TV (so the remote) is off on that TV, or it's too old.
  off,

  /// The TV doesn't answer on this Wi-Fi.
  unreachable,
}

/// The phone half of Vesper Remote (remote_protocol.dart has the design):
/// one socket to the TV while the page is open, a ping every
/// [kRemotePingEvery], the TV's state as it comes, and each press's round
/// trip measured ([latency]).
///
/// Every send returns at once: the page's haptic and ripple never wait for
/// the TV. Frames leave in the order they were asked for.
class VesperRemoteClient extends ChangeNotifier {
  VesperRemoteClient({
    required this.identity,
    required this.name,
    required this.syncAccess,
    this.log = _print,
  });

  final Future<PlayOnTvIdentity> Function() identity;

  /// This phone's name on the TV ("Allow <phone>…?", "Remote: <phone>").
  final String Function() name;
  final Future<PlayOnTvSyncAccess?> Function() syncAccess;
  final void Function(String line) log;

  static void _print(String line) => debugPrint(line);

  RemoteStatus _status = RemoteStatus.idle;
  RemoteStatus get status => _status;

  /// The TV's last state (kept through a reconnect).
  RemoteState? state;

  /// When [state] came (a file's place moves on from there).
  final stateAge = Stopwatch();

  /// The TV's name and Play on TV id from its hello.
  String tvName = '';
  String? tvId;

  /// How 'sync' or 'pair' trusted this session.
  String trust = '';

  final latency = RemoteLatency();

  InternetAddress? _address;
  int? _port;
  String? _tvId;
  WebSocket? _ws;
  RemoteCipher? _cipher;
  final _clock = Stopwatch()..start();

  /// Sent and not acked yet: seq -> (sent at, a press).
  final _pending = <int, ({int at, bool press})>{};
  Future<void> _sendChain = Future.value();
  Timer? _ping, _retry;
  int _retries = 0;
  bool _wanted = false;
  int _generation = 0;

  bool get connected => _status == RemoteStatus.connected;

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  void _set(RemoteStatus s) {
    if (_status == s) return;
    _status = s;
    log('VesperRemote: ${s.name}');
    notifyListeners();
  }

  /// Opens the remote to the TV at [address]:[port] ([tvId]: the TV's
  /// Play on TV id, checked against its hello). Keeps trying after a loss
  /// until [close].
  Future<void> connect(InternetAddress address, int port, {String? tvId}) {
    _wanted = true;
    _address = address;
    _port = port;
    _tvId = tvId;
    _retries = 0;
    _retry?.cancel();
    return _open();
  }

  Future<void> _open() async {
    final gen = ++_generation;
    await _drop();
    if (!_wanted || gen != _generation) return;
    _set(RemoteStatus.connecting);
    final address = _address, port = _port;
    if (address == null || port == null) return;
    // TCP_NODELAY on the phone's side too: every frame goes at once.
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 4)
      ..connectionFactory = (uri, proxyHost, proxyPort) async {
        final task = await Socket.startConnect(uri.host, uri.port);
        return ConnectionTask.fromSocket(task.socket.then((s) {
          try {
            s.setOption(SocketOption.tcpNoDelay, true);
          } catch (_) {}
          return s;
        }), task.cancel);
      };
    final host = address.type == InternetAddressType.IPv6
        ? '[${address.address}]'
        : address.address;
    final WebSocket ws;
    try {
      ws = await WebSocket.connect('ws://$host:$port$kRemotePath',
              customClient: client,
              compression: CompressionOptions.compressionOff)
          .timeout(const Duration(seconds: 6));
    } catch (e) {
      log('VesperRemote: no answer from the TV (${e.runtimeType})');
      if (gen == _generation) _lostOr(RemoteStatus.unreachable);
      return;
    }
    if (!_wanted || gen != _generation) {
      unawaited(ws.close());
      return;
    }
    _ws = ws;
    var joined = false;
    ws.listen((data) {
      if (gen != _generation) return;
      if (data is String) {
        unawaited(_text(ws, data, gen).then((ok) => joined = joined || ok));
      } else if (data is List<int>) {
        unawaited(_frame(data));
      }
    }, onDone: () {
      if (gen != _generation) return;
      _cipher = null;
      _ping?.cancel();
      if (joined || _status == RemoteStatus.connected) {
        _lostOr(RemoteStatus.lost);
      } else if (_status == RemoteStatus.connecting ||
          _status == RemoteStatus.asking) {
        _lostOr(RemoteStatus.unreachable);
      }
    }, onError: (Object _) {}, cancelOnError: true);
  }

  /// A connection that worked once tries again by itself: 1, 2, then 3 s.
  void _lostOr(RemoteStatus status) {
    _set(status);
    if (!_wanted) return;
    if (status != RemoteStatus.lost && status != RemoteStatus.unreachable) {
      return;
    }
    final wait = Duration(seconds: _retries < 2 ? _retries + 1 : 3);
    _retries++;
    _retry?.cancel();
    _retry = Timer(wait, () {
      if (_wanted) unawaited(_open());
    });
  }

  /// The handshake's text frames; true once the session is on.
  Future<bool> _text(WebSocket ws, String text, int gen) async {
    final Object? json;
    try {
      json = jsonDecode(text);
    } catch (_) {
      return false;
    }
    if (json is! Map) return false;
    if (json['vtv'] == 'remote') {
      await _join(ws, RemoteHello.fromJson(json), gen);
      return false;
    }
    final result = RemoteJoinResult.parse(json['j']);
    switch (result) {
      case RemoteJoinResult.asking:
        _set(RemoteStatus.asking);
        return false;
      case RemoteJoinResult.ok:
        final key = _sessionKey;
        if (key == null) return false;
        _cipher = RemoteCipher(key,
            sending: RemoteDirection.toTv, receiving: RemoteDirection.toPhone);
        _pending.clear();
        _retries = 0;
        _set(RemoteStatus.connected);
        _ping?.cancel();
        _ping = Timer.periodic(kRemotePingEvery, (_) => _sendPing());
        _sendPing();
        return true;
      case RemoteJoinResult.refused:
        _wanted = false;
        _set(RemoteStatus.refused);
      case RemoteJoinResult.busy:
        _wanted = false;
        _set(RemoteStatus.busy);
      case RemoteJoinResult.notready:
        _wanted = false;
        _set(RemoteStatus.notready);
      case RemoteJoinResult.off:
        _wanted = false;
        _set(RemoteStatus.off);
    }
    return false;
  }

  List<int>? _sessionKey;

  Future<void> _join(WebSocket ws, RemoteHello? hello, int gen) async {
    if (hello == null || (_tvId != null && hello.id != _tvId)) {
      log('VesperRemote: another device answered at that address');
      _wanted = false;
      _set(RemoteStatus.unreachable);
      unawaited(ws.close());
      return;
    }
    tvName = hello.name;
    tvId = hello.id;
    PlayOnTvSyncAccess? access;
    try {
      access = await syncAccess();
    } catch (_) {}
    final sync = access != null &&
        hello.syncTag.isNotEmpty &&
        hello.syncTag == access.keys.tagFor(hello.id);
    final List<int> base;
    String? publicKey;
    if (sync) {
      base = access.keys.key;
    } else {
      final tvKey = decodePlayOnTvB64(hello.publicKey);
      if (tvKey == null || tvKey.length != 32) {
        _set(RemoteStatus.refused);
        return;
      }
      final me = await identity();
      base = await me.pairKey(tvKey);
      publicKey = me.publicKeyText;
    }
    final mode = sync ? 'sync' : 'pair';
    trust = mode;
    final nonce = RemoteJoin.newNonce();
    final sealed = await sealPlayOnTvJson(base, RemoteJoin.whoJson(name()),
        RemoteAad.join(mode, hello.id, hello.challenge));
    _sessionKey = await deriveRemoteSessionKey(base, hello.challenge, nonce);
    if (gen != _generation) return;
    try {
      ws.add(jsonEncode(RemoteJoin(
              mode: mode, nonce: nonce, sealed: sealed, publicKey: publicKey)
          .toJson()));
    } catch (_) {}
  }

  Future<void> _frame(List<int> data) async {
    final cipher = _cipher;
    if (cipher == null) return;
    final opened = await cipher.open(data);
    if (opened == null) return;
    final message = RemoteMessage.fromJson(opened.json);
    final now = _clock.elapsedMicroseconds;
    switch (message) {
      case RemoteAck(:final seq, :final handledMicros):
        final sent = _pending.remove(seq);
        if (sent != null) {
          latency.add(now - sent.at, handledMicros, press: sent.press);
          if (sent.press) notifyListeners();
        }
      case RemotePong(:final phoneMicros, :final handledMicros):
        latency.add(now - phoneMicros, handledMicros, press: false);
      case RemoteStateMessage(:final state):
        this.state = state;
        stateAge
          ..reset()
          ..start();
        notifyListeners();
      default:
        break;
    }
    // Acks that never came (a dropped frame): forgotten after 10 s.
    if (_pending.length > 64) {
      _pending.removeWhere((_, s) => now - s.at > 10000000);
    }
  }

  void _sendPing() =>
      _send(RemotePing(_clock.elapsedMicroseconds), press: false, track: false);

  /// Queues [m] (in order) and returns at once.
  void _send(RemoteMessage m, {bool press = false, bool track = true}) {
    final cipher = _cipher, ws = _ws;
    if (cipher == null || ws == null) return;
    final at = _clock.elapsedMicroseconds;
    _sendChain = _sendChain.then((_) async {
      if (_cipher != cipher) return;
      final sealed = await cipher.seal(m.toJson());
      if (track) _pending[sealed.seq] = (at: at, press: press);
      try {
        ws.add(sealed.frame);
      } catch (_) {}
    }).catchError((Object _) {});
  }

  /// A key ([RemoteKeys]): down when the finger lands, up when it lifts
  /// (the TV makes the repeats in between), or a [RemoteKeyAction.press].
  void key(int code, RemoteKeyAction action) =>
      _send(RemoteKey(code, action), press: action != RemoteKeyAction.up);

  void action(String id) => _send(RemoteAction(id), press: true);

  void open(String tab) => _send(RemoteOpen(tab), press: true);

  /// The phone's text box: the TV's field [field] gets [value] whole.
  void text(String field, String value, {bool submit = false}) =>
      _send(RemoteText(field, value, submit: submit));

  void reorder(List<String> tabs, List<String> more) {
    _send(RemoteReorder(tabs, more));
    // Shown at once; the TV's next state confirms it.
    final s = state;
    if (s != null) {
      final byId = {for (final t in s.tabs) t.id: t};
      state = RemoteState(
        now: s.now,
        section: s.section,
        tabs: [
          for (final id in tabs)
            if (byId[id] case final t?) RemoteTab(t.id, t.label),
          for (final id in more)
            if (byId[id] case final t?) RemoteTab(t.id, t.label, inMore: true),
        ],
        field: s.field,
        muted: s.muted,
        profile: s.profile,
        ready: s.ready,
      );
      notifyListeners();
    }
  }

  /// The page closes: a bye, then the socket.
  Future<void> close() async {
    _wanted = false;
    _generation++;
    _retry?.cancel();
    final ws = _ws, cipher = _cipher;
    if (ws != null && cipher != null) {
      try {
        final bye = await cipher.seal(const RemoteBye().toJson());
        ws.add(bye.frame);
      } catch (_) {}
    }
    await _drop();
    _set(RemoteStatus.idle);
  }

  Future<void> _drop() async {
    _ping?.cancel();
    _ping = null;
    final ws = _ws;
    _ws = null;
    _cipher = null;
    _sessionKey = null;
    _pending.clear();
    if (ws != null) {
      try {
        await ws.close().timeout(const Duration(seconds: 1));
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(close());
    super.dispose();
  }
}
