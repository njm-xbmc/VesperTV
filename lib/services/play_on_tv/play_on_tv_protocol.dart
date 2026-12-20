// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:cryptography/cryptography.dart';

import '../music/music_models.dart' show MusicArtistRef, MusicTrack;

/// **Play on TV** (owner + Discord, 2026-12-07: "Play on TV option from a
/// phone. Using same wifi or maybe with syncd devices"): a phone picks a
/// live channel, a movie, an episode or a Media Hub title, picks a TV by
/// name, and VesperTV open on that TV plays it. dev-notes/features.md "Play
/// on TV" has the whole design; this file is the wire format both sides
/// share (no Flutter, no app services: unit-tested on its own).
///
/// Two ways in, one message:
/// - **Same Wi-Fi**: the phone finds TVs with a UDP probe
///   ([kPlayOnTvDiscoveryPort]) and talks to the TV's small HTTP server
///   (`/vtv-play/hello`, `/vtv-play/send`). Every message is bound to a
///   one-time challenge from `hello`, so a copy can't be played again.
/// - **Through the sync** (the TV isn't on the phone's network): the relay's
///   `/api/sync/<id>/play` routes (tools/pair_relay/play_link.py), which only
///   carry sealed bytes.
///
/// Trust: devices on the same sync seal with a key derived from the sync
/// secret ([PlayOnTvSyncKeys]); a phone that isn't on the TV's sync pairs
/// with an X25519 key ([PlayOnTvIdentity]) and the TV asks once on screen
/// before it plays anything from it ([PlayOnTvAllowed]).

/// The UDP port TVs listen on for discovery probes.
const int kPlayOnTvDiscoveryPort = 47631;

/// The TV's HTTP server port when free (else any): a steady port keeps the
/// address in the TV's sync label right across launches.
const int kPlayOnTvHttpPort = 47632;

const int kPlayOnTvVersion = 1;

/// A TV's features, as its beacon, `hello` and sync label list them: what
/// it takes beyond the first Play on TV build's kinds. A TV with no list at
/// all is that first build; a list without a feature can't do it. A phone
/// never sends a kind the TV doesn't list.
const String kPlayOnTvMusicFeature = 'music';

/// A feature list as sent ([kPlayOnTvMusicFeature]); null = none sent.
List<String>? playOnTvFeatures(Object? json) => json is List
    ? [
        for (final f in json.take(16))
          if (f is String) f
      ]
    : null;

/// What a phone sends: the kinds a TV knows how to find.
enum PlayOnTvKind { live, movie, episode, show, hub, music }

/// What the TV did with a message. [name] is the wire code.
enum PlayOnTvResult {
  /// It plays now.
  playing,

  /// It's in a group locked with the parental PIN: the TV asks for it.
  pin,

  /// Nothing like it in this TV's playlists (or its profile hides it).
  missing,

  /// The viewer said no to this phone, or the phone isn't allowed.
  refused,

  /// The TV is already asking about another phone.
  busy,

  /// Something else went wrong on the TV.
  failed,

  /// The TV has no V-Musik for this profile (Apple TV, the tab hidden).
  nomusic,

  /// VesperTV isn't ready to play: still starting, or no profile chosen yet
  /// (Who's watching?, a locked profile's PIN). Nothing was asked or
  /// remembered. A phone from before this reads it as [failed].
  notready,

  /// Sent through a profile's own sync while the TV is on another profile:
  /// switch to it on the TV first. A phone from before this reads it as
  /// [failed].
  otherprofile,

  // Only on the phone (never sent by a TV):

  /// VesperTV isn't open on the TV (the relay says so).
  offline,

  /// Neither the Wi-Fi nor the relay reached the TV.
  unreachable,

  /// The TV's VesperTV is too old for what was picked: not sent.
  update;

  static PlayOnTvResult parse(Object? code) => PlayOnTvResult.values
      .firstWhere((r) => r.name == code, orElse: () => PlayOnTvResult.failed);
}

/// The phone's playlist the item comes from. Playlist ids differ per device
/// (a playlist added on each device on its own, `matchSyncPlaylists`), so
/// the TV finds its own copy by [account]: a hash of the provider account
/// (sync_merge.dart `syncPlaylistAccount`), never the address or login.
class PlayOnTvPlaylistRef {
  const PlayOnTvPlaylistRef(
      {this.account = '', required this.id, this.name = ''});

