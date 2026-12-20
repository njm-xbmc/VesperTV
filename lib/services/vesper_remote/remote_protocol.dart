// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../play_on_tv/play_on_tv_protocol.dart' show randomPlayOnTvId;

/// **Vesper Remote** (owner, 2026-12-15; dev-notes/vesper-remote.md): a page
/// in VesperTV on a phone drives VesperTV on a TV on the same Wi-Fi. This
/// file is the wire format both sides share (no Flutter, unit-tested alone).
///
/// One WebSocket per open remote page, on the TV's Play on TV server
/// ([kRemotePath] on port 47632), so the TV's allowed phones and the sync's
/// trust are the same as Play on TV's (one switch for both).
///
/// 1. **Handshake** (text frames, once per socket): the TV sends a hello
///    with a one-time challenge ([RemoteHello]); the phone answers with its
///    trust mode (`sync` or `pair`), a nonce of its own and its name sealed
///    for that challenge ([RemoteJoin]). A phone the TV doesn't know yet is
///    asked about on the TV ("Allow …?"), as Play on TV does. Then both
///    sides derive one AES-256-GCM session key ([deriveRemoteSessionKey])
///    from the pair / sync key, the challenge and the phone's nonce.
/// 2. **Messages** (binary frames, [RemoteCipher]): `[seq 8][sealed][tag
///    16]`, the nonce made of the direction and the sequence number (never
///    twice under one key), a window against replays ([RemoteReplayWindow]).
///    No handshake per press: a key costs one frame each way (the ack).
///
/// Latency first (owner: "Emphasis on responses time between phone input and
/// TV response"): the TV acks each message with how long it took to dispatch
/// ([RemoteAck.handledMicros]), so the phone knows press -> TV key
/// ([RemoteLatency]) without the two clocks agreeing.
const String kRemotePath = '/vtv-play/remote';

/// In a TV's Play on TV features: it takes a remote.
const String kRemoteFeature = 'remote';

const int kRemoteVersion = 1;

/// How often the phone pings an idle socket: Wi-Fi power save on a phone
/// (and some boxes) adds 100-300 ms to the first packet after a quiet
/// moment; a packet every 2 s keeps the radio awake.
const Duration kRemotePingEvery = Duration(seconds: 2);

/// A socket quiet this long is dead (the phone pings every 2 s).
const Duration kRemoteQuietLimit = Duration(seconds: 10);

/// The TV sends its state at most this often (owner: at most 2 a second).
const Duration kRemoteStateGap = Duration(milliseconds: 500);

/// A key held down with no up (the phone vanished): let go after this.
const Duration kRemoteHoldLimit = Duration(seconds: 20);

/// The most a typed text may be (a search, a URL, a password).
const int kRemoteTextLimit = 2000;

// ------------------------------------------------------------- handshake

/// The TV's first frame: who it is and the challenge to seal for.
class RemoteHello {
  const RemoteHello({
    required this.id,
    required this.name,
    required this.publicKey,
    required this.challenge,
    this.syncTag = '',
  });

  /// The TV's Play on TV id and name.
  final String id, name;

  /// Its X25519 public key (base64url) and, on a sync, its sync tag.
  final String publicKey, syncTag;
  final String challenge;

  Map<String, Object?> toJson() => {
        'vtv': 'remote',
        'v': kRemoteVersion,
        'id': id,
        'n': name,
        'pub': publicKey,
        if (syncTag.isNotEmpty) 'st': syncTag,
        'c': challenge,
      };

  static RemoteHello? fromJson(Object? json) {
    if (json is! Map ||
        json['vtv'] != 'remote' ||
        json['id'] is! String ||
        json['pub'] is! String ||
        json['c'] is! String) {
      return null;
    }
    return RemoteHello(
      id: json['id'] as String,
      name: json['n'] is String ? json['n'] as String : '',
      publicKey: json['pub'] as String,
      syncTag: json['st'] is String ? json['st'] as String : '',
      challenge: json['c'] as String,
    );
  }
}

/// The phone's answer to [RemoteHello]: how it proves itself.
class RemoteJoin {
  const RemoteJoin({
    required this.mode,
    required this.nonce,
    required this.sealed,
    this.publicKey,
    this.keyId,
  });

  /// 'sync' (same sync: the sync's Play on TV key), 'pair' (an X25519
  /// pair key: [publicKey] says which phone) or 'web' (the web remote: the
  /// key from the TV's QR code, [keyId] says which; [WebRemoteKey]).
  final String mode;
  final String nonce;

