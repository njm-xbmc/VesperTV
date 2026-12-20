// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../models/archive_models.dart';
import '../utils/image_urls.dart';
import 'hd_network_image.dart';
import 'poster_card.dart';

/// Wide pictures that didn't load, so a card doesn't ask for them again at
/// every focus. An address the server says is not there (404 / 410) is left
/// alone for the run; anything else (a dropped network) only for a while.
abstract final class DeadArt {
  static const keepFor = Duration(minutes: 10);

  /// Address -> when it failed; null = gone for the run.
  static final _failed = <String, DateTime?>{};

  /// Tests: the clock.
  @visibleForTesting
  static DateTime Function() now = DateTime.now;

  @visibleForTesting
  static void clear() => _failed.clear();

  static void mark(String url, {bool gone = false}) {
    if (_failed.containsKey(url) && _failed[url] == null) return;
    if (_failed.length >= 500) _failed.remove(_failed.keys.first);
    _failed[url] = gone ? null : now();
  }

  static bool contains(String url) {
    if (!_failed.containsKey(url)) return false;
    final at = _failed[url];
    if (at == null || now().difference(at) < keepFor) return true;
    _failed.remove(url);
    return false;
  }
}

/// Where a Media Hub title's wide picture comes from: the list's
/// `background`, and when that one doesn't load, the add-on's own `/meta/`
/// answer for the title. Bingecat guesses a MetaHub address for a title it
/// has no picture for, and that one is a 404 (Kal-el23, 2026-12-14).
abstract final class HubBackdrops {
  /// Bumped when a picture died or `/meta/` answered: the page's backdrop
  /// picks again.
  static final changes = ValueNotifier<int>(0);

  /// What `/meta/` said for a title, kept for the run (null: nothing else).
  static final _fromMeta = <String, String?>{};
  static final _asking = <String, Future<String?>>{};

  @visibleForTesting
  static void clear() {
    _fromMeta.clear();
    _asking.clear();
    DeadArt.clear();
  }

  static String _key(ArchiveMeta meta) => '${meta.wire}:${meta.id}';

  static String? _usable(String? url) =>
      url == null || url.isEmpty || DeadArt.contains(url) ? null : url;

  /// The wide picture known to be worth showing for [meta], or null.
  static String? pick(ArchiveMeta meta) =>
      _usable(meta.backgroundUrl) ?? _usable(_fromMeta[_key(meta)]);

  /// Whether a card of [meta] could still get one.
  static bool mayHave(ArchiveMeta meta) =>
      pick(meta) != null || !_fromMeta.containsKey(_key(meta));

  /// The other address [fetch] (the add-on's `/meta/`) gives for [meta].
  static Future<String?> fromMeta(
      ArchiveMeta meta, Future<ArchiveMeta?> Function() fetch) {
    final key = _key(meta);
    if (_fromMeta.containsKey(key)) return Future.value(_fromMeta[key]);
    return _asking[key] ??= () async {
      try {
        var url = (await fetch())?.backgroundUrl;
        if (url == meta.backgroundUrl) url = null;
        _fromMeta[key] = url;
        changes.value++;
        return url;
      } catch (_) {
        // Not an answer (no network): asked again at another focus.
        return null;
      } finally {
        _asking.remove(key);
      }
    }();
  }

  /// The page's backdrop didn't load ([url]). Called while building.
  static void failed(String url) {
    if (DeadArt.contains(url)) return;
    DeadArt.mark(url);
    WidgetsBinding.instance.addPostFrameCallback((_) => changes.value++);
  }
}

/// The Send log's line for a wide picture that didn't load: the server's
/// name or what kind of address it is, never the address (an add-on's carries
/// the viewer's token).
String describeArtAddress(String url) {
  if (url.startsWith('//')) return 'no scheme';
  final uri = Uri.tryParse(url);
  if (uri == null) return 'not an address';
  if (!uri.hasScheme) return url.startsWith('/') ? 'relative' : 'not a link';
  if (uri.scheme != 'http' && uri.scheme != 'https') {
    return 'scheme ${uri.scheme}';
  }
  return uri.host;
}