  final String account;
  final String id;
  final String name;

  /// [syncPlaylistAccount]'s text as sent: 32 hex characters.
  static String accountHash(String? account) => account == null
      ? ''
      : hash.sha256.convert(utf8.encode(account)).toString().substring(0, 32);

  Map<String, Object?> toJson() =>
      {if (account.isNotEmpty) 'a': account, 'i': id, 'n': name};

  static PlayOnTvPlaylistRef? fromJson(Object? json) {
    if (json is! Map || json['i'] is! String) return null;
    return PlayOnTvPlaylistRef(
        account: json['a'] is String ? json['a'] as String : '',
        id: json['i'] as String,
        name: json['n'] is String ? json['n'] as String : '');
  }
}

/// A Media Hub title: the source by a hash of its add-on address (the TV
/// has the same sources through the sync, and an add-on address can hold
/// a debrid key), the title's preview and, for an episode, which one.
class PlayOnTvHubRef {
  const PlayOnTvHubRef(
      {required this.source,
      required this.meta,
      this.videoId,
      this.season = 0,
      this.episode = 0});

  final String source;

  /// `ArchiveMeta.toJson()` without episodes (id, type, name, poster...).
  final Map<String, Object?> meta;
  final String? videoId;
  final int season, episode;

  static String sourceHash(String manifestUrl) =>
      hash.sha256.convert(utf8.encode(manifestUrl)).toString().substring(0, 32);

  Map<String, Object?> toJson() => {
        's': source,
        'm': meta,
        if (videoId != null) 'v': videoId,
        if (season > 0) 'se': season,
        if (episode > 0) 'ep': episode,
      };

  static PlayOnTvHubRef? fromJson(Object? json) {
    if (json is! Map || json['s'] is! String || json['m'] is! Map) return null;
    return PlayOnTvHubRef(
        source: json['s'] as String,
        meta: (json['m'] as Map).cast<String, Object?>(),
        videoId: json['v'] is String ? json['v'] as String : null,
        season: _int(json['se']),
        episode: _int(json['ep']));
  }
}

/// What of V-Musik a phone sends: a song (then its radio), the queue as it
/// is, a list of the phone's own, an album or YouTube Music playlist, or an
/// artist's Mix.
enum PlayOnTvMusicType { song, queue, list, album, playlist, mix }

/// V-Musik's part of a [PlayOnTvItem]: ids and titles (and each song's
/// cover address), never a sound's address: the TV asks its own V-Musik.
class PlayOnTvMusic {
  const PlayOnTvMusic(
      {required this.type,
      this.title = '',
      this.id = '',
      this.params,
      this.tracks = const [],
      this.index = 0});

  final PlayOnTvMusicType type;

  /// The list's, album's or artist's name (the TV's "Playing from").
  final String title;

  /// An album's / playlist's / artist's browse id (and its params).
  final String id;
  final String? params;

  /// The song, the queue or the list; an album's or playlist's songs too,
  /// for one only the phone's account can open.
  final List<MusicTrack> tracks;

  /// Where [tracks] starts (the queue's playing song).
  final int index;

  /// The most the songs may take: the relay takes 16 KB a message.
  static const budget = 12000;

  /// [tracks] cut to what one message holds, keeping [index]'s song, what
  /// follows it, then what came before. Every song kept goes with its id,
  /// title and artist; the nearest ones with their cover and album too
  /// while there's room. The TV's radio carries on after the last one.
  static ({List<MusicTrack> tracks, int index}) fit(
      List<MusicTrack> tracks, int index,
      {int budget = PlayOnTvMusic.budget}) {
    if (tracks.isEmpty) return (tracks: const <MusicTrack>[], index: 0);
    final at = index.clamp(0, tracks.length - 1);
    int size(MusicTrack t) => utf8.encode(jsonEncode(t.toJson())).length + 1;
    String cut(String s) => s.length > 80 ? s.substring(0, 80) : s;
    final kept = <int, MusicTrack>{};
    var used = 0;
    final order = [
      for (var i = at; i < tracks.length; i++) i,
      for (var i = at - 1; i >= 0; i--) i,
    ];
    for (final (n, i) in order.indexed) {
      final t = tracks[i];
      final small = MusicTrack(
          videoId: t.videoId,
          title: cut(t.title),
          artists: [
            if (t.artists.isNotEmpty) MusicArtistRef(cut(t.artistLine))
          ],
          duration: t.duration);
      // The playing song and the next few go whole whatever the length.
      final pick = n < 12 && used + size(t) <= budget ? t : small;
      if (used + size(pick) > budget) break;
      used += size(pick);
      kept[i] = pick;
    }
    for (final i in order) {
      final small = kept[i];
      if (small == null || identical(small, tracks[i])) continue;
      final extra = size(tracks[i]) - size(small);
      if (used + extra > budget) continue;
      used += extra;
      kept[i] = tracks[i];
    }
    final places = kept.keys.toList()..sort();
    return (
      tracks: [for (final i in places) kept[i]!],
      index: places.indexOf(at).clamp(0, places.length),
    );
  }

