// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/sports.dart';
import '../screens/walkthrough/walkthrough_motion.dart';
import '../utils/focus_look.dart';
import '../utils/refined_finish.dart' show GlassBlur;
import 'sports_widgets.dart' show sportsTeamColor;

/// The colour game card (owner, 2026-12-14, his mockup of Home's Today's
/// games: "more colorful with the teams colours", then "a premium feel", and
/// from three looks "the C option with the B style logos at the back"): both
/// teams' own colours blurred behind smoky glass, each team's logo large and
/// faint behind the glass on its own side, the real logos and their codes in
/// front, the time or the score in the dark middle. The away side (the app's
/// first team) is on the left. Home's Today's games and Sports Trak's cards
/// both use it; a game without both colours in the feed (fights, golf,
/// racing, TheSportsDB's leagues) keeps the old look ([TeamCardColors.of] is
/// null).
///
/// Frame cost (CLAUDE.md section 10): the colours are painted ONCE per pair
/// and size into a small image, the glass once per size for every card
/// ([TeamMatchBackground]); the card's content sits in its own layer, and
/// only the focused card animates: the walkthrough's light runs once along
/// its edge ([TeamCardSweep]), nothing repeats.

class TeamCardColors {
  const TeamCardColors._(this.away, this.home);

  /// [SportsGame.first] (the away side, left) and [SportsGame.second].
  final Color away, home;

  /// Charcoal both sides: a game the feed gives no colours for, drawn on a
  /// card that needs a pair anyway (the guide's game poster).
  static const plain = TeamCardColors._(Color(0xFF34373D), Color(0xFF2A2D33));

  /// Two colours closer than this (CIE76 distance in Lab, ~2.3 = just
  /// noticeable) read as one team on a TV: Heat (98002e) and Bulls (ce1141)
  /// are 12 apart, Leafs and Lightning the same blue.
  static const similar = 28.0;

  /// Below this chroma (Lab) a colour reads as grey, black or white.
  static const neutral = 15.0;

  /// The card's two colours, or null for today's look. Both teams' own
  /// colours when they look different. When they look alike, the most
  /// colourful pair that does look different, either team taking its second
  /// colour (76ers red against Magic blue, as in the owner's mockup, not navy
  /// against grey); grey / black / white only when no real colour works
  /// (Heat and Bulls are both red: one goes black).
  static TeamCardColors? of(SportsGame g) {
    if (g.league.kind != SportsKind.team || g.isEventOnly) return null;
    final a = sportsTeamColor(g.first.color);
    final h = sportsTeamColor(g.second.color);
    if (a == null || h == null) return null;
    if (distance(a, h) >= similar) return TeamCardColors._(a, h);
    final aAlt = sportsTeamColor(g.first.altColor);
    final hAlt = sportsTeamColor(g.second.altColor);
    var best = (a, h);
    var bestScore = double.negativeInfinity;
    // Home changing first, then away, then both: the first of equal scores
    // wins.
    for (final (away, home, changes) in [
      if (hAlt != null) (a, hAlt, 1),
      if (aAlt != null) (aAlt, h, 1),
      if (aAlt != null && hAlt != null) (aAlt, hAlt, 2),
    ]) {
      if (distance(away, home) < similar) continue;
      // Real colours (not grey / black / white) first, then the fewest
      // changes, the home team changing first (Heat red, Bulls black).
      final real =
          (chroma(away) >= neutral ? 1 : 0) + (chroma(home) >= neutral ? 1 : 0);
      final score = real * 10.0 - changes;
      if (score > bestScore) {
        bestScore = score;
        best = (away, home);
      }
    }
    return TeamCardColors._(best.$1, best.$2);
  }

  /// How colourful a colour looks (Lab chroma): 0 for grey, black, white.
  static double chroma(Color c) {
    final l = _lab(c);
    return math.sqrt(l[1] * l[1] + l[2] * l[2]);
  }

