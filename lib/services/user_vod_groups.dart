// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../utils/title_search.dart';

/// The viewer's own Movies and TV Shows groups (owner, 2026-12-18: an AI
/// sorts the catalog into "Netflix", "Disney+"... groups). Like the own live
/// groups (`UserGroups`) a group holds titles from every playlist and belongs
/// to no playlist, but a title is *copied* in: it stays in its provider
/// category, and can sit in several own groups.
///
/// Stored per viewer under `AppConstants.keyMyVodGroups` (synced). A
/// group sorted from a 279k-film catalog holds tens of thousands of titles,
/// so ids are not kept as strings: an Xtream title's id is
/// `<playlist id>::xt_vod_<n>` (movies) or `<playlist id>::series_<n>`
/// (shows), and a group keeps each playlist's numbers sorted in an
/// [Int32List] ([VodGroup.nums]), saved as base-36 gaps ("1x,3,a"): about
/// 2.5 characters a title. Other ids (an M3U movie's) are kept whole
/// ([VodGroup.extras]).
///
/// JSON: `{"v": 1, "vod": {"g": [group, ...], "h": true | ["<playlist id>
/// NUL <category>", ...]}, "series": {...}}`; a group is `{"n": title,
/// "m": {playlist id: gaps}, "x": [ids], "o": [ids], "a": "s"|"o"|"l",
/// "k": true (made by hand, the sort only adds),
/// "s": brand}`. `h` = Hide the provider's categories ([VodGroupList
/// .hidden]); `a` / `s` = made by the streaming-service sort
/// (`StreamingSortJob`).
class UserVodGroups {
  final VodGroupList movies = VodGroupList();
  final VodGroupList shows = VodGroupList();

  /// [kind] 'vod' (Movies) or 'series' (TV Shows).
  VodGroupList of(String kind) => kind == 'series' ? shows : movies;

  /// Titles a kind's groups may hold together (a bound on what's saved and
  /// synced: about 1 MB of text).
  static const maxEntries = 400000;

  /// The id prefix after `::` of a numbered title of [kind].
  static String prefixOf(String kind) =>
      kind == 'series' ? 'series_' : 'xt_vod_';

  /// [id]'s playlist id and number when it is a numbered title of [kind]
  /// (and writes back exactly as [id]), else null.
  static (String, int)? numbered(String kind, String id) {
    final at = id.indexOf('::');
    if (at <= 0) return null;
    final prefix = prefixOf(kind);
    if (!id.startsWith(prefix, at + 2)) return null;
    final digits = id.substring(at + 2 + prefix.length);
    if (digits.isEmpty || digits.length > 10) return null;
    if (digits.length > 1 && digits.codeUnitAt(0) == 0x30) return null;
    final n = int.tryParse(digits);
    if (n == null || n < 0 || n > 0x7fffffff || '$n' != digits) return null;
    return (id.substring(0, at), n);
  }

  static String idOf(String kind, String playlistId, int n) =>
      '$playlistId::${prefixOf(kind)}$n';

  bool get isEmpty =>
      movies.groups.isEmpty &&
      shows.groups.isEmpty &&
      movies.hidden == null &&
      shows.hidden == null;

  // --- JSON -----------------------------------------------------------------

  static UserVodGroups decode(String? json) {
    final out = UserVodGroups();
    if (json == null || json.isEmpty) return out;
    try {
      final d = jsonDecode(json);
      if (d is! Map) return out;
      out.movies._load(d['vod'], 'vod');
      out.shows._load(d['series'], 'series');
    } catch (e) {
      debugPrint('UserVodGroups: unreadable saved groups ($e)');
      return UserVodGroups();
    }
    return out;
  }

  String encode() => jsonEncode({
        'v': 1,
        if (!movies.isEmpty) 'vod': movies._json(),
        if (!shows.isEmpty) 'series': shows._json(),
      });

  /// [decode] off the UI isolate once the text is big (a sorted catalog).
  static Future<UserVodGroups> decodeAsync(String? json) =>
      json != null && json.length > 40000
          ? compute(decode, json)
          : Future.value(decode(json));

