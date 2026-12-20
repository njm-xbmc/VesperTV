import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart'
    show HttpExceptionWithStatus;

import '../utils/image_urls.dart';
import '../services/image_diagnostics.dart';

/// A [CachedNetworkImage] for posters, backdrops and episode stills that
/// asks TMDB for a rendition sized to [decodeWidth] (see [hdImageUrl]) and
/// falls back to the provider's own [url] if that rendition fails to load.
/// Never use it for channel logos — those aren't TMDB art.
///
/// [decodeWidth] is also the decode cap (`memCacheWidth`, width only, so
/// the aspect ratio is kept — passing a height too stretches the image to
/// the box's shape). Always pass one: an uncapped HD backdrop decodes at
/// full size, which a memory-starved Fire Stick can't afford. Use
/// [cardDecodeWidth] / [screenDecodeWidth] to compute it.
class HdNetworkImage extends StatelessWidget {
  const HdNetworkImage({
    super.key,
    required this.url,
    required this.kind,
    required this.decodeWidth,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.fadeInDuration = const Duration(milliseconds: 500),
    this.errorWidget,
    this.onLoaded,
    this.onFailed,
  });

  final String url;
  final ImageKind kind;
  final int decodeWidth;
  final BoxFit fit;
  final Alignment alignment;
  final Duration fadeInDuration;
  final Widget Function(BuildContext context)? errorWidget;

  /// Called (during build) once the image is available — see [HdSwapImage].
  final VoidCallback? onLoaded;

  /// Called (during build) when neither the HD nor the original URL loads.
  final VoidCallback? onFailed;

  /// Decode width for a fixed-size card: its physical width times
  /// [oversample] (1.2 covers the ~1.1x focus zoom, so the focused card
  /// isn't an upscale of its resting size).
  static int cardDecodeWidth(BuildContext context, double logicalWidth,
          {double oversample = 1.2}) =>
      math.max(
          1,
          (logicalWidth * MediaQuery.of(context).devicePixelRatio * oversample)
              .round());

  /// Decode width for a large surface (hero, backdrop, full-screen
  /// background): its physical width, capped at 1920 on Android (a Fire
  /// Stick's whole 1080p screen) and 3840 elsewhere (a 4K Windows monitor).
  static int screenDecodeWidth(BuildContext context, double logicalWidth) {
    final px = (logicalWidth * MediaQuery.of(context).devicePixelRatio).round();
    return px.clamp(1, Platform.isAndroid ? 1920 : 3840);
  }

  /// Tests: told of every [precache] (url, kind, decode width).
  @visibleForTesting
  static void Function(String url, ImageKind kind, int decodeWidth)?
      debugPrecache;

  /// The provider whose memory-cache entry a [HdNetworkImage] with these
  /// arguments fills: OctoImage wraps the plain provider in a ResizeImage
  /// (width only); a provider `maxWidth` would be a different key.
  @visibleForTesting
  static ImageProvider precacheProvider(
          String url, ImageKind kind, int decodeWidth) =>
      ResizeImage.resizeIfNeeded(decodeWidth, null,
          CachedNetworkImageProvider(hdImageUrl(url, kind, decodeWidth)));

  /// Loads [url] into the image cache the way a [HdNetworkImage] with this
  /// [kind] / [decodeWidth] asks for it (same address, same decode cap), so
  /// it later shows at once. Failures are ignored.
  static Future<void> precache(
      BuildContext context, String url, ImageKind kind, int decodeWidth) async {
    debugPrecache?.call(url, kind, decodeWidth);
    try {
      await precacheImage(precacheProvider(url, kind, decodeWidth), context);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final hd = hdImageUrl(url, kind, decodeWidth);
    Widget fallback(BuildContext c) {
      onFailed?.call();
      return errorWidget?.call(c) ?? const SizedBox.shrink();
    }

    final loaded = onLoaded;
    ImageWidgetBuilder? builder;
    if (loaded != null) {
      builder = (c, provider) {
        loaded();
        return Image(image: provider, fit: fit, alignment: alignment);
      };
    }
    return CachedNetworkImage(
      imageUrl: hd,
      fit: fit,
      alignment: alignment,
      memCacheWidth: decodeWidth,
      fadeInDuration: fadeInDuration,
      imageBuilder: builder,
      errorWidget: (c, failedUrl, error) {
        ImageDiagnostics.failure(failedUrl, error);
        return hd == url
            ? fallback(c)
            // The upgraded rendition failed (a dead path, a CDN hiccup) —
            // the provider's own link may still work.
            : CachedNetworkImage(
                imageUrl: url,
                fit: fit,
                alignment: alignment,
                memCacheWidth: decodeWidth,
                fadeInDuration: fadeInDuration,
                imageBuilder: builder,
                errorWidget: (c2, failedUrl, error) {
                  ImageDiagnostics.failure(failedUrl, error);
                  return fallback(c2);
                },
              );
      },
    );
  }
}

/// [HdNetworkImage] for big surfaces whose image changes in place (the
/// browse hero, a carousel slide whose backdrop arrives late, a detail
/// backdrop): the previous image stays painted underneath until the new
/// one has loaded and faded in, so a swap never flashes an empty frame.
/// Only for opaque `cover` images — a transparent one would show the old
/// picture through it.
class HdSwapImage extends StatefulWidget {
  const HdSwapImage({
    super.key,
    required this.url,
    required this.kind,
    required this.decodeWidth,
    this.alignment = Alignment.center,
    this.fadeInDuration = const Duration(milliseconds: 300),
    this.onFailed,
  });

