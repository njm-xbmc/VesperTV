// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/channel.dart';
import '../models/playlist_profile.dart';
import 'playlist_user_agent.dart';
import 'playlist_wireguard.dart';
import 'storage_service.dart';

/// What a background isolate needs to send one playlist's requests the way
/// the app does (`HttpOverrides.global` is per isolate): its DNS choice and
/// its WireGuard tunnel's running engine. Plain values, so it can be sent.
typedef PlaylistNetRoute = ({
  String playlistId,
  String? dns,
  Map<String, Object?>? tunnel,
});

/// Which DNS finds a playlist's provider (owner, 2026-12-04, from Nuvio
/// One's list: "DNS choice"; his answers: per playlist, this device only,
/// and System asks Cloudflare / Google when the provider's name isn't
/// found).
enum PlaylistDnsChoice { system, cloudflare, google }

/// A playlist's DNS: its loads and guides (Dart's HttpClient,
/// [PlaylistDnsOverrides]) and its streams (Android: the player's
/// `StreamDns.java`, through [streamHeaders]; Apple TV / iPhone: mpv and
/// AetherEngine open them through the app's loopback relay,
/// `PlaylistDnsRelay`). Every other connection is untouched.
class PlaylistDns {
  PlaylistDns._();
  static final instance = PlaylistDns._();

  /// Where a playlist's DNS works: Android, Apple TV and iPhone (Apple TV's
  /// Dart VM says iOS too). Not computers yet.
  static bool get supported =>
      debugSupported ?? (!kIsWeb && (Platform.isAndroid || Platform.isIOS));

  /// Tests: [supported] on any platform.
  @visibleForTesting
  static bool? debugSupported;

  /// Tests: whose way [host] goes.
  @visibleForTesting
  String? debugPlaylistOn(String host) => _playlistOn(host);

  /// The reserved header the Android player takes out (StreamDns.java).
  static const header = 'X-VesperTV-DNS';

  StorageService? _storage;
  Map<String, PlaylistDnsChoice> _choices = const {};

  /// Host -> the playlists on it: servers, M3U and guide links, streams
  /// played. Two playlists can share a server ([_playlistOn] picks).
  final Map<String, Set<String>> _hosts = {};

  /// Playlist hosts the system's DNS didn't find while Cloudflare / Google
  /// did, until when (they ask the system again after that).
  final Map<String, DateTime> _systemMissed = {};

  /// How long a host the system missed goes to Cloudflare / Google first.
  static const _missedFor = Duration(minutes: 10);

  bool _missed(String host) {
    final until = _systemMissed[host];
    if (until == null) return false;
    if (DateTime.now().isBefore(until)) return true;
    _systemMissed.remove(host);
    return false;
  }

  /// The playlist whose way [host] goes: one with a WireGuard tunnel first
  /// (nothing of it may go direct), then one with its own DNS choice, else
  /// the first seen.
  String? _playlistOn(String host) {
    final ids = _hosts[host];
    if (ids == null || ids.isEmpty) return null;
    if (PlaylistWireGuard.supported) {
      for (final id in ids) {
        if (PlaylistWireGuard.instance.tunnelFor(id) != null) return id;
      }
    }
    for (final id in ids) {
      if (choiceFor(id) != PlaylistDnsChoice.system) return id;
    }
    return ids.first;
  }

  /// [installPlaylistDns] ran in this isolate (Android).
  bool _installed = false;

  /// A background isolate loading one playlist ([installRoute]): every host
  /// there is that playlist's (a redirect too).
  String? _isolatePlaylist;

  final Map<String, (List<InternetAddress>, DateTime)> _answers = {};

  /// Tests: what Cloudflare / Google answer.
  @visibleForTesting
  Future<(List<InternetAddress>, Duration)> Function(
      PlaylistDnsChoice service, String host)? debugAsk;

  /// Tests: the system's answer.
  @visibleForTesting
  Future<List<InternetAddress>> Function(String host)? debugSystemLookup;

  void attach(StorageService storage) {
    _storage = storage;
    _choices = _read(storage.getPlaylistDns());
  }

  static Map<String, PlaylistDnsChoice> _read(Map<String, String> raw) => {
        for (final e in raw.entries)
          if (PlaylistDnsChoice.values.asNameMap()[e.value] case final c?)
            if (c != PlaylistDnsChoice.system) e.key: c
      };

  /// Remembers which hosts are [playlists]' (servers, M3U, guides).
  void notePlaylists(Iterable<PlaylistProfile> playlists) {
    for (final p in playlists) {
      for (final link in [
        p.m3uUrl,
        p.epgUrl,
        ...p.serverCandidates,
        ...?p.playlistEpgUrls,
      ]) {
        final host = _hostOf(link);
        if (host != null) (_hosts[host] ??= {}).add(p.id);
      }
    }
  }

