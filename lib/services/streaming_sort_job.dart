// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;

import '../l10n/l10n.dart';
import 'catalog_database.dart' show CatalogBrief;
import 'playlist_manager.dart';
import 'storage_service.dart';
import 'user_vod_groups.dart';
import 'watch_providers.dart';

/// One category of a sort's scope.
typedef SortCategory = ({String playlistId, String category});

/// What an AI asked to sort (`my_groups` sort_by_service).
class SortRequest {
  const SortRequest({
    required this.kind,
    required this.categories,
    required this.whole,
    this.services,
    this.minTitles = 10,
    bool? leftovers,
    this.hideCategories = false,
    this.includeFree = false,
    required this.country,
  }) : leftovers = leftovers ?? services == null;

  /// 'vod' (Movies) or 'series' (TV Shows).
  final String kind;
  final List<SortCategory> categories;

  /// [categories] is the whole tab (Hide the provider's categories then
  /// hides every category of it).
  final bool whole;

  /// Service name -> group name; null = every subscription service found.
  final Map<String, String>? services;

  /// With every service: one with fewer titles goes into Other services.
  final int minTitles;

  /// Titles on no service (or without a TMDB id) into "Not on a streaming
  /// service".
  final bool leftovers;
  final bool hideCategories;

  /// Free and with-ads services count too.
  final bool includeFree;
  final String country;
}

/// [StreamingSortJob.plan]'s answer before anything starts.
class SortPlan {
  SortPlan(this.request,
      {required this.total,
      required this.withTmdb,
      required this.lookups,
      required this.exact});
  final SortRequest request;
  final int total;
  final int withTmdb;

  /// TMDB lookups still needed (titles answered in the last 30 days come
  /// from the cache at once); [exact] false = guessed from a sample.
  final int lookups;
  final bool exact;

  Duration get estimate => StreamingSortJob.estimateFor(lookups, total);
}

/// The TV home's pill: where the sort is (null = none runs).
class SortJobProgress {
  const SortJobProgress(this.done, this.total, {this.paused = false});
  final int done;
  final int total;
  final bool paused;
}

/// The streaming-service sort (owner, 2026-12-18: "clean up the vod and
/// series list into known services"). An AI starts it (`my_groups`
/// sort_by_service, after the viewer agreed to the estimate) and watches it
/// (job_status); the app does the work, a few hours for a 279k-film
/// catalog: each title's TMDB watch providers ([WatchProviders], cached 30
/// days) put it into the own group of every subscription service it is on
/// ([StreamingBrands.brand]), or "Not on a streaming service". Its groups'
/// titles are saved every [flushEvery] (one save, never one per title),
/// with where it is ([AppConstants.keySortJob], device-only), so it
/// carries on after a restart; titles done then come from the cache.
///
/// One at a time per device, only while VesperTV is on screen. Pages of
/// [pageSize] titles from the catalog database, a yield after each: nothing
/// heavy per frame.
class StreamingSortJob {
  StreamingSortJob({
    required this.playlist,
    required this.storage,
    required this.providers,
    DateTime Function()? now,
    Future<void> Function(Duration)? sleep,
    this.flushEvery = const Duration(seconds: 60),
    this.pageSize = 200,
  })  : _now = now ?? DateTime.now,
        _sleep = sleep ?? ((d) => Future<void>.delayed(d));

  /// The app's (main.dart).
  static StreamingSortJob? instance;

  /// The TV home's pill listens to this alone.
  static final ValueNotifier<SortJobProgress?> progress = ValueNotifier(null);

  final PlaylistManager playlist;
  final StorageService storage;
  final WatchProviders providers;
  final DateTime Function() _now;
  final Future<void> Function(Duration) _sleep;
  final Duration flushEvery;
  final int pageSize;

  /// TMDB allows about 40 requests a second (the estimate's speed).
  static const lookupsPerSecond = 40;

  Map<String, Object?>? _state;
  Future<void>? _loop;
  bool _stop = false;
  bool _hidden = false;
  Completer<void>? _shown;
  String? _waiting;
  AppLifecycleListener? _lifecycle;
  int _sessionDone = 0;
  final Stopwatch _sessionTime = Stopwatch();
  DateTime _lastProgress = DateTime.fromMillisecondsSinceEpoch(0);

