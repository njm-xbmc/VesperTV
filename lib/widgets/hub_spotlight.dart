import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/archive_models.dart';
import '../services/app_preferences.dart';
import '../services/hub_digital_releases.dart';
import '../utils/desktop_platform.dart' show isIosTarget;
import '../utils/image_urls.dart';
import '../utils/refined_finish.dart';
import 'baked_backdrop.dart';
import 'card_trailer.dart';
import 'hd_network_image.dart';
import 'ink_layer.dart';
import 'top_notice_overlay.dart';

/// The What's New spotlight: one big framed slide per title (backdrop, logo
/// or title, "Movie · Drama · 2026", the plot, Play and More info), moving on
/// by itself like Netflix's (owner's photo, 2026-11-29: "That's how Netflix
/// does it. And it's a slide show. Build it for tv show also and add an
/// option to show it on home"). Media Hub > Movies / TV Shows and Home.
///
/// Left on Play = the previous slide, Right on More info = the next one; Up
/// / Down go to [onUp] / [onDown] (else the usual traversal). The slides
/// stop moving while the page is covered (TickerMode) and wait a full
/// [advanceEvery] after the remote changed one.
///
/// The remote's Play/Pause with [findTrailer] (owner, 2026-11-30): the
/// slide's trailer plays in it, with sound, over the backdrop and under the
/// text; the slides wait. Play/Pause again, another slide, the remote
/// leaving the slideshow or a page over it = back to the picture.
class HubSpotlight extends StatefulWidget {
  const HubSpotlight({
    super.key,
    required this.items,
    required this.onOpen,
    required this.onPlay,
    this.playFocusNode,
    this.onUp,
    this.onDown,
    this.height = 360,
    this.compact = false,
    this.cut = false,
    this.findTrailer,
    this.trailerFor,
    this.touch,
  });

  /// The titles ([ArchiveService.whatsNewSlides]); the first [maxSlides] are
  /// shown.
  final List<ArchiveMeta> items;
  final void Function(ArchiveMeta meta) onOpen;
  final void Function(ArchiveMeta meta) onPlay;

  /// Play's focus: the page puts the remote here (Down from its top bar).
  final FocusNode? playFocusNode;
  final VoidCallback? onUp;
  final VoidCallback? onDown;
  final double height;

  /// Phones: smaller type, two lines of plot.
  final bool compact;

  /// Change slides at once, no crossfade: Home while its mini player's
  /// video plays on the native surface (two big pictures fading over the
  /// video gave half-drawn frames on the Homatics, CLAUDE.md §10 (16)).
  final bool cut;

  /// The trailer file for a slide ([CardTrailer.findIn]), null = none. Unset
  /// = Play/Pause is the page's (Home presses the focused button).
  final Future<Uri?> Function(ArchiveMeta meta)? findTrailer;

  /// Whether a slide can have a trailer ([findTrailer]); null = every slide.
  /// Apple TV's previews are films only: a show's Play / Pause stays the
  /// page's (its Play button).
  final bool Function(ArchiveMeta meta)? trailerFor;

  /// A Trailer button on the slide (phones / tablets by touch: no remote
  /// Play / Pause there; owner, 2026-12-01). Null = [touchScreen].
  final bool? touch;

  /// iPhone / iPad, or an Android device that isn't a TV.
  static bool touchScreen(BuildContext context) =>
      isIosTarget ||
      (defaultTargetPlatform == TargetPlatform.android &&
          !(context.read<AppPreferences?>()?.isTelevision ?? false));

  static const maxSlides = HubDigitalReleases.slideCount;
  static const advanceEvery = Duration(seconds: 8);

  /// "Movie · Drama · 2026" / "TV Show · New season 3 · Prime Video".
  static String metaLine(ArchiveMeta meta) {
    final note = HubDigitalReleases.noteOf(meta.id);
    final genre = meta.genres.isEmpty ? null : meta.genres.first;
    if (meta.type == ArchiveType.series) {
      final season = note?.season;
      return [
        tr('TV Show'),
        if (season == 1)
          tr('New series')
        else if (season != null)
          tr('New season {n}', {'n': '$season'})
        else if (genre != null)
          genre,
        if (note?.network case final network?) network,
      ].join(' · ');
    }
    // The day it came out on digital (owner, 2026-11-30: "new" must be
    // obvious when it was in theatres months ago), else the year.
    final digital = DateTime.tryParse(note?.date ?? '');
    return [
      tr('Movie'),
      if (genre != null) genre,
      if (digital != null)
        tr('On digital {date}',
            {'date': DateFormat.MMMd(L10n.code).format(digital)})
      else if (meta.year case final year?)
        year,
    ].join(' · ');
  }

