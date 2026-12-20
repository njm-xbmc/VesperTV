// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../utils/refined_finish.dart';
import '../../widgets/baked_backdrop.dart';

/// The first-setup walkthrough's motion (owner, 2026-12-11: "transitions
/// between pages and maybe some effects ... a little more 2026"): a dark
/// evening sky behind the pages, a page that arrives with a slide, staggered
/// lines and one light sweep, a hero moment on the first page and a burst of
/// stars on the last.
///
/// Rules (CLAUDE.md §10, weak TV boxes):
/// - Nothing repeats. Every controller runs once per page (the sky 4.2 s, a
///   card 1-2.2 s) and rests; a page the app covers (the coach opens a real
///   screen) loses its tickers with the route ([TickerMode]).
/// - The sky's glow is baked once ([BakedBackdrop]); only a few dozen dots
///   are drawn while it moves, in their own RepaintBoundary.
/// - No BackdropFilter. Fades are per line, never a whole-page layer.
/// - Reduce motion ([MediaQuery.disableAnimationsOf]): no slide, no stars
///   moving, no sweep, no burst; the page only fades in, quickly.

/// Which way the page came from, read once by the card that arrives (the
/// host puts it above the page).
class WalkthroughMotion extends InheritedWidget {
  const WalkthroughMotion({
    super.key,
    required this.direction,
    required this.big,
    required super.child,
  });

  /// +1 = Next (the page comes in from the right), -1 = Back (from the
  /// left), 0 = the first page of a run.
  final int direction;

  /// A whole section was skipped: a bigger move.
  final bool big;

  static WalkthroughMotion? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<WalkthroughMotion>();

  /// Read once by a card when it is built; later changes concern the next
  /// card, not this one.
  @override
  bool updateShouldNotify(WalkthroughMotion old) => false;
}

/// The colour of the stars and glints: the viewer's colour, a little whiter.
Color walkthroughGlint(BuildContext context) =>
    Color.lerp(Theme.of(context).colorScheme.primary, Colors.white, 0.3)!;

// ---------------------------------------------------------------------------
// The sky
// ---------------------------------------------------------------------------

class _Star {
  const _Star(this.x, this.y, this.size, this.phase, this.cycles, this.depth,
      this.sparkle);
  final double x, y, size, phase, cycles, depth;
  final bool sparkle;
}

final List<_Star> _stars = () {
  final r = math.Random(26);
  return [
    for (var i = 0; i < 34; i++)
      _Star(
        r.nextDouble(),
        r.nextDouble() * 0.92,
        0.7 + r.nextDouble() * 1.1,
        r.nextDouble(),
        2 + r.nextDouble() * 3,
        0.4 + r.nextDouble() * 0.6,
        i % 9 == 0,
      ),
  ];
}();

/// A dark evening sky behind the walkthrough: a soft glow, a few gold stars
/// that twinkle for a few seconds after each page change and then rest, and a
/// shooting star when a new section starts.
class WalkthroughSky extends StatefulWidget {
  const WalkthroughSky({
    super.key,
    required this.serial,
    required this.direction,
    required this.shooting,
  });

  /// Changes with every page: the sky wakes up again.
  final int serial;
  final int direction;

  /// A shooting star crosses on this page change.
  final bool shooting;

  @override
  State<WalkthroughSky> createState() => _WalkthroughSkyState();
}