  /// "about 12 min" / "about 3 h" for [lookups] TMDB lookups over [total]
  /// titles (the catalog's pages too).
  static Duration estimateFor(int lookups, int total) => Duration(
      milliseconds: (lookups * 1000 / lookupsPerSecond + total * 0.5).round());

  static String describe(Duration d) {
    final minutes = (d.inSeconds / 60).ceil();
    if (minutes < 90) return 'about ${minutes < 1 ? 1 : minutes} min';
    final hours = d.inMinutes / 60;
    return 'about ${hours < 10 ? hours.toStringAsFixed(1) : hours.round()} h';
  }

  bool get running => _state?['state'] == 'running';

  /// The tab the sort is on ('vod' / 'series'), or null.
  String? get kind => _state?['kind'] as String?;

  /// Stops when VesperTV leaves the screen, carries on when it comes back.
  void attachLifecycle() {
    _lifecycle ??= AppLifecycleListener(
        onHide: () => setHidden(true), onShow: () => setHidden(false));
  }

  @visibleForTesting
  void setHidden(bool hidden) {
    if (_hidden == hidden) return;
    _hidden = hidden;
    if (!hidden) {
      _shown?.complete();
      _shown = null;
    }
    _publish(force: true);
  }

  // --- Before starting -----------------------------------------------------

  /// How many titles [request] covers, how many have a TMDB id and how long
  /// it should take. Nothing starts.
  Future<SortPlan> plan(SortRequest request) async {
    final db = playlist.catalogDatabase;
    final counts = await db.categoryTitleCounts(
        series: request.kind == 'series',
        playlistIds:
            {for (final c in request.categories) c.playlistId}.toList());
    final wanted = {
      for (final c in request.categories)
        VodGroupList.categoryRef(c.playlistId, c.category)
    };
    var total = 0, withTmdb = 0;
    for (final c in counts) {
      if (!wanted
          .contains(VodGroupList.categoryRef(c.playlistId, c.category))) {
        continue;
      }
      total += c.total;
      withTmdb += c.withTmdb;
    }
    // How many TMDB already answered: every title when there are few,
    // else the first 4,000 as a sample.
    final exact = total <= 20000;
    final ids = <int>{};
    // Titles without a provider TMDB id: found by name first (a search
    // each, unless searched in the last 30 days), then their providers.
    final named = <String>{};
    var looked = 0;
    for (final c in request.categories) {
      var after = 0;
      while (exact || looked < 4000) {
        final page = await db.categoryBriefs(
            series: request.kind == 'series',
            playlistId: c.playlistId,
            category: c.category,
            afterKey: after,
            limit: 2000);
        if (page.isEmpty) break;
        for (final b in page) {
          if (b.tmdbId != null) {
            ids.add(b.tmdbId!);
          } else {
            named.add(WatchProviders.titleOf(b.name, b.year).key);
          }
          looked++;
        }
        after = page.last.key;
        if (page.length < 2000) break;
      }
      if (!exact && looked >= 4000) break;
    }
    var cached = 0;
    if (ids.isNotEmpty) {
      final hit = await providers.store.read(
          request.kind, request.country, ids.toList(),
          notBeforeMs: _now().millisecondsSinceEpoch -
              WatchProviders.keepFor.inMilliseconds);
      cached = hit.length;
    }
    var searched = 0;
    if (named.isNotEmpty) {
      try {
        searched = (await providers.store.readFound(request.kind, named.toList(),
                notBeforeMs: _now().millisecondsSinceEpoch -
                    WatchProviders.keepFor.inMilliseconds))
            .length;
      } catch (_) {}
    }
    final withoutTmdb = total - withTmdb;
    final providerAsks = exact
        ? ids.length - cached
        : ids.isEmpty
            ? withTmdb
            : (withTmdb * (ids.length - cached) / ids.length).round();
    final searches = exact
        ? named.length - searched
        : named.isEmpty
            ? withoutTmdb
            : (withoutTmdb * (named.length - searched) / named.length).round();
    // A search, then the providers of what it found (counted as one ask
    // each: some find nothing, so this is the most it takes).
    final lookups = providerAsks + searches * 2;
    return SortPlan(request,
        total: total, withTmdb: withTmdb, lookups: lookups, exact: exact);
  }

  // --- Running ---------------------------------------------------------------