  @override
  State<HubSpotlight> createState() => _HubSpotlightState();
}

class _HubSpotlightState extends State<HubSpotlight> {
  int _index = 0;
  Timer? _timer;
  bool _ticking = true;
  final _ownPlay = FocusNode(debugLabel: 'spotlight-play');
  final _more = FocusNode(debugLabel: 'spotlight-more');
  final _trailerButton =
      FocusNode(debugLabel: 'spotlight-trailer', skipTraversal: true);

  /// The slide whose trailer was asked for (looking it up, or playing).
  String? _trailerFor;
  Uri? _trailer;

  /// Bumped to cut to the next slide: a crossfade would keep the trailer (and
  /// its sound) in the slide fading out. A new switcher has no outgoing
  /// slide (a shorter duration wouldn't do: the outgoing slide keeps the
  /// one it came in with).
  int _cuts = 0;

  FocusNode get _play => widget.playFocusNode ?? _ownPlay;

  List<ArchiveMeta> get _slides =>
      widget.items.take(HubSpotlight.maxSlides).toList();

  @override
  void initState() {
    super.initState();
    _arm();
    _play.addListener(_focusMoved);
    _more.addListener(_focusMoved);
  }

  /// The remote left the slideshow: its trailer stops (its sound would
  /// play on under the rows).
  void _focusMoved() {
    if (_trailerFor != null && !_play.hasFocus && !_more.hasFocus) {
      _stopTrailer();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A page pushed over this one: no slide changes behind it.
    final ticking = TickerMode.valuesOf(context).enabled;
    if (ticking != _ticking) {
      _ticking = ticking;
      // A page over the slideshow (More info, the player): no trailer
      // behind it. The build that follows draws the picture again.
      if (!ticking) {
        _trailerFor = null;
        _trailer = null;
      }
      _arm();
    }
  }

  @override
  void didUpdateWidget(HubSpotlight old) {
    super.didUpdateWidget(old);
    if (_index >= _slides.length) _index = 0;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _play.removeListener(_focusMoved);
    _more.removeListener(_focusMoved);
    _ownPlay.dispose();
    _more.dispose();
    _trailerButton.dispose();
    super.dispose();
  }

  void _arm() {
    _timer?.cancel();
    if (!_ticking || _slides.length < 2 || _trailerFor != null) return;
    _timer = Timer.periodic(HubSpotlight.advanceEvery, (_) {
      if (mounted) setState(() => _index = (_index + 1) % _slides.length);
    });
  }

  /// How far the finger went sideways in the swipe under way.
  double _swipe = 0;

  /// A swipe left = the next slide, right = the previous one: a flick, or a
  /// drag of 40 px or more.
  void _swiped(double velocity) {
    final dx = _swipe;
    _swipe = 0;
    if (velocity < -250 || (velocity.abs() < 250 && dx <= -40)) {
      _step(1);
    } else if (velocity > 250 || (velocity.abs() < 250 && dx >= 40)) {
      _step(-1);
    }
  }

  void _step(int delta) {
    final n = _slides.length;
    if (n < 2) return;
    if (_trailer != null) _cuts++;
    _trailerFor = null;
    _trailer = null;
    setState(() => _index = (_index + delta) % n < 0
        ? (_index + delta) % n + n
        : (_index + delta) % n);
    _arm();
  }

  Future<void> _toggleTrailer() async {
    final find = widget.findTrailer;
    final slides = _slides;
    if (find == null || slides.isEmpty) return;
    final meta = slides[_index.clamp(0, slides.length - 1)];
    if (!_canHave(meta)) return;
    if (_trailerFor == meta.id) {
      debugPrint('Spotlight: Play/Pause stops the trailer of ${meta.name}');
      _stopTrailer();
      return;
    }
    debugPrint('Spotlight: Play/Pause asks for the trailer of ${meta.name}');
    setState(() {
      _trailerFor = meta.id;
      _trailer = null;
    });
    _arm(); // The slides wait while it's looked up and plays.
    Uri? uri;
    try {
      uri = await find(meta);
    } catch (e) {
      debugPrint('Spotlight: trailer lookup for ${meta.name} failed: $e');
      uri = null;
    }
    if (!mounted || _trailerFor != meta.id) return;
    if (uri == null) {
      debugPrint('Spotlight: no trailer file for ${meta.name}');
      TopNotice.show(tr('No trailer found for this title.'),
          duration: const Duration(seconds: 3));
      _stopTrailer();
      return;
    }
    setState(() => _trailer = uri);
  }

  void _stopTrailer() {
    if (!mounted) return;
    setState(() {
      _trailerFor = null;
      _trailer = null;
    });
    _arm();
  }

  bool _canHave(ArchiveMeta meta) =>
      widget.findTrailer != null && (widget.trailerFor?.call(meta) ?? true);

  ArchiveMeta? get _current {
    final slides = _slides;
    return slides.isEmpty ? null : slides[_index.clamp(0, slides.length - 1)];
  }

  KeyEventResult _key(KeyEvent event, {required bool play}) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final current = _current;
    if (current != null &&
        _canHave(current) &&
        (key == LogicalKeyboardKey.mediaPlayPause ||
            key == LogicalKeyboardKey.mediaPlay ||
            key == LogicalKeyboardKey.mediaPause)) {
      if (event is KeyDownEvent) unawaited(_toggleTrailer());
      return KeyEventResult.handled;
    }
    if (play && key == LogicalKeyboardKey.arrowLeft && _slides.length > 1) {
      _step(-1);
      return KeyEventResult.handled;
    }
    if (!play && key == LogicalKeyboardKey.arrowRight && _slides.length > 1) {
      _step(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp && widget.onUp != null) {
      widget.onUp!();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown && widget.onDown != null) {
      widget.onDown!();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// The next slide's pictures are loaded while this one shows, at the decode
  /// widths the slide itself uses (the same image-cache entry), so it shows at
  /// once, without the picture fade (OctoImage fades only a picture that wasn't
  /// in memory). Without it a picture arriving late would fade in over the
  /// switcher's crossfade.
  String? _precachedFor;

  void _precacheNext(BuildContext context, double scale) {
    final slides = _slides;
    if (slides.length < 2) return;
    final next = slides[(_index + 1) % slides.length];
    if (_precachedFor == next.id) return;
    _precachedFor = next.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final width = (context.findRenderObject() as RenderBox?)?.size.width ??
          MediaQuery.sizeOf(context).width;
      final back = next.backgroundUrl ?? next.posterUrl;
      final logo = next.logoUrl;
      final backWidth = HdNetworkImage.screenDecodeWidth(context, width);
      final textWidth = width * (width < 600 ? 0.9 : 0.55);
      final logoWidth = (textWidth * 0.75).clamp(120.0, 460.0 * scale);
      final logoDecode = HdNetworkImage.cardDecodeWidth(context, logoWidth);
      if (back != null) {
        unawaited(HdNetworkImage.precache(
            context, back, ImageKind.backdrop, backWidth));
      }
      if (logo != null) {
        unawaited(HdNetworkImage.precache(
            context, logo, ImageKind.poster, logoDecode));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final slides = _slides;
    if (slides.isEmpty) return const SizedBox.shrink();
    final meta = slides[_index.clamp(0, slides.length - 1)];
    final trailer = _trailerFor == meta.id ? _trailer : null;
    final finding = _trailerFor == meta.id && _trailer == null;
    // Sized to the slide: a TV box is 540 points tall (1080p at 2x).
    final scale =
        (widget.height / 380).clamp(0.6, 1.15) * (widget.compact ? 0.85 : 1);
    _precacheNext(context, scale);
    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        child: _Frame(
          focused: () => _play.hasFocus || _more.hasFocus,
          listen: Listenable.merge([_play, _more]),
          // A sideways swipe = the next / previous slide (owner, 2026-12-17:
          // Home's What's New on his phone couldn't be scrolled). Up / down
          // still scrolls the page: only a horizontal drag is taken.
          child: GestureDetector(
            onHorizontalDragStart: (_) => _swipe = 0,
            onHorizontalDragUpdate: (d) => _swipe += d.delta.dx,
            onHorizontalDragEnd: (d) => _swiped(d.primaryVelocity ?? 0),
            child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AnimatedSwitcher(
              key: ValueKey(_cuts),
              duration: widget.cut
                  ? Duration.zero
                  : const Duration(milliseconds: 450),
              child: _Slide(
                key: ValueKey(meta.id),
                meta: meta,
                scale: scale,
                compact: widget.compact || widget.height < 280,
                buttons: Wrap(
                  spacing: 14 * scale,
                  runSpacing: 10 * scale,
                  children: [
                    _SpotButton(
                      focusNode: _play,
                      icon: Icons.play_arrow_rounded,
                      label: tr('Play'),
                      primary: true,
                      scale: scale,
                      onKey: (e) => _key(e, play: true),
                      onTap: () => widget.onPlay(meta),
                    ),
                    _SpotButton(
                      focusNode: _more,
                      icon: Icons.info_outline,
                      label: tr('More info'),
                      scale: scale,
                      onKey: (e) => _key(e, play: false),
                      onTap: () => widget.onOpen(meta),
                    ),
                    if ((widget.touch ?? HubSpotlight.touchScreen(context)) &&
                        _canHave(meta))
                      // Round, icon only: three labelled pills don't fit a
                      // phone's text column.
                      _SpotButton(
                        focusNode: _trailerButton,
                        icon: _trailerFor == meta.id
                            ? Icons.stop_rounded
                            : Icons.movie_outlined,
                        label: tr('Trailer'),
                        iconOnly: true,
                        scale: scale,
                        onKey: (_) => KeyEventResult.ignored,
                        onTap: () => unawaited(_toggleTrailer()),
                      ),
                  ],
                ),
                dots: slides.length > 1
                    ? _Dots(count: slides.length, index: _index)
                    : null,
                finding: finding,
                video: trailer == null
                    ? null
                    : CardTrailer(
                        key: ValueKey(trailer),
                        uri: trailer,
                        onDone: _stopTrailer),
              ),
            ),
          ),
          ),
        ),
      ),
    );
  }
}

/// The white outline while the remote is on the slide (Netflix's).
class _Frame extends StatelessWidget {
  const _Frame(
      {required this.focused, required this.listen, required this.child});

