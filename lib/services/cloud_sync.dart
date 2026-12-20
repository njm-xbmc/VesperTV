import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:crypto/crypto.dart' show sha256;
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import 'cloud_transfer.dart';
import 'device_transfer.dart' show TransferError, TransferException;
import 'phone_pairing_service.dart' show kRelayAppHeaders;
import 'sync_merge.dart';
import 'sync_profile_match.dart';
import '../utils/constants.dart';

/// Cloud sync: no account, no login (owner policy). Devices that share a
/// random **sync secret** keep one encrypted snapshot on the relay
/// (`/api/sync/<id>`, tools/pair_relay/relay.py) and merge it with their
/// own data on the device (sync_merge.dart). Design, phases and what
/// syncs: dev-notes/cloud-sync.md.
///
/// - The secret never leaves a linked device except inside a short-lived
///   **link code** upload (the Transfer vault, 10 minutes) or as the
///   **recovery code** the user writes down.
/// - The relay sees an opaque id, a hashed write token, a version number
///   and ciphertext; it deletes a sync 3 months after the last check-in.

/// Bytes of a sync secret: 128 bits, 26 recovery-code characters.
const int kSyncSecretLength = 16;

/// How long a link code stays valid on the vault.
const Duration kSyncLinkLifetime = Duration(minutes: 10);

const int _snapshotSchema = 1;
const Duration _timeout = Duration(seconds: 30);

List<int> newSyncSecret() {
  final rng = Random.secure();
  return List.generate(kSyncSecretLength, (_) => rng.nextInt(256));
}

// ------------------------------------------------------------ recovery code

/// Crockford base32: no I, L, O, U, so the code reads back unambiguously.
const _crockford = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

/// The secret as a recovery code: "ABCD-EFGH-…" (26 characters).
String syncRecoveryCode(List<int> secret) {
  var bits = 0, value = 0;
  final out = StringBuffer();
  for (final byte in secret) {
    value = (value << 8) | byte;
    bits += 8;
    while (bits >= 5) {
      bits -= 5;
      out.write(_crockford[(value >> bits) & 31]);
    }
    value &= (1 << bits) - 1;
  }
  if (bits > 0) out.write(_crockford[(value << (5 - bits)) & 31]);
  final s = out.toString();
  return [
    for (var i = 0; i < s.length; i += 4) s.substring(i, min(i + 4, s.length))
  ].join('-');
}

/// The secret a typed recovery code stands for, or null. Case, spaces and
/// dashes don't matter; O/I/L read as 0/1/1 like Crockford says.
List<int>? parseSyncRecoveryCode(String code) {
  final clean = code
      .toUpperCase()
      .replaceAll(RegExp(r'[\s-]'), '')
      .replaceAll('O', '0')
      .replaceAll(RegExp('[IL]'), '1');
  const need = (kSyncSecretLength * 8 + 4) ~/ 5;
  if (clean.length != need) return null;
  var bits = 0, value = 0;
  final out = <int>[];
  for (final ch in clean.split('')) {
    final d = _crockford.indexOf(ch);
    if (d < 0) return null;
    value = (value << 5) | d;
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      out.add((value >> bits) & 255);
    }
    value &= (1 << bits) - 1;
  }
  return out.length == kSyncSecretLength ? out : null;
}

// --------------------------------------------------------------- link code

/// Puts [secret] on the vault under a new 16-digit code for
/// [kSyncLinkLifetime]; one other device types the code to join (the
/// relay deletes it on the first download). [server]: where the sync lives
/// when it isn't our relay (a Tuliprox, with its sign-in: the upload is
/// sealed with the code). Throws [TransferException].
Future<CloudTransfer> uploadSyncLink(List<int> secret, {SyncServer? server}) =>
    uploadCloudTransfer({
      'secret': base64Url.encode(secret),
      if (server != null) 'server': server.toJson(),
    }, kSyncLinkLifetime, kind: 'sync-link', once: true);

/// What a link code holds: the secret, and the sync's server when it isn't
/// our relay. Throws [TransferException] (`notFound` = wrong or expired
/// code, `invalid` = a Transfer code, not a link code).
Future<({List<int> secret, SyncServer? server})> downloadSyncLink(
    String code) async {
  final data = await downloadCloudTransfer(code, kind: 'sync-link');
  try {
    final secret = base64Url.decode(data['secret'] as String);
    if (secret.length == kSyncSecretLength) {
      return (secret: secret, server: SyncServer.fromJson(data['server']));
    }
  } catch (_) {}
  throw const TransferException(TransferError.invalid);
}

// ------------------------------------------------------------ relay client

/// The server's copy: its version (0 = none yet) and snapshot.
class SyncRemote {
  const SyncRemote(this.version, this.snapshot);
  final int version;

  /// Null when unchanged since the version asked about (304).
  final SyncSnapshot? snapshot;
}

/// The sync code was reset on another device: this secret is dead, the
/// device must be linked again.
class SyncRevoked implements Exception {
  const SyncRevoked();
}

/// The sync already has [max] devices (relay `SYNC_MAX_DEVICES`); one of
/// them must stop syncing first. A device silent for 30 days frees its
/// slot on its own.
class SyncDeviceLimit implements Exception {
  const SyncDeviceLimit(this.max);
  final int max;
}

/// Most devices one sync takes (the relay's `SYNC_MAX_DEVICES`: 6 since
/// 2026-12-18, 4 before); used when its answer doesn't say.
const int kSyncMaxDevices = 6;

/// Another device removed this one in Devices on this sync: it stops
/// syncing (linked again, it gets a new id and a place).
class SyncRemoved implements Exception {
  const SyncRemoved();
}

/// The relay's id for a device's place: what it keeps of the device id
/// (relay.py `_device_hash`), never the id itself.
String syncDeviceSlot(String deviceId) =>
    sha256.convert(ascii.encode(deviceId)).toString().substring(0, 32);

/// What a device says about itself in Devices on this sync (Reddit user,
/// 2026-11-29: "How can I see which devices are limited"). It travels
/// sealed with the sync's key (`X-Sync-Label`): the relay keeps it beside
/// the place without being able to read it.
class SyncDeviceLabel {
  const SyncDeviceLabel(
      {required this.name,
      this.kind = 'other',
      this.app = '',
      this.playId,
      this.lanHost,
      this.lanPort,
      this.features,
      this.syncFeatures});

  /// "onn 4K Pro Streaming Device", "Apple TV", "Windows · DESKTOP-1".
  final String name;

  /// 'tv', 'phone', 'computer' or 'other': the row's icon.
  final String kind;

  /// VesperTV's version on it ("1.0.74").
  final String app;

  /// Play on TV (play_on_tv_protocol.dart), while it listens: its Play on
  /// TV id and where its Wi-Fi server was last ("192.168.1.20", 47632), so
  /// a phone of the sync on the same Wi-Fi goes straight there. Sealed like
  /// the rest: the relay never reads the address.
  final String? playId;
  final String? lanHost;
  final int? lanPort;

  /// What that TV takes (play_on_tv_protocol.dart's features); null = a
  /// build from before the list.
  final List<String>? features;

  /// What this build of the sync knows (`kProfileSyncFeature`, ...); null = a
  /// build from before profile syncs (2026-12-17).
  final List<String>? syncFeatures;

  /// This label with Play on TV's part ([playId] null = none).
  SyncDeviceLabel withPlayOnTv(
          {String? playId,
          String? lanHost,
          int? lanPort,
          List<String>? features}) =>
      SyncDeviceLabel(
          name: name,
          kind: kind,
          app: app,
          playId: playId,
          lanHost: playId == null ? null : lanHost,
          lanPort: playId == null ? null : lanPort,
          features: playId == null ? null : features,
          syncFeatures: syncFeatures);

  String encode() => jsonEncode({
        'n': name.length > 60 ? name.substring(0, 60) : name,
        'k': kind,
        if (app.isNotEmpty) 'a': app,
        if (playId != null) 'r': playId,
        if (playId != null && lanHost != null) 'h': lanHost,
        if (playId != null && lanPort != null) 'p': lanPort,
        if (playId != null && features != null) 'f': features,
        if (syncFeatures != null) 's': syncFeatures,
      });

  static SyncDeviceLabel? decode(String text) {
    try {
      final m = jsonDecode(text);
      if (m is! Map || m['n'] is! String) return null;
      return SyncDeviceLabel(
          name: m['n'] as String,
          kind: m['k'] is String ? m['k'] as String : 'other',
          app: m['a'] is String ? m['a'] as String : '',
          playId: m['r'] is String ? m['r'] as String : null,
          lanHost: m['h'] is String ? m['h'] as String : null,
          lanPort: m['p'] is num ? (m['p'] as num).toInt() : null,
          features: m['f'] is List
              ? [
                  for (final f in m['f'] as List)
                    if (f is String) f
                ]
              : null,
          syncFeatures: m['s'] is List
              ? [
                  for (final f in m['s'] as List)
                    if (f is String) f
                ]
              : null);
    } catch (_) {
      return null;
    }
  }
}

/// One place on the sync as the relay lists it.
class SyncDeviceSlot {
  const SyncDeviceSlot(
      {required this.id,
      required this.seen,
      this.you = false,
      this.label,
      this.playOnline = false});

  /// [syncDeviceSlot] of the device's id.
  final String id;

  /// Its last check-in (the relay notes it at most once an hour).
  final DateTime seen;

  /// The device asking.
  final bool you;

  /// Null: a device that sends no name yet (1.0.73 and older).
  final SyncDeviceLabel? label;

  /// Play on TV: VesperTV is open there and takes messages through the
  /// relay now (its long-poll, tools/pair_relay/play_link.py).
  final bool playOnline;
}

/// Devices on this sync: the places in use, most recently seen first.
class SyncDeviceSlots {
  const SyncDeviceSlots(this.max, this.devices);
  final int max;
  final List<SyncDeviceSlot> devices;
}

