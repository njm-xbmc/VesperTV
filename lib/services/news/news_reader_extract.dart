// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// Pure Dart (no Flutter): runs on a background isolate (compute) and from
// tool/news_reader_sample.dart.

import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

enum ReaderBlockKind { paragraph, heading, quote, image, caption }

class ReaderBlock {
  const ReaderBlock(this.kind, {this.text = '', this.imageUrl});

  final ReaderBlockKind kind;
  final String text;
  final String? imageUrl;
}

/// The story's own text, as a reader view shows it.
class ReaderArticle {
  const ReaderArticle({
    required this.title,
    required this.blocks,
    this.byline,
    this.published,
    this.siteName,
  });

  final String title;
  final String? byline;
  final String? published;
  final String? siteName;
  final List<ReaderBlock> blocks;

  int get textLength => blocks
      .where((b) =>
          b.kind == ReaderBlockKind.paragraph ||
          b.kind == ReaderBlockKind.quote ||
          b.kind == ReaderBlockKind.heading)
      .fold(0, (n, b) => n + b.text.length);
}

/// Why a page can't be shown in the reader (the summary + QR then).
enum ReaderFailure { fetch, timeout, notHtml, tooBig, short, wall }

class ReaderResult {
  const ReaderResult.ok(ReaderArticle this.article) : failure = null;
  const ReaderResult.failed(ReaderFailure this.failure) : article = null;

  final ReaderArticle? article;
  final ReaderFailure? failure;
}

/// Fewer characters of text than this = not a whole story (a teaser, a
/// wall, a video page).
const readerMinText = 600;

/// Words that say a wall stands in front of the story (paywall, sign-in,
/// cookie consent), in the app's languages.
const _wallPhrases = [
  'subscribe to continue',
  'subscribe to read',
  'subscribers only',
  'subscriber-only',
  'already a subscriber',
  'to continue reading',
  'continue reading with',
  'sign in to read',
  'log in to read',
  'create a free account',
  'register to continue',
  'this content is for subscribers',
  'unlock this article',
  'start your subscription',
  'we use cookies',
  'accept all cookies',
  'manage cookie',
  'your privacy choices',
  'consent to the use',
  'abonnez-vous',
  'réservé aux abonnés',
  'reserve aux abonnes',
  'pour poursuivre votre lecture',
  'jetzt abonnieren',
  'nur für abonnenten',
  'weiterlesen mit',
  'suscríbete',
  'solo para suscriptores',
  'abbonati per',
  'riservato agli abbonati',
  'assine para',
  'exclusivo para assinantes',
  'zaloguj się, aby',
  'tylko dla prenumeratorów',
];

final _negative = RegExp(
    r'comment|share|social|related|recommend|promo|newsletter|cookie|consent|'
    r'banner|advert|\bad[s]?\b|ad-|sponsor|sidebar|footer|masthead|navbar|'
    r'\bnav\b|menu|subscribe|paywall|popup|modal|breadcrumb|\btags?\b|'
    r'author-bio|outbrain|taboola|signup|sign-up|login|most-?read|trending|'
    r'more-stories|read-more|video-player|skip-link',
    caseSensitive: false);

const _dropTags = {
  'script',
  'style',
  'noscript',
  'iframe',
  'form',
  'nav',
  'header',
  'footer',
  'aside',
  'svg',
  'button',
  'input',
  'select',
  'textarea',
  'object',
  'embed',
  'canvas',
  'template',
  'dialog',
  'video',
  'audio',
};

/// [htmlText] of the page at [url] to the story's text, or why not.
/// Readability-style: the block with the most paragraph text wins; nav,
/// ads, scripts, related links, comments, cookie banners and share bars are
/// dropped. The publisher's scripts are never run.
ReaderResult extractArticle(String htmlText, String url) {
  final Document doc;
  try {
    doc = html_parser.parse(htmlText);
  } catch (_) {
    return const ReaderResult.failed(ReaderFailure.notHtml);
  }
  final base = Uri.tryParse(url);
  String? meta(String key) {
    for (final m in doc.querySelectorAll('meta')) {
      final k = m.attributes['property'] ?? m.attributes['name'] ?? '';
      if (k.toLowerCase() == key) {
        final v = m.attributes['content']?.trim();
        if (v != null && v.isNotEmpty) return v;
      }
    }
    return null;
  }

  final title = _clean(meta('og:title') ??
      doc.querySelector('h1')?.text ??
      doc.querySelector('title')?.text ??
      '');
  final byline = meta('author') ??
      _textOf(doc.querySelector('[rel=author]')) ??
      _textOf(doc.querySelector('.byline, .author, [itemprop=author]'));
  final published = meta('article:published_time') ??
      doc.querySelector('time[datetime]')?.attributes['datetime'];
  final siteName = meta('og:site_name');
  final whole = _clean(doc.body?.text ?? '').toLowerCase();

  // Drop what is never the story.
  for (final e in doc.querySelectorAll('*').toList()) {
    if (_dropTags.contains(e.localName)) {
      e.remove();
      continue;
    }
    final mark = '${e.id} ${e.className} ${e.attributes['role'] ?? ''}';
    if (e.localName != 'body' &&
        e.localName != 'html' &&
        e.localName != 'article' &&
        e.localName != 'main' &&
        mark.trim().isNotEmpty &&
        _negative.hasMatch(mark) &&
        // A wrapper named like "menu-open" holding the story itself stays.
        _paragraphText(e) < 1500) {
      e.remove();
    }
  }

  final root = _bestBlock(doc);
  if (root == null) return _wallOr(whole, ReaderFailure.short);
  final blocks = <ReaderBlock>[];
  _collect(root, blocks, base);
  // The headline repeated as the first block.
  if (blocks.isNotEmpty &&
      blocks.first.kind == ReaderBlockKind.heading &&
      blocks.first.text == title) {
    blocks.removeAt(0);
  }
  final article = ReaderArticle(
      title: title,
      blocks: blocks,
      byline: byline == null ? null : _clean(byline),
      published: published,
      siteName: siteName);
  final storyText = blocks
      .where((b) => b.kind == ReaderBlockKind.paragraph)
      .map((b) => b.text.toLowerCase())
      .join(' ');
  if (article.textLength < readerMinText) {
    return _wallOr(whole, ReaderFailure.short);
  }
  // A wall's words in what was kept, on a page of modest length: the story
  // behind it isn't there.
  if (article.textLength < 2500 && _wallPhrases.any(storyText.contains)) {
    return const ReaderResult.failed(ReaderFailure.wall);
  }
  return ReaderResult.ok(article);
}

