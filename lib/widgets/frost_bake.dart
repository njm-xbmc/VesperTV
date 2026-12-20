// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'baked_backdrop.dart';
import 'frost_glass.dart';

/// The Frost theme's backdrop (the Home wallpaper, else the glow) and the
/// glass panels lying still on it, drawn as ONE picture.
///
/// On a weak box's GPU a frame costs about the pixels it blends: the
/// backdrop is a full screen, and the TV home's panels (the columns, the
/// preview + guide) add most of another under the guide (2026-12-15, 1304
/// on the Homatics: Frost 14 ms a step, 10 without). With the panels in the
/// backdrop's picture that second screen is gone.
///
/// - Made only after the panels have held still for [settle]: never on a
///   remote press (a step moves nothing), never during a column slide.
/// - Made again when the TV home's layout [update] says something moved
///   (columns, size, palette, Refined finish, the profile...), or the
///   backdrop's own picture changes (a new wallpaper).
/// - Until it's made the backdrop and the panels draw as before, and a
///   panel that's not where the picture has it draws itself and the
///   picture is dropped (a move nobody announced).
class FrostBake extends ChangeNotifier {
  /// The panels must stay put this long before they are baked (a column
  /// slide is over by then).
  static const settle = Duration(milliseconds: 600);
  static const _recheck = Duration(milliseconds: 150);

  /// Android only (The Prez, 2026-12-15): made for the Android boxes' weak
  /// GPUs and measured there. Apple TV, iPhone / iPad and computers draw
  /// the Frost panels as they are: a picture drawn from other toImageSync
  /// images hasn't been seen under Impeller, and their GPUs don't need it.
  /// By Flutter's target platform (Apple TV says iOS), so tests pick.
  static bool get supported => defaultTargetPlatform == TargetPlatform.android;

  /// The biggest picture made, in pixels (a 4K screen's is drawn scaled).
  static const _maxPixels = 1920 * 1080;

  final Set<RenderFrostBakePanel> _panels = {};
  _RenderBakeBox? _box;
  double _dpr = 1;
  bool _enabled = false;
  Object? _signature;
  _Backdrop? _backdrop;

  ui.Image? _image;
  Object? _bakedFor;
  Map<RenderFrostBakePanel, _Baked> _baked = const {};
  Map<RenderFrostBakePanel, _Baked>? _seen;
  int _tries = 0;
  bool _showing = false;
  bool _stalePending = false;
  Timer? _timer;
  bool _disposed = false;

  /// Tests: pictures made so far.
  @visibleForTesting
  int debugBakes = 0;

  /// Tests: never show the picture (the live look, to compare).
  @visibleForTesting
  static bool debugLive = false;

  /// Tests: why it isn't [ready].
  @visibleForTesting
  String get debugState => 'enabled=$_enabled box=${_box != null} '
      'backdrop=${_backdrop != null} panels=${_panels.length} '
      'image=${_image != null} current=${_bakedFor == _signature} '
      'tries=$_tries timer=${_timer?.isActive} showing=$_showing';

  /// Tests: the background builds again (after [debugLive] changed).
  @visibleForTesting
  void debugRefresh() => notifyListeners();

  /// The picture, when [ready].
  ui.Image? get image => _image;

  /// The picture matches the layout and the backdrop as they are now.
  bool get ready =>
      !debugLive &&
      _enabled &&
      _image != null &&
      _bakedFor != null &&
      _bakedFor == _signature;

  /// The background shows the picture (set as it builds).
  bool get showing => _showing;

  /// Every TV home build: whether to bake at all (Frost on, nothing moving
  /// behind the panels) and what decides where the panels lie.
  void update({required bool enabled, required Object signature}) {
    if (!supported) enabled = false;
    if (enabled == _enabled && signature == _signature) return;
    _enabled = enabled;
    _signature = signature;
    _seen = null;
    _tries = 0;
    _timer?.cancel();
    _timer = null;
    if (!enabled) {
      // Off (full video, the What's New art): no picture kept.
      _image?.dispose();
      _image = null;
      _bakedFor = null;
      _baked = const {};
      return;
    }
    _timer = Timer(settle, _tryBake);
  }

