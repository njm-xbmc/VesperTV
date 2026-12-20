// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/foundation.dart';

import '../models/channel.dart';
import '../models/playlist_profile.dart';
import '../models/stream_drm.dart';
import 'tuliprox_session_id.dart';

/// The apps a playlist can say it is (Settings > Playlist Manager > a
/// playlist > User agent). Some providers only play, or only play without
/// ads, in apps they know (Discord suggestion "Custom useragent support",
/// MattTheTekie, 2026-12-07). The strings are what those apps send today;
/// sources in dev-notes/features.md ("Playlist User agent"). A preset's
/// string can move to a newer version in a later build: the playlist keeps
/// the preset's name, not its string.
enum UserAgentPreset {
  /// TiviMate 5.3.3 (2026-06), its own format `TiviMate/<version> (Android
  /// <version>)`: whatmyuseragent.com captures, Dispatcharr's preset.
  tivimate('TiviMate', 'TiviMate/5.3.3 (Android 12)'),

  /// What IPTV Smarters Pro's player sends for streams (a Tuliprox server
  /// log, euzu/tuliprox#17). Forums also quote `IPTVSmartersPro`: Custom.
  smarters('IPTV Smarters Pro', 'IPTVSmartersPlayer'),

  /// libVLC's default (`src/libvlc.c`), VLC 3.0.24 (2026-09).
  vlc('VLC', 'VLC/3.0.24 LibVLC/3.0.24'),

  /// Kodi 21.2 Omega on a Fire TV Cube, a real capture
  /// (`CSysInfo::GetUserAgent` format).
  kodi('Kodi',
      'Kodi/21.2 (Linux; Android 9.0; AFTGAZL Build/PS7714.5503N) Android TV/9.0.0 Sys_CPU/armv8l App_Bitness/32 Version/21.2-(21.2.0)-Git:20250115-d1a1d48c3c');

  const UserAgentPreset(this.label, this.agent);

  /// The app's name in the menu (a product name: never translated).
  final String label;

  /// What it sends.
  final String agent;
}

/// A playlist's User-Agent ([PlaylistProfile.userAgentPreset]) for
/// everything that talks to its provider: the M3U download, Xtream's
/// player_api.php, the provider's own guide, and every stream of the
/// playlist (Android's player, mpv, AetherEngine, recordings, downloads,
/// MX Player). Order: a channel's own User-Agent from the M3U
/// (`#EXTVLCOPT:http-user-agent`, `#EXTHTTP`) > the playlist's > the app's
/// default (Android's player: `PlayerUserAgent`; mpv:
/// `kDesktopStreamUserAgent`; lists and guides: Dart's own).
///
/// The playlists are noted from storage ([notePlaylists], called by
/// `StorageService.getPlaylists` / `setPlaylists`), so every isolate that
/// reads them knows them; a background download isolate gets its string
/// passed in instead.
class PlaylistUserAgent {
  PlaylistUserAgent._();
  static final instance = PlaylistUserAgent._();

  /// [PlaylistProfile.userAgentPreset] for typed text.
  static const custom = 'custom';

  static const header = 'User-Agent';

  /// The longest typed agent kept.
  static const maxLength = 300;

  /// What [preset] (+ [customText] for [custom]) sends; null = the app's
  /// default (none chosen, an empty custom text, or a preset name this
  /// build doesn't know).
  static String? agentFor(String? preset, String? customText) {
    if (preset == null) return null;
    if (preset == custom) return clean(customText);
    return UserAgentPreset.values.asNameMap()[preset]?.agent;
  }

  /// [playlist]'s User-Agent, or null for the app's default.
  static String? of(PlaylistProfile playlist) =>
      agentFor(playlist.userAgentPreset, playlist.userAgentCustom);

  /// Typed text as a header value: one line, no control characters, at most
  /// [maxLength]; null when nothing is left.
  static String? clean(String? text) {
    if (text == null) return null;
    final line = text.replaceAll(RegExp(r'[\x00-\x1F\x7F]+'), ' ').trim();
    if (line.isEmpty) return null;
    return line.length > maxLength ? line.substring(0, maxLength).trim() : line;
  }