  final bool Function() focused;
  final Listenable listen;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: listen,
        builder: (context, child) => DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: focused() ? Colors.white : Colors.white24,
                width: focused() ? 3 : 1),
          ),
          child: child,
        ),
        child: child,
      );
}

/// The slide's dark side and foot (see [_Slide]).
const List<Decoration> _scrim = [
  BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xE6000000), Color(0x80000000), Color(0x00000000)],
      stops: [0.0, 0.45, 0.8],
    ),
  ),
  BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x00000000), Color(0xB3000000)],
      stops: [0.55, 1.0],
    ),
  ),
];

const List<Shadow> _textShadow = [
  Shadow(color: Color(0xCC000000), offset: Offset(0, 1.5)),
];

class _Slide extends StatelessWidget {
  const _Slide({
    super.key,
    required this.meta,
    required this.scale,
    required this.compact,
    required this.buttons,
    this.dots,
    this.video,
    this.finding = false,
  });

  final ArchiveMeta meta;
  final double scale;
  final bool compact;
  final Widget buttons;
  final Widget? dots;

  /// The trailer playing in the slide (Play/Pause), over the backdrop.
  final Widget? video;

  /// Its trailer is being looked up: a small spinner by the badge.
  final bool finding;

  @override
  Widget build(BuildContext context) {
    final backdrop = meta.backgroundUrl ?? meta.posterUrl;
    // Sharp (no blur): a blurred shadow under every glyph was drawn again
    // on each frame of a slide's fade; the dark side of the slide is under
    // the text anyway.
    const shadow = _textShadow;
    return LayoutBuilder(builder: (context, c) {
      // A narrow slide (a phone, a small window): the text runs wider.
      final textWidth = c.maxWidth * (c.maxWidth < 600 ? 0.9 : 0.55);
      return Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Colors.black),
          if (backdrop != null)
            HdNetworkImage(
              url: backdrop,
              kind: ImageKind.backdrop,
              decodeWidth:
                  HdNetworkImage.screenDecodeWidth(context, c.maxWidth),
              alignment: Alignment.topRight,
              errorWidget: (_) => const SizedBox.shrink(),
            ),
          if (video case final video?) video,
          // Dark behind the text: the two gradients baked into one small
          // image (BakedBackdrop, CLAUDE.md §10 rule 19). Drawn live they
          // cost most of each frame on the Homatics while a slide fades
          // (Home ~50 ms a frame, 2026-12-08).
          const BakedBackdrop(layers: _scrim),
          Positioned(
            left: 28 * scale,
            top: 18 * scale,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              _Badge(label: tr("What's New"), scale: scale),
              if (finding) ...[
                SizedBox(width: 10 * scale),
                SizedBox(
                  width: 14 * scale,
                  height: 14 * scale,
                  child: const CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                ),
              ],
            ]),
          ),
          Positioned(
            left: 28 * scale,
            bottom: 22 * scale,
            width: textWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Title(meta: meta, scale: scale, maxWidth: textWidth),
                SizedBox(height: 10 * scale),
                Text(HubSpotlight.metaLine(meta),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 17 * scale,
                        fontWeight: FontWeight.w600,
                        shadows: GlassBlur.shadows(shadow))),
                if ((meta.description ?? '').isNotEmpty) ...[
                  SizedBox(height: 8 * scale),
                  Text(meta.description!,
                      maxLines: compact ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 15 * scale,
                          height: 1.3,
                          shadows: GlassBlur.shadows(shadow))),
                ],
                SizedBox(height: 16 * scale),
                buttons,
              ],
            ),
          ),
          if (dots case final dots?)
            Positioned(right: 24 * scale, bottom: 26 * scale, child: dots),
        ],
      );
    });
  }
}

