// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:xml/xml.dart';

/// One story as a public RSS / Atom feed gives it: headline, summary,
/// picture and time only, never the article (owner, 2026-12-15: News).
class NewsStory {
  NewsStory({
    required this.outletId,
    required this.title,
    required this.link,
    this.summary = '',
    this.imageUrl,
    this.published,
    this.topic = 'top',
  });

  final String outletId;
  final String title;
  final String link;

  /// Plain text, HTML taken out, at most [NewsFeedParser.summaryMax].
  final String summary;
  final String? imageUrl;
  final DateTime? published;
  final String topic;

  /// One story across feeds of the same outlet (top + a topic feed).
  String get key => link.isNotEmpty ? link : '$outletId|$title';
}

/// RSS 2.0, RSS 1.0 (RDF) and Atom. A picture comes from the feed itself
/// only: media:content / media:thumbnail, an image enclosure, an
/// itunes:image or the first <img> in the item's HTML. The story's web page
/// is never fetched (no og:image look-up).
class NewsFeedParser {
  static const summaryMax = 600;

  static List<NewsStory> parse(String body,
      {required String outletId, String topic = 'top', int max = 40}) {
    XmlDocument doc;
    try {
      doc = XmlDocument.parse(body);
    } catch (_) {
      return const [];
    }
    final root = doc.rootElement;
    final atom = root.name.local == 'feed';
    final items = atom
        ? root.childElements.where((e) => e.name.local == 'entry')
        : root.descendants
            .whereType<XmlElement>()
            .where((e) => e.name.local == 'item');
    final out = <NewsStory>[];
    for (final item in items) {
      final story = atom
          ? _atomEntry(item, outletId, topic)
          : _rssItem(item, outletId, topic);
      if (story != null) out.add(story);
      if (out.length >= max) break;
    }
    return out;
  }

  static XmlElement? _child(XmlElement e, String local) {
    for (final c in e.childElements) {
      if (c.name.local == local) return c;
    }
    return null;
  }

  static String _text(XmlElement? e) => e == null ? '' : e.innerText.trim();

  static NewsStory? _rssItem(XmlElement item, String outletId, String topic) {
    final title = plainText(_text(_child(item, 'title')));
    if (title.isEmpty) return null;
    var link = _text(_child(item, 'link'));
    if (link.isEmpty) {
      final guid = _child(item, 'guid');
      final permalink = guid?.getAttribute('isPermaLink');
      final g = _text(guid);
      if (g.startsWith('http') && permalink != 'false') link = g;
    }
    final description = _text(_child(item, 'description'));
    final encoded = _text(_child(item, 'encoded'));
    final html = description.isNotEmpty ? description : encoded;
    final date = _text(_child(item, 'pubDate')).isNotEmpty
        ? _text(_child(item, 'pubDate'))
        : _text(_child(item, 'date'));
    return NewsStory(
      outletId: outletId,
      topic: topic,
      title: title,
      link: link,
      summary: _summary(html, title),
      imageUrl: _image(item) ?? _firstImg(html) ?? _firstImg(encoded),
      published: parseDate(date),
    );
  }

  static NewsStory? _atomEntry(
      XmlElement entry, String outletId, String topic) {
    final title = plainText(_text(_child(entry, 'title')));
    if (title.isEmpty) return null;
    String link = '';
    for (final l in entry.childElements.where((e) => e.name.local == 'link')) {
      final rel = l.getAttribute('rel') ?? 'alternate';
      final href = l.getAttribute('href') ?? '';
      if (rel == 'alternate' && href.isNotEmpty) {
        link = href;
        break;
      }
      if (link.isEmpty && href.isNotEmpty && rel != 'self') link = href;
    }
    final summary = _text(_child(entry, 'summary'));
    final content = _text(_child(entry, 'content'));
    final html = summary.isNotEmpty ? summary : content;
    final date = _text(_child(entry, 'published')).isNotEmpty
        ? _text(_child(entry, 'published'))
        : _text(_child(entry, 'updated'));
    return NewsStory(
      outletId: outletId,
      topic: topic,
      title: title,
      link: link,
      summary: _summary(html, title),
      imageUrl: _image(entry) ?? _firstImg(html) ?? _firstImg(content),
      published: parseDate(date),
    );
  }

  /// The item's own picture: media:content / media:thumbnail (also inside
  /// media:group), an image enclosure, itunes:image.
  static String? _image(XmlElement item) {
    String? best;
    var bestWidth = -1;
    for (final e in item.descendants.whereType<XmlElement>()) {
      final local = e.name.local;
      final url = e.getAttribute('url') ?? e.getAttribute('href');
      if (url == null || !url.startsWith('http')) continue;
      final type = e.getAttribute('type') ?? '';
      final medium = e.getAttribute('medium') ?? '';
      final isImage = switch (local) {
        'content' => e.name.prefix != null &&
            (medium == 'image' ||
                type.startsWith('image/') ||
                (medium.isEmpty && type.isEmpty && _looksImage(url))),
        'thumbnail' => true,
        'enclosure' =>
          type.startsWith('image/') || (type.isEmpty && _looksImage(url)),
        'image' => e.name.prefix == 'itunes',
        _ => false,
      };
      if (!isImage) continue;
      final width = int.tryParse(e.getAttribute('width') ?? '') ?? 0;
      if (width > bestWidth) {
        best = url;
        bestWidth = width;
      }
    }
    return best;
  }

