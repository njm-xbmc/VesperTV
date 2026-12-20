// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

/// The Frost theme's glass (utils/frost_look.dart), cheap on a weak box
/// (CLAUDE.md §10 "Frame cost on weak boxes"):
/// - [FrostBackdrop]: the page behind the glass, painted once into a small
///   image (the theme glow: BakedBackdrop) or the Home wallpaper decoded
///   160 px wide, blurred and dimmed once (SettingsBackdrop.blurred);
/// - [FrostGlass]: a panel / tile. Over an already blurred page a
///   see-through tint IS frosted glass, so no BackdropFilter: the tint, the
///   edge light, the top sheen and the focused tile's shadow are painted
///   once into a small image per kind and radius, then drawn at any size (a
///   column sliding, a row of any width).
///
/// What a frame costs on a weak box's GPU is pixels drawn (2026-12-14, the
/// box ran Frost at twice 1301's raster time; tool/frost_raster_bench_test.dart
/// measures it on the CPU, the emulator's raster time doesn't show it):
/// - a flat tint (the guide's TiviMate blocks, the flat focus) is a plain
///   rounded rectangle, no image;
/// - a panel draws only its rim from the image, its inside a plain fill;
/// - a shadow's margin is only as far as the shadow shows
///   (tool/frost_bubble_margin_test.dart);
/// - nothing under full-screen video (the TV home leaves the glow out there);
/// - every image is made at the TV home's first frame ([FrostGlass.warm]),
///   never on a remote press;
/// - on the TV home the backdrop and the panels lying still on it are one
///   picture (`bake: true`, widgets/frost_bake.dart): one full-screen layer
///   instead of two under the guide.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_preferences.dart';
import '../services/home_wallpaper.dart';
import 'baked_backdrop.dart';
import 'frost_bake.dart';
import 'settings_scaffold.dart' show SettingsBackdrop;

enum FrostKind {
  /// Nothing (keeps the widget's shape while its state changes).
  none,

  /// A column / pill / guide panel over the glow or the wallpaper.
  panel,

  /// A panel over moving pictures (full-screen video): darker, tinted.
  smoked,

  /// The selected entry (current tab, open group, active profile).
  selected,

  /// The focused entry: solid white.
  focus,

  /// The focused guide block: solid white, no shadow (rows sit 2 px apart).
  focusFlat,

  /// A guide block (owner's pick, 2026-12-14): TiviMate's flat tint, corners
  /// a little round, no edge light (owner, on build 1302).
  block,

  /// A guide block over full-screen video (on the smoked panel).
  blockOnVideo,

  /// A guide block with Refined finish on (owner, 2026-12-14): the first
  /// mockups' rounded glass bubble, an inner glow, an edge light, a soft
  /// shadow. Baked at the block's own height (its shade runs top to
  /// bottom). Focused: [bubbleFocus].
  bubble,

  /// [bubble] over full-screen video.
  bubbleOnVideo,

  /// The focused [bubble]: white, raised on a deeper shadow.
  bubbleFocus,
}

class FrostGlass extends StatelessWidget {
  const FrostGlass({
    super.key,
    required this.kind,
    this.radius = 12,
    this.bake = false,
    this.child,
  });

  final FrostKind kind;
  final double radius;
  final Widget? child;