  Map<String, Object?> toJson() => {
        'y': type.name,
        if (title.isNotEmpty) 't': title,
        if (id.isNotEmpty) 'i': id,
        if (params != null) 'p': params,
        if (tracks.isNotEmpty) 's': [for (final t in tracks) t.toJson()],
        if (index > 0) 'x': index,
      };

  static PlayOnTvMusic? fromJson(Object? json) {
    if (json is! Map) return null;
    final type =
        PlayOnTvMusicType.values.where((t) => t.name == json['y']).firstOrNull;
    if (type == null) return null;
    final id = json['i'] is String ? json['i'] as String : '';
    final songs = json['s'];
    final tracks = <MusicTrack>[
      if (songs is List)
        for (final s in songs.take(500))
          if (MusicTrack.fromJson(s) case final track?) track
    ];
    final byId = type == PlayOnTvMusicType.album ||
        type == PlayOnTvMusicType.playlist ||
        type == PlayOnTvMusicType.mix;
    if (byId ? id.isEmpty : tracks.isEmpty) return null;
    final index = _int(json['x']);
    return PlayOnTvMusic(
        type: type,
        title: json['t'] is String ? json['t'] as String : '',
        id: id,
        params: json['p'] is String ? json['p'] as String : null,
        tracks: tracks,
        index: index >= 0 && index < tracks.length ? index : 0);
  }
}

/// One thing to play, named so the TV can find its own copy: the playlist
/// ([PlayOnTvPlaylistRef]) + the provider's raw id, with the name, group
/// and season / episode numbers when that fails. Never a stream address:
/// the TV plays from its own playlists or not at all.
class PlayOnTvItem {
  const PlayOnTvItem({
    required this.kind,
    required this.name,
    this.playlist,
    this.rawId = '',
    this.group = '',
    this.seriesId,
    this.showName = '',
    this.season = 0,
    this.episode = 0,
    this.hub,
    this.music,
  });

  final PlayOnTvKind kind;

  /// The channel, movie, episode or show name as the phone shows it.
  final String name;
  final PlayOnTvPlaylistRef? playlist;

  /// `Channel.rawId` (live, movie, episode) or '' (show, hub).
  final String rawId;
  final String group;

  /// An Xtream show's id (episode, show).
  final int? seriesId;

  /// The show an episode belongs to.
  final String showName;

  /// 0 = not known.
  final int season, episode;
  final PlayOnTvHubRef? hub;
  final PlayOnTvMusic? music;

  /// What the TV and the phone call it in their notices.
  String get title =>
      (kind == PlayOnTvKind.episode || kind == PlayOnTvKind.hub) &&
              showName.isNotEmpty
          ? (season > 0 && episode > 0
              ? '$showName S${season.toString().padLeft(2, '0')}'
                  'E${episode.toString().padLeft(2, '0')}'
              : showName)
          : name;

  Map<String, Object?> toJson() => {
        'k': kind.name,
        'n': name,
        if (playlist != null) 'pl': playlist!.toJson(),
        if (rawId.isNotEmpty) 'r': rawId,
        if (group.isNotEmpty) 'g': group,
        if (seriesId != null) 'si': seriesId,
        if (showName.isNotEmpty) 'sn': showName,
        if (season > 0) 'se': season,
        if (episode > 0) 'ep': episode,
        if (hub != null) 'h': hub!.toJson(),
        if (music != null) 'mu': music!.toJson(),
      };

