// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
//
// B2B VESPER TV: the Haven theme, carried over from the B2B FORGE TV build:
// a purple-to-magenta glow behind the TV screen, soft filled tiles in the
// guide and lists, and a violet-to-pink focus instead of outlines.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_preferences.dart';
import '../widgets/baked_backdrop.dart';

class HavenLook {
  HavenLook._();

  static const id = 'haven';

  static const violet = Color(0xFF8B5CF6);
  static const pink = Color(0xFFEC4899);
  static const lilac = Color(0xFFA78BFA);
  static const text = Color(0xFFF8F4FF);

  /// Forge Haven's backdrop stops (deep indigo, plum, magenta).
  static const backdrop = [Color(0xFF0D0A21), Color(0xFF280E40), Color(0xFF761E62)];

  /// The violet-to-pink focus fill.
  static const focusGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [violet, pink],
  );

  /// A tile the remote isn't on.
  static Color tile({bool now = false}) =>
      Colors.white.withValues(alpha: now ? 0.11 : 0.06);

  static List<BoxShadow> glow() =>
      [BoxShadow(color: pink.withValues(alpha: 0.40), blurRadius: 14)];

  /// The Haven theme is the one in use (Settings > Appearance > Look).
  static bool on(BuildContext context) {
    try {
      return Provider.of<AppPreferences>(context, listen: false).palette.id == id;
    } catch (_) {
      return false;
    }
  }

  /// The whole-screen glow, baked once into a small image (full-screen
  /// gradients are expensive on TV boxes).
  static Widget background() => const BakedBackdrop(layers: [
        BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: backdrop,
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        // Darkens the bottom so the guide's rows read well over it.
        BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00000000), Color(0x66000000)],
          ),
        ),
      ]);
}