/// Sealed labels by sync id + text: sealing gives new bytes each time,
/// and a new label makes the relay rewrite its notes.
final _sealedLabels = <String, String>{};

/// A random id for this device's slot on the relay (not tied to the
/// hardware; a new one after Stop syncing).
String newSyncDeviceId() => base64Url
    .encode(List.generate(16, (_) => Random.secure().nextInt(256)))
    .replaceAll('=', '');

/// Another device uploaded since the version this one merged against.
class SyncConflict implements Exception {
  const SyncConflict(this.current);
  final int current;
}

/// Where a sync lives. Null in [SyncState] = our relay (`/api/sync` on
/// [cloudTransferBase], at most [kSyncMaxDevices] devices); else the
/// viewer's own Tuliprox, whose Player API keeps VesperTV's sync since
/// 3.3.215 (uzumaki's PR #1018; owner 2026-12-01: "they could sync as many
/// devices as they wish"): the same routes under [root], no device limit.
/// Or the viewer's Dispatcharr ([dispatcharr]): its App Data store (0.33+,
/// one JSON object per app per user) holds the sealed blob; see
/// [SyncClient]'s App Data part. The sync still holds everything (every
/// playlist, Tuliprox or not): the server only stores one blob sealed on the
/// device (AES-256-GCM, keys from the sync secret) that it can't read.
class SyncServer {
  const SyncServer(this.root,
      {this.tuliprox = false,
      this.dispatcharr = false,
      this.base = '',
      this.user = '',
      this.pass = ''});

  /// The Dispatcharr at [server] (Settings > Dispatcharr's address), signed
  /// in with that account's API key.
  factory SyncServer.dispatcharrAt(String server,
      {required String apiKey, String user = ''}) {
    final base = server.replaceFirst(RegExp(r'/+$'), '');
    return SyncServer('$base/api/accounts/users/me/app-data',
        dispatcharr: true, base: base, user: user, pass: apiKey);
  }

  /// Absolute address the sync's routes sit under, no trailing slash:
  /// `<root>/<id>`, `<root>/<id>/device`, `<root>/<id>/devices[/<slot>]`.
  final String root;

  /// A Tuliprox: its requests carry a playlist user's Player API sign-in
  /// ([authFor]) as [user] on [base].
  final bool tuliprox;

  /// A Dispatcharr: [base] is its address, [pass] the account's API key
  /// (`X-API-Key`), [user] its user name (for Settings only). The key
  /// travels sealed like a Tuliprox's password.
  final bool dispatcharr;

  /// The Tuliprox's Player API address (`https://host[:port]/<web ui
  /// path>`) and the playlist user it signs in as. The password travels
  /// only sealed, like the playlist's own: in the sync's data (the note
  /// that moves the other devices), a link code (sealed on the vault) and
  /// this device's sync state file. So a device without that playlist can
  /// join too.
  final String base, user, pass;

  /// For Settings: `tv.example.com` (never the path or the login).
  String get host => Uri.tryParse(root)?.host ?? '';

  /// Our relay's routes.
  static String get relayRoot => '$cloudTransferBase/api/sync';

  /// Sign-in headers for [server]'s requests (a Tuliprox: its Player API
  /// `Authorization`), set by the app; [fresh] = sign in again (the server
  /// answered 401). Empty = the sign-in failed.
  static Future<Map<String, String>> Function(SyncServer server, {bool fresh})?
      authFor;

  /// A Dispatcharr's `root` is saved as `dispatcharr:<base>` (not a web
  /// address): a build from before Dispatcharr sync then drops the note
  /// that sends the devices there ([fromJson] gives null) and stays on the
  /// old copy, instead of following to an address it can't talk to.
  Map<String, Object?> toJson() => dispatcharr
      ? {
          'root': 'dispatcharr:$base',
          'dispatcharr': true,
          'base': base,
          'user': user,
          'pass': pass,
        }
      : {
          'root': root,
          if (tuliprox) ...{
            'tuliprox': true,
            'base': base,
            'user': user,
            'pass': pass,
          },
        };

  static SyncServer? fromJson(Object? json) {
    if (json is! Map) return null;
    String text(String k) => json[k] is String ? json[k] as String : '';
    if (json['dispatcharr'] == true && json['tuliprox'] != true) {
      if (!_isWebRoot(text('base')) || text('pass').isEmpty) return null;
      return SyncServer.dispatcharrAt(text('base'),
          apiKey: text('pass'), user: text('user'));
    }
    final root = json['root'];
    if (root is! String || !_isWebRoot(root)) return null;
    final tuliprox = json['tuliprox'] == true;
    if (tuliprox && (!_isWebRoot(text('base')) || text('user').isEmpty)) {
      return null;
    }
    return SyncServer(root.replaceFirst(RegExp(r'/+$'), ''),
        tuliprox: tuliprox,
        base: text('base').replaceFirst(RegExp(r'/+$'), ''),
        user: text('user'),
        pass: text('pass'));
  }

  static bool _isWebRoot(String s) {
    final u = Uri.tryParse(s);
    return u != null &&
        (u.scheme == 'https' || u.scheme == 'http') &&
        u.host.isNotEmpty;
  }

  @override
  bool operator ==(Object other) =>
      other is SyncServer &&
      other.root == root &&
      other.tuliprox == tuliprox &&
      other.dispatcharr == dispatcharr &&
      other.base == base &&
      other.user == user &&
      other.pass == pass;

  @override
  int get hashCode =>
      Object.hash(root, tuliprox, dispatcharr, base, user, pass);

  /// For logs: never the login.
  @override
  String toString() => tuliprox
      ? 'Tuliprox on $host'
      : dispatcharr
          ? 'Dispatcharr on $host'
          : 'sync server $host';
}

/// Why the sync's own Tuliprox refused it ([SyncServerRefused]).
enum SyncServerProblem {
  /// Vesper sync is off for this playlist user (403 `feature_disabled`).
  off,

  /// The playlist user's sign-in was refused (401 after signing in again).
  signIn,

  /// The server is out of room for sync data (507; Dispatcharr: the
  /// user's App Data total, or its number of apps).
  full,

  /// Dispatcharr: the sync is bigger than one app may keep there
  /// ([SyncServerRefused.size] / [SyncServerRefused.limit]).
  tooBig,

  /// Dispatcharr: its Network Access settings keep this device's network
  /// out (403; a phone away from home when only the home network may use
  /// the UI / API).
  network,
}

/// The sync's Tuliprox or Dispatcharr refused it; the data on this device is
/// untouched. Settings offers to move the sync back to VesperTV's server.
class SyncServerRefused implements Exception {
  const SyncServerRefused(this.problem, {this.size, this.limit});
  final SyncServerProblem problem;

  /// [SyncServerProblem.tooBig] / [SyncServerProblem.full]: bytes the sync
  /// needs and bytes the server allows (null = unknown).
  final int? size, limit;

  @override
  String toString() => 'SyncServerRefused(${problem.name}'
      '${size != null ? ', $size of ${limit ?? '?'} bytes' : ''})';
}

/// The sync's Dispatcharr copy says it moved (it outgrew the App Data
/// limit, [SyncClient.markMoved]): follow it to [server] (null = our relay).
class SyncMoved implements Exception {
  const SyncMoved(this.server, this.version);
  final SyncServer? server;

  /// The marker's version (a device moving the sync there again replaces it).
  final int version;
}

/// Talks to `/api/sync/<id>` (or a Tuliprox's sync routes) for one secret.
class SyncClient {
  SyncClient(this.keys,
      {this.deviceId,
      this.label,
      http.Client? client,
      String? root,
      this.auth = const {},
      this.reauth,
      this.appData = false,
      this.tuliprox = false,
      Duration? settle})
      : _http = client ?? http.Client(),
        root = root ?? SyncServer.relayRoot,
        _settle = settle ?? appDataSettle;

  final VaultKeys keys;

  /// This device's slot id ([SyncState.deviceId]); null only for states
  /// saved before the device limit (they get one at their next sync).
  final String? deviceId;

  /// This device's [SyncDeviceLabel], sealed (`X-Sync-Label`).
  final String? label;
  final http.Client _http;

  /// The address the sync's routes sit under ([SyncServer.root]).
  final String root;

  /// [SyncServer.authFor]'s headers, on every request (renewed by
  /// [reauth]).
  Map<String, String> auth;

  /// A Tuliprox's fresh sign-in after a 401 (null = our relay: no sign-in,
  /// and no [SyncServerRefused]).
  final Future<Map<String, String>> Function()? reauth;

  /// A Dispatcharr's App Data ([SyncServer.dispatcharr]): see "App Data"
  /// below.
  final bool appData;

  /// A Tuliprox ([SyncServer.tuliprox]): its requests name the app in both
  /// header forms ([tuliproxAppHeaders]).
  final bool tuliprox;

  /// How long an App Data write waits before reading itself back.
  final Duration _settle;

  /// The app's version for [tuliproxAppHeaders]; read once by [forSecret]
  /// (tests set it). Empty = unknown.
  static String? appVersion;

  /// What a Tuliprox sync request says about the app. Tuliprox renamed its
  /// VesperTV sync to a generic sync API (uzumaki, 2026-12-10): the new name
  /// is `X-Player-App: vespertv/<version>`, the old `X-VesperTV-App:
  /// <version>` stays until the deprecated names go. Both are only logged
  /// there, an unknown one is ignored. Our relay keeps [kRelayAppHeaders]
  /// (it refuses requests without `X-VesperTV-App`).
  static Map<String, String> tuliproxAppHeaders(String version) => {
        'X-VesperTV-App': version.isEmpty ? '1' : version,
        'X-Player-App': version.isEmpty ? 'vespertv' : 'vespertv/$version',
      };

  Map<String, String> get _appNameHeaders =>
      tuliprox ? tuliproxAppHeaders(appVersion ?? '') : kRelayAppHeaders;

  /// Tests shorten it.
  static Duration appDataSettle = const Duration(milliseconds: 1500);