  /// A team colour as the card shows it, so no card shouts: white and light
  /// grey become silver, yellow and other light colours a deep gold-like
  /// tone, black a charcoal (black is invisible on a dark card).
  static Color tone(Color c) {
    final k = chroma(c);
    final lum = c.computeLuminance();
    if (k < neutral) {
      if (lum > 0.3) return const Color(0xFF8C939B); // silver
      if (lum < 0.02) return const Color(0xFF34373D); // charcoal
      return c;
    }
    final hsl = HSLColor.fromColor(c);
    if (lum > 0.4) {
      return hsl
          .withLightness(math.min(hsl.lightness, 0.42))
          .withSaturation(hsl.saturation * 0.85)
          .withHue(hsl.hue > 40 && hsl.hue < 70 ? 48 : hsl.hue)
          .toColor();
    }
    return c;
  }

  /// CIE76 colour distance (Lab, D65): how far apart two colours look.
  static double distance(Color a, Color b) {
    final p = _lab(a), q = _lab(b);
    final dl = p[0] - q[0], da = p[1] - q[1], db = p[2] - q[2];
    return math.sqrt(dl * dl + da * da + db * db);
  }

  static List<double> _lab(Color c) {
    double lin(double v) => v <= 0.04045
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    final r = lin(c.r), g = lin(c.g), b = lin(c.b);
    final x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047;
    final y = 0.2126 * r + 0.7152 * g + 0.0722 * b;
    final z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883;
    double f(double t) =>
        t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
    final fx = f(x), fy = f(y), fz = f(z);
    return [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)];
  }

  String get key => '${away.toARGB32()}-${home.toARGB32()}';

  @override
  bool operator ==(Object other) =>
      other is TeamCardColors && other.away == away && other.home == home;

  @override
  int get hashCode => Object.hash(away, home);
}

/// The card's background: the two colours (baked per pair and size), the
/// ghost logos, the glass over them (baked once per size: the same for
/// every card). [bands] (Sports Trak's card): a little darker along the top
/// and the bottom for its league / status line and its channel line.
class TeamMatchBackground extends StatelessWidget {
  const TeamMatchBackground(
      {super.key, required this.colors, this.game, this.bands = false});

  final TeamCardColors colors;
  final SportsGame? game;
  final bool bands;

  /// The ghost logos' opacity under the glass (the owner's pick, 18 %; the
  /// glass over them takes about a third of it).
  static const ghostStrength = 0.18;

  /// Tests: the baked images' keys (colours: the pair; glass: "glass").
  @visibleForTesting
  static Iterable<String> get debugBaked => _BakedLayerState._cache.keys;

  /// The most baked images kept (the oldest go).
  static const bakedMax = _BakedLayerState._max;

  @override
  Widget build(BuildContext context) {
    final g = game;
    return LayoutBuilder(builder: (context, constraints) {
      final h = constraints.maxHeight;
      return Stack(clipBehavior: Clip.hardEdge, children: [
        Positioned.fill(child: _BakedLayer(colors: colors, bands: bands)),
        if (g != null) ..._ghosts(g, h),
        Positioned.fill(child: _BakedLayer(bands: bands)),
      ]);
    });
  }

  /// Each team's logo very large, faint and a touch blurred, bleeding off
  /// its own side, behind the glass.
  static List<Widget> _ghosts(SportsGame g, double h) {
    final ghost = h * 1.55;
    // Apple TV draws no blur (GlassBlur.cheapShadows): the ghost stays sharp.
    Widget one(SportsTeam t) => GlassBlur.cheapShadows
        ? _GhostLogo(team: t)
        : ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 1.2, sigmaY: 1.2),
            child: _GhostLogo(team: t));
    return [
      Positioned(
          left: -ghost * 0.42,
          top: (h - ghost) / 2,
          width: ghost,
          height: ghost,
          child: one(g.first)),
      Positioned(
          right: -ghost * 0.42,
          top: (h - ghost) / 2,
          width: ghost,
          height: ghost,
          child: one(g.second)),
    ];
  }
}