  /// [RemoteJoin.whoJson] sealed with the pair / sync key for
  /// [RemoteAad.join] (a web join: [sealRemoteWebJson]).
  final String sealed;
  final String? publicKey;
  final String? keyId;

  Map<String, Object?> toJson() => {
        'm': mode,
        'n': nonce,
        'b': sealed,
        if (publicKey != null) 'pk': publicKey,
        if (keyId != null) 'kid': keyId,
      };

  static RemoteJoin? fromJson(Object? json) {
    if (json is! Map ||
        json['m'] is! String ||
        json['n'] is! String ||
        json['b'] is! String) {
      return null;
    }
    final nonce = json['n'] as String;
    if (nonce.length < 16 || nonce.length > 64) return null;
    return RemoteJoin(
      mode: json['m'] as String,
      nonce: nonce,
      sealed: json['b'] as String,
      publicKey: json['pk'] is String ? json['pk'] as String : null,
      keyId: json['kid'] is String && (json['kid'] as String).length <= 64
          ? json['kid'] as String
          : null,
    );
  }

  /// What is sealed: the phone's name and kind.
  static Map<String, Object?> whoJson(String name, {String kind = 'phone'}) =>
      {'n': name, 'k': kind, 't': DateTime.now().millisecondsSinceEpoch};

  static String newNonce() => randomPlayOnTvId(18);
}

/// Where the handshake's sealed box goes (the same seal as Play on TV's).
class RemoteAad {
  RemoteAad._();

  static String join(String mode, String tvId, String challenge) =>
      'vtv-remote/join/$mode/$tvId/$challenge';
}

/// What the TV says about the join (a text frame).
enum RemoteJoinResult {
  /// The session is on: binary frames from now.
  ok,

  /// The TV is asking the viewer about this phone (not the last word).
  asking,

  /// Not allowed (the viewer said no, an unknown key, a bad seal).
  refused,

  /// The TV is already asking about another phone.
  busy,

  /// No profile chosen yet on the TV (Who's watching?).
  notready,

  /// Play on TV (and so the remote) is off on that TV.
  off;

  static RemoteJoinResult parse(Object? code) =>
      RemoteJoinResult.values.firstWhere((r) => r.name == code,
          orElse: () => RemoteJoinResult.refused);
}

/// The session key both sides derive once the join is accepted: never the
/// pair / sync key itself, a new one per socket.
Future<List<int>> deriveRemoteSessionKey(
    List<int> baseKey, String challenge, String phoneNonce) async {
  final key = await Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
      secretKey: SecretKey(baseKey),
      nonce: utf8.encode('$challenge|$phoneNonce'),
      info: utf8.encode('vesper-remote-v1/session'));
  return key.extractBytes();
}

// ------------------------------------------------------------- web remote

/// The web remote's key (owner, 2026-12-15: "Vesper Remote on the web, no
/// app needed"): the TV's QR code opens `http://<tv>:<port>/remote#<this>`,
/// a page the TV serves itself. The fragment never reaches a server; the
/// page keeps it (localStorage, and the Home screen bookmark keeps the
/// URL). Scanning the TV's screen = being in the room: no "Allow?" on the
/// TV; Settings > Play on TV > Forget allowed phones forgets it.
class WebRemoteKey {
  const WebRemoteKey(
      {required this.tvId, required this.keyId, required this.key});

  /// The TV's Play on TV id (the page checks it is that TV).
  final String tvId;

  /// Which key (8 random bytes, base64url) and the key itself (32 bytes).
  final String keyId;
  final List<int> key;

  static WebRemoteKey create(String tvId) {
    final rng = Random.secure();
    return WebRemoteKey(
        tvId: tvId,
        keyId: randomPlayOnTvId(8),
        key: List<int>.generate(32, (_) => rng.nextInt(256)));
  }

  /// `<tvId>.<keyId>.<key>`: what follows the page's '#'.
  String get fragment =>
      '$tvId.$keyId.${base64Url.encode(key).replaceAll('=', '')}';

  /// How the TV's allowed list keeps it (device-only, never synced).
  String get stored =>
      '$_storedPrefix$keyId.${base64Url.encode(key).replaceAll('=', '')}';

  static const _storedPrefix = 'web:';

