// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../utils/deep_blue.dart';

/// Deep blue's night sky (utils/deep_blue.dart): the gradient and the golden
/// stars painted ONCE into an image (CLAUDE.md §10 rule 19: a full-screen
/// gradient drawn live costs the Homatics' GPU every frame), shown as is,
/// and [shootingStars] = now and then one streak in its own layer.
class DeepBlueBackdrop extends StatelessWidget {
  const DeepBlueBackdrop({super.key, this.shootingStars = true});

  final bool shootingStars;

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      const RepaintBoundary(child: _NightSky()),
      if (shootingStars) const RepaintBoundary(child: ShootingStars()),
    ]);
  }
}

class _NightSky extends StatefulWidget {
  const _NightSky();

  @override
  State<_NightSky> createState() => _NightSkyState();
}

class _NightSkyState extends State<_NightSky> {
  static final Map<String, ui.Image> _cache = {};
  ui.Image? _image;
  String? _key;

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  /// One image per size (a few sizes at most: the TV, a phone turned).
  static ui.Image _bake(Size size) {
    final key = '${size.width.round()}x${size.height.round()}';
    final cached = _cache[key];
    if (cached != null) return cached;
    // The logical size: the stars are a pixel or two, the gradient smooth.
    final w = size.width.ceil().clamp(8, 1920);
    final h = size.height.ceil().clamp(8, 1920);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(w / size.width, h / size.height);
    paintNightSky(canvas, size);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(w, h);
    picture.dispose();
    while (_cache.length >= 4) {
      _cache.remove(_cache.keys.first)?.dispose();
    }
    return _cache[key] = image;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = constraints.biggest;
      if (!size.isFinite || size.isEmpty) return const SizedBox.shrink();
      final key = '${size.width.round()}x${size.height.round()}';
      if (key != _key) {
        _key = key;
        _image?.dispose();
        _image = _bake(size).clone();
      }
      return RawImage(
        key: const ValueKey('deep-blue-sky'),
        image: _image,
        width: size.width,
        height: size.height,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.low,
      );
    });
  }
}

/// The night sky over [size]: navy edges, a deep sky blue where the light
/// is (upper left, where the tabs and groups are), golden stars and a few
/// four-point sparkles (the logo's star). The same stars every time.
@visibleForTesting
void paintNightSky(Canvas canvas, Size size) {
  final rect = Offset.zero & size;
  canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.45, -0.55),
          radius: 1.35,
          colors: [DeepBlue.sky, DeepBlue.night, DeepBlue.navy],
          stops: [0, 0.55, 1],
        ).createShader(rect));
  final random = math.Random(1760);
  final count = (size.width * size.height / 9000).round().clamp(20, 220);
  final dot = Paint();
  for (var i = 0; i < count; i++) {
    final p = Offset(
        random.nextDouble() * size.width, random.nextDouble() * size.height);
    final r = 0.45 + random.nextDouble() * 0.75;
    final white = random.nextDouble() < 0.2;
    final alpha = 0.3 + random.nextDouble() * 0.5;
    dot.color =
        (white ? DeepBlue.paleGold : DeepBlue.gold).withValues(alpha: alpha);
    canvas.drawCircle(p, r, dot);
  }
  // A few brighter golden sparkles with a soft glow.
  final glow = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
    ..color = DeepBlue.gold.withValues(alpha: 0.35);
  final ray = Paint()..color = DeepBlue.paleGold.withValues(alpha: 0.85);
  final sparkles = (count / 18).round().clamp(3, 12);
  for (var i = 0; i < sparkles; i++) {
    final c = Offset(random.nextDouble() * size.width,
        random.nextDouble() * size.height * 0.8);
    final s = 3.0 + random.nextDouble() * 3.0;
    canvas.drawCircle(c, s * 0.9, glow);
    final path = Path()
      ..moveTo(c.dx, c.dy - s)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + s, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + s)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - s, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - s)
      ..close();
    canvas.drawPath(path, ray);
  }
}

/// Now and then one shooting star: a gold-white streak for [duration],
/// [minGap]..[maxGap] apart. Nothing ticks between streaks (CLAUDE.md §10
/// rule 1: no repeating AnimationController): a Timer starts each one, and a
/// page covered (TickerMode off, another route on top) skips it.
class ShootingStars extends StatefulWidget {
  const ShootingStars({super.key});

  static const duration = Duration(milliseconds: 800);
  static const minGap = Duration(seconds: 10);
  static const maxGap = Duration(seconds: 20);

  @override
  State<ShootingStars> createState() => _ShootingStarsState();
}

class _ShootingStarsState extends State<ShootingStars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run =
      AnimationController(vsync: this, duration: ShootingStars.duration);
  final _random = math.Random();
  Timer? _next;
  _Streak? _streak;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void dispose() {
    _next?.cancel();
    _run.dispose();
    super.dispose();
  }

  void _schedule() {
    _next?.cancel();
    final span = ShootingStars.maxGap - ShootingStars.minGap;
    final wait = ShootingStars.minGap +
        Duration(milliseconds: _random.nextInt(span.inMilliseconds + 1));
    _next = Timer(wait, _fire);
  }

  void _fire() {
    if (!mounted) return;
    final shown = TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true);
    if (!shown) {
      _schedule();
      return;
    }
    // Starts in the upper part, heads down and to the left or right.
    final left = _random.nextBool();
    setState(() => _streak = _Streak(
        start: Offset(0.2 + _random.nextDouble() * 0.7,
            0.05 + _random.nextDouble() * 0.35),
        dx: (left ? -1 : 1) * (0.16 + _random.nextDouble() * 0.12),
        dy: 0.08 + _random.nextDouble() * 0.08));
    _run.forward(from: 0).whenCompleteOrCancel(() {
      if (!mounted) return;
      setState(() => _streak = null);
      _schedule();
    });
  }

  @override
  Widget build(BuildContext context) {
    final streak = _streak;
    if (streak == null) return const SizedBox.expand();
    return IgnorePointer(
      child: CustomPaint(
        key: const ValueKey('deep-blue-shooting-star'),
        size: Size.infinite,
        painter: _StreakPainter(streak, _run),
      ),
    );
  }
}

class _Streak {
  const _Streak({required this.start, required this.dx, required this.dy});

  /// Where it starts (share of the size) and how far it goes.
  final Offset start;
  final double dx;
  final double dy;
}

class _StreakPainter extends CustomPainter {
  _StreakPainter(this.streak, this.t) : super(repaint: t);

  final _Streak streak;
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final v = Curves.easeOutCubic.transform(t.value);
    final from =
        Offset(streak.start.dx * size.width, streak.start.dy * size.height);
    final travel = Offset(streak.dx * size.width, streak.dy * size.height);
    final head = from + travel * v;
    // The tail: up to a third of the way, fading out at the end.
    final tail = head - travel * (0.35 * (1 - v * 0.4));
    final fade = v < 0.75 ? 1.0 : (1 - (v - 0.75) / 0.25);
    if (fade <= 0) return;
    canvas.drawLine(
        tail,
        head,
        Paint()
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(tail, head, [
            DeepBlue.gold.withValues(alpha: 0),
            DeepBlue.paleGold.withValues(alpha: 0.9 * fade),
          ]));
    canvas.drawCircle(
        head,
        2.4,
        Paint()
          ..color = Colors.white.withValues(alpha: fade)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
  }

  @override
  bool shouldRepaint(_StreakPainter old) => old.streak != streak;
}