/// A team's logo very large and faint (ESPN's dark-background version, like
/// the real one), decoded once at [px] for every card it shows on.
class _GhostLogo extends StatelessWidget {
  const _GhostLogo({required this.team});
  final SportsTeam team;

  static const px = 128;
  static final _tint =
      Colors.white.withValues(alpha: TeamMatchBackground.ghostStrength);

  @override
  Widget build(BuildContext context) {
    final url = sportsLogoUrl(sportsDarkLogoUrl(team.logoUrl) ?? team.logoUrl,
        size: px);
    if (url == null) return const SizedBox.shrink();
    final debug = TeamCardFace.debugImage;
    if (debug != null) {
      return Image(
          image: debug(url),
          fit: BoxFit.contain,
          color: _tint,
          colorBlendMode: BlendMode.modulate,
          errorBuilder: (_, __, ___) => const SizedBox.shrink());
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.contain,
      color: _tint,
      colorBlendMode: BlendMode.modulate,
      memCacheWidth: px,
      errorWidget: (_, __, ___) => const SizedBox.shrink(),
    );
  }
}

/// One baked layer: the colours ([colors] given; smooth, so a quarter of the
/// card's size) or the glass ([colors] null; hairlines and grain, so the
/// card's size, and shared by every card of that size).
class _BakedLayer extends StatefulWidget {
  const _BakedLayer({this.colors, required this.bands});

  final TeamCardColors? colors;
  final bool bands;

  /// The colours' image size relative to the card.
  static const colourScale = 0.25;

  @override
  State<_BakedLayer> createState() => _BakedLayerState();
}

class _BakedLayerState extends State<_BakedLayer> {
  /// The colours of a few dozen pairs (~5 KB each at a quarter size) and the
  /// glass of each card size (Home's, Sports Trak's: ~70-140 KB each).
  static final Map<String, ui.Image> _cache = {};
  static const _max = 64;

  ui.Image? _image;
  String? _key;

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  ui.Image _bake(Size size, String key) {
    final cached = _cache.remove(key);
    if (cached != null) return _cache[key] = cached; // newest last
    final c = widget.colors;
    final scale = c == null ? 1.0 : _BakedLayer.colourScale;
    final w = (size.width * scale).ceil().clamp(8, 1024);
    final h = (size.height * scale).ceil().clamp(8, 1024);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(w / size.width, h / size.height);
    if (c != null) {
      paintTeamColours(canvas, size, c);
    } else {
      paintTeamGlass(canvas, size, bands: widget.bands);
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(w, h);
    picture.dispose();
    while (_cache.length >= _max) {
      _cache.remove(_cache.keys.first)?.dispose();
    }
    return _cache[key] = image;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = constraints.biggest;
      if (!size.isFinite || size.isEmpty) return const SizedBox.shrink();
      final c = widget.colors;
      final key = '${c == null ? 'glass|${widget.bands}' : c.key}|'
          '${size.width.round()}x${size.height.round()}';
      if (key != _key) {
        _key = key;
        _image?.dispose();
        // Our own handle: the cache may drop its one while we still draw.
        _image = _bake(size, key).clone();
      }
      return RawImage(
        image: _image,
        width: size.width,
        height: size.height,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.low,
      );
    });
  }
}

/// The colours behind the glass: each team's, large and blurred.
void paintTeamColours(Canvas canvas, Size size, TeamCardColors c) {
  final w = size.width, h = size.height;
  final rect = Offset.zero & size;
  canvas.drawRect(rect, Paint()..color = const Color(0xFF101217));
  canvas.save();
  canvas.clipRect(rect);
  for (final (colour, at) in [
    (TeamCardColors.tone(c.away), Offset(w * 0.15, h * 0.42)),
    (TeamCardColors.tone(c.home), Offset(w * 0.85, h * 0.58)),
  ]) {
    canvas.drawCircle(
        at,
        w * 0.44,
        Paint()
          ..color = colour
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.14));
  }
  canvas.restore();
}