  /// Starts [plan] for the profile in use (one job at a time per device).
  Future<void> start(SortPlan plan) async {
    if (running) throw StateError('A sort is running already.');
    final r = plan.request;
    _state = {
      'v': 1,
      'viewer': storage.getActiveViewerId(),
      'kind': r.kind,
      'scope': [
        for (final c in r.categories) [c.playlistId, c.category]
      ],
      'whole': r.whole,
      if (r.services != null) 'services': r.services,
      'min': r.minTitles,
      'leftovers': r.leftovers,
      'hide': r.hideCategories,
      'free': r.includeFree,
      'country': r.country,
      'at': 0,
      'after': 0,
      'total': plan.total,
      'withTmdb': plan.withTmdb,
      'planned': plan.lookups,
      'done': 0,
      'noTmdb': 0,
      'byName': 0,
      'noAnswer': 0,
      'found': <String, Object?>{},
      'started': _now().millisecondsSinceEpoch,
      'state': 'running',
    };
    _stop = false;
    await _saveState();
    debugPrint('SortJob: start ${r.kind == 'series' ? 'shows' : 'movies'}, '
        '${plan.total} titles (${plan.withTmdb} with a TMDB id), '
        '${r.categories.length} categories, about ${plan.lookups} lookups, '
        'services ${r.services == null ? 'all' : r.services!.length}');
    _go();
  }

  /// Carries on with a sort a restart (or leaving the app) stopped.
  Future<void> resumeSaved() async {
    if (_loop != null) return;
    final raw = storage.getSortJob();
    if (raw == null) return;
    try {
      final d = jsonDecode(raw);
      if (d is! Map) return;
      _state = Map<String, Object?>.from(d);
    } catch (_) {
      return;
    }
    if (!running) return;
    debugPrint('SortJob: carrying on at ${_state!['done']} of '
        '${_state!['total']}');
    _stop = false;
    _go();
  }

  void _go() {
    _loop ??= _run().catchError((Object e) {
      debugPrint('SortJob: stopped by an error ($e)');
    }).whenComplete(() {
      _loop = null;
      _publish(force: true);
    });
  }

  /// Waits for the loop (tests).
  @visibleForTesting
  Future<void> get idle => _loop ?? Future.value();

  /// Stops the sort; its groups keep what was added. False when none ran.
  Future<bool> stop() async {
    if (!running) return false;
    _stop = true;
    _shown?.complete();
    _shown = null;
    await _loop;
    _state!['state'] = 'stopped';
    _state!['ended'] = _now().millisecondsSinceEpoch;
    await _saveState();
    debugPrint('SortJob: stopped at ${_state!['done']} of ${_state!['total']}');
    _publish(force: true);
    return true;
  }