  /// A link's host; addresses too (a WireGuard tunnel carries them, the
  /// DNS choice skips them in [connect]).
  static String? _hostOf(String? link) {
    if (link == null || link.isEmpty) return null;
    final host = Uri.tryParse(link.trim())?.host.toLowerCase() ?? '';
    return host.isEmpty ? null : host;
  }

  static bool _loopback(String host) =>
      host == 'localhost' ||
      (InternetAddress.tryParse(host)?.isLoopback ?? false);

  PlaylistDnsChoice choiceFor(String playlistId) =>
      _choices[playlistId] ?? PlaylistDnsChoice.system;

  Future<void> setChoice(String playlistId, PlaylistDnsChoice choice) async {
    final next = {..._choices};
    if (choice == PlaylistDnsChoice.system) {
      next.remove(playlistId);
    } else {
      next[playlistId] = choice;
    }
    _choices = next;
    _answers.clear();
    await _storage?.setPlaylistDns({
      for (final e in next.entries) e.key: e.value.name,
    });
    debugPrint('PlaylistDns: a playlist uses ${choice.name}');
  }

  /// [channel]'s headers for the Android player: its own, its playlist's
  /// User-Agent when it names none (`PlaylistUserAgent`), and the
  /// playlist's DNS, or `auto` once the system didn't find its server in
  /// this run. Every Android stream of a playlist opens with these (first
  /// play, reload, backup servers, a native zap, Multiview tiles).
  Map<String, String> streamHeaders(Channel channel) {
    // The declared format (X-VesperTV-Format) stays: streamController
    // takes it out before any request.
    final own = PlaylistUserAgent.instance.channelHeadersWithFormat(channel);
    // The playlist's WireGuard tunnel first (StreamTunnel.java): its DNS
    // is the tunnel's.
    final tunnel =
        PlaylistWireGuard.instance.streamHeaderFor(channel.playlistId);
    if (tunnel != null) {
      _noteStreamHost(channel);
      return {...own, PlaylistWireGuard.header: tunnel};
    }
    final value = streamChoiceFor(channel);
    if (value == null) return own;
    return {...own, header: value};
  }

  /// [channel]'s stream DNS: `cloudflare` / `google`, `auto` once the system
  /// didn't find its server in this run, else null (the system's, as
  /// before). Its host becomes the playlist's ([connect]).
  String? streamChoiceFor(Channel channel) {
    final host = _noteStreamHost(channel);
    return switch (choiceFor(channel.playlistId)) {
      PlaylistDnsChoice.cloudflare => 'cloudflare',
      PlaylistDnsChoice.google => 'google',
      PlaylistDnsChoice.system => host != null && _missed(host) ? 'auto' : null,
    };
  }

  String? _noteStreamHost(Channel channel) {
    final host = _hostOf(channel.url);
    if (host != null && channel.playlistId.isNotEmpty) {
      (_hosts[host] ??= {}).add(channel.playlistId);
    }
    return host;
  }

  /// [installPlaylistDns] ran in this isolate.
  bool get installed => _installed;

  /// `PlaylistDnsRelay`'s connections (Apple TV / iPhone streams): every
  /// host of [playlistId]'s stream (its server, a redirect's, the segments')
  /// by the playlist's DNS, as Android's StreamDns.java does for a whole
  /// stream; System = the system first, then Cloudflare / Google.
  Future<ConnectionTask<Socket>> connectAs(
      String playlistId, Uri uri, SecurityContext? context) async {
    final secure = uri.isScheme('https');
    final host = uri.host.toLowerCase();
    final port = uri.hasPort ? uri.port : (secure ? 443 : 80);
    if (_loopback(host) || InternetAddress.tryParse(host) != null) {
      return _plain(host, port, secure, context);
    }
    return _lookingUp(choiceFor(playlistId), host, port, secure, context);
  }

  /// [PlaylistDnsOverrides]' connection factory: a playlist's host through
  /// its DNS; anything else exactly as Dart's HttpClient would.
  Future<ConnectionTask<Socket>> connect(Uri uri, String? proxyHost,
      int? proxyPort, SecurityContext? context) async {
    final secure = uri.isScheme('https');
    final host = uri.host.toLowerCase();
    final port = uri.hasPort ? uri.port : (secure ? 443 : 80);
    // Through a proxy: the client talks to it (its own tunnel for https).
    if (proxyHost != null) return Socket.startConnect(proxyHost, proxyPort!);
    final playlist = _playlistOn(host) ?? _isolatePlaylist;
    if (playlist == null || _loopback(host)) {
      return _plain(host, port, secure, context);
    }
    // The playlist's WireGuard tunnel (PlaylistWireGuard): through it, never
    // direct (a tunnel that can't fails the connection).
    final tunnel = PlaylistWireGuard.instance.tunnelFor(playlist);
    if (tunnel != null && PlaylistWireGuard.supported) {
      return _throughTunnel(tunnel, host, port, secure, context);
    }
    // An address needs no DNS.
    if (InternetAddress.tryParse(host) != null) {
      return _plain(host, port, secure, context);
    }
    // The lookups happen inside the connection's socket future, so the
    // client's connectionTimeout and cancel cover them too.
    return _lookingUp(choiceFor(playlist), host, port, secure, context);
  }