  /// An allowed-list key of a web remote: its id and key; null otherwise.
  static ({String keyId, List<int> key})? fromStored(String text) {
    if (!text.startsWith(_storedPrefix)) return null;
    final parts = text.substring(_storedPrefix.length).split('.');
    if (parts.length != 2 || parts[0].isEmpty) return null;
    try {
      final key = base64Url.decode(base64Url.normalize(parts[1]));
      return key.length == 32 ? (keyId: parts[0], key: key) : null;
    } catch (_) {
      return null;
    }
  }

  static WebRemoteKey? parse(String fragment) {
    final parts = fragment.split('.');
    if (parts.length != 3 || parts.any((p) => p.isEmpty)) return null;
    try {
      final key = base64Url.decode(base64Url.normalize(parts[2]));
      if (key.length != 32) return null;
      return WebRemoteKey(tvId: parts[0], keyId: parts[1], key: key);
    } catch (_) {
      return null;
    }
  }
}

const int _webSealVersion = 2;

/// The web join's box: `[2][nonce 12][ciphertext][tag 16]`, ChaCha20-
/// Poly1305 with the QR's key, [aad] = [RemoteAad.join] ('web'); base64url.
Future<String> sealRemoteWebJson(
    List<int> key, Map<String, Object?> json, String aad) async {
  final box = await Chacha20.poly1305Aead().encrypt(
      utf8.encode(jsonEncode(json)),
      secretKey: SecretKeyData(key),
      aad: utf8.encode(aad));
  return base64Url.encode([
    _webSealVersion,
    ...box.nonce,
    ...box.cipherText,
    ...box.mac.bytes
  ]).replaceAll('=', '');
}

/// [sealRemoteWebJson]'s message; null when it doesn't open.
Future<Map<String, Object?>?> openRemoteWebJson(
    List<int> key, String text, String aad) async {
  final List<int> blob;
  try {
    blob = base64Url.decode(base64Url.normalize(text));
  } catch (_) {
    return null;
  }
  if (blob.length < 1 + 12 + 16 || blob[0] != _webSealVersion) return null;
  try {
    final clear = await Chacha20.poly1305Aead().decrypt(
        SecretBox(blob.sublist(13, blob.length - 16),
            nonce: blob.sublist(1, 13),
            mac: Mac(blob.sublist(blob.length - 16))),
        secretKey: SecretKeyData(key),
        aad: utf8.encode(aad));
    final m = jsonDecode(utf8.decode(clear));
    return m is Map ? m.cast<String, Object?>() : null;
  } catch (_) {
    return null;
  }
}

// ----------------------------------------------------------------- frames

/// Which way a frame goes: part of its nonce, so the two directions never
/// share one under the session key.
enum RemoteDirection {
  toTv(1),
  toPhone(2);

  const RemoteDirection(this.byte);
  final int byte;
}

/// Seals and opens one session's frames: `[seq 8 bytes][ciphertext][tag
/// 16]`, AES-256-GCM, nonce `[direction][0 0 0][seq 8]`. [seal] counts its
/// own sequence numbers from 1; [open] refuses one seen before
/// ([RemoteReplayWindow]) and the other direction's frames.
class RemoteCipher {
  RemoteCipher(List<int> sessionKey,
      {required this.sending, required this.receiving, bool web = false})
      : _key = SecretKeyData(List<int>.of(sessionKey)),
        _aes = web ? Chacha20.poly1305Aead() : AesGcm.with256bits();

  final SecretKeyData _key;
  final RemoteDirection sending, receiving;

  /// AES-256-GCM for the app; ChaCha20-Poly1305 (RFC 8439) for the web
  /// remote, whose page seals in plain JavaScript (an http page on the
  /// Wi-Fi has no WebCrypto): same nonces, tags and frames.
  final Cipher _aes;
  final _window = RemoteReplayWindow();
  int _next = 1;

  static final _aad = utf8.encode('vtv-remote/$kRemoteVersion');

  /// The next frame's sequence number.
  int get nextSeq => _next;

  static List<int> _nonce(RemoteDirection d, int seq) {
    final n = Uint8List(12);
    n[0] = d.byte;
    ByteData.sublistView(n).setUint64(4, seq);
    return n;
  }

  /// [json] as the next frame, and its sequence number.
  Future<({int seq, Uint8List frame})> seal(Map<String, Object?> json) async {
    final seq = _next++;
    final box = await _aes.encrypt(utf8.encode(jsonEncode(json)),
        secretKey: _key, nonce: _nonce(sending, seq), aad: _aad);
    final out = Uint8List(8 + box.cipherText.length + 16);
    ByteData.sublistView(out).setUint64(0, seq);
    out.setRange(8, 8 + box.cipherText.length, box.cipherText);
    out.setRange(8 + box.cipherText.length, out.length, box.mac.bytes);
    return (seq: seq, frame: out);
  }