ReaderResult _wallOr(String whole, ReaderFailure otherwise) =>
    ReaderResult.failed(
        _wallPhrases.any(whole.contains) ? ReaderFailure.wall : otherwise);

/// The element holding the story: an <article> (or main) with enough
/// paragraphs, else the parent scoring most paragraph text.
int _paragraphText(Element e) => e
    .querySelectorAll('p')
    .map((p) => _clean(p.text).length)
    .where((n) => n >= 25)
    .fold(0, (a, b) => a + b);

Element? _bestBlock(Document doc) {
  const paragraphText = _paragraphText;
  for (final selector in ['article', '[itemprop=articleBody]', 'main']) {
    Element? best;
    var bestText = 0;
    for (final e in doc.querySelectorAll(selector)) {
      final n = paragraphText(e);
      if (n > bestText) {
        best = e;
        bestText = n;
      }
    }
    if (best != null && bestText >= readerMinText) return best;
  }
  final scores = <Element, double>{};
  for (final p in doc.querySelectorAll('p')) {
    final text = _clean(p.text);
    if (text.length < 25) continue;
    final score =
        1 + ','.allMatches(text).length + (text.length / 100).clamp(0, 3);
    final parent = p.parent;
    if (parent == null) continue;
    scores[parent] = (scores[parent] ?? 0) + score;
    final grand = parent.parent;
    if (grand != null) scores[grand] = (scores[grand] ?? 0) + score / 2;
  }
  if (scores.isEmpty) return null;
  return scores.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
}

void _collect(Element e, List<ReaderBlock> out, Uri? base) {
  for (final node in e.nodes) {
    if (node is! Element) continue;
    switch (node.localName) {
      case 'p':
        // A paragraph that is only a picture.
        final img = node.querySelector('img');
        final text = _clean(node.text);
        if (img != null && text.isEmpty) {
          _image(img, out, base);
        } else if (text.isNotEmpty) {
          out.add(ReaderBlock(ReaderBlockKind.paragraph, text: text));
        }
      case 'h2' || 'h3' || 'h4' || 'h5':
        final text = _clean(node.text);
        if (text.isNotEmpty) {
          out.add(ReaderBlock(ReaderBlockKind.heading, text: text));
        }
      case 'blockquote':
        final text = _clean(node.text);
        if (text.isNotEmpty) {
          out.add(ReaderBlock(ReaderBlockKind.quote, text: text));
        }
      case 'img':
        _image(node, out, base);
      case 'figcaption':
        final text = _clean(node.text);
        if (text.isNotEmpty) {
          out.add(ReaderBlock(ReaderBlockKind.caption, text: text));
        }
      case 'ul' || 'ol':
        for (final li in node.querySelectorAll('li')) {
          final text = _clean(li.text);
          if (text.length >= 20) {
            out.add(ReaderBlock(ReaderBlockKind.paragraph, text: '• $text'));
          }
        }
      default:
        _collect(node, out, base);
    }
  }
}

void _image(Element img, List<ReaderBlock> out, Uri? base) {
  final width = int.tryParse(img.attributes['width'] ?? '');
  if (width != null && width < 120) return; // icons, avatars, pixels
  final mark = '${img.className} ${img.attributes['alt'] ?? ''}'.toLowerCase();
  if (mark.contains('logo') ||
      mark.contains('avatar') ||
      mark.contains('icon')) {
    return;
  }
  var src = img.attributes['data-src'] ??
      img.attributes['data-lazy-src'] ??
      img.attributes['data-original'] ??
      img.attributes['src'];
  final srcset = img.attributes['srcset'] ?? img.attributes['data-srcset'];
  if ((src == null || src.startsWith('data:')) && srcset != null) {
    src = srcset.split(',').last.trim().split(' ').first;
  }
  if (src == null || src.isEmpty || src.startsWith('data:')) return;
  final resolved = base?.resolve(src).toString() ?? src;
  if (!resolved.startsWith('http')) return;
  if (out.any((b) => b.imageUrl == resolved)) return;
  out.add(ReaderBlock(ReaderBlockKind.image, imageUrl: resolved));
}

String? _textOf(Element? e) {
  if (e == null) return null;
  final t = _clean(e.text);
  return t.isEmpty || t.length > 120 ? null : t;
}

final _space = RegExp(r'\s+');
String _clean(String s) => s.replaceAll(_space, ' ').trim();
