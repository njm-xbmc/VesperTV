import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/stream_meter.dart';
import 'package:nox_iptv/utils/data_overlay_options.dart';
import 'package:nox_iptv/widgets/data_pool_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_hdr/video_player_hdr.dart';

/// A stream arriving at [mbps] for [seconds], one sample a second; the
/// buffer moves by [bufferStepMs] each second.
StreamMeter _feed(double mbps,
    {int seconds = 30,
    int bufferMs = 8000,
    int bufferStepMs = 0,
    bool playing = true,
    StreamMeter? into}) {
  final meter = into ?? StreamMeter();
  var bytes = 0, buffer = bufferMs;
  for (var t = 0; t <= seconds; t++) {
    meter.addBytes(t * 1000, bytes, bufferedMs: buffer, playing: playing);
    bytes += (mbps * 1e6 / 8).round();
    buffer += bufferStepMs;
  }
  return meter;
}

void main() {
  group('StreamMeter', () {
    test('download speed over the last 5 s and the data used', () {
      final meter = _feed(6);
      expect(meter.downloadBps()! / 1e6, closeTo(6, 0.01));
      expect(meter.totalBytes, 30 * 750000);
      expect(meter.spanMs, 30000);
    });

    test('nothing to say before two samples', () {
      final meter = StreamMeter()..addBytes(0, 1000);
      expect(meter.downloadBps(), isNull);
      expect(meter.mediaBps, isNull);
      expect(meter.totalBytes, 1000);
    });

    test('a counter that starts again (a new player) starts the meter again',
        () {
      final meter = _feed(6, seconds: 10)..addBytes(11000, 500);
      expect(meter.totalBytes, 500);
      expect(meter.downloadBps(), isNull);
    });

    test('a live stream that keeps up: what it needs = what arrives', () {
      final meter = _feed(6);
      expect(meter.mediaBps! / 1e6, closeTo(6, 0.01));
    });

    test('a slow provider: 4.5 Mbit/s for a 6 Mbit/s stream, buffer draining',
        () {
      // Each second 1 s played, the buffer lost 0.25 s: 0.75 s of stream
      // arrived in 4.5 Mbit.
      final meter = _feed(4.5, bufferMs: 40000, bufferStepMs: -250);
      expect(meter.mediaBps! / 1e6, closeTo(6, 0.01));
      expect(meter.downloadBps()! / 1e6, closeTo(4.5, 0.01));
      final reading = StreamReading(
          averageBps: meter.downloadBps(seconds: 30),
          needBps: meter.mediaBps,
          meteredMs: meter.spanMs);
      expect(reading.slow, isTrue);
    });

    test('paused: no estimate of what the stream needs', () {
      final meter = _feed(6, playing: false);
      expect(meter.mediaBps, isNull);
      expect(meter.downloadBps(), isNotNull);
    });

    test('a dropped buffer (seek, reconnect) is left out', () {
      final meter = _feed(6, seconds: 15);
      // The buffer drops from 8 s to 0 in one step while 750 KB arrived.
      meter.addBytes(16000, 15 * 750000 + 750000, bufferedMs: 0, playing: true);
      expect(meter.mediaBps! / 1e6, closeTo(6, 0.01));
    });

    test('mpv read speed adds up to the data used', () {
      final meter = StreamMeter();
      for (var t = 0; t <= 10; t++) {
        meter.addSpeed(t * 1000, 1e6, bufferedMs: 10000, playing: true);
      }
      expect(meter.totalBytes, 10000000);
      expect(meter.downloadBps()! / 1e6, closeTo(8, 0.01));
    });

    test('a long gap in mpv samples is not counted as downloaded', () {
      final meter = StreamMeter()
        ..addSpeed(0, 1e6)
        ..addSpeed(60000, 1e6);
      expect(meter.totalBytes, 3000000);
    });
  });

  group('StreamReading.slow', () {
    test('waits for 20 s of samples', () {
      const r = StreamReading(averageBps: 4e6, needBps: 6e6, meteredMs: 15000);
      expect(r.slow, isFalse);
    });

    test('never while the player rests on a full buffer', () {
      const r = StreamReading(
          averageBps: 0, needBps: 6e6, meteredMs: 60000, idle: true);
      expect(r.slow, isFalse);
    });

    test('a little under what the stream needs is not slow', () {
      const r =
          StreamReading(averageBps: 5.7e6, needBps: 6e6, meteredMs: 60000);
      expect(r.slow, isFalse);
    });
  });

  group('DataOverlayOptions', () {
    test('never chosen = the defaults; empty = nothing ticked', () {
      expect(
          DataOverlayOptions.parseItems(null), DataOverlayOptions.defaultItems);
      expect(DataOverlayOptions.parseItems(''), isEmpty);
    });

    test('unknown ids are dropped, the saved order is the overlay order', () {
      expect(DataOverlayOptions.parseItems('video,fps,download'),
          {DataOverlayOptions.video, DataOverlayOptions.download});
      expect(
          DataOverlayOptions.joinItems(
              {DataOverlayOptions.audio, DataOverlayOptions.download}),
          'download,audio');
    });

    test('sizes: 75 to 200 %, anything else = 100 %', () {
      expect(DataOverlayOptions.size(150), 150);
      expect(DataOverlayOptions.size(90), 100);
      expect(DataOverlayOptions.size(null), 100);
    });

    test('a corner or transparency from elsewhere falls back', () {
      expect(DataOverlayOptions.corner('middle'), DataOverlayOptions.topLeft);
      expect(DataOverlayOptions.transparency(33), 50);
      expect(DataOverlayOptions.transparency(100), 100);
    });
  });

  group("the player's Hide / Show overlay", () {
    test('hides it without turning the setting off; remembered', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      final prefs = AppPreferences(storage);
      await prefs.init();
      expect(prefs.dataOverlayVisible, isFalse, reason: 'off by default');
      prefs.setDataOverlay(true);
      expect(prefs.dataOverlayVisible, isTrue);
      prefs.toggleDataOverlayShown();
      expect(prefs.dataOverlay, isTrue, reason: 'the setting stays on');
      expect(prefs.dataOverlayVisible, isFalse);
      final again = AppPreferences(storage);
      await again.init();
      expect(again.dataOverlayShown, isFalse, reason: 'kept after a restart');
      again.toggleDataOverlayShown();
      expect(again.dataOverlayVisible, isTrue);
    });
  });

  group('readings', () {
    test('Android: a movie needs its file average; names the codecs', () {
      final meter = StreamMeter();
      const value =
          VideoPlayerHdrValue(duration: Duration(minutes: 50), isPlaying: true);
      AndroidDataPoolOverlay.read(meter, {'nowMs': 0, 'bytes': 0}, value,
          onDemand: true);
      final r = AndroidDataPoolOverlay.read(
          meter,
          {
            'nowMs': 5000,
            'bytes': 3000000,
            'bufferedMs': 36000,
            // 2.25 GB over 50 min = 6 Mbit/s.
            'fileSizeBytes': 2250000000,
            'loading': true,
            'width': 1920,
            'height': 1080,
            'frameRate': 25.0,
            'mime': 'video/hevc',
            'audioMime': 'audio/eac3',
            'audioCodecs': 'ec+3',
            'audioChannels': 6,
            'reconnects': 0,
            'loadErrors': 3,
          },
          value,
          onDemand: true);
      expect(r.needSource, StreamNeedSource.file);
      expect(r.needBps! / 1e6, closeTo(6, 0.001));
      expect(r.downloadBps! / 1e6, closeTo(4.8, 0.001));
      expect(r.idle, isFalse);
      expect(r.video, '1920×1080 · 25 fps · H.265');
      expect(r.audio, 'E-AC-3 Atmos · 5.1');
      expect(r.reconnects, 3);
      expect(r.bufferedMs, 36000);
    });

    test('Android: a live channel with a declared bitrate, between segments',
        () {
      final r = AndroidDataPoolOverlay.read(
          StreamMeter(),
          {'nowMs': 0, 'bytes': 0, 'bitrate': 8000000, 'loading': false},
          const VideoPlayerHdrValue(duration: Duration.zero));
      expect(r.needSource, StreamNeedSource.declared);
      // A live HLS player waits for the next segment: not "buffer full".
      expect(r.idle, isFalse);
    });

    test('Android: a movie resting on a full buffer', () {
      final r = AndroidDataPoolOverlay.read(
          StreamMeter(),
          {'nowMs': 0, 'bytes': 0, 'loading': false},
          const VideoPlayerHdrValue(duration: Duration(minutes: 90)),
          onDemand: true);
      expect(r.idle, isTrue);
    });

    test('mpv: the file average for a movie, the stream bitrate for live', () {
      final movie = DesktopDataPoolOverlay.read(
          StreamMeter(),
          {
            'cache-speed': '500000',
            'file-size': '2250000000',
            'duration': '3000',
            'demuxer-cache-idle': 'yes',
          },
          0,
          onDemand: true);
      expect(movie.needSource, StreamNeedSource.file);
      expect(movie.needBps! / 1e6, closeTo(6, 0.001));
      expect(movie.idle, isTrue);
      final live = DesktopDataPoolOverlay.read(
          StreamMeter(),
          {
            'video-bitrate': '5800000',
            'audio-bitrate': '192000',
            'demuxer-cache-duration': '4.5',
            'video-params/w': '1280',
            'video-params/h': '720',
            'container-fps': '50',
            'video-format': 'h264',
          },
          0);
      expect(live.needSource, StreamNeedSource.measured);
      expect(live.needBps, 5992000);
      expect(live.bufferedMs, 4500);
      expect(live.video, '1280×720 · 50 fps · H.264');
      expect(live.reconnects, isNull);
    });
  });

  group('DataPoolOverlayPanel', () {
    Widget panel(StreamReading reading, Set<String> items) => MaterialApp(
        home: Scaffold(
            body: DataPoolOverlayPanel(
                reading: reading, items: items, transparency: 50)));

    testWidgets('the ticked lines, in order; amber when the provider is slow',
        (tester) async {
      await tester.pumpWidget(panel(
          const StreamReading(
              downloadBps: 4.5e6,
              averageBps: 4.5e6,
              meteredMs: 60000,
              needBps: 6e6,
              needSource: StreamNeedSource.file,
              totalBytes: 1240000000,
              bufferedMs: 54000),
          DataOverlayOptions.defaultItems));
      expect(find.text('4.5 Mbps'), findsOneWidget);
      expect(find.text('6.0 Mbps (file average)'), findsOneWidget);
      expect(find.text('1.24 GB'), findsOneWidget);
      expect(find.text('54.0 s'), findsOneWidget);
      final speed = tester.widget<Text>(find.text('4.5 Mbps'));
      expect(speed.style!.color, Colors.amber.shade400);
      final labels = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data)
          .toList();
      expect(labels.indexOf('Download speed'),
          lessThan(labels.indexOf('Bitrate')));
      expect(labels.indexOf('Data used'), lessThan(labels.indexOf('Buffered')));
    });

    testWidgets('connections and a full buffer on the speed line',
        (tester) async {
      await tester.pumpWidget(panel(
          const StreamReading(downloadBps: 0, connections: 3, idle: true),
          {DataOverlayOptions.download}));
      expect(find.text('0 kbps · 3 connections · buffer full'), findsOneWidget);
    });

    testWidgets('Overlay size scales the text', (tester) async {
      await tester.pumpWidget(const MaterialApp(
          home: Scaffold(
              body: DataPoolOverlayPanel(
                  reading: StreamReading(downloadBps: 1e6),
                  items: {DataOverlayOptions.download},
                  transparency: 50,
                  size: 150))));
      // 14 points on a TV / computer-sized screen, x 1.5.
      expect(tester.widget<Text>(find.text('1.0 Mbps')).style!.fontSize, 21);
    });

    testWidgets('nothing ticked = nothing drawn', (tester) async {
      await tester
          .pumpWidget(panel(const StreamReading(downloadBps: 1e6), const {}));
      expect(find.byType(Table), findsNothing);
    });
  });
}
