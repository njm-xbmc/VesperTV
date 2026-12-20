import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'deep_blue.dart';

import 'desktop_platform.dart' show isAppleTv;
import 'focus_look.dart';
import 'oled_black.dart';

/// Reversible glass finish. Existing stable focus wrappers supply bounded blur;
/// decorations preserve geometry and never sample or reconfigure native video.
/// Live blurs (BackdropFilter: glass menus, the focused glass row) are off
/// while moving video is under them. Multiview's tiles each bring 25-30 new
/// pictures a second, and every one made each blur copy and blur the screen
/// behind it again: its menus stuttered on the Homatics (owner, 2026-11-13).
/// Off = `BackdropFilter.enabled` false, the same widgets (focus nodes keep
/// their slots); glass menus get a darker tint instead.
class GlassBlur {
  GlassBlur._();

  static int _videoScreens = 0;

  /// False while a moving-video screen is open (Multiview, Apple TV's full
  /// screen player) or [movingVideo] says video moves on screen.
  static bool get live => _videoScreens == 0 && !movingVideo();

  /// Apple TV: the guide's preview channel plays on screen (main.dart).
  /// Every texture frame makes the engine draw the whole scene again, so a
  /// hold menu's glass (big blurred shadow, frost, gradients) was drawn 60
  /// times a second over ESPN 4K: 44 ms frames, up to 109 (owner, 1058:
  /// "laggy and even froze", LOG-DUWFSK).
  static bool Function() movingVideo = () => false;

  /// How long a menu's open / focus animation runs: none over moving video.
  /// With Multiview's tiles playing, the GPU puts 2-4 full-HD videos on
  /// screen and each frame the app draws took 30-95 ms on the Homatics; a
  /// 150-200 ms fade was a dozen of them per press (owner, 2026-11-13).
  static Duration motion(Duration normal) => live ? normal : Duration.zero;

  static void videoScreenOpened() => _videoScreens++;

  static void videoScreenClosed() =>
      _videoScreens = math.max(0, _videoScreens - 1);

  /// Apple TV: no blur is drawn anywhere (owner, 2026-11-28: "investigate
  /// every blur menu and fix them on tvOS"). Each video frame there makes
  /// the engine draw the whole scene again (`textureFrameAvailable`), so
  /// every blurred shadow and glow on screen was blurred again 50-60 times
  /// a second with a channel playing: hold menus at 44 ms a frame, 109 at
  /// worst (LOG-DUWFSK). Live backdrop blurs are off ([backdrop]) and
  /// [shadows] makes shadows sharp.
  static bool cheapShadows = isAppleTv;

  /// A live BackdropFilter may run (not over moving video, never on Apple
  /// TV: a tint shows instead).
  static bool get backdrop => live && !cheapShadows;

  /// [list] as drawn on this device. Apple TV ([cheapShadows]): a glow (no
  /// offset) becomes a sharp ring of its colour, a drop shadow goes, a
  /// text shadow keeps its offset without the blur. Elsewhere unchanged.
  static List<T>? shadows<T extends Shadow>(List<T>? list) {
    if (!cheapShadows || list == null || list.isEmpty) return list;
    final out = <Shadow>[];
    for (final s in list) {
      if (s.blurRadius <= 0) {
        out.add(s);
      } else if (s is BoxShadow) {
        if (s.offset == Offset.zero) {
          out.add(BoxShadow(
              color: s.color,
              spreadRadius: s.spreadRadius + (s.blurRadius / 6).clamp(1.0, 3.0),
              blurStyle: s.blurStyle));
        }
      } else {
        out.add(Shadow(
            color: s.color,
            offset: s.offset == Offset.zero ? const Offset(0, 1) : s.offset));
      }
    }
    return out.cast<T>();
  }
}

class RefinedFinish extends ThemeExtension<RefinedFinish> {
  const RefinedFinish({required this.enabled});
  final bool enabled;

  static bool of(BuildContext context) =>
      Theme.of(context).extension<RefinedFinish>()?.enabled ?? false;

  @override
  bool operator ==(Object other) =>
      other is RefinedFinish && other.enabled == enabled;

  @override
  int get hashCode => enabled.hashCode;

  static final _applied = <(ThemeData, bool, bool), ThemeData>{};