class _WalkthroughSkyState extends State<WalkthroughSky>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 4200))
    ..addListener(_step);

  /// The stars repaint about 30 times a second, not every frame: a
  /// full-screen layer at 60 fps is what the live styles avoid on weak
  /// boxes (Homatics, §10). The value moves in 1/126 steps (4.2 s x 30),
  /// so a 60 Hz ticker changes it every other frame.
  static const int _steps = 126;
  final ValueNotifier<double> _frame = ValueNotifier<double>(0);
  void _step() => _frame.value = (_c.value * _steps).ceil() / _steps;
  bool _reduce = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = MediaQuery.disableAnimationsOf(context);
    if (_reduce) {
      _c.value = 1;
    } else if (!_started) {
      _started = true;
      _c.forward();
    }
  }

  @override
  void didUpdateWidget(WalkthroughSky old) {
    super.didUpdateWidget(old);
    if (widget.serial != old.serial && !_reduce) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final glint = walkthroughGlint(context);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Colors.black),
            // Painted once into a small image (§10 (19)).
            BakedBackdrop(layers: [
              BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.35),
                  radius: 0.85,
                  colors: [
                    primary.withValues(alpha: 0.10),
                    primary.withValues(alpha: 0.0),
                  ],
                ),
              ),
              BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, 1.25),
                  radius: 0.9,
                  colors: [
                    primary.withValues(alpha: 0.13),
                    primary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ]),
            RepaintBoundary(
              child: CustomPaint(
                painter: _SkyPainter(
                  t: _frame,
                  color: glint,
                  direction: widget.direction,
                  shooting: widget.shooting,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({
    required this.t,
    required this.color,
    required this.direction,
    required this.shooting,
  }) : super(repaint: t);

  final ValueListenable<double> t;
  final Color color;
  final int direction;
  final bool shooting;

  final Paint _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    // Twinkle fades out: at the end every star rests at its base light.
    final calm = 1 - v;
    final drift = direction *
        26 *
        (1 - Curves.easeOutCubic.transform(math.min(1.0, v * 3)));
    for (final s in _stars) {
      final base = 0.28 + 0.3 * s.depth;
      final a = (base +
              0.45 * calm * math.sin(2 * math.pi * (v * s.cycles + s.phase)))
          .clamp(0.0, 1.0);
      final p = Offset(s.x * size.width + drift * s.depth, s.y * size.height);
      _paint.color = color.withValues(alpha: a);
      if (s.sparkle) {
        _paint.strokeWidth = 1;
        final len = 2.6 + s.size * 2.2 * (0.8 + 0.2 * calm);
        canvas.drawLine(p - Offset(len, 0), p + Offset(len, 0), _paint);
        canvas.drawLine(p - Offset(0, len), p + Offset(0, len), _paint);
      }
      canvas.drawCircle(p, s.size, _paint);
    }
    if (shooting && v < 0.28) _shootingStar(canvas, size, v / 0.28);
  }

  void _shootingStar(Canvas canvas, Size size, double p) {
    final back = direction < 0;
    final start = Offset(size.width * (back ? 0.2 : 0.85), size.height * 0.1);
    final travel = Offset(size.width * (back ? 0.4 : -0.4), size.height * 0.28);
    final head = start + travel * Curves.easeIn.transform(p);
    final fade = p < 0.8 ? 1.0 : (1 - p) / 0.2;
    const tail = 9;
    final step = Offset(-travel.dx, -travel.dy) / travel.distance * 11;
    _paint
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6;
    for (var i = 0; i < tail; i++) {
      final a = (1 - i / tail) * 0.8 * fade;
      _paint.color =
          Color.lerp(color, Colors.white, 1 - i / tail)!.withValues(alpha: a);
      canvas.drawLine(
          head + step * i.toDouble(), head + step * (i + 1).toDouble(), _paint);
    }
    _paint.strokeCap = StrokeCap.butt;
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.color != color ||
      old.direction != direction ||
      old.shooting != shooting;
}

// ---------------------------------------------------------------------------
// The page's own motion
// ---------------------------------------------------------------------------

/// A line of a card arriving: it fades in and rises a few pixels.
class WalkthroughReveal extends StatelessWidget {
  const WalkthroughReveal({
    super.key,
    required this.animation,
    required this.rise,
    required this.child,
  });

  final Animation<double> animation;
  final double rise;
  final Widget child;

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: animation,
        child: rise == 0
            ? child
            : AnimatedBuilder(
                animation: animation,
                child: child,
                builder: (context, child) => Transform.translate(
                    offset: Offset(0, rise * (1 - animation.value)),
                    child: child),
              ),
      );
}

/// One light running once along the card's gold edge.
class WalkthroughEdgeSweep extends CustomPainter {
  WalkthroughEdgeSweep({
    required this.progress,
    required this.color,
    required this.radius,
    required this.reverse,
    this.width = 2.4,
    this.glow = 0,
  }) : super(repaint: progress);

  /// 0..1 while the light travels; nothing is drawn outside that.
  final Animation<double> progress;
  final Color color;
  final double radius;
  final bool reverse;

  /// The light's line width.
  final double width;

  /// A soft blur of this radius under the line (0 = none): the game cards'
  /// light runs over their gold ring and needs it to show.
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final v = progress.value;
    if (v <= 0 || v >= 1) return;
    final rect = Offset.zero & size;
    final turn = 2 * math.pi * v * (reverse ? -1 : 1);
    final fade = v < 0.15 ? v / 0.15 : (v > 0.8 ? (1 - v) / 0.2 : 1.0);
    final clear = color.withValues(alpha: 0);
    final shader = SweepGradient(
      colors: [
        clear,
        clear,
        color.withValues(alpha: 0.95 * fade),
        clear,
        clear,
      ],
      stops: const [0, 0.4, 0.5, 0.6, 1],
      transform: GradientRotation(turn),
    ).createShader(rect);
    final edge =
        RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(radius));
    if (glow > 0) {
      canvas.drawRRect(
          edge,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width * 2.5
            ..shader = shader
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, glow));
    }
    canvas.drawRRect(
        edge,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..shader = shader);
  }

  @override
  bool shouldRepaint(WalkthroughEdgeSweep old) =>
      old.color != color ||
      old.radius != radius ||
      old.reverse != reverse ||
      old.width != width ||
      old.glow != glow;
}

/// The glow, ring and sparkles round the first page's logo.
class WalkthroughHeroPainter extends CustomPainter {
  WalkthroughHeroPainter({required this.progress, required this.color})
      : super(repaint: progress);