  /// A connection to [host] by [choice]: System = the system first (Dart's
  /// own connection when it finds the name), Cloudflare / Google for a
  /// name it doesn't; else the chosen service.
  ConnectionTask<Socket> _lookingUp(PlaylistDnsChoice choice, String host,
      int port, bool secure, SecurityContext? context) {
    ConnectionTask<Socket>? inner;
    var cancelled = false;

    Future<Socket> plain() async {
      final task = await _plain(host, port, secure, context);
      inner = task;
      if (cancelled) task.cancel();
      return task.socket;
    }

    Future<Socket> open() async {
      if (choice == PlaylistDnsChoice.system && !_missed(host)) {
        var found = const <InternetAddress>[];
        try {
          found = await (debugSystemLookup ?? InternetAddress.lookup)(host);
        } on SocketException {
          // Not found by the system: Cloudflare, then Google.
        }
        if (found.isNotEmpty) return plain();
        final addresses = await resolve(host, choice);
        // Nobody knew it (no network yet, at boot or on wake): the
        // system's own error, as before, and the system is asked again
        // next time.
        if (addresses.isEmpty) return plain();
        _systemMissed[host] = DateTime.now().add(_missedFor);
        debugPrint("PlaylistDns: the system didn't find a playlist's server: "
            'Cloudflare / Google for the next 10 min');
        return _openAddresses(addresses, host, port, secure, context);
      }
      final addresses = await resolve(host, choice);
      if (addresses.isEmpty) return plain();
      return _openAddresses(addresses, host, port, secure, context);
    }

    final socket = open();
    return ConnectionTask.fromSocket(socket, () {
      cancelled = true;
      inner?.cancel();
      socket.then((s) => s.destroy()).ignore();
    });
  }

  /// [host]:[port] through [tunnel]'s relay port; the certificate is still
  /// checked against [host].
  Future<ConnectionTask<Socket>> _throughTunnel(WireGuardTunnel tunnel,
      String host, int port, bool secure, SecurityContext? context) async {
    Future<Socket> open() async {
      final relay =
          await PlaylistWireGuard.instance.relayPort(tunnel, host, port);
      final raw = await Socket.connect(InternetAddress.loopbackIPv4, relay,
          timeout: const Duration(seconds: 15));
      if (!secure) return raw;
      return SecureSocket.secure(raw, host: host, context: context);
    }

    final socket = open();
    return ConnectionTask.fromSocket(socket, () {
      socket.then((s) => s.destroy()).ignore();
    });
  }

  Future<ConnectionTask<Socket>> _plain(
          String host, int port, bool secure, SecurityContext? context) =>
      secure
          ? SecureSocket.startConnect(host, port, context: context)
          : Socket.startConnect(host, port);

  Future<Socket> _openAddresses(List<InternetAddress> addresses, String host,
      int port, bool secure, SecurityContext? context) async {
    Object? last;
    for (final address in addresses.take(3)) {
      try {
        final raw = await Socket.connect(address, port,
            timeout: const Duration(seconds: 8));
        if (!secure) return raw;
        // The certificate is checked against the name, not the address.
        return await SecureSocket.secure(raw, host: host, context: context);
      } catch (e) {
        last = e;
      }
    }
    throw last ?? SocketException('No address for $host');
  }

  /// [host]'s IPv4 addresses from Cloudflare / Google ([choice]'s first,
  /// the other if it can't answer: Android 7-8 don't trust Cloudflare's
  /// certificate). Kept for the answer's TTL (1 min to 1 h).
  Future<List<InternetAddress>> resolve(
      String host, PlaylistDnsChoice choice) async {
    final cached = _answers[host];
    if (cached != null && cached.$2.isAfter(DateTime.now())) return cached.$1;
    final order = choice == PlaylistDnsChoice.google
        ? const [PlaylistDnsChoice.google, PlaylistDnsChoice.cloudflare]
        : const [PlaylistDnsChoice.cloudflare, PlaylistDnsChoice.google];
    for (final service in order) {
      try {
        final (addresses, ttl) = await (debugAsk ?? _ask)(service, host);
        if (addresses.isEmpty) continue;
        _answers[host] = (addresses, DateTime.now().add(ttl));
        return addresses;
      } catch (e) {
        debugPrint('PlaylistDns: ${service.name} did not answer '
            '(${e.runtimeType})');
      }
    }
    return const [];
  }

