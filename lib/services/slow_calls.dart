// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

/// Names the Dart work behind a `MainStall:` (claude/stall-diag,
/// 2026-12-19). The owner's Homatics (LOG-FZA7RM) stalled 0.7-0.8 s about
/// once a minute while idle with `jobs=[]`: no named [PerfDiagnostics.task]
/// ran, so nothing said what held the UI thread.
///
/// The app's zone ([AppLog.capture]) times every callback it runs: timers,
/// microtasks, future and stream callbacks, platform messages, frame
/// callbacks. One that ran [slowMs] or more on its own (time in slow
/// callbacks it ran itself is theirs) is noted: a timer by where it was
/// made (its first app frame), anything else by the closure's name. The
/// `MainStall:` line lists the slowest of its window (`slow=[...]`); a stall
/// with none of them was outside Dart callbacks (a GC, the engine).
///
/// Diagnostics only: the callbacks run exactly as before, in the same zone.
class SlowCalls {
  SlowCalls._();

  /// A callback this long, on its own, is noted.
  static const slowMs = 250;

  /// Notes kept per window (the line shows the slowest 4).
  static const _keep = 24;

  static final Stopwatch _clock = Stopwatch()..start();
  static final List<(String, int)> _window = [];

  /// Time spent in noted (slow) callbacks run inside the callback running
  /// now, per nesting level.
  static final List<int> _inner = [];

  /// Where the callback running now was registered (an async function, a
  /// `.then`, a timer: its zone registration), and whether it is a timer's.
  static StackTrace? _origin;
  static bool _timer = false;

  // The timing, without a closure per callback (they run thousands of
  // times a second): [_begin] before, [_end] after.

  @pragma('vm:prefer-inline')
  static int _begin() {
    _inner.add(0);
    return _clock.elapsedMicroseconds;
  }

  static void _end(Object fn, int start, bool returned) {
    final ms = (_clock.elapsedMicroseconds - start) ~/ 1000;
    final inner = _inner.removeLast();
    final own = ms - inner;
    final slow = own >= slowMs;
    if (slow) _note(fn, own, returned);
    if (_inner.isNotEmpty) _inner.last += slow ? ms : inner;
  }

  static void _note(Object fn, int ms, bool returned) {
    if (_window.length >= _keep) {
      // Keep the slowest.
      var low = 0;
      for (var i = 1; i < _window.length; i++) {
        if (_window[i].$2 < _window[low].$2) low = i;
      }
      if (_window[low].$2 >= ms) return;
      _window.removeAt(low);
    }
    String label;
    try {
      final origin = _origin;
      label = origin != null
          ? '${_timer ? 'timer' : 'async'} ${originOf(origin)}'
          : nameOf(fn);
      if (!returned) label = '$label (threw)';
    } catch (_) {
      label = '?';
    }
    _window.add((label, ms));
  }

  /// The window's slow callbacks, slowest first (`label Nms`), and a new
  /// window.
  static List<String> take({int max = 4}) {
    final all = List.of(_window)..sort((a, b) => b.$2.compareTo(a.$2));
    _window.clear();
    return [for (final (l, ms) in all.take(max)) '$l ${ms}ms'];
  }

  /// The first frame of the app's own code in [stack] (not this file, the
  /// log or the diagnostics): `file.dart:line Class.method`.
  static String originOf(StackTrace stack) {
    final frames = stack.toString().split('\n');
    final frame =
        RegExp(r'#\d+\s+(.+?) \((package:nox_iptv/[^)]+|[^)]*/test/[^)]+)\)');
    for (final line in frames) {
      final m = frame.firstMatch(line);
      if (m == null) continue;
      final where = m.group(2)!;
      if (where.contains('slow_calls.dart') ||
          where.contains('app_log.dart') ||
          where.contains('perf_diagnostics.dart')) {
        continue;
      }
      final file = where.split('/').last.replaceFirst(RegExp(r'(:\d+)+$'), '');
      final lineNo = RegExp(r':(\d+)(?::\d+)?$').firstMatch(where)?.group(1);
      return '$file${lineNo == null ? '' : ':$lineNo'} '
          '${m.group(1)!.replaceAll('<anonymous closure>', '<closure>')}';
    }
    return 'outside the app';
  }

