/// Download speed, data downloaded and the bitrate a stream needs, for the
/// Data pool overlay (owner, 2026-11-29, after a viewer's provider sent a
/// 6 Mbit/s episode at 4.5: "download speed and data overlay so users can
/// see how much they are actually downloading ... the stream data request
/// and what the provider is giving").
///
/// Fed about once a second by the overlay: Android's StatsBridge counts the
/// network bytes ([addBytes]), mpv reports its read speed ([addSpeed]).
/// Pure Dart and no timers, so the numbers are tested without a player.
class StreamMeter {
  /// Samples older than this are dropped.
  static const keepMs = 70000;

  final _samples = <_Sample>[];

  /// Bytes counted from mpv's read speed (it has no byte counter).
  double _integrated = 0;

  /// Bytes downloaded since the stream opened: Android's counter, or mpv's
  /// read speed added up. Null before the first sample.
  int? get totalBytes => _samples.isEmpty ? null : _samples.last.bytes;

  void reset() {
    _samples.clear();
    _integrated = 0;
  }

  /// Android: [totalBytes] is the player's network byte counter (since it
  /// was created). [bufferedMs] / [playing] / [speed] let [mediaBps] work
  /// out how many bits one second of the stream takes.
  void addBytes(int nowMs, int totalBytes,
      {int? bufferedMs, bool playing = false, double speed = 1}) {
    if (_samples.isNotEmpty) {
      final last = _samples.last;
      if (totalBytes < last.bytes) {
        reset(); // a new player: its counter started again
      } else if (nowMs <= last.atMs) {
        return; // the same moment twice
      }
    }
    _samples
      ..add(_Sample(nowMs, totalBytes, bufferedMs, playing, speed))
      ..removeWhere((s) => s.atMs < nowMs - keepMs);
  }

  /// mpv: `cache-speed` (bytes per second over its last second).
  void addSpeed(int nowMs, double bytesPerSecond,
      {int? bufferedMs, bool playing = false, double speed = 1}) {
    if (_samples.isNotEmpty) {
      final dt = nowMs - _samples.last.atMs;
      if (dt <= 0) return;
      // A long gap (the app was in the background) isn't counted.
      _integrated += bytesPerSecond * (dt.clamp(0, 3000) / 1000);
    }
    addBytes(nowMs, _integrated.round(),
        bufferedMs: bufferedMs, playing: playing, speed: speed);
  }

  /// Bits per second downloaded over the last [seconds]; null until two
  /// samples at least a second apart.
  double? downloadBps({int seconds = 5}) {
    if (_samples.length < 2) return null;
    final last = _samples.last;
    var from = _samples.first;
    for (final s in _samples) {
      if (s.atMs > last.atMs - seconds * 1000) break;
      from = s;
    }
    if (identical(from, last)) from = _samples[_samples.length - 2];
    final ms = last.atMs - from.atMs;
    if (ms < 900) return null;
    return (last.bytes - from.bytes) * 8 * 1000 / ms;
  }

  /// How long the samples cover, in ms (the overlay's warning waits for 20 s).
  int get spanMs =>
      _samples.length < 2 ? 0 : _samples.last.atMs - _samples.first.atMs;

  /// The bitrate of the stream itself, measured: bits downloaded per second
  /// of picture that arrived (played while playing + what the buffer
  /// gained) over the last minute. For live MPEG-TS, which declares none.
  /// Null until 10 s of stream arrived while it played.
  double? get mediaBps {
    var bits = 0.0, mediaMs = 0.0;
    for (var i = 1; i < _samples.length; i++) {
      final a = _samples[i - 1], b = _samples[i];
      if (!a.playing || !b.playing) continue;
      final ba = a.bufferedMs, bb = b.bufferedMs;
      if (ba == null || bb == null) continue;
      final played = (b.atMs - a.atMs) * b.speed;
      final gained = (bb - ba).toDouble();
      // The buffer was dropped (a seek, a reconnect): that step says nothing.
      if (gained < -(played + 1000)) continue;
      bits += (b.bytes - a.bytes) * 8;
      mediaMs += played + gained;
    }
    if (mediaMs < 10000) return null;
    return bits * 1000 / mediaMs;
  }
}

class _Sample {
  const _Sample(
      this.atMs, this.bytes, this.bufferedMs, this.playing, this.speed);

  final int atMs;
  final int bytes;
  final int? bufferedMs;
  final bool playing;
  final double speed;
}

/// What the overlay's Bitrate line is based on.
enum StreamNeedSource { file, declared, measured }

/// One reading for the overlay, from either player.
class StreamReading {
  const StreamReading({
    this.downloadBps,
    this.averageBps,
    this.meteredMs = 0,
    this.totalBytes,
    this.needBps,
    this.needSource,
    this.idle = false,
    this.connections,
    this.bufferedMs,
    this.video,
    this.audio,
    this.dropped,
    this.reconnects,
    this.rebuffers,
    this.rebufferMs,
  });

  /// Last 5 s.
  final double? downloadBps;

  /// Last 30 s (the slow-download warning).
  final double? averageBps;

  /// How long the meter has been counting.
  final int meteredMs;
  final int? totalBytes;
  final double? needBps;
  final StreamNeedSource? needSource;

  /// The player stopped downloading on purpose (its buffer is full).
  final bool idle;

  /// Connections in use when the player downloads over several (Faster
  /// downloads), else null.
  final int? connections;
  final int? bufferedMs;

  /// "1920×1080 · 50 fps · H.264", null when not known.
  final String? video;
  final String? audio;
  final int? dropped;

  /// Android only: dropped connections the player reopened.
  final int? reconnects;

  /// Times the picture stopped to buffer on this channel / file, seek waits
  /// apart, and their total time (GitHub #32). Null = not counted.
  final int? rebuffers;
  final int? rebufferMs;

  /// The provider sends slower than the stream plays: amber Download.
  /// Waits for 20 s of samples; a full buffer (the player resting) never
  /// counts.
  bool get slow {
    final avg = averageBps, need = needBps;
    if (idle || avg == null || need == null || need <= 0) return false;
    return meteredMs >= 20000 && avg < need * 0.9;
  }
}
