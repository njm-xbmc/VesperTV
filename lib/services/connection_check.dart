// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../l10n/l10n.dart';
import '../models/channel.dart';
import 'playlist_user_agent.dart';
import '../widgets/top_notice_overlay.dart';

/// One provider account behind a playlist: two playlists with the same
/// server and user name share it (and its connections).
class ConnectionAccount {
  const ConnectionAccount({
    required this.key,
    required this.name,
    this.max,
    this.unlimited = false,
    this.status,
  });

  /// `host|user` for Xtream; `playlist:<id>` for anything else.
  final String key;

  /// The playlist's name (notice, Send log).
  final String name;

  /// The account's `max_connections` as last reported (null = unknown).
  final int? max;

  /// The account reported "0" = no limit.
  final bool unlimited;

  /// Asks the provider how many of its connections are in use right now
  /// (`user_info.active_cons` / `max_connections`); null = no Xtream login.
  final Future<({int? max, int? active})> Function()? status;

  /// Whether this account can be asked at all.
  bool get limited => status != null && !unlimited && (max ?? 0) > 0;
}

/// What an account said, and how many of its streams were this device's
/// at that moment (so the others' count stays right while this device
/// changes channels within [ConnectionCheck.cacheFor]).
class _Seen {
  _Seen(this.active, this.max, this.mine, this.at);
  final int active;
  final int? max;
  final int mine;
  final DateTime at;
}

/// Connection check (Settings > Playback > Live TV, off by default).
/// Critical (#suggestions "Track connections", 2026-12-02): when a
/// provider account is already using all its connections (another TV in
/// the house, Multiview), play the same channel from another playlist
/// instead. Many providers don't refuse the new stream: they cut the
/// oldest one, so only asking before opening protects the other viewer
/// (a refusal was already covered by "Switch to another copy").
///
/// Owner, on speed: "I don't want to slow 90% of the users experience for
/// one request." Off = [pick] returns at once, nothing is asked or looked
/// up. On, it only asks when the account has a known limit AND another
/// account has a copy of the channel; the answer is kept [cacheFor]; a
/// provider slower than [timeout] = the channel opens as usual.
class ConnectionCheck {
  ConnectionCheck._();
  static final instance = ConnectionCheck._();

  /// Settings > Playback > Live TV > Connection check.
  bool Function() enabled = () => false;

  /// The account behind a playlist id; null = not a playlist (Media Hub,
  /// a recording).
  ConnectionAccount? Function(String playlistId) accountOf = (_) => null;

  /// The other copies of a live channel, best first (the playlists'
  /// copies: `PlaylistManager.failoverCandidatesFor`).
  List<Channel> Function(Channel channel) copiesOf = (_) => const [];

  /// Streams this device plays now, by playlist id (main player, mini
  /// player, Multiview screens: `RecordingService` / desktop players).
  Map<String, int> Function() myStreams = () => const {};

  /// A server in the middle that counts its own connections (Tuliprox,
  /// Dispatcharr): its numbers aren't the provider's, so it's never asked.
  bool Function(Channel channel) serverInMiddle = (_) => false;

  Duration timeout = const Duration(milliseconds: 800);
  static const cacheFor = Duration(seconds: 15);

  @visibleForTesting
  DateTime Function() now = DateTime.now;

  final Map<String, _Seen> _seen = {};

  /// [inUse] questions on their way, per account: every badge of one account
  /// (Multiview's picker lists dozens of its channels) shares one request.
  final Map<String, Future<({int active, int? max})?>> _asking = {};

  @visibleForTesting
  void reset() {
    _seen.clear();
    _asking.clear();
  }

  /// The channel to open instead of [channel] because its account is
  /// full, or null = open [channel] as usual. [replacingPlaylist]: the
  /// playlist of the stream this open replaces on the same player (its
  /// connection is about to be free).
  Future<Channel?> pick(Channel channel, {String? replacingPlaylist}) async {
    if (!enabled()) return null;
    if (!channel.isLive || channel.transientPlayback || channel.url.isEmpty) {
      return null;
    }
    final account = accountOf(channel.playlistId);
    if (account == null || !account.limited || serverInMiddle(channel)) {
      return null;
    }
    final copies = [
      for (final c in copiesOf(channel))
        if (accountOf(c.playlistId)?.key != account.key) c
    ];
    if (copies.isEmpty) return null;
    final watch = Stopwatch()..start();
    final room = await _room(account, replacingPlaylist);
    if (room == null) {
      debugPrint('ConnectionCheck: ${account.name} didn\'t answer in '
          '${watch.elapsedMilliseconds} ms: "${channel.name}" opens as usual');
      return null;
    }
    if (room.free > 0) {
      debugPrint('ConnectionCheck: ${account.name} ${room.text}: room for '
          '"${channel.name}" (${watch.elapsedMilliseconds} ms)');
      return null;
    }
    // Full: the first copy on an account with room; else the first copy
    // on an account that can't say (M3U, a server in the middle).
    Channel? unknown;
    String? unknownName;
    for (final copy in copies) {
      final other = accountOf(copy.playlistId);
      if (other == null) continue;
      if (!other.limited || serverInMiddle(copy)) {
        if (other.unlimited && !serverInMiddle(copy)) {
          return _use(channel, copy, account, other.name, room, watch);
        }
        unknown ??= copy;
        unknownName ??= other.name;
        continue;
      }
      final otherRoom = await _room(other, replacingPlaylist);
      if (otherRoom != null && otherRoom.free > 0) {
        return _use(channel, copy, account, other.name, room, watch);
      }
    }
    if (unknown != null) {
      return _use(channel, unknown, account, unknownName!, room, watch);
    }
    debugPrint('ConnectionCheck: ${account.name} ${room.text} and no other '
        'playlist has room for "${channel.name}": opens as usual');
    return null;
  }