  /// The frame's sequence number and message; null when it doesn't open
  /// (another key, the other direction, damaged) or was seen before.
  Future<({int seq, Map<String, Object?> json})?> open(List<int> frame) async {
    if (frame.length < 8 + 16 + 2) return null;
    final bytes = frame is Uint8List ? frame : Uint8List.fromList(frame);
    final seq = ByteData.sublistView(bytes).getUint64(0);
    if (seq <= 0 || !_window.check(seq)) return null;
    final List<int> clear;
    try {
      clear = await _aes.decrypt(
          SecretBox(Uint8List.sublistView(bytes, 8, bytes.length - 16),
              nonce: _nonce(receiving, seq),
              mac: Mac(Uint8List.sublistView(bytes, bytes.length - 16))),
          secretKey: _key,
          aad: _aad);
    } catch (_) {
      return null;
    }
    // Only a frame that opened counts as seen: a forged one can't burn a
    // number the real sender will use.
    if (!_window.accept(seq)) return null;
    try {
      final m = jsonDecode(utf8.decode(clear));
      return m is Map ? (seq: seq, json: m.cast<String, Object?>()) : null;
    } catch (_) {
      return null;
    }
  }
}

/// The last [size] sequence numbers seen (IPsec's sliding window): a frame
/// seen before, or older than the window, is refused. The socket keeps
/// frames in order, so in practice each is just higher than the last; the
/// window is the rule should that ever not hold.
class RemoteReplayWindow {
  static const size = 64;

  int _top = 0;

  /// Bit i = [_top] - i seen. Bit 63 is the sign bit; the shifts below
  /// never depend on it.
  int _seen = 0;

  int get top => _top;

  /// Would take [seq] (doesn't record it).
  bool check(int seq) {
    if (seq <= 0) return false;
    if (seq > _top) return true;
    final back = _top - seq;
    if (back >= size) return false;
    return (_seen >> back) & 1 == 0;
  }

  /// Records [seq]; false when [check] would have refused it.
  bool accept(int seq) {
    if (!check(seq)) return false;
    if (seq > _top) {
      final shift = seq - _top;
      _seen = shift >= size ? 1 : (_seen << shift) | 1;
      _top = seq;
    } else {
      _seen |= 1 << (_top - seq);
    }
    return true;
  }
}

// --------------------------------------------------------------- messages

/// A key's part of a press: down, up, or both at once (a tap).
enum RemoteKeyAction {
  down('d'),
  up('u'),
  press('p');

  const RemoteKeyAction(this.code);
  final String code;

  static RemoteKeyAction? parse(Object? code) =>
      values.where((a) => a.code == code).firstOrNull;
}

/// Android key codes the phone sends (the TV's own remote's keys).
class RemoteKeys {
  RemoteKeys._();
  static const up = 19, down = 20, left = 21, right = 22, ok = 23;
  static const back = 4;
  static const playPause = 85, rewind = 89, fastForward = 90;
  static const channelUp = 166, channelDown = 167;
  static const info = 165, guide = 172, menu = 82;
  static const enter = 66, del = 67;

  /// 0-9 = 7..16.
  static int digit(int n) => 7 + n.clamp(0, 9);

  /// What the TV takes: arrows, OK, Back, media, channel, info / guide /
  /// menu, digits, Enter / Delete. Anything else is dropped (never a key
  /// that leaves VesperTV: no Home, power or volume).
  static bool allowed(int code) =>
      (code >= 19 && code <= 23) ||
      (code >= 7 && code <= 16) ||
      const {
        back,
        playPause,
        rewind,
        fastForward,
        channelUp,
        channelDown,
        info,
        guide,
        menu,
        enter,
        del,
        126, // media play
        127, // media pause
      }.contains(code);
}

/// The VesperTV actions the keys row / play row use beyond plain keys:
/// [RemoteButtons] action ids, plus [mute] (VesperTV's own sound).
class RemoteActions {
  RemoteActions._();
  static const home = 'home';
  static const recall = 'opt:recall';
  static const options = 'options';
  static const mute = 'mute';
  static const skipBack = 'rewind';
  static const skipAhead = 'fast_forward';
  static const lastChannel = 'last_channel';

  /// The now-on card: full screen on what the TV plays (nothing when
  /// nothing plays or the player is already open).
  static const fullScreen = 'full_screen';