/// The title's logo (metahub, by IMDb id), else its name in big letters.
class _Title extends StatelessWidget {
  const _Title(
      {required this.meta, required this.scale, required this.maxWidth});

  final ArchiveMeta meta;
  final double scale;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final name = Text(meta.name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
            color: Colors.white,
            fontSize: 40 * scale,
            height: 1.05,
            fontWeight: FontWeight.w800,
            shadows: GlassBlur.shadows(_textShadow)));
    final logo = meta.logoUrl;
    if (logo == null) return name;
    final width = (maxWidth * 0.75).clamp(120.0, 460.0 * scale);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 110 * scale, maxWidth: width),
      child: HdNetworkImage(
        url: logo,
        kind: ImageKind.poster,
        fit: BoxFit.contain,
        alignment: Alignment.bottomLeft,
        decodeWidth: HdNetworkImage.cardDecodeWidth(context, width),
        errorWidget: (_) => name,
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.scale});

  final String label;
  final double scale;

  @override
  Widget build(BuildContext context) => Container(
        padding:
            EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 4 * scale),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label.toUpperCase(),
            style: TextStyle(
                color: Colors.black,
                fontSize: 12 * scale,
                fontWeight: FontWeight.w800,
                letterSpacing: 1)),
      );
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            Container(
              width: i == index ? 18 : 7,
              height: 7,
              margin: const EdgeInsets.only(left: 5),
              decoration: BoxDecoration(
                color: i == index ? Colors.white : Colors.white38,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      );
}

