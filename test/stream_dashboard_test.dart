import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/services/stream_dashboard/stream_compare.dart';
import 'package:nox_iptv/services/stream_dashboard/stream_dashboard.dart';
import 'package:nox_iptv/services/stream_dashboard/stream_history.dart';
import 'package:video_player_hdr/video_player_hdr.dart';

/// The stream dashboard on a phone (owner, 2026-12-19): a 60-minute ring
/// per player, filled only while a phone looks or the overlay is on, and a
/// LAN page behind a token.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StreamHistory', () {
    test('keeps the last hour, in order', () {
      final h = StreamHistory();
      for (var s = 0; s <= 3700; s++) {
        h.add(StreamSample(atMs: s * 1000, bytes: 1));
      }
      expect(h.sampleCount, 3601, reason: '60 min + the newest second');
      expect(h.samplesSince(3698000).map((s) => s.atMs), [3699000, 3700000]);
      h.add(const StreamSample(atMs: 3700000)); // the same moment again
      expect(h.sampleCount, 3601);
    });

    test('events past the hour go, and at most maxEvents are kept', () {
      final h = StreamHistory(maxEvents: 3);
      for (var i = 0; i < 5; i++) {
        h.note(StreamEvent(i * 1000, StreamEventKind.rebuffer, '$i'));
      }
      expect(h.eventsSince(0).map((e) => e.text), ['2', '3', '4']);
      h.add(const StreamSample(atMs: 3600 * 1000 + 3500));
      expect(h.eventsSince(-1).map((e) => e.text), ['4']);
    });

    test('longest wait for data: seconds in a row with nothing arriving', () {
      final h = StreamHistory();
      final bytes = [5, 5, 0, 0, 0, 5, 0, 5];
      for (var i = 0; i < bytes.length; i++) {
        h.add(StreamSample(atMs: 100000 + i * 1000, bytes: bytes[i]));
      }
      expect(h.longestWaitMs(), 3000);
      // Older than the window: not counted.
      expect(h.longestWaitMs(window: const Duration(seconds: 2)), 1000);
    });
  });

  group('StreamCompare', () {
    test('same channel across region tags on one side only, not two', () {
      final c = StreamCompare();
      c.sourceFor(
          channelName: 'UK: BBC News FHD', sourceKey: 'a', label: 'a', atMs: 1);
      c.sourceFor(
          channelName: 'BBC News HD', sourceKey: 'b', label: 'b', atMs: 2);
      expect(c.channels, hasLength(1));
      c.sourceFor(channelName: 'US: ESPN', sourceKey: 'c', label: 'c', atMs: 3);
      c.sourceFor(channelName: 'CA: ESPN', sourceKey: 'd', label: 'd', atMs: 4);
      expect(c.channels, hasLength(3));
    });

    test('at most 3 channels and 10 sources each, oldest go', () {
      final c = StreamCompare();
      for (var i = 0; i < 12; i++) {
        c.sourceFor(
            channelName: 'TSN 1', sourceKey: 's$i', label: 's$i', atMs: i);
      }
      expect(c.channels.single.sources, hasLength(10));
      expect(
          c.channels.single.sources.map((s) => s.label), isNot(contains('s0')));
      for (final n in ['TSN 2', 'TSN 3', 'TSN 4']) {
        c.sourceFor(channelName: n, sourceKey: n, label: n, atMs: 99);
      }
      expect(c.channels.map((c) => c.name), ['TSN 2', 'TSN 3', 'TSN 4']);
    });

    test('delivery = all downloaded / all needed, not a mean of bursts', () {
      final s = StreamCompare().sourceFor(
          channelName: 'TVA Sports', sourceKey: 'a', label: 'a', atMs: 0);
      // A bursty live stream: 0, 0, then 3x the bitrate.
      for (final dl in [0.0, 0.0, 15e6]) {
        s.add(atMs: 0, sinceMs: 1000, bitrate: 5e6, download: dl, bytes: 1);
      }
      expect(s.delivery, closeTo(1.0, 0.001));
    });

    test('a source sums only its own seconds; waits and counters', () {
      final c = StreamCompare();
      final s = c.sourceFor(
          channelName: 'TSN 1', sourceKey: 'a', label: 'a', atMs: 0);
      for (final (b, br) in [(5, 4e6), (0, 6e6), (0, 5e6), (5, 5e6)]) {
        s.add(
            atMs: 0,
            sinceMs: 1000,
            bitrate: br,
            download: 5e6,
            bytes: b,
            rebuffersBy: b == 0 ? 1 : 0);
      }
      expect(s.bitrateAvg, 5e6);
      expect(s.bitrateMin, 4e6);
      expect(s.bitrateMax, 6e6);
      expect(s.longestWaitMs, 2000);
      expect(s.rebuffers, 2);
      expect(s.playedMs, 4000);
      // A gap (dashboard closed) counts 5 s at most.
      s.add(atMs: 0, sinceMs: 600000, bytes: 1);
      expect(s.playedMs, 9000);
    });
  });

  group('collecting', () {
    final dash = StreamDashboard.instance;
    late VideoPlayerHdrController controller;
    late Map<String, Object?> stats;
    var t = 1000000;

    setUp(() async {
      await dash.debugReset();
      StreamDashboard.debugSupported = true;
      controller =
          VideoPlayerHdrController.networkUrl(Uri.parse('http://x/live.ts'));
      final ch = Channel(
          id: 'p::1',
          rawId: '1',
          playlistId: 'p',
          name: 'Sportsnet 4K',
          group: 'Sports',
          url: 'http://provider.example:8080/live/user/secret/1.ts');
      dash.mainPlayer = () => DashboardPlayer(
          key: 'main',
          channel: ch,
          controller: controller,
          playlistName: 'Home');
      dash.now = () => t;
      stats = {
        'nowMs': 0,
        'bytes': 0,
        'bufferedMs': 8000,
        'rebuffers': 0,
        'rebufferMs': 0,
        'reconnects': 0,
        'tsSplices': 0,
        'width': 1920,
        'height': 1080,
        'frameRate': 50.0,
        'mime': 'video/avc',
      };
      dash.readStats = (_) async => Map.of(stats);
    });

    tearDown(() async {
      StreamDashboard.debugSupported = null;
      await dash.debugReset();
    });

    Future<void> second({int bytes = 2500000}) async {
      t += 1000;
      stats['nowMs'] = (stats['nowMs'] as int) + 1000;
      stats['bytes'] = (stats['bytes'] as int) + bytes;
      await dash.tick();
    }

    test('nothing is read while no phone looks and the overlay is off',
        () async {
      await second();
      expect(dash.historyOf('main'), isNull);
    });

    test('counters become timeline marks; no address in anything shown',
        () async {
      dash.overlayOn = () => true;
      await second();
      await second();
      stats['rebuffers'] = 1;
      stats['rebufferMs'] = 1400;
      stats['reconnects'] = 1;
      stats['tsSplices'] = 2;
      await second(bytes: 0);
      stats['width'] = 3840;
      stats['height'] = 2160;
      await second();
      final h = dash.historyOf('main')!;
      final kinds = [for (final e in h.eventsSince(0)) e.kind];
      expect(kinds, [
        StreamEventKind.channel,
        StreamEventKind.rebuffer,
        StreamEventKind.reconnect,
        StreamEventKind.splice,
        StreamEventKind.picture,
      ]);
      expect(h.eventsSince(0)[1].text, '1.4 s');
      expect(h.sampleCount, 4);
      expect(h.samplesSince(0)[2].bytes, 0);
      final state = jsonEncode(dash.state('main', 0));
      expect(state, contains('Sportsnet 4K'));
      expect(state, contains('Home'));
      expect(state, contains('3840×2160'));
      expect(state, isNot(contains('provider.example')));
      expect(state, isNot(contains('secret')));
    });

    test('each second carries the bitrate, its source and bits per pixel',
        () async {
      dash.overlayOn = () => true;
      stats['bitrate'] = 8000000; // an HLS variant's declared bitrate
      for (var i = 0; i < 4; i++) {
        await second();
      }
      final json = dash.historyOf('main')!.samplesSince(0).last.toJson();
      expect(json['dc'], 8000000);
      // No media-time measure here: the declared bitrate is the one shown.
      expect(json['nd'], 8000000);
      expect(json['ns'], 'd');
      // 8 Mbit/s over 1920 x 1080 x 50 fps.
      expect(json['bp'], closeTo(8000000 / (1920 * 1080 * 50), 0.0001));
      final words = StreamDashboard.words();
      expect(words['bitrate'], 'Bitrate');
      expect(words['needs'], 'Bitrate', reason: 'the download chart too');
      expect(words['bpp'], 'Bits per pixel');
    });

    test('no declared fps: counted from the rendered frames, then bpp',
        () async {
      dash.overlayOn = () => true;
      stats.remove('frameRate');
      stats['bitrate'] = 6000000;
      stats['rendered'] = 0;
      controller.value = controller.value.copyWith(isPlaying: true);
      for (var i = 0; i < 8; i++) {
        stats['rendered'] = (stats['rendered'] as int) + (i.isEven ? 49 : 51);
        await second();
      }
      final json = jsonEncode(dash.state('main', 0));
      expect(json, contains('"fps":"50"'));
      final last = dash.historyOf('main')!.samplesSince(0).last.toJson();
      expect(last['bp'], closeTo(6000000 / (1920 * 1080 * 50), 0.0001));
    });

    test('paused: the frame counter standing still says nothing', () async {
      dash.overlayOn = () => true;
      stats.remove('frameRate');
      stats['rendered'] = 100;
      for (var i = 0; i < 4; i++) {
        await second();
      }
      final json = jsonEncode(dash.state('main', 0));
      expect(json, isNot(contains('"fps"')));
      final last = dash.historyOf('main')!.samplesSince(0).last.toJson();
      expect(last.containsKey('bp'), isFalse);
    });

    test('Compare: each source of the channel keeps its own numbers', () async {
      dash.overlayOn = () => true;
      stats['bitrate'] = 8000000;
      for (var i = 0; i < 3; i++) {
        await second();
      }
      // A Sources pick: another copy, another playlist.
      final copy = Channel(
          id: 'q::9',
          rawId: '9',
          playlistId: 'q',
          name: 'CA: Sportsnet FHD',
          group: 'Sports',
          url: 'http://other.example/live/u/p/9.ts');
      dash.mainPlayer = () => DashboardPlayer(
          key: 'main',
          channel: copy,
          controller: controller,
          playlistName: 'Work');
      dash.notePicked(copy, index: 1, quality: 'FHD');
      stats['bitrate'] = 4000000;
      stats['rebuffers'] = 2;
      stats['rebufferMs'] = 900;
      for (var i = 0; i < 2; i++) {
        await second();
      }
      // A Tuliprox switch inside the stream: a third source.
      dash.note(StreamEventKind.source, 'Provider B');
      stats['bitrate'] = 6000000;
      await second();
      final c = dash.compareOf('main')!;
      expect(c.channels, hasLength(1),
          reason: '"Sportsnet 4K" and "CA: Sportsnet FHD" are one channel');
      final json = dash.state('main', 0)['compare'] as List;
      final sources = (json.single as Map)['sources'] as List;
      expect([
        for (final s in sources) (s as Map)['label']
      ], [
        'Sportsnet 4K',
        'CA: Sportsnet FHD · Provider B',
        'CA: Sportsnet FHD',
      ], reason: 'highest average bitrate first');
      final playing = [for (final s in sources) (s as Map)['playing']];
      expect(playing, [false, true, false]);
      expect((sources[0] as Map)['brAvg'], 8000000);
      expect((sources[0] as Map)['playlist'], 'Home');
      expect((sources[0] as Map)['playedMs'], 3000);
      expect((sources[2] as Map)['playlist'], 'Work');
      // What tells the copies apart: group, else the order played.
      expect((sources[0] as Map)['group'], 'Sports');
      expect([for (final s in sources) (s as Map)['copy']], [1, 3, 2]);
      expect((sources[2] as Map)['picked'], 'Source 2 · FHD',
          reason: 'its row in Stream sources');
      expect((sources[0] as Map).containsKey('picked'), isFalse);
      final text = jsonEncode(json);
      expect(text, isNot(contains('example')));
      expect(text, isNot(contains('/live/')));
      await dash.stop();
      expect(dash.compareOf('main')?.channels ?? const [], isEmpty,
          reason: 'cleared with the dashboard');
    });

    test('note() adds a mark only while collecting', () async {
      dash.note(StreamEventKind.freeze, 'stuck');
      dash.overlayOn = () => true;
      await second();
      dash.note(StreamEventKind.freeze, 'stuck 3s');
      final events = dash.historyOf('main')!.eventsSince(0);
      expect(events.map((e) => e.kind),
          [StreamEventKind.channel, StreamEventKind.freeze]);
    });
  });

  group('the page on the Wi-Fi', () {
    final dash = StreamDashboard.instance;
    HttpOverrides? overrides;

    setUp(() async {
      // flutter_test answers every HttpClient request with a 400: a real
      // client for the TV's own server.
      overrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = overrides);
      await dash.debugReset();
      StreamDashboard.debugSupported = true;
    });

    tearDown(() async {
      StreamDashboard.debugSupported = null;
      await dash.debugReset();
    });

    Future<(int, String)> get(String path, {String? token}) async {
      final port = Uri.parse(dash.address!).port;
      final client = HttpClient();
      try {
        final req = await client.get('127.0.0.1', port, path);
        if (token != null) req.headers.set('x-dash-token', token);
        final res = await req.close();
        return (res.statusCode, await utf8.decodeStream(res));
      } finally {
        client.close(force: true);
      }
    }

    test('the page, then the state only with the token; Stop closes it',
        () async {
      await dash.start();
      expect(dash.running, isTrue);
      expect(dash.qrUrl, contains('/#${dash.token}'));
      expect(dash.token, hasLength(32));
      final (pageStatus, page) = await get('/');
      expect(pageStatus, 200);
      expect(page, contains('"title":"Stream dashboard"'));
      expect(page, isNot(contains('/*DASH_WORDS*/')));
      expect((await get('/api/state')).$1, 401);
      expect((await get('/api/state', token: 'wrong')).$1, 401);
      final (ok, body) = await get('/api/state?since=0', token: dash.token);
      expect(ok, 200);
      expect(jsonDecode(body), containsPair('players', isEmpty));
      expect(dash.watching, isTrue, reason: 'a phone asked');
      expect((await get('/api/other', token: dash.token)).$1, 404);
      await dash.stop();
      expect(dash.running, isFalse);
      expect(dash.qrUrl, isNull);
    });

    test('a word can never end the page script', () {
      final html = StreamDashboard.page(
          "<script>const W = /*DASH_WORDS*/{}; const L = /*DASH_LANG*/'en';</script>");
      expect(html, isNot(contains('/*DASH')));
      expect('</'.allMatches(html).length, 1,
          reason: 'only the real </script>');
    });
  });
}