  /// [label]: the plain [SyncDeviceLabel.encode] text; sealed here.
  /// [server]: where the sync lives (null = our relay).
  static Future<SyncClient> forSecret(List<int> secret,
      {String? deviceId,
      String? label,
      http.Client? client,
      SyncServer? server}) async {
    final keys = await VaultKeys.fromMaster(secret);
    String? sealed;
    if (label != null && deviceId != null) {
      final cacheKey = '${keys.id}|$label';
      sealed = _sealedLabels[cacheKey] ??= base64Url
          .encode(await sealVaultBlob(keys, utf8.encode(label)))
          .replaceAll('=', '');
    }
    final authFor = SyncServer.authFor;
    final appData = server != null && server.dispatcharr;
    if (server != null && server.tuliprox && appVersion == null) {
      try {
        appVersion = (await PackageInfo.fromPlatform()).version;
      } catch (_) {
        appVersion = '';
      }
    }
    final auth = appData
        ? {'X-API-Key': server.pass}
        : server == null || authFor == null
            ? const <String, String>{}
            : await authFor(server);
    return SyncClient(keys,
        deviceId: deviceId,
        label: sealed,
        client: client,
        root: server?.root,
        auth: auth,
        appData: appData,
        tuliprox: server != null && server.tuliprox,
        reauth: server != null && server.tuliprox
            ? () async => authFor == null
                ? const <String, String>{}
                : await authFor(server, fresh: true)
            : null);
  }

  Uri get _uri => Uri.parse('$root/${keys.id}');

  Map<String, String> get _headers => {
        ..._appNameHeaders,
        ...auth,
        if (deviceId != null) 'X-Sync-Device': deviceId!,
        if (deviceId != null && label != null) 'X-Sync-Label': label!,
      };

  Uri get _devicesUri => Uri.parse('$root/${keys.id}/devices');

  /// The places in use and the names the devices sealed; `max` 0 = no
  /// limit (a Tuliprox). Throws [TransferException] or [SyncRevoked].
  Future<SyncDeviceSlots> devices() async {
    if (appData) return _appDevices();
    final res = await _call(() => _http
        .get(_devicesUri, headers: {..._headers, 'X-Vault-Token': keys.token}));
    // 404: a relay without the list yet (the sync itself exists while a
    // device asks), never "no devices".
    if (res.statusCode == 410) throw const SyncRevoked();
    if (res.statusCode != 200) {
      throw const TransferException(TransferError.unreachable);
    }
    final Map<String, Object?> body;
    try {
      body = (jsonDecode(res.body) as Map).cast<String, Object?>();
    } catch (_) {
      throw const TransferException(TransferError.invalid);
    }
    final slots = <SyncDeviceSlot>[];
    for (final d in body['devices'] as List? ?? const []) {
      if (d is! Map || d['id'] is! String || d['seen'] is! num) continue;
      slots.add(SyncDeviceSlot(
          id: d['id'] as String,
          seen: DateTime.fromMillisecondsSinceEpoch(
              ((d['seen'] as num) * 1000).round()),
          you: d['you'] == true,
          playOnline: d['play'] == true,
          label: d['label'] is String
              ? await _openLabel(d['label'] as String)
              : null));
    }
    return SyncDeviceSlots(
        (body['max'] as num?)?.toInt() ?? kSyncMaxDevices, slots);
  }

  Future<SyncDeviceLabel?> _openLabel(String sealed) async {
    try {
      final clear = await openVaultBlob(
          keys, base64Url.decode(base64Url.normalize(sealed)));
      return clear == null ? null : SyncDeviceLabel.decode(utf8.decode(clear));
    } catch (_) {
      return null;
    }
  }

  /// Frees another device's place ([SyncDeviceSlot.id]); that device stops
  /// at its next sync. Missing counts as freed.
  Future<void> removeDevice(String slot) async {
    if (appData) return _appRemoveDevice(slot);
    final res = await _call(() => _http.delete(Uri.parse('$_devicesUri/$slot'),
        headers: {..._appNameHeaders, ...auth, 'X-Vault-Token': keys.token}));
    if (res.statusCode == 410) throw const SyncRevoked();
    if (res.statusCode != 204 && res.statusCode != 404) {
      throw const TransferException(TransferError.unreachable);
    }
  }

  /// The server's snapshot; version 0 + empty when there is none (new, or
  /// deleted after 3 months unused). [knownVersion]: answer "unchanged"
  /// (null snapshot) when it still matches.
  Future<SyncRemote> fetch({int? knownVersion}) async {
    if (appData) return _appFetch(knownVersion);
    final res = await _call(() => _http.get(_uri, headers: {
          ..._headers,
          if (knownVersion != null && knownVersion > 0)
            'If-None-Match': '"$knownVersion"',
        }));
    if (res.statusCode == 404) return const SyncRemote(0, SyncSnapshot.empty);
    final version = _etag(res);
    if (res.statusCode == 304 && version != null) {
      return SyncRemote(version, null);
    }
    if (res.statusCode != 200 || version == null) {
      throw const TransferException(TransferError.unreachable);
    }
    return SyncRemote(version, await _open(res.bodyBytes, version));
  }

  /// A sealed snapshot as [fetch] returns it; throws for the markers.
  Future<SyncSnapshot> _open(Uint8List blob, int version) async {
    final snapshot = await _openSyncBlob(keys, blob);
    if (snapshot == null) throw const TransferException(TransferError.invalid);
    if (snapshot is _Revoked) throw const SyncRevoked();
    if (snapshot is _Moved) throw SyncMoved(snapshot.server, version);
    return snapshot;
  }

  /// Size of the last [put]'s upload (Send log diagnostics).
  int lastPutBytes = 0;

  /// Uploads [snapshot] over version [expected]; returns the new version.
  /// Throws [SyncConflict] when another device got there first.
  Future<int> put(SyncSnapshot snapshot, int expected) async {
    final blob = await _sealSyncBlob(keys,
        {'kind': 'sync', 'schema': _snapshotSchema, ...snapshot.toJson()});
    lastPutBytes = blob.length;
    if (appData) return _appPut(blob, expected);
    final res = await _call(() => _http.put(_uri,
        headers: {
          ..._headers,
          'Content-Type': 'application/octet-stream',
          'X-Vault-Token': keys.token,
          'If-Match': '"$expected"',
        },
        body: blob));
    final version = _etag(res);
    switch (res.statusCode) {
      case 204 when version != null:
        return version;
      case 412:
        throw SyncConflict(version ?? 0);
      case 413:
      case 507:
        throw const TransferException(TransferError.tooBig);
      default:
        throw const TransferException(TransferError.unreachable);
    }
  }

  /// Replaces the server's copy with a "reset" marker (Reset sync code), so
  /// devices still on this secret stop instead of re-creating it. The
  /// relay drops the snapshot and every device slot, refuses later
  /// uploads (410) and deletes the marker after 30 days.
  Future<void> revoke() async {
    final blob = await _sealSyncBlob(
        keys, {'kind': 'sync', 'schema': _snapshotSchema, 'revoked': true});
    if (appData) {
      await _appWrite((_) => {'b': _b64(blob)}, bump: true, confirm: false);
      return;
    }
    for (var attempt = 0; attempt < 3; attempt++) {
      final current = await _currentVersion();
      final res = await _call(() => _http.put(_uri,
          headers: {
            ..._headers,
            'Content-Type': 'application/octet-stream',
            'X-Vault-Token': keys.token,
            'If-Match': '"$current"',
            'X-Sync-Revoke': '1',
          },
          body: blob));
      // 410: already reset (a retry whose first answer got lost).
      if (res.statusCode == 204 || res.statusCode == 410) return;
      if (res.statusCode != 412) break;
    }
    throw const TransferException(TransferError.unreachable);
  }

  Future<int> _currentVersion() async {
    final res = await _call(
        () => _http.get(_uri, headers: {..._headers, 'If-None-Match': '"0"'}));
    if (res.statusCode == 404) return 0;
    return _etag(res) ?? 0;
  }

  /// Removes the server's copy (Stop syncing on the last device). Missing
  /// counts as removed.
  Future<void> delete() async {
    if (appData) {
      final res =
          await _call(() => _http.delete(_appUri, headers: _appHeaders));
      _appRefusal(res);
      if (res.statusCode != 204 && res.statusCode != 404) {
        throw const TransferException(TransferError.unreachable);
      }
      return;
    }
    final res = await _call(() => _http.delete(_uri,
        headers: {..._appNameHeaders, ...auth, 'X-Vault-Token': keys.token}));
    if (res.statusCode != 204 && res.statusCode != 404) {
      throw const TransferException(TransferError.unreachable);
    }
  }

  /// Frees this device's slot (Stop syncing). Missing counts as freed.
  Future<void> leave() async {
    if (deviceId == null) return;
    if (appData) return _appLeave();
    final res = await _call(() => _http.delete(
        Uri.parse('$root/${keys.id}/device'),
        headers: {..._headers, 'X-Vault-Token': keys.token}));
    if (res.statusCode != 204 && res.statusCode != 404) {
      throw const TransferException(TransferError.unreachable);
    }
  }

  // ------------------------------------------------------------ App Data
  //
  // A sync kept on a Dispatcharr (owner, 2026-12-02; its devs SergeantPanda
  // and seth agreed apps may keep their sync there and the limit may grow /
  // become adjustable). Dispatcharr 0.33+ keeps one JSON object per app and
  // user: `GET/PUT/DELETE /api/accounts/users/me/app-data/<key>/`, signed in
  // with the account's API key, 128 KiB per app and 1 MiB per user by
  // default (`GET .../app-data/` gives the limits). Our value, under
  // `vespertv.sync.<id>`:
  //   v  version (unique: [_appNextVersion])
  //   w  the writer's nonce
  //   b  the sealed snapshot (base64url), or a sealed "revoked" / "moved"
  //      marker
  //   d  devices: {slot: {s: last upload (seconds), l: sealed label}}
  //   g  slots removed in Devices on this sync
  // App Data has no version check (a PUT replaces whatever is there), so a
  // write reads the version just before it, writes a fresh nonce and reads
  // it back after [_settle]: another nonce = another device wrote at the
  // same moment = [SyncConflict] (the engine merges theirs and writes
  // again). That narrows the race, it can't close it: two writes whose
  // read-before and read-back both pass can still lose one.

