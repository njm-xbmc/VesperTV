// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import 'vesper_remote_parts.dart';

/// The touch pad's gestures, apart from any widget (owner: "some people
/// might like that", like the Siri Remote or Google TV's remote app).
///
/// A swiped step is decided, not sent: when the finger lifts or moves on
/// to the next [step], it goes out as one complete press (down + up
/// together, a D-pad tap). Only when the finger stays still [holdMs] on
/// a step does that arrow go DOWN, held until the lift (owner on 1338:
/// hold Right to full screen), with no tap before it. A key is never left
/// down during an ordinary swipe: on 1339 the TV's repeats of a swipe
/// still held moved the options row AND fired the player's Right. A tap =
/// OK, a long press = OK held. Times are milliseconds from any clock
/// ([tick] is called while a finger is down). Keys go out through [onKey]
/// as the D-pad's do.
class TouchPadGestures {
  TouchPadGestures({required this.onKey, this.onArrow, this.onHold});

  final void Function(RemotePadZone zone, bool down) onKey;

  /// An arrow (or OK) was sent: the pad flashes it, the phone buzzes.
  final void Function(RemotePadZone zone)? onArrow;

  /// An arrow (or OK) is now held: a light buzz.
  final void Function(RemotePadZone zone)? onHold;

  /// Movement under this is still a tap, or still "still".
  static const double slop = 12;

  /// Travel per arrow press.
  static const double step = 40;
  static const int longPressMs = 450;

  /// A step whose finger then stays this long is a held arrow.
  static const int holdMs = 300;

  Offset? _start;
  Offset _anchor = Offset.zero;
  int _downMs = 0;
  bool _moved = false;
  bool _holdingOk = false;

  /// The step decided and not sent yet, since when the finger is still on
  /// it, and where.
  RemotePadZone? _pending;
  int _stillMs = 0;
  Offset _stillAt = Offset.zero;

  /// The arrow held down (after [holdMs] still).
  RemotePadZone? _held;

  bool get active => _start != null;

  void down(Offset p, int ms) {
    _start = p;
    _anchor = p;
    _downMs = ms;
    _moved = false;
    _holdingOk = false;
    _pending = null;
    _held = null;
  }

  static RemotePadZone? _opposite(RemotePadZone z) => switch (z) {
        RemotePadZone.up => RemotePadZone.down,
        RemotePadZone.down => RemotePadZone.up,
        RemotePadZone.left => RemotePadZone.right,
        RemotePadZone.right => RemotePadZone.left,
        RemotePadZone.ok => null,
      };

  void move(Offset p, int ms) {
    final start = _start;
    if (start == null || _holdingOk) return;
    if (!_moved && (p - start).distance > slop) _moved = true;
    if (!_moved) return;
    // Still = within the slop of where it last settled.
    if ((p - _stillAt).distance > slop) {
      _stillAt = p;
      _stillMs = ms;
    }
    final d = p - _anchor;
    final horizontal = d.dx.abs() >= d.dy.abs();
    final along = horizontal ? d.dx : d.dy;
    final zone = horizontal
        ? (along > 0 ? RemotePadZone.right : RemotePadZone.left)
        : (along > 0 ? RemotePadZone.down : RemotePadZone.up);
    final held = _held;
    if (held != null) {
      // Held: the finger may drift; only a swipe back the other way lets go
      // and starts a step that way.
      if (zone == held) {
        _anchor = p;
        return;
      }
      if (zone != _opposite(held) || along.abs() < step) return;
      _held = null;
      onKey(held, false);
    } else if (along.abs() < (_pending == null ? slop * 2 : step)) {
      return;
    } else if (_pending != null) {
      _tap(_pending!);
    }
    _pending = zone;
    _stillAt = p;
    _stillMs = ms;
    _anchor = p;
  }

  /// Called every ~30 ms while a finger is down.
  void tick(int ms) {
    if (_start == null) return;
    if (!_moved && !_holdingOk && ms - _downMs >= longPressMs) {
      _holdingOk = true;
      onKey(RemotePadZone.ok, true);
      onArrow?.call(RemotePadZone.ok);
      onHold?.call(RemotePadZone.ok);
      return;
    }
    final pending = _pending;
    if (pending != null && ms - _stillMs >= holdMs) {
      _pending = null;
      _held = pending;
      onKey(pending, true);
      onArrow?.call(pending);
      onHold?.call(pending);
    }
  }