  /// The Settings tile: the TV's Settings, through its PIN as on the TV.
  static const settings = 'settings';

  /// Volume - / + / Mute (owner, 2026-12-16): the box's own volume on an
  /// Android TV box, the player's on Apple TV and computers
  /// ([RemoteState.volume]). A TV that doesn't offer it never says so, and
  /// the phone shows no volume keys; an older TV ignores the actions.
  static const volumeUp = 'volume_up';
  static const volumeDown = 'volume_down';
  static const volumeMute = 'volume_mute';

  static const allowed = {
    home,
    recall,
    options,
    mute,
    skipBack,
    skipAhead,
    lastChannel,
    fullScreen,
    settings,
    volumeUp,
    volumeDown,
    volumeMute,
    'guide',
    'info',
    'play_pause',
    'channel_up',
    'channel_down',
    'subtitles',
    'audio_next',
  };
}

/// One message, as sent inside a frame: `y` = its type.
sealed class RemoteMessage {
  const RemoteMessage();

  Map<String, Object?> toJson();

  static RemoteMessage? fromJson(Map<String, Object?> json) {
    switch (json['y']) {
      case 'k':
        final code = json['c'];
        final action = RemoteKeyAction.parse(json['a']);
        if (code is! num || action == null) return null;
        return RemoteKey(code.toInt(), action);
      case 'a':
        final id = json['i'];
        return id is String ? RemoteAction(id) : null;
      case 'o':
        final id = json['i'];
        return id is String ? RemoteOpen(id) : null;
      case 't':
        final field = json['f'], value = json['v'];
        if (field is! String || value is! String) return null;
        return RemoteText(
            field,
            value.length > kRemoteTextLimit
                ? value.substring(0, kRemoteTextLimit)
                : value,
            submit: json['s'] == true);
      case 'r':
        final tabs = json['tabs'], more = json['more'];
        if (tabs is! List || more is! List) return null;
        return RemoteReorder([for (final t in tabs.take(32)) '$t'],
            [for (final t in more.take(32)) '$t']);
      case 'p':
        final t = json['t'];
        return RemotePing(t is num ? t.toInt() : 0);
      case 'x':
        return const RemoteBye();
      case 'ack':
        final q = json['q'], d = json['d'];
        if (q is! num) return null;
        return RemoteAck(q.toInt(), d is num ? d.toInt() : 0);
      case 'po':
        final t = json['t'], d = json['d'];
        return RemotePong(t is num ? t.toInt() : 0, d is num ? d.toInt() : 0);
      case 's':
        return RemoteStateMessage(RemoteState.fromJson(json));
      case 'sq':
        final q = json['q'], step = json['s'], values = json['v'];
        if (q is! num || step is! String || step.length > 40) return null;
        return RemoteSetupAsk(q.toInt(), step,
            values is Map ? Map<String, Object?>.from(values) : const {},
            go: json['go'] == true);
      case 'sa':
        final q = json['q'];
        if (q is! num) return null;
        return RemoteSetupAnswer(q.toInt(),
            ok: json['ok'] == true,
            error: json['e'] is String ? json['e'] as String : null,
            extra: json['x'] is Map
                ? Map<String, Object?>.from(json['x'] as Map)
                : const {});
      case 'ss':
        return RemoteSetupState(Map<String, Object?>.of(json)..remove('y'));
    }
    return null;
  }
}

// --------------------------------------------------- setup through a phone

/// Phone -> TV, setup through a phone (dev-notes/phone-setup.md): apply
/// [step] with [values] ([go]: only "the phone is on this step now", for
/// the TV's list). [q] comes back in the answer.
class RemoteSetupAsk extends RemoteMessage {
  const RemoteSetupAsk(this.q, this.step, this.values, {this.go = false});
  final int q;
  final String step;
  final Map<String, Object?> values;
  final bool go;
  @override
  Map<String, Object?> toJson() =>
      {'y': 'sq', 'q': q, 's': step, 'v': values, if (go) 'go': true};
}

/// TV -> phone: how [RemoteSetupAsk] [q] went: [error] in the TV's
/// language when it didn't (a wrong password...), [extra] for the step
/// (the groups page's link).
class RemoteSetupAnswer extends RemoteMessage {
  const RemoteSetupAnswer(this.q,
      {required this.ok, this.error, this.extra = const {}});
  final int q;
  final bool ok;
  final String? error;
  final Map<String, Object?> extra;
  @override
  Map<String, Object?> toJson() => {
        'y': 'sa',
        'q': q,
        'ok': ok,
        if (error != null) 'e': error,
        if (extra.isNotEmpty) 'x': extra,
      };
}