  /// A closure's name as Dart prints it (`Closure: () => void from Function
  /// 'X':` -> `X`), else its type, short.
  static String nameOf(Object fn) {
    final s = fn.toString();
    final m = RegExp(r"from Function '([^']+)'").firstMatch(s);
    final name = m?.group(1) ?? s.replaceFirst('Closure: ', '');
    return 'call ${name.length > 80 ? name.substring(0, 80) : name}';
  }

  /// The zone hooks [AppLog.capture] adds.
  static R run<R>(Zone self, ZoneDelegate parent, Zone zone, R Function() f) {
    final start = _begin();
    var ok = false;
    try {
      final r = parent.run(zone, f);
      ok = true;
      return r;
    } finally {
      _end(f, start, ok);
    }
  }

  static R runUnary<R, T>(
      Zone self, ZoneDelegate parent, Zone zone, R Function(T) f, T arg) {
    final start = _begin();
    var ok = false;
    try {
      final r = parent.runUnary(zone, f, arg);
      ok = true;
      return r;
    } finally {
      _end(f, start, ok);
    }
  }

  static R runBinary<R, T1, T2>(Zone self, ZoneDelegate parent, Zone zone,
      R Function(T1, T2) f, T1 a, T2 b) {
    final start = _begin();
    var ok = false;
    try {
      final r = parent.runBinary(zone, f, a, b);
      ok = true;
      return r;
    } finally {
      _end(f, start, ok);
    }
  }

  // Registration: where a callback comes from. A stack per registration
  // costs (AOT on the PC: 1.7 us per async function call against 0.05 us
  // plain; futures register thousands a second during a catalog load or a
  // scroll), so registrations are only followed for [armTime] after a stall
  // was seen ([arm]): the next one is named. Timers always (rare).

  /// How long registrations are followed after a stall. The owner's box
  /// stalled about once a minute: 2 minutes reach the next one.
  static const armTime = Duration(minutes: 2);
  static int _armedUntilUs = -1;

  /// A stall was seen: follow registrations for [armTime].
  static void arm() =>
      _armedUntilUs = _clock.elapsedMicroseconds + armTime.inMicroseconds;

  static bool get armed => _clock.elapsedMicroseconds < _armedUntilUs;

  /// Tests.
  static void debugDisarm() => _armedUntilUs = -1;

  static ZoneCallback<R> registerCallback<R>(
      Zone self, ZoneDelegate parent, Zone zone, R Function() f) {
    if (!armed) return parent.registerCallback(zone, f);
    final origin = StackTrace.current;
    return parent.registerCallback(zone, () {
      final outer = _origin;
      _origin = origin;
      try {
        return f();
      } finally {
        _origin = outer;
      }
    });
  }

  static ZoneUnaryCallback<R, T> registerUnaryCallback<R, T>(
      Zone self, ZoneDelegate parent, Zone zone, R Function(T) f) {
    if (!armed) return parent.registerUnaryCallback(zone, f);
    final origin = StackTrace.current;
    return parent.registerUnaryCallback(zone, (T a) {
      final outer = _origin;
      _origin = origin;
      try {
        return f(a);
      } finally {
        _origin = outer;
      }
    });
  }

  static ZoneBinaryCallback<R, T1, T2> registerBinaryCallback<R, T1, T2>(
      Zone self, ZoneDelegate parent, Zone zone, R Function(T1, T2) f) {
    if (!armed) return parent.registerBinaryCallback(zone, f);
    final origin = StackTrace.current;
    return parent.registerBinaryCallback(zone, (T1 a, T2 b) {
      final outer = _origin;
      _origin = origin;
      try {
        return f(a, b);
      } finally {
        _origin = outer;
      }
    });
  }

  /// A timer's callback is registered too (where it was made); this only
  /// says it's a timer's.
  static Timer createTimer(Zone self, ZoneDelegate parent, Zone zone,
      Duration duration, void Function() f) {
    final origin = StackTrace.current;
    return parent.createTimer(zone, duration, () {
      final outer = _timer, outerOrigin = _origin;
      _timer = true;
      _origin ??= origin;
      try {
        f();
      } finally {
        _timer = outer;
        _origin = outerOrigin;
      }
    });
  }

  static Timer createPeriodicTimer(Zone self, ZoneDelegate parent, Zone zone,
      Duration period, void Function(Timer) f) {
    final origin = StackTrace.current;
    return parent.createPeriodicTimer(zone, period, (t) {
      final outer = _timer, outerOrigin = _origin;
      _timer = true;
      _origin = origin;
      try {
        f(t);
      } finally {
        _timer = outer;
        _origin = outerOrigin;
      }
    });
  }
}