/// The pictures a Media Hub card shows once it turns wide (the backdrop and
/// the title logo), loaded while the remote rests on its poster.
///
/// The card used to widen first and only then download them: on a Fire
/// Stick it grew as an empty box for about 0.3 s, the logo popped in, then
/// the picture faded in (LOG-Y7F953 video, 2026-12-04). The Media Hub tab
/// and collection pages start this [warmAfter] into the rest (fast scrolling
/// asks nothing) and widen the card once [ready] says the backdrop is in:
/// it opens with its picture already drawn. A backdrop that can't load keeps
/// the poster.
class WideCardArt {
  WideCardArt.load(
    BuildContext context, {
    required String? backdrop,
    Future<String?> Function()? otherBackdrop,
    String? logo,
    double? width,
    String source = '',
  }) {
    width ??= PosterCard.wideCardWidth;
    final decodeWidth = PosterCard.wideArtDecodeWidth(context, width);
    // The backdrop is asked for first; the logo's hold is read only after it.
    ready = _whenReady(context, backdrop, otherBackdrop, decodeWidth, source);
    final logoUrl = logo;
    _logo = logoUrl == null || logoUrl.isEmpty
        ? null
        : _hold(context, logoUrl, ImageKind.poster,
            PosterCard.wideLogoDecodeWidth(context, width));
    unawaited(ready.then((ok) => _result = ok));
  }

  /// The backdrop that loaded (null until [ready] says true).
  String? get url => _url;
  String? _url;

  /// How long the remote rests on a card before its pictures are asked for.
  static const warmAfter = Duration(milliseconds: 300);

  /// Longest wait for the title logo once the backdrop is in: a slow or
  /// missing logo never holds the card back for long.
  static const logoGrace = Duration(seconds: 1);

  /// Tests: stands in for the download of one picture (true = loaded). The
  /// suite's config makes every picture load at once.
  @visibleForTesting
  static Future<bool> Function(String url)? debugLoad;

  /// Tests: the HTTP status of a picture [debugLoad] refused.
  @visibleForTesting
  static int? Function(String url)? debugStatus;

  _Hold? _backdrop;
  _Hold? _logo;

  /// True once a backdrop is in memory (the logo too, or it took longer
  /// than [logoGrace]); false when none of them can load or [release] came
  /// first.
  late final Future<bool> ready;
  bool? _result;

  /// [ready]'s answer, or null while it is still loading.
  bool? get result => _result;

  Future<bool> _whenReady(
      BuildContext context,
      String? backdrop,
      Future<String?> Function()? otherBackdrop,
      int decodeWidth,
      String source) async {
    Future<bool> tryOne(String? candidate) async {
      if (candidate == null ||
          candidate.isEmpty ||
          DeadArt.contains(candidate) ||
          _released ||
          !context.mounted) {
        return false;
      }
      final hold = _backdrop =
          _hold(context, candidate, ImageKind.backdrop, decodeWidth);
      final ok = await hold.loaded;
      // Released while loading: the answer says nothing about the picture.
      if (_released) return false;
      if (ok) {
        _url = candidate;
        return true;
      }
      final status = hold.status;
      DeadArt.mark(candidate, gone: status == 404 || status == 410);
      HubBackdrops.changes.value++;
      debugPrint('WideArt: backdrop did not load'
          '${source.isEmpty ? '' : ' ($source)'}: '
          '${describeArtAddress(candidate)}'
          '${status == null ? '' : ' HTTP $status'}');
      hold.release();
      return false;
    }

    if (!await tryOne(backdrop)) {
      if (_released || otherBackdrop == null) return false;
      if (!await tryOne(await otherBackdrop())) return false;
    }
    final logo = _logo;
    if (logo != null) {
      await logo.loaded.timeout(logoGrace, onTimeout: () => false);
    }
    return !_released;
  }

  bool _released = false;

  /// Another card took the focus or the page left: the image cache may drop
  /// the pictures again.
  void release() {
    _released = true;
    _backdrop?.release();
    _logo?.release();
  }

  static _Hold _hold(
      BuildContext context, String url, ImageKind kind, int decodeWidth) {
    final fake = debugLoad;
    if (fake != null) return _Hold(fake(url), null, debugStatus?.call(url));
    final hold = HdImageHold.load(context,
        url: url, kind: kind, decodeWidth: decodeWidth);
    return _Hold(hold.loaded, hold);
  }
}

class _Hold {
  _Hold(this.loaded, this.hold, [this._status]);
  final Future<bool> loaded;
  final HdImageHold? hold;
  final int? _status;

  /// The server's answer to a picture that didn't load, when it gave one.
  int? get status => _status ?? hold?.status;
  void release() => hold?.release();
}