  Future<void> _run() async {
    final st = _state!;
    final kind = st['kind'] as String;
    final series = kind == 'series';
    final scope = [
      for (final c in st['scope'] as List)
        (playlistId: (c as List)[0] as String, category: c[1] as String)
    ];
    final services = (st['services'] as Map?)?.cast<String, String>();
    final country = st['country'] as String;
    final leftovers = st['leftovers'] == true;
    final includeFree = st['free'] == true;
    final db = playlist.catalogDatabase;
    final watch = Stopwatch()..start();
    _sessionDone = 0;
    _sessionTime
      ..reset()
      ..start();
    final pending = <String, Set<String>>{};
    var lastFlush = _now();
    var failRounds = 0;
    _publish(force: true);
    while (!_stop) {
      if (_hidden) {
        _sessionTime.stop();
        await _flush(pending);
        await (_shown ??= Completer<void>()).future;
        _sessionTime.start();
        continue;
      }
      final at = st['at'] as int;
      if (at >= scope.length) break;
      final c = scope[at];
      final page = await db.categoryBriefs(
          series: series,
          playlistId: c.playlistId,
          category: c.category,
          afterKey: st['after'] as int,
          limit: pageSize);
      if (page.isEmpty) {
        st['at'] = at + 1;
        st['after'] = 0;
        continue;
      }
      // No TMDB id from the provider (most panels give none): the title
      // found by name + year first (owner's box, 1352: 1,343 of 1,343
      // titles without one; the sort placed almost nothing).
      final named = {
        for (final b in page)
          if (b.tmdbId == null) b.id: WatchProviders.titleOf(b.name, b.year)
      };
      final search = named.isEmpty
          ? null
          : await providers.searchMany(kind, named.values,
              stop: () => _stop || _hidden);
      if (_stop || _hidden) continue; // this page again later
      int? idOf(CatalogBrief b) =>
          b.tmdbId ?? search?.ids[named[b.id]?.key];
      final ids = {
        for (final b in page)
          if (idOf(b) case final id?) id
      };
      final found = await providers.lookupMany(kind, ids, country,
          stop: () => _stop || _hidden);
      if (_stop || _hidden) continue; // this page again later
      final searchFailed = search?.failed ?? const <String>{};
      if (found.failed.isNotEmpty || searchFailed.isNotEmpty) {
        if (!providers.hasKey) {
          st['state'] = 'stopped';
          st['reason'] = 'The TMDB key is gone (Settings > TMDB).';
          debugPrint('SortJob: no TMDB key, stopping');
          break;
        }
        // TMDB didn't answer (network, rate limit): the same page again
        // after a wait; after a few rounds of some failing, move on.
        final all = found.failed.length == ids.length &&
            searchFailed.length == named.length;
        if (all || failRounds < 3) {
          failRounds++;
          final wait = Duration(
              seconds:
                  (15 * (1 << (failRounds - 1).clamp(0, 5))).clamp(15, 300));
          _waiting = 'TMDB did not answer, trying again in '
              '${wait.inSeconds} s';
          _publish(force: true);
          await _flush(pending);
          await _rest(wait);
          continue;
        }
      }
      failRounds = 0;
      _waiting = null;
      final foundCounts = (st['found'] as Map).cast<String, Object?>();
      for (final b in page) {
        final Set<String> targets;
        final id = idOf(b);
        if (b.tmdbId == null && searchFailed.contains(named[b.id]!.key)) {
          st['noAnswer'] = (st['noAnswer'] as int) + 1;
          continue; // unknown: its groups stay as they are
        }
        if (id == null) {
          // Not on TMDB, or not surely: Not on a streaming service.
          st['noTmdb'] = (st['noTmdb'] as int) + 1;
          targets = leftovers ? {'l'} : const {};
        } else if (found.failed.contains(id)) {
          st['noAnswer'] = (st['noAnswer'] as int) + 1;
          continue; // unknown: its groups stay as they are
        } else {
          if (b.tmdbId == null) {
            st['byName'] = ((st['byName'] as int?) ?? 0) + 1;
          }
          targets = _targetsFor(found.offers[id] ?? WatchOffers.none,
              services: services, leftovers: leftovers, free: includeFree);
        }
        pending[b.id] = targets;
        for (final t in targets) {
          final name = _groupName(t, services);
          foundCounts[name] = ((foundCounts[name] as int?) ?? 0) + 1;
        }
      }
      st['found'] = foundCounts;
      st['done'] = (st['done'] as int) + page.length;
      st['after'] = page.last.key;
      _sessionDone += page.length;
      _publish();
      if (_now().difference(lastFlush) >= flushEvery ||
          pending.length >= 5000) {
        await _flush(pending);
        lastFlush = _now();
      }
      await Future<void>.delayed(Duration.zero);
    }
    await _flush(pending);
    if (_stop) return;
    if ((st['at'] as int) >= scope.length) {
      await _finish();
    } else {
      st['ended'] = _now().millisecondsSinceEpoch;
      await _saveState();
    }
    debugPrint('SortJob: ${st['state']} ${series ? 'shows' : 'movies'} '
        '${st['done']} of ${st['total']} titles in '
        '${watch.elapsedMilliseconds} ms (${(st['found'] as Map).length} '
        'groups, ${st['byName'] ?? 0} matched by name, ${st['noTmdb']} not '
        'found on TMDB, ${st['noAnswer']} '
        'unanswered, ${providers.rateLimited} rate limits)');
  }

  /// [wait], in steps, so a stop doesn't wait for it.
  Future<void> _rest(Duration wait) async {
    final until = _now().add(wait);
    while (!_stop && _now().isBefore(until)) {
      final left = until.difference(_now());
      await _sleep(left < const Duration(seconds: 1)
          ? left
          : const Duration(seconds: 1));
    }
  }

