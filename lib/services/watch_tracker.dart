import 'dart:async';

import 'package:flutter/foundation.dart';

import '../l10n/l10n.dart';
import '../models/archive_models.dart';
import '../models/channel.dart';
import 'archive_discovery_service.dart';
import 'archive_ready_watch.dart';
import 'archive_service.dart';
import 'tracker_api.dart';
import 'tracker_sync.dart';

/// Reports Media Hub plays to the viewer's connected Trakt / Simkl
/// accounts (scrobbling). Off unless an account is connected: nothing is
/// sent anywhere otherwise.
///
/// A title is [register]ed by channel id when Media Hub starts it (movie
/// or episode, by IMDb id); the players then call [started] and [stopped]
/// for every channel — only registered ones are reported. Android:
/// `PlaybackService.play` / the controller swap; Windows:
/// `DesktopPlayerScreen` (it keeps no resume positions of its own).
class WatchTracker {
  WatchTracker._();
  static final instance = WatchTracker._();

  ArchiveService? _service;
  TrackerApi _api = TrackerApi();

  /// Called once at startup (main.dart). [tmdbKey]: the viewer's TMDB key
  /// (a provider movie without a TMDB id is looked up with it).
  void attach(ArchiveService service,
      {TrackerApi? api,
      String? Function()? tmdbKey,
      ArchiveDiscoveryService? lookup}) {
    _service = service;
    if (api != null) _api = api;
    _tmdbKey = tmdbKey;
    if (lookup != null) _lookup = lookup;
  }

  String? Function()? _tmdbKey;
  ArchiveDiscoveryService? _lookup;

  /// [_lookedUpMovieTmdb]'s answers this run, by channel id (null = none).
  final Map<String, String?> _lookedUp = {};

  final Map<String, TrackedItem> _items = {};

  /// Last state sent per channel ('start' / 'pause' / 'stop'), so the same
  /// stop isn't sent twice (both players report on several paths).
  final Map<String, String> _sent = {};

  void register(String channelId, TrackedItem item) {
    if (!item.hasIds) return _drop(channelId);
    _items[channelId] = item;
    _sent.remove(channelId);
  }

  bool isTracked(String channelId) => _items.containsKey(channelId);

  /// The registered ids of [channelId] (also what Skip intro looks up).
  TrackedItem? itemFor(String channelId) => _items[channelId];

  /// No ids at all (a provider title without a TMDB id): nothing to report.
  void _drop(String channelId) => _items.remove(channelId);

  Future<void> started(String channelId) => _report(channelId, 'start', 0);

  /// The players' start ([started]) with the channel: a provider movie
  /// played without its page (the launcher row, History, Vesper) is
  /// registered by its TMDB id, as the movie page does (owner, 2026-11-26:
  /// only plays started from the page were reported). Episodes still need
  /// their show's page (ids and numbers come from it).
  Future<void> startedChannel(Channel channel) async {
    if (!_items.containsKey(channel.id)) {
      var tmdb = providerMovieTmdb(channel);
      if (tmdb == null) {
        _endedWhileLooking.remove(channel.id);
        tmdb = await (_looking[channel.id] = _lookedUpMovieTmdb(channel));
        _looking.remove(channel.id);
      }
      if (tmdb != null) {
        register(channel.id, TrackedItem.movie(null, tmdb: tmdb));
      }
      // Closed or switched before TMDB answered: no "now watching" after
      // the end ([stopped] reports where it stopped).
      if (_endedWhileLooking.remove(channel.id)) return;
    }
    return started(channel.id);
  }

  /// Lookups still running, and the plays that ended before theirs did.
  final Map<String, Future<String?>> _looking = {};
  final Set<String> _endedWhileLooking = {};