  Uri get _appUri => Uri.parse('$root/vespertv.sync.${keys.id}/');

  Map<String, String> get _appHeaders => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'User-Agent': 'VesperTV',
        ...auth,
      };

  /// 401: the API key was refused; 403: Dispatcharr's Network Access keeps
  /// this device's network out (as its sign-in answers, see
  /// `DispatcharrNetworkException`); a 404 without App Data's own code: a
  /// Dispatcharr older than 0.33 (or not a Dispatcharr).
  void _appRefusal(http.Response res) {
    if (res.statusCode == 401) {
      throw const SyncServerRefused(SyncServerProblem.signIn);
    }
    if (res.statusCode == 403) {
      throw const SyncServerRefused(SyncServerProblem.network);
    }
    if (res.statusCode == 404 && _appCode(res) == null) {
      throw const SyncServerRefused(SyncServerProblem.off);
    }
  }

  static String? _appCode(http.Response res) {
    try {
      final m = jsonDecode(utf8.decode(res.bodyBytes));
      return m is Map && m['code'] is String ? m['code'] as String : null;
    } catch (_) {
      return null;
    }
  }

  /// The stored value; null = none yet.
  Future<Map<String, Object?>?> _appRead() async {
    final res = await _call(() => _http.get(_appUri, headers: _appHeaders));
    if (res.statusCode == 404 && _appCode(res) == 'key_not_found') return null;
    _appRefusal(res);
    if (res.statusCode != 200) {
      throw const TransferException(TransferError.unreachable);
    }
    try {
      final m = jsonDecode(utf8.decode(res.bodyBytes));
      if (m is Map) return m.cast<String, Object?>();
    } catch (_) {}
    throw const TransferException(TransferError.invalid);
  }

  static int _appVersion(Map<String, Object?>? value) =>
      (value?['v'] as num?)?.toInt() ?? 0;

  String? get _slot => deviceId == null ? null : syncDeviceSlot(deviceId!);

  /// A version no other write picks: newer than [now], from the clock with a
  /// random tail (two devices writing at once never share one, so neither
  /// reads the other's copy as its own).
  static int _appNextVersion(int now) => max(
      now + 1,
      DateTime.now().millisecondsSinceEpoch * 1000 +
          Random.secure().nextInt(1000));

  static String _b64(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  void _appCheckGone(Map<String, Object?> value) {
    final gone = value['g'];
    if (gone is List && _slot != null && gone.contains(_slot)) {
      throw const SyncRemoved();
    }
  }

  Future<SyncRemote> _appFetch(int? knownVersion) async {
    final value = await _appRead();
    if (value == null) return const SyncRemote(0, SyncSnapshot.empty);
    _appCheckGone(value);
    final version = _appVersion(value);
    if (knownVersion != null && knownVersion > 0 && version == knownVersion) {
      return SyncRemote(version, null);
    }
    final b = value['b'];
    if (b is! String) throw const TransferException(TransferError.invalid);
    final Uint8List blob;
    try {
      blob = base64Url.decode(base64Url.normalize(b));
    } catch (_) {
      throw const TransferException(TransferError.invalid);
    }
    return SyncRemote(version, await _open(blob, version));
  }

  Future<int> _appPut(Uint8List blob, int expected) => _appWrite((current) {
        final devices = <String, Object?>{
          if (current?['d'] case final Map d) ...d.cast<String, Object?>(),
        };
        final slot = _slot;
        if (slot != null) {
          devices[slot] = {
            's': DateTime.now().millisecondsSinceEpoch ~/ 1000,
            if (label != null) 'l': label,
          };
        }
        return {
          'b': _b64(blob),
          if (devices.isNotEmpty) 'd': devices,
          if (current?['g'] case final List g) 'g': g,
        };
      }, expected: expected, bump: true, confirm: true);

  /// One write of the value [build] makes from the stored one. [expected]:
  /// the version the caller merged against ([SyncConflict] when another one
  /// is there). [bump]: a new version (a new snapshot); else the version
  /// stays (devices list only: other devices skip the download). [confirm]:
  /// read it back after [_settle] ([SyncConflict] when another write
  /// replaced it).
  Future<int> _appWrite(
      Map<String, Object?> Function(Map<String, Object?>? current) build,
      {int? expected,
      required bool bump,
      required bool confirm}) async {
    final current = await _appRead();
    final now = _appVersion(current);
    if (expected != null && now != expected) throw SyncConflict(now);
    if (expected != null && current != null) _appCheckGone(current);
    final version = bump ? _appNextVersion(now) : now;
    final nonce = _b64(List.generate(9, (_) => Random.secure().nextInt(256)));
    final body = jsonEncode({...build(current), 'v': version, 'w': nonce});
    final bytes = utf8.encode(body).length;
    await _appCheckRoom(bytes);
    final res =
        await _call(() => _http.put(_appUri, headers: _appHeaders, body: body));
    if (res.statusCode == 413 || res.statusCode == 409) {
      final code = _appCode(res);
      final limits = await _appLimits();
      throw SyncServerRefused(
          code == 'value_too_large' || code == 'body_too_large'
              ? SyncServerProblem.tooBig
              : SyncServerProblem.full,
          size: bytes,
          limit: limits?.perApp);
    }
    _appRefusal(res);
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw const TransferException(TransferError.unreachable);
    }
    if (confirm) {
      await Future<void>.delayed(_settle);
      final back = await _appRead();
      if (back == null || back['w'] != nonce) {
        debugPrint('Sync: another device wrote to Dispatcharr at the same '
            'moment: merging again');
        throw SyncConflict(_appVersion(back));
      }
    }
    return version;
  }

  ({int perApp, int? room})? _limits;

  /// The server's limits (`GET .../app-data/`): bytes one app may keep, and
  /// what's left for ours of the user's total. Null = not known.
  Future<({int perApp, int? room})?> _appLimits() async {
    if (_limits != null) return _limits;
    try {
      final res = await _call(
          () => _http.get(Uri.parse('$root/'), headers: _appHeaders));
      if (res.statusCode != 200) return null;
      final m = jsonDecode(utf8.decode(res.bodyBytes));
      if (m is! Map || m['limits'] is! Map) return null;
      final limits = m['limits'] as Map;
      final perApp = (limits['max_value_bytes'] as num?)?.toInt();
      if (perApp == null) return null;
      final maxTotal = (limits['max_total_bytes'] as num?)?.toInt();
      final total = (m['total_bytes'] as num?)?.toInt();
      var ours = 0;
      for (final a in m['apps'] as List? ?? const []) {
        if (a is Map && a['key'] == 'vespertv.sync.${keys.id}') {
          ours = (a['bytes'] as num?)?.toInt() ?? 0;
        }
      }
      return _limits = (
        perApp: perApp,
        room:
            maxTotal == null || total == null ? null : maxTotal - total + ours,
      );
    } catch (_) {
      return null;
    }
  }

  /// [SyncServerRefused] before sending a value the server would refuse:
  /// [SyncServerProblem.tooBig] past one app's limit,
  /// [SyncServerProblem.full] past what's left of the user's total.
  Future<void> _appCheckRoom(int bytes) async {
    final limits = await _appLimits();
    if (limits == null) return;
    if (bytes > limits.perApp) {
      throw SyncServerRefused(SyncServerProblem.tooBig,
          size: bytes, limit: limits.perApp);
    }
    final room = limits.room;
    if (room != null && bytes > room) {
      throw SyncServerRefused(SyncServerProblem.full, size: bytes, limit: room);
    }
  }

  /// Whether [snapshot] (this device's last merged copy) fits on this
  /// Dispatcharr: [SyncServerRefused] when it doesn't. Before a move, so a
  /// sync too big for it never goes.
  Future<void> checkRoomFor(SyncSnapshot snapshot) async {
    if (!appData) return;
    final blob = await _sealSyncBlob(keys,
        {'kind': 'sync', 'schema': _snapshotSchema, ...snapshot.toJson()});
    // The value around it: version, nonce, this device's row.
    final bytes = jsonEncode({
      'b': _b64(blob),
      'v': _appNextVersion(0),
      'w': 'x' * 12,
      'd': {
        'x' * 32: {'s': 0, 'l': label ?? ''}
      },
    }).length;
    // A little room to grow: every other device adds its row.
    await _appCheckRoom(bytes + 1024);
  }

  /// Replaces the copy with a sealed note that the sync now lives on
  /// [server] (null = our relay): it outgrew this Dispatcharr. The other
  /// devices follow at their next sync ([SyncMoved]).
  Future<void> markMoved(SyncServer? server) async {
    if (!appData) return;
    final blob = await _sealSyncBlob(keys, {
      'kind': 'sync',
      'schema': _snapshotSchema,
      'moved': {'server': server?.toJson()},
    });
    await _appWrite((_) => {'b': _b64(blob)}, bump: true, confirm: false);
  }

  Future<SyncDeviceSlots> _appDevices() async {
    final value = await _appRead();
    final slots = <SyncDeviceSlot>[];
    if (value?['d'] case final Map d) {
      for (final e in d.entries) {
        final row = e.value;
        if (e.key is! String || row is! Map || row['s'] is! num) continue;
        slots.add(SyncDeviceSlot(
            id: e.key as String,
            seen: DateTime.fromMillisecondsSinceEpoch(
                (row['s'] as num).toInt() * 1000),
            you: e.key == _slot,
            label: row['l'] is String
                ? await _openLabel(row['l'] as String)
                : null));
      }
    }
    slots.sort((a, b) => b.seen.compareTo(a.seen));
    return SyncDeviceSlots(0, slots);
  }

  /// Takes [slot] off the list and notes it removed: that device stops at
  /// its next sync ([SyncRemoved]).
  Future<void> _appRemoveDevice(String slot) async {
    if (await _appRead() == null) return;
    await _appWrite((current) {
      final devices = <String, Object?>{
        if (current?['d'] case final Map d) ...d.cast<String, Object?>(),
      }..remove(slot);
      final gone = [
        if (current?['g'] case final List g) ...g.whereType<String>(),
      ];
      if (!gone.contains(slot)) gone.add(slot);
      return {
        ...?current,
        'd': devices,
        // The newest 50 are plenty: a removed device checks at its next sync.
        'g': gone.length > 50 ? gone.sublist(gone.length - 50) : gone,
      };
    }, bump: false, confirm: false);
  }

  /// Stop syncing: this device's row goes. Missing counts as gone.
  Future<void> _appLeave() async {
    final current = await _appRead();
    final d = current?['d'];
    if (d is! Map || !d.containsKey(_slot)) return;
    await _appWrite(
        (now) => {
              ...?now,
              'd': <String, Object?>{
                if (now?['d'] case final Map d) ...d.cast<String, Object?>(),
              }..remove(_slot),
            },
        bump: false,
        confirm: false);
  }

  void close() => _http.close();

  static int? _etag(http.Response res) {
    final m = RegExp(r'(\d+)').firstMatch(res.headers['etag'] ?? '');
    return m == null ? null : int.parse(m.group(1)!);
  }

  Future<http.Response> _call(Future<http.Response> Function() send) async {
    try {
      var res = await send().timeout(_timeout);
      final again = reauth;
      if (again != null) {
        // A Tuliprox token that ran out (a server restart, a long sleep):
        // sign in again once.
        if (res.statusCode == 401) {
          auth = await again();
          res = await send().timeout(_timeout);
          if (res.statusCode == 401) {
            throw const SyncServerRefused(SyncServerProblem.signIn);
          }
        }
        if (res.statusCode == 403 &&
            res.headers['x-sync-error'] == null &&
            res.body.trim() == 'feature_disabled') {
          throw const SyncServerRefused(SyncServerProblem.off);
        }
        if (res.statusCode == 507) {
          throw const SyncServerRefused(SyncServerProblem.full);
        }
      }
      if (res.statusCode == 429) {
        throw const TransferException(TransferError.unreachable);
      }
      if (res.statusCode == 403 &&
          res.headers['x-sync-error'] == 'device-limit') {
        throw SyncDeviceLimit(
            int.tryParse(res.headers['x-sync-max-devices'] ?? '') ??
                kSyncMaxDevices);
      }
      if (res.statusCode == 403 &&
          res.headers['x-sync-error'] == 'device-removed') {
        throw const SyncRemoved();
      }
      return res;
    } on TransferException {
      rethrow;
    } on SyncDeviceLimit {
      rethrow;
    } on SyncRemoved {
      rethrow;
    } on SyncServerRefused {
      rethrow;
    } catch (e) {
      // Most are the device's own network (a DNS failure, a dropped
      // connection, a phone between Wi-Fi and mobile data): say which.
      final why = describeNetworkFailure(e, _timeout);
      debugPrint('Sync: ${Uri.tryParse(root)?.host ?? '?'} not reached ($why)');
      throw const TransferException(TransferError.unreachable);
    }
  }
}