  void up(int ms) {
    if (_start == null) return;
    if (_holdingOk) {
      onKey(RemotePadZone.ok, false);
    } else if (_held != null) {
      onKey(_held!, false);
    } else if (_pending != null) {
      _tap(_pending!);
    } else if (!_moved) {
      _tap(RemotePadZone.ok);
    }
    _pending = null;
    _held = null;
    _start = null;
  }

  /// The finger left another way (a second finger, the system): whatever
  /// is down is let go, a step not sent yet is dropped.
  void cancel() {
    if (_start != null) {
      if (_holdingOk) onKey(RemotePadZone.ok, false);
      if (_held != null) onKey(_held!, false);
    }
    _pending = null;
    _held = null;
    _start = null;
  }

  void _tap(RemotePadZone zone) {
    onKey(zone, true);
    onKey(zone, false);
    onArrow?.call(zone);
  }
}

/// The touch pad: a square the size of the D-pad ([TouchPadGestures]).
class RemoteTouchPad extends StatefulWidget {
  const RemoteTouchPad({
    super.key,
    required this.size,
    required this.onDown,
    required this.onUp,
  });

  final double size;
  final void Function(RemotePadZone zone) onDown;
  final void Function(RemotePadZone zone) onUp;

  @override
  State<RemoteTouchPad> createState() => _RemoteTouchPadState();
}

class _RemoteTouchPadState extends State<RemoteTouchPad>
    with SingleTickerProviderStateMixin {
  final _clock = Stopwatch()..start();
  late final _gestures = TouchPadGestures(
    onKey: (zone, down) => down ? widget.onDown(zone) : widget.onUp(zone),
    onArrow: _flashOf,
    onHold: (_) => HapticFeedback.lightImpact(),
  );
  late final _flash = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 320));
  RemotePadZone? _shown;
  int? _pointer;
  Timer? _ticker;

  int get _ms => _clock.elapsedMilliseconds;

  void _flashOf(RemotePadZone zone) {
    zone == RemotePadZone.ok
        ? HapticFeedback.lightImpact()
        : HapticFeedback.selectionClick();
    setState(() => _shown = zone);
    _flash.forward(from: 0);
  }

  void _down(PointerDownEvent e) {
    if (_pointer != null) {
      // A second finger: let the first one go, send nothing more.
      _gestures.cancel();
      _stop();
      return;
    }
    _pointer = e.pointer;
    _gestures.down(e.localPosition, _ms);
    _ticker = Timer.periodic(
        const Duration(milliseconds: 30), (_) => _gestures.tick(_ms));
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer == _pointer) _gestures.move(e.localPosition, _ms);
  }

  void _up(PointerUpEvent e) {
    if (e.pointer != _pointer) return;
    _gestures.up(_ms);
    _stop();
  }

  void _cancel(PointerCancelEvent e) {
    if (e.pointer != _pointer) return;
    _gestures.cancel();
    _stop();
  }

  void _stop() {
    _ticker?.cancel();
    _ticker = null;
    _pointer = null;
  }

  @override
  void dispose() {
    _gestures.cancel();
    _ticker?.cancel();
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final shown = _shown;
    return Semantics(
      label: tr('Touch pad'),
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        onPointerMove: _move,
        onPointerUp: _up,
        onPointerCancel: _cancel,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: RemoteGlass(
            radius: 30,
            padding: EdgeInsets.zero,
            child: Stack(alignment: Alignment.center, children: [
              Text(tr('Swipe to move, tap for OK'),
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(fontSize: 11.5, color: Colors.white38)),
              if (shown != null)
                FadeTransition(
                  opacity: ReverseAnimation(_flash),
                  child: Align(
                    alignment: switch (shown) {
                      RemotePadZone.up => const Alignment(0, -0.72),
                      RemotePadZone.down => const Alignment(0, 0.72),
                      RemotePadZone.left => const Alignment(-0.72, 0),
                      RemotePadZone.right => const Alignment(0.72, 0),
                      RemotePadZone.ok => Alignment.center,
                    },
                    child: shown == RemotePadZone.ok
                        ? Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: accent.withValues(alpha: 0.28)),
                          )
                        : RotatedBox(
                            quarterTurns: switch (shown) {
                              RemotePadZone.right => 1,
                              RemotePadZone.down => 2,
                              RemotePadZone.left => 3,
                              _ => 0,
                            },
                            child: Icon(Icons.keyboard_arrow_up_rounded,
                                size: 44, color: accent),
                          ),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
