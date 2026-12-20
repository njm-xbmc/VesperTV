// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/services/playlist_user_agent.dart';
import 'package:nox_iptv/services/tuliprox.dart';
import 'package:nox_iptv/services/tuliprox_session_id.dart';

/// X-TP-Session-Id (agreed with uzumaki, 2026-12-16): one UUID per launch,
/// only to Tuliprox servers.
void main() {
  setUp(TuliproxSession.debugReset);
  tearDown(TuliproxSession.debugReset);

  Channel ch(String url, {Map<String, String> headers = const {}}) => Channel(
      id: 'p::1',
      rawId: '1',
      playlistId: 'p',
      name: 'One',
      group: 'G',
      url: url,
      httpHeaders: headers);

  test('a UUID v4, the same all run', () {
    final id = TuliproxSession.id;
    expect(
        RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-'
                r'[0-9a-f]{12}$')
            .hasMatch(id),
        isTrue);
    expect(TuliproxSession.id, id);
    expect(TuliproxSession.short, id.substring(0, 8));
    // Two draws differ.
    expect(TuliproxSession.uuidV4(Random(1)),
        isNot(TuliproxSession.uuidV4(Random(2))));
  });

  test('only Tuliprox hosts get it', () {
    TuliproxSession.isTuliproxHost = (h) => h == 'tp.example';
    expect(TuliproxSession.headersFor('http://tp.example:8901/live/u/p/1.ts'),
        {TuliproxSession.header: TuliproxSession.id});
    expect(TuliproxSession.headersFor('http://other.example/live/u/p/1.ts'),
        isEmpty);
    expect(TuliproxSession.headersFor('https://image.tmdb.org/t/p/x.jpg'),
        isEmpty);
  });

  test('a reply with an X-Tuliprox-* header marks its host', () {
    const url = 'http://tp2.example/player_api.php';
    expect(TuliproxSession.isTuliprox(url), isFalse);
    TuliproxSession.noteTuliproxReply(url, {'content-type': 'x'});
    expect(TuliproxSession.isTuliprox(url), isFalse);
    TuliproxSession.noteTuliproxReply(
        url, {'x-tuliprox-player-api-path': '/api/v1'});
    expect(
        TuliproxSession.isTuliprox('http://tp2.example/live/a/b/2.ts'), isTrue);
  });

  test(
      "streams: Tuliprox channels carry it, others never; the channel's "
      'own header wins', () {
    TuliproxSession.isTuliproxHost = (h) => h == 'tp.example';
    final tp = PlaylistUserAgent.instance
        .channelHeaders(ch('http://tp.example/live/u/p/1.ts'));
    expect(tp[TuliproxSession.header], TuliproxSession.id);
    final other = PlaylistUserAgent.instance
        .channelHeaders(ch('http://provider.example/live/u/p/1.ts'));
    expect(other.containsKey(TuliproxSession.header), isFalse);
    final own = PlaylistUserAgent.instance.channelHeaders(ch(
        'http://tp.example/live/u/p/1.ts',
        headers: {'x-tp-session-id': 'mine'}));
    expect(own['x-tp-session-id'], 'mine');
    expect(own.containsKey(TuliproxSession.header), isFalse);
  });

  test('a background isolate takes the app id and the list host', () {
    TuliproxSession.isTuliproxHost = (h) => h == 'tp.example';
    final tp = TuliproxSession.forIsolate('http://tp.example/get.php?x=1');
    expect(tp.id, TuliproxSession.id);
    expect(tp.host, 'tp.example');
    expect(TuliproxSession.forIsolate('http://other.example/get.php').host,
        isNull);
    TuliproxSession.debugReset();
    TuliproxSession.adopt(tp);
    expect(TuliproxSession.isTuliprox('http://tp.example/get.php'), isTrue);
    expect(TuliproxSession.id, tp.id);
  });

  test('catch-up links name their channel, so leaving one releases it', () {
    const base = 'http://tp.example:8901/ui';
    final a = tuliproxChannelRef(base,
        'http://tp.example:8901/timeshift/ann/pw/60/2026-12-16:20-00/42.ts')!;
    expect((a.username, a.password, a.id), ('ann', 'pw', 42));
    final b = tuliproxChannelRef(base,
        'http://tp.example:8901/streaming/timeshift.php?username=ann&password=pw&stream=43&start=2026-12-16:20-00&duration=60')!;
    expect((b.username, b.id), ('ann', 43));
    expect(
        tuliproxChannelRef(
            base, 'http://other.example/timeshift/ann/pw/60/x/42.ts'),
        isNull);
  });
}
