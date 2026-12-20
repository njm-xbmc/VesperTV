// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding;

/// Settings > Appearance > Look > Posters > Make it your own: how the
/// movie / show cards look everywhere titles sit in rows and grids (TV home
/// Movies / TV Shows / Favourites, Home, Expand catalog, Search, Media Hub).
///
/// Every value is a step index, so the remote moves one step at a time and
/// a saved value can never be out of range. The defaults are today's look:
/// size 100 %, corners 10 px, 12 px between cards, titles shown.
///
/// [PosterCard]'s sizes read [current] (one static field, no listener per
/// card); screens rebuild when `AppPreferences.posterLook` changes.
@immutable
class PosterLook {
  const PosterLook({
    this.sizeStep = defaultSizeStep,
    this.cornerStep = defaultCornerStep,
    this.spacingStep = defaultSpacingStep,
    this.showTitles = true,
    this.widthStep = defaultShapeStep,
    this.heightStep = defaultShapeStep,
  });

  /// Card size in percent of today's card (owner, 2026-12-12: up to 150 %).
  /// The screens make room for the biggest (the Media Hub's hero shrinks);
  /// only a phone caps it ([phoneMaxPercent]).
  static const sizeSteps = [70, 80, 90, 100, 110, 120, 130, 140, 150];
  static const defaultSizeStep = 3;

  /// Card width / height on top of the size, in percent: a poster slimmer,
  /// wider, taller or shorter than its shape (both shapes). The title row
  /// follows the size only.
  static const shapeSteps = [
    -30,
    -25,
    -20,
    -15,
    -10,
    -5,
    0,
    5,
    10,
    15,
    20,
    25,
    30
  ];
  static const defaultShapeStep = 6;

  /// Corner radius of the artwork, in logical pixels (today: 10).
  static const cornerSteps = [0.0, 4.0, 7.0, 10.0, 14.0, 18.0, 24.0];
  static const defaultCornerStep = 3;

  /// Space between two cards, in logical pixels (today: 6 + 6).
  static const spacingSteps = [4.0, 8.0, 12.0, 16.0, 22.0, 28.0, 36.0];
  static const defaultSpacingStep = 2;

  final int sizeStep;
  final int cornerStep;
  final int spacingStep;
  final bool showTitles;
  final int widthStep;
  final int heightStep;

  static const standard = PosterLook();

  /// The look in use. AppPreferences sets it (start, profile switch, Apply).
  static PosterLook current = standard;

  int get sizePercent => sizeSteps[_clamp(sizeStep, sizeSteps.length)];

  int get widthPercent => shapeSteps[_clamp(widthStep, shapeSteps.length)];
  int get heightPercent => shapeSteps[_clamp(heightStep, shapeSteps.length)];

  /// The size drawn: [sizePercent], except on a phone ([phoneMaxPercent]).
  double get scale =>
      (_onPhone ? math.min(sizePercent, phoneMaxPercent) : sizePercent) / 100;

  /// Card width / height factors (1.0 = the shape as it is). A phone never
  /// draws taller cards.
  double get widthFactor => 1 + widthPercent / 100;
  double get heightFactor =>
      1 + (_onPhone ? math.min(heightPercent, 0) : heightPercent) / 100;

  /// A phone (shortest side under 500, either way up) draws at most this
  /// size and no taller cards: on its side it is ~390 high, and the Media
  /// Hub's rows there have ~230 px under the slim hero (a 150 % + 30 %
  /// card is 279 with its title). Every other screen makes room instead.
  static const phoneMaxPercent = 120;

  static bool get _onPhone {
    // The binding's dispatcher (a test's view sizes go through it).
    final Iterable<ui.FlutterView> views;
    try {
      views = WidgetsBinding.instance.platformDispatcher.views;
    } catch (_) {
      return false;
    }
    if (views.isEmpty) return false;
    final view = views.first;
    final ratio = view.devicePixelRatio;
    if (ratio <= 0) return false;
    final side = view.physicalSize.shortestSide / ratio;
    return side > 0 && side < 500;
  }

  /// The last size step this screen draws: the page's slider stops there
  /// (every step but on a phone).
  static int get screenMaxSizeStep {
    if (!_onPhone) return sizeSteps.length - 1;
    var step = 0;
    for (var i = 0; i < sizeSteps.length; i++) {
      if (sizeSteps[i] <= phoneMaxPercent) step = i;
    }
    return step;
  }

  double get radius => cornerSteps[_clamp(cornerStep, cornerSteps.length)];
  double get gap => spacingSteps[_clamp(spacingStep, spacingSteps.length)];

  /// [gap] minus today's 12 px: what layout math that had "+ 12" between
  /// cards adds now. Grids add it between rows too.
  double get extraGap => gap - 12;

  bool get isStandard => this == standard;

  /// A banner above rows of cards ([usual] high, in [available] for banner +
  /// rows), given a focused row needs [need] and [standardNeed] at the
  /// standard look. It gives up only what the cards grew past the standard
  /// look, and only what the rows lack: the standard look always keeps
  /// [usual] exactly, even where the first row already peeked under the
  /// banner. Never under [min]; under [hideBelow] = 0 (no banner).
  static double fitBanner({
    required double usual,
    required double available,
    required double need,
    required double standardNeed,
    double min = 0,
    double hideBelow = 0,
  }) {
    if (!available.isFinite) return usual;
    final growth = need - standardNeed;
    if (growth <= 0) return usual;
    final lacking = usual - (available - need);
    if (lacking <= 0) return usual;
    final height = usual - math.min(growth, lacking);
    if (height < hideBelow) return 0;
    return math.max(height, min);
  }

