// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import '../models/channel.dart';
import '../models/xtream_series.dart';

/// A Movies / TV Shows category shown on Home as its own row (hold OK on it
/// in the groups column > Show on Home). Saved per viewer and synced:
/// `<playlist id>::<vod|series>::<provider title>` (the id first, so a sync
/// that renames a playlist id follows it, `matchSyncPlaylists`).
class HomeCategory {
  const HomeCategory(this.playlistId, this.type, this.title);

  final String playlistId;

  /// 'vod' or 'series'.
  final String type;

  /// The provider's own title (a rename is display only).
  final String title;

  String get encoded => '$playlistId::$type::$title';

  static HomeCategory? decode(String raw) {
    final a = raw.indexOf('::');
    if (a <= 0) return null;
    final b = raw.indexOf('::', a + 2);
    if (b < 0) return null;
    final type = raw.substring(a + 2, b);
    final title = raw.substring(b + 2);
    if ((type != 'vod' && type != 'series') || title.isEmpty) return null;
    return HomeCategory(raw.substring(0, a), type, title);
  }
}

/// One category's row: its newest titles (movies, M3U show entries in
/// [channels]; Xtream shows in [series]).
class HomeCategoryTitles {
  const HomeCategoryTitles(this.category, this.label,
      {this.channels = const [], this.series = const []});

  final HomeCategory category;

  /// The row's title: the category's shown name, with the playlist's when
  /// more than one is shown.
  final String label;

  final List<Channel> channels;
  final List<XtreamSeries> series;
}