  /// The targets of a title with [offers]: `s:<brand or service key>` per
  /// service, else `l` (leftovers) when asked.
  Set<String> _targetsFor(WatchOffers offers,
      {required Map<String, String>? services,
      required bool leftovers,
      required bool free}) {
    final brands = {
      for (final id in [...offers.flatrate, if (free) ...offers.free])
        StreamingBrands.brand(providers.nameOf(id))
    };
    final out = <String>{};
    if (services == null) {
      for (final b in brands) {
        out.add('s:$b');
      }
    } else {
      final folded = {for (final b in brands) StreamingBrands.fold(b)};
      for (final key in services.keys) {
        if (folded.contains(StreamingBrands.fold(StreamingBrands.brand(key)))) {
          out.add('s:$key');
        }
      }
    }
    if (out.isEmpty && leftovers) out.add('l');
    return out;
  }

  static String _leftoverTitle() => tr('Not on a streaming service');
  static String _otherTitle() => tr('Other services');

  String _groupName(String target, Map<String, String>? services) {
    if (target == 'l') return _leftoverTitle();
    if (target == 'o') return _otherTitle();
    final key = target.substring(2);
    return services?[key] ?? key;
  }

  /// The pending titles into their groups and out of the sort's other
  /// groups (a title that left a service leaves its group), in one save.
  Future<void> _flush(Map<String, Set<String>> pending) async {
    final st = _state;
    if (st == null) return;
    if (pending.isEmpty) {
      await _saveState();
      return;
    }
    final kind = st['kind'] as String;
    final services = (st['services'] as Map?)?.cast<String, String>();
    final done = Map.of(pending);
    pending.clear();
    await playlist.editVodGroupsOf(st['viewer'] as String, (all) {
      final list = all.of(kind);
      final adds = <VodGroup, List<String>>{};
      done.forEach((id, targets) {
        for (final t in targets) {
          (adds[_groupFor(list, t, services)] ??= []).add(id);
        }
      });
      // The groups this sort decides about: every sorted group when it
      // sorts by every service; the listed services' (and the leftovers')
      // otherwise.
      final managed = services == null
          ? [
              for (final g in list.groups)
                if (g.auto != null) g
            ]
          : <VodGroup>{
              ...adds.keys,
              for (final key in services.keys)
                _groupFor(list, 's:$key', services),
              if (st['leftovers'] == true) _groupFor(list, 'l', services),
            }.toList();
      for (final g in managed) {
        // A group made by hand keeps every title it had or got.
        if (g.handMade) continue;
        final keep = adds[g]?.toSet() ?? const <String>{};
        final drop = [
          for (final id in done.keys)
            if (!keep.contains(id)) id
        ];
        if (drop.isNotEmpty) g.removeAll(kind, drop);
      }
      adds.forEach((g, ids) {
        final room = UserVodGroups.maxEntries - list.total;
        if (room <= 0) return;
        g.addAll(kind, ids.length <= room ? ids : ids.sublist(0, room));
      });
    });
    await _saveState();
  }

  /// The group of [target]: the sort's own (by service, so a renamed group
  /// keeps filling), else a group already named so (taken over), else new.
  VodGroup _groupFor(
      VodGroupList list, String target, Map<String, String>? services) {
    final role = target == 'l' ? 'l' : (target == 'o' ? 'o' : 's');
    final brand =
        role == 's' ? StreamingBrands.brand(target.substring(2)) : null;
    for (final g in list.groups) {
      if (g.auto != role) continue;
      if (role != 's' ||
          StreamingBrands.fold(g.service ?? '') ==
              StreamingBrands.fold(brand!)) {
        return g;
      }
    }
    final name = _groupName(target, services);
    final taken = list.named(name);
    if (taken != null && taken.auto == null) {
      return taken
        ..auto = role
        ..service = brand
        ..handMade = true;
    }
    return list.create(name, auto: role, service: brand);
  }