  /// [FrostBackdrop]: what it shows now.
  void reportBackdrop(ui.Image? wallpaper, Color primary, Color secondary) {
    final b = _Backdrop(wallpaper, primary, secondary);
    if (b == _backdrop) return;
    _backdrop = b;
    _drop();
  }

  void _setShowing(bool value) {
    if (value == _showing) return;
    _showing = value;
    // The same frame: a panel draws itself again as the picture goes, and
    // stops as it comes.
    for (final p in _panels) {
      p.markNeedsPaint();
    }
  }

  void _register(RenderFrostBakePanel p) {
    _panels.add(p);
    // Not in the picture: it draws itself, and is baked in next time.
    if (_showing) _stale();
  }

  void _unregister(RenderFrostBakePanel p) {
    _panels.remove(p);
    if (_showing && _baked.containsKey(p)) _stale();
  }

  /// [p]'s paint: the picture shows it, where it is now.
  bool _covers(RenderFrostBakePanel p) {
    if (!_showing) return false;
    final baked = _baked[p];
    final box = _box;
    if (baked == null || box == null || !box.attached) {
      _stale();
      return false;
    }
    if (baked.kind != p._kind ||
        baked.radius != p._radius ||
        !_same(baked.rect, p._rectIn(box)) ||
        !_sameClip(baked.clip, p._clipIn(box))) {
      _stale();
      return false;
    }
    return true;
  }