  /// DNS over HTTPS (JSON) to the service's own address: no lookup for it.
  static Future<(List<InternetAddress>, Duration)> _ask(
      PlaylistDnsChoice service, String host) async {
    final name = Uri.encodeQueryComponent(host);
    final uri = Uri.parse(service == PlaylistDnsChoice.google
        ? 'https://8.8.8.8/resolve?name=$name&type=A'
        : 'https://1.1.1.1/dns-query?name=$name&type=A');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final request = await client.getUrl(uri);
      request.headers.set('accept', 'application/dns-json');
      final response =
          await request.close().timeout(const Duration(seconds: 6));
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 6));
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      return dohAnswer(body);
    } finally {
      client.close(force: true);
    }
  }

  /// [playlistId]'s route for a background isolate ([installRoute]): its DNS
  /// choice, and its tunnel's engine (started now; throws when it can't, so
  /// the load fails instead of going direct). Null where the app has no
  /// such routing (not Android).
  Future<PlaylistNetRoute?> routeFor(String playlistId) async {
    if (!_installed) return null;
    Map<String, Object?>? tunnel;
    final t = PlaylistWireGuard.instance.tunnelFor(playlistId);
    if (t != null && PlaylistWireGuard.supported) {
      final (control, token) = await PlaylistWireGuard.instance.engineFor(t);
      tunnel = {
        'id': t.id,
        'name': t.name,
        'text': t.text,
        'control': control,
        'token': token,
      };
    }
    return (
      playlistId: playlistId,
      dns: choiceFor(playlistId).name,
      tunnel: tunnel,
    );
  }

  /// In a background isolate: [route]'s playlist goes its way there (its DNS,
  /// its tunnel through the main isolate's engine), and so does every other
  /// host the isolate reaches (it loads only that playlist).
  static void installRoute(PlaylistNetRoute? route) {
    if (route == null) return;
    final dns = instance;
    dns._installed = true;
    dns._isolatePlaylist = route.playlistId;
    final choice = PlaylistDnsChoice.values.asNameMap()[route.dns];
    if (choice != null && choice != PlaylistDnsChoice.system) {
      dns._choices = {route.playlistId: choice};
    }
    final tunnel = route.tunnel;
    if (tunnel != null) {
      PlaylistWireGuard.instance.adopt(route.playlistId, tunnel);
    }
    HttpOverrides.global = PlaylistDnsOverrides();
  }

  /// Tests: as if [installPlaylistDns] had run here.
  @visibleForTesting
  set debugInstalled(bool value) => _installed = value;

  @visibleForTesting
  void debugReset() {
    _installed = false;
    _isolatePlaylist = null;
    _hosts.clear();
    _systemMissed.clear();
    _answers.clear();
    _choices = const {};
    debugAsk = null;
    debugSystemLookup = null;
  }
}

/// A DNS-over-HTTPS JSON answer's A records and how long to keep them.
@visibleForTesting
(List<InternetAddress>, Duration) dohAnswer(String body) {
  final json = jsonDecode(body);
  final answers = json is Map ? json['Answer'] : null;
  final out = <InternetAddress>[];
  var ttl = 3600;
  for (final a in answers is List ? answers : const []) {
    if (a is! Map || a['type'] != 1) continue;
    final address = InternetAddress.tryParse(a['data']?.toString() ?? '');
    if (address == null || address.type != InternetAddressType.IPv4) continue;
    out.add(address);
    final t = a['TTL'];
    if (t is num && t < ttl) ttl = t.toInt();
  }
  return (out, Duration(seconds: ttl.clamp(60, 3600)));
}

/// Android, Apple TV, iPhone: [storage]'s playlists' DNS for every
/// HttpClient made from now (the app at start, Android's closed-app update
/// engine).
void installPlaylistDns(StorageService storage) {
  PlaylistDns.instance
    .._installed = true
    ..attach(storage)
    ..notePlaylists(storage.getPlaylists());
  HttpOverrides.global = PlaylistDnsOverrides();
}

/// Every HttpClient made in the app goes through [PlaylistDns.connect]
/// (main.dart where [PlaylistDns.supported]): a playlist's host by its DNS,
/// the rest unchanged.
class PlaylistDnsOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.connectionFactory = (uri, proxyHost, proxyPort) =>
        PlaylistDns.instance.connect(uri, proxyHost, proxyPort, context);
    return client;
  }
}