  /// A provider movie the provider sent no TMDB id for (cillfog, Discord,
  /// 2026-12-08: paused on the phone, nothing on Trakt): the single exact
  /// title / year match on TMDB, with the viewer's own key, like a provider
  /// show's page does. Only with a tracker connected; one lookup per movie
  /// per run. Not stamped on the movie: a searched id isn't the provider's.
  Future<String?> _lookedUpMovieTmdb(Channel channel) async {
    if (!isProviderMovie(channel)) return null;
    if (_lookedUp.containsKey(channel.id)) return _lookedUp[channel.id];
    final key = (_tmdbKey?.call() ?? '').trim();
    final service = _service;
    if (key.isEmpty || service == null) return null;
    if ((await service.trackerLogins()).isEmpty) return null;
    try {
      final id = await (_lookup ??= ArchiveDiscoveryService()).tmdbIdFor(
          ArchiveMeta(
              id: 'iptv:${channel.id}',
              name: channel.name,
              type: ArchiveType.movie,
              // A year in the provider's title wins (the lookup reads it):
              // a stored date can be another film's TMDB stamp.
              year: RegExp(r'\((?:19|20)\d{2}\)').hasMatch(channel.name)
                  ? null
                  : channel.knownYear?.toString()),
          key,
          L10n.code);
      _lookedUp[channel.id] = id;
      debugPrint('TrackerScrobble: movie without a TMDB id '
          '${id == null ? 'not found on TMDB' : 'matched tmdb $id'}');
      return id;
    } catch (e) {
      // Not remembered: the next play asks again.
      debugPrint('TrackerScrobble: TMDB lookup failed: ${e.runtimeType}');
      return null;
    }
  }

  /// A provider's movie (Xtream or M3U), not a Media Hub title, an episode,
  /// a live channel or a catch-up / trailer play.
  @visibleForTesting
  static bool isProviderMovie(Channel channel) =>
      channel.playlistId != ArchiveService.playlistId &&
      !channel.transientPlayback &&
      !channel.isLive &&
      channel.seriesId == null &&
      !channel.rawId.startsWith('xt_ep_') &&
      (channel.rawId.startsWith('xt_vod_') || channel.onDemand);

  /// An Xtream movie's own TMDB id (`get_vod_streams`), if it sent one.
  @visibleForTesting
  static String? providerMovieTmdb(Channel channel) {
    if (!channel.rawId.startsWith('xt_vod_')) return null;
    final id = channel.tmdbId?.trim();
    return id == null || id.isEmpty || id == '0' ? null : id;
  }

  /// Playback of [channelId] ended at [position] of [duration]: watched
  /// (80 %+, both services' rule) or paused there.
  Future<void> stopped(
      String channelId, Duration position, Duration duration) async {
    final looking = _looking[channelId];
    if (looking != null) {
      _endedWhileLooking.add(channelId);
      await looking;
    }
    // A source's placeholder clip is never the title: no "watched", whatever
    // path reports the stop.
    final clips = ArchiveReadyWatch.instance;
    if (clips.isClip(channelId, duration) || clips.endedAsClip(channelId)) {
      if (_items.containsKey(channelId)) {
        debugPrint('TrackerScrobble: stop skipped (a placeholder clip)');
      }
      return;
    }
    if (duration <= Duration.zero) {
      // Send log: a tracked play the trackers never heard end.
      if (_items.containsKey(channelId)) {
        debugPrint('TrackerScrobble: stop skipped (no duration)');
      }
      return;
    }
    final progress =
        (position.inMilliseconds / duration.inMilliseconds * 100).clamp(0, 100);
    await _report(
        channelId, progress >= 80 ? 'stop' : 'pause', progress.toDouble());
  }

  Future<void> _report(String channelId, String action, double progress) async {
    final item = _items[channelId];
    final service = _service;
    if (item == null || service == null) return;
    if (_sent[channelId] == action && action != 'start') return;
    _sent[channelId] = action;
    final logins = await service.trackerLogins();
    await Future.wait([
      for (final login in logins) _api.scrobble(login, item, action, progress),
    ]);
    if (action != 'start') {
      TrackerSync.instance.invalidate();
      // Continue watching on Trakt / Simkl: what the play just changed.
      if (logins.isNotEmpty) unawaited(service.refreshTrackerContinue());
    }
  }
}
