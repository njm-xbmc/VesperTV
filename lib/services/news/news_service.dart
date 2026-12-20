// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../storage_service.dart';
import 'news_bank.dart';
import 'news_match.dart';
import 'news_story.dart';

/// The viewer's News choices (per viewer, synced like other viewer keys).
@immutable
class NewsPrefs {
  const NewsPrefs({
    this.countries = const [],
    this.regions = const [],
    this.hiddenOutlets = const {},
    this.topics = const [],
    this.breaking = false,
  });

  /// The picked countries (owner, 2026-12-15: several at once); each brings
  /// its national outlets and topic feeds. Empty = the device's country.
  /// The first is the main one (a region written `:RR` belongs to it).
  final List<String> countries;

  /// The main country code, null = the device's.
  String? get country => countries.isEmpty ? null : countries.first;

  /// Picked regions (states, provinces...), several at once and from any
  /// country (owner, 2026-12-15: "I live in Quebec but work in Ontario"):
  /// `CC:RR` ("CA:QC"); an empty CC = the main country. Order kept.
  final List<String> regions;
  final Set<String> hiddenOutlets;

  /// Topic chips shown, in [newsTopics] order; empty = all of them.
  final List<String> topics;

  /// Breaking news pop-ups (off by default).
  final bool breaking;

  List<String> get shownTopics => topics.isEmpty
      ? newsTopics
      : [
          for (final t in newsTopics)
            if (topics.contains(t)) t
        ];

  NewsPrefs copyWith({
    List<String>? countries,
    List<String>? regions,
    Set<String>? hiddenOutlets,
    List<String>? topics,
    bool? breaking,
  }) =>
      NewsPrefs(
        countries: countries ?? this.countries,
        regions: regions ?? this.regions,
        hiddenOutlets: hiddenOutlets ?? this.hiddenOutlets,
        topics: topics ?? this.topics,
        breaking: breaking ?? this.breaking,
      );

  static NewsPrefs parse(String? raw) {
    if (raw == null || raw.isEmpty) return const NewsPrefs();
    try {
      final j = jsonDecode(raw);
      if (j is! Map) return const NewsPrefs();
      return NewsPrefs(
        countries: _countriesOf(j),
        regions: _regionsOf(j),
        hiddenOutlets: {
          if (j['hidden'] is List)
            for (final h in j['hidden'] as List)
              if (h is String) h
        },
        topics: [
          if (j['topics'] is List)
            for (final t in j['topics'] as List)
              if (t is String && newsTopics.contains(t)) t
        ],
        breaking: j['breaking'] == true,
      );
    } catch (_) {
      return const NewsPrefs();
    }
  }

  /// `countries`, or (before several countries) the one `country`.
  static List<String> _countriesOf(Map j) {
    final out = <String>[];
    final list = j['countries'];
    if (list is List) {
      for (final c in list) {
        if (c is String && c.isNotEmpty && !out.contains(c)) out.add(c);
      }
    } else if (j['country'] is String && (j['country'] as String).isNotEmpty) {
      out.add(j['country'] as String);
    }
    return out;
  }

  static List<String> _regionsOf(Map j) {
    final list = j['regions'];
    if (list is List) {
      return [
        for (final r in list)
          if (r is String && r.contains(':')) r
      ];
    }
    // Before several regions: one region of the main country.
    final one = j['region'];
    if (one is String && one.isNotEmpty) {
      return ['${j['country'] is String ? j['country'] : ''}:$one'];
    }
    return const [];
  }

  String encode() => jsonEncode({
        // `country` stays for builds from before several countries.
        if (countries.isNotEmpty) 'country': countries.first,
        if (countries.isNotEmpty) 'countries': countries,
        if (regions.isNotEmpty) 'regions': regions,
        if (hiddenOutlets.isNotEmpty) 'hidden': hiddenOutlets.toList()..sort(),
        if (topics.isNotEmpty) 'topics': topics,
        if (breaking) 'breaking': true,
      });
}

/// News: the feed bank, the viewer's choices and the stories (owner,
/// 2026-12-15). Android + computers; never in an App Store build (callers
/// gate on `kAppStoreBinary`). Feeds are public RSS / Atom: headline,
/// summary, picture and time only.
class NewsService extends ChangeNotifier {
  NewsService(this._storage);

  /// The app's one (main.dart makes it; null in an App Store build).
  static NewsService? instance;

  final StorageService _storage;

