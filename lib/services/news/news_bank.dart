// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../b2b/b2b_panel.dart';

/// The topic chips, in order. Ids are saved: never rename.
const newsTopics = [
  'top',
  'world',
  'national',
  'politics',
  'economy',
  'tech',
  'science',
  'health',
  'climate',
  'sports',
  'entertainment',
  'gaming',
];

/// A public outlet and its RSS / Atom feeds by topic.
class NewsOutlet {
  const NewsOutlet({
    required this.id,
    required this.name,
    required this.feeds,
    this.lang = '',
    this.channels = const [],
    this.region,
  });

  final String id;
  final String name;
  final String lang;

  /// topic id -> feed address; 'top' is always there.
  final Map<String, String> feeds;

  /// Names a live channel of the viewer's may carry ("CBC News Network"):
  /// Watch live. Empty = the outlet's own name.
  final List<String> channels;

  /// The region code when the outlet is a region's.
  final String? region;

  static NewsOutlet? fromJson(Object? raw, {String? region}) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final name = raw['name'];
    final feeds = raw['feeds'];
    if (id is! String || name is! String || feeds is! Map) return null;
    final map = <String, String>{
      for (final e in feeds.entries)
        if (e.key is String &&
            newsTopics.contains(e.key) &&
            e.value is String &&
            (e.value as String).startsWith('http'))
          e.key as String: e.value as String,
    };
    if (!map.containsKey('top')) return null;
    final channels = raw['channels'];
    return NewsOutlet(
      id: id,
      name: name,
      lang: raw['lang'] is String ? raw['lang'] as String : '',
      feeds: map,
      region: region,
      channels: [
        if (channels is List)
          for (final c in channels)
            if (c is String) c
      ],
    );
  }
}

class NewsRegion {
  const NewsRegion(
      {required this.code, required this.name, this.outlets = const []});

  final String code;
  final String name;
  final List<NewsOutlet> outlets;
}

class NewsCountry {
  const NewsCountry({
    required this.code,
    required this.name,
    this.lang = 'en',
    this.googleNews,
    this.outlets = const [],
    this.regions = const {},
  });

  final String code;
  final String name;
  final String lang;

  /// hl / gl / ceid for Google News' public feeds (the fallback for any
  /// region, and the country's own Google News outlet).
  final Map<String, String>? googleNews;
  final List<NewsOutlet> outlets;
  final Map<String, NewsRegion> regions;

  /// Google News for the country (top + topic sections), when it has one.
  NewsOutlet? get googleOutlet {
    final g = googleNews;
    if (g == null) return null;
    String url(String path) => 'https://news.google.com/rss$path'
        '${path.contains('?') ? '&' : '?'}hl=${g['hl']}&gl=${g['gl']}'
        '&ceid=${g['ceid']}';
    String section(String topic) => url('/headlines/section/topic/$topic');
    return NewsOutlet(
      id: 'gnews-${code.toLowerCase()}',
      name: 'Google News',
      lang: lang,
      feeds: {
        'top': url(''),
        'world': section('WORLD'),
        'national': section('NATION'),
        'economy': section('BUSINESS'),
        'tech': section('TECHNOLOGY'),
        'science': section('SCIENCE'),
        'health': section('HEALTH'),
        'sports': section('SPORTS'),
        'entertainment': section('ENTERTAINMENT'),
      },
    );
  }

  /// A region with no outlet of its own (or as well): Google News' local
  /// feed for that place, by name.
  NewsOutlet? googleRegion(NewsRegion region) {
    final g = googleNews;
    if (g == null) return null;
    final place = Uri.encodeComponent(region.name);
    return NewsOutlet(
      id: 'gnews-${code.toLowerCase()}-${region.code.toLowerCase()}',
      name: 'Google News · ${region.name}',
      lang: lang,
      region: region.code,
      feeds: {
        'top': 'https://news.google.com/rss/headlines/section/geo/$place'
            '?hl=${g['hl']}&gl=${g['gl']}&ceid=${g['ceid']}',
      },
    );
  }

  static NewsCountry? fromJson(String code, Object? raw) {
    if (raw is! Map || raw['name'] is! String) return null;
    final regions = <String, NewsRegion>{};
    final rawRegions = raw['regions'];
    if (rawRegions is Map) {
      for (final e in rawRegions.entries) {
        final r = e.value;
        if (e.key is! String || r is! Map || r['name'] is! String) continue;
        final key = e.key as String;
        regions[key] = NewsRegion(
          code: key,
          name: r['name'] as String,
          outlets: [
            if (r['outlets'] is List)
              for (final o in r['outlets'] as List)
                if (NewsOutlet.fromJson(o, region: key) case final outlet?)
                  outlet
          ],
        );
      }
    }
    final g = raw['googleNews'];
    return NewsCountry(
      code: code,
      name: raw['name'] as String,
      lang: raw['lang'] is String ? raw['lang'] as String : 'en',
      googleNews: g is Map &&
              g['hl'] is String &&
              g['gl'] is String &&
              g['ceid'] is String
          ? {
              'hl': g['hl'] as String,
              'gl': g['gl'] as String,
              'ceid': g['ceid'] as String
            }
          : null,
      outlets: [
        if (raw['outlets'] is List)
          for (final o in raw['outlets'] as List)
            if (NewsOutlet.fromJson(o) case final outlet?) outlet
      ],
      regions: regions,
    );
  }
}

/// Every country's outlets: the bundled list (assets/news/news-feeds.json)
/// with docs/news-feeds.json from the site merged over it (a country there
/// replaces the bundled one: feeds get fixed without a release).
class NewsBank {
  const NewsBank(this.countries);

  static String get remoteUrl =>
      B2BPanel.site('news-feeds.json', 'https://vespertv.app/news-feeds.json');
  static const assetPath = 'assets/news/news-feeds.json';

  final Map<String, NewsCountry> countries;

  static const empty = NewsBank({});

  static NewsBank? parse(String? json) {
    if (json == null || json.isEmpty) return null;
    try {
      final root = jsonDecode(json);
      if (root is! Map || root['countries'] is! Map) return null;
      final out = <String, NewsCountry>{};
      for (final e in (root['countries'] as Map).entries) {
        if (e.key is! String) continue;
        final c = NewsCountry.fromJson(e.key as String, e.value);
        if (c != null) out[e.key as String] = c;
      }
      return NewsBank(out);
    } catch (_) {
      return null;
    }
  }

  /// [over]'s countries replace this one's.
  NewsBank merge(NewsBank? over) =>
      over == null ? this : NewsBank({...countries, ...over.countries});

  /// Downloads the site's list; the raw JSON when it parses.
  static Future<String?> fetch() async {
    try {
      final r = await http
          .get(Uri.parse(remoteUrl))
          .timeout(const Duration(seconds: 10));
      if (r.statusCode != 200) return null;
      final body = utf8.decode(r.bodyBytes);
      return parse(body) == null ? null : body;
    } catch (_) {
      return null;
    }
  }

  /// The country the viewer reads: their pick, else the device's, else US.
  NewsCountry? countryFor(String? picked, String? deviceCountry) =>
      countries[picked] ??
      countries[deviceCountry?.toUpperCase()] ??
      countries['US'] ??
      countries.values.firstOrNull;
}
