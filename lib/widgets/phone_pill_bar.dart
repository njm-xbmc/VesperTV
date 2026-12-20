import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import '../services/app_preferences.dart';
import '../utils/desktop_platform.dart';
import '../utils/frost_look.dart';
import '../utils/oled_black.dart';
import '../utils/deep_blue.dart';
import '../utils/refined_finish.dart';
import 'frost_glass.dart';

/// Settings > Appearance > Look > Frosted tab bar (owner, 2026-12-03, a
/// photo of a music app on an iPhone: "I like how this app's home bar is
/// frosted but see through ... both our phone platforms as an option"). The
/// tab pills at the bottom of a phone ([PhonePillBar]: the TV home's tabs,
/// the Media Hub's) turn to see-through frosted glass and the page scrolls
/// on under them ([PhonePillLayout]). Phones only: a live blur over a page
/// is what weak TV boxes can't afford (CLAUDE.md §10 frame cost (13)).
class FrostedTabBar {
  FrostedTabBar._();

  /// Where the setting exists: an Android phone or an iPhone (touch, not a
  /// TV). Never a TV box, an Apple TV or a computer.
  static bool device({required bool television}) =>
      !television && !isDesktopTarget && !isAppleTv;

  /// The viewer turned it on, on a [device] that has it.
  static bool on(AppPreferences? prefs) =>
      prefs != null &&
      device(television: prefs.isTelevision) &&
      prefs.frostedTabBar;
}

/// One slot of a [PhonePillBar].
class PhonePillItem {
  const PhonePillItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
}