  NewsBank _bank = NewsBank.empty;
  NewsBank get bank => _bank;
  bool _bankLoaded = false;
  bool get bankLoaded => _bankLoaded;

  NewsPrefs get prefs => NewsPrefs.parse(_storage.getNewsPrefs());

  Future<void> setPrefs(NewsPrefs value) async {
    await _storage.setNewsPrefs(value.encode());
    _chipOf.clear();
    _tags.clear();
    _stories.clear();
    notifyListeners();
  }

  /// The device's country (the default).
  static String? get deviceCountry =>
      PlatformDispatcher.instance.locale.countryCode;

  /// Tests: a fixed bank, no asset / network.
  @visibleForTesting
  void debugSetBank(NewsBank bank) {
    _bank = bank;
    _bankLoaded = true;
  }

  /// Tests: feeds answered without the network.
  @visibleForTesting
  Future<String?> Function(String url)? debugFetch;

  /// The bundled list, the site's list cached for a day merged over it.
  Future<void> loadBank() async {
    if (_bankLoaded) return;
    _bankLoaded = true;
    NewsBank bundled = NewsBank.empty;
    try {
      bundled =
          NewsBank.parse(await rootBundle.loadString(NewsBank.assetPath)) ??
              NewsBank.empty;
    } catch (e) {
      debugPrint('News: no bundled feed list ($e)');
    }
    _bank = bundled.merge(NewsBank.parse(_storage.getNewsBank()));
    notifyListeners();
    final age =
        DateTime.now().millisecondsSinceEpoch - _storage.getNewsBankAt();
    if (age < const Duration(days: 1).inMilliseconds) return;
    final fresh = await NewsBank.fetch();
    if (fresh == null) return;
    await _storage.setNewsBank(fresh, DateTime.now().millisecondsSinceEpoch);
    _bank = bundled.merge(NewsBank.parse(fresh));
    debugPrint('News: feed list from the site, '
        '${_bank.countries.length} countries');
    notifyListeners();
  }

  /// The picked countries that exist in the bank, in the viewer's order (the
  /// device's country when none is picked).
  List<NewsCountry> get countries {
    final out = <NewsCountry>[];
    for (final code in prefs.countries) {
      final c = _bank.countries[code];
      if (c != null && !out.contains(c)) out.add(c);
    }
    if (out.isEmpty) {
      final device = _bank.countryFor(null, deviceCountry);
      if (device != null) out.add(device);
    }
    return out;
  }

  /// The main country (the first picked).
  NewsCountry? get country => countries.firstOrNull;

  bool isCountryPicked(NewsCountry c) =>
      prefs.countries.isNotEmpty && countries.any((x) => x.code == c.code);

  Future<void> pickCountry(NewsCountry c, bool on) {
    // Regions written for the main country keep it when the main changes.
    final regions = [for (final r in pickedRegions()) r.key];
    final codes = [
      for (final x in prefs.countries.isEmpty ? <NewsCountry>[] : countries)
        if (x.code != c.code) x.code,
      if (on) c.code,
    ];
    return setPrefs(prefs.copyWith(countries: codes, regions: regions));
  }

  /// The chips after All: every picked country, then every picked region
  /// ("All · Canada · United States · Québec"); only with 2+ in total.
  List<({String key, String name})> chips() {
    final cs = countries;
    final rs = pickedRegions();
    if (cs.length + rs.length < 2) return const [];
    return [
      for (final c in cs) (key: c.code, name: c.name),
      for (final r in rs) (key: r.key, name: r.region.name),
    ];
  }

  /// `CC:RR` for [region] of [country].
  static String regionKey(NewsCountry country, NewsRegion region) =>
      '${country.code}:${region.code}';

  /// The picked regions that exist in the bank, in the viewer's order.
  List<({String key, NewsCountry country, NewsRegion region})> pickedRegions() {
    final main = country;
    final out = <({String key, NewsCountry country, NewsRegion region})>[];
    final seen = <String>{};
    for (final raw in prefs.regions) {
      final i = raw.indexOf(':');
      final code = raw.substring(0, i);
      final c = code.isEmpty ? main : _bank.countries[code];
      final r = c?.regions[raw.substring(i + 1)];
      if (c == null || r == null) continue;
      final key = regionKey(c, r);
      if (seen.add(key)) out.add((key: key, country: c, region: r));
    }
    return out;
  }

  bool isRegionPicked(NewsCountry c, NewsRegion r) =>
      pickedRegions().any((p) => p.key == regionKey(c, r));