/// TV -> phone: the setup's steps, what each has, the choices
/// (PhoneSetup.state()).
class RemoteSetupState extends RemoteMessage {
  const RemoteSetupState(this.state);
  final Map<String, Object?> state;
  @override
  Map<String, Object?> toJson() => {'y': 'ss', ...state};
}

/// Phone -> TV: a key ([RemoteKeys]) going down, up, or a tap.
class RemoteKey extends RemoteMessage {
  const RemoteKey(this.code, this.action);
  final int code;
  final RemoteKeyAction action;
  @override
  Map<String, Object?> toJson() => {'y': 'k', 'c': code, 'a': action.code};
}

/// Phone -> TV: a VesperTV action ([RemoteActions]).
class RemoteAction extends RemoteMessage {
  const RemoteAction(this.id);
  final String id;
  @override
  Map<String, Object?> toJson() => {'y': 'a', 'i': id};
}

/// Phone -> TV: open main tab [tab] (`AppPreferences.mainTabIds`).
class RemoteOpen extends RemoteMessage {
  const RemoteOpen(this.tab);
  final String tab;
  @override
  Map<String, Object?> toJson() => {'y': 'o', 'i': tab};
}

/// Phone -> TV: the whole text of the TV's focused field [field]
/// ([RemoteField.id]); [submit] = its action key (Search, Done) after.
class RemoteText extends RemoteMessage {
  const RemoteText(this.field, this.value, {this.submit = false});
  final String field, value;
  final bool submit;
  @override
  Map<String, Object?> toJson() =>
      {'y': 't', 'f': field, 'v': value, if (submit) 's': true};
}

/// Phone -> TV: the main tabs' new order (the TV viewer's
/// `vesper_tab_order`: [tabs] in the pill, [more] in More).
class RemoteReorder extends RemoteMessage {
  const RemoteReorder(this.tabs, this.more);
  final List<String> tabs, more;
  @override
  Map<String, Object?> toJson() => {'y': 'r', 'tabs': tabs, 'more': more};
}

/// Phone -> TV every [kRemotePingEvery]: [phoneMicros] comes back in the
/// [RemotePong].
class RemotePing extends RemoteMessage {
  const RemotePing(this.phoneMicros);
  final int phoneMicros;
  @override
  Map<String, Object?> toJson() => {'y': 'p', 't': phoneMicros};
}

/// Phone -> TV: the page closes.
class RemoteBye extends RemoteMessage {
  const RemoteBye();
  @override
  Map<String, Object?> toJson() => {'y': 'x'};
}

/// TV -> phone: message [seq] handled, [handledMicros] after it arrived
/// (opened, dispatched to the activity / run).
class RemoteAck extends RemoteMessage {
  const RemoteAck(this.seq, this.handledMicros);
  final int seq, handledMicros;
  @override
  Map<String, Object?> toJson() => {'y': 'ack', 'q': seq, 'd': handledMicros};
}

/// TV -> phone: a [RemotePing]'s answer.
class RemotePong extends RemoteMessage {
  const RemotePong(this.phoneMicros, this.handledMicros);
  final int phoneMicros, handledMicros;
  @override
  Map<String, Object?> toJson() =>
      {'y': 'po', 't': phoneMicros, 'd': handledMicros};
}

/// TV -> phone: what the TV shows now ([RemoteState]).
class RemoteStateMessage extends RemoteMessage {
  const RemoteStateMessage(this.state);
  final RemoteState state;
  @override
  Map<String, Object?> toJson() => {'y': 's', ...state.toJson()};
}

// ------------------------------------------------------------------ state

/// What the TV plays, for the page's "On the TV now" card.
class RemoteNow {
  const RemoteNow({
    required this.kind,
    required this.title,
    this.subtitle = '',
    this.logo = '',
    this.startMs = 0,
    this.endMs = 0,
    this.positionMs = 0,
    this.durationMs = 0,
    this.paused = false,
  });

  /// 'live', 'catchup', 'movie' (any file: a movie, an episode, a Media Hub
  /// title, a recording), 'music' (V-Musik).
  final String kind;

  /// The channel / movie / episode / song.
  final String title;

  /// The programme on now (live), the show (episode), the artist (music).
  final String subtitle;

  /// A logo or cover address (http(s) only).
  final String logo;

  /// A live programme's start / end (epoch ms; 0 = none known).
  final int startMs, endMs;