/// One slot's look: an icon over a short label, lit when [selected]. The
/// tab pill ([PhonePillBar]) and the phone player's pill (`PlayerPill`)
/// draw their slots with it, so both look the same.
class PhonePillSlot extends StatelessWidget {
  const PhonePillSlot({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.iconColor,
    this.detail,
    this.semanticLabel,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  /// The icon's own colour when not [selected] (a gold star, the red LIVE
  /// dot); white70 when null.
  final Color? iconColor;

  /// A short value under the label in the accent colour ("+150 ms").
  final String? detail;

  /// What a screen reader says; [label] when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            // A lighter bubble of the same glass, not a grey one.
            color: selected
                ? Colors.white.withValues(alpha: 0.10)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
                color: selected
                    ? Colors.white.withValues(alpha: 0.18)
                    : Colors.transparent),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 24,
                  color:
                      selected ? scheme.primary : iconColor ?? Colors.white70),
              const SizedBox(height: 3),
              // Shrinks a long label to fit its slot ("Sports Trak" was
              // cut to "Sports T…" on a narrow phone) instead of an
              // ellipsis.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                          color: selected ? Colors.white : Colors.white70,
                          fontSize: 11.5,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500)),
                ),
              ),
              if (detail case final detail?)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(detail,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(color: scheme.primary, fontSize: 9.5)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The pill's own shape: dark glass (owner, 2026-11-30, a photo of the
/// Apple TV: "Can the pill be more of a frosted/glass type of pill". The
/// white wash it had read as a grey slab, more so on an Apple TV showing
/// its menus in Dolby Vision.) A see-through dark body, lighter at the top,
/// a soft sheen inside the top and a bright rim along the top edge fading
/// down the sides. No blur: the same on every device, and free on Apple TV,
/// where every video frame redraws the whole screen. (Phones can ask for a
/// real frosted one: [frosted].)
class PhonePillShell extends StatelessWidget {
  const PhonePillShell(
      {super.key, required this.child, this.frosted = false, this.glass});

  final Widget child;

  /// A page's own glass ([PillGlass], V-Musik's Look settings); null = the
  /// app's look above ([frosted]).
  final PillGlass? glass;

  /// See-through frosted glass (phones, [FrostedTabBar]): the page under the
  /// pill shows through blurred ([frostSigma]) under a lighter dark tint
  /// (~35 % at the top, ~50 % at the bottom, so the labels stay readable
  /// over a bright poster), with a thin light edge all round. One
  /// BackdropFilter clipped to the pill, in its own RepaintBoundary, nothing
  /// animated; no drop shadow (it would darken the glass from below). Off
  /// wherever live blurs are ([GlassBlur.backdrop]): the tint alone.
  final bool frosted;

  static const radius = 34.0;

  /// How much the frosted pill blurs the page under it.
  static const frostSigma = 24.0;

  @override
  Widget build(BuildContext context) {
    if (glass case final glass?) return _own(glass);
    if (frosted) {
      final shape = BorderRadius.circular(radius);
      return RepaintBoundary(
        child: ClipRRect(
          borderRadius: shape,
          child: BackdropFilter(
            enabled: GlassBlur.backdrop,
            filter: ImageFilter.blur(sigmaX: frostSigma, sigmaY: frostSigma),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x592B3039), Color(0x800D0F13)],
                ),
                borderRadius: shape,
              ),
              child: _glass(const _GlassRimPainter(radius, frosted: true)),
            ),
          ),
        ),
      );
    }
    // Frost theme (the TV home's top pill): the baked glass panel.
    if (FrostScope.of(context)) {
      return FrostGlass(
        kind: FrostKind.panel,
        radius: radius,
        child: ClipRRect(
            borderRadius: BorderRadius.circular(radius - 1), child: child),
      );
    }
    // OLED black (the TV home's top pill): black with its light edge, no
    // glass gradient, sheen or shadow. Same widgets either way.
    final oled = OledBlack.of(context);
    // Deep blue: the same, in its navy (owner's 1354 photo: the pill was
    // still grey/black).
    final deepBlue = !oled && DeepBlue.of(context);
    return Container(
      decoration: oled || deepBlue
          ? BoxDecoration(
              color: deepBlue ? DeepBlue.panelFill : Colors.black,
              borderRadius: BorderRadius.circular(radius))
          : BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x9E2B3039), Color(0xB80D0F13)],
              ),
              borderRadius: BorderRadius.circular(radius),
              // No blurred shadow on Apple TV (GlassBlur.shadows).
              boxShadow: GlassBlur.shadows(const [
                BoxShadow(color: Colors.black54, blurRadius: 14),
              ]),
            ),
      child: _glass(const _GlassRimPainter(radius), sheen: !oled && !deepBlue),
    );
  }

  Widget _glass(_GlassRimPainter rim, {bool sheen = true}) => CustomPaint(
        painter: sheen ? const _GlassSheenPainter(radius) : null,
        foregroundPainter: rim,
        child: ClipRRect(
            borderRadius: BorderRadius.circular(radius - 1), child: child),
      );

  /// [glass]: the same two looks (frosted or not), with its blur, how much
  /// of the dark glass colour, a tint mixed in, and the light edge on or off.
  Widget _own(PillGlass glass) {
    final shape = BorderRadius.circular(radius);
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        for (final c in glass.frost
            ? const [Color(0x592B3039), Color(0x800D0F13)]
            : const [Color(0x9E2B3039), Color(0xB80D0F13)])
          glass.colourOf(c)
      ],
    );
    final inside = ClipRRect(
        borderRadius: BorderRadius.circular(radius - 1), child: child);
    final lit = glass.edgeLight
        ? CustomPaint(
            painter: const _GlassSheenPainter(radius),
            foregroundPainter: _GlassRimPainter(radius, frosted: glass.frost),
            child: inside)
        : inside;
    if (glass.frost) {
      return RepaintBoundary(
        child: ClipRRect(
          borderRadius: shape,
          child: BackdropFilter(
            enabled: GlassBlur.backdrop && glass.blur > 0,
            filter: ImageFilter.blur(sigmaX: glass.blur, sigmaY: glass.blur),
            child: DecoratedBox(
              decoration:
                  BoxDecoration(gradient: gradient, borderRadius: shape),
              child: lit,
            ),
          ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: shape,
        boxShadow: GlassBlur.shadows(const [
          BoxShadow(color: Colors.black54, blurRadius: 14),
        ]),
      ),
      child: lit,
    );
  }
}

/// A page's own glass for [PhonePillShell] (owner, 2026-12-05, after a music
/// app's Glass page: V-Musik's Look settings).
@immutable
class PillGlass {
  const PillGlass({
    this.frost = true,
    this.blur = PhonePillShell.frostSigma,
    this.colour = 1,
    this.tint,
    this.edgeLight = true,
  });

  /// See-through: the page under the bar shows through blurred.
  final bool frost;

  /// How much it blurs ([frost]).
  final double blur;