  /// The User-Agent [headers] name (any case), or null.
  static String? agentIn(Map<String, String> headers) {
    for (final e in headers.entries) {
      if (e.key.toLowerCase() == 'user-agent') return e.value;
    }
    return null;
  }

  /// [headers] with `User-Agent: [agent]` when they name none: a channel's
  /// own wins.
  static Map<String, String> withAgent(
      Map<String, String> headers, String? agent) {
    if (agent == null || agent.isEmpty || agentIn(headers) != null) {
      return headers;
    }
    return {...headers, header: agent};
  }

  /// [channel]'s own User-Agent alone (`{'User-Agent': …}`), else empty: what
  /// a recording or a catch-up of it keeps from its M3U entry.
  static Map<String, String> ownAgentHeaders(Channel channel) {
    final own = agentIn(channel.httpHeaders);
    return own == null || own.isEmpty ? const {} : {header: own};
  }

  /// Playlist id -> its choice (only playlists with one).
  final Map<String, ({String name, String choice, String agent})> _byPlaylist =
      {};

  /// Server host -> the User-Agent of the first playlist with a choice on
  /// it (its Xtream servers, its M3U link): the provider's own guide.
  final Map<String, String> _byHost = {};

  /// The app's playlists as saved (every read and write of the list).
  void notePlaylists(Iterable<PlaylistProfile> playlists) {
    _byPlaylist.clear();
    _byHost.clear();
    for (final p in playlists) {
      final agent = of(p);
      if (agent == null) continue;
      _byPlaylist[p.id] = (
        name: p.name,
        choice: p.userAgentPreset == custom
            ? custom
            : UserAgentPreset.values.asNameMap()[p.userAgentPreset]?.label ??
                custom,
        agent: agent,
      );
      for (final link in [p.m3uUrl, ...p.serverCandidates]) {
        final host = _hostOf(link);
        if (host != null) _byHost.putIfAbsent(host, () => agent);
      }
    }
  }

  static String? _hostOf(String? link) {
    if (link == null || link.trim().isEmpty) return null;
    final trimmed = link.trim();
    final uri =
        Uri.tryParse(trimmed.contains('://') ? trimmed : 'http://$trimmed');
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      return null;
    }
    final host = uri.host.toLowerCase();
    return host.isEmpty ? null : host;
  }

  /// [playlistId]'s User-Agent, or null (none chosen, not a playlist).
  String? forPlaylist(String playlistId) => _byPlaylist[playlistId]?.agent;

  /// `{'User-Agent': …}` for [playlistId]'s requests, else empty.
  Map<String, String> headersFor(String playlistId) {
    final agent = forPlaylist(playlistId);
    return agent == null ? const {} : {header: agent};
  }

  /// The User-Agent of the playlist whose server [url] is on (a provider's
  /// own guide: Xtream's xmltv.php, an M3U's url-tvg there), or null.
  /// Guides on other hosts (free guides, EPG sites) keep the default.
  String? forUrl(String url) {
    final host = _hostOf(url);
    return host == null ? null : _byHost[host];
  }

  /// [channel]'s stream headers: its own, plus its playlist's User-Agent
  /// when it names none. Never the playlist's declared format
  /// ([StreamDrm.formatKey]: mpv, AetherEngine, the open check, the DNS
  /// relay, probes and the speed test send these to the provider); the
  /// Android player gets it back through `PlaylistDns.streamHeaders`.
  Map<String, String> channelHeaders(Channel channel) =>
      StreamDrm.withoutFormat(channelHeadersWithFormat(channel));

  /// [channelHeaders] with the declared format kept: for a copy of a
  /// channel (another playlist's copy, a Connection check copy) that the
  /// Android player opens next.
  Map<String, String> channelHeadersWithFormat(Channel channel) =>
      // Tuliprox's own servers only: this launch's X-TP-Session-Id
      // (TuliproxSession); the channel's own headers win.
      TuliproxSession.withSession(
          withAgent(channel.httpHeaders, forPlaylist(channel.playlistId)),
          channel.url);

  /// Send log: one line per playlist with a User-Agent of its own.
  List<String> describe() => [
        for (final p in _byPlaylist.values)
          'User agent: "${p.name}" = ${p.choice} · ${p.agent}',
      ];

  @visibleForTesting
  void debugReset() {
    _byPlaylist.clear();
    _byHost.clear();
  }
}
