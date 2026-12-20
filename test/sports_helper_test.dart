import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nox_iptv/models/sports.dart';
import 'package:nox_iptv/services/espn_backoff.dart';
import 'package:nox_iptv/services/sports_helper.dart';
import 'package:nox_iptv/services/sports_service.dart';

/// The Sports helper add-on (2026-12-03): with a VPN that ESPN refuses, the
/// viewer leaves the add-on out of the VPN and Sports Trak's score requests
/// go through it; everything else stays VesperTV's own.
void main() {
  late List<Uri> direct;
  late List<Uri> viaHelper;
  late http.Response Function(Uri) helperReply;
  late http.Response Function(Uri) directReply;
  late http.Client client;

  setUp(() {
    direct = [];
    viaHelper = [];
    helperReply = (_) => http.Response('{"events":[]}', 200);
    directReply = (_) => http.Response('{"events":[]}', 200);
    SportsHelper.debugSupported = true;
    SportsHelper.debugInstalled = true;
    SportsHelper.debugFetch = (url) async {
      viaHelper.add(url);
      return helperReply(url);
    };
    client = SportsHelperClient(MockClient((request) async {
      direct.add(request.url);
      return directReply(request.url);
    }));
  });

  tearDown(() {
    SportsHelper.debugSupported = null;
    SportsHelper.debugInstalled = false;
    SportsHelper.debugFetch = null;
    SportsHelper.lastViaHelper = false;
  });

  final espn = Uri.parse(
      'https://site.api.espn.com/apis/site/v2/sports/hockey/nhl/scoreboard');

  test('installed: the score sites go through the helper, nothing else does',
      () async {
    final r = await client.get(espn);
    expect(r.statusCode, 200);
    expect(r.body, '{"events":[]}');
    expect(viaHelper, [espn]);
    expect(direct, isEmpty);
    expect(SportsHelper.lastViaHelper, isTrue);

    final db = Uri.parse(
        'https://www.thesportsdb.com/api/v1/json/123/eventsday.php?d=2026-12-03');
    await client.get(db);
    expect(viaHelper.last, db);

    // Logos, other hosts, plain http: VesperTV's own connection.
    for (final other in [
      Uri.parse('https://a.espncdn.com/i/teamlogos/nhl/500/tor.png'),
      Uri.parse('https://example.com/x'),
      Uri.parse('http://site.api.espn.com/apis/x'),
    ]) {
      await client.get(other);
    }
    expect(direct.length, 3);
    expect(viaHelper.length, 2);
    expect(SportsHelper.lastViaHelper, isFalse);
  });

  test('not installed (or not Android): straight from VesperTV', () async {
    SportsHelper.debugInstalled = false;
    await client.get(espn);
    expect(direct, [espn]);
    expect(viaHelper, isEmpty);

    SportsHelper.debugInstalled = true;
    SportsHelper.debugSupported = false;
    await client.get(espn);
    expect(viaHelper, isEmpty);
  });

  test('the helper failing = VesperTV asks the site itself', () async {
    SportsHelper.debugFetch = (url) async => throw StateError('gone');
    final r = await client.get(espn);
    expect(r.statusCode, 200);
    expect(direct, [espn]);
    expect(SportsHelper.lastViaHelper, isFalse);
  });

  test("a 429's Retry-After comes through the helper too", () async {
    helperReply =
        (_) => http.Response('', 429, headers: {'retry-after': '120'});
    final r = await client.get(espn);
    expect(r.statusCode, 429);
    expect(r.headers['retry-after'], '120');
  });

  group('what Sports Trak says when ESPN refuses', () {
    final nhl = sportsLeagueById('nhl')!;
    final day = DateTime(2026, 12, 3);

    test('through the helper: leave the helper out of the VPN', () async {
      helperReply = (_) => http.Response('Access Denied', 403);
      final service = SportsService.forTesting(client, backoff: EspnBackoff());
      await service.gamesForDay([nhl], day);
      expect(service.lastError, contains('VPN helper too'));
      expect(service.lastRefused, isTrue);
    });

    test('Android without the helper: offer it', () async {
      SportsHelper.debugInstalled = false;
      directReply = (_) => http.Response('Access Denied', 403);
      final service = SportsService.forTesting(client, backoff: EspnBackoff());
      await service.gamesForDay([nhl], day);
      expect(service.lastError, contains('add the VPN helper'));
      expect(service.lastRefused, isTrue);
    });

    test('elsewhere: another server or no VPN', () async {
      SportsHelper.debugSupported = false;
      directReply = (_) => http.Response('Access Denied', 403);
      final service = SportsService.forTesting(client, backoff: EspnBackoff());
      await service.gamesForDay([nhl], day);
      expect(service.lastError, contains('turn the VPN off.'));
      expect(service.lastError, isNot(contains('VPN helper')));
    });
  });

  test('a 429 (slow down) is not a refusal; a good answer clears it',
      () async {
    final nhl = sportsLeagueById('nhl')!;
    directReply = (_) => http.Response('', 429, headers: {'retry-after': '5'});
    SportsHelper.debugInstalled = false;
    final service = SportsService.forTesting(client, backoff: EspnBackoff());
    await service.gamesForDay([nhl], DateTime(2026, 12, 3));
    expect(service.lastRefused, isFalse);
  });
}
