import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nox_iptv/services/sports_helper.dart';
import 'package:nox_iptv/widgets/vpn_helper_prompt.dart';

/// The VPN helper (2026-12-19, was the Sports helper): owner, "make it more
/// obvious for users to install when the connection gets refused ... V-Musik
/// would need a similar helper". Version 2 also does V-Musik's lookups; the
/// song's audio pieces stay on VesperTV's own connection.
void main() {
  tearDown(() {
    SportsHelper.debugSupported = null;
    SportsHelper.debugInstalled = false;
    SportsHelper.debugVersion = 0;
    SportsHelper.debugMusicFetch = null;
    SportsHelper.lastViaHelper = false;
    SportsHelper.lastMusicViaHelper = false;
  });

  group('what a refusal needs', () {
    setUp(() => SportsHelper.debugSupported = true);

    test('no helper: add it with a VPN on, the old message without one', () {
      expect(VpnHelper.needFor(VpnHelperFor.scores, vpnOn: true),
          VpnHelperNeed.install);
      expect(VpnHelper.needFor(VpnHelperFor.music, vpnOn: true),
          VpnHelperNeed.install);
      expect(VpnHelper.needFor(VpnHelperFor.scores, vpnOn: false),
          VpnHelperNeed.none);
    });

    test('installed and still refused: leave it out of the VPN', () {
      SportsHelper.debugInstalled = true;
      SportsHelper.debugVersion = 2;
      SportsHelper.lastViaHelper = true;
      expect(VpnHelper.needFor(VpnHelperFor.scores, vpnOn: false),
          VpnHelperNeed.leaveOut,
          reason: 'the request went through the helper and was refused');
      SportsHelper.lastViaHelper = false;
      expect(VpnHelper.needFor(VpnHelperFor.scores, vpnOn: true),
          VpnHelperNeed.leaveOut);
      expect(VpnHelper.needFor(VpnHelperFor.scores, vpnOn: false),
          VpnHelperNeed.none);
    });

    test('a version 1 helper: scores yes, V-Musik asks for the update', () {
      SportsHelper.debugInstalled = true;
      SportsHelper.debugVersion = 1;
      expect(VpnHelper.needFor(VpnHelperFor.music, vpnOn: true),
          VpnHelperNeed.update);
      expect(VpnHelper.needFor(VpnHelperFor.scores, vpnOn: true),
          VpnHelperNeed.leaveOut);
    });

    test('not Android: never', () {
      SportsHelper.debugSupported = false;
      expect(VpnHelper.needFor(VpnHelperFor.music, vpnOn: true),
          VpnHelperNeed.none);
    });

    test('every need has its text and button', () {
      for (final need in [
        VpnHelperNeed.install,
        VpnHelperNeed.update,
        VpnHelperNeed.leaveOut
      ]) {
        for (final what in VpnHelperFor.values) {
          expect(VpnHelper.message(what, need), isNotEmpty);
        }
        expect(VpnHelper.action(need), isNotEmpty);
      }
      expect(VpnHelper.message(VpnHelperFor.music, VpnHelperNeed.install),
          isNot(contains('YouTube')),
          reason: 'never the service name in these texts');
    });
  });

  group("V-Musik's lookups", () {
    late List<String> direct;
    late List<(String, String, String)> viaHelper;
    late http.Client client;

    setUp(() {
      direct = [];
      viaHelper = [];
      SportsHelper.debugSupported = true;
      SportsHelper.debugInstalled = true;
      SportsHelper.debugVersion = 2;
      SportsHelper.debugMusicFetch = (request, body) async {
        viaHelper
            .add((request.method, request.url.toString(), utf8.decode(body)));
        return http.Response('{"ok":true}', 200);
      };
      client = VpnHelperMusicClient(MockClient((request) async {
        direct.add('${request.method} ${request.url} ${request.body}');
        return http.Response('direct', 200);
      }));
    });

    final player = Uri.parse(
        'https://www.youtube.com/youtubei/v1/player?prettyPrint=false');

    test(
        'the player API (a POST), the visitor id and the manifests go '
        'through the helper; the audio pieces never', () async {
      final r = await client.post(player, body: '{"videoId":"x"}');
      expect(r.body, '{"ok":true}');
      expect(viaHelper.single, ('POST', player.toString(), '{"videoId":"x"}'));
      expect(SportsHelper.lastMusicViaHelper, isTrue);
      await client.get(Uri.parse('https://www.youtube.com/sw.js_data?hl=en'));
      await client.get(Uri.parse(
          'https://manifest.googlevideo.com/api/manifest/hls_variant/x'));
      expect(viaHelper, hasLength(3));
      // Pieces, other paths and other hosts: VesperTV's own connection.
      await client.get(Uri.parse(
          'https://rr2---sn-abc.googlevideo.com/videoplayback?itag=234'));
      await client.get(Uri.parse('https://www.youtube.com/youtubei/v1/player'));
      await client
          .post(Uri.parse('https://www.youtube.com/youtubei/v1/browse'));
      expect(viaHelper, hasLength(3));
      expect(direct, hasLength(3));
    });

    test('a version 1 helper or none: straight from VesperTV', () async {
      SportsHelper.debugVersion = 1;
      await client.post(player, body: 'a');
      SportsHelper.debugInstalled = false;
      await client.post(player, body: 'b');
      expect(viaHelper, isEmpty);
      expect(direct, ['POST $player a', 'POST $player b']);
      expect(SportsHelper.lastMusicViaHelper, isFalse);
    });

    test('the helper failing: asked directly, with the same body', () async {
      SportsHelper.debugMusicFetch = (_, __) async => throw StateError('gone');
      final r = await client.post(player,
          headers: {'x-goog-visitor-id': 'v'}, body: '{"videoId":"y"}');
      expect(r.body, 'direct');
      expect(direct, ['POST $player {"videoId":"y"}']);
      expect(SportsHelper.lastMusicViaHelper, isFalse);
    });
  });
}