  /// The end: services with fewer than `min` titles into Other services
  /// (every-service sorts), the groups by size, Other services then the
  /// leftovers last, and Hide the provider's categories when asked.
  Future<void> _finish() async {
    final st = _state!;
    final kind = st['kind'] as String;
    final services = (st['services'] as Map?)?.cast<String, String>();
    final min = st['min'] as int? ?? 10;
    await playlist.editVodGroupsOf(st['viewer'] as String, (all) {
      final list = all.of(kind);
      if (services == null && min > 1) {
        final small = [
          for (final g in list.groups)
            if (g.auto == 's' && !g.handMade && g.count < min) g
        ];
        if (small.isNotEmpty) {
          final other = _groupFor(list, 'o', services);
          for (final g in small) {
            other.addAll(kind, g.ids(kind).toList());
          }
          list.groups = [
            for (final g in list.groups)
              if (!small.contains(g)) g
          ];
        }
      }
      list.groups = [
        for (final g in list.groups)
          if (!(g.auto != null && !g.handMade && g.count == 0)) g
      ];
      final manual = [
        for (final g in list.groups)
          if (g.auto == null || g.handMade) g
      ];
      final sorted = [
        for (final g in list.groups)
          if (g.auto == 's' && !g.handMade) g
      ]..sort((a, b) {
          final bySize = b.count.compareTo(a.count);
          return bySize != 0
              ? bySize
              : a.title.toLowerCase().compareTo(b.title.toLowerCase());
        });
      list.groups = [
        ...manual,
        ...sorted,
        ...list.groups.where((g) => g.auto == 'o' && !g.handMade),
        ...list.groups.where((g) => g.auto == 'l' && !g.handMade),
      ];
      if (st['hide'] == true) {
        if (st['whole'] == true) {
          list.hidden = true;
        } else if (list.hidden != true) {
          list.hidden = {
            ...?(list.hidden as Set<String>?),
            for (final c in st['scope'] as List)
              VodGroupList.categoryRef(
                  (c as List)[0] as String, c[1] as String),
          };
        }
      }
    });
    st['state'] = 'done';
    st['ended'] = _now().millisecondsSinceEpoch;
    await _saveState();
  }

  Future<void> _saveState() async {
    final st = _state;
    if (st == null) return;
    await storage.setSortJob(jsonEncode(st));
  }

  void _publish({bool force = false}) {
    final st = _state;
    if (st == null || !running) {
      progress.value = null;
      return;
    }
    final now = _now();
    if (!force && now.difference(_lastProgress) < const Duration(seconds: 1)) {
      return;
    }
    _lastProgress = now;
    progress.value = SortJobProgress(st['done'] as int, st['total'] as int,
        paused: _hidden || _waiting != null);
  }

  // --- Status ----------------------------------------------------------------

  /// job_status: where it is, what it found, about how long is left.
  Future<Map<String, Object?>> status() async {
    if (_state == null) {
      final raw = storage.getSortJob();
      if (raw != null) {
        try {
          _state = Map<String, Object?>.from(jsonDecode(raw) as Map);
        } catch (_) {}
      }
    }
    final st = _state;
    if (st == null) return {'state': 'none', 'note': 'No sort has run here.'};
    final done = st['done'] as int;
    final total = st['total'] as int;
    final state = st['state'] == 'running'
        ? (_loop == null
            ? 'paused'
            : _hidden
                ? 'paused'
                : _waiting != null
                    ? 'waiting'
                    : 'running')
        : st['state'];
    Duration? left;
    if (state != 'done' && state != 'stopped' && done < total) {
      final secs = _sessionTime.elapsedMilliseconds / 1000;
      if (_sessionDone >= 400 && secs >= 10) {
        left = Duration(
            milliseconds:
                ((total - done) * secs * 1000 / _sessionDone).round());
      } else {
        final planned = st['planned'] as int? ?? 0;
        left = estimateFor(
            total == 0 ? 0 : (planned * (total - done) / total).round(),
            total - done);
      }
    }
    final found = (st['found'] as Map).cast<String, Object?>();
    return {
      'state': state,
      if (_waiting != null && state != 'done') 'waiting': _waiting,
      if (_hidden && state == 'paused')
        'note': 'VesperTV is off screen: the '
            'sort carries on when it comes back.',
      'tab': st['kind'] == 'series' ? 'series' : 'movies',
      'done': done,
      'total': total,
      'percent': total == 0 ? 100 : (done * 100 / total).floor(),
      'found': (found.entries.toList()
            ..sort((a, b) => (b.value as int).compareTo(a.value as int)))
          .take(40)
          .map((e) => {'group': e.key, 'titles': e.value})
          .toList(),
      // Titles without a provider TMDB id are found by name and year.
      'matched_by_name': st['byName'] ?? 0,
      'not_found_on_tmdb': st['noTmdb'],
      'unknown': st['noAnswer'] ?? 0,
      'skipped_no_tmdb': st['noTmdb'],
      if ((st['noAnswer'] as int? ?? 0) > 0) 'no_answer': st['noAnswer'],
      if (st['reason'] != null) 'reason': st['reason'],
      if (providers.rateLimited > 0) 'rate_limits': providers.rateLimited,
      if (left != null) 'eta': describe(left),
    };
  }
}
