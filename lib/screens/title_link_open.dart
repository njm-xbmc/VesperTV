// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/archive_models.dart';
import '../models/channel.dart';
import '../models/xtream_series.dart';
import '../services/app_preferences.dart';
import '../services/archive_service.dart';
import '../services/playlist_manager.dart';
import '../services/storage_service.dart';
import '../services/title_link.dart';
import '../widgets/glass_menu.dart';
import '../widgets/hold_to_activate.dart';
import '../widgets/top_notice_overlay.dart';
import '../widgets/tv_dialog_option.dart';
import 'archive_detail_screen.dart';
import 'archive_playback.dart';
import 'movie_detail_screen.dart';
import 'series_detail_screen.dart';

/// Opens a [TitleLink]'s page for the viewer in use. Both sides are looked
/// up at once: Media Hub's page (an add-on plays IMDb titles; its Sources
/// list the playlists' copies as well) and the playlist's own movie / show
/// with that TMDB id. Only one has it = that one; both = Settings > Playback
/// > Titles opened from other apps ([TitleLinkOpens]: ask each time, or
/// always Media Hub / the playlists); neither = a notice. Hidden
/// categories, PIN-locked groups and a kids profile's limits apply as for a
/// launcher card (PlaylistManager.launcherMovie / launcherShow; no Media Hub
/// on a kids profile or with Media Hub hidden). The page the viewer was on
/// stays until a page opens (Back in the question keeps it).
Future<void> openTitleLink(NavigatorState nav, TitleLink link) async {
  final context = nav.context;
  final archive = context.read<ArchiveService>();
  final playlist = context.read<PlaylistManager>();
  final prefs = context.read<AppPreferences>();
  final storage = context.read<StorageService>();
  final tmdbKey = storage.getTmdbApiKey() ?? '';
  final opens = TitleLinkOpens.of(storage.getTitleLinkOpens());
  final hubAllowed = !prefs.hideArchive && !playlist.activeViewerRestricted;
  final watch = Stopwatch()..start();
  Future<_HubPage?> hubLookup() =>
      hubAllowed ? _hubPage(archive, link, tmdbKey) : Future.value(null);
  // Playlists chosen or Ask: both sides at once, the choice made when the
  // one the setting needs has answered (owner, 2026-12-18: the playlist
  // lookup then the Media Hub one, one after the other, took 11.5 s on the
  // Homatics). Media Hub chosen: Media Hub alone, the playlists (a catalog
  // read) only when Media Hub doesn't have the title.
  _HubPage? hub;
  _OwnPage? own;
  switch (opens) {
    case TitleLinkOpens.hub:
      hub = await hubLookup();
      own = hub == null ? await _playlistPage(playlist, link) : null;
    case TitleLinkOpens.playlists:
      final hubFuture = hubLookup();
      own = await _playlistPage(playlist, link);
      final found = await hubFuture;
      hub = own == null ? found : null;
    case TitleLinkOpens.ask:
      (hub, own) = await (hubLookup(), _playlistPage(playlist, link)).wait;
  }
  if (!nav.mounted || !context.mounted) return;
  debugPrint('TitleLink: looked up in ${watch.elapsedMilliseconds} ms '
      '(${opens.name}: Media Hub ${hub != null ? 'has it' : 'no'}, '
      'playlists ${own != null ? 'have it' : 'no'})');
  final page =
      titleLinkPage(hub: hub != null, playlists: own != null, opens: opens);
  final what = link.describe();
  switch (page) {
    case TitleLinkPage.none:
      debugPrint('TitleLink: $what -> not found for this viewer');
      TopNotice.show(tr('Title not found for this link'));
      return;
    case TitleLinkPage.hub:
      debugPrint('TitleLink: $what -> Media Hub page'
          '${own != null ? ' (both, setting)' : ''}');
      await _openHub(nav, link, hub!);
      return;
    case TitleLinkPage.playlists:
      debugPrint('TitleLink: $what -> playlist page'
          '${hub != null ? ' (both, setting)' : ''}');
      await _openOwn(nav, own!);
      return;
    case TitleLinkPage.ask:
      debugPrint('TitleLink: $what -> asked (both)');
      final choice = await askTitleLinkSide(context,
          title: hub!.meta.name,
          playlistName: playlist.playlistNameFor(own!.playlistId));
      if (!nav.mounted) return;
      switch (choice) {
        case TitleLinkPage.hub:
          debugPrint('TitleLink: chose Media Hub');
          await _openHub(nav, link, hub);
        case TitleLinkPage.playlists:
          debugPrint('TitleLink: chose playlist');
          await _openOwn(nav, own);
        default:
          debugPrint('TitleLink: chose nothing (Back)');
      }
  }
}

/// Both have the title, Ask each time: a small glass menu, Media Hub first
/// (focused), then the playlist (its name, else "Your playlists"). Back or a
/// tap outside = null (nothing opens).
@visibleForTesting
Future<TitleLinkPage?> askTitleLinkSide(BuildContext context,
    {required String title, required String playlistName}) {
  final name = playlistName.trim();
  return showGlassMenu<TitleLinkPage>(
    context: context,
    builder: (dialogContext) => SwallowHeldActivate(
      child: GlassMenuDialog(
        title: title.trim().isEmpty ? null : Text(title),
        maxWidth: 420,
        children: [
          TvDialogOption(
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(TitleLinkPage.hub),
            child: Text(tr('Media Hub')),
          ),
          TvDialogOption(
            onPressed: () =>
                Navigator.of(dialogContext).pop(TitleLinkPage.playlists),
            child: Text(name.isNotEmpty ? name : tr('Your playlists')),
          ),
        ],
      ),
    ),
  );
}

