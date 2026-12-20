// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// How many outlets of the feed bank give a clean reader view: for N national
// outlets (round-robin over the countries), the newest story of the top feed
// is fetched like the app does and run through extractArticle.
//   dart run tool/news_reader_sample.dart [N]
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:nox_iptv/services/news/news_reader_extract.dart';
import 'package:nox_iptv/services/news/news_story.dart';

const ua = 'Mozilla/5.0 (compatible; VesperTV news reader)';

Future<void> main(List<String> args) async {
  final n = args.isEmpty ? 20 : int.parse(args.first);
  final bank =
      jsonDecode(File('assets/news/news-feeds.json').readAsStringSync())
          as Map<String, dynamic>;
  final countries = (bank['countries'] as Map<String, dynamic>);
  final queues = [
    for (final c in countries.entries)
      [
        for (final o in (c.value['outlets'] as List))
          if (!(o['id'] as String).startsWith('gnews'))
            (c.key, o['name'] as String, o['feeds']['top'] as String)
      ]
  ];
  final picks = <(String, String, String)>[];
  for (var i = 0; picks.length < n; i++) {
    var any = false;
    for (final q in queues) {
      if (i < q.length && picks.length < n) {
        picks.add(q[i]);
        any = true;
      }
    }
    if (!any) break;
  }
  var clean = 0;
  for (final (country, name, feed) in picks) {
    String verdict;
    try {
      final f = await http.get(Uri.parse(feed),
          headers: {'User-Agent': ua}).timeout(const Duration(seconds: 10));
      final stories = NewsFeedParser.parse(
          utf8.decode(f.bodyBytes, allowMalformed: true),
          outletId: name);
      final link =
          stories.where((s) => s.link.startsWith('http')).firstOrNull?.link;
      if (link == null) {
        verdict = 'no story link';
      } else {
        final r = await http.get(Uri.parse(link), headers: {
          'User-Agent': ua,
          'Accept': 'text/html,application/xhtml+xml'
        }).timeout(const Duration(seconds: 8));
        final type = r.headers['content-type'] ?? '';
        if (r.statusCode != 200) {
          verdict = 'HTTP ${r.statusCode}';
        } else if (!type.contains('html')) {
          verdict = 'not html ($type)';
        } else {
          final res = extractArticle(
              utf8.decode(r.bodyBytes, allowMalformed: true), link);
          if (res.article != null) {
            clean++;
            final a = res.article!;
            verdict =
                'CLEAN ${a.textLength} chars, ${a.blocks.where((b) => b.kind == ReaderBlockKind.image).length} img';
          } else {
            verdict = 'fallback: ${res.failure!.name}';
          }
        }
      }
    } catch (e) {
      verdict = 'error ${e.runtimeType}';
    }
    stdout.writeln('$country  $name: $verdict');
  }
  stdout.writeln('$clean / ${picks.length} clean');
}