  /// A panel that lies still on the backdrop (the TV home's columns and
  /// guide): under a [FrostBakeScope] it is drawn into the backdrop's
  /// picture ([FrostBake]) and draws nothing itself while that picture
  /// shows. Fixed for a call site: it picks the render object.
  final bool bake;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final scope = bake ? FrostBakeScope.maybeOf(context) : null;
    if (scope != null) {
      return FrostBakePanel(
          bake: scope, kind: kind, radius: radius, dpr: dpr, child: child);
    }
    return CustomPaint(
      painter: _FrostGlassPainter(kind, radius, dpr),
      child: child,
    );
  }

  /// [kind]'s glass over [size] at the canvas's origin, as [FrostGlass]
  /// draws it (the bake draws its panels with it).
  static void paintGlass(Canvas canvas, Size size, FrostKind kind,
          double radius, double dpr) =>
      _FrostGlassPainter.draw(canvas, size, kind, radius, dpr);

  /// Bakes the TV home's glass images now (its first frame), not on the
  /// first remote press that shows one.
  static void warm(BuildContext context) =>
      _FrostGlassPainter.warm(MediaQuery.devicePixelRatioOf(context));

  /// Tests: images baked so far.
  @visibleForTesting
  static int get debugBaked => _FrostGlassPainter._cache.length;

  /// Tests: forgets every baked image.
  @visibleForTesting
  static void debugForget() {
    for (final image in _FrostGlassPainter._cache.values) {
      image.dispose();
    }
    _FrostGlassPainter._cache.clear();
  }
}

class _FrostGlassPainter extends CustomPainter {
  _FrostGlassPainter(this.kind, this.radius, this.dpr);

  final FrostKind kind;
  final double radius;
  final double dpr;

  /// One image per kind + radius + pixel ratio (+ height for the bubbles):
  /// a handful in all.
  static final Map<String, ui.Image> _cache = {};

  /// Room around the glass for its shadow (inside the image): as far as
  /// the shadow shows (measured with tool/frost_bubble_margin_test.dart, at
  /// 2x). Every pixel of it is blended on each frame, a bubble's margin was
  /// more than its own area (28 all round). Cut where the shadow left
  /// outside is at most 4/255 over the panels, under half a colour level
  /// there; over video, where a bright frame would show a cut, at most
  /// 2/255.
  static EdgeInsets _margin(FrostKind kind) => switch (kind) {
        FrostKind.focus => const EdgeInsets.fromLTRB(8, 6, 8, 10),
        FrostKind.bubble => const EdgeInsets.fromLTRB(10, 6, 10, 14),
        FrostKind.bubbleOnVideo => const EdgeInsets.fromLTRB(14, 10, 14, 18),
        FrostKind.bubbleFocus => const EdgeInsets.fromLTRB(24, 20, 24, 28),
        _ => const EdgeInsets.all(2),
      };

  /// Baked at the block's own height, stretched only sideways: their shade
  /// and glow run top to bottom, and a square image stretched to the row's
  /// height squeezed them into the corners (flatter than the mockup, owner
  /// on 1302). Guide rows have one height, so still one image per kind.
  static bool _fullHeight(FrostKind kind) =>
      kind == FrostKind.bubble ||
      kind == FrostKind.bubbleOnVideo ||
      kind == FrostKind.bubbleFocus;

  /// A flat tint: drawn as a plain rounded rectangle, no image (TiviMate's
  /// blocks, the focused flat block).
  static Color? _flat(FrostKind kind) => switch (kind) {
        FrostKind.block => const Color(0x14FFFFFF),
        FrostKind.blockOnVideo => const Color(0x1FFFFFFF),
        FrostKind.focusFlat => const Color(0xFAFFFFFF),
        _ => null,
      };

  /// The plain colour inside a panel / tile's edge band: the image's middle
  /// (the sheen has faded out there), drawn as a plain rectangle.
  static Color _middleColor(FrostKind kind) => switch (kind) {
        FrostKind.focus => const Color(0xFAFFFFFF),
        FrostKind.smoked => const Color(0x9E0C0D11),
        FrostKind.selected => const Color(0x33FFFFFF),
        _ => const Color(0x17FFFFFF),
      };

  /// The stretched middle of the nine-slice image.
  static const double _middle = 4;

  static final Paint _imagePaint = Paint()..filterQuality = FilterQuality.low;

  static String _key(
          FrostKind kind, double radius, double height, double dpr) =>
      '${kind.index}|$radius|$height|$dpr';