  /// A file's place and length (0 = none known).
  final int positionMs, durationMs;
  final bool paused;

  Map<String, Object?> toJson() => {
        'k': kind,
        't': title,
        if (subtitle.isNotEmpty) 'u': subtitle,
        if (logo.isNotEmpty) 'l': logo,
        if (startMs > 0) 'a': startMs,
        if (endMs > 0) 'b': endMs,
        if (positionMs > 0) 'p': positionMs,
        if (durationMs > 0) 'd': durationMs,
        if (paused) 'z': true,
      };

  static RemoteNow? fromJson(Object? json) {
    if (json is! Map || json['k'] is! String || json['t'] is! String) {
      return null;
    }
    int n(String k) => json[k] is num ? (json[k] as num).toInt() : 0;
    final logo = json['l'] is String ? json['l'] as String : '';
    return RemoteNow(
      kind: json['k'] as String,
      title: json['t'] as String,
      subtitle: json['u'] is String ? json['u'] as String : '',
      logo:
          logo.startsWith('http://') || logo.startsWith('https://') ? logo : '',
      startMs: n('a'),
      endMs: n('b'),
      positionMs: n('p'),
      durationMs: n('d'),
      paused: json['z'] == true,
    );
  }

  /// The same thing on screen: the card crossfades only when this changes.
  String get identity => '$kind|$title|$subtitle|$logo';
}

/// One main tab on the TV, as its pill shows it.
class RemoteTab {
  const RemoteTab(this.id, this.label, {this.inMore = false});

  /// `AppPreferences.mainTabIds`.
  final String id;

  /// Its English label (each side translates it): 'Recordings' or
  /// 'Downloads' for 'recordings', the TV tab's own label.
  final String label;
  final bool inMore;

  Map<String, Object?> toJson() => {'i': id, 'l': label, if (inMore) 'm': true};

  static RemoteTab? fromJson(Object? json) {
    if (json is! Map || json['i'] is! String) return null;
    return RemoteTab(
        json['i'] as String, json['l'] is String ? json['l'] as String : '',
        inMore: json['m'] == true);
  }
}

/// The TV's focused text field ([TvTextFieldGate]), for the phone's text box.
class RemoteField {
  const RemoteField({
    required this.id,
    this.kind = 'text',
    this.label = '',
    this.action = 'done',
    this.value = '',
  });

  /// Changes with every field that takes focus: text for an old field is
  /// dropped.
  final String id;

  /// 'text', 'password', 'number', 'url', 'email'.
  final String kind;

  /// The field's label or hint, as the TV shows it.
  final String label;

  /// Its action key: 'search', 'done', 'next', 'go', 'send'.
  final String action;

  /// What's in it now; never a password's.
  final String value;

  bool get secret => kind == 'password';

  Map<String, Object?> toJson() => {
        'id': id,
        'k': kind,
        if (label.isNotEmpty) 'l': label,
        'a': action,
        if (value.isNotEmpty && !secret) 'v': value,
      };

  static RemoteField? fromJson(Object? json) {
    if (json is! Map || json['id'] is! String) return null;
    final kind = json['k'] is String ? json['k'] as String : 'text';
    return RemoteField(
      id: json['id'] as String,
      kind: kind,
      label: json['l'] is String ? json['l'] as String : '',
      action: json['a'] is String ? json['a'] as String : 'done',
      value:
          kind != 'password' && json['v'] is String ? json['v'] as String : '',
    );
  }
}

/// What the TV shows now: sent on change, at most every [kRemoteStateGap].
class RemoteState {
  const RemoteState({
    this.now,
    this.section = '',
    this.tabs = const [],
    this.field,
    this.muted = false,
    this.profile = '',
    this.ready = true,
    this.volume = '',
    this.volumeLevel,
    this.volumeMuted = false,
  });

  final RemoteNow? now;

  /// Whose volume the phone's Volume keys change: 'system' (an Android TV
  /// box's media volume), 'player' (VesperTV's player: Apple TV, computers)
  /// or '' (no volume keys: an older TV).
  final String volume;

  /// That volume, 0-100, when known.
  final int? volumeLevel;
  final bool volumeMuted;

  /// The main tab on screen ('TV', 'sports', 'player'...; '' = unknown).
  final String section;

  /// The tabs the TV's pill shows, in order, then the ones in More.
  final List<RemoteTab> tabs;
  final RemoteField? field;

  /// VesperTV's own sound is off.
  final bool muted;