  /// [encode] off the UI isolate once there are many titles.
  Future<String> encodeAsync() => movies.total + shows.total > 20000
      ? compute(_encodeOf, this)
      : Future.value(encode());

  static String _encodeOf(UserVodGroups g) => g.encode();
}

/// One kind's groups (Movies or TV Shows), in display order.
class VodGroupList {
  List<VodGroup> groups = [];

  /// Hide the provider's categories (the sort's `hide_categories`): null =
  /// shown, true = every category of the tab, else the categories named
  /// (`<playlist id>` NUL `<category>`) hidden. One value, so Show the
  /// provider's categories again brings them all back at once; the
  /// categories' own hidden state is never touched.
  Object? hidden;

  bool get isEmpty => groups.isEmpty && hidden == null;

  int get total => groups.fold(0, (n, g) => n + g.count);

  static String categoryRef(String playlistId, String category) =>
      '$playlistId\u0000$category';

  bool hidesCategory(String playlistId, String category) {
    final h = hidden;
    if (h == true) return true;
    return h is Set<String> && h.contains(categoryRef(playlistId, category));
  }

  /// [title] exactly, else the same title in other case / spacing.
  VodGroup? named(String title) {
    for (final g in groups) {
      if (g.title == title) return g;
    }
    final want = TitleSearch.fold(title);
    if (want.isEmpty) return null;
    for (final g in groups) {
      if (TitleSearch.fold(g.title) == want) return g;
    }
    return null;
  }

  /// A free title for a new group named [name]: [name], "[name] 2"...
  String freeTitle(String name) {
    final base = name.trim();
    var title = base;
    for (var n = 2; named(title) != null; n++) {
      title = '$base $n';
    }
    return title;
  }

  /// A new empty group (after the others).
  VodGroup create(String name, {String? auto, String? service}) {
    final g = VodGroup(freeTitle(name))
      ..auto = auto
      ..service = service;
    groups = [...groups, g];
    return g;
  }

  bool delete(String title) {
    final g = named(title);
    if (g == null) return false;
    groups = [...groups]..remove(g);
    return true;
  }

  /// Renamed to [to]; null when another group already has that name.
  String? rename(String from, String to) {
    final g = named(from);
    final name = to.trim();
    if (g == null || name.isEmpty) return null;
    final other = named(name);
    if (other != null && other != g) return null;
    g.title = name;
    return name;
  }

  /// Moves [title] by [delta] places (clamped); its new index, or null.
  int? move(String title, int delta) {
    final g = named(title);
    if (g == null) return null;
    final from = groups.indexOf(g);
    final to = (from + delta).clamp(0, groups.length - 1);
    groups = [...groups]
      ..removeAt(from)
      ..insert(to, g);
    return to;
  }

  /// Every group holding [id].
  List<VodGroup> holding(String kind, String id) => [
        for (final g in groups)
          if (g.contains(kind, id)) g
      ];

  void _load(Object? raw, String kind) {
    groups = [];
    hidden = null;
    if (raw is! Map) return;
    for (final g in raw['g'] as List? ?? const []) {
      if (g is! Map || g['n'] is! String) continue;
      final group = VodGroup(g['n'] as String)
        ..auto = g['a'] as String?
        ..service = g['s'] as String?
        ..handMade = g['k'] == true;
      final m = g['m'];
      if (m is Map) {
        for (final e in m.entries) {
          if (e.key is String && e.value is String) {
            final nums = _decodeGaps(e.value as String);
            if (nums.isNotEmpty) group.nums[e.key as String] = nums;
          }
        }
      }
      group.extras = [
        for (final id in g['x'] as List? ?? const [])
          if (id is String) id
      ];
      group.order = [
        for (final id in g['o'] as List? ?? const [])
          if (id is String) id
      ];
      groups.add(group);
    }
    final h = raw['h'];
    hidden = h == true
        ? true
        : h is List
            ? {
                for (final r in h)
                  if (r is String) r
              }
            : null;
    if (hidden is Set && (hidden as Set).isEmpty) hidden = null;
  }