  static ui.Image _image(
      FrostKind kind, double radius, double height, double dpr) {
    final key = _key(kind, radius, height, dpr);
    final cached = _cache[key];
    if (cached != null) return cached;
    final m = _margin(kind);
    final w = m.horizontal + 2 * radius + _middle;
    final h =
        height > 0 ? height + m.vertical : m.vertical + 2 * radius + _middle;
    final pw = (w * dpr).ceil(), ph = (h * dpr).ceil();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pw / w, ph / h);
    canvas.translate(m.left, m.top);
    paintFrostGlass(
        canvas, Size(w - m.horizontal, h - m.vertical), kind, radius);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(pw, ph);
    picture.dispose();
    if (_cache.length >= 32) _cache.remove(_cache.keys.first)?.dispose();
    return _cache[key] = image;
  }

  /// Bakes the images a TV home shows right away, so none is made on a
  /// remote press (the first focused pill slot, the first focused bubble).
  static void warm(double dpr) {
    for (final (kind, radius) in const [
      (FrostKind.panel, 18.0),
      (FrostKind.smoked, 18.0),
      (FrostKind.smoked, 16.0),
      (FrostKind.panel, 34.0),
      (FrostKind.focus, 8.0),
      (FrostKind.selected, 8.0),
      (FrostKind.focus, 26.0),
      (FrostKind.selected, 26.0),
    ]) {
      _image(kind, radius, 0, dpr);
    }
  }

  /// A bubble's height is known at its first paint: its two siblings are
  /// baked at the same height then (the guide's first frame, not a press).
  static void _warmBubbles(double radius, double height, double dpr) {
    for (final kind in const [
      FrostKind.bubble,
      FrostKind.bubbleOnVideo,
      FrostKind.bubbleFocus
    ]) {
      _image(kind, radius, height, dpr);
    }
  }

  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size, kind, radius, dpr);

  static void draw(
      Canvas canvas, Size size, FrostKind kind, double radius, double dpr) {
    if (kind == FrostKind.none) return;
    if (size.isEmpty) return;
    // A pill shorter than its radius: the corners it can take, in whole
    // pixels (one image per size class, not per size).
    final r = math.min(
        radius, (math.min(size.width, size.height) / 2).floorToDouble());
    if (r < 1) return;
    final flat = _flat(kind);
    if (flat != null) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r)),
          Paint()..color = flat);
      return;
    }
    final tall = _fullHeight(kind) && size.height > 2 * r + 1;
    final height = tall ? size.height.roundToDouble() : 0.0;
    if (tall && !_cache.containsKey(_key(kind, r, height, dpr))) {
      _warmBubbles(r, height, dpr);
    }
    final image = _image(kind, r, height, dpr);
    final m = _margin(kind);
    // In device pixels: the corners at their own size.
    final iw = image.width.toDouble(), ih = image.height.toDouble();
    final ix1 = (m.left + r) * dpr, ix2 = iw - (m.right + r) * dpr;
    final dst = m.inflateRect(Offset.zero & size);
    final dl = dst.left * dpr, dr = dst.right * dpr;
    final dt = dst.top * dpr, db = dst.bottom * dpr;
    final dx1 = dl + ix1, dx2 = dr - (iw - ix2);
    canvas.save();
    canvas.scale(1 / dpr);
    if (tall) {
      // Full height: the left part, the middle stretched sideways, the
      // right part (the middle keeps its top-to-bottom shade).
      canvas.drawImageRect(image, Rect.fromLTRB(0, 0, ix1, ih),
          Rect.fromLTRB(dl, dt, dx1, db), _imagePaint);
      canvas.drawImageRect(image, Rect.fromLTRB(ix1, 0, ix2, ih),
          Rect.fromLTRB(dx1, dt, dx2, db), _imagePaint);
      canvas.drawImageRect(image, Rect.fromLTRB(ix2, 0, iw, ih),
          Rect.fromLTRB(dx2, dt, dr, db), _imagePaint);
    } else {
      // The edge band from the image (corners, edge light, sheen, shadow),
      // the middle a plain fill: a big panel's inside is no image to
      // sample, only its rim.
      final iy1 = (m.top + r) * dpr, iy2 = ih - (m.bottom + r) * dpr;
      final dy1 = dt + iy1, dy2 = db - (ih - iy2);
      final xs = [
        (0.0, ix1, dl, dx1),
        (ix1, ix2, dx1, dx2),
        (ix2, iw, dx2, dr)
      ];
      final ys = [
        (0.0, iy1, dt, dy1),
        (iy1, iy2, dy1, dy2),
        (iy2, ih, dy2, db)
      ];
      for (var j = 0; j < 3; j++) {
        for (var i = 0; i < 3; i++) {
          if (i == 1 && j == 1) continue;
          final (sx0, sx1, tx0, tx1) = xs[i];
          final (sy0, sy1, ty0, ty1) = ys[j];
          canvas.drawImageRect(image, Rect.fromLTRB(sx0, sy0, sx1, sy1),
              Rect.fromLTRB(tx0, ty0, tx1, ty1), _imagePaint);
        }
      }
      canvas.drawRect(Rect.fromLTRB(dx1, dy1, dx2, dy2),
          Paint()..color = _middleColor(kind));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FrostGlassPainter old) =>
      old.kind != kind || old.radius != radius || old.dpr != dpr;
}