/// The smoky glass over the colours and the ghost logos: a reflection, the
/// dark middle where the score sits (no box behind text), a faint hairline
/// down the middle, a light edge along the top, a soft vertical shade and
/// fine grain (no banding in the dark gradients on an 8-bit TV panel).
void paintTeamGlass(Canvas canvas, Size size, {bool bands = false}) {
  final w = size.width, h = size.height;
  final rect = Offset.zero & size;
  canvas.drawRect(rect, Paint()..color = const Color(0x520B0C10));
  canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(w * 0.3, h), const [
          Color(0x1AFFFFFF),
          Color(0x00FFFFFF),
        ], const [
          0.0,
          0.5
        ]));
  canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(Offset(w / 2, h * 0.5), w * 0.34, const [
          Color(0x52000000),
          Color(0x00000000),
        ]));
  final x = w / 2;
  for (final (from, to) in [(0.0, 0.34), (1.0, 0.66)]) {
    canvas.drawLine(
        Offset(x, h * from),
        Offset(x, h * to),
        Paint()
          ..strokeWidth = 0.6
          ..shader = ui.Gradient.linear(Offset(x, h * from), Offset(x, h * to),
              const [Color(0x1AFFFFFF), Color(0x00FFFFFF)]));
  }
  canvas.drawLine(
      Offset(w * 0.06, 0.6),
      Offset(w * 0.94, 0.6),
      Paint()
        ..strokeWidth = 1
        ..shader = ui.Gradient.linear(
            Offset(w * 0.06, 0),
            Offset(w * 0.94, 0),
            const [Color(0x00FFFFFF), Color(0x66FFFFFF), Color(0x00FFFFFF)],
            const [0.0, 0.5, 1.0]));
  canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), const [
          Color(0x0AFFFFFF),
          Color(0x00FFFFFF),
          Color(0x2E000000),
        ], const [
          0.0,
          0.45,
          1.0
        ]));
  if (bands) {
    canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h * 0.26),
        Paint()
          ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h * 0.26),
              const [Color(0x4D000000), Color(0x00000000)]));
    canvas.drawRect(
        Rect.fromLTWH(0, h * 0.72, w, h * 0.28),
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, h * 0.72), Offset(0, h),
              const [Color(0x00000000), Color(0x66000000)]));
  }
  final r = math.Random(7);
  final light = <Offset>[], dark = <Offset>[];
  final n = (w * h / 9).round();
  for (var i = 0; i < n; i++) {
    (i.isEven ? light : dark)
        .add(Offset(r.nextDouble() * w, r.nextDouble() * h));
  }
  canvas.drawPoints(
      ui.PointMode.points,
      light,
      Paint()
        ..strokeWidth = 1
        ..color = const Color(0x05FFFFFF));
  canvas.drawPoints(
      ui.PointMode.points,
      dark,
      Paint()
        ..strokeWidth = 1
        ..color = const Color(0x09000000));
}

/// The two teams (large logos, their codes) and [middle] (time or score),
/// the one strong element, between them. [sub]: a quiet line under
/// [middle] (a live game's clock / period, "FINAL").
class TeamCardFace extends StatelessWidget {
  const TeamCardFace({
    super.key,
    required this.game,
    required this.colors,
    required this.middle,
    this.sub,
    this.logoSize = 50,
    this.codeSize = 10.5,
    this.middleSize = 20,
  });

  final SportsGame game;
  final TeamCardColors colors;
  final String middle;
  final String? sub;
  final double logoSize, codeSize, middleSize;

  /// Tests / the render tool: the picture for a logo address (no network).
  @visibleForTesting
  static ImageProvider Function(String url)? debugImage;