  Map<String, Object?> _json() => {
        'g': [
          for (final g in groups)
            {
              'n': g.title,
              if (g.nums.isNotEmpty)
                'm': {
                  for (final e in g.nums.entries)
                    if (e.value.isNotEmpty) e.key: _encodeGaps(e.value)
                },
              if (g.extras.isNotEmpty) 'x': g.extras,
              if (g.order.isNotEmpty) 'o': g.order,
              if (g.auto != null) 'a': g.auto,
              if (g.service != null) 's': g.service,
              if (g.handMade) 'k': true,
            }
        ],
        if (hidden == true) 'h': true,
        if (hidden is Set<String>) 'h': (hidden as Set<String>).toList(),
      };
}

/// One own Movies / TV Shows group.
class VodGroup {
  VodGroup(this.title);

  String title;

  /// Playlist id -> the numbers of its titles in the group, ascending,
  /// each once ([UserVodGroups.numbered]).
  Map<String, Int32List> nums = {};

  /// Ids without such a number, oldest first.
  List<String> extras = [];

  /// The AI's order (`my_groups` order): these first, the rest after.
  List<String> order = [];

  /// Made by the streaming-service sort: 's' one service ([service] its
  /// brand), 'o' Other services, 'l' titles on no service. Null = made by
  /// hand or by an AI's create / add.
  String? auto;
  String? service;

  /// Made by hand (or an AI's create / add) and then filled by the sort too
  /// because it had the service's name: the sort only ever adds to it, never
  /// takes a title out or deletes it (owner, 2026-12-19: a sort emptied and
  /// removed the Netflix / Disney+... groups an AI had filled by hand).
  bool handMade = false;

  /// The AI's [order] is kept for this many titles at most.
  static const maxOrder = 2000;

  int get count => nums.values.fold(0, (n, l) => n + l.length) + extras.length;

  bool contains(String kind, String id) {
    final n = UserVodGroups.numbered(kind, id);
    if (n == null) return extras.contains(id);
    final list = nums[n.$1];
    return list != null && _find(list, n.$2) >= 0;
  }

  /// Adds [ids]; how many weren't there.
  int addAll(String kind, Iterable<String> ids) {
    final byPlaylist = <String, List<int>>{};
    var added = 0;
    for (final id in ids) {
      final n = UserVodGroups.numbered(kind, id);
      if (n == null) {
        if (!extras.contains(id)) {
          extras = [...extras, id];
          added++;
        }
      } else {
        (byPlaylist[n.$1] ??= []).add(n.$2);
      }
    }
    byPlaylist.forEach((playlistId, list) {
      final before = nums[playlistId];
      final merged = _merge(before ?? Int32List(0), list);
      added += merged.length - (before?.length ?? 0);
      nums[playlistId] = merged;
    });
    return added;
  }

  /// Takes [ids] out; how many were there.
  int removeAll(String kind, Iterable<String> ids) {
    final list = ids is List<String> ? ids : ids.toList();
    final byPlaylist = <String, List<int>>{};
    final gone = <String>{};
    for (final id in list) {
      final n = UserVodGroups.numbered(kind, id);
      if (n == null) {
        gone.add(id);
      } else {
        (byPlaylist[n.$1] ??= []).add(n.$2);
      }
    }
    var removed = 0;
    if (gone.isNotEmpty) {
      final before = extras.length;
      extras = [
        for (final id in extras)
          if (!gone.contains(id)) id
      ];
      removed += before - extras.length;
    }
    byPlaylist.forEach((playlistId, numbers) {
      final before = nums[playlistId];
      if (before == null) return;
      final left = _subtract(before, numbers);
      removed += before.length - left.length;
      if (left.isEmpty) {
        nums.remove(playlistId);
      } else {
        nums[playlistId] = left;
      }
    });
    if (removed > 0 && order.isNotEmpty) {
      final all = {...list};
      order = [
        for (final id in order)
          if (!all.contains(id)) id
      ];
    }
    return removed;
  }