/// The glass of [kind] over [size] (no margin): drawn once into the
/// nine-slice image. Public for the mockup tool.
void paintFrostGlass(Canvas canvas, Size size, FrostKind kind, double radius) {
  final w = size.width, h = size.height;
  final rect = Offset.zero & size;
  final rr = RRect.fromRectAndRadius(rect, Radius.circular(radius));
  if (kind == FrostKind.focusFlat) {
    canvas.drawRRect(rr, Paint()..color = const Color(0xFAFFFFFF));
    return;
  }
  if (kind == FrostKind.block || kind == FrostKind.blockOnVideo) {
    canvas.drawRRect(
        rr,
        Paint()
          ..color = Color(kind == FrostKind.block ? 0x14FFFFFF : 0x1FFFFFFF));
    return;
  }
  if (kind == FrostKind.bubbleFocus) {
    // The first mockup's focused bubble: white, on a deep soft shadow.
    canvas.save();
    canvas.clipPath(Path.combine(PathOperation.difference,
        Path()..addRect(rect.inflate(60)), Path()..addRRect(rr)));
    canvas.drawRRect(
        rr.shift(const Offset(0, 4)),
        Paint()
          ..color = const Color(0x70000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
    canvas.restore();
    canvas.drawRRect(rr, Paint()..color = const Color(0xFAFFFFFF));
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h),
              const [Color(0x00000000), Color(0x0F000000)]));
    canvas.restore();
    return;
  }
  if (kind == FrostKind.bubble || kind == FrostKind.bubbleOnVideo) {
    // The first mockup's bubble (GlassPainter, 2_tv_glow_*), as is.
    canvas.save();
    canvas.clipPath(Path.combine(PathOperation.difference,
        Path()..addRect(rect.inflate(60)), Path()..addRRect(rr)));
    canvas.drawRRect(
        rr.shift(const Offset(0, 4)),
        Paint()
          ..color = const Color(0x2E000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    canvas.restore();
    canvas.drawRRect(
        rr,
        Paint()
          ..color = Color(kind == FrostKind.bubble ? 0x17FFFFFF : 0x1FFFFFFF));
    canvas.save();
    canvas.clipRRect(rr);
    // The faint inner glow, a sheen from the top left, the lower shade.
    canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.radial(
              Offset(w * 0.32, -h * 0.1),
              math.max(w, h) * 0.9,
              const [Color(0x22FFFFFF), Color(0x00FFFFFF)]));
    canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(Offset.zero, Offset(w * 0.3, h),
              const [Color(0x12FFFFFF), Color(0x00FFFFFF)], const [0, 0.5]));
    canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
              Offset.zero,
              Offset(0, h),
              const [Color(0x00000000), Color(0x00000000), Color(0x1F000000)],
              const [0, 0.55, 1]));
    canvas.restore();
    // Edge light, brighter along the top, and the top hairline.
    canvas.drawRRect(
        rr.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h),
              const [Color(0x5CFFFFFF), Color(0x14FFFFFF)]));
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawLine(
        Offset(w * 0.08, 0.7),
        Offset(w * 0.92, 0.7),
        Paint()
          ..strokeWidth = 1
          ..shader = ui.Gradient.linear(
              Offset(w * 0.08, 0),
              Offset(w * 0.92, 0),
              const [Color(0x00FFFFFF), Color(0x7AFFFFFF), Color(0x00FFFFFF)],
              const [0, 0.5, 1]));
    canvas.restore();
    return;
  }
  if (kind == FrostKind.focus) {
    // A soft shadow under the white tile, outside it only.
    canvas.save();
    canvas.clipPath(Path.combine(PathOperation.difference,
        Path()..addRect(rect.inflate(20)), Path()..addRRect(rr)));
    canvas.drawRRect(
        rr.shift(const Offset(0, 2)),
        Paint()
          ..color = const Color(0x66000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5));
    canvas.restore();
    canvas.drawRRect(rr, Paint()..color = const Color(0xFAFFFFFF));
    return;
  }
  final fill = switch (kind) {
    FrostKind.smoked => const Color(0x9E0C0D11),
    FrostKind.selected => const Color(0x33FFFFFF),
    _ => const Color(0x17FFFFFF),
  };
  canvas.drawRRect(rr, Paint()..color = fill);
  canvas.save();
  canvas.clipRRect(rr);
  // The top sheen: light falling on the glass's upper edge.
  canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), [
          Color(kind == FrostKind.selected ? 0x1FFFFFFF : 0x14FFFFFF),
          const Color(0x00FFFFFF),
        ], const [
          0,
          0.5
        ]));
  canvas.restore();
  // The edge light, brighter along the top.
  canvas.drawRRect(
      rr.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), [
          Color(kind == FrostKind.selected ? 0x8CFFFFFF : 0x5CFFFFFF),
          const Color(0x1AFFFFFF),
        ]));
  canvas.save();
  canvas.clipRRect(rr);
  canvas.drawLine(
      Offset(w * 0.2, 0.7),
      Offset(w * 0.8, 0.7),
      Paint()
        ..strokeWidth = 1
        ..color = const Color(0x52FFFFFF));
  canvas.restore();
}

