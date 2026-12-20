// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../l10n/l10n.dart';
import '../../services/app_preferences.dart';
import '../../services/news/news_reader.dart';
import '../../services/news/news_service.dart';
import '../../services/news/news_speech.dart';
import '../../services/news/news_story.dart';
import '../../utils/desktop_platform.dart';
import '../../utils/tv_theme.dart';
import '../../widgets/glass_menu.dart';
import '../../widgets/news_read_button.dart';
import '../../widgets/settings_scaffold.dart';
import 'news_screen.dart' show newsAge;

/// "Read the full story" (owner, 2026-12-15): the article page fetched on
/// demand and its own text shown in a glass reading page (title, byline,
/// date, paragraphs, subheads, its photos and captions). Text follows
/// Interface size. Up / Down scroll a few lines (held = faster), Page Up /
/// Down a screen, always with jumpTo. Back closes it. When the page can't be
/// read here (no answer in 8 s, not HTML, under ~600 characters of text, a
/// paywall / sign-in / cookie wall) it shows the feed's summary and the QR
/// instead. The QR is at the top and the end ("Read on {outlet}").
class NewsReaderScreen extends StatefulWidget {
  const NewsReaderScreen(
      {super.key, required this.story, required this.service});

  final NewsStory story;
  final NewsService service;

  @override
  State<NewsReaderScreen> createState() => _NewsReaderScreenState();
}

class _NewsReaderScreenState extends State<NewsReaderScreen> {
  static const step = 96.0;

  final _scroll = ScrollController();
  final _focus = FocusNode(debugLabel: 'news-reader');

  /// Read it, at the top beside the code: Left / Right from the text.
  final _readFocus = FocusNode(debugLabel: 'news-read-aloud');
  ReaderResult? _result;

  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  @override
  void dispose() {
    _scroll.dispose();
    _focus.dispose();
    _readFocus.dispose();
    super.dispose();
  }

  Future<void> _read() async {
    final link = widget.story.link;
    final result = link.startsWith('http')
        ? await NewsReader.read(link)
        : const ReaderResult.failed(ReaderFailure.fetch);
    if (mounted) setState(() => _result = result);
  }

  void _by(double delta) {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    _scroll.jumpTo((pos.pixels + delta).clamp(0.0, pos.maxScrollExtent));
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final held = event is KeyRepeatEvent;
    final page =
        _scroll.hasClients ? _scroll.position.viewportDimension * 0.85 : 400.0;
    final key = event.logicalKey;
    final onRead = _readFocus.hasFocus;
    if ((key == LogicalKeyboardKey.arrowLeft ||
            key == LogicalKeyboardKey.arrowRight) &&
        NewsSpeech.available &&
        _result != null) {
      // Between the text and Read it (the only control beside it).
      if (onRead) {
        _focus.requestFocus();
      } else {
        _readFocus.requestFocus();
        if (_scroll.hasClients) _scroll.jumpTo(0);
      }
      return KeyEventResult.handled;
    }
    if (onRead &&
        (key == LogicalKeyboardKey.arrowDown ||
            key == LogicalKeyboardKey.arrowUp)) {
      _focus.requestFocus();
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _by(held ? step * 3 : step);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _by(held ? -step * 3 : -step);
    } else if (key == LogicalKeyboardKey.pageDown ||
        key == LogicalKeyboardKey.channelDown) {
      _by(page);
    } else if (key == LogicalKeyboardKey.pageUp ||
        key == LogicalKeyboardKey.channelUp) {
      _by(-page);
    } else if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      // Nothing beside the text: the remote stays here.
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.story;
    final outlet = widget.service.outletById(story.outletId)?.name ??
        Uri.tryParse(story.link)?.host ??
        '';
    final prefs = context.watch<AppPreferences?>();
    final scale = prefs == null
        ? 1.0
        : prefs.largeUi
            ? 1.2
            : prefs.compactUi
                ? 0.9
                : 1.0;
    final result = _result;
    final article = result?.article;
    return withTvThemeIfNeeded(context, (context) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(fit: StackFit.expand, children: [
          const SettingsBackdrop(),
          SafeArea(
            child: Focus(
              focusNode: _focus,
              autofocus: true,
              onKeyEvent: _onKey,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    child: GlassMenuSurface(
                      radius: 22,
                      child: result == null
                          ? const Center(child: CircularProgressIndicator())
                          : LayoutBuilder(
                              builder: (context, box) => ListView(
                                    key: const ValueKey('news-reader-scroll'),
                                    controller: _scroll,
                                    padding: const EdgeInsets.fromLTRB(
                                        32, 22, 32, 28),
                                    children: [
                                      _Header(
                                          outlet: outlet,
                                          link: story.link,
                                          scale: scale,
                                          read: NewsSpeech.available
                                              ? NewsReadButton(
                                                  storyKey:
                                                      '${story.key}#reader',
                                                  focusNode: _readFocus,
                                                  text: () =>
                                                      readerSpeechText(
                                                          story, article),
                                                  lang: NewsSpeech.languageFor(
                                                      widget.service
                                                          .outletById(
                                                              story.outletId)
                                                          ?.lang,
                                                      widget.service.country
                                                          ?.lang),
                                                )
                                              : null),
                                      const SizedBox(height: 14),
                                      if (article != null)
                                        ..._articleBody(
                                            article, story, box.maxWidth, scale)
                                      else
                                        ..._fallback(story, scale),
                                      const SizedBox(height: 28),
                                      if (story.link.startsWith('http'))
                                        _ReadOn(
                                            outlet: outlet, link: story.link),
                                    ],
                                  )),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (needsBackArrow)
            SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back)),
              ),
            ),
        ]),
      );
    });
  }

  List<Widget> _articleBody(
      ReaderArticle a, NewsStory story, double width, double scale) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final body = TextStyle(
        color: Colors.white.withValues(alpha: 0.92),
        fontSize: 20 * scale,
        height: 1.55);
    final meta = [
      if (a.byline != null) a.byline!,
      newsAge(story.published),
    ].where((s) => s.isNotEmpty).join(' · ');
    return [
      Text(a.title.isNotEmpty ? a.title : story.title,
          style: TextStyle(
              fontSize: 30 * scale, fontWeight: FontWeight.bold, height: 1.2)),
      if (meta.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(meta,
            style: TextStyle(color: Colors.white60, fontSize: 15 * scale)),
      ],
      const SizedBox(height: 18),
      for (final b in a.blocks)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: switch (b.kind) {
            ReaderBlockKind.paragraph => Text(b.text, style: body),
            ReaderBlockKind.heading => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(b.text,
                    style: TextStyle(
                        fontSize: 24 * scale,
                        fontWeight: FontWeight.w700,
                        height: 1.3)),
              ),
            ReaderBlockKind.quote => Container(
                padding: const EdgeInsets.only(left: 14),
                decoration: BoxDecoration(
                    border: Border(
                        left: BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                            width: 3))),
                child: Text(b.text,
                    style: body.copyWith(fontStyle: FontStyle.italic)),
              ),
            ReaderBlockKind.caption => Text(b.text,
                style: TextStyle(
                    color: Colors.white54,
                    fontSize: 14 * scale,
                    fontStyle: FontStyle.italic)),
            ReaderBlockKind.image => ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(b.imageUrl!,
                    width: width,
                    fit: BoxFit.fitWidth,
                    // Decoded at its box size (CLAUDE.md §10 (6)).
                    cacheWidth: (width * dpr).round(),
                    errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              ),
          },
        ),
    ];
  }

  List<Widget> _fallback(NewsStory story, double scale) => [
        Text(story.title,
            style: TextStyle(
                fontSize: 28 * scale,
                fontWeight: FontWeight.bold,
                height: 1.2)),
        const SizedBox(height: 12),
        if (story.summary.isNotEmpty)
          Text(story.summary,
              style: TextStyle(
                  color: Colors.white70, fontSize: 19 * scale, height: 1.5)),
        const SizedBox(height: 16),
        Text(tr("This story can't be shown here, scan to read it on your phone."),
            key: const ValueKey('news-reader-fallback'),
            style: TextStyle(
                color: Colors.white,
                fontSize: 16 * scale,
                fontWeight: FontWeight.w600)),
      ];
}