/// [SyncClient.fetch]'s marker for a revoked sync, never returned.
class _Revoked extends SyncSnapshot {
  const _Revoked() : super(const {}, const {});
}

/// [SyncClient.fetch]'s marker for a sync that moved away from a
/// Dispatcharr ([SyncClient.markMoved]), never returned.
class _Moved extends SyncSnapshot {
  const _Moved(this.server) : super(const {}, const {});
  final SyncServer? server;
}

// Top level on purpose: a closure written inside a SyncClient method shares
// that method's context, which holds `this` once any closure there uses it,
// and Isolate.run then tries to copy the live HTTP client (unsendable). Only
// a real IOClient with an open connection fails, so tests never saw it
// (+609 join on a phone, LOG-9VX59U).
Future<Uint8List> _sealSyncBlob(VaultKeys keys, Map<String, Object?> json) =>
    Isolate.run(
        () => sealVaultBlob(keys, gzip.encode(utf8.encode(jsonEncode(json)))));

Future<SyncSnapshot?> _openSyncBlob(VaultKeys keys, Uint8List blob) =>
    Isolate.run(() async {
      final clear = await openVaultBlob(keys, blob);
      if (clear == null) return null;
      try {
        final env = jsonDecode(utf8.decode(gzip.decode(clear)));
        if (env is! Map || env['kind'] != 'sync') return null;
        if (env['revoked'] == true) return const _Revoked();
        if (env['moved'] case final Map moved) {
          return _Moved(SyncServer.fromJson(moved['server']));
        }
        return SyncSnapshot.fromJson(env);
      } catch (_) {
        return null;
      }
    });

// ------------------------------------------------------------------ engine

/// What a device remembers about its sync (device-only, never synced or
/// transferred): the secret, the server version it last merged, that
/// snapshot (the merge base) and the dates of its unsynced changes.
class SyncState {
  const SyncState({
    required this.secret,
    this.deviceId,
    this.version = 0,
    this.base,
    this.pending = const {},
    this.deferred = const {},
    this.lastSync,
    this.server,
    this.relayChecked,
  });

  final List<int> secret;

  /// Where this sync lives; null = our relay ([SyncServer]).
  final SyncServer? server;

  /// This device's slot on the relay (see [SyncClient.deviceId]).
  final String? deviceId;
  final int version;

  /// Null until the first successful sync (the device is joining).
  final SyncSnapshot? base;
  final Map<String, int> pending;

  /// Keys other devices changed that this device couldn't take while
  /// running (see [SyncEngine.sync]'s `applyNow`), with this device's own
  /// value at the time (null = absent). They're in [base] already and get
  /// written at the next sync allowed to apply them; a local edit to one
  /// in the meantime is a real change and wins as usual.
  final Map<String, Object?> deferred;
  final DateTime? lastSync;

  /// On a Tuliprox: when this device last kept our relay's old copy alive
  /// ([SyncEngine.keepRelayCopy]); it holds the note that sends a device
  /// joining with the recovery code to the Tuliprox.
  final DateTime? relayChecked;

  /// [server]: [SyncState.relay] moves the sync back to our relay; left
  /// out = unchanged.
  SyncState copyWith({
    int? version,
    SyncSnapshot? base,
    Map<String, int>? pending,
    Map<String, Object?>? deferred,
    DateTime? lastSync,
    Object? server = _keep,
    DateTime? relayChecked,
  }) =>
      SyncState(
        secret: secret,
        deviceId: deviceId,
        version: version ?? this.version,
        base: base ?? this.base,
        pending: pending ?? this.pending,
        deferred: deferred ?? this.deferred,
        lastSync: lastSync ?? this.lastSync,
        server: identical(server, _keep)
            ? this.server
            : (identical(server, relay) ? null : server as SyncServer?),
        relayChecked: relayChecked ?? this.relayChecked,
      );

  /// The same sync kept on [server] (null = our relay) from now on, merged
  /// against [base] at [version]: a device that follows a move keeps its
  /// own base (the old copy the new one grew from), so what changed on the
  /// new server since wins; the device that moves passes the new server's
  /// copy (an older stay there), so this device's data replaces it. Unsent
  /// changes and held keys stay.
  SyncState movedTo(SyncServer? server,
          {required int version, required SyncSnapshot? base}) =>
      SyncState(
        secret: secret,
        deviceId: deviceId,
        version: version,
        base: base,
        pending: pending,
        deferred: deferred,
        lastSync: lastSync,
        server: server,
      );

  static const _keep = Object();

  /// [copyWith]'s `server` for "back to our relay".
  static const relay = _Relay();

  Map<String, Object?> toJson() => {
        'secret': base64Url.encode(secret),
        if (deviceId != null) 'device': deviceId,
        'version': version,
        if (base != null) 'base': base!.toJson(),
        'pending': pending,
        if (deferred.isNotEmpty) 'deferred': deferred,
        if (lastSync != null) 'lastSync': lastSync!.millisecondsSinceEpoch,
        if (server != null) 'server': server!.toJson(),
        if (relayChecked != null)
          'relayChecked': relayChecked!.millisecondsSinceEpoch,
      };

  static SyncState? fromJson(Object? json) {
    if (json is! Map) return null;
    try {
      final secret = base64Url.decode(json['secret'] as String);
      if (secret.length != kSyncSecretLength) return null;
      final pending = json['pending'];
      final deferred = json['deferred'];
      final last = json['lastSync'];
      final device = json['device'];
      final checked = json['relayChecked'];
      return SyncState(
        secret: secret,
        deviceId: device is String ? device : null,
        version: json['version'] as int? ?? 0,
        base: json['base'] == null ? null : SyncSnapshot.fromJson(json['base']),
        pending: pending is Map
            ? {
                for (final e in pending.entries)
                  if (e.value is int) '${e.key}': e.value as int
              }
            : const {},
        deferred:
            deferred is Map ? Map<String, Object?>.from(deferred) : const {},
        lastSync:
            last is int ? DateTime.fromMillisecondsSinceEpoch(last) : null,
        server: SyncServer.fromJson(json['server']),
        relayChecked: checked is int
            ? DateTime.fromMillisecondsSinceEpoch(checked)
            : null,
      );
    } catch (_) {
      return null;
    }
  }
}

class _Relay {
  const _Relay();
}

/// Where [SyncState] lives. The app's one is a file in the support folder
/// ([FileSyncStore]); the base can be a few hundred KB, too big for prefs.
abstract class SyncStore {
  Future<SyncState?> load();

  /// Null = this device stopped syncing.
  Future<void> save(SyncState? state);
}

