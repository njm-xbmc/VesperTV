// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// The cold-start splash (owner, 2026-12-19: "doesn't reflect our new
/// premium feel. The stars are pixelated and the glowing V has a weird
/// background"): a night sky baked once at the screen's real resolution
/// (sharp stars, CLAUDE.md §10 rule 19), shooting stars, and the gold V cut
/// out of its tile (assets/splash/vesper_v.png, the adaptive icon's
/// foreground) with a soft halo, an entrance and now and then a light sweep
/// across it that ends on its star.
///
/// Everything ticks only while the splash is on screen: the widget goes
/// away with the splash and its controllers with it (rule 1).
class SplashScene extends StatefulWidget {
  const SplashScene({super.key, required this.below});

  /// The wordmark, greeting and status, under the V.
  final Widget below;

  static const asset = 'assets/splash/vesper_v.png';

  /// Where the V's four-point star sits in [asset] (share of its size).
  static const starAt = Offset(0.501, 0.262);

  @override
  State<SplashScene> createState() => _SplashSceneState();
}

class _SplashSceneState extends State<SplashScene>
    with TickerProviderStateMixin {
  /// The V comes in: fades up, grows and rises a little.
  late final AnimationController _intro = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..forward();

  /// One sweep of light across the V, then its star flares; then a rest.
  late final AnimationController _glint = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3600));

  /// The halo breathes, slowly.
  late final AnimationController _breath = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2800))
    ..repeat(reverse: true);

  Timer? _firstGlint;

  @override
  void initState() {
    super.initState();
    _firstGlint = Timer(const Duration(milliseconds: 900), () {
      if (mounted) _glint.repeat();
    });
  }

  @override
  void dispose() {
    _firstGlint?.cancel();
    _intro.dispose();
    _glint.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shortest = MediaQuery.sizeOf(context).shortestSide;
    final logo = (shortest * 0.30).clamp(120.0, 240.0);
    final intro = CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic);
    final textIn = CurvedAnimation(
        parent: _intro, curve: const Interval(0.45, 1, curve: Curves.easeOut));
    return Stack(fit: StackFit.expand, children: [
      const RepaintBoundary(child: _Sky()),
      const RepaintBoundary(child: _ShootingStars()),
      Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: Listenable.merge([_intro, _breath]),
              builder: (context, child) {
                final t = intro.value;
                return Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, 14 * (1 - t)),
                    child: Transform.scale(
                      scale: 0.86 + 0.14 * t,
                      child: SizedBox(
                        width: logo * 1.9,
                        height: logo * 1.35,
                        child: Stack(alignment: Alignment.center, children: [
                          // The halo: a soft gold light behind the V, no box.
                          CustomPaint(
                            size: Size(logo * 1.9, logo * 1.35),
                            painter: _HaloPainter(0.55 +
                                0.45 *
                                    Curves.easeInOut.transform(_breath.value)),
                          ),
                          child!,
                        ]),
                      ),
                    ),
                  ),
                );
              },
              child: _GlintedV(width: logo, glint: _glint),
            ),
          ),
          const SizedBox(height: 18),
          FadeTransition(
            opacity: textIn,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.25), end: Offset.zero)
                  .animate(textIn),
              child: widget.below,
            ),
          ),
        ]),
      ),
    ]);
  }
}

/// The V with its light sweep and the star's flare ([glint] 0..1: the sweep
/// in the first 40 %, the flare from 35 % to 70 %, then nothing).
class _GlintedV extends StatelessWidget {
  const _GlintedV({required this.width, required this.glint});

  final double width;
  final Animation<double> glint;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(SplashScene.asset,
        width: width, filterQuality: FilterQuality.medium);
    return AnimatedBuilder(
      animation: glint,
      builder: (context, _) {
        final g = glint.value;
        final sweep = (g / 0.4).clamp(0.0, 1.0);
        final flare =
            g < 0.35 || g > 0.7 ? 0.0 : math.sin((g - 0.35) / 0.35 * math.pi);
        final height = width * 488 / 559;
        return SizedBox(
          width: width,
          height: height,
          child: Stack(clipBehavior: Clip.none, children: [
            if (sweep <= 0 || sweep >= 1)
              image
            else
              ShaderMask(
                blendMode: BlendMode.srcATop,
                shaderCallback: (rect) {
                  // A narrow diagonal band of light moving left to right.
                  final x = -0.6 + 2.2 * Curves.easeInOut.transform(sweep);
                  return LinearGradient(
                    begin: Alignment(x - 0.5, -1),
                    end: Alignment(x + 0.5, 1),
                    colors: [
                      Colors.white.withValues(alpha: 0),
                      const Color(0xFFFFF4D6).withValues(alpha: 0.85),
                      Colors.white.withValues(alpha: 0),
                    ],
                    stops: const [0.35, 0.5, 0.65],
                  ).createShader(rect);
                },
                child: image,
              ),
            if (flare > 0)
              Positioned(
                left: width * SplashScene.starAt.dx - width * 0.25,
                top: height * SplashScene.starAt.dy - width * 0.25,
                width: width * 0.5,
                height: width * 0.5,
                child: IgnorePointer(
                  child: CustomPaint(painter: _FlarePainter(flare, g)),
                ),
              ),
          ]),
        );
      },
    );
  }
}