/// What Read it reads in the reader: the title, then the headings,
/// paragraphs and quotes (no captions, no pictures); the feed's title and
/// summary when the page couldn't be read here.
@visibleForTesting
String readerSpeechText(NewsStory story, ReaderArticle? article) {
  if (article == null) {
    return [story.title, story.summary]
        .where((s) => s.trim().isNotEmpty)
        .join('. ');
  }
  final title = article.title.isNotEmpty ? article.title : story.title;
  return [
    title,
    for (final b in article.blocks)
      if (b.kind == ReaderBlockKind.paragraph ||
          b.kind == ReaderBlockKind.heading ||
          b.kind == ReaderBlockKind.quote)
        b.text,
  ].where((s) => s.trim().isNotEmpty).join('\n');
}

class _Header extends StatelessWidget {
  const _Header(
      {required this.outlet,
      required this.link,
      required this.scale,
      this.read});

  final String outlet;
  final String link;
  final double scale;

  /// Read it, beside the code.
  final Widget? read;

  @override
  Widget build(BuildContext context) {
    final host = Uri.tryParse(link)?.host;
    return Row(children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          width: 28,
          height: 28,
          child: host == null || host.isEmpty
              ? const Icon(Icons.newspaper)
              // The outlet's own icon (its site's favicon), small.
              : Image.network('https://$host/favicon.ico',
                  cacheWidth: 64,
                  errorBuilder: (_, __, ___) => const Icon(Icons.newspaper)),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(outlet,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                TextStyle(fontSize: 17 * scale, fontWeight: FontWeight.w600)),
      ),
      if (read != null) ...[
        SizedBox(width: 230 * scale, child: read),
        const SizedBox(width: 12),
      ],
      if (link.startsWith('http'))
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(4),
          child: QrImageView(data: link, size: 64),
        ),
    ]);
  }
}

class _ReadOn extends StatelessWidget {
  const _ReadOn({required this.outlet, required this.link});

  final String outlet;
  final String link;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(tr('Read on {outlet}', {'outlet': outlet}),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      const SizedBox(height: 10),
      Container(
        color: Colors.white,
        padding: const EdgeInsets.all(8),
        child: QrImageView(data: link, size: 170),
      ),
    ]);
  }
}
