// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nox_iptv/models/stream_drm.dart';
import 'package:nox_iptv/services/m3u_parser.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_dns.dart';
import 'package:nox_iptv/services/playlist_user_agent.dart';
import 'package:nox_iptv/widgets/player_controls.dart';
import 'package:video_player_hdr/video_player_hdr.dart';

/// DASH channels whose link has no `.mpd` (Reddit, moto g(60), 1.0.76+1298,
/// "ESPN (CLARO TV+)", ClearKey #KODIPROP, LOG-SWFYNR): opened as a file,
/// no reader took it, and the sniff called the manifest a web page ("your
/// source sent a message ... debrid account").
void main() {
  const mpd = '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<!-- generated -->\n'
      '<MPD xmlns="urn:mpeg:dash:schema:mpd:2011" type="dynamic">';

  group('a DASH manifest is sniffed as dash', () {
    final client = MockClient((req) async => switch (req.url.path) {
          '/live' => http.Response(mpd, 200,
              headers: {'content-type': 'application/xml'}),
          '/bare' => http.Response('<MPD type="static"><Period>', 200),
          '/typed' => http.Response('<x/>', 200,
              headers: {'content-type': 'application/dash+xml'}),
          '/page' => http.Response(
              '<!doctype html><html><head><title>Blocked</title>', 200,
              headers: {'content-type': 'text/html'}),
          _ => http.Response('<?xml version="1.0"?><error>no</error>', 200),
        });
    Future<String?> kind(String path) async =>
        (await sniffStream('https://cdn.example$path', client: client))?.kind;

    test('with an XML declaration and a comment', () async {
      expect(await kind('/live'), 'dash');
    });
    test('bare <MPD', () async => expect(await kind('/bare'), 'dash'));
    test('application/dash+xml', () async {
      expect(await kind('/typed'), 'dash');
    });
    test('a web page stays html, other XML is not DASH', () async {
      expect(await kind('/page'), 'html');
      expect(await kind('/other'), isNot('dash'));
    });
    test('isDashManifest', () {
      expect(isDashManifest(mpd), isTrue);
      expect(isDashManifest('<mpd:MPD xmlns:mpd="x">'), isTrue);
      expect(isDashManifest('<MPDX>'), isFalse);
      expect(isDashManifest('<html><body>MPD</body>'), isFalse);
    });
  });

  test('the error path retries as DASH: the link then opens as DASH', () {
    const url = 'https://cdn.example/claro/espn?token=1';
    expect(streamController(url).formatHint, isNull);
    expect(retryAsDash(url, const StreamSniff('html')), isFalse);
    expect(streamController(url).formatHint, isNull);
    expect(retryAsDash(url, const StreamSniff('dash')), isTrue);
    expect(streamController(url).formatHint, VideoFormat.dash);
  });

  group('#KODIPROP manifest_type', () {
    Map<String, String> headersOf(String type) => M3uParser.parse('''
#EXTM3U
#EXTINF:-1 group-title="Sports",ESPN
#KODIPROP:inputstream.adaptive.manifest_type=$type
#KODIPROP:inputstream.adaptive.license_type=clearkey
#KODIPROP:inputstream.adaptive.license_key=00112233445566778899aabbccddeeff:ffeeddccbbaa99887766554433221100
https://cdn.example/claro/espn
''', playlistId: 'p').single.httpHeaders;

    test('mpd / dash / hls are read; others ignored', () {
      expect(StreamDrm.formatOf(headersOf('mpd')), 'dash');
      expect(StreamDrm.formatOf(headersOf('DASH')), 'dash');
      expect(StreamDrm.formatOf(headersOf('hls')), 'hls');
      expect(StreamDrm.formatOf(headersOf('ism')), isNull);
      // The DRM stays beside it.
      expect(StreamDrm.of(headersOf('mpd'))?.isClearKey, isTrue);
    });

    test('opens with that format from the start, never sent to a server', () {
      final c = streamController('https://cdn.example/claro/espn',
          httpHeaders: headersOf('mpd'));
      expect(c.formatHint, VideoFormat.dash);
      expect(c.httpHeaders.containsKey(StreamDrm.formatKey), isFalse);
      expect(c.httpHeaders.containsKey(StreamDrm.headerKey), isTrue);
      expect(
          streamController('https://cdn.example/x',
                  httpHeaders: headersOf('hls'))
              .formatHint,
          VideoFormat.hls);
      expect(StreamDrm.withoutDrm(headersOf('mpd')), isEmpty);
    });

    test('mpv / AetherEngine / probes never send it; the Android player does',
        () {
      // A manifest_type line without any DRM.
      final ch = M3uParser.parse('''
#EXTM3U
#EXTINF:-1,ESPN
#KODIPROP:inputstream.adaptive.manifest_type=mpd
#EXTVLCOPT:http-user-agent=Claro
https://cdn.example/claro/espn
''', playlistId: 'p').single;
      expect(StreamDrm.formatOf(ch.httpHeaders), 'dash');
      // openDesktopStream's headers (desktop_stream_setup), StreamOpenCheck,
      // the DNS relay, StreamProbe, the speed test, external players.
      final desktop = PlaylistUserAgent.instance.channelHeaders(ch);
      expect(desktop.containsKey(StreamDrm.formatKey), isFalse);
      expect(desktop['User-Agent'], 'Claro');
      // The Android player keeps it up to streamController, which strips it.
      final android = PlaylistDns.instance.streamHeaders(ch);
      expect(StreamDrm.formatOf(android), 'dash');
      final c = streamController(ch.url, httpHeaders: android);
      expect(c.formatHint, VideoFormat.dash);
      expect(c.httpHeaders.containsKey(StreamDrm.formatKey), isFalse);
      expect(c.httpHeaders['User-Agent'], 'Claro');
    });

    test('no manifest_type: no format header', () {
      final h = M3uParser.parse('''
#EXTM3U
#EXTINF:-1,Plain
http://host/live/u/p/1.ts
''', playlistId: 'p').single.httpHeaders;
      expect(h.containsKey(StreamDrm.formatKey), isFalse);
    });
  });

  test('a manifest is never "a message instead of the video"', () {
    const raw = 'Source error [ERROR_CODE_PARSING_CONTAINER_UNSUPPORTED]\n'
        '[SOURCE_REPLY:dash]';
    final text = friendlyPlaybackError(raw);
    expect(text, isNot(contains('message instead of the video')));
    expect(text, isNot(contains('debrid')));
  });
}