/// The page behind the Frost theme's glass: the viewer's Home wallpaper,
/// blurred and dimmed once, else a glow in [primary] / [secondary] baked
/// into a small image. Never the focused poster's colours (owner).
class FrostBackdrop extends StatefulWidget {
  const FrostBackdrop(
      {super.key, required this.primary, required this.secondary, this.bake});

  final Color primary;
  final Color secondary;

  /// Told what this backdrop shows (the wallpaper's picture, else the
  /// glow), so its picture is baked with the same one.
  final FrostBake? bake;

  /// The glow's layers (also the mockup tool's).
  static List<Decoration> glowLayers(Color primary, Color secondary) {
    final p = HSLColor.fromColor(primary);
    final s = HSLColor.fromColor(secondary);
    Color hsl(double hue, double sat, double light) =>
        HSLColor.fromAHSL(1, hue % 360, sat.clamp(0.0, 1.0), light).toColor();
    final base = hsl(p.hue, 0.14, 0.075);
    final c1 = hsl(p.hue, math.min(p.saturation, 0.55), 0.36);
    // A violet companion: every palette's glow gets the same depth.
    final c2 = hsl(272, 0.28, 0.27);
    final c3 = hsl(s.hue, math.min(s.saturation, 0.55), 0.30);
    final c4 = hsl(p.hue + 180, 0.25, 0.21);
    BoxDecoration blob(Alignment at, double radius, Color c, double a) =>
        BoxDecoration(
            gradient: RadialGradient(
                center: at,
                radius: radius,
                colors: [c.withValues(alpha: a), c.withValues(alpha: 0)]));
    return [
      BoxDecoration(color: base),
      blob(const Alignment(-0.76, -0.9), 1.1, c1, 0.80),
      blob(const Alignment(0.9, -0.7), 0.98, c2, 0.85),
      blob(const Alignment(0.36, 1.16), 1.1, c3, 0.70),
      blob(const Alignment(-0.96, 0.96), 0.8, c4, 0.75),
      const BoxDecoration(
          gradient: RadialGradient(
              center: Alignment(0, -0.1),
              radius: 1.39,
              colors: [Color(0x00000000), Color(0x52000000)],
              stops: [0.5, 1])),
    ];
  }

