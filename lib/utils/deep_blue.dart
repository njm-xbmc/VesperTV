// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

/// Settings > Appearance > Look > Deep blue (owner, 2026-12-18: "use the
/// original non frost theme and create a deep blue toggle for it which takes
/// the black and make it deep sky blue. Add some shooting stars or golden
/// stars in there to keep our originality"). On, under this scope:
/// - the page background is a night sky: navy at the edges, a deep sky blue
///   where the light is, small golden stars baked into it once and now and
///   then a shooting star (`DeepBlueBackdrop`);
/// - the glass of Refined finish, the guide's dark blocks and the top pill
///   are [panelFill] (navy, see-through) instead of black;
/// - a row the remote isn't on has no box, wash or shadow (OLED black's
///   rule: the tabs and groups read like the guide's channel names).
/// Focus highlights, gold accents, group colours and live styles stay as
/// they are. Never with Frost or OLED black (`AppPreferences.deepBlueOn`).
/// The TV home and Home set the scope; Settings pages read the preference
/// ([effective]).
library;

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../services/app_preferences.dart';

class DeepBlue extends InheritedWidget {
  const DeepBlue({super.key, required this.on, required super.child});

  final bool on;

  /// The night sky's colours: the edges, the middle, where the light is
  /// (a step darker after the owner's 1354 photo: "a bit darker").
  static const navy = Color(0xFF020716);
  static const night = Color(0xFF061740);
  static const sky = Color(0xFF0C2E63);

  /// What was a near-black box on the original look (the guide's blocks on
  /// now, its search / day buttons, Refined finish's glass, the top pill):
  /// a darker navy, see-through ([panelAlpha]) so the sky shows a little.
  static const panel = Color(0xFF040F2C);
  static const panelAlpha = 0.62;
  static Color get panelFill => panel.withValues(alpha: panelAlpha);

  /// Gold stars, white-gold shooting stars.
  static const gold = Color(0xFFF2C45A);
  static const paleGold = Color(0xFFFFF1C9);

  /// Whether the scope above [context] is on (false without one).
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DeepBlue>()?.on ?? false;

  /// The scope, or without one the viewer's setting (Settings pages are
  /// routes of their own, outside the TV home's scope).
  static bool effective(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DeepBlue>();
    if (scope != null) return scope.on;
    // watch, not select: select asserts inside a LayoutBuilder (CLAUDE.md
    // §10 (14)). Null = no AppPreferences above (a widget test).
    return context.watch<AppPreferences?>()?.deepBlueOn ?? false;
  }

  @override
  bool updateShouldNotify(DeepBlue oldWidget) => on != oldWidget.on;
}