  static const _soft = [Shadow(color: Color(0x99000000), blurRadius: 6)];
  static const _tabular = [ui.FontFeature.tabularFigures()];

  /// "7:00 PM": the time strong, "PM" small; "97 – 101": the dash light.
  Widget _main() {
    final strong = TextStyle(
        fontSize: middleSize,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.1,
        color: Colors.white,
        fontFeatures: _tabular,
        shadows: GlassBlur.shadows(_soft));
    final light = strong.copyWith(
        fontWeight: FontWeight.w300, color: const Color(0x99FFFFFF));
    final time =
        RegExp(r'^(\d{1,2}:\d{2})\s?([AaPp]\.?[Mm]\.?)$').firstMatch(middle);
    final score = RegExp(r'^(\S+) – (\S+)$').firstMatch(middle);
    final InlineSpan span = time != null
        ? TextSpan(children: [
            TextSpan(text: time.group(1), style: strong),
            TextSpan(
                text: ' ${time.group(2)!.toUpperCase()}',
                style: strong.copyWith(
                    fontSize: middleSize * 0.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                    color: const Color(0xB3FFFFFF))),
          ])
        : score != null
            ? TextSpan(children: [
                TextSpan(text: score.group(1), style: strong),
                TextSpan(text: ' – ', style: light),
                TextSpan(text: score.group(2), style: strong),
              ])
            : TextSpan(text: middle, style: strong);
    return Text.rich(span, maxLines: 1, softWrap: false);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      // The score / time keeps at least ~38 % of the width.
      final side = width * 0.31;
      final logo = math.min(logoSize, side * 0.86);
      Widget team(SportsTeam t) => SizedBox(
            width: side,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TeamLogoHalo(team: t, size: logo),
              SizedBox(height: logo * 0.1),
              Text(
                  (t.abbreviation.isEmpty ? t.shortName : t.abbreviation)
                      .toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: codeSize,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.8,
                      color: const Color(0xC7FFFFFF),
                      shadows: GlassBlur.shadows(_soft))),
            ]),
          );
      return Row(children: [
        team(game.first),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.025),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _main(),
                if (sub != null && sub!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(sub!.toUpperCase(),
                        maxLines: 1,
                        style: TextStyle(
                            fontSize: codeSize * 0.9,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.2,
                            color: const Color(0x8CFFFFFF),
                            fontFeatures: _tabular,
                            shadows: GlassBlur.shadows(_soft))),
                  ),
              ]),
            ),
          ),
        ),
        team(game.second),
      ]);
    });
  }
}

/// A team's logo on the card. ESPN's dark-background version first (white
/// outlines; the original when there is none), like [SportsLogo]: every
/// card is dark. A soft shade behind it lifts it off the colours.
/// Initials when there's no logo.
class TeamLogoHalo extends StatelessWidget {
  const TeamLogoHalo({super.key, required this.team, required this.size});

  final SportsTeam team;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final px = (size * dpr).round().clamp(64, 200);
    final src = sportsLogoUrl(team.logoUrl, size: px);
    final darkSrc = sportsLogoUrl(sportsDarkLogoUrl(team.logoUrl), size: px);
    final fallback = Center(
        child: Text(
            team.abbreviation.length > 3
                ? team.abbreviation.substring(0, 3)
                : team.abbreviation,
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
                fontSize: size * 0.3,
                shadows: GlassBlur.shadows(TeamCardFace._soft))));
    Widget image(String url, Widget Function() failed) {
      final debug = TeamCardFace.debugImage;
      if (debug != null) {
        return Image(
            image: debug(url),
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, __, ___) => failed());
      }
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.contain,
        memCacheWidth: px,
        filterQuality: FilterQuality.medium,
        fadeInDuration: const Duration(milliseconds: 150),
        errorWidget: (_, __, ___) => failed(),
      );
    }

    final Widget logo = src == null
        ? fallback
        : darkSrc != null
            ? image(darkSrc, () => image(src, () => fallback))
            : image(src, () => fallback);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -size * 0.3,
              top: -size * 0.3,
              right: -size * 0.3,
              bottom: -size * 0.3,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                      colors: [Color(0x47000000), Color(0x00000000)]),
                ),
              ),
            ),
            Positioned.fill(child: logo),
          ]),
    );
  }
}

