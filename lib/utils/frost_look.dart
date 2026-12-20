// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

/// Settings > Appearance > Look > Frost theme (owner, 2026-12-14: users find
/// VesperTV "not very modern"; mockups C:/Users/aarse/frost-mockups). On,
/// under this scope (the TV home and Home set it):
/// - the page is a soft glow in the theme's colours, or the viewer's Home
///   wallpaper, blurred once ([FrostBackdrop]);
/// - the columns, the guide and the tab pill sit on frosted glass panels
///   ([FrostGlass]): a see-through tint over the already blurred page, an
///   edge light, never a live blur;
/// - the focused row / programme / tab is a solid white tile, the selected
///   one a lighter glass tile;
/// - the guide is flat (TiviMate-like): square blocks, a light tint, 2 px
///   apart, the focused channel's row a touch lighter.
/// Cards and posters keep their gold ring. Focus style Quiet keeps its own
/// focus look. Off = today's screens, untouched. Per viewer.
library;

import 'package:flutter/widgets.dart';

class FrostScope extends InheritedWidget {
  const FrostScope({super.key, required this.on, required super.child});

  final bool on;

  /// Whether the scope above [context] is on (false without one).
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostScope>()?.on ?? false;

  @override
  bool updateShouldNotify(FrostScope oldWidget) => on != oldWidget.on;
}

/// The frost look's colours.
abstract final class Frost {
  /// The focused tile.
  static const focusFill = Color(0xFAFFFFFF);

  /// Text on the focused tile.
  static const onFocus = Color(0xFF17171C);

  /// Dim text on the focused tile (counts, times).
  static const onFocusDim = Color(0x9917171C);

  /// A guide block (TiviMate-like): flat, a light tint.
  static const block = Color(0x14FFFFFF);

  /// A guide block over full-screen video (the panel there is smoked).
  static const blockOnVideo = Color(0x1FFFFFFF);

  /// The focused channel's row in the guide.
  static const focusedRow = Color(0x12FFFFFF);

  /// Lines inside a panel (guide ruler, channel column).
  static const line = Color(0x1FFFFFFF);

  /// [accent] deep enough to read on the white tile (icons there).
  static Color ink(Color accent) {
    final hsl = HSLColor.fromColor(accent);
    return hsl
        .withLightness((hsl.lightness * 0.62).clamp(0.18, 0.42))
        .withSaturation((hsl.saturation * 1.05).clamp(0.0, 1.0))
        .toColor();
  }
}