  static bool _looksImage(String url) {
    final path = url.split('?').first.toLowerCase();
    return path.endsWith('.jpg') ||
        path.endsWith('.jpeg') ||
        path.endsWith('.png') ||
        path.endsWith('.webp');
  }

  static final _imgTag =
      RegExp(r'''<img[^>]+src\s*=\s*["']([^"']+)["']''', caseSensitive: false);

  static String? _firstImg(String html) {
    final m = _imgTag.firstMatch(html);
    final src = m?.group(1);
    if (src == null || !src.startsWith('http')) return null;
    return src.replaceAll('&amp;', '&');
  }

  static String _summary(String html, String title) {
    var text = plainText(html);
    // Google News and some feeds repeat the headline as the summary.
    if (text == title || text.startsWith('$title ')) {
      text = text.substring(title.length).trim();
    }
    if (text.length > summaryMax) {
      final cut = text.lastIndexOf(' ', summaryMax);
      text = '${text.substring(0, cut > summaryMax ~/ 2 ? cut : summaryMax)}…';
    }
    return text;
  }

  static final _tags = RegExp(r'<[^>]*>');
  static final _space = RegExp(r'\s+');
  static final _entity = RegExp(r'&(#x?[0-9a-fA-F]+|[a-zA-Z]+);');
  static const _named = {
    'amp': '&',
    'lt': '<',
    'gt': '>',
    'quot': '"',
    'apos': "'",
    'nbsp': ' ',
    'rsquo': '’',
    'lsquo': '‘',
    'rdquo': '”',
    'ldquo': '“',
    'hellip': '…',
    'ndash': '–',
    'mdash': '—',
    'eacute': 'é',
    'egrave': 'è',
    'agrave': 'à',
    'ccedil': 'ç',
  };

  /// HTML (often escaped twice in feeds) to one line of plain text.
  static String plainText(String html) {
    var s = html;
    for (var pass = 0; pass < 2; pass++) {
      s = s.replaceAll(_tags, ' ');
      s = s.replaceAllMapped(_entity, (m) {
        final name = m.group(1)!;
        if (name.startsWith('#')) {
          final code = name.startsWith('#x') || name.startsWith('#X')
              ? int.tryParse(name.substring(2), radix: 16)
              : int.tryParse(name.substring(1));
          return code == null ? m.group(0)! : String.fromCharCode(code);
        }
        return _named[name] ?? m.group(0)!;
      });
    }
    return s.replaceAll(_space, ' ').trim();
  }

  static const _months = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };
  static const _zones = {
    'GMT': 0,
    'UT': 0,
    'UTC': 0,
    'Z': 0,
    'EST': -5,
    'EDT': -4,
    'CST': -6,
    'CDT': -5,
    'MST': -7,
    'MDT': -6,
    'PST': -8,
    'PDT': -7,
    'BST': 1,
    'CET': 1,
    'CEST': 2,
  };
  static final _rfc822 = RegExp(
      r'(\d{1,2})\s+([A-Za-z]{3})[a-z]*\s+(\d{2,4})\s+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{4}|[A-Z]{1,4})?');

  /// RFC 822 (RSS) or ISO 8601 (Atom, dc:date), in UTC; null when unreadable.
  static DateTime? parseDate(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;
    final iso = DateTime.tryParse(s);
    if (iso != null) return iso.toUtc();
    final m = _rfc822.firstMatch(s);
    if (m == null) return null;
    final month = _months[m.group(2)!.toLowerCase()];
    if (month == null) return null;
    var year = int.parse(m.group(3)!);
    if (year < 100) year += 2000;
    final utc = DateTime.utc(
        year,
        month,
        int.parse(m.group(1)!),
        int.parse(m.group(4)!),
        int.parse(m.group(5)!),
        int.parse(m.group(6) ?? '0'));
    final zone = m.group(7);
    Duration offset = Duration.zero;
    if (zone != null) {
      if (zone.startsWith('+') || zone.startsWith('-')) {
        final sign = zone.startsWith('-') ? -1 : 1;
        final h = int.parse(zone.substring(1, 3));
        final min = int.parse(zone.substring(3, 5));
        offset = Duration(minutes: sign * (h * 60 + min));
      } else {
        offset = Duration(hours: _zones[zone] ?? 0);
      }
    }
    return utc.subtract(offset);
  }
}