/// Play / More info: white with dark text when the remote is on it (or a
/// mouse over it), see-through grey otherwise.
class _SpotButton extends StatefulWidget {
  const _SpotButton({
    required this.focusNode,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.onKey,
    required this.scale,
    this.primary = false,
    this.iconOnly = false,
  });

  final FocusNode focusNode;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final KeyEventResult Function(KeyEvent event) onKey;
  final double scale;
  final bool primary;

  /// A round button, the label as its tooltip / spoken name.
  final bool iconOnly;

  @override
  State<_SpotButton> createState() => _SpotButtonState();
}

class _SpotButtonState extends State<_SpotButton> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final lit = _focused || _hovered;
    final s = widget.scale;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, e) => widget.onKey(e),
      child: InkLayer(
        child: InkWell(
          focusNode: widget.focusNode,
          onTap: widget.onTap,
          onFocusChange: (f) => setState(() => _focused = f),
          onHover: (h) => setState(() => _hovered = h),
          borderRadius: BorderRadius.circular(40),
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            padding: widget.iconOnly
                ? EdgeInsets.all(11 * s)
                : EdgeInsets.symmetric(horizontal: 24 * s, vertical: 11 * s),
            decoration: BoxDecoration(
              color: lit
                  ? Colors.white
                  : widget.primary
                      ? Colors.white.withValues(alpha: 0.85)
                      : Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(40),
            ),
            child: widget.iconOnly
                ? Tooltip(
                    message: widget.label,
                    child: Icon(widget.icon,
                        semanticLabel: widget.label,
                        size: 26 * s,
                        color: lit ? Colors.black : Colors.white))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.icon,
                          size: 26 * s,
                          color: lit || widget.primary
                              ? Colors.black
                              : Colors.white),
                      SizedBox(width: 8 * s),
                      Text(widget.label,
                          style: TextStyle(
                              fontSize: 18 * s,
                              fontWeight: FontWeight.w700,
                              color: lit || widget.primary
                                  ? Colors.black
                                  : Colors.white)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