  Channel _use(Channel channel, Channel copy, ConnectionAccount full,
      String otherName, _Room room, Stopwatch watch) {
    debugPrint('ConnectionCheck: ${full.name} ${room.text}: "${channel.name}" '
        'plays from $otherName (${copy.name}, ${watch.elapsedMilliseconds} '
        'ms)');
    TopNotice.show(
        tr('{full} is full ({active} of {max} in use): playing from {other}', {
      'full': full.name,
      'active': room.active,
      'max': room.max,
      'other': otherName,
    }));
    // The copy's own playlist's User-Agent goes with its link.
    return channel.copyWith(
        url: copy.url,
        httpHeaders:
            PlaylistUserAgent.instance.channelHeadersWithFormat(copy));
  }

  /// This device's streams on [account] now.
  int _mine(ConnectionAccount account) {
    var n = 0;
    for (final e in myStreams().entries) {
      if (accountOf(e.key)?.key == account.key) n += e.value;
    }
    return n;
  }

  /// How many more streams [account] takes now, from its last answer (kept
  /// [cacheFor]) or a new one; null = no answer within [timeout].
  Future<_Room?> _room(ConnectionAccount account, String? replacing) async {
    final mine = _mine(account);
    var seen = _seen[account.key];
    if (seen == null || now().difference(seen.at) > cacheFor) {
      final ask = account.status;
      if (ask == null) return null;
      try {
        final s = await ask().timeout(timeout);
        final active = s.active;
        if (active == null) return null;
        seen = _Seen(active, s.max, mine, now());
        _seen[account.key] = seen;
        _logAnswer(account, seen);
      } catch (_) {
        return null;
      }
    }
    final max = (seen.max ?? account.max) ?? 0;
    if (seen.max == 0) {
      return _Room(free: 1 << 20, active: seen.active, max: 0);
    }
    // The others' streams stay what they were at the answer; this
    // device's own count is today's, less the stream this open replaces.
    final others = (seen.active - seen.mine).clamp(0, 1 << 20);
    final leaving =
        replacing != null && accountOf(replacing)?.key == account.key ? 1 : 0;
    final usedHere = (mine - leaving).clamp(0, 1 << 20);
    return _Room(
        free: max - others - usedHere, active: others + usedHere, max: max);
  }

  /// For Playlist Manager: how many of [playlistId]'s connections are in
  /// use right now (asks the provider, [cacheFor] like [pick]); null = not
  /// an Xtream account or no answer. The others' streams are the provider's
  /// last answer, this device's own are counted now ([_counted]).
  Future<({int active, int? max})?> inUse(String playlistId,
      {Duration timeout = const Duration(seconds: 4)}) async {
    final account = accountOf(playlistId);
    final ask = account?.status;
    if (account == null || ask == null) return null;
    final seen = _seen[account.key];
    if (seen != null && now().difference(seen.at) <= cacheFor) {
      return _counted(account, seen);
    }
    final key = account.key;
    final asking = _asking[key];
    if (asking != null) return asking;
    Future<({int active, int? max})?> run() async {
      try {
        final s = await ask().timeout(timeout);
        final active = s.active;
        if (active == null) return null;
        final seen = _Seen(active, s.max, _mine(account), now());
        _seen[key] = seen;
        _logAnswer(account, seen);
        return _counted(account, seen);
      } catch (_) {
        return null;
      }
    }

    final future = run();
    _asking[key] = future;
    try {
      return await future;
    } finally {
      if (identical(_asking[key], future)) _asking.remove(key);
    }
  }

  /// [seen] with this device's streams as they are now: a stream it closed
  /// since that answer no longer counts, one it opened does. Leaving
  /// Multiview showed "3/3" in the guide's Playlists menu for the 15 s the
  /// answer is kept, with only the preview playing (owner, Apple TV 1144,
  /// 2026-12-03).
  ({int active, int? max}) _counted(ConnectionAccount account, _Seen seen) {
    final others = (seen.active - seen.mine).clamp(0, 1 << 20);
    return (active: others + _mine(account), max: seen.max ?? account.max);
  }

  /// Send log: what the provider said and how many of those streams were
  /// this device's (a provider still counting streams this device closed
  /// shows here as more in use than this device + the others).
  void _logAnswer(ConnectionAccount account, _Seen seen) {
    final max = seen.max ?? account.max;
    debugPrint('ConnectionCheck: ${account.name} answered ${seen.active} of '
        '${max == null || max == 0 ? 'no limit' : max} in use (this device: '
        '${seen.mine}: ${_mineText()})');
  }

  /// This device's streams by playlist, for the log ("Blcktv x2").
  String _mineText() {
    final m = myStreams();
    if (m.isEmpty) return 'none';
    return [
      for (final e in m.entries)
        '${accountOf(e.key)?.name ?? e.key} x${e.value}',
    ].join(', ');
  }
}

class _Room {
  const _Room({required this.free, required this.active, required this.max});
  final int free;
  final int active;
  final int max;

  String get text => '$active of $max in use';
}