  static PlayOnTvItem? fromJson(Object? json) {
    if (json is! Map || json['n'] is! String) return null;
    final kind =
        PlayOnTvKind.values.where((k) => k.name == json['k']).firstOrNull;
    if (kind == null) return null;
    final hub = PlayOnTvHubRef.fromJson(json['h']);
    if (kind == PlayOnTvKind.hub && hub == null) return null;
    final music = PlayOnTvMusic.fromJson(json['mu']);
    if (kind == PlayOnTvKind.music && music == null) return null;
    return PlayOnTvItem(
      kind: kind,
      name: json['n'] as String,
      playlist: PlayOnTvPlaylistRef.fromJson(json['pl']),
      rawId: json['r'] is String ? json['r'] as String : '',
      group: json['g'] is String ? json['g'] as String : '',
      seriesId: json['si'] is num ? (json['si'] as num).toInt() : null,
      showName: json['sn'] is String ? json['sn'] as String : '',
      season: _int(json['se']),
      episode: _int(json['ep']),
      hub: hub,
      music: music,
    );
  }
}

int _int(Object? v) => v is num ? v.toInt() : 0;

/// One request as the TV reads it, once opened.
class PlayOnTvMessage {
  PlayOnTvMessage({
    required this.item,
    required this.fromName,
    this.fromKind = 'phone',
    this.positionMs,
    String? id,
    int? sentAt,
  })  : id = id ?? randomPlayOnTvId(),
        sentAt = sentAt ?? DateTime.now().millisecondsSinceEpoch;

  final PlayOnTvItem item;

  /// The sending device's name ("Pixel 8") and kind.
  final String fromName, fromKind;

  /// Where a movie / episode was on the phone: the TV goes on from there.
  final int? positionMs;

  /// Random: the TV takes each one once.
  final String id;
  final int sentAt;

  Map<String, Object?> toJson() => {
        'v': kPlayOnTvVersion,
        'id': id,
        't': sentAt,
        'from': {'n': fromName, 'k': fromKind},
        'item': item.toJson(),
        if (positionMs != null && positionMs! > 0) 'pos': positionMs,
      };

  static PlayOnTvMessage? fromJson(Object? json) {
    if (json is! Map || json['id'] is! String) return null;
    final item = PlayOnTvItem.fromJson(json['item']);
    final from = json['from'];
    if (item == null || from is! Map || from['n'] is! String) return null;
    final name = (from['n'] as String).trim();
    return PlayOnTvMessage(
      item: item,
      fromName: name.length > 60 ? name.substring(0, 60) : name,
      fromKind: from['k'] is String ? from['k'] as String : 'phone',
      positionMs: json['pos'] is num ? (json['pos'] as num).toInt() : null,
      id: json['id'] as String,
      sentAt: json['t'] is num ? (json['t'] as num).toInt() : 0,
    );
  }
}

/// What the TV answers: a [PlayOnTvResult] and the title it plays.
class PlayOnTvAnswer {
  const PlayOnTvAnswer(this.result, {this.title = ''});
  final PlayOnTvResult result;
  final String title;

  Map<String, Object?> toJson() =>
      {'r': result.name, if (title.isNotEmpty) 't': title};

  static PlayOnTvAnswer fromJson(Object? json) => json is Map
      ? PlayOnTvAnswer(PlayOnTvResult.parse(json['r']),
          title: json['t'] is String ? json['t'] as String : '')
      : const PlayOnTvAnswer(PlayOnTvResult.failed);
}

/// A TV as the discovery probe's answer describes it.
class PlayOnTvBeacon {
  const PlayOnTvBeacon(
      {required this.id,
      required this.name,
      this.kind = 'tv',
      required this.port,
      this.syncTag = '',
      this.features});

  /// The TV's random Play on TV id (also in its sync label).
  final String id;
  final String name, kind;

  /// Its HTTP server.
  final int port;

  /// [PlayOnTvSyncKeys.tagFor] its id on its sync ('' = not syncing): a
  /// phone on the same sync recognises it; nobody else learns anything.
  final String syncTag;

  /// See [kPlayOnTvMusicFeature].
  final List<String>? features;

  static List<int> probe() =>
      utf8.encode(jsonEncode({'vtv': 'play?', 'v': kPlayOnTvVersion}));

  static bool isProbe(List<int> data) {
    try {
      final m = jsonDecode(utf8.decode(data));
      return m is Map && m['vtv'] == 'play?';
    } catch (_) {
      return false;
    }
  }

  List<int> encode() => utf8.encode(jsonEncode({
        'vtv': 'play',
        'v': kPlayOnTvVersion,
        'id': id,
        'n': name,
        'k': kind,
        'p': port,
        if (syncTag.isNotEmpty) 'st': syncTag,
        if (features != null) 'f': features,
      }));

