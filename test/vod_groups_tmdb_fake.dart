import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// TMDB's watch providers for the fixture's titles (VodFixture): TMDB id ->
/// the US subscription services (TMDB provider id, name). Counts requests;
/// [refuseFirst] answers that many 429s first; [gate] holds every answer.
class FakeTmdb {
  FakeTmdb();

  Map<int, List<(int, String)>> flatrate = {
    101: [(8, 'Netflix'), (9, 'Amazon Prime Video')],
    102: [(1796, 'Netflix Standard with Ads')],
    103: [(337, 'Disney Plus')],
    104: [(582, 'Paramount+ Amazon Channel')],
    105: [],
    107: [(337, 'Disney Plus')],
    108: [(1855, 'Starz Apple TV Channel')],
    109: [],
    201: [(1899, 'HBO Max')],
    202: [(1899, 'Max')],
    203: [],
  };

  /// Rent offers (only 101 has one).
  Map<int, List<(int, String)>> rent = {
    101: [(2, 'Apple TV')],
  };

  /// TMDB's search answers by query (the cleaned title): its results, as
  /// /search/movie or /search/tv gives them. None = no results.
  Map<String, List<Map<String, Object?>>> search = {};

  final requests = <String>[];
  int refuseFirst = 0;

  /// TMDB id -> how many more times its request fails with a 500.
  final Map<int, int> errors = {};
  Completer<void>? gate;
  void Function(String path)? onRequest;

  late final http.Client client = MockClient((r) async {
    final path = r.url.path;
    requests.add(path);
    onRequest?.call(path);
    await gate?.future;
    if (refuseFirst > 0) {
      refuseFirst--;
      return http.Response('{}', 429, headers: {'retry-after': '3'});
    }
    if (RegExp(r'/3/search/(movie|tv)$').hasMatch(path)) {
      return http.Response(
          jsonEncode({
            'page': 1,
            'results': search[r.url.queryParameters['query']] ?? const [],
          }),
          200);
    }
    final m = RegExp(r'/3/(movie|tv)/(\d+)/watch/providers$').firstMatch(path);
    if (m == null) return http.Response('{}', 404);
    final id = int.parse(m.group(2)!);
    if ((errors[id] ?? 0) > 0) {
      errors[id] = errors[id]! - 1;
      return http.Response('{}', 500);
    }
    final list = flatrate[id];
    if (list == null) return http.Response('{"status_code":34}', 404);
    List<Map<String, Object?>> rows(List<(int, String)> l) => [
          for (final (pid, name) in l)
            {'provider_id': pid, 'provider_name': name}
        ];
    return http.Response(
        jsonEncode({
          'id': id,
          'results': {
            'US': {
              'link': 'https://www.themoviedb.org/movie/$id/watch',
              if (list.isNotEmpty) 'flatrate': rows(list),
              if (rent[id] case final r?) 'rent': rows(r),
            },
            'FR': {
              'flatrate': [
                {'provider_id': 381, 'provider_name': 'Canal+'}
              ]
            },
          }
        }),
        200);
  });
}

/// A clock the sort's waits move forward (no real waiting in tests).
class FakeClock {
  DateTime now = DateTime(2026, 12, 18, 12);
  final sleeps = <Duration>[];
  DateTime call() => now;
  Future<void> sleep(Duration d) async {
    sleeps.add(d);
    now = now.add(d);
  }
}