  Future<void> pickRegion(NewsCountry c, NewsRegion r, bool on) {
    final key = regionKey(c, r);
    final keys = [
      for (final p in pickedRegions())
        if (p.key != key) p.key,
      if (on) key,
    ];
    return setPrefs(prefs.copyWith(regions: keys));
  }

  /// Outlet id -> its chip key (a country code or `CC:RR`) and its tag.
  final Map<String, String> _tags = {};
  final Map<String, String> _chipOf = {};

  /// The place tag on a story: its region, or its country when 2+ countries
  /// are picked ("Québec, Canada"); null for a national outlet of one country.
  String? regionNameOf(String outletId) {
    if (_chipOf.isEmpty) allOutlets();
    return _tags[outletId];
  }

  /// Every outlet, hidden ones too: each picked country's national outlets,
  /// then each picked region's (or Google News for that place when it has
  /// none), then Google News for each country. No outlet twice.
  List<NewsOutlet> allOutlets() {
    final cs = countries;
    if (cs.isEmpty) return const [];
    final multi = cs.length > 1;
    _tags.clear();
    _chipOf.clear();
    final seen = <String>{};
    final out = <NewsOutlet>[];
    void add(NewsOutlet o, String key, String? tag) {
      if (!seen.add(o.id)) return;
      out.add(o);
      _chipOf[o.id] = key;
      if (tag != null) _tags[o.id] = tag;
    }

    for (final c in cs) {
      for (final o in c.outlets) {
        add(o, c.code, multi ? c.name : null);
      }
    }
    for (final p in pickedRegions()) {
      final regional = p.region.outlets.isNotEmpty
          ? p.region.outlets
          : [if (p.country.googleRegion(p.region) case final g?) g];
      for (final o in regional) {
        add(o, p.key,
            multi ? '${p.region.name}, ${p.country.name}' : p.region.name);
      }
    }
    for (final c in cs) {
      if (c.googleOutlet case final g?) add(g, c.code, multi ? c.name : null);
    }
    return out;
  }

  /// The shown outlets of one picked region ([regionKey]); null = all.
  List<NewsOutlet> outletsOf(String? region) {
    final all = outlets();
    if (region == null) return all;
    return [
      for (final o in all)
        if (_chipOf[o.id] == region) o
    ];
  }

  /// The outlets shown (Settings > News, hold OK on a story = hide one).
  List<NewsOutlet> outlets() {
    final hidden = prefs.hiddenOutlets;
    return [
      for (final o in allOutlets())
        if (!hidden.contains(o.id)) o
    ];
  }

  NewsOutlet? outletById(String id) {
    for (final o in allOutlets()) {
      if (o.id == id) return o;
    }
    return null;
  }

  Future<void> hideOutlet(String id) =>
      setPrefs(prefs.copyWith(hiddenOutlets: {...prefs.hiddenOutlets, id}));

  Future<void> showOutlet(String id, bool shown) {
    final hidden = {...prefs.hiddenOutlets};
    shown ? hidden.remove(id) : hidden.add(id);
    return setPrefs(prefs.copyWith(hiddenOutlets: hidden));
  }

  // ---- stories ---------------------------------------------------------

  /// Watch live's channels per story (kept for this run, 50 stories).
  final Map<String, List<NewsChannelMatch>> _watchLive = {};

  List<NewsChannelMatch>? watchLiveFor(NewsStory story) =>
      _watchLive[story.key];

  void keepWatchLive(NewsStory story, List<NewsChannelMatch> matches) {
    if (_watchLive.length >= 50) _watchLive.remove(_watchLive.keys.first);
    _watchLive[story.key] = matches;
  }

  /// Breaking news shown in the last hour: on top of the News tab's All /
  /// Top stories with a BREAKING tag.
  final List<({NewsStory story, DateTime until})> _pinned = [];

  void pinBreaking(NewsStory story, {DateTime? now}) {
    final at = now ?? DateTime.now();
    _pinned.removeWhere((p) => p.story.key == story.key);
    _pinned.insert(0, (story: story, until: at.add(const Duration(hours: 1))));
    notifyListeners();
  }

  /// The pinned stories still on (newest first).
  List<NewsStory> pinned({DateTime? now}) {
    final at = now ?? DateTime.now();
    _pinned.removeWhere((p) => !p.until.isAfter(at));
    return [for (final p in _pinned) p.story];
  }

  bool isPinned(NewsStory story) =>
      _pinned.any((p) => p.story.key == story.key);