  @override
  State<FrostBackdrop> createState() => _FrostBackdropState();
}

class _FrostBackdropState extends State<FrostBackdrop> {
  static String? _cachedFor;
  static ui.Image? _cached;
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    HomeWallpaper.instance.changes.addListener(_load);
    _load();
  }

  @override
  void didUpdateWidget(FrostBackdrop old) {
    super.didUpdateWidget(old);
    if (old.primary != widget.primary || old.secondary != widget.secondary) {
      _report();
    }
  }

  @override
  void dispose() {
    HomeWallpaper.instance.changes.removeListener(_load);
    super.dispose();
  }

  /// After the frame: never a listener's change during a build.
  void _report() {
    final bake = widget.bake;
    if (bake == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        bake.reportBackdrop(_image, widget.primary, widget.secondary);
      }
    });
  }

  Future<void> _load() async {
    final viewer = context.read<AppPreferences?>()?.storage.getActiveViewerId();
    if (viewer == null) {
      // No profile yet: the glow, and say so.
      _report();
      return;
    }
    final key = '$viewer#${HomeWallpaper.instance.changes.value}';
    if (_cachedFor == key) {
      if (_image != _cached) setState(() => _image = _cached);
      _report();
      return;
    }
    // What shows until the wallpaper is read (the glow, or the last one):
    // the picture is never held up by a file that's slow to come.
    _report();
    final Uint8List? bytes = await HomeWallpaper.instance.load(viewer);
    ui.Image? image;
    if (bytes != null) {
      try {
        // Stronger than Settings' (sigma 1): frost, not a picture.
        image = _veiled(await SettingsBackdrop.blurred(bytes, sigma: 3.5));
      } catch (e) {
        debugPrint('FrostBackdrop: wallpaper failed: $e');
      }
    }
    _cachedFor = key;
    _cached = image;
    if (mounted && image != _image) setState(() => _image = image);
    if (mounted) _report();
  }

  /// The veil (white text must read on any photo) painted into the small
  /// picture once, not as a full-screen layer on every frame.
  static ui.Image _veiled(ui.Image source) {
    final w = source.width.toDouble(), h = source.height.toDouble();
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawImage(source, Offset.zero, Paint())
      ..drawRect(
          Rect.fromLTWH(0, 0, w, h),
          Paint()
            ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h),
                const [Color(0x8C0B0D12), Color(0xA60B0D12)]));
    final picture = recorder.endRecording();
    final image = picture.toImageSync(source.width, source.height);
    picture.dispose();
    source.dispose();
    return image;
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    if (image != null) {
      return RawImage(
        image: image,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.low,
      );
    }
    return BakedBackdrop(
        layers: FrostBackdrop.glowLayers(widget.primary, widget.secondary));
  }
}
