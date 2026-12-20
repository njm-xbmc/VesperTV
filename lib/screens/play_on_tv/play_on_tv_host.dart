// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../models/archive_models.dart';
import '../../models/channel.dart';
import '../../models/playlist_profile.dart';
import '../../models/xtream_series.dart';
import '../../services/archive_service.dart';
import '../../services/desktop_mini_player.dart';
import '../../services/external_player.dart';
import '../../services/music/music_catalog.dart';
import '../../services/music/music_player.dart';
import '../../services/parental_pin.dart';
import '../../services/play_on_tv/play_on_tv.dart';
import '../../services/play_on_tv/play_on_tv_music.dart';
import '../../services/play_on_tv/play_on_tv_resolve.dart';
import '../../services/playback_service.dart';
import '../../services/playlist_manager.dart';
import '../../services/storage_service.dart';
import '../../services/vesper_ai/vesper_tools.dart' show VesperHost, VesperHub;
import '../../services/vesper_ai/watch_list.dart' show HubTitle;
import '../../utils/desktop_platform.dart';
import '../../widgets/pin_pad.dart';
import '../../widgets/top_notice_overlay.dart';
import '../desktop_player_screen.dart';
import '../player_screen.dart';
import 'play_on_tv_allow.dart';

/// The TV side of Play on TV in the app: finds what a phone sent in this
/// TV's own playlists ([resolvePlayOnTv]) and plays it the way picking it
/// here would (the AI `play` tool's paths: [VesperHost.playChannel],
/// [VesperHub.play], a show's queue like its page), so history, Continue
/// Watching, profiles and the parental PIN all apply. A short "From
/// <phone>" notice says where it came from.
class PlayOnTvHost {
  PlayOnTvHost({
    required this.navigatorKey,
    required this.playlist,
    required this.playback,
    required this.archive,
    required this.storage,
    required this.pin,
    required this.host,
    required this.hub,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final PlaylistManager playlist;
  final PlaybackService playback;
  final ArchiveService archive;
  final StorageService storage;
  final ParentalPin pin;
  final VesperHost host;
  final VesperHub hub;

  late final _catalog = _AppCatalog(playlist);

  Future<PlayOnTvAnswer> handle(PlayOnTvMessage message,
      {required String via}) async {
    final item = message.item;
    final from = message.fromName.isEmpty ? tr('Phone') : message.fromName;
    if (navigatorKey.currentState == null) {
      return const PlayOnTvAnswer(PlayOnTvResult.notready);
    }
    if (item.kind == PlayOnTvKind.hub) return _hub(message, from);
    if (item.kind == PlayOnTvKind.music) return _music(message, from);
    final target = await resolvePlayOnTv(item, _catalog);
    if (target == null) return _missing(item, from);
    final Channel channel;
    switch (target) {
      case PlayOnTvShowPage(:final show):
        await host.openSeries(show);
        _from(from, show.name);
        return PlayOnTvAnswer(PlayOnTvResult.playing, title: show.name);
      case PlayOnTvChannel(channel: final c):
        channel = c;
      case PlayOnTvEpisode(:final episode):
        channel = episode;
    }
    // A group locked with the PIN: asked here, as opening the group would.
    if (playlist.isChannelLocked(channel) && pin.isSet) {
      unawaited(() async {
        final context = navigatorKey.currentContext;
        if (context == null || !context.mounted) return;
        if (!await promptForPin(context, timeout: const Duration(minutes: 2))) {
          debugPrint('PlayOnTv: PIN not given, nothing played');
          return;
        }
        playlist.openLocksOf(channel);
        await _play(target, message.positionMs);
        _from(from, item.title);
      }());
      debugPrint('PlayOnTv: locked group, asking for the PIN');
      return PlayOnTvAnswer(PlayOnTvResult.pin, title: item.title);
    }
    await _play(target, message.positionMs);
    _from(from, item.title);
    return PlayOnTvAnswer(PlayOnTvResult.playing, title: item.title);
  }

  Future<void> _play(PlayOnTvTarget target, int? positionMs) async {
    switch (target) {
      case PlayOnTvChannel(:final channel):
        await _resumeAt(channel, positionMs);
        await host.playChannel(channel);
      case PlayOnTvEpisode(:final episode, :final episodes):
        await _resumeAt(episode, positionMs);
        final nav = navigatorKey.currentState;
        if (nav == null) return;
        nav.popUntil((r) => r.isFirst);
        if (usesMediaKit) {
          DesktopMiniPlayer.instance.clear();
          unawaited(nav.push(MaterialPageRoute(
              builder: (_) => DesktopPlayerScreen(
                  channel: episode,
                  queue: episodes.all,
                  queueSeasons: Map.of(episodes.seasonOf)))));
        } else {
          // Like the show's page: the queue lets Next episode work, and
          // Continue Watching know it after another player app.
          playback.setUpNextQueue(episodes.all,
              seasons: Map.of(episodes.seasonOf));
          if (!await ExternalPlayer.instance.handOff(episode)) {
            unawaited(nav.push(PlayerPageRoute(
                builder: (_) => PlayerScreen(channel: episode))));
          }
        }
      case PlayOnTvShowPage():
        break;
    }
  }

  /// A movie / episode goes on where the phone was.
  Future<void> _resumeAt(Channel channel, int? positionMs) async {
    if (channel.isLive || positionMs == null || positionMs < 5000) return;
    await storage.setLastPosition(channel.id, positionMs);
  }

  Future<PlayOnTvAnswer> _hub(PlayOnTvMessage message, String from) async {
    final ref = message.item.hub!;
    final meta = ArchiveMeta.fromJson(Map<String, dynamic>.from(ref.meta));
    if (meta == null) return _missing(message.item, from);
    ArchiveSource? source = archive.enabledSources
        .where((s) => PlayOnTvHubRef.sourceHash(s.manifestUrl) == ref.source)
        .firstOrNull;
    var title = source == null ? null : HubTitle(source.manifestUrl, meta);
    // Another source with the same title (a source added on one device
    // only): the same id found by name.
    if (title == null) {
      try {
        title = (await hub.search(meta.name, type: meta.type, limit: 20))
            .where((t) => t.meta.id == meta.id)
            .firstOrNull;
      } catch (_) {}
      source = title == null
          ? null
          : archive.enabledSources
              .where((s) => s.manifestUrl == title!.sourceUrl)
              .firstOrNull;
    }
    if (title == null || source == null) return _missing(message.item, from);
    ArchiveVideo? episode;
    if (meta.type == ArchiveType.series &&
        (ref.videoId != null || ref.season > 0)) {
      final full = await hub.details(title);
      final videos = full?.meta.videos ?? const <ArchiveVideo>[];
      episode = videos.where((v) => v.id == ref.videoId).firstOrNull ??
          videos
              .where((v) =>
                  ref.season > 0 &&
                  v.season == ref.season &&
                  v.episode == ref.episode)
              .firstOrNull;
      if (episode == null) return _missing(message.item, from);
      title = full!;
    }
    if (meta.type == ArchiveType.series && episode == null) {
      await hub.openShow(title);
    } else {
      final pos = message.positionMs;
      if (pos != null && pos >= 5000) {
        await storage.setLastPosition(
            ArchiveService.channelId(source, episode?.id ?? meta.id,
                episode: episode != null),
            pos);
      }
      await hub.play(title, episode: episode);
    }
    _from(from, message.item.title);
    return PlayOnTvAnswer(PlayOnTvResult.playing, title: message.item.title);
  }

  /// V-Musik: found through this TV's own, then its tab opens and plays
  /// (starting music stops the live channel, as picking it here does).
  Future<PlayOnTvAnswer> _music(PlayOnTvMessage message, String from) async {
    final item = message.item;
    // Apple TV: through its V-Musik server (MusicCatalog.current).
    if (!playOnTvMusicHere(hidden: storage.getHideMusic())) {
      return PlayOnTvAnswer(PlayOnTvResult.nomusic, title: item.title);
    }
    final plan = await resolvePlayOnTvMusic(item.music!,
        catalog: MusicCatalog.current,
        kids: playlist.activeViewerRestricted,
        positionMs: message.positionMs);
    final play = plan.play;
    if (play == null) {
      debugPrint('PlayOnTv: music ${item.music!.type.name} not played '
          '(${plan.result.name})');
      TopNotice.show(tr('{phone} sent {title}: not on this TV',
          {'phone': from, 'title': item.title}));
      return PlayOnTvAnswer(plan.result, title: item.title);
    }
    if (!await host.openSection('music')) {
      return PlayOnTvAnswer(PlayOnTvResult.failed, title: item.title);
    }
    final player = MusicPlayer.instance..restore();
    await play(player);
    _from(from, item.title);
    return PlayOnTvAnswer(PlayOnTvResult.playing, title: item.title);
  }

  PlayOnTvAnswer _missing(PlayOnTvItem item, String from) {
    debugPrint('PlayOnTv: ${item.kind.name} not found on this TV');
    TopNotice.show(tr('{phone} sent {title}: not on this TV',
        {'phone': from, 'title': item.title}));
    return PlayOnTvAnswer(PlayOnTvResult.missing, title: item.title);
  }

  void _from(String phone, String title) => TopNotice.show(
      tr('From {phone}: {title}', {'phone': phone, 'title': title}),
      duration: const Duration(seconds: 4));

  /// "Allow <phone> to play on this TV?": Allow (focused, OK) remembers the
  /// phone, Don't allow says no for a while; see [showPlayOnTvAllow].
  Future<bool?> askAllow(String phone) async {
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return null;
    return showPlayOnTvAllow(context, phone);
  }

  /// The same question for a Vesper Remote.
  Future<bool?> askAllowRemote(String phone) async {
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return null;
    return showPlayOnTvAllow(context, phone, remote: true);
  }
}

/// [PlayOnTvCatalog] on the app's [PlaylistManager]: only what the active
/// viewer may see.
class _AppCatalog implements PlayOnTvCatalog {
  _AppCatalog(this.playlist);
  final PlaylistManager playlist;

  @override
  List<PlaylistProfile> get playlists => playlist.shownProfiles;

  @override
  Future<List<Channel>> live() async {
    await playlist.ensureLiveChannelsLoaded();
    return playlist.visibleChannels(category: 'tv');
  }

  @override
  List<Channel> onDemand(String category) =>
      playlist.visibleChannels(category: category);

  @override
  Future<Channel?> movie(String id) => playlist.visibleCatalogMovie(id);

  List<String> get _xtream => [
        for (final p in playlist.shownProfiles)
          if (p.isXtream) p.id
      ];

  @override
  Future<List<Channel>> moviesNamed(String name) async {
    final ids = _xtream;
    final found = ids.isEmpty
        ? const <Channel>[]
        : await playlist.searchVisibleVod(name, ids, limit: 40);
    return [
      for (final c in found)
        if (samePlayOnTvName(c.name, name)) c
    ];
  }

  @override
  Future<XtreamSeries?> show(String id) => playlist.visibleCatalogShow(id);

  @override
  Future<List<XtreamSeries>> showsNamed(String name) async {
    final ids = _xtream;
    if (ids.isEmpty) return const [];
    return playlist.searchVisibleSeries(name, ids, limit: 40);
  }

  @override
  Future<PlayOnTvEpisodes> episodes(XtreamSeries show) async {
    final result = await playlist.loadSeriesEpisodes(show);
    final seasons = result.episodes.keys.toList()..sort();
    final all = <Channel>[];
    final seasonOf = <String, int>{};
    final numberOf = <String, int>{};
    for (final s in seasons) {
      final list = result.episodes[s]!;
      for (final (i, e) in list.indexed) {
        all.add(e);
        seasonOf[e.id] = s;
        numberOf[e.id] = result.details?.episodes[e.id]?.episodeNumber ?? i + 1;
      }
    }
    return PlayOnTvEpisodes(all, seasonOf, numberOf);
  }
}