  /// [base] with the finish. The same inputs give the same ThemeData object:
  /// the button styles below hold closures, which never compare equal, so a
  /// fresh theme on every build made `Theme` rebuild everything under it
  /// (the TV home screen's own Theme: a 1.2 s frame on a group change on the
  /// Homatics, 2026-11-12).
  ///
  /// [quiet] = Focus style Quiet ([FocusLook]): the finish stays off (no
  /// gloss, bevel or reflection), buttons take the quiet focus, and every
  /// widget under the theme reads [FocusLook.of].
  static ThemeData apply(ThemeData base, bool enabled, {bool quiet = false}) {
    final key = (base, enabled, quiet);
    final cached = _applied[key];
    if (cached != null) return cached;
    if (_applied.length >= 16) _applied.clear();
    return _applied[key] = _apply(base, enabled && !quiet, quiet);
  }

  static ThemeData _apply(ThemeData base, bool enabled, bool quiet) {
    final result = base.copyWith(extensions: [
      ...base.extensions.values
          .where((value) => value is! RefinedFinish && value is! FocusLook),
      RefinedFinish(enabled: enabled),
      FocusLook(quiet: quiet),
    ]);
    if (quiet) return _quietButtons(result);
    if (!enabled) return result;
    const panel = Color(0xEE24272D);
    return result.copyWith(
      dialogTheme: base.dialogTheme.copyWith(
          backgroundColor: panel, surfaceTintColor: Colors.transparent),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
          backgroundColor: panel,
          modalBackgroundColor: panel,
          surfaceTintColor: Colors.transparent),
      popupMenuTheme: base.popupMenuTheme
          .copyWith(color: panel, surfaceTintColor: Colors.transparent),
      filledButtonTheme: FilledButtonThemeData(
          style: _button(base.filledButtonTheme.style, base.colorScheme)),
      outlinedButtonTheme: OutlinedButtonThemeData(
          style: _button(base.outlinedButtonTheme.style, base.colorScheme)),
      textButtonTheme: TextButtonThemeData(
          style: _button(base.textButtonTheme.style, base.colorScheme)),
      iconButtonTheme: IconButtonThemeData(
          style: _button(base.iconButtonTheme.style, base.colorScheme)),
    );
  }

  /// Quiet: a focused button gets the light tint, white text and a thin
  /// off-white outline; no accent fill, border or glow.
  static ThemeData _quietButtons(ThemeData base) => base.copyWith(
        focusColor: FocusLook.tint,
        filledButtonTheme:
            FilledButtonThemeData(style: _quiet(base.filledButtonTheme.style)),
        outlinedButtonTheme: OutlinedButtonThemeData(
            style: _quiet(base.outlinedButtonTheme.style)),
        textButtonTheme:
            TextButtonThemeData(style: _quiet(base.textButtonTheme.style)),
        iconButtonTheme:
            IconButtonThemeData(style: _quiet(base.iconButtonTheme.style)),
      );

  static ButtonStyle _quiet(ButtonStyle? original) {
    bool on(Set<WidgetState> s) =>
        s.contains(WidgetState.focused) && !s.contains(WidgetState.disabled);
    return (original ?? const ButtonStyle()).copyWith(
      backgroundColor: WidgetStateProperty.resolveWith((s) => on(s)
          ? FocusLook.tint
          : original?.backgroundColor?.resolve(s)),
      foregroundColor: WidgetStateProperty.resolveWith((s) => on(s)
          ? FocusLook.text
          : original?.foregroundColor?.resolve(s)),
      iconColor: WidgetStateProperty.resolveWith(
          (s) => on(s) ? FocusLook.text : original?.iconColor?.resolve(s)),
      side: WidgetStateProperty.resolveWith((s) => on(s)
          ? const BorderSide(color: FocusLook.outline, width: 1.5)
          : original?.side?.resolve(s)),
      overlayColor: WidgetStateProperty.resolveWith((s) => on(s)
          ? Colors.transparent
          : original?.overlayColor?.resolve(s)),
      elevation: WidgetStateProperty.resolveWith(
          (s) => on(s) ? 0 : original?.elevation?.resolve(s)),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
    );
  }

  static ButtonStyle _button(ButtonStyle? original, ColorScheme scheme) =>
      (original ?? const ButtonStyle()).copyWith(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          // A light glass sheen; the gold is the border and text. The old
          // gold-on-grey fill read as a muddy "pastel selector" (owner,
          // 2026-11-10, Network folder's From phone).
          if (states.contains(WidgetState.focused) &&
              !states.contains(WidgetState.disabled)) {
            return Colors.white.withValues(alpha: 0.10);
          }
          return original?.backgroundColor?.resolve(states);
        }),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.focused)) return Colors.transparent;
          return original?.overlayColor?.resolve(states);
        }),
      );

  /// Brighter top reflections, bevelled rims and layered depth. Original
  /// border padding/radii are retained; dense guide cells stay focus-only.
  static BoxDecoration decorate(BuildContext context, BoxDecoration original,
      {bool focused = false, bool artwork = false, bool focusOnly = false}) {
    if (!of(context) || (focusOnly && !focused)) return original;
    // OLED black: a box the remote isn't on keeps no glass (artwork keeps
    // its shadow).
    if (!focused &&
        !artwork &&
        original.image == null &&
        (OledBlack.of(context) || DeepBlue.of(context))) {
      return original;
    }
    final translucent = RefinedFinishBackdrop.of(context);
    // Every glass row, tile and button: Apple TV draws them sharp.
    final shadows = GlassBlur.shadows(<BoxShadow>[
      if (focused)
        BoxShadow(
            color: Theme.of(context)
                .colorScheme
                .primary
                .withValues(alpha: translucent ? 0.12 : 0.42),
            blurRadius: 19,
            spreadRadius: 1),
      BoxShadow(
          color: Colors.black.withValues(
              alpha: translucent
                  ? (focused ? 0.08 : 0.05)
                  : (focused ? 0.65 : 0.4)),
          blurRadius: focused ? 18 : 11,
          offset: Offset(0, focused ? 7 : 4)),
    ])!;
    if (artwork || original.image != null) {
      return original.copyWith(boxShadow: shadows);
    }
    final base = surface(context, original.color ?? Colors.black);
    // Apple TV: no blur behind the glass ([GlassBlur.cheapShadows]), so its
    // light layers read as grey slabs with a grey outline (owner's photo,
    // 2026-11-30: "the groups their grey shadow pops a lot more"): the
    // bevel and the rim at about half strength there.
    final flat = GlassBlur.cheapShadows;
    final tint = Color.alphaBlend(
        Theme.of(context)
            .colorScheme
            .primaryContainer
            .withValues(alpha: focused ? 0.19 : 0.025),
        base);
    // Preserve the bevel/reflection colours without laying an opaque panel
    // over the live picture. The column already supplies a readable dark scrim.
    Color reflection(Color color, double alpha) =>
        translucent ? color.withValues(alpha: alpha) : color;
    final painted = original.copyWith(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          reflection(
              Color.alphaBlend(
                  Colors.white.withValues(
                      alpha: focused
                          ? (flat ? 0.16 : 0.25)
                          : (flat ? 0.07 : 0.15)),
                  tint),
              focused ? 0.32 : 0.18),
          reflection(
              Color.alphaBlend(
                  Colors.white.withValues(alpha: flat ? 0.03 : 0.055), tint),
              focused ? 0.24 : 0.10),
          reflection(tint, focused ? 0.22 : 0.08),
          reflection(
              Color.alphaBlend(Colors.black.withValues(alpha: 0.18), base),
              focused ? 0.28 : 0.12),
        ],
        stops: const [0, 0.09, 0.30, 1],
      ),
      boxShadow: shadows,
    );
    return _GlassDecoration(painted,
        rim: focused ? (flat ? 0.5 : 0.68) : (flat ? 0.16 : 0.32));
  }

  /// Always provide a foreground decoration so the image subtree keeps its slot
  /// when toggled. Only edge reflections are painted over artwork, never blur.
  static BoxDecoration artworkRim(BuildContext context, BorderRadius radius,
      {bool focused = false}) {
    final base = BoxDecoration(borderRadius: radius);
    return of(context)
        ? _GlassDecoration(base, rim: focused ? 0.7 : 0.32)
        : base;
  }

  /// Readable over a bright video frame; does not sample the native video plane.
  static Color surface(BuildContext context, Color original) {
    if (!of(context)) return original;
    // Low-alpha white/accent fills were designed over OLED black. Resolve that
    // appearance first; raising their alpha directly would create a white panel.
    // Deep blue: the glass is a see-through navy, never a grey-black slab
    // (owner's 1354 photo).
    if (DeepBlue.of(context)) {
      return Color.alphaBlend(original, DeepBlue.panel).withValues(
          alpha: RefinedFinishBackdrop.of(context)
              ? math.min(original.a, 0.20)
              : DeepBlue.panelAlpha);
    }
    final resolved = Color.alphaBlend(original, const Color(0xFF14171C));
    // Apple TV (no blur behind it): half the cool grey-blue lift, so panels
    // stay dark glass instead of grey slabs (owner's photo, 2026-11-30).
    final tinted = Color.alphaBlend(
        GlassBlur.cheapShadows
            ? const Color(0x137C8CA4)
            : const Color(0x267C8CA4),
        resolved);
    return tinted.withValues(
        alpha: RefinedFinishBackdrop.of(context)
            ? math.min(original.a, 0.20)
            : math.max(original.a, 0.78));
  }

  @override
  RefinedFinish copyWith({bool? enabled}) =>
      RefinedFinish(enabled: enabled ?? this.enabled);

  @override
  RefinedFinish lerp(covariant RefinedFinish? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

/// Local finish for controls over full-screen live video. Always keep this
/// scope mounted; changing its flag must not reparent focusable descendants.
class RefinedFinishBackdrop extends InheritedWidget {
  const RefinedFinishBackdrop(
      {super.key, required this.translucent, required super.child});
  final bool translucent;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<RefinedFinishBackdrop>()
          ?.translucent ??
      false;

  @override
  bool updateShouldNotify(RefinedFinishBackdrop oldWidget) =>
      translucent != oldWidget.translucent;
}

/// A BoxDecoration with a painted bevel, not a layout-affecting extra border.
class _GlassDecoration extends BoxDecoration {
  _GlassDecoration(this.base, {required this.rim})
      : super(
            color: base.color,
            image: base.image,
            border: base.border,
            borderRadius: base.borderRadius,
            boxShadow: base.boxShadow,
            gradient: base.gradient,
            backgroundBlendMode: base.backgroundBlendMode,
            shape: base.shape);
  final BoxDecoration base;
  final double rim;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _GlassPainter(this, onChanged);

  @override
  bool operator ==(Object other) =>
      other is _GlassDecoration && super == other && rim == other.rim;
  @override
  int get hashCode => Object.hash(super.hashCode, rim);
}

class _GlassPainter extends BoxPainter {
  _GlassPainter(this.glass, VoidCallback? onChanged)
      : basePainter = glass.base.createBoxPainter(onChanged),
        super(onChanged);
  final _GlassDecoration glass;
  final BoxPainter basePainter;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    basePainter.paint(canvas, offset, configuration);
    final size = configuration.size;
    if (size == null || size.shortestSide < 5) return;
    final rect = offset & size;
    final radius = glass.borderRadius
            ?.resolve(configuration.textDirection ?? TextDirection.ltr) ??
        BorderRadius.zero;
    Path edge(double inset) => Path()
      ..addPath(
          glass.shape == BoxShape.circle
              ? (Path()
                ..addOval(Rect.fromCircle(
                    center: rect.center,
                    radius: size.shortestSide / 2 - inset)))
              : (Path()..addRRect(radius.toRRect(rect.deflate(inset)))),
          Offset.zero);
    final highlight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: glass.rim),
            Colors.white.withValues(alpha: glass.rim * 0.32),
            Colors.white.withValues(alpha: 0.035),
            Colors.white.withValues(alpha: glass.rim * 0.45)
          ],
          stops: const [
            0,
            0.35,
            0.7,
            1
          ]).createShader(rect);
    canvas.drawPath(edge(0.85), highlight);
    canvas.drawPath(
        edge(2.25),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6
          ..color = Colors.white.withValues(alpha: glass.rim * 0.16));
  }

  @override
  void dispose() {
    basePainter.dispose();
    super.dispose();
  }
}