/// A link's Media Hub page: the source it opens under and the title's
/// details there.
typedef _HubPage = ({ArchiveSource source, ArchiveMeta meta});

/// The playlist's movie or show a link opens.
typedef _OwnPage = ({Channel? movie, XtreamSeries? show, String playlistId});

/// Media Hub's page for [link], or null: no add-on plays IMDb titles, no
/// IMDb id (TMDB's, with the viewer's own key, when only a TMDB id came), or
/// the add-on doesn't know the title.
Future<_HubPage?> _hubPage(
    ArchiveService archive, TitleLink link, String tmdbKey) async {
  final source = hubSourceFor(archive.enabledSources, link.type);
  if (source == null) return null;
  var imdb = link.imdb;
  if (imdb == null && link.tmdb != null && tmdbKey.isNotEmpty) {
    imdb = await imdbOfTmdb(link, tmdbKey);
  }
  if (imdb == null) return null;
  try {
    final meta = await archive.meta(
        source, ArchiveMeta(id: imdb, type: link.type, name: ''));
    if (meta == null || meta.name.trim().isEmpty) return null;
    return (source: source, meta: meta);
  } catch (e) {
    debugPrint('TitleLink: Media Hub details failed ($e)');
    return null;
  }
}

/// The playlist's own movie / show with [link]'s TMDB id the viewer may
/// open, or null.
Future<_OwnPage?> _playlistPage(
    PlaylistManager playlist, TitleLink link) async {
  final tmdb = link.tmdb;
  if (tmdb == null) return null;
  try {
    if (link.type == ArchiveType.movie) {
      final movie = await playlist.movieByTmdb(tmdb);
      return movie == null
          ? null
          : (movie: movie, show: null, playlistId: movie.playlistId);
    }
    final show = await playlist.showByTmdb(tmdb);
    return show == null
        ? null
        : (movie: null, show: show, playlistId: show.playlistId);
  } catch (e) {
    debugPrint('TitleLink: playlist lookup failed ($e)');
    return null;
  }
}

Future<void> _openHub(NavigatorState nav, TitleLink link, _HubPage page) async {
  nav.popUntil((r) => r.isFirst);
  if (link.type == ArchiveType.series) {
    await openArchiveSeries(nav.context, page.source, page.meta);
  } else {
    await nav.push(MaterialPageRoute(
        builder: (_) =>
            ArchiveDetailScreen(source: page.source, preview: page.meta)));
  }
}

Future<void> _openOwn(NavigatorState nav, _OwnPage page) async {
  nav.popUntil((r) => r.isFirst);
  if (page.movie case final movie?) {
    await nav.push(
        MaterialPageRoute(builder: (_) => MovieDetailScreen(channel: movie)));
  } else if (page.show case final show?) {
    await nav.push(
        MaterialPageRoute(builder: (_) => SeriesDetailScreen(series: show)));
  }
}

/// The Media Hub source a link's IMDb title opens under: an add-on that
/// plays IMDb titles (stream-only first, it borrows Cinemeta's pages), else
/// a Trakt / Simkl or list-only source when something can play its titles.
/// Never a source under Other. Null = no Media Hub path.
@visibleForTesting
ArchiveSource? hubSourceFor(List<ArchiveSource> enabled, ArchiveType type) {
  final shown = [
    for (final s in enabled)
      if (!s.underOther) s
  ];
  final plays =
      shown.any((s) => s.streamOnly || s.supportsImdb('stream', type.wire));
  if (!plays) return null;
  // A stream-only add-on that plays this type first (a movies-only one was
  // picked for a show link: El Capitain's review), then any stream-only.
  for (final s in shown) {
    if (s.streamOnly && s.supportsImdb('stream', type.wire)) return s;
  }
  for (final s in shown) {
    if (s.streamOnly) return s;
  }
  for (final s in shown) {
    if (s.tracker != null || s.listOnly) return s;
  }
  for (final s in shown) {
    if (s.supportsImdb('stream', type.wire)) return s;
  }
  return null;
}

/// TMDB's IMDb id for [link]'s TMDB id (the viewer's own key), or null.
Future<String?> imdbOfTmdb(TitleLink link, String key,
    {http.Client? client}) async {
  final kind = link.type == ArchiveType.series ? 'tv' : 'movie';
  final c = client ?? http.Client();
  try {
    final r = await c
        .get(Uri.https('api.themoviedb.org',
            '/3/$kind/${link.tmdb}/external_ids', {'api_key': key}))
        .timeout(const Duration(seconds: 8));
    if (r.statusCode != 200) return null;
    final id = (jsonDecode(r.body) as Map?)?['imdb_id'];
    return id is String && RegExp(r'^tt\d+$').hasMatch(id) ? id : null;
  } catch (_) {
    return null;
  } finally {
    if (client == null) c.close();
  }
}