/// The focused card's highlight on top of its own ring and glow: the setup
/// walkthrough's light ([WalkthroughEdgeSweep]) runs ONCE round the card's
/// edge, slower than the walkthrough's 900 ms so it can be seen (owner,
/// 2026-12-14: "a little slower than the walkthrough"). It starts [delay]
/// after the remote lands (a fast scroll through a row never starts it) and
/// stops when the remote leaves. Quiet focus style and reduced motion: no
/// light ([enabled]).
class TeamCardSweep extends StatefulWidget {
  const TeamCardSweep({
    super.key,
    required this.focused,
    required this.radius,
    required this.child,
  });

  final bool focused;
  final double radius;
  final Widget child;

  /// One round of the light. The owner tunes it here.
  static const duration = Duration(milliseconds: 1600);

  /// How long the remote rests on a card before the light starts.
  static const delay = Duration(milliseconds: 150);

  /// No light in Quiet focus style or with reduced motion (and no glow:
  /// the cards check this too).
  static bool enabled(BuildContext context) =>
      !FocusLook.of(context) && !MediaQuery.disableAnimationsOf(context);

  /// The render tool: the light drawn still at this point of its round.
  @visibleForTesting
  static double? debugAt;

  @override
  State<TeamCardSweep> createState() => _TeamCardSweepState();
}

class _TeamCardSweepState extends State<TeamCardSweep>
    with SingleTickerProviderStateMixin {
  AnimationController? _light;
  Animation<double>? _eased;
  Timer? _start;

  /// The light is going round (its painter is on the card).
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    if (widget.focused) _arm();
  }

  @override
  void didUpdateWidget(TeamCardSweep old) {
    super.didUpdateWidget(old);
    if (widget.focused == old.focused) return;
    widget.focused ? _arm() : _stop();
  }

  void _arm() {
    _start?.cancel();
    _start = Timer(TeamCardSweep.delay, () {
      if (!mounted || !widget.focused || !TeamCardSweep.enabled(context)) {
        return;
      }
      var light = _light;
      if (light == null) {
        light = _light =
            AnimationController(vsync: this, duration: TeamCardSweep.duration)
              ..addStatusListener((s) {
                // Once round, then the painter goes: nothing repeats.
                if (s == AnimationStatus.completed && mounted) {
                  setState(() => _showing = false);
                }
              });
        _eased = CurvedAnimation(parent: light, curve: Curves.easeInOut);
      }
      setState(() => _showing = true);
      light.forward(from: 0);
    });
  }

  void _stop() {
    _start?.cancel();
    _start = null;
    _light?.stop();
    if (_showing) setState(() => _showing = false);
  }

  @override
  void dispose() {
    _start?.cancel();
    _light?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final debugAt = TeamCardSweep.debugAt;
    final Animation<double>? progress = debugAt != null && widget.focused
        ? AlwaysStoppedAnimation(debugAt)
        : (_showing ? _eased : null);
    // The light alone repaints (its own layer); the card under it is drawn
    // once into its own.
    final card = RepaintBoundary(child: widget.child);
    if (progress == null) return card;
    return CustomPaint(
      foregroundPainter: WalkthroughEdgeSweep(
        progress: progress,
        // Near white: it runs over the gold ring.
        color: Color.lerp(
            Theme.of(context).colorScheme.primary, Colors.white, 0.7)!,
        radius: widget.radius,
        reverse: false,
        width: 2,
        glow: 4,
      ),
      child: card,
    );
  }
}