  /// How much of the glass's dark colour: 1 = the app's, lower = clearer.
  final double colour;

  /// A colour mixed into the glass; null = none.
  final Color? tint;

  /// The light along the top edge and the sheen inside it.
  final bool edgeLight;

  /// One of the glass's two gradient colours with [colour] and [tint].
  Color colourOf(Color base) {
    final tint = this.tint;
    final mixed = tint == null
        ? base.withValues(alpha: 1)
        : Color.lerp(base.withValues(alpha: 1), tint, 0.45)!;
    return mixed.withValues(alpha: (base.a * colour).clamp(0.0, 1.0));
  }

  @override
  bool operator ==(Object other) =>
      other is PillGlass &&
      other.frost == frost &&
      other.blur == blur &&
      other.colour == colour &&
      other.tint == tint &&
      other.edgeLight == edgeLight;

  @override
  int get hashCode => Object.hash(frost, blur, colour, tint, edgeLight);
}

/// Light falling on the top of the pill's glass (under its slots).
class _GlassSheenPainter extends CustomPainter {
  const _GlassSheenPainter(this.radius);
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final top = Rect.fromLTWH(0, 0, size.width, size.height * 0.55);
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(
        rect, Radius.circular(math.min(radius, size.height / 2))));
    canvas.drawRect(
        top,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x17FFFFFF), Color(0x00FFFFFF)],
          ).createShader(top));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlassSheenPainter old) => old.radius != radius;
}

/// The glass edge: bright along the top, fading down the sides, a faint
/// catch of light along the bottom. [frosted]: a thin light edge all round
/// (over a busy page the sides have to show too).
class _GlassRimPainter extends CustomPainter {
  const _GlassRimPainter(this.radius, {this.frosted = false});
  final double radius;
  final bool frosted;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final r = math.min(radius, size.height / 2);
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(0.6), Radius.circular(r - 0.6)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: frosted
                ? const [
                    Color(0x8CFFFFFF),
                    Color(0x3DFFFFFF),
                    Color(0x29FFFFFF),
                    Color(0x3DFFFFFF),
                  ]
                : const [
                    Color(0x73FFFFFF),
                    Color(0x1FFFFFFF),
                    Color(0x0DFFFFFF),
                    Color(0x24FFFFFF),
                  ],
            stops: const [0, 0.45, 0.8, 1],
          ).createShader(rect));
  }

  @override
  bool shouldRepaint(_GlassRimPainter old) =>
      old.radius != radius || old.frosted != frosted;
}

/// Portrait phone: the floating tab bar under the pages (streaming-app
/// style). The TV home's tabs (Home, TV, Movies...) and the Media Hub's
/// (Movies, TV Shows, Sources...) share it, so both look the same.
class PhonePillBar extends StatelessWidget {
  const PhonePillBar({
    super.key,
    required this.items,
    this.padding = const EdgeInsets.fromLTRB(0, 6, 0, 8),
    this.frosted = false,
    this.glass,
    this.bottomMinimum = 0,
  });

  final List<PhonePillItem> items;
  final EdgeInsets padding;

  /// See-through frosted glass ([PhonePillShell.frosted]).
  final bool frosted;

  /// A page's own glass ([PhonePillShell.glass]).
  final PillGlass? glass;

