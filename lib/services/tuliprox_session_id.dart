// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:math';

import 'package:flutter/foundation.dart';

/// `X-TP-Session-Id` (agreed with Tuliprox's developer uzumaki, 2026-12-16):
/// one random UUID v4 per app launch, sent with every request to a server
/// VesperTV knows is Tuliprox, so Tuliprox can tell this app's requests of
/// one run apart (its streams, catch-up, the Player API, lists, guides).
///
/// New at each start; never stored, synced, transferred or logged whole
/// (the Send log shows its first 8 characters). Never sent anywhere else:
/// another provider, logos, TMDB or free guides never see it (privacy).
///
/// A host is Tuliprox when [isTuliproxHost] says so (Tuliprox.dart: a
/// playlist whose server named its Player API path, the Settings >
/// Tuliprox server) or a reply from it carried an `X-Tuliprox-*` header
/// ([noteTuliproxReply]).
class TuliproxSession {
  TuliproxSession._();

  static const header = 'X-TP-Session-Id';

  /// This launch's id (a background isolate takes the app's: [adopt]).
  static String get id => _id;
  static String _id = _uuidV4(Random.secure());

  /// Set by Tuliprox.attach: the hosts it knows.
  static bool Function(String host) isTuliproxHost = (_) => false;

  /// Hosts whose replies carried an `X-Tuliprox-*` header this run.
  static final Set<String> _replied = {};

  /// Hosts the header went to this run (the Send log's count).
  static final Set<String> _sentTo = {};
  static bool _logged = false;

  /// The first 8 characters, for the Send log.
  static String get short => id.substring(0, 8);

  static String? _hostOf(String url) {
    final u = Uri.tryParse(url.trim());
    if (u == null ||
        !(u.isScheme('http') ||
            u.isScheme('https') ||
            u.isScheme('ws') ||
            u.isScheme('wss'))) {
      return null;
    }
    final h = u.host.toLowerCase();
    return h.isEmpty ? null : h;
  }

  /// [url] is on a server known to be Tuliprox.
  static bool isTuliprox(String url) {
    final host = _hostOf(url);
    return host != null && (_replied.contains(host) || isTuliproxHost(host));
  }

  /// A reply from [url] with these [headers]: an `X-Tuliprox-*` one marks its
  /// host as Tuliprox for the run.
  static void noteTuliproxReply(String url, Map<String, String> headers) {
    if (!headers.keys.any((k) => k.toLowerCase().startsWith('x-tuliprox-'))) {
      return;
    }
    final host = _hostOf(url);
    if (host != null) _replied.add(host);
  }

  /// `{X-TP-Session-Id: id}` for a Tuliprox [url], else empty.
  static Map<String, String> headersFor(String url) {
    if (!isTuliprox(url)) return const {};
    _noteSent(url);
    return {header: id};
  }

  /// [headers] plus the id for a Tuliprox [url]; a header of that name
  /// already there (the channel's own) wins.
  static Map<String, String> withSession(
      Map<String, String> headers, String url) {
    if (headers.keys.any((k) => k.toLowerCase() == header.toLowerCase())) {
      return headers;
    }
    if (!isTuliprox(url)) return headers;
    _noteSent(url);
    return {...headers, header: id};
  }

  static void _noteSent(String url) {
    final host = _hostOf(url);
    if (host == null || !_sentTo.add(host)) return;
    if (!_logged) {
      _logged = true;
      debugPrint('TuliproxSession: $header $short… on ${_sentTo.length} '
          'Tuliprox host(s)');
    } else {
      debugPrint('TuliproxSession: $header $short… on ${_sentTo.length} '
          'Tuliprox host(s) (one more)');
    }
  }

  /// RFC 4122 version 4, variant 1.
  static String _uuidV4(Random r) {
    final b = List<int>.generate(16, (_) => r.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    String hex(int from, int to) => [
          for (var i = from; i < to; i++) b[i].toRadixString(16).padLeft(2, '0')
        ].join();
    return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
  }

  @visibleForTesting
  static String uuidV4(Random r) => _uuidV4(r);

  /// What a background isolate needs to send the same id to the same hosts
  /// (a playlist download): the id and the Tuliprox host of [url], if any.
  static ({String id, String? host}) forIsolate(String url) =>
      (id: id, host: isTuliprox(url) ? _hostOf(url) : null);

  /// In a background isolate: the app's id and its Tuliprox host
  /// ([forIsolate]).
  static void adopt(({String id, String? host})? from) {
    if (from == null) return;
    _id = from.id;
    final host = from.host;
    if (host != null) _replied.add(host);
  }

  @visibleForTesting
  static void debugReset() {
    _replied.clear();
    _sentTo.clear();
    _logged = false;
    isTuliproxHost = (_) => false;
  }
}
