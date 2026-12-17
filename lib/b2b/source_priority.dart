// B2B VESPER TV: which Media Hub sources go to the bottom of the list.
//
// Two reasons, both kept on this device:
// - the panel marked the add-on "Low priority" (Stremio add-ons page);
// - this box measured the source's server sending slower than the film
//   needs, on at least 2 of its last plays (learned, forgotten after 14
//   days so a server that got faster comes back up).
// Sources at the bottom are listed after everything else and one-press play
// only picks one when nothing else was found.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/archive_service.dart';

class SourcePriority {
  SourcePriority._();
  static final instance = SourcePriority._();

  static const _kLow = 'b2b_low_addons';
  static const _kSpeeds = 'b2b_host_speeds';

  /// A play counts as slow when the download came in under this share of
  /// what the file needs.
  static const slowRatio = 0.9;
  static const keepDays = 14;

  SharedPreferences? _prefs;
  Set<String> _low = {};

  /// host -> [[when ms, download / file], ...], newest last, at most 5.
  Map<String, List<List<num>>> _speeds = {};
  bool _loading = false;

  Future<void> load() async {
    if (_prefs != null || _loading) return;
    _loading = true;
    try {
      final p = await SharedPreferences.getInstance();
      _low = (p.getStringList(_kLow) ?? const []).toSet();
      try {
        final raw = jsonDecode(p.getString(_kSpeeds) ?? '{}') as Map;
        _speeds = {
          for (final e in raw.entries)
            '${e.key}': [
              for (final s in (e.value as List))
                if (s is List && s.length == 2) [s[0] as num, s[1] as num]
            ]
        };
      } catch (_) {
        _speeds = {};
      }
      _prefs = p;
    } finally {
      _loading = false;
    }
  }

  /// The panel's low-priority add-ons (their manifest addresses).
  Future<void> setLowAddons(Iterable<String> manifestUrls) async {
    await load();
    _low = manifestUrls.toSet();
    await _prefs?.setStringList(_kLow, _low.toList());
  }

  static String hostOf(String url) {
    try {
      return Uri.parse(url).host.toLowerCase();
    } catch (_) {
      return '';
    }
  }

  /// 2 = a low-priority add-on, 1 = a server this box found too slow,
  /// 0 = normal.
  int rankOf(ArchiveStreamOption o) {
    if (_prefs == null) {
      unawaited(load());
      return 0;
    }
    if (_low.contains(o.source.manifestUrl)) return 2;
    // B2B Vod when the panel asks the add-ons itself: it marks the streams
    // of a low-priority add-on.
    if ((o.stream.bingeGroup ?? '').startsWith('b2b-low-')) return 2;
    return isSlow(hostOf(o.stream.url)) ? 1 : 0;
  }

  /// [options] with the low and slow ones moved to the end, order otherwise
  /// kept.
  /// The panel's Nuvio plugins come first among the normal ones (owner,
  /// 2026-12-17), then the add-ons in their order.
  List<ArchiveStreamOption> order(List<ArchiveStreamOption> options) {
    if (options.length < 2) return options;
    final ranks = [for (final o in options) rankOf(o)];
    final nuvio = [
      for (final o in options) ArchiveService.isNuvioSource(o.source) ? 0 : 1
    ];
    final idx = List.generate(options.length, (i) => i)
      ..sort((a, b) {
        final r = ranks[a].compareTo(ranks[b]);
        if (r != 0) return r;
        final n = nuvio[a].compareTo(nuvio[b]);
        return n != 0 ? n : a.compareTo(b);
      });
    return [for (final i in idx) options[i]];
  }

  bool isSlow(String host) {
    if (host.isEmpty) return false;
    final list = _fresh(host);
    if (list.length < 2) return false;
    final last = list.length > 3 ? list.sublist(list.length - 3) : list;
    return last.where((s) => s[1] < slowRatio).length >= 2;
  }

  List<List<num>> _fresh(String host) {
    final cutoff =
        DateTime.now().millisecondsSinceEpoch - keepDays * 86400000;
    return [
      for (final s in _speeds[host] ?? const <List<num>>[])
        if (s[0] >= cutoff) s
    ];
  }

  // ---- learning, from the movie stats (VodStallLog, every 5 s) ----

  String? _pendingHost;
  int _pendingAt = 0;
  int? _player;
  String? _host;
  bool _recorded = false;
  int? _lastMs, _lastBytes;
  double _loadMs = 0, _loadBits = 0, _seenMs = 0;

  /// A Media Hub source is about to play: the next new player is its.
  void willPlay(String url) {
    final host = hostOf(url);
    if (host.isEmpty || host == 'localhost' || host.startsWith('127.')) {
      _pendingHost = null;
      return;
    }
    _pendingHost = host;
    _pendingAt = DateTime.now().millisecondsSinceEpoch;
  }

  /// One getStats sample of the playing movie / episode.
  void sample(int player, Map<Object?, Object?> m,
      {required Duration duration, required bool playing}) {
    if (player != _player) {
      _player = player;
      final fresh = _pendingHost != null &&
          DateTime.now().millisecondsSinceEpoch - _pendingAt < 90000;
      _host = fresh ? _pendingHost : null;
      _pendingHost = null;
      _recorded = false;
      _lastMs = _lastBytes = null;
      _loadMs = _loadBits = _seenMs = 0;
    }
    final host = _host;
    if (host == null || _recorded) return;
    final now = (m['nowMs'] as num?)?.toInt();
    final bytes = (m['bytes'] as num?)?.toInt();
    final size = (m['fileSizeBytes'] as num?)?.toInt() ?? 0;
    if (now == null || bytes == null) return;
    final prevMs = _lastMs, prevBytes = _lastBytes;
    _lastMs = now;
    _lastBytes = bytes;
    if (prevMs == null || prevBytes == null || now <= prevMs) return;
    final dt = (now - prevMs).toDouble();
    if (dt > 15000 || bytes < prevBytes) return; // a gap or a new counter
    _seenMs += dt;
    // Only while the player is fetching: a full buffer resting says nothing.
    if (m['loading'] != false) {
      _loadMs += dt;
      _loadBits += (bytes - prevBytes) * 8;
    }
    if (size <= 0 || duration < const Duration(minutes: 5)) return;
    if (_seenMs < 45000) return;
    final needBps = size * 8 * 1000 / duration.inMilliseconds;
    final double ratio;
    if (_loadMs < _seenMs * 0.3) {
      ratio = 2; // it filled the buffer and rested: fast enough
    } else {
      ratio = (_loadBits * 1000 / _loadMs) / needBps;
    }
    _recorded = true;
    _record(host, ratio);
    debugPrint('SourcePriority: $host sent ${ratio.toStringAsFixed(2)}x what '
        'the file needs${isSlow(host) ? ' (now listed last)' : ''}');
  }

  void _record(String host, double ratio) {
    final list = _fresh(host)
      ..add([DateTime.now().millisecondsSinceEpoch, double.parse(ratio.toStringAsFixed(2))]);
    _speeds[host] = list.length > 5 ? list.sublist(list.length - 5) : list;
    // Hosts not seen for keepDays are dropped.
    _speeds.removeWhere((h, l) => _fresh(h).isEmpty);
    _prefs?.setString(_kSpeeds, jsonEncode(_speeds));
  }
}