  /// After this frame: the picture goes (the next frame draws everything
  /// live) and is made again once things are still.
  void _stale() {
    if (_stalePending) return;
    _stalePending = true;
    debugPrint('FrostBake: a panel moved or came and went, made again');
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _stalePending = false;
      _drop();
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  void _drop() {
    if (_disposed) return;
    final had = _bakedFor != null;
    _bakedFor = null;
    _seen = null;
    _tries = 0;
    if (had) notifyListeners();
    _timer?.cancel();
    _timer = _enabled ? Timer(settle, _tryBake) : null;
  }

  void _tryBake() {
    _timer = null;
    if (_disposed || !_enabled || ready) return;
    final box = _box, backdrop = _backdrop;
    if (box == null || !box.attached || !box.hasSize || backdrop == null) {
      _retry();
      return;
    }
    final rects = <RenderFrostBakePanel, _Baked>{
      for (final p in _panels)
        if (p.attached && p.hasSize && !p.size.isEmpty)
          p: _Baked(p._rectIn(box), p._clipIn(box), p._kind, p._radius),
    };
    // Nothing to save: the plain backdrop is already one small picture.
    if (rects.isEmpty) {
      _retry();
      return;
    }
    // Still twice in a row: not sliding.
    final seen = _seen;
    _seen = rects;
    if (seen == null || !_sameRects(seen, rects)) {
      _retry();
      return;
    }
    final size = box.size;
    var w = size.width * _dpr, h = size.height * _dpr;
    if (w * h > _maxPixels) {
      final s = math.sqrt(_maxPixels / (w * h));
      w *= s;
      h *= s;
    }
    final iw = w.round(), ih = h.round();
    if (iw < 1 || ih < 1) return;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(iw / size.width, ih / size.height);
    backdrop.paint(canvas, Offset.zero & size);
    for (final b in rects.values) {
      // Cut as it is on screen: a passed column is laid out 56 px wide
      // and clipped away (it showed in the picture as a strip).
      final clip = b.clip;
      if (clip != null && clip.isEmpty) continue;
      canvas.save();
      if (clip != null) canvas.clipRect(clip);
      canvas.translate(b.rect.left, b.rect.top);
      FrostGlass.paintGlass(canvas, b.rect.size, b.kind, b.radius, _dpr);
      canvas.restore();
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(iw, ih);
    picture.dispose();
    _image?.dispose();
    _image = image;
    _bakedFor = _signature;
    _baked = rects;
    debugBakes++;
    // Send log: one a slide / look change, none on a press (box 1306).
    debugPrint('FrostBake: made, ${rects.length} panels, ${iw}x$ih');
    notifyListeners();
  }

  void _retry() {
    // Something keeps moving (or nothing to bake yet): try a while, then
    // wait for the next change.
    if (++_tries > 40) return;
    _timer = Timer(_recheck, _tryBake);
  }

  static bool _same(Rect a, Rect b) =>
      (a.left - b.left).abs() < 0.25 &&
      (a.top - b.top).abs() < 0.25 &&
      (a.right - b.right).abs() < 0.25 &&
      (a.bottom - b.bottom).abs() < 0.25;

  static bool _sameClip(Rect? a, Rect? b) {
    if (a == null || b == null) return a == b;
    if (a.isEmpty || b.isEmpty) return a.isEmpty == b.isEmpty;
    return _same(a, b);
  }

  static bool _sameRects(Map<RenderFrostBakePanel, _Baked> a,
      Map<RenderFrostBakePanel, _Baked> b) {
    if (a.length != b.length) return false;
    for (final e in a.entries) {
      final r = b[e.key];
      if (r == null ||
          !_same(r.rect, e.value.rect) ||
          !_sameClip(r.clip, e.value.clip)) {
        return false;
      }
    }
    return true;
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _image?.dispose();
    _image = null;
    super.dispose();
  }
}

class _Baked {
  const _Baked(this.rect, this.clip, this.kind, this.radius);
  final Rect rect;

  /// What the panel's parents leave of the screen (null = nothing cut).
  final Rect? clip;
  final FrostKind kind;
  final double radius;
}

/// What [FrostBackdrop] shows: drawn the way its [RawImage] draws it.
class _Backdrop {
  const _Backdrop(this.wallpaper, this.primary, this.secondary);
  final ui.Image? wallpaper;
  final Color primary;
  final Color secondary;

  void paint(Canvas canvas, Rect rect) {
    final image = wallpaper ??
        BakedBackdrop.imageFor(
            FrostBackdrop.glowLayers(primary, secondary), rect.size);
    paintImage(
      canvas: canvas,
      rect: rect,
      image: image,
      fit: wallpaper != null ? BoxFit.cover : BoxFit.fill,
      filterQuality: FilterQuality.low,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _Backdrop &&
      identical(other.wallpaper, wallpaper) &&
      other.primary == primary &&
      other.secondary == secondary;

  @override
  int get hashCode => Object.hash(wallpaper, primary, secondary);
}

/// The [FrostBake] the panels below take part in.
class FrostBakeScope extends InheritedWidget {
  const FrostBakeScope({super.key, required this.bake, required super.child});

  final FrostBake bake;

  static FrostBake? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FrostBakeScope>()?.bake;

  @override
  bool updateShouldNotify(FrostBakeScope oldWidget) => bake != oldWidget.bake;
}

/// The backdrop that shows [bake]'s picture when it's [FrostBake.ready],
/// else [FrostBackdrop] (kept built either way: no reload, no flash).
class FrostBakedBackdrop extends StatelessWidget {
  const FrostBakedBackdrop({
    super.key,
    required this.bake,
    required this.primary,
    required this.secondary,
  });

  final FrostBake bake;
  final Color primary;
  final Color secondary;

  @override
  Widget build(BuildContext context) => _BakeBox(
        bake: bake,
        dpr: MediaQuery.devicePixelRatioOf(context),
        child: ListenableBuilder(
          listenable: bake,
          builder: (context, _) {
            final use = bake.ready;
            bake._setShowing(use);
            return Stack(fit: StackFit.expand, children: [
              Visibility(
                visible: !use,
                maintainState: true,
                maintainAnimation: true,
                maintainSize: true,
                child: FrostBackdrop(
                    primary: primary, secondary: secondary, bake: bake),
              ),
              if (use)
                RawImage(
                  image: bake.image,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.low,
                ),
            ]);
          },
        ),
      );
}

class _BakeBox extends SingleChildRenderObjectWidget {
  const _BakeBox({required this.bake, required this.dpr, super.child});

  final FrostBake bake;
  final double dpr;

  @override
  _RenderBakeBox createRenderObject(BuildContext context) =>
      _RenderBakeBox(bake, dpr);

  @override
  void updateRenderObject(BuildContext context, _RenderBakeBox renderObject) {
    renderObject
      ..bake = bake
      ..dpr = dpr;
  }
}

class _RenderBakeBox extends RenderProxyBox {
  _RenderBakeBox(this._bake, this._dpr);

  FrostBake _bake;
  double _dpr;

  set bake(FrostBake value) {
    if (value == _bake) return;
    if (attached && _bake._box == this) _bake._box = null;
    _bake = value;
    if (attached) _claim();
  }

  set dpr(double value) {
    _dpr = value;
    if (attached) _claim();
  }

  void _claim() {
    _bake._box = this;
    _bake._dpr = _dpr;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _claim();
  }

  @override
  void detach() {
    if (_bake._box == this) _bake._box = null;
    super.detach();
  }
}

/// [FrostGlass] with `bake: true` under a [FrostBakeScope].
class FrostBakePanel extends SingleChildRenderObjectWidget {
  const FrostBakePanel({
    super.key,
    required this.bake,
    required this.kind,
    required this.radius,
    required this.dpr,
    super.child,
  });

  final FrostBake bake;
  final FrostKind kind;
  final double radius;
  final double dpr;

  @override
  RenderFrostBakePanel createRenderObject(BuildContext context) =>
      RenderFrostBakePanel(bake, kind, radius, dpr);

  @override
  void updateRenderObject(
      BuildContext context, RenderFrostBakePanel renderObject) {
    renderObject
      ..bake = bake
      ..kind = kind
      ..radius = radius
      ..dpr = dpr;
  }
}

/// A panel's glass, unless the backdrop's picture already shows it here.
class RenderFrostBakePanel extends RenderProxyBox {
  RenderFrostBakePanel(this._bake, this._kind, this._radius, this._dpr);

  FrostBake _bake;
  FrostKind _kind;
  double _radius;
  double _dpr;

  set bake(FrostBake value) {
    if (value == _bake) return;
    if (attached) _bake._unregister(this);
    _bake = value;
    if (attached) _bake._register(this);
    markNeedsPaint();
  }

  set kind(FrostKind value) {
    if (value == _kind) return;
    _kind = value;
    markNeedsPaint();
  }

  set radius(double value) {
    if (value == _radius) return;
    _radius = value;
    markNeedsPaint();
  }

  set dpr(double value) {
    if (value == _dpr) return;
    _dpr = value;
    markNeedsPaint();
  }

  Rect _rectIn(RenderBox box) =>
      MatrixUtils.transformRect(getTransformTo(box), Offset.zero & size);

  /// The part of the screen the parents' clips leave this panel, in [box]'s
  /// coordinates (null = no clip above it).
  Rect? _clipIn(RenderBox box) {
    Rect? clip;
    RenderObject child = this;
    var parent = child.parent;
    while (parent != null) {
      final c = parent.describeApproximatePaintClip(child);
      if (c != null) {
        final r = MatrixUtils.transformRect(parent.getTransformTo(box), c);
        clip = clip == null ? r : clip.intersect(r);
        if (clip.isEmpty) return Rect.zero;
      }
      child = parent;
      parent = parent.parent;
    }
    return clip;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _bake._register(this);
  }

  @override
  void detach() {
    _bake._unregister(this);
    super.detach();
  }

  /// Like the [CustomPaint] it replaces: its whole box takes a touch.
  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!size.isEmpty && !_bake._covers(this)) {
      final canvas = context.canvas
        ..save()
        ..translate(offset.dx, offset.dy);
      FrostGlass.paintGlass(canvas, size, _kind, _radius, _dpr);
      canvas.restore();
    }
    super.paint(context, offset);
  }

  /// Tests: the backdrop's picture shows this panel (it drew nothing).
  @visibleForTesting
  bool get debugBaked => _bake._showing && _bake._baked.containsKey(this);
}