  /// The least room under the pill, at the screen's bottom edge: the margin
  /// the screen's own SafeArea gave it before the page ran on under the
  /// pill ([PhonePillLayout]), so it keeps its place either way.
  final double bottomMinimum;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: bottomMinimum),
      child: Padding(
        padding: padding,
        child: PhonePillShell(
          frosted: frosted,
          glass: glass,
          child: Row(children: [
            for (final item in items)
              Expanded(
                child: PhonePillSlot(
                  icon: item.icon,
                  label: item.label,
                  selected: item.selected,
                  onTap: item.onTap,
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

/// A small pill floating just above the tab pill ([PhonePillBar]) with the
/// choices of the tab on screen: On Demand's Movies / Series / Favourites
/// (owner, 2026-12-11: "the same thing as TV pill. on demand with the two
/// options as sub menus"). The same glass and slots as the tab pill, one
/// slot wide enough for its label; centred.
class PhonePillSubBar extends StatelessWidget {
  const PhonePillSubBar({
    super.key,
    required this.items,
    this.frosted = false,
    this.glass,
  });

  final List<PhonePillItem> items;
  final bool frosted;
  final PillGlass? glass;

  /// A choice's slot: the tab pill's slot width on a 390 px phone with six
  /// slots, a little more for "Favourites".
  static const slotWidth = 88.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // Never wider than the screen minus the tab pill's own margins.
    final each = math.min(slotWidth, (width - 24) / math.max(1, items.length));
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 6, 0, 0),
      child: Center(
        child: PhonePillShell(
          frosted: frosted,
          glass: glass,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (final item in items)
              SizedBox(
                width: each,
                child: PhonePillSlot(
                  icon: item.icon,
                  label: item.label,
                  selected: item.selected,
                  onTap: item.onTap,
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

/// A phone page and its tab pill ([PhonePillBar]) at the bottom. Off: the
/// page ends above the pill, as it always did. [frosted]: the page runs on
/// down behind the see-through pill and its lists end above it: like
/// Scaffold's `extendBody`, the page's MediaQuery bottom padding is the
/// pill's height (lists with no padding of their own add it themselves),
/// and [PhonePillInset] says it to lists that set their own padding. The
/// pill is laid out first, so the page knows its height in the same frame.
/// Same widgets either way: turning it on or off never remounts the page.
class PhonePillLayout extends StatelessWidget {
  const PhonePillLayout({
    super.key,
    required this.body,
    required this.pill,
    this.frosted = false,
  });

  final Widget body;
  final Widget pill;
  final bool frosted;

  @override
  Widget build(BuildContext context) => CustomMultiChildLayout(
        delegate: _PillLayoutDelegate(frosted: frosted),
        children: [
          LayoutId(
            id: _PillPart.body,
            child: LayoutBuilder(builder: (context, constraints) {
              final covered = constraints is _UnderPillConstraints
                  ? constraints.pillHeight
                  : 0.0;
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: covered > 0
                    ? media.copyWith(
                        padding: media.padding.copyWith(bottom: covered))
                    : media,
                child: PhonePillInset(height: covered, child: body),
              );
            }),
          ),
          // Painted last: over the page.
          LayoutId(id: _PillPart.pill, child: pill),
        ],
      );
}

/// How much of a page's bottom the frosted tab pill covers
/// ([PhonePillLayout]); 0 anywhere else. A list with its own bottom padding
/// adds it, so its last row still scrolls up above the pill.
class PhonePillInset extends InheritedWidget {
  const PhonePillInset({super.key, required this.height, required super.child});

  final double height;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PhonePillInset>()?.height ?? 0;

  @override
  bool updateShouldNotify(PhonePillInset oldWidget) =>
      height != oldWidget.height;
}

enum _PillPart { body, pill }

class _PillLayoutDelegate extends MultiChildLayoutDelegate {
  _PillLayoutDelegate({required this.frosted});

  final bool frosted;

  @override
  void performLayout(Size size) {
    final pill = layoutChild(
        _PillPart.pill,
        BoxConstraints(
            minWidth: size.width,
            maxWidth: size.width,
            maxHeight: size.height));
    final top = math.max(0.0, size.height - pill.height);
    positionChild(_PillPart.pill, Offset(0, top));
    layoutChild(
        _PillPart.body,
        frosted
            ? _UnderPillConstraints(
                width: size.width,
                height: size.height,
                pillHeight: size.height - top)
            : BoxConstraints.tightFor(width: size.width, height: top));
    positionChild(_PillPart.body, Offset.zero);
  }

  @override
  bool shouldRelayout(_PillLayoutDelegate oldDelegate) =>
      oldDelegate.frosted != frosted;
}

/// The whole height, and how much of it the pill covers (Scaffold's own
/// body constraints carry its bottom bar's height the same way).
class _UnderPillConstraints extends BoxConstraints {
  const _UnderPillConstraints({
    required double width,
    required double height,
    required this.pillHeight,
  }) : super(
            minWidth: width,
            maxWidth: width,
            minHeight: height,
            maxHeight: height);

  final double pillHeight;

  @override
  bool operator ==(Object other) =>
      other is _UnderPillConstraints &&
      super == other &&
      other.pillHeight == pillHeight;

  @override
  int get hashCode => Object.hash(super.hashCode, pillHeight);
}