  /// Today's card at 100 % (see PosterCard's history notes).
  static const double baseWidth = 84;
  static const double basePosterHeight = 120;
  static const double baseTitleHeight = 30;
  static const double baseSourceHeight = 14;

  /// Wide cards (Posters: Wide) are this much taller than the posters.
  static const double wideStyleScale = 1.1;

  /// The TV home's rows on a portrait phone draw wide cards at this much
  /// of their size: about 1.8 across a 390 px screen at size 100 % (a whole
  /// 235 px card + its gap showed one and a sliver). The Posters page's
  /// preview draws them the same.
  static const double phoneWideRowFit = 0.85;

  double get width => baseWidth * scale * widthFactor;
  double get posterHeight => basePosterHeight * scale * heightFactor;

  /// 0 with Show titles off: the card ends under its artwork.
  double get titleHeight => showTitles ? baseTitleHeight * scale : 0;
  double get height => posterHeight + titleHeight;

  /// 16:9 at the size, then the width factor (the height factor makes it
  /// taller, not wider).
  double get wideCardWidth => basePosterHeight * scale * 16 / 9 * widthFactor;
  double get wideStylePosterHeight => posterHeight * wideStyleScale;
  double get wideStyleWidth =>
      basePosterHeight * scale * wideStyleScale * 16 / 9 * widthFactor;
  double get wideStyleHeight =>
      wideStylePosterHeight + titleHeight * wideStyleScale;

  /// Where a grid of wide cards uses [phoneWideGrid]: a portrait phone
  /// (under 600 wide, taller than wide), or a [handheld] one on its side
  /// (shortest side under 500). Never a TV box or a computer (pass
  /// handheld false there): their grids stay as they were.
  static bool phoneWideGridScreen(ui.Size size, {required bool handheld}) =>
      (size.width < 600 && size.height > size.width) ||
      (handheld && size.shortestSide < 500);

  /// A phone's grid of wide cards (Posters: Wide; Expand catalog, Media
  /// Hub's Expand catalog; [phoneWideGridScreen]). Elsewhere these grids
  /// count their columns as SliverGridDelegateWithMaxCrossAxisExtent does
  /// and squeeze each card into its cell; a 390 px phone has room for one
  /// whole 16:9 card, which the delegate squeezed narrower under the same
  /// height. Here: as many columns as the delegate's count, at least
  /// [minColumns], and [fit] = the factor the wide sizes are drawn at so
  /// each card fills its cell at its own shape. [width] = the line's room,
  /// [cardWidth] = the wide card's width, [gap] = its own padding,
  /// [spacing] = between cells.
  static ({int columns, double fit}) phoneWideGrid({
    required double width,
    required double cardWidth,
    required double gap,
    required double spacing,
    int minColumns = 2,
  }) {
    if (width <= 0 || cardWidth <= 0) return (columns: minColumns, fit: 1);
    final columns =
        math.max(minColumns, (width / (cardWidth + gap + spacing)).ceil());
    final cell = (width - spacing * (columns - 1)) / columns;
    return (
      columns: columns,
      fit: math.max(0.2, (cell - gap) / cardWidth),
    );
  }

  static int _clamp(int step, int length) => step.clamp(0, length - 1);

  PosterLook copyWith({
    int? sizeStep,
    int? cornerStep,
    int? spacingStep,
    bool? showTitles,
    int? widthStep,
    int? heightStep,
  }) =>
      PosterLook(
        sizeStep: _clamp(sizeStep ?? this.sizeStep, sizeSteps.length),
        cornerStep: _clamp(cornerStep ?? this.cornerStep, cornerSteps.length),
        spacingStep:
            _clamp(spacingStep ?? this.spacingStep, spacingSteps.length),
        showTitles: showTitles ?? this.showTitles,
        widthStep: _clamp(widthStep ?? this.widthStep, shapeSteps.length),
        heightStep: _clamp(heightStep ?? this.heightStep, shapeSteps.length),
      );

  /// Stored as one small JSON object per profile; null / unreadable =
  /// [standard].
  static PosterLook decode(String? raw) {
    if (raw == null || raw.isEmpty) return standard;
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return standard;
      int step(String key, int fallback, int length) {
        final v = map[key];
        return v is int ? _clamp(v, length) : fallback;
      }

      return PosterLook(
        sizeStep: step('size', defaultSizeStep, sizeSteps.length),
        cornerStep: step('corners', defaultCornerStep, cornerSteps.length),
        spacingStep: step('spacing', defaultSpacingStep, spacingSteps.length),
        showTitles: map['titles'] is bool ? map['titles'] as bool : true,
        widthStep: step('width', defaultShapeStep, shapeSteps.length),
        heightStep: step('height', defaultShapeStep, shapeSteps.length),
      );
    } catch (_) {
      return standard;
    }
  }

  String encode() => jsonEncode({
        'size': sizeStep,
        'corners': cornerStep,
        'spacing': spacingStep,
        'titles': showTitles,
        'width': widthStep,
        'height': heightStep,
      });

  @override
  bool operator ==(Object other) =>
      other is PosterLook &&
      other.sizeStep == sizeStep &&
      other.cornerStep == cornerStep &&
      other.spacingStep == spacingStep &&
      other.showTitles == showTitles &&
      other.widthStep == widthStep &&
      other.heightStep == heightStep;

  @override
  int get hashCode => Object.hash(
      sizeStep, cornerStep, spacingStep, showTitles, widthStep, heightStep);

  @override
  String toString() =>
      'PosterLook($sizePercent % w$widthPercent h$heightPercent, corners $radius, gap $gap, titles $showTitles)';
}