  final Map<String, ({DateTime at, List<NewsStory> stories})> _feedCache = {};
  final Map<String, List<NewsStory>> _stories = {};
  final Set<String> _loading = {};

  /// Stories for [outletId] (null = every shown outlet) on [topic], newest
  /// first; null while the first load runs.
  static String _key(String? region, String? outletId, String topic) =>
      '${region ?? '*'}/${outletId ?? '*'}|$topic';

  /// [region] = one picked region's outlets only (the region chips).
  List<NewsStory>? stories(String? outletId, String topic, {String? region}) =>
      _stories[_key(region, outletId, topic)];

  bool loading(String? outletId, String topic, {String? region}) =>
      _loading.contains(_key(region, outletId, topic));

  /// Loads (or reloads with [force]) the chip pair's stories. A feed read
  /// in the last 10 minutes isn't asked again unless [force].
  Future<void> load(String? outletId, String topic,
      {bool force = false, String? region}) async {
    final key = _key(region, outletId, topic);
    if (_loading.contains(key)) return;
    if (!force && _stories.containsKey(key)) return;
    _loading.add(key);
    notifyListeners();
    final picked = outletId == null
        ? outletsOf(region)
        : [if (outletById(outletId) case final o?) o];
    final jobs = <(NewsOutlet, String)>[
      for (final o in picked)
        // "Top stories" on All = each outlet's own top feed; a topic its
        // outlet has no feed for is left out.
        if (o.feeds[topic] case final url?) (o, url),
    ];
    final results = <NewsStory>[];
    // Four at a time.
    for (var i = 0; i < jobs.length; i += 4) {
      final batch = jobs.skip(i).take(4);
      final lists = await Future.wait([
        for (final (o, url) in batch) feed(o.id, url, topic, force: force),
      ]);
      for (final l in lists) {
        results.addAll(l);
      }
    }
    final seen = <String>{};
    final unique = [
      for (final s in results)
        if (seen.add(s.key)) s
    ];
    unique.sort((a, b) {
      final ap = a.published, bp = b.published;
      if (ap == null && bp == null) return 0;
      if (ap == null) return 1;
      if (bp == null) return -1;
      return bp.compareTo(ap);
    });
    _stories[key] = unique.take(200).toList();
    _loading.remove(key);
    notifyListeners();
  }

  /// One feed, kept 10 minutes.
  Future<List<NewsStory>> feed(String outletId, String url, String topic,
      {bool force = false}) async {
    final cached = _feedCache[url];
    if (!force &&
        cached != null &&
        DateTime.now().difference(cached.at) < const Duration(minutes: 10)) {
      return cached.stories;
    }
    final body = await _get(url);
    if (body == null) return cached?.stories ?? const [];
    final stories =
        NewsFeedParser.parse(body, outletId: outletId, topic: topic);
    _feedCache[url] = (at: DateTime.now(), stories: stories);
    return stories;
  }

  Future<String?> _get(String url) async {
    final fetch = debugFetch;
    if (fetch != null) return fetch(url);
    try {
      final r = await http.get(Uri.parse(url), headers: {
        'User-Agent': 'Mozilla/5.0 (compatible; VesperTV news reader)',
        'Accept': 'application/rss+xml, application/atom+xml, application/xml'
      }).timeout(const Duration(seconds: 12));
      if (r.statusCode != 200) {
        debugPrint('News: HTTP ${r.statusCode} from ${Uri.parse(url).host}');
        return null;
      }
      return utf8.decode(r.bodyBytes, allowMalformed: true);
    } catch (e) {
      debugPrint('News: ${Uri.parse(url).host} failed ($e)');
      return null;
    }
  }

  /// Every shown outlet's top feed, for Breaking news. Google News is left
  /// out: it carries the other outlets' stories, so it would count twice.
  Future<Map<String, List<NewsStory>>> tops() async {
    final out = <String, List<NewsStory>>{};
    final list = [
      for (final o in outlets())
        if (!o.id.startsWith('gnews-')) o
    ];
    for (var i = 0; i < list.length; i += 4) {
      final batch = list.skip(i).take(4).toList();
      final lists = await Future.wait([
        for (final o in batch) feed(o.id, o.feeds['top']!, 'top'),
      ]);
      for (var j = 0; j < batch.length; j++) {
        if (lists[j].isNotEmpty) out[batch[j].id] = lists[j];
      }
    }
    return out;
  }
}