  /// The TV's viewer profile.
  final String profile;

  /// A profile is chosen and the TV home is up.
  final bool ready;

  Map<String, Object?> toJson() => {
        if (now != null) 'now': now!.toJson(),
        if (section.isNotEmpty) 'sec': section,
        'tabs': [for (final t in tabs) t.toJson()],
        if (field != null) 'fld': field!.toJson(),
        if (muted) 'mu': true,
        if (profile.isNotEmpty) 'pr': profile,
        if (!ready) 'nr': true,
        if (volume.isNotEmpty) 'vo': volume,
        if (volumeLevel != null) 'vl': volumeLevel,
        if (volumeMuted) 'vm': true,
      };

  static RemoteState fromJson(Map<String, Object?> json) {
    final tabs = json['tabs'];
    return RemoteState(
      now: RemoteNow.fromJson(json['now']),
      section: json['sec'] is String ? json['sec'] as String : '',
      tabs: [
        if (tabs is List)
          for (final t in tabs.take(32))
            if (RemoteTab.fromJson(t) case final tab?) tab
      ],
      field: RemoteField.fromJson(json['fld']),
      muted: json['mu'] == true,
      profile: json['pr'] is String ? json['pr'] as String : '',
      ready: json['nr'] != true,
      volume: switch (json['vo']) {
        'system' => 'system',
        'player' => 'player',
        _ => '',
      },
      volumeLevel:
          json['vl'] is int ? (json['vl'] as int).clamp(0, 100) : null,
      volumeMuted: json['vm'] == true,
    );
  }

  /// The pill's tabs and More's, in order.
  List<RemoteTab> get pillTabs => [
        for (final t in tabs)
          if (!t.inMore) t
      ];
  List<RemoteTab> get moreTabs => [
        for (final t in tabs)
          if (t.inMore) t
      ];
}

// ---------------------------------------------------------------- latency

/// Press -> TV key, as the phone measures it: a message's round trip
/// ([rttMicros]) and how long the TV took with it ([handledMicros], from
/// its ack). The way out is about half of the network part, so press ->
/// key = (round trip - TV time) / 2 + TV time. The two clocks never have to
/// agree.
class RemoteLatency {
  RemoteLatency({this.keep = 200});

  /// How many recent samples count.
  final int keep;

  final _press = <int>[];
  final _rtt = <int>[];
  int _count = 0;

  /// Every sample added since the start (not only the kept ones).
  int get count => _count;

  static int pressToKey(int rttMicros, int handledMicros) {
    final tv = handledMicros.clamp(0, rttMicros);
    return (rttMicros - tv) ~/ 2 + tv;
  }

  /// A press's ack ([press] true) or a ping's pong (round trip only).
  void add(int rttMicros, int handledMicros, {bool press = true}) {
    if (rttMicros < 0) return;
    _count++;
    _rtt.add(rttMicros);
    if (_rtt.length > keep) _rtt.removeAt(0);
    if (press) {
      _press.add(pressToKey(rttMicros, handledMicros));
      if (_press.length > keep) _press.removeAt(0);
    }
  }

  static int? _percentile(List<int> samples, double p) {
    if (samples.isEmpty) return null;
    final sorted = [...samples]..sort();
    final i = ((sorted.length - 1) * p).round();
    return sorted[i];
  }

  /// Press -> TV key, microseconds (null = no press yet).
  int? get p50 => _percentile(_press, 0.5);
  int? get p90 => _percentile(_press, 0.9);
  int? get last => _press.isEmpty ? null : _press.last;

  /// Round trips (presses and pings).
  int? get rttP50 => _percentile(_rtt, 0.5);
  int? get rttP90 => _percentile(_rtt, 0.9);
  int get presses => _press.length;

  static String ms(int? micros) =>
      micros == null ? '-' : (micros / 1000).toStringAsFixed(1);

  /// The page's debug line and the Send log's: "press -> TV 12.3 ms
  /// (p50 11.0, p90 18.4, 42 presses) · round trip p50 20.1".
  String get summary => 'press -> TV ${ms(last)} ms '
      '(p50 ${ms(p50)}, p90 ${ms(p90)}, $presses presses) · '
      'round trip p50 ${ms(rttP50)}, p90 ${ms(rttP90)} ms';

  void clear() {
    _press.clear();
    _rtt.clear();
  }
}

/// A short random id (a field's, a session's).
String randomRemoteId() {
  final rng = Random.secure();
  return List<int>.generate(6, (_) => rng.nextInt(256))
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
}
