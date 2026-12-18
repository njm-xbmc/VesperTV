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

import '../services/archive_playback_preferences.dart';
import '../services/archive_playback_sources.dart';
import '../services/archive_service.dart';
import '../services/archive_stream_size.dart';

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
      try {
        final raw = jsonDecode(p.getString(_kFails) ?? '{}') as Map;
        _fails = {
          for (final e in raw.entries)
            '${e.key}': [for (final t in (e.value as List)) (t as num).toInt()]
        };
      } catch (_) {
        _fails = {};
      }
      _show = p.getBool(_kShow) ?? true;
      try {
        _rules = _parseRules(jsonDecode(p.getString(_kRules) ?? '[]'));
      } catch (_) {
        _rules = const [];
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
  /// The viewer's Media Hub playback settings (main.dart sets it), so the
  /// score follows their language, quality, HDR and preferred source.
  ArchivePlaybackPreferences Function()? prefs;

  static final _cam = RegExp(
      r'\b(cam|camrip|hdcam|telesync|hdts|telecine|hdtc|screener|dvdscr)\b');

  /// One number per stream, higher = better (B2B score, like B2B Vod in
  /// FORGE TV): the viewer's language first, then whether it fits their
  /// settings, quality, cached / debrid links, no CAM copies, a believable
  /// size, the Nuvio plugins and what this box learned about the server
  /// (failed links, too slow). Low-priority add-ons always last.
  int score(ArchiveStreamOption o, [ArchivePlaybackPreferences? p]) {
    p ??= prefs?.call();
    if (_rules.isNotEmpty) return _panelScore(o, p);
    final rank = rankOf(o);
    var s = 0;
    if (p != null) {
      s += p.languageTier(o) * 1000;
      if (!p.accepts(o)) s -= 400;
      if (p.sourceKey.isNotEmpty && o.source.key == p.sourceKey) s += 60;
    }
    final h = ArchivePlaybackPreferences.height(o);
    s += h >= 2160
        ? 40
        : h >= 1080
            ? 30
            : h >= 720
                ? 15
                : h > 0
                    ? 5
                    : 10;
    final label =
        '${o.stream.name ?? ''} ${o.stream.title ?? ''} ${o.stream.fileName ?? ''}'
            .toLowerCase();
    if (_cam.hasMatch(label)) s -= 300;
    final uncached = label.contains('download') || label.contains('\u23F3');
    final cached = !uncached &&
        (label.contains('\u26A1') ||
            label.contains('+]') ||
            label.contains('cached') ||
            label.contains('instant'));
    if (cached) s += 20;
    if (uncached) s -= 150;
    final bytes = archiveStreamBytes(o);
    if (bytes > 0) {
      if (h >= 2160 && bytes < 2000 * 1000 * 1000) s -= 20;
      if (h >= 1080 && bytes < 400 * 1000 * 1000) s -= 20;
    }
    if (ArchiveService.isNuvioSource(o.source)) s += 8;
    final host = hostOf(o.stream.url);
    final fails = recentFails(host);
    s -= 40 * (fails > 3 ? 3 : fails);
    if (rank == 1) s -= 200;
    if (rank == 2) s -= 100000;
    return s;
  }

  // ---- the panel's points list (VESPER TV app page > Stream scoring) ----

  static const _kRules = 'b2b_score_rules';
  List<_Rule> _rules = const [];
  static const _kShow = 'b2b_score_show';
  bool _show = true;

  /// Show each stream's points in the source list (panel: Stream scoring >
  /// Show the points in the app), only with the panel's list.
  bool get showPoints => _show && _rules.isNotEmpty;

  /// "+35 pts", "-20 pts", or "Low priority".
  String pointsLabel(ArchiveStreamOption o) {
    if (rankOf(o) == 2) return 'Low priority';
    final n = score(o);
    return '${n > 0 ? '+' : ''}$n pts';
  }

  Future<void> setShowPoints(bool show) async {
    await load();
    _show = show;
    await _prefs?.setBool(_kShow, show);
  }

  /// The panel's rules ([{name, match: [words], points}]); empty = the
  /// app's own scoring.
  Future<void> setRules(Object? list) async {
    await load();
    final rules = _parseRules(list);
    _rules = rules;
    await _prefs?.setString(_kRules, jsonEncode(list is List ? list : const []));
    debugPrint('SourcePriority: ${rules.length} scoring rule(s) from the panel');
  }

  static List<_Rule> _parseRules(Object? list) {
    if (list is! List) return const [];
    final out = <_Rule>[];
    for (final r in list.whereType<Map>()) {
      final words = [
        for (final w in (r['match'] is List ? r['match'] as List : const []))
          if ('$w'.trim().isNotEmpty) '$w'.trim().toLowerCase()
      ];
      if (words.isEmpty) continue;
      out.add(_Rule('${r['name'] ?? ''}', [for (final w in words) _Word(w)],
          (r['points'] as num?)?.toInt() ?? 0));
    }
    return out;
  }

  int _panelScore(ArchiveStreamOption o, ArchivePlaybackPreferences? p) {
    final text = [
      o.stream.name ?? '',
      o.stream.title ?? '',
      o.stream.fileName ?? '',
      ...archiveStreamFormats(o),
    ].join(' ').toLowerCase();
    var s = 0;
    for (final r in _rules) {
      if (r.words.any((w) => w.foundIn(text))) s += r.points;
    }
    if (p != null) {
      // The viewer's own choices on the box still win.
      if (p.language.isNotEmpty) s += p.languageTier(o) * 1000;
      if (!p.accepts(o)) s -= 400;
      if (p.sourceKey.isNotEmpty && o.source.key == p.sourceKey) s += 60;
    }
    final fails = recentFails(hostOf(o.stream.url));
    s -= 40 * (fails > 3 ? 3 : fails);
    final rank = rankOf(o);
    if (rank == 1) s -= 200;
    if (rank == 2) s -= 100000;
    return s;
  }

  /// [options] best first by [score]; ties keep their order.
  List<ArchiveStreamOption> order(List<ArchiveStreamOption> options) {
    if (options.length < 2) return options;
    final p = prefs?.call();
    final scores = [for (final o in options) score(o, p)];
    final idx = List.generate(options.length, (i) => i)
      ..sort((a, b) {
        final c = scores[b].compareTo(scores[a]);
        return c != 0 ? c : a.compareTo(b);
      });
    return [for (final i in idx) options[i]];
  }

  // ---- links that failed to open, per server (14 days) ----

  static const _kFails = 'b2b_host_fails';
  Map<String, List<int>> _fails = {};

  int recentFails(String host) {
    if (host.isEmpty) return 0;
    final cutoff =
        DateTime.now().millisecondsSinceEpoch - keepDays * 86400000;
    return (_fails[host] ?? const <int>[]).where((t) => t >= cutoff).length;
  }

  /// A link of [url]'s server didn't open (or was a dead / tiny file).
  void failed(String url) {
    final host = hostOf(url);
    if (host.isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final cutoff = now - keepDays * 86400000;
    final list = [
      ...(_fails[host] ?? const <int>[]).where((t) => t >= cutoff),
      now
    ];
    _fails[host] = list.length > 5 ? list.sublist(list.length - 5) : list;
    _fails.removeWhere((h, l) => l.every((t) => t < cutoff));
    _prefs?.setString(_kFails, jsonEncode(_fails));
    debugPrint('SourcePriority: a link of $host failed '
        '(${recentFails(host)} in $keepDays days)');
  }

  /// A link of [host] played: one failure is forgiven.
  void _worked(String host) {
    final list = _fails[host];
    if (list == null || list.isEmpty) return;
    list.removeAt(0);
    if (list.isEmpty) _fails.remove(host);
    _prefs?.setString(_kFails, jsonEncode(_fails));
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
    _worked(host);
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

class _Rule {
  const _Rule(this.name, this.words, this.points);
  final String name;
  final List<_Word> words;
  final int points;
}

/// A rule's word: a whole word for letters and numbers ("eng" doesn't count
/// in "length"), anywhere for the rest (⚡, 🇬🇧, rd+).
class _Word {
  _Word(this.word)
      : _re = RegExp(r'^[a-z0-9.]+$').hasMatch(word)
            ? RegExp('(?<![a-z0-9])${RegExp.escape(word)}(?![a-z0-9])')
            : null;
  final String word;
  final RegExp? _re;
  bool foundIn(String text) => _re?.hasMatch(text) ?? text.contains(word);
}