  static PlayOnTvBeacon? decode(List<int> data) {
    try {
      final m = jsonDecode(utf8.decode(data));
      if (m is! Map ||
          m['vtv'] != 'play' ||
          m['id'] is! String ||
          m['n'] is! String ||
          m['p'] is! num) {
        return null;
      }
      final port = (m['p'] as num).toInt();
      if (port <= 0 || port > 65535) return null;
      return PlayOnTvBeacon(
          id: m['id'] as String,
          name: m['n'] as String,
          kind: m['k'] is String ? m['k'] as String : 'tv',
          port: port,
          syncTag: m['st'] is String ? m['st'] as String : '',
          features: playOnTvFeatures(m['f']));
    } catch (_) {
      return null;
    }
  }
}

// ------------------------------------------------------------------ crypto

/// Random ids and challenges: 16 bytes, base64url.
String randomPlayOnTvId([int bytes = 16]) {
  final rng = Random.secure();
  return base64Url
      .encode(List<int>.generate(bytes, (_) => rng.nextInt(256)))
      .replaceAll('=', '');
}

String _b64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

List<int>? decodePlayOnTvB64(Object? text) {
  if (text is! String || text.isEmpty) return null;
  try {
    return base64Url.decode(base64Url.normalize(text));
  } catch (_) {
    return null;
  }
}

const _sealVersion = 1;

/// AES-256-GCM: `[version][nonce 12][ciphertext][tag 16]`, [aad] binding
/// the box to where it goes (a TV, a challenge, a message) so it opens
/// nowhere else.
Future<Uint8List> sealPlayOnTv(
    List<int> key, List<int> clear, String aad) async {
  final box = await AesGcm.with256bits()
      .encrypt(clear, secretKey: SecretKey(key), aad: utf8.encode(aad));
  return Uint8List.fromList(
      [_sealVersion, ...box.nonce, ...box.cipherText, ...box.mac.bytes]);
}

/// [sealPlayOnTv]'s plaintext, or null (wrong key, other [aad], damaged).
Future<List<int>?> openPlayOnTv(
    List<int> key, List<int> blob, String aad) async {
  if (blob.length < 1 + 12 + 16 || blob[0] != _sealVersion) return null;
  try {
    return await AesGcm.with256bits().decrypt(
        SecretBox(blob.sublist(13, blob.length - 16),
            nonce: blob.sublist(1, 13),
            mac: Mac(blob.sublist(blob.length - 16))),
        secretKey: SecretKey(key),
        aad: utf8.encode(aad));
  } on SecretBoxAuthenticationError {
    return null;
  } catch (_) {
    return null;
  }
}

/// Seals [json] for [aad] as base64url text.
Future<String> sealPlayOnTvJson(
        List<int> key, Map<String, Object?> json, String aad) async =>
    _b64(await sealPlayOnTv(key, utf8.encode(jsonEncode(json)), aad));

/// Opens [sealPlayOnTvJson]'s text; null when it doesn't open.
Future<Map<String, Object?>?> openPlayOnTvJson(
    List<int> key, Object? text, String aad) async {
  final blob = decodePlayOnTvB64(text);
  if (blob == null) return null;
  final clear = await openPlayOnTv(key, blob, aad);
  if (clear == null) return null;
  try {
    final m = jsonDecode(utf8.decode(clear));
    return m is Map ? m.cast<String, Object?>() : null;
  } catch (_) {
    return null;
  }
}

/// Where a box goes ([sealPlayOnTv]'s aad).
class PlayOnTvAad {
  PlayOnTvAad._();

  /// A message over the Wi-Fi to TV [receiverId], for [challenge].
  static String lan(String mode, String receiverId, String challenge) =>
      'vtv-play/lan/$mode/$receiverId/$challenge';

  /// A message through the relay to the sync place [slot].
  static String relay(String slot) => 'vtv-play/relay/$slot';

  /// The TV's answer to message [id] (relay).
  static String answer(String id) => 'vtv-play/answer/$id';
}

/// The keys every device of one sync derives from the sync secret (never
/// the sync's own storage key): one seals messages, one makes the tag a TV
/// shows on the Wi-Fi ([PlayOnTvBeacon.syncTag]).
class PlayOnTvSyncKeys {
  const PlayOnTvSyncKeys(this.key, this.tagKey);
  final List<int> key, tagKey;