class _HaloPainter extends CustomPainter {
  _HaloPainter(this.strength);

  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * 0.62;
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = ui.Gradient.radial(c, r, [
            const Color(0xFFF0C75E).withValues(alpha: 0.40 * strength),
            const Color(0xFFC9781A).withValues(alpha: 0.14 * strength),
            const Color(0x00C9781A),
          ], const [
            0,
            0.45,
            1
          ]));
  }

  @override
  bool shouldRepaint(_HaloPainter old) => old.strength != strength;
}

/// The star's flare: a soft glow and four thin rays, turning a little.
class _FlarePainter extends CustomPainter {
  _FlarePainter(this.f, this.g);

  final double f;
  final double g;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(
        c,
        r * 0.45,
        Paint()
          ..shader = ui.Gradient.radial(c, r * 0.45, [
            Colors.white.withValues(alpha: 0.75 * f),
            const Color(0xFFF6E2A8).withValues(alpha: 0.25 * f),
            const Color(0x00F6E2A8),
          ], const [
            0,
            0.4,
            1
          ]));
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate((g - 0.35) * 0.9);
    final ray = Paint()..color = Colors.white.withValues(alpha: 0.9 * f);
    for (var i = 0; i < 4; i++) {
      final len = r * (i.isEven ? 1.0 : 0.62) * (0.4 + 0.6 * f);
      // A thin ray from the middle out, widest at the middle.
      final w = r * 0.06;
      final path = Path()
        ..moveTo(-w, 0)
        ..lineTo(0, -len)
        ..lineTo(w, 0)
        ..close();
      canvas.drawPath(path, ray);
      canvas.rotate(math.pi / 2);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FlarePainter old) => old.f != f || old.g != g;
}

/// The night sky, painted once per size at the screen's real pixels.
class _Sky extends StatefulWidget {
  const _Sky();

  @override
  State<_Sky> createState() => _SkyState();
}

class _SkyState extends State<_Sky> {
  ui.Image? _image;
  String? _key;

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  static ui.Image _bake(Size size, double dpr) {
    final scale = math.min(dpr, 3840 / size.longestSide);
    final w = (size.width * scale).ceil();
    final h = (size.height * scale).ceil();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale);
    paintSplashSky(canvas, size);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(w, h);
    picture.dispose();
    return image;
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(builder: (context, constraints) {
      final size = constraints.biggest;
      if (!size.isFinite || size.isEmpty) return const SizedBox.shrink();
      final key = '${size.width.round()}x${size.height.round()}@$dpr';
      if (key != _key) {
        _key = key;
        _image?.dispose();
        _image = _bake(size, dpr);
      }
      return RawImage(
        image: _image,
        width: size.width,
        height: size.height,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.medium,
      );
    });
  }
}

