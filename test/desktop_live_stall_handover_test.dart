// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/services/desktop_live_recovery.dart';

/// GitHub #53 (LOG-HNMSEB, Mac): a live channel whose HLS first segment
/// never came stayed black for 553 s with no reconnect. media_kit sends
/// `buffering: true` once, when the file starts; the full screen taking the
/// preview's player (and handing it back) called `watch` again, which
/// cancelled the 25 s stall check, and nothing re-armed it.
void main() {
  final channel = Channel(
    id: 'p::npo1',
    rawId: 'npo1',
    playlistId: 'p',
    name: 'NPO 1',
    group: 'NL',
    url: 'http://example.invalid/live/u/p/1.ts',
  );

  Future<void> finish(DesktopLiveRecovery recovery, _FakePlayer player) async {
    recovery.stop();
    recovery.dispose();
    await player.close();
  }

  testWidgets('handed over while still opening: the stall still reconnects',
      (tester) async {
    final player = _FakePlayer(buffering: true);
    final recovery = DesktopLiveRecovery.of(player);
    // The preview opens it: the start event, then its watch.
    player.emitBuffering(true);
    await tester.pump();
    recovery.watch(channel);
    await tester.pump(const Duration(seconds: 1));
    // Full screen takes the same player (no new open, no new event).
    recovery.watch(channel);
    await tester.pump(const Duration(seconds: 24));
    expect(recovery.status.value, isNull);
    await tester.pump(const Duration(seconds: 2));
    expect(recovery.status.value, isNotNull,
        reason: 'still buffering 25 s after the hand-over = reconnect');
    await finish(recovery, player);
  });

  testWidgets('the start event before the watch: the stall still reconnects',
      (tester) async {
    final player = _FakePlayer(buffering: true);
    final recovery = DesktopLiveRecovery.of(player);
    player.emitBuffering(true);
    await tester.pump();
    recovery.watch(channel);
    await tester.pump(const Duration(seconds: 26));
    expect(recovery.status.value, isNotNull);
    await finish(recovery, player);
  });

  testWidgets('a playing channel handed over is left alone', (tester) async {
    final player = _FakePlayer(buffering: false);
    final recovery = DesktopLiveRecovery.of(player);
    recovery.watch(channel);
    await tester.pump(const Duration(seconds: 1));
    recovery.watch(channel);
    await tester.pump(const Duration(seconds: 30));
    expect(recovery.status.value, isNull);
    await finish(recovery, player);
  });

  testWidgets('buffering that ends after the hand-over: no reconnect',
      (tester) async {
    final player = _FakePlayer(buffering: true);
    final recovery = DesktopLiveRecovery.of(player);
    recovery.watch(channel);
    await tester.pump(const Duration(seconds: 5));
    player.emitBuffering(false);
    await tester.pump(const Duration(seconds: 30));
    expect(recovery.status.value, isNull);
    await finish(recovery, player);
  });

  testWidgets('stopped (a movie, catch-up): no stall check', (tester) async {
    final player = _FakePlayer(buffering: true);
    final recovery = DesktopLiveRecovery.of(player);
    recovery.stop();
    await tester.pump(const Duration(seconds: 30));
    expect(recovery.status.value, isNull);
    await finish(recovery, player);
  });
}

/// A player with the streams and state the recovery reads (a real one
/// needs libmpv).
class _FakePlayer implements Player {
  _FakePlayer({required bool buffering}) : _buffering = buffering;

  bool _buffering;
  final _bufferingEvents = StreamController<bool>.broadcast();
  late final _FakeStream _stream = _FakeStream(_bufferingEvents.stream);

  void emitBuffering(bool value) {
    _buffering = value;
    _bufferingEvents.add(value);
  }

  Future<void> close() => _bufferingEvents.close();

  @override
  PlayerStream get stream => _stream;

  @override
  PlayerState get state => _FakeState(buffering: _buffering);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeStream implements PlayerStream {
  _FakeStream(this.buffering);

  @override
  final Stream<bool> buffering;

  @override
  Stream<bool> get completed => const Stream<bool>.empty();

  @override
  Stream<String> get error => const Stream<String>.empty();

  @override
  Stream<Duration> get position => const Stream<Duration>.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeState implements PlayerState {
  _FakeState({required this.buffering});

  @override
  final bool buffering;

  @override
  bool get playing => true;

  @override
  bool get completed => false;

  @override
  Duration get position => Duration.zero;

  @override
  Duration get duration => Duration.zero;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