  /// 0..1 over the hero's own time.
  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final v = progress.value;
    if (v <= 0 || v >= 1) return;
    final c = size.center(Offset.zero);
    final glow = math.sin(math.pi * math.min(1.0, v * 1.15));
    canvas.drawCircle(
      c,
      86,
      Paint()
        ..shader = RadialGradient(colors: [
          color.withValues(alpha: 0.34 * glow),
          color.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: c, radius: 86)),
    );
    final ringT = Curves.easeOutCubic.transform(((v - 0.1) / 0.7).clamp(0, 1));
    if (ringT > 0 && ringT < 1) {
      canvas.drawCircle(
        c,
        34 + 70 * ringT,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color.withValues(alpha: 0.6 * (1 - ringT)),
      );
    }
    final p = Paint()..strokeWidth = 1.4;
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / 5 + 0.4;
      final r = 52 + 16 * ((i * 7) % 3);
      final local = ((v - 0.15 - i * 0.07) / 0.5).clamp(0.0, 1.0);
      if (local <= 0 || local >= 1) continue;
      final a = math.sin(math.pi * local);
      final at = c + Offset(math.cos(angle), math.sin(angle)) * r.toDouble();
      final len = 3 + 5 * a;
      p.color = Color.lerp(color, Colors.white, 0.5)!.withValues(alpha: a);
      canvas.drawLine(at - Offset(len, 0), at + Offset(len, 0), p);
      canvas.drawLine(at - Offset(0, len), at + Offset(0, len), p);
      canvas.drawCircle(at, 1.3, p);
    }
  }

  @override
  bool shouldRepaint(WalkthroughHeroPainter old) => old.color != color;
}

class _Spark {
  const _Spark(
      this.angle, this.speed, this.life, this.size, this.white, this.cross);
  final double angle, speed, life, size;
  final bool white, cross;
}

final List<_Spark> _sparks = () {
  final r = math.Random(5);
  return [
    for (var i = 0; i < 40; i++)
      _Spark(
        r.nextDouble() * 2 * math.pi,
        150 + r.nextDouble() * 280,
        1.1 + r.nextDouble() * 0.9,
        1.4 + r.nextDouble() * 2.2,
        i % 3 == 0,
        i % 5 == 0,
      ),
  ];
}();

/// A one-shot burst of gold stars (the last page).
class WalkthroughBurstPainter extends CustomPainter {
  WalkthroughBurstPainter({
    required this.seconds,
    required this.color,
    required this.origin,
  }) : super(repaint: seconds);

  /// Seconds since the burst began (negative before it).
  final Animation<double> seconds;
  final Color color;

  /// Where it starts, as a fraction of the size.
  final Alignment origin;

  final Paint _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final s = seconds.value;
    if (s <= 0) return;
    final o = origin.alongSize(size);
    for (final k in _sparks) {
      if (s >= k.life) continue;
      final dir = Offset(math.cos(k.angle), math.sin(k.angle));
      // Fast out, then slowing, then falling a little.
      final travel = k.speed * (1 - math.exp(-3 * s)) / 3;
      final p = o + dir * travel + Offset(0, 120 * s * s);
      final life = s / k.life;
      final a = math.pow(1 - life, 1.4).toDouble() *
          (0.65 + 0.35 * math.sin(s * 22 + k.angle * 5));
      _paint.color =
          (k.white ? Colors.white : color).withValues(alpha: a.clamp(0.0, 1.0));
      if (k.cross) {
        final len = k.size * 2.6;
        _paint.strokeWidth = 1.2;
        canvas.drawLine(p - Offset(len, 0), p + Offset(len, 0), _paint);
        canvas.drawLine(p - Offset(0, len), p + Offset(0, len), _paint);
      }
      canvas.drawCircle(p, k.size * (1 - 0.5 * life), _paint);
    }
  }

  @override
  bool shouldRepaint(WalkthroughBurstPainter old) =>
      old.color != color || old.origin != origin;
}

/// A gentle gold glow behind the button the remote is on.
class WalkthroughFocusGlow extends StatefulWidget {
  const WalkthroughFocusGlow({super.key, required this.child});
  final Widget child;

  @override
  State<WalkthroughFocusGlow> createState() => _WalkthroughFocusGlowState();
}

class _WalkthroughFocusGlowState extends State<WalkthroughFocusGlow> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (f) {
        if (f != _focused) setState(() => _focused = f);
      },
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          // Apple TV draws no blur: a sharp ring there (GlassBlur).
          boxShadow: GlassBlur.shadows([
            BoxShadow(
              color: color.withValues(alpha: _focused ? 0.42 : 0),
              blurRadius: _focused ? 18 : 0,
              spreadRadius: _focused ? 1 : 0,
            ),
          ]),
        ),
        child: widget.child,
      ),
    );
  }
}
