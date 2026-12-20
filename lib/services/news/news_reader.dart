// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'news_reader_extract.dart';

export 'news_reader_extract.dart';

/// The reader view's fetch (owner, 2026-12-15: "Read the full story"): the
/// one story opened, on demand, never prefetched. Redirects followed, 8 s,
/// 3 MB at most, no cookies kept, nothing saved (only pictures go through
/// the image cache). The page's text is pulled out on a background isolate
/// ([extractArticle]); the publisher's scripts never run.
class NewsReader {
  static const timeout = Duration(seconds: 8);
  static const maxBytes = 3 * 1024 * 1024;
  static const userAgent = 'Mozilla/5.0 (compatible; VesperTV news reader)';

  /// Tests: the page without the network ((body, content type) or null).
  @visibleForTesting
  static Future<(String, String)?> Function(String url)? debugFetch;

  static Future<ReaderResult> read(String url) async {
    final page = await _get(url);
    if (page is ReaderFailure) return ReaderResult.failed(page);
    final (body, type) = page as (String, String);
    if (!type.contains('html') && !body.trimLeft().startsWith('<')) {
      return const ReaderResult.failed(ReaderFailure.notHtml);
    }
    final result = await compute(_extract, (body, url));
    debugPrint('News: reader ${Uri.tryParse(url)?.host}: '
        '${result.failure?.name ?? '${result.article!.textLength} chars'}');
    return result;
  }

  static ReaderResult _extract((String, String) page) =>
      extractArticle(page.$1, page.$2);

  /// (body, content type) or a [ReaderFailure].
  static Future<Object> _get(String url) async {
    final fake = debugFetch;
    if (fake != null) {
      final page = await fake(url);
      return page ?? ReaderFailure.fetch;
    }
    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(url))
        ..followRedirects = true
        ..maxRedirects = 5
        ..headers.addAll({
          'User-Agent': userAgent,
          'Accept': 'text/html,application/xhtml+xml',
        });
      final response = await client.send(request).timeout(timeout);
      if (response.statusCode != 200) return ReaderFailure.fetch;
      final type = response.headers['content-type'] ?? '';
      if (type.isNotEmpty && !type.contains('html')) {
        return ReaderFailure.notHtml;
      }
      final bytes = <int>[];
      final done = Completer<Object>();
      late StreamSubscription<List<int>> sub;
      final timer = Timer(timeout, () {
        if (!done.isCompleted) done.complete(ReaderFailure.timeout);
        sub.cancel();
      });
      sub = response.stream.listen((chunk) {
        bytes.addAll(chunk);
        if (bytes.length > maxBytes && !done.isCompleted) {
          done.complete(ReaderFailure.tooBig);
          sub.cancel();
        }
      }, onDone: () {
        if (!done.isCompleted) {
          done.complete((utf8.decode(bytes, allowMalformed: true), type));
        }
      }, onError: (_) {
        if (!done.isCompleted) done.complete(ReaderFailure.fetch);
      }, cancelOnError: true);
      final result = await done.future;
      timer.cancel();
      return result;
    } on TimeoutException {
      return ReaderFailure.timeout;
    } catch (_) {
      return ReaderFailure.fetch;
    } finally {
      client.close();
    }
  }
}
