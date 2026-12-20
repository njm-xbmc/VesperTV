// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import '../models/archive_models.dart';
import '../utils/alpha_build.dart';

/// A link that opens one movie or show by its TMDB / IMDb id (Vesper Home,
/// GitHub KC900/vesper-home#9, owner 2026-12-16):
///
/// - `vespertv://title?type=movie&imdb=tt1234567`
/// - `vespertv://title?type=movie&tmdb=12345`
/// - `vespertv://title?type=series&imdb=tt1234567&tmdb=1399&season=2&episode=4`
///
/// imdb or tmdb or both (both = the best match). It opens the title's page,
/// where the viewer picks the source: Media Hub's page when an add-on can
/// play IMDb titles (its Sources list the playlists' copies too), else the
/// playlist's own movie / show page found by its TMDB id. Season / episode
/// are read but the show's page opens as is. An ACTION_VIEW intent with the
/// package set (com.nox.nox_iptv), like [PlayLink]'s.
class TitleLink {
  const TitleLink(
      {required this.type, this.imdb, this.tmdb, this.season, this.episode});

  static const host = 'title';

  static String get scheme => kAlphaBuild ? 'vespertv-alpha' : 'vespertv';

  final ArchiveType type;

  /// `tt` + digits, or null.
  final String? imdb;

  /// TMDB's numeric id as text (the catalog stores it as text), or null.
  final String? tmdb;
  final int? season;
  final int? episode;

  /// [uri] as a title link, or null (another link, or no usable id).
  static TitleLink? parse(Uri uri) {
    if (uri.host != host) return null;
    final p = uri.queryParameters;
    final type = switch (p['type']?.trim().toLowerCase()) {
      'movie' || 'film' => ArchiveType.movie,
      'series' || 'show' || 'tv' => ArchiveType.series,
      _ => null,
    };
    if (type == null) return null;
    final imdbRaw = p['imdb']?.trim().toLowerCase();
    final imdb = imdbRaw != null && RegExp(r'^tt\d{5,10}$').hasMatch(imdbRaw)
        ? imdbRaw
        : null;
    final tmdbNum = int.tryParse(p['tmdb']?.trim() ?? '');
    final tmdb = tmdbNum != null && tmdbNum > 0 ? '$tmdbNum' : null;
    if (imdb == null && tmdb == null) return null;
    int? positive(String? v) {
      final n = int.tryParse(v?.trim() ?? '');
      return n != null && n > 0 ? n : null;
    }

    return TitleLink(
        type: type,
        imdb: imdb,
        tmdb: tmdb,
        season: type == ArchiveType.series ? positive(p['season']) : null,
        episode: type == ArchiveType.series ? positive(p['episode']) : null);
  }

  /// No ids, for the Send log.
  String describe() => '${type.wire}'
      '${imdb != null ? ' imdb' : ''}${tmdb != null ? ' tmdb' : ''}'
      '${season != null ? ' S$season' : ''}${episode != null ? 'E$episode' : ''}';
}

/// Settings > Playback > Movies & TV Shows > Titles opened from other apps
/// (per viewer, `AppConstants.keyTitleLinkOpens`): where a [TitleLink]
/// opens when both Media Hub and the playlists have the title (owner,
/// 2026-12-18). A title only one of them has opens there whatever this is.
enum TitleLinkOpens {
  ask,
  hub,
  playlists;

  /// A saved value; anything unknown = [ask].
  static TitleLinkOpens of(String? name) =>
      values.where((v) => v.name == name).firstOrNull ?? ask;
}

/// Which page a [TitleLink] opens.
enum TitleLinkPage { hub, playlists, ask, none }

/// [hub] / [playlists]: whether that side has the title for the viewer.
TitleLinkPage titleLinkPage(
    {required bool hub,
    required bool playlists,
    required TitleLinkOpens opens}) {
  if (hub && playlists) {
    return switch (opens) {
      TitleLinkOpens.ask => TitleLinkPage.ask,
      TitleLinkOpens.hub => TitleLinkPage.hub,
      TitleLinkOpens.playlists => TitleLinkPage.playlists,
    };
  }
  if (hub) return TitleLinkPage.hub;
  if (playlists) return TitleLinkPage.playlists;
  return TitleLinkPage.none;
}