/// The JSON (de)coding runs on an isolate and the last state stays in
/// memory: the file holds the whole base snapshot (325 KB on the owner's
/// Formuler), and a sync loaded and saved it twice on the main thread —
/// 0.4-0.8 s remote freezes per sync (LOG-H63MUE). Only this app's engine
/// writes the file, so the cached copy is the file's content.
class FileSyncStore implements SyncStore {
  FileSyncStore(this.path);
  final String path;

  SyncState? _cached;
  bool _loaded = false;

  @override
  Future<SyncState?> load() async {
    if (_loaded) return _cached;
    try {
      final target = path;
      final json = await Isolate.run(() {
        final file = File(target);
        return file.existsSync() ? jsonDecode(file.readAsStringSync()) : null;
      });
      _cached = json == null ? null : SyncState.fromJson(json);
    } catch (_) {
      _cached = null;
    }
    _loaded = true;
    return _cached;
  }

  @override
  Future<void> save(SyncState? state) async {
    _cached = state;
    _loaded = true;
    final target = path;
    if (state == null) {
      final file = File(target);
      if (await file.exists()) await file.delete();
      _markHeld(false);
      return;
    }
    final json = state.toJson();
    await Isolate.run(() {
      final tmp = File('$target.tmp');
      tmp.writeAsStringSync(jsonEncode(json), flush: true);
      tmp.renameSync(target);
    });
    _markHeld(state.deferred.isNotEmpty);
    markChecked();
  }

  /// An empty file beside the state while it holds keys for a launch
  /// ([SyncState.deferred]): the launch checks it ([hasHeld]) instead of
  /// reading the whole state, so a launch with nothing held costs nothing.
  File get _heldMarker => File('$path.held');

  void _markHeld(bool held) {
    try {
      final marker = _heldMarker;
      if (held == marker.existsSync()) return;
      if (held) {
        marker.writeAsStringSync('');
      } else {
        marker.deleteSync();
      }
    } catch (_) {
      // Without the marker the next sync still applies them (one launch
      // later); never fail a save over it.
    }
  }

  /// Says the marker is kept up to date for this state (any save since
  /// the marker exists).
  File get _checkedMarker => File('$path.held-checked');

  /// Whether the saved state holds keys for a launch (cheap: file checks,
  /// no read). A state saved before the marker existed (1.0.71 and older,
  /// where Fast startup left keys held for good) counts until it has been
  /// read once ([markChecked]).
  bool hasHeld() {
    try {
      if (_heldMarker.existsSync()) return true;
      return !_checkedMarker.existsSync() && File(path).existsSync();
    } catch (_) {
      return false;
    }
  }

  void markChecked() {
    try {
      final checked = _checkedMarker;
      if (!checked.existsSync()) checked.writeAsStringSync('');
    } catch (_) {}
  }
}

/// The synced data on this device: `StorageService.exportForSync` /
/// `applySyncChanges` in the app, a map in tests.
abstract class SyncData {
  Future<Map<String, Object?>> exportForSync();

  /// Writes [changed] values and removes [removed] keys.
  Future<void> applySyncChanges(
      Map<String, Object?> changed, Set<String> removed);
}

/// What one [SyncEngine.sync] did.
class SyncResult {
  const SyncResult(
      {required this.pulled,
      required this.pushed,
      this.applied = const {},
      this.deferred = 0,
      this.busy = false,
      this.bytes = 0,
      this.pushLater = false});

  /// A pull-only sync found nothing new on the server; this device's own
  /// changes stay pending for the next sync (see `sync`'s pushLocal).
  final bool pushLater;

  /// Keys changed on this device by other devices' changes.
  final int pulled;

  /// Whether this device uploaded a new snapshot.
  final bool pushed;

  /// The keys written here (so the app can reload what holds them).
  final Set<String> applied;

  /// Keys held for the next cold start (see `applyNow`).
  final int deferred;

  /// Nothing was written: this device changed a key while syncing; the
  /// next sync merges again.
  final bool busy;

  /// Size of the uploaded snapshot (0 = nothing uploaded).
  final int bytes;
}

/// Runs one sync: date local changes, fetch, merge, apply, upload,
/// retrying after another device's upload (up to 3 times).
class SyncEngine {
  SyncEngine(this.store, this.data,
      {DateTime Function()? clock,
      this.newestFirst,
      this.keepWhenMissing,
      this.keepWhenServerMissing})
      : _now = clock ?? DateTime.now;

  final SyncStore store;
  final SyncData data;
  final DateTime Function() _now;

  /// History keys, merged newest first (see [mergeSync]).
  final bool Function(String key)? newestFirst;

  /// Keys whose absence here means "not known", never "removed": files in
  /// the cache folder, which Android may empty (an app-side clear writes
  /// an empty list instead). The synced value is written back.
  final bool Function(String key)? keepWhenMissing;

  /// Keys whose absence on the server means "not known", never "removed"
  /// ([keepSyncListWhenMissing], given the server's values): another
  /// device's upload left the key out while this device and the last synced
  /// copy still hold it. Read as unchanged there, so this device keeps its
  /// value and the upload puts it back for the others (GitHub #29).
  final bool Function(String key, Map<String, Object?> serverValues)?
      keepWhenServerMissing;

  Future<void>? _running;

  /// This device's [SyncDeviceLabel.encode] text, sent sealed with every
  /// sync call (Devices on this sync); null = none.
  String? deviceLabel;

  /// Keys this device passes through ("What this device syncs": a part
  /// turned off here, `syncSkipFor`); null = none. Such a key is read as
  /// the server's value (the base's while the server lacks it), so this
  /// device never shows a change of its own for it: it never uploads it,
  /// never removes it on the server and never makes another device delete
  /// it (#29). Other devices' changes to it are not written here either:
  /// this device keeps its own copy. The saved base holds the merged
  /// (= server) values, as for any key. Turning a part back on: call
  /// [takeSynced] with its keys (after this no longer skips them).
  bool Function(String key)? skipKey;

  /// Keys this sync leaves out entirely (profile syncs, profile_sync.dart:
  /// the household leaves out the settings of a profile with its own sync).
  /// Given the server's values, so a note arriving in this very round
  /// already counts. Such a key is dropped from this device's values, the
  /// server's, the last synced copy and the held / pending changes before
  /// the merge: it is never uploaded, never written here and never read as
  /// removed (this device keeps its copy). The upload drops it from the
  /// server's copy.
  Set<String> Function(Map<String, Object?> serverValues)? leaveOut;

  /// [leaveOut]'s keys for [serverValues] as a test; null = none.
  bool Function(String key)? _leaveOutFor(Map<String, Object?> serverValues) {
    final viewers = leaveOut?.call(serverValues);
    if (viewers == null || viewers.isEmpty) return null;
    return (key) => leavesOutKey?.call(key, viewers) ?? false;
  }

  /// Whether [key] belongs to one of [viewers] (profile_sync.dart's
  /// householdLeavesOut), set with [leaveOut].
  bool Function(String key, Set<String> viewers)? leavesOutKey;

  /// A held key the merge left as it is here is no longer held (profile
  /// syncs: [start]'s takeServer holds every key, and the ones already equal
  /// would stay held, a restart asked for nothing). The household's engine
  /// keeps today's behaviour.
  bool trimSettledHeld = false;

  /// Keys whose copy here gives way to the server's in this round, given
  /// the last synced copy and the server's values (profile syncs: a profile
  /// another device put back into the household, whose latest that device
  /// has; this device's old copy would win on its fresher stamps). Read as
  /// unchanged here: the server's value is written, a key only this device
  /// has is removed, nothing of them is uploaded.
  bool Function(String key)? Function(
      Map<String, Object?> base, Map<String, Object?> server)? takeServerFor;

  static Map<String, V> _without<V>(
          Map<String, V> values, bool Function(String key)? drop) =>
      drop == null
          ? values
          : {
              for (final e in values.entries)
                if (!drop(e.key)) e.key: e.value
            };

  static SyncSnapshot _withoutKeys(
          SyncSnapshot snap, bool Function(String key)? drop) =>
      drop == null
          ? snap
          : SyncSnapshot(
              _without(snap.values, drop), _without(snap.stamps, drop));

  /// Starts syncing with a new secret (first device) or a linked/recovered
  /// one (joining device). The next [sync] does the work. [deviceId] keeps
  /// this device's id (Reset sync code); null = a new one. [server]: where
  /// the sync lives (null = our relay).
  ///
  /// [takeServer]: this device's copy is only a stale one (joining a
  /// profile's own sync, profile_sync.dart): every key it has is held like
  /// a join's key, so the first sync writes the server's copy over it (a
  /// key the server lacks is removed) and uploads nothing of it. Lists
  /// don't merge in: an entry removed elsewhere must not come back.
  Future<void> start(List<int> secret,
      {String? deviceId, SyncServer? server, bool takeServer = false}) async {
    final held =
        takeServer ? await data.exportForSync() : const <String, Object?>{};
    await store.save(SyncState(
        secret: secret,
        deviceId: deviceId ?? newSyncDeviceId(),
        server: server,
        deferred: held));
  }

  // ----------------------------------------------------- moving the sync

  /// The note ([AppConstants.keySyncHome], a synced setting) that sends the
  /// devices of this sync to [server] (null = our relay). The device that
  /// moves writes it, so the old copy tells the others where to go.
  Future<String> homeNote(SyncServer? server) async {
    final state = await store.load();
    final id =
        state == null ? '' : (await VaultKeys.fromMaster(state.secret)).id;
    return jsonEncode({'id': id, 'server': server?.toJson()});
  }

  /// Where the last merged snapshot's note says this sync lives, when that
  /// isn't where this device syncs: `(server: null)` = our relay. Null = stay.
  Future<({SyncServer? server})?> movedElsewhere() async {
    final state = await store.load();
    if (state == null) return null;
    final note = await _noteIn(state.base?.values, state.secret);
    if (note == null || note.server == state.server) return null;
    return note;
  }

