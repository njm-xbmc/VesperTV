// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:collection';

/// One second of a player, for the phone's stream dashboard
/// ([StreamDashboard]). Rates in bits per second, times in ms.
class StreamSample {
  const StreamSample({
    required this.atMs,
    this.downloadBps,
    this.averageBps,
    this.needBps,
    this.needSource,
    this.declaredBps,
    this.bitsPerPixel,
    this.bufferedMs,
    this.bytes = 0,
    this.dropped,
    this.rebuffers,
    this.rebufferMs,
    this.reconnects,
    this.connections,
  });

  /// Wall clock (ms since the epoch: the phone draws times of day).
  final int atMs;

  /// Downloaded over the last 5 s, and what the stream plays at.
  final double? downloadBps;

  /// Downloaded over the last 30 s (the delivery figure: live TS comes in
  /// bursts, a few seconds say little).
  final double? averageBps;
  final double? needBps;

  /// Where [needBps] (the stream's bitrate) comes from: 'm' measured from
  /// media time, 'f' the file's size / length, 'd' the provider's declared.
  final String? needSource;

  /// The bitrate the provider declares (an HLS variant), when known.
  final double? declaredBps;

  /// [needBps] / (width x height x fps): how hard the picture is packed.
  final double? bitsPerPixel;
  final int? bufferedMs;

  /// Bytes that arrived since the sample before (0 = nothing came).
  final int bytes;

  /// The player's counters, since it opened.
  final int? dropped;
  final int? rebuffers;
  final int? rebufferMs;
  final int? reconnects;

  /// Read-ahead connections in use (Faster downloads), else null.
  final int? connections;

  Map<String, Object?> toJson() => {
        't': atMs,
        if (downloadBps != null) 'dl': downloadBps!.round(),
        if (averageBps != null) 'av': averageBps!.round(),
        if (needBps != null) 'nd': needBps!.round(),
        if (needSource != null) 'ns': needSource,
        if (declaredBps != null) 'dc': declaredBps!.round(),
        if (bitsPerPixel != null)
          'bp': double.parse(bitsPerPixel!.toStringAsFixed(4)),
        if (bufferedMs != null) 'bf': bufferedMs,
        'b': bytes,
        if (dropped != null) 'dr': dropped,
        if (rebuffers != null) 'rb': rebuffers,
        if (rebufferMs != null) 'rbm': rebufferMs,
        if (reconnects != null) 'rc': reconnects,
        if (connections != null) 'cn': connections,
      };
}

/// What happened, for the timeline's marks.
enum StreamEventKind {
  /// A new channel / file on this player.
  channel,

  /// The picture stopped to buffer.
  rebuffer,

  /// The player reopened a dropped connection.
  reconnect,

  /// The server switched sources inside the stream (TsSplice) / its clock
  /// jumped.
  splice,
  jump,

  /// The picture stuck while it played (LiveFreezeGuard).
  freeze,

  /// The player restarted the stream over and over ([RESTART_LOOP]).
  restart,

  /// A source switch (Tuliprox / Dispatcharr / picked by hand).
  source,

  /// The picture changed (size, frame rate, codec, HDR).
  picture,
}

class StreamEvent {
  const StreamEvent(this.atMs, this.kind, this.text);
  final int atMs;
  final StreamEventKind kind;

  /// Shown on the phone: never an address or a login.
  final String text;

  Map<String, Object?> toJson() => {'t': atMs, 'k': kind.name, 'x': text};
}

/// The last [keep] of a player's seconds and its events, in memory only.
class StreamHistory {
  StreamHistory(
      {this.keep = const Duration(minutes: 60), this.maxEvents = 500});

  final Duration keep;
  final int maxEvents;

  final _samples = ListQueue<StreamSample>();
  final _events = ListQueue<StreamEvent>();

  int get sampleCount => _samples.length;
  int get eventCount => _events.length;

  void add(StreamSample s) {
    if (_samples.isNotEmpty && s.atMs <= _samples.last.atMs) return;
    _samples.add(s);
    final oldest = s.atMs - keep.inMilliseconds;
    while (_samples.isNotEmpty && _samples.first.atMs < oldest) {
      _samples.removeFirst();
    }
    while (_events.isNotEmpty && _events.first.atMs < oldest) {
      _events.removeFirst();
    }
  }

  void note(StreamEvent e) {
    _events.add(e);
    while (_events.length > maxEvents) {
      _events.removeFirst();
    }
  }

  void clear() {
    _samples.clear();
    _events.clear();
  }

  /// Samples / events after [sinceMs] (0 = all kept).
  List<StreamSample> samplesSince(int sinceMs) => [
        for (final s in _samples)
          if (s.atMs > sinceMs) s
      ];

  List<StreamEvent> eventsSince(int sinceMs) => [
        for (final e in _events)
          if (e.atMs > sinceMs) e
      ];

  /// The longest stretch in the last [window] with no bytes arriving, in
  /// ms (the "longest wait for data"): consecutive seconds with 0 bytes.
  int longestWaitMs({Duration window = const Duration(seconds: 60)}) {
    if (_samples.isEmpty) return 0;
    final from = _samples.last.atMs - window.inMilliseconds;
    var longest = 0, runStart = -1, prev = -1;
    for (final s in _samples) {
      if (s.atMs < from) {
        prev = s.atMs;
        continue;
      }
      if (s.bytes == 0) {
        if (runStart < 0) runStart = prev >= 0 ? prev : s.atMs;
        final run = s.atMs - runStart;
        if (run > longest) longest = run;
      } else {
        runStart = -1;
      }
      prev = s.atMs;
    }
    return longest;
  }
}