  static Future<PlayOnTvSyncKeys> fromSecret(List<int> secret) async {
    Future<List<int>> part(String label) async {
      final k = await Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
          secretKey: SecretKey(secret),
          nonce: utf8.encode('vesper-play-v1'),
          info: utf8.encode(label));
      return k.extractBytes();
    }

    return PlayOnTvSyncKeys(await part('key'), await part('tag'));
  }

  /// The tag of TV [receiverId] on this sync: 12 bytes of an HMAC.
  String tagFor(String receiverId) => _b64(hash.Hmac(hash.sha256, tagKey)
      .convert(utf8.encode(receiverId))
      .bytes
      .sublist(0, 12));
}

/// This device's Play on TV identity, kept on the device only: [id] names
/// a TV on the Wi-Fi and in its sync label; the X25519 key pairs a phone
/// that isn't on the TV's sync.
class PlayOnTvIdentity {
  PlayOnTvIdentity._(this.id, this._pair, this.publicKey);

  final String id;
  final SimpleKeyPair _pair;
  final List<int> publicKey;

  String get publicKeyText => _b64(publicKey);

  static List<int> newSeed() {
    final rng = Random.secure();
    return List<int>.generate(32, (_) => rng.nextInt(256));
  }

  static Future<PlayOnTvIdentity> fromSeed(String id, List<int> seed) async {
    final pair = await X25519().newKeyPairFromSeed(seed);
    final public = await pair.extractPublicKey();
    return PlayOnTvIdentity._(id, pair, public.bytes);
  }

  /// The key a phone and a TV share (X25519, then HKDF): only those two
  /// can open what the other sealed with it.
  Future<List<int>> pairKey(List<int> theirPublic) async {
    final shared = await X25519().sharedSecretKey(
        keyPair: _pair,
        remotePublicKey:
            SimplePublicKey(theirPublic, type: KeyPairType.x25519));
    final k = await Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
        secretKey: shared,
        nonce: utf8.encode('vesper-play-v1'),
        info: utf8.encode('pair'));
    return k.extractBytes();
  }
}

/// A phone the viewer allowed on this TV ("Allow <phone> to play on this
/// TV?" > Allow): its public key and the name it had.
class PlayOnTvAllowed {
  const PlayOnTvAllowed(
      {required this.key, required this.name, required this.since});
  final String key;
  final String name;
  final DateTime since;

  Map<String, Object?> toJson() =>
      {'k': key, 'n': name, 't': since.millisecondsSinceEpoch};

  static PlayOnTvAllowed? fromJson(Object? json) {
    if (json is! Map || json['k'] is! String || json['n'] is! String) {
      return null;
    }
    return PlayOnTvAllowed(
        key: json['k'] as String,
        name: json['n'] as String,
        since: DateTime.fromMillisecondsSinceEpoch(_int(json['t'])));
  }

  static List<PlayOnTvAllowed> listFrom(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      return [
        for (final e in list)
          if (fromJson(e) case final a?) a
      ];
    } catch (_) {
      return [];
    }
  }

  static String listTo(List<PlayOnTvAllowed> list) =>
      jsonEncode([for (final a in list) a.toJson()]);
}

/// A sync this device is on, as Play on TV uses it.
class PlayOnTvSyncAccess {
  const PlayOnTvSyncAccess({
    required this.syncId,
    required this.token,
    required this.deviceId,
    required this.keys,
    this.relayRoot,
    this.viewer,
  });

  /// Null = the household's sync; else the profile (this device's id for
  /// it) whose own sync this is: what comes through it plays only for that
  /// profile.
  final String? viewer;

  /// The sync's id and write token on the relay (`VaultKeys` of the
  /// secret) and this device's raw place id (`X-Sync-Device`).
  final String syncId, token, deviceId;
  final PlayOnTvSyncKeys keys;

  /// `<relay>/api/sync` when the sync lives on VesperTV's relay; null on a
  /// Tuliprox / Dispatcharr (no relay path there: Wi-Fi only).
  final String? relayRoot;

  /// This device's place as the relay names it (`syncDeviceSlot`).
  String get slot =>
      hash.sha256.convert(ascii.encode(deviceId)).toString().substring(0, 32);

  Map<String, String> headers(Map<String, String> app) => {
        ...app,
        'X-Vault-Token': token,
        'X-Sync-Device': deviceId,
      };
}