  /// Called (during build) when the picture doesn't load.
  final VoidCallback? onFailed;

  final String url;
  final ImageKind kind;
  final int decodeWidth;
  final Alignment alignment;
  final Duration fadeInDuration;

  @override
  State<HdSwapImage> createState() => _HdSwapImageState();
}

class _HdSwapImageState extends State<HdSwapImage> {
  /// What was showing before [widget.url] — painted under it until that
  /// one is in. At most one previous image is ever kept (memory).
  String? _previous;
  ImageKind? _previousKind;
  Timer? _dropTimer;

  @override
  void didUpdateWidget(HdSwapImage old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) {
      _dropTimer?.cancel();
      _dropTimer = null;
      _previous = old.url;
      _previousKind = old.kind;
    }
  }

  @override
  void dispose() {
    _dropTimer?.cancel();
    super.dispose();
  }

  /// Called from the new image's builder (i.e. during build) — the drop
  /// itself waits until the fade-in is over.
  void _scheduleDrop() {
    if (_previous == null || _dropTimer != null) return;
    _dropTimer =
        Timer(widget.fadeInDuration + const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _previous = null);
      _dropTimer = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final previous = _previous;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (previous != null)
          HdNetworkImage(
            key: ValueKey('prev:$previous'),
            url: previous,
            kind: _previousKind ?? widget.kind,
            decodeWidth: widget.decodeWidth,
            alignment: widget.alignment,
            fadeInDuration: Duration.zero,
          ),
        HdNetworkImage(
          key: ValueKey(widget.url),
          url: widget.url,
          kind: widget.kind,
          decodeWidth: widget.decodeWidth,
          alignment: widget.alignment,
          fadeInDuration: widget.fadeInDuration,
          onLoaded: _scheduleDrop,
          onFailed: () {
            widget.onFailed?.call();
            _scheduleDrop();
          },
        ),
      ],
    );
  }
}

/// Loads an [HdNetworkImage]'s picture into memory before any widget shows
/// it and keeps it there until [release]: a widget built later with the same
/// url, kind and decode width finds it in the image cache and draws it in its
/// first frame (no empty box, no fade-in). Like the widget, it asks for the
/// TMDB rendition first and the provider's own link when that one fails.
class HdImageHold {
  HdImageHold._();

  /// True once the picture is in memory, false when neither link loaded (or
  /// the hold was released first).
  late final Future<bool> loaded;

  /// The last failed download's HTTP status, when the server answered.
  int? status;

  final List<(ImageStream, ImageStreamListener)> _streams = [];
  final List<Completer<bool>> _pending = [];
  bool _released = false;

  static HdImageHold load(
    BuildContext context, {
    required String url,
    required ImageKind kind,
    required int decodeWidth,
  }) {
    final config = createLocalImageConfiguration(context);
    final hold = HdImageHold._();
    final hd = hdImageUrl(url, kind, decodeWidth);
    hold.loaded = () async {
      if (await hold._listen(config, hd, decodeWidth)) return true;
      if (hd == url || hold._released) return false;
      return hold._listen(config, url, decodeWidth);
    }();
    return hold;
  }

  /// The provider [HdNetworkImage]'s CachedNetworkImage builds (its
  /// memCacheWidth wraps it in a ResizeImage), so both share one cache entry.
  Future<bool> _listen(ImageConfiguration config, String url, int width) {
    final done = Completer<bool>();
    _pending.add(done);
    final stream =
        ResizeImage.resizeIfNeeded(width, null, CachedNetworkImageProvider(url))
            .resolve(config);
    final listener = ImageStreamListener(
      (_, __) {
        if (!done.isCompleted) done.complete(true);
      },
      onError: (error, _) {
        ImageDiagnostics.failure(url, error);
        if (error is HttpExceptionWithStatus) status = error.statusCode;
        if (!done.isCompleted) done.complete(false);
      },
    );
    stream.addListener(listener);
    _streams.add((stream, listener));
    return done.future;
  }

  /// Lets the image cache drop the picture again (a card on screen keeps its
  /// own hold on it).
  void release() {
    if (_released) return;
    _released = true;
    for (final (stream, listener) in _streams) {
      stream.removeListener(listener);
    }
    _streams.clear();
    for (final done in _pending) {
      if (!done.isCompleted) done.complete(false);
    }
    _pending.clear();
  }
}