  /// Every id, in the order shown: the AI's [order], then each playlist's
  /// titles newest first (a higher number is a later addition on Xtream
  /// panels), then the other ids, newest first. Lazy: a row asks for the
  /// first few dozen.
  Iterable<String> ids(String kind) sync* {
    final seen = <String>{};
    for (final id in order) {
      if (contains(kind, id) && seen.add(id)) yield id;
    }
    for (final e in nums.entries) {
      final list = e.value;
      for (var i = list.length - 1; i >= 0; i--) {
        final id = UserVodGroups.idOf(kind, e.key, list[i]);
        if (seen.isEmpty || !seen.contains(id)) yield id;
      }
    }
    for (var i = extras.length - 1; i >= 0; i--) {
      if (seen.isEmpty || !seen.contains(extras[i])) yield extras[i];
    }
  }

  /// [ids] first, in that order (titles of the group only), the rest after.
  void setOrder(String kind, List<String> ids) {
    order = [
      for (final id in ids.take(maxOrder))
        if (contains(kind, id)) id
    ];
  }

  static int _find(Int32List list, int value) {
    var lo = 0, hi = list.length - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final v = list[mid];
      if (v == value) return mid;
      if (v < value) {
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return -1;
  }

  /// [a] with [add] in, ascending, each once. The new numbers' places are
  /// found by binary search and the runs between them copied whole: a
  /// sort's flush adds a few thousand to groups of 200k on the UI isolate.
  static Int32List _merge(Int32List a, List<int> add) {
    if (add.isEmpty) return a;
    final b = List<int>.of(add)..sort();
    final fresh = <int>[];
    final at = <int>[];
    int? last;
    for (final v in b) {
      if (v == last) continue;
      last = v;
      final i = _lowerBound(a, v);
      if (i < a.length && a[i] == v) continue;
      fresh.add(v);
      at.add(i);
    }
    if (fresh.isEmpty) return a;
    final out = Int32List(a.length + fresh.length);
    var from = 0, k = 0;
    for (var j = 0; j < fresh.length; j++) {
      final i = at[j];
      if (i > from) {
        out.setRange(k, k + i - from, a, from);
        k += i - from;
        from = i;
      }
      out[k++] = fresh[j];
    }
    if (from < a.length) out.setRange(k, k + a.length - from, a, from);
    return out;
  }

  /// [a] without [remove]: only the found places are skipped, the runs
  /// between them copied whole.
  static Int32List _subtract(Int32List a, List<int> remove) {
    if (remove.isEmpty || a.isEmpty) return a;
    final gone = <int>{};
    for (final v in remove) {
      final i = _find(a, v);
      if (i >= 0) gone.add(i);
    }
    if (gone.isEmpty) return a;
    final places = gone.toList()..sort();
    final out = Int32List(a.length - places.length);
    var from = 0, k = 0;
    for (final i in places) {
      if (i > from) {
        out.setRange(k, k + i - from, a, from);
        k += i - from;
      }
      from = i + 1;
    }
    if (from < a.length) out.setRange(k, k + a.length - from, a, from);
    return out;
  }

  static int _lowerBound(Int32List list, int value) {
    var lo = 0, hi = list.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (list[mid] < value) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo;
  }
}

/// Ascending numbers as base-36 gaps: the first number, then each one's
/// distance from the one before ("1x,3,a").
String _encodeGaps(Int32List nums) {
  final out = StringBuffer();
  var last = 0;
  for (var i = 0; i < nums.length; i++) {
    if (i > 0) out.write(',');
    out.write((nums[i] - last).toRadixString(36));
    last = nums[i];
  }
  return out.toString();
}

Int32List _decodeGaps(String text) {
  final out = <int>[];
  var value = 0, gap = 0, digits = 0;
  void push() {
    if (digits == 0) return;
    value += gap;
    if (value >= 0 &&
        value <= 0x7fffffff &&
        (out.isEmpty || value > out.last)) {
      out.add(value);
    }
    gap = 0;
    digits = 0;
  }

  for (var i = 0; i < text.length; i++) {
    final c = text.codeUnitAt(i);
    if (c == 0x2c) {
      push();
      continue;
    }
    final int d;
    if (c >= 0x30 && c <= 0x39) {
      d = c - 0x30;
    } else if (c >= 0x61 && c <= 0x7a) {
      d = c - 0x61 + 10;
    } else {
      continue;
    }
    gap = gap * 36 + d;
    digits++;
  }
  push();
  return Int32List.fromList(out);
}