/// Black edges, a deep night blue around the middle, a faint gold light
/// behind where the V sits, and many fine stars (a few brighter, with a
/// glow and the logo's four points). The same sky every time.
@visibleForTesting
void paintSplashSky(Canvas canvas, Size size) {
  final rect = Offset.zero & size;
  canvas.drawRect(rect, Paint()..color = Colors.black);
  canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.15),
          radius: 1.05,
          colors: [Color(0xFF0E1530), Color(0xFF070A18), Colors.black],
          stops: [0, 0.5, 1],
        ).createShader(rect));
  final random = math.Random(1760256);
  final count = (size.width * size.height / 2600).round().clamp(80, 700);
  final dot = Paint()..isAntiAlias = true;
  for (var i = 0; i < count; i++) {
    final p = Offset(
        random.nextDouble() * size.width, random.nextDouble() * size.height);
    final far = random.nextDouble();
    final r = 0.35 + far * far * 0.9;
    final warm = random.nextDouble() < 0.35;
    final alpha = 0.18 + random.nextDouble() * 0.55;
    dot.color = (warm ? const Color(0xFFF6E2A8) : const Color(0xFFDCE4FF))
        .withValues(alpha: alpha);
    canvas.drawCircle(p, r, dot);
  }
  final glow = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
    ..color = const Color(0xFFF0C75E).withValues(alpha: 0.32);
  final ray = Paint()..color = const Color(0xFFFFF4D6).withValues(alpha: 0.9);
  final sparkles = (count / 45).round().clamp(5, 16);
  for (var i = 0; i < sparkles; i++) {
    final c = Offset(
        random.nextDouble() * size.width, random.nextDouble() * size.height);
    // Not over the V and its words.
    if ((c - size.center(Offset.zero)).distance < size.shortestSide * 0.3) {
      continue;
    }
    final s = 2.5 + random.nextDouble() * 3.5;
    canvas.drawCircle(c, s * 0.8, glow);
    final path = Path()
      ..moveTo(c.dx, c.dy - s * 1.6)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + s, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + s * 1.6)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - s, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - s * 1.6)
      ..close();
    canvas.drawPath(path, ray);
  }
}

/// Shooting stars, often on the splash (it is short): one at a time, a
/// long gold-white tail and a bright head, every 1.2-2.8 s.
class _ShootingStars extends StatefulWidget {
  const _ShootingStars();

  @override
  State<_ShootingStars> createState() => _ShootingStarsState();
}

class _ShootingStarsState extends State<_ShootingStars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 950));
  final _random = math.Random();
  Timer? _next;
  _Streak? _streak;

  @override
  void initState() {
    super.initState();
    _next = Timer(const Duration(milliseconds: 500), _fire);
  }

  @override
  void dispose() {
    _next?.cancel();
    _run.dispose();
    super.dispose();
  }

  void _fire() {
    if (!mounted) return;
    final right = _random.nextBool();
    setState(() => _streak = _Streak(
        start: Offset(
            right
                ? 0.05 + _random.nextDouble() * 0.45
                : 0.5 + _random.nextDouble() * 0.45,
            0.04 + _random.nextDouble() * 0.3),
        travel: Offset((right ? 1 : -1) * (0.22 + _random.nextDouble() * 0.16),
            0.12 + _random.nextDouble() * 0.12),
        width: 1.4 + _random.nextDouble() * 1.2));
    _run.forward(from: 0).whenCompleteOrCancel(() {
      if (!mounted) return;
      setState(() => _streak = null);
      _next =
          Timer(Duration(milliseconds: 1200 + _random.nextInt(1600)), _fire);
    });
  }

  @override
  Widget build(BuildContext context) {
    final streak = _streak;
    if (streak == null) return const SizedBox.expand();
    return IgnorePointer(
      child: CustomPaint(
          size: Size.infinite, painter: _StreakPainter(streak, _run)),
    );
  }
}

class _Streak {
  const _Streak(
      {required this.start, required this.travel, required this.width});

  final Offset start;
  final Offset travel;
  final double width;
}

class _StreakPainter extends CustomPainter {
  _StreakPainter(this.streak, this.t) : super(repaint: t);

  final _Streak streak;
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final v = Curves.easeOutQuad.transform(t.value);
    final from =
        Offset(streak.start.dx * size.width, streak.start.dy * size.height);
    final travel =
        Offset(streak.travel.dx * size.width, streak.travel.dy * size.height);
    final head = from + travel * v;
    final tail = head - travel * (0.55 * (1 - v * 0.5));
    final fade = v < 0.7 ? math.min(1.0, v * 6) : (1 - (v - 0.7) / 0.3);
    if (fade <= 0) return;
    canvas.drawLine(
        tail,
        head,
        Paint()
          ..strokeWidth = streak.width
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(tail, head, [
            const Color(0x00C9781A),
            const Color(0xFFF0C75E).withValues(alpha: 0.55 * fade),
            const Color(0xFFFFF8E6).withValues(alpha: 0.95 * fade),
          ], const [
            0,
            0.7,
            1
          ]));
    canvas.drawCircle(
        head,
        streak.width * 1.6,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.9 * fade)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
  }

  @override
  bool shouldRepaint(_StreakPainter old) => old.streak != streak;
}