  static Future<({SyncServer? server})?> _noteIn(
      Map<String, Object?>? values, List<int> secret) async {
    final v = values?[AppConstants.keySyncHome];
    final text = v is Map ? v['v'] : v;
    if (text is! String) return null;
    try {
      final m = jsonDecode(text);
      if (m is! Map) return null;
      if (m['id'] != (await VaultKeys.fromMaster(secret)).id) return null;
      final server = SyncServer.fromJson(m['server']);
      if (m['server'] != null && server == null) return null;
      return (server: server);
    } catch (_) {
      return null;
    }
  }

  /// Keeps this sync on [target] (null = our relay) from now on; the next
  /// [sync] merges there. [follow]: another device moved it (the note in
  /// the merged snapshot): this device keeps its base, the old copy the new
  /// one grew from. Else this device moves it: an older copy already on
  /// [target] (a sync moved back and forth) is replaced by this device's
  /// data, unless that copy's own note says the others are there already
  /// (then this device follows). This device's place on the old server is
  /// freed (our relay counts [kSyncMaxDevices]). Throws [TransferException]
  /// / [SyncServerRefused] when [target] can't be read.
  Future<void> switchTo(SyncServer? target,
      {required bool follow, http.Client? httpClient}) async {
    final state = await store.load();
    if (state == null || state.server == target) return;
    var version = 0;
    SyncSnapshot? base = state.base;
    if (!follow) {
      final client = await SyncClient.forSecret(state.secret,
          client: httpClient, server: target);
      try {
        final there = await client.fetch();
        final note = await _noteIn(there.snapshot?.values, state.secret);
        final arrived = note != null && note.server == target;
        if (there.version > 0 && !arrived) {
          version = there.version;
          base = there.snapshot;
        }
      } on SyncMoved catch (e) {
        // A copy that moved away before (it outgrew a Dispatcharr's limit):
        // this device's data replaces the marker (an empty base = all of
        // this device's data is new there).
        version = e.version;
        base = SyncSnapshot.empty;
      } finally {
        if (httpClient == null) client.close();
      }
    }
    await store.save(state.movedTo(target, version: version, base: base));
    debugPrint('Sync: ${follow ? 'following the sync' : 'moving the sync'} to '
        '${target ?? "VesperTV's server"}');
    final old = await SyncClient.forSecret(state.secret,
        deviceId: state.deviceId, client: httpClient, server: state.server);
    try {
      await old.leave();
    } catch (_) {
      // Best effort: an unused place frees itself after 30 days.
    } finally {
      if (httpClient == null) old.close();
    }
  }

  /// On a Tuliprox: reads our relay's old copy now and then (every 20 days),
  /// so the relay keeps it (deleted after 3 months unused) and a device
  /// joining with the recovery code still finds the note to the Tuliprox.
  /// Takes no place there (no device id). Best effort.
  Future<void> keepRelayCopy({http.Client? httpClient}) async {
    final state = await store.load();
    if (state == null || state.server == null) return;
    final checked = state.relayChecked;
    if (checked != null &&
        _now().difference(checked) < const Duration(days: 20)) {
      return;
    }
    final client = await SyncClient.forSecret(state.secret, client: httpClient);
    try {
      await client.fetch();
    } catch (_) {
      // Next time.
    } finally {
      if (httpClient == null) client.close();
    }
    final now = await store.load();
    if (now != null && now.server == state.server) {
      await store.save(now.copyWith(relayChecked: _now()));
    }
  }

  /// Stops syncing on this device (its data stays). [leave]: free its slot
  /// on the relay first, best effort (an unused slot frees itself after
  /// 30 days).
  Future<void> stop({bool leave = false, http.Client? client}) async {
    final state = leave ? await store.load() : null;
    if (state != null && state.deviceId != null) {
      final c = await SyncClient.forSecret(state.secret,
          deviceId: state.deviceId, client: client, server: state.server);
      try {
        await c.leave();
      } catch (_) {
      } finally {
        if (client == null) c.close();
      }
    }
    await store.save(null);
  }

  /// Null when this device doesn't sync. Overlapping calls share one run.
  ///
  /// [applyNow]: which keys may be written now. While the app runs, only
  /// keys whose services reload from storage are safe (the rest are held
  /// in [SyncState.deferred] for the next cold start); null = all, for the
  /// sync that runs before the services load.
  ///
  /// [pushLocal] false (cold start): when the server still holds our base
  /// there is nothing to pull, so it returns without uploading; the
  /// device's own changes are stamped and saved, and the next sync sends
  /// them. The full snapshot upload (325 KB on the owner's Formuler, every
  /// launch) held the splash for the whole cold budget (LOG-GEFTKH).
  Future<SyncResult?> sync(
      {http.Client? client,
      bool Function(String key)? applyNow,
      bool pushLocal = true}) async {
    final running = _running;
    if (running != null) {
      await running;
      return const SyncResult(pulled: 0, pushed: false);
    }
    final done = Completer<void>();
    _running = done.future;
    try {
      return await _sync(client, applyNow, pushLocal, false);
    } finally {
      _running = null;
      done.complete();
    }
  }

  /// Writes the keys earlier syncs held for a launch ([SyncState.deferred])
  /// from the base this device already agreed with the server: the same
  /// merge as a launch sync, without the network. For the launch, before
  /// the services read storage: with Fast startup the online pull runs
  /// after them (it cost 1.8 s of every launch), so nothing else ever wrote
  /// held keys and a linked TV never got the playlists, settings or
  /// editor changes, or anything at all after a remapping join (1.0.71).
  /// The next online sync sends what this leaves different from the base.
  Future<SyncResult?> applyHeld() async {
    final running = _running;
    if (running != null) await running;
    final done = Completer<void>();
    _running = done.future;
    try {
      return await _sync(null, null, false, true);
    } finally {
      _running = null;
      done.complete();
    }
  }

  /// Whether this device has changes the server doesn't (cheap: no
  /// network), so a change-triggered sync can skip idle rounds.
  Future<bool> hasLocalChanges() async {
    final state = await store.load();
    if (state == null) return false;
    final drop = _leaveOutFor(state.base?.values ?? const {});
    final base = _without(state.base?.values ?? const {}, drop);
    final local = _without(
        _passThrough(_effectiveLocal(state, await data.exportForSync()), null,
            state.base?.values),
        drop);
    for (final key in {...local.keys, ...base.keys}) {
      if (!syncValuesEqual(local[key], base[key])) return true;
    }
    return false;
  }

  /// [local] with each still-untouched held key read as the base's value
  /// (it isn't a change of ours, just not written yet), and each edited one
  /// as the edit on top of it ([rebaseHeldEdit]).
  Map<String, Object?> _effectiveLocal(
      SyncState state, Map<String, Object?> local) {
    final base = state.base?.values ?? const {};
    final keep = keepWhenMissing;
    final missing = keep == null
        ? const <String>[]
        : [
            for (final k in base.keys)
              if (!local.containsKey(k) && keep(k)) k
          ];
    if (state.deferred.isEmpty && missing.isEmpty) return local;
    final out = {...local};
    for (final k in missing) {
      out[k] = base[k];
    }
    for (final e in state.deferred.entries) {
      // Edited since it was held: the edit on top of the base's value
      // ([rebaseHeldEdit]).
      final v = syncValuesEqual(local[e.key], e.value)
          ? base[e.key]
          : rebaseHeldEdit(e.value, local[e.key], base[e.key], key: e.key);
      if (v == null) {
        out.remove(e.key);
      } else {
        out[e.key] = v;
      }
    }
    return out;
  }

  /// [local] with each [skipKey] key read as [remote]'s value, or [base]'s
  /// while [remote] (null = not fetched yet) lacks it; neither holds it =
  /// left out. A pass-through key never differs from what the server sends.
  Map<String, Object?> _passThrough(Map<String, Object?> local,
      Map<String, Object?>? remote, Map<String, Object?>? base) {
    final skip = skipKey;
    if (skip == null) return local;
    final keys = {
      ...local.keys,
      ...?remote?.keys,
      ...?base?.keys,
    }.where(skip);
    if (keys.isEmpty) return local;
    final out = {...local};
    for (final k in keys) {
      final v = remote != null && remote.containsKey(k) ? remote[k] : base?[k];
      if (v == null) {
        out.remove(k);
      } else {
        out[k] = v;
      }
    }
    return out;
  }

  /// A part turned back on here takes the synced copy: each of its [keys]
  /// that differs from the last merged snapshot (the base) is held like a
  /// join's key ([SyncState.deferred]), so the next sync reads it as
  /// unchanged here and writes the server's value over this device's own
  /// copy (a key only this device has is removed), or keeps it held for the
  /// cold start when it can't be written while the app runs. Nothing is
  /// uploaded for them. [skipKey] must no longer skip them. Returns how many
  /// keys will be replaced.
  Future<int> takeSynced(bool Function(String key) keys) async {
    final running = _running;
    if (running != null) await running;
    final state = await store.load();
    final base = state?.base;
    if (state == null || base == null) return 0;
    final local = await data.exportForSync();
    final held = <String, Object?>{
      for (final k in {...local.keys, ...base.values.keys})
        if (keys(k) && !syncValuesEqual(local[k], base.values[k])) k: local[k],
    };
    if (held.isEmpty) return 0;
    await store.save(state.copyWith(
      deferred: {...state.deferred, ...held},
      pending: {
        for (final e in state.pending.entries)
          if (!held.containsKey(e.key)) e.key: e.value
      },
    ));
    debugPrint('Sync: ${held.length} key(s) take the synced copy '
        '(part back on)');
    return held.length;
  }

  /// [remote] as the merge reads it: each [keepWhenServerMissing] key the
  /// server left out while the last synced copy ([base]) and this device
  /// ([local]) still hold it counts as unchanged there (its base value).
  /// The upload then compares the merge with the real snapshot, so the key
  /// goes back to the server.
  SyncSnapshot _withKeptKeys(
      SyncSnapshot? base, SyncSnapshot remote, Map<String, Object?> local) {
    final keep = keepWhenServerMissing;
    if (keep == null || base == null) return remote;
    final kept = [
      for (final e in base.values.entries)
        if (!remote.values.containsKey(e.key) &&
            local.containsKey(e.key) &&
            keep(e.key, remote.values))
          e.key
    ];
    if (kept.isEmpty) return remote;
    debugPrint('Sync: kept ${kept.length} list(s) another device left out: '
        '${kept.take(6).map(syncKeyLabel).join(', ')}'
        '${kept.length > 6 ? ' +${kept.length - 6} more' : ''}');
    return SyncSnapshot({
      ...remote.values,
      for (final k in kept) k: base.values[k],
    }, {
      ...remote.stamps,
      for (final k in kept)
        if (base.stamps[k] != null) k: base.stamps[k]!,
    });
  }

  /// [offline] ([applyHeld]): the base stands in for the server's
  /// snapshot; nothing is fetched or uploaded and the base stays.
  Future<SyncResult?> _sync(http.Client? httpClient,
      bool Function(String key)? applyNow, bool pushLocal, bool offline) async {
    var state = await store.load();
    if (state == null) return null;
    if (offline && (state.base == null || state.deferred.isEmpty)) {
      return SyncResult(
          pulled: 0, pushed: false, deferred: state.deferred.length);
    }
    if (state.deviceId == null) {
      // Saved before the device limit: take a slot from now on.
      state = SyncState(
          secret: state.secret,
          deviceId: newSyncDeviceId(),
          version: state.version,
          base: state.base,
          pending: state.pending,
          deferred: state.deferred,
          lastSync: state.lastSync);
    }
    final local = await data.exportForSync();
    final skip = skipKey;
    // Read with every held key, edited ones included (their edit goes on
    // top of the base's value, see [_effectiveLocal]); keys passed through
    // ([skipKey]) as the base's value: no change of ours to stamp.
    final effective =
        _passThrough(_effectiveLocal(state, local), null, state.base?.values);
    // Held keys the user has since edited here are ordinary changes now
    // (rebased in [effective]). The saved state keeps them held until a
    // round completes: saved trimmed, a round cut short (network, busy,
    // app closed) left the next one reading the raw edited list as the
    // change, and other devices' entries looked removed (one star on a
    // just-linked TV after a failed sync emptied the other TV's
    // favourites, 2026-11-20).
    // A held key of a part turned off here is dropped: this device keeps
    // its own copy.
    final deferred = {
      for (final e in state.deferred.entries)
        if (syncValuesEqual(local[e.key], e.value) &&
            (skip == null || !skip(e.key)))
          e.key: e.value
    };
    state = state.copyWith(
        pending: stampLocalChanges(
            state.base,
            effective,
            skip == null
                ? state.pending
                : {
                    for (final e in state.pending.entries)
                      if (!skip(e.key)) e.key: e.value
                  },
            _now().millisecondsSinceEpoch));
    await store.save(state);

    final client = offline
        ? null
        : await SyncClient.forSecret(state.secret,
            deviceId: state.deviceId,
            label: deviceLabel,
            client: httpClient,
            server: state.server);
    try {
      for (var attempt = 0;; attempt++) {
        final remote = client == null
            ? SyncRemote(state!.version, null)
            : await client.fetch(
                knownVersion: state!.base == null ? null : state.version);
        // Keys held from a live sync (SyncState.deferred) are written by
        // exactly this cold sync, so they always take the full path.
        if (!offline &&
            !pushLocal &&
            remote.snapshot == null &&
            remote.version != 0 &&
            deferred.isEmpty) {
          return SyncResult(
              pulled: 0,
              pushed: false,
              deferred: state.deferred.length,
              pushLater: true);
        }
        // Unchanged on the server: it still holds our base.
        final serverSnap = remote.snapshot ?? state.base!;
        // What this sync leaves out (a profile with its own sync), from
        // every side of the merge; the upload compares with [serverSnap],
        // so the server's copy loses it.
        final drop = _leaveOutFor(serverSnap.values);
        final remoteSnap = _withoutKeys(serverSnap, drop);
        var mine = _without(effective, drop);
        final source = _without(local, drop);
        final held = _without(deferred, drop);
        // The server lost it (3 months unused): start it again from here
        // instead of reading that as "everything was removed".
        final rawBase = remote.version == 0 && !offline ? null : state.base;
        final base = rawBase == null ? null : _withoutKeys(rawBase, drop);
        // Copies that give way to the server's this round ([takeServerFor]).
        final take = base == null
            ? null
            : takeServerFor?.call(base.values, remoteSnap.values);
        if (take != null) {
          final given = {...mine.keys, ...remoteSnap.values.keys}.where(take);
          if (given.isNotEmpty) {
            mine = {...mine};
            for (final k in given.toList()) {
              final b = base!.values[k];
              if (b == null) {
                mine.remove(k);
              } else {
                mine[k] = b;
              }
            }
            debugPrint('Sync: ${given.length} setting(s) take the copy another '
                'device put back');
          }
        }
        final pendingJoin = held.containsKey(AppConstants.keyPlaylists) ||
            held.containsKey(AppConstants.keyViewerProfiles);
        final joined = base == null || pendingJoin
            ? matchSyncJoin(mine, remoteSnap.values, source: source)
            : mine;
        final remapped = !syncValuesEqual(joined, mine);
        // Passed-through keys read as the server sends them.
        final matched = _passThrough(joined, remoteSnap.values, base?.values);
        final merged = mergeSync(
            base: base,
            local: matched,
            remote: _withKeptKeys(base, remoteSnap, matched),
            pending: remapped
                ? stampLocalChanges(
                    base, matched, const {}, _now().millisecondsSinceEpoch)
                : _without(
                    state.pending,
                    (k) =>
                        (drop?.call(k) ?? false) || (take?.call(k) ?? false)),
            newestFirst: newestFirst);
        // Keep remapped references together until the loaded playlists and
        // viewer profiles can adopt their new identities at cold start.
        final holdJoin = applyNow != null &&
            (!applyNow(AppConstants.keyPlaylists) ||
                !applyNow(AppConstants.keyViewerProfiles)) &&
            (remapped ||
                (pendingJoin &&
                    !syncValuesEqual(
                        matchSyncJoin(source, remoteSnap.values), source)));

        // What this device has to write, split into now and later.
        final changed = <String, Object?>{};
        final removed = <String>{};
        final hold = <String, Object?>{};
        var passed = 0;
        for (final key in {...merged.values.keys, ...source.keys}) {
          final v = merged.values[key];
          if (syncValuesEqual(v, source[key])) continue;
          if (skip != null && skip(key)) {
            // This device keeps its own copy.
            passed++;
          } else if (holdJoin || (applyNow != null && !applyNow(key))) {
            hold[key] = source[key];
          } else if (v == null) {
            removed.add(key);
          } else {
            changed[key] = v;
          }
        }

        if (passed > 0) {
          debugPrint('Sync: $passed key(s) passed through (parts off)');
        }

        // Upload first: losing the race (412) then leaves nothing half
        // written here.
        var version = remote.version;
        var pushed = false;
        if (client != null &&
            (remote.version == 0 ||
                !syncValuesEqual(merged.toJson(), serverSnap.toJson()))) {
          // Which settings changed (names only, never values): every
          // 5-minute sync re-uploaded the whole 325 KB snapshot on the
          // owner's Formuler while he only watched live TV (LOG-5BW3NJ).
          final names = [
            for (final k in {...merged.values.keys, ...serverSnap.values.keys})
              if (!syncValuesEqual(merged.values[k], serverSnap.values[k])) k
          ];
          debugPrint('Sync: upload for ${names.length} changed '
              '${names.isEmpty ? '(timestamps only)' : names.take(8).map(syncKeyLabel).join(', ')}');
          try {
            version = await client.put(merged, remote.version);
            pushed = true;
          } on SyncConflict {
            if (attempt >= 2) rethrow;
            continue;
          }
        }

        // The user changed one of these keys meanwhile: keep the old base
        // so the next sync merges that edit properly. (Not offline: the
        // launch runs it before anything else can write.)
        if (!offline) {
          final now = await data.exportForSync();
          if ([...changed.keys, ...removed]
              .any((k) => !syncValuesEqual(now[k], local[k]))) {
            return SyncResult(pulled: 0, pushed: pushed, busy: true);
          }
        }
        if (changed.isNotEmpty || removed.isNotEmpty) {
          // Send log: which keys other devices changed here (names only),
          // and how favourites moved, per playlist (LOG-LGX8TV: favourites
          // gone after an update, "10 in" was all the log said).
          final written = [...changed.keys, ...removed];
          debugPrint('Sync: in ${written.take(12).map(syncKeyLabel).join(', ')}'
              '${written.length > 12 ? ' +${written.length - 12} more' : ''}');
          for (final key in written) {
            if (!key.startsWith(AppConstants.keyFavorites)) continue;
            debugPrint('Sync: ${syncKeyLabel(key)} '
                '${syncListChange(local[key], changed[key])}');
          }
          await data.applySyncChanges(changed, removed);
        }
        state = offline
            // Everything held is written now; the base stays what the
            // server holds, so the next sync sends what differs from it
            // (edits rebased onto held keys, remapped ids) as changes.
            ? state.copyWith(deferred: const {})
            : state.copyWith(
                version: version,
                base: merged,
                pending: const {},
                deferred: {
                  for (final e in held.entries)
                    if (!changed.containsKey(e.key) &&
                        !removed.contains(e.key) &&
                        // The merge kept it as it is here: nothing to write.
                        !(trimSettledHeld &&
                            syncValuesEqual(e.value, merged.values[e.key])))
                      e.key: e.value,
                  ...hold,
                },
                lastSync: _now());
        await store.save(state);
        return SyncResult(
            pulled: changed.length + removed.length,
            pushed: pushed,
            applied: {...changed.keys, ...removed},
            deferred: state.deferred.length,
            bytes: pushed ? client!.lastPutBytes : 0);
      }
    } finally {
      if (httpClient == null) client?.close();
    }
  }
}
