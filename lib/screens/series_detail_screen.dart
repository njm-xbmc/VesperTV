import '../widgets/glass_menu.dart';
import '../widgets/detail_trailer.dart';
import '../services/gone_series.dart';
import '../services/app_preferences.dart';
import '../widgets/trailer_button.dart';
import '../widgets/next_episode_air_date.dart';
import '../services/trailer_service.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/archive_models.dart';
import '../models/channel.dart';
import '../models/episode_airing.dart';
import '../models/series_details.dart';
import '../models/xtream_series.dart';
import '../services/desktop_mini_player.dart';
import '../services/episode_alert_lookup.dart';
import '../services/episode_alerts.dart';
import '../services/playback_service.dart';
import '../services/play_on_tv/play_on_tv.dart';
import '../services/play_on_tv/play_on_tv_items.dart';
import '../services/playlist_manager.dart';
import '../widgets/play_on_tv_sheet.dart';
import '../services/storage_service.dart';
import '../services/tuliprox.dart';
import '../services/tracker_api.dart';
import '../services/tracker_sync.dart';
import '../services/watch_tracker.dart';
import '../utils/display_title.dart';
import '../utils/image_urls.dart';
import '../utils/tv_theme.dart';
import '../widgets/cast_bubbles.dart';
import '../widgets/iptv_cast_panel.dart';
import '../services/archive_discovery_service.dart';
import '../services/external_player.dart';
import '../widgets/detail_header.dart';
import '../widgets/hd_network_image.dart';
import '../widgets/hold_to_activate.dart';
import '../widgets/tv_dialog_option.dart';
import '../widgets/sports_widgets.dart' show SportsRowArrows;
import '../services/vesper_ai/watch_list.dart';
import '../widgets/watch_list_button.dart';
import '../widgets/download_sheet.dart';
import '../services/recording_service.dart';
import 'desktop_player_screen.dart';
import 'external_player_open.dart';
import 'player_screen.dart';
import '../utils/desktop_platform.dart';
import '../models/stream_drm.dart';
import '../utils/refined_finish.dart';
import '../services/tuliprox_session_id.dart';

/// What the primary button plays: the episode to resume (saved position,
/// not finished), else the one after the last finished, else the first.
typedef _NextUp = ({Channel episode, bool resume});

/// A series' detail page: a cinematic header (fanart fading into black,
/// clean title, metadata chips, plot, Play/Resume + Favorites), a season
/// selector (one season shown at a time) and a row of landscape episode
/// cards with progress, plus the highlighted episode's own plot underneath.
/// Episodes and metadata come from one on-demand `get_series_info` call.
/// Xtream mode only; the series container itself isn't playable.
///
/// D-pad: explicit zone navigation (CLAUDE.md §10) — back button / actions
/// row / season chips / episode row, each with its own [CallbackShortcuts],
/// so default directional traversal never has to guess across rows of
/// different shapes. Phone portrait gets a stacked layout with a vertical,
/// lazy episode list instead.
///
/// The Archive tab reuses this page for its shows: [loadEpisodes] stands in
/// for `get_series_info` and [playEpisode] for the plain push to the
/// player (its episodes only get a stream URL once one is picked).
class SeriesDetailScreen extends StatefulWidget {
  const SeriesDetailScreen({
    super.key,
    required this.series,
    this.loadEpisodes,
    this.playEpisode,
    this.playEpisodeExternally,
    this.showFavorite = true,
    this.imdbId,
    this.sourceLabel,
    this.discoveryBuilder,
    this.castDiscovery,
    this.followTarget,
    this.watchListItem,
    this.downloadEpisodes,
    this.playOnTvItem,
  });

  /// What Play on TV sends for an episode of a Media Hub show (its source,
  /// meta and video); IPTV shows build theirs from [series]. Null with
  /// [loadEpisodes] set = not offered.
  final PlayOnTvItem? Function(Channel episode)? playOnTvItem;

  /// Media Hub shows: makes the download items for these episodes (their
  /// streams are only known once picked). IPTV episodes have their links.
  final Future<List<DownloadItem>?> Function(
      BuildContext context, List<Channel> episodes)? downloadEpisodes;

  /// The Watch list button's entry for a Media Hub show (its source + meta).
  /// IPTV shows build theirs from [series]; null with [loadEpisodes] set =
  /// no button.
  final WatchListItem? watchListItem;

  /// "Notify me" for a Media Hub show (its source + meta). IPTV shows build
  /// theirs from [series]; null with [loadEpisodes] set = no button.
  final FollowedShow Function()? followTarget;

  /// The show's IMDb id when known (Media Hub shows): with
  /// [XtreamSeries.tmdbId] (IPTV, from the provider) it matches the show
  /// on Trakt/Simkl — watched episodes get their mark, plays are reported.
  final String? imdbId;

  /// The Media Hub source the show came from, as the last chip — same as
  /// the movie page (`ArchiveDetailScreen`); a user missed it on shows.
  final String? sourceLabel;
  final Widget Function(FocusNode entryNode, VoidCallback returnToEpisodes)?
      discoveryBuilder;
  final ArchiveDiscoveryService? castDiscovery;

  final XtreamSeries series;

  /// Replaces `PlaylistManager.loadSeriesEpisodes` when set.
  final Future<SeriesEpisodesResult> Function()? loadEpisodes;

  /// Replaces the push to the player when set: gets the episode and the
  /// whole ordered list (the up-next queue). Restart is already applied.
  final Future<void> Function(Channel episode, List<Channel> allEpisodes)?
      playEpisode;

  /// Hold OK on an episode > Open in external player when its link is only
  /// known once a stream is picked (Media Hub): picks it and hands it over.
  final Future<void> Function(Channel episode)? playEpisodeExternally;

  /// Favorites belong to a playlist; Archive shows have none.
  final bool showFavorite;

  @override
  State<SeriesDetailScreen> createState() => _SeriesDetailScreenState();
}

class _SeriesDetailScreenState extends State<SeriesDetailScreen> {
  SeriesEpisodesResult? _data;
  bool _failed = false;

  /// The provider has no episodes for this show (get_series_info 404).
  bool _gone = false;

  List<int> _seasons = const [];

  /// Every episode across all seasons, in order — the auto-advance queue.
  List<Channel> _allEpisodes = const [];
  final Map<String, int> _seasonOfEpisode = {};
  int? _season;

  /// Highlighted (focused, or last focused) episode index per season — the
  /// detail strip shows it, and Down/Up returns to it.
  final Map<int, int> _highlight = {};

  /// Bumped when the highlighted episode moves: only the episode cards and
  /// the strip under them listen. A setState per step rebuilt the whole
  /// title page (header, chips, cast and discovery rows: frame cost audit,
  /// 2026-11-13).
  final _episodeTick = ValueNotifier<int>(0);

  final _discoveryNode = FocusNode(debugLabel: 'series-discovery');
  final _backNode = FocusNode(debugLabel: 'series-back');
  final _backgroundTrailer = GlobalKey<DetailTrailerState>();
  TrailerRequest get _trailerRequest => TrailerRequest(
      title: widget.series.name,
      series: true,
      year: _details?.year,
      tmdbId: widget.series.tmdbId,
      imdbId: widget.imdbId,
      supplied: _details?.trailers ?? const [],
      suppliedStreams: _details?.trailerStreams ?? const [],
      language: L10n.code,
      tmdbKey: context.read<StorageService>().getTmdbApiKey() ?? '');

  final _trailerNode = FocusNode(debugLabel: 'trailer');
  final _playNode = FocusNode(debugLabel: 'series-play');
  final _plotNode = FocusNode(debugLabel: 'series-plot');
  final _restartNode = FocusNode(debugLabel: 'series-restart');
  final _favNode = FocusNode(debugLabel: 'series-fav');
  final _notifyNode = FocusNode(debugLabel: 'series-notify');
  final _watchListNode = FocusNode(debugLabel: 'series-watch-list');
  final _downloadNode = FocusNode(debugLabel: 'series-download');
  bool _preparingDownload = false;

  WatchListItem? get _watchListItem =>
      widget.watchListItem ??
      (widget.loadEpisodes == null
          ? WatchListItem(series: widget.series)
          : null);
  final _castNode = FocusNode(debugLabel: 'series-cast');
  bool _showCast = false;
  final Map<int, FocusNode> _seasonNodes = {};
  final Map<int, FocusNode> _episodeNodes = {};
  final _episodeScroll = ScrollController();
  final _pageScroll = ScrollController();
  final _seasonsKey = GlobalKey();
  final _episodesKey = GlobalKey();
  final List<Timer> _refreshTimers = [];

  /// Where focus goes when there's no Play button: Favorites, or Back
  /// when the page shows no Favorites.
  FocusNode get _fallbackNode => widget.showFavorite ? _favNode : _backNode;

  FocusNode _seasonNode(int season) => _seasonNodes.putIfAbsent(
      season, () => FocusNode(debugLabel: 'season-$season'));
  FocusNode _episodeNode(int index) => _episodeNodes.putIfAbsent(
      index, () => FocusNode(debugLabel: 'episode-$index'));

  bool get _loaded => _data != null;

  String get _failedText => _gone
      ? tr(
          "Your provider has no episodes for this show. If it is also in Movies, play it from there.")
      : tr('Failed to load episodes.');
  SeriesDetails? get _details => _data?.details;

  @override
  void initState() {
    super.initState();
    // Something visible holds focus while the episodes load (and stays
    // there if loading fails); Play takes it over once they're in.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_loaded) _backNode.requestFocus();
    });
    _load();
    // Opening the show reads its "new episode" card.
    if (_followTarget()?.key case final key?) {
      unawaited(_alerts()?.dismiss(key));
    }
  }

  Future<void> _load() async {
    final playlist = context.read<PlaylistManager>();
    try {
      final custom = widget.loadEpisodes;
      final result = custom != null
          ? await custom()
          : await playlist.loadSeriesEpisodes(widget.series);
      // Shares its plot with the Movies/TV Shows browse hero's description
      // cache — browsing back to this title shows it instantly afterward.
      if (custom == null) {
        playlist.cacheDescription(widget.series.id, result.plot);
      }
      if (!mounted) return;
      final seasons = result.episodes.keys
          .where((s) => result.episodes[s]!.isNotEmpty)
          .toList()
        ..sort();
      // Tuliprox episodes: where the account stopped elsewhere (Player
      // API watch progress), for the ones that never played here.
      final episodes = [for (final s in seasons) ...result.episodes[s]!];
      unawaited(Tuliprox.instance
          .pullVodProgress(episodes, context.read<StorageService>())
          .then((changed) {
        if (changed && mounted) setState(() {});
      }));
      setState(() {
        _data = result;
        _seasons = seasons;
        _allEpisodes = episodes;
        for (final s in seasons) {
          for (final e in result.episodes[s]!) {
            _seasonOfEpisode[e.id] = s;
          }
        }
        final next = _nextUp();
        if (next != null) {
          final s = _seasonOfEpisode[next.episode.id]!;
          _season = s;
          _highlight[s] = _episodesOf(s).indexOf(next.episode);
        } else {
          _season = seasons.isEmpty ? null : seasons.first;
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_allEpisodes.isNotEmpty) _playNode.requestFocus();
        _scrollEpisodeIntoView(_highlight[_season] ?? 0);
      });
      unawaited(_syncTrackers(result));
    } catch (e) {
      debugPrint('SeriesDetailScreen: load failed: $e');
      if (mounted) {
        setState(() {
          _failed = true;
          _gone = e is SeriesGoneError;
        });
      }
    }
  }

  /// Season / episode number per episode channel (the provider's or the
  /// meta's numbering) — what Trakt/Simkl match on.
  Map<String, (int, int)> _episodeNumbers(SeriesEpisodesResult result) => {
        for (final e in _allEpisodes)
          if (result.details?.episodes[e.id] case final d?
              when d.episodeNumber != null)
            e.id: (d.season, d.episodeNumber!),
      };

  /// Title -> TMDB id lookups for provider shows without ids (cached).
  static final _idLookup = ArchiveDiscoveryService();

  /// Trakt / Simkl: plays of these episodes are reported, and episodes
  /// watched (or paused) elsewhere are filled in, then the page redraws.
  Future<void> _syncTrackers(SeriesEpisodesResult result) async {
    final imdb = widget.imdbId;
    var tmdb = widget.series.tmdbId;
    final numbers = _episodeNumbers(result);
    final storage = context.read<StorageService>();
    var found = false;
    // A provider show without ids (many send none): the single exact
    // title/year TMDB match, like the cast photos, with the viewer's key.
    if (imdb == null && (tmdb == null || tmdb.isEmpty)) {
      final key = (storage.getTmdbApiKey() ?? '').trim();
      if (key.isNotEmpty && numbers.isNotEmpty) {
        try {
          tmdb = await (widget.castDiscovery ?? _idLookup).tmdbIdFor(
              ArchiveMeta(
                  id: 'iptv:${widget.series.id}',
                  name: widget.series.name,
                  type: ArchiveType.series,
                  year: (result.details?.year ?? widget.series.knownYear)
                      ?.toString()),
              key,
              L10n.code);
          found = tmdb != null;
        } catch (_) {
          tmdb = null;
        }
        if (!mounted) return;
      }
    }
    // Send log: Skip intro and Trakt/Simkl need these ids.
    debugPrint('SeriesIds: imdb=${imdb ?? '-'} tmdb=${tmdb ?? '-'}'
        '${found ? ' (title match)' : ''} '
        'numbered=${numbers.length}/${_allEpisodes.length}');
    if (imdb == null && (tmdb == null || tmdb.isEmpty)) return;
    for (final e in numbers.entries) {
      WatchTracker.instance.register(
          e.key,
          TrackedItem.episode(imdb,
              tmdb: tmdb, season: e.value.$1, episode: e.value.$2));
    }
    final changed = await TrackerSync.instance
        .applyToSeries(storage, imdb: imdb, tmdb: tmdb, episodes: numbers);
    if (changed && mounted) setState(() {});
  }

  @override
  void dispose() {
    _episodeTick.dispose();
    for (final t in _refreshTimers) {
      t.cancel();
    }
    for (final n in [
      _backNode,
      _discoveryNode,
      _playNode,
      _plotNode,
      _restartNode,
      _favNode,
      _notifyNode,
      _watchListNode,
      _downloadNode,
      _castNode,
      ..._seasonNodes.values,
      ..._episodeNodes.values,
    ]) {
      n.dispose();
    }
    _episodeScroll.dispose();
    _pageScroll.dispose();
    super.dispose();
  }

  List<Channel> _episodesOf(int season) =>
      _data?.episodes[season] ?? const <Channel>[];

  // --- Progress / next up -------------------------------------------------

  /// Positions are the ones `PlaybackService` saves under `Channel.id` (the
  /// same `playlistId::xt_ep_<id>` ids built in `getSeriesEpisodes`, and
  /// the same objects handed to the player). "Watched" is derived:
  /// [StorageService.isFullyWatched] (>= 95% of the saved duration).
  _NextUp? _nextUp() {
    if (_allEpisodes.isEmpty) return null;
    final storage = context.read<StorageService>();
    final index = <String, int>{
      for (var i = 0; i < _allEpisodes.length; i++) _allEpisodes[i].id: i,
    };
    _NextUp after(int i) => (
          episode: _allEpisodes[math.min(i + 1, _allEpisodes.length - 1)],
          resume: false,
        );
    // 1. The most recently played episode of this show (Continue Watching).
    for (final c in context.read<PlaybackService>().recentlyPlayed) {
      final i = index[c.id];
      if (i == null) continue;
      if (storage.isFullyWatched(c.id)) return after(i);
      return (
        episode: _allEpisodes[i],
        resume: storage.getLastPosition(c.id) > 0,
      );
    }
    // 2. No history entry (cleared, Windows, ...): the saved positions.
    var lastStarted = -1;
    var lastFinished = -1;
    for (var i = 0; i < _allEpisodes.length; i++) {
      final id = _allEpisodes[i].id;
      if (storage.isFullyWatched(id)) {
        lastFinished = i;
      } else if (storage.getLastPosition(id) > 0) {
        lastStarted = i;
      }
    }
    if (lastStarted > lastFinished) {
      return (episode: _allEpisodes[lastStarted], resume: true);
    }
    if (lastFinished >= 0) return after(lastFinished);
    return (episode: _allEpisodes.first, resume: false);
  }

  /// Progress lives in prefs, written by the player; re-read after it pops.
  /// Android's player saves the final position in a post-frame stop after
  /// its route is gone, so a couple of short follow-up refreshes catch it.
  void _refreshProgress() {
    if (!mounted) return;
    setState(() {});
    for (final ms in const [500, 1500]) {
      _refreshTimers.add(Timer(Duration(milliseconds: ms), () {
        if (mounted) setState(() {});
      }));
    }
  }

  // --- Actions ------------------------------------------------------------

  /// The episode whose streams are being looked up (Media Hub shows, see
  /// [SeriesDetailScreen.playEpisode]): an hourglass on its card and on
  /// Play, and further presses ignored until the stream list opens — the
  /// movie page already did this; a user thought the tap hadn't worked.
  String? _startingId;

  Future<void> _play(Channel episode, {bool restart = false}) async {
    await _backgroundTrailer.currentState?.stop();
    if (!mounted) return;
    if (_startingId != null) return;
    final storage = context.read<StorageService>();
    // A watched episode starts over: one marked by hold sits at 100%, so
    // resuming it would hit the end at once and auto-advance.
    if (restart || storage.isFullyWatched(episode.id)) {
      await storage.setLastPosition(episode.id, 0);
    }
    if (!mounted) return;
    final custom = widget.playEpisode;
    if (custom != null) {
      setState(() => _startingId = episode.id);
      try {
        await custom(episode, _allEpisodes);
      } finally {
        if (mounted) setState(() => _startingId = null);
      }
      _refreshProgress();
      return;
    }
    // See TvHomeScreen._selectChannel's matching comment — Windows has no
    // PlaybackService-compatible player at all, so this bypasses it via a
    // standalone screen; the queue is passed so Previous/Next still works.
    if (usesMediaKit) {
      // Abandons any minimized live channel first, so it can't keep
      // playing audio behind this unrelated episode.
      DesktopMiniPlayer.instance.clear();
      await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => DesktopPlayerScreen(
              channel: episode,
              queue: _allEpisodes,
              queueSeasons: Map.of(_seasonOfEpisode))));
    } else {
      // The queue lets playback auto-advance into the next episode near the
      // end (see `PlaybackService._nextInQueue`), across seasons too. Set
      // before another player app may take the episode (Settings > Playback:
      // one episode, no Up Next there): Continue Watching then knows what
      // comes after it.
      _setQueue();
      if (await ExternalPlayer.instance.handOff(episode)) {
        _refreshProgress();
        return;
      }
      if (!mounted) return;
      await Navigator.of(context).push(
          PlayerPageRoute(builder: (_) => PlayerScreen(channel: episode)));
    }
    _refreshProgress();
  }

  void _setQueue() => context
      .read<PlaybackService>()
      .setUpNextQueue(_allEpisodes, seasons: Map.of(_seasonOfEpisode));

  /// Null in tests/screens built without the app's providers.
  EpisodeAlerts? _alerts({bool listen = false}) {
    try {
      return Provider.of<EpisodeAlerts>(context, listen: listen);
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// The show as "Notify me" stores it; null when this page can't follow.
  FollowedShow? _followTarget() {
    final custom = widget.followTarget;
    if (custom != null) return custom();
    if (widget.loadEpisodes != null) return null;
    final s = widget.series;
    return FollowedShow(
        key: FollowedShow.iptvKey(s.playlistId, s.seriesId),
        title: s.name,
        posterUrl: s.posterUrl ?? s.coverUrl,
        backdropUrl: s.backdropUrl,
        playlistId: s.playlistId,
        seriesId: s.seriesId,
        categoryId: s.categoryId,
        tmdbId: s.tmdbId);
  }

  Future<void> _toggleNotify(FollowedShow target) async {
    final alerts = _alerts();
    if (alerts == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final on = !alerts.isFollowing(target.key);
    if (on) {
      await EpisodeAlertLookup.requestPermission();
      await alerts.follow(target);
    } else {
      await alerts.unfollow(target.key);
    }
    messenger.showSnackBar(SnackBar(
      content: Text(on
          ? tr("You'll be told when a new episode is out")
          : tr('New episode alerts off for this show')),
      duration: const Duration(seconds: 2),
    ));
  }

  void _toggleFavorite() {
    context.read<PlaylistManager>().toggleSeriesFavorite(widget.series);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(widget.series.isFavorite
          ? tr('Added to Favorites')
          : tr('Removed from Favorites')),
      duration: const Duration(seconds: 2),
    ));
  }

  /// What Play on TV sends for [episode] (phones only; null = not offered).
  PlayOnTvItem? _playOnTvItem(Channel episode) {
    if (!PlayOnTv.canSend) return null;
    final custom = widget.playOnTvItem;
    if (custom != null) return custom(episode);
    if (widget.loadEpisodes != null) return null;
    return PlayOnTvItems.channel(context.read<PlaylistManager>(), episode,
        season: _seasonOfEpisode[episode.id] ?? 0,
        episode: _episodeNumber(episode),
        show: widget.series);
  }

  /// Hold on an episode: mark it watched (position = duration, so every
  /// progress bar, "Watched" label and Next Up treat it as finished) or,
  /// when it already is, back to unwatched. With no duration known yet
  /// (never played, no provider runtime) a 1 ms stand-in still reads as
  /// 100%; the player overwrites it with the real one on the next play.
  /// Hold OK on an episode: watched / unwatched at once; on Android, for a
  /// stream another app can open (provider episodes), or on a phone (Play
  /// on TV, 2026-12-07), a menu with those and Open in external player
  /// (owner, 2026-12-03: "per stream").
  Future<void> _holdEpisode(Channel episode) async {
    // Only while the external player is set up (Settings > Playback >
    // Player) or on a phone (Play on TV): otherwise hold OK stays the
    // one-press watched toggle. A Media Hub episode has no link before its
    // stream is picked: its page hands that over
    // ([SeriesDetailScreen.playEpisodeExternally]).
    final pickFirst = widget.playEpisodeExternally;
    final offered = (pickFirst != null
            ? ExternalPlayer.onAndroid()
            : ExternalPlayer.instance.canOpen(episode)) &&
        ExternalPlayer.inUse(context.read<StorageService>());
    final tvItem = _playOnTvItem(episode);
    if (!offered && tvItem == null) return _toggleWatched(episode);
    final watched = context.read<StorageService>().isFullyWatched(episode.id);
    final choice = await showGlassMenu<String>(
        context: context,
        builder: (ctx) => SwallowHeldActivate(
              child: GlassMenuDialog(
                  title: Text([
                    _episodeCode(episode),
                    if (_episodeTitle(episode) case final t?) t,
                  ].join(' · ')),
                  children: [
                    if (playOnTvOption(ctx, tvItem, 'tv') case final option?)
                      option,
                    TvDialogOption(
                        autofocus: true,
                        onPressed: () => Navigator.pop(ctx, 'watched'),
                        child: Text(watched
                            ? tr('Mark as unwatched')
                            : tr('Mark as watched'))),
                    if (offered && pickFirst != null)
                      ...externalPlayerRows(ctx, 'external')
                    else
                      ...externalPlayerOptions(
                          ctx, offered ? episode : null, 'external'),
                    TvDialogOption(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(tr('Cancel'))),
                  ]),
            ));
    if (!mounted) return;
    if (choice == 'watched') return _toggleWatched(episode);
    if (choice == 'tv' && tvItem != null) {
      final storage = context.read<StorageService>();
      // A started episode goes on where it was left here.
      final at = storage.isFullyWatched(episode.id)
          ? null
          : storage.getLastPosition(episode.id);
      await showPlayOnTvSheet(context, tvItem,
          positionMs: at == null || at <= 0 ? null : at);
      return;
    }
    if (choice != 'external') return;
    if (pickFirst != null) {
      if (_startingId != null) return;
      setState(() => _startingId = episode.id);
      try {
        await pickFirst(episode);
      } finally {
        if (mounted) setState(() => _startingId = null);
      }
    } else {
      _setQueue();
      await openInExternalPlayer(context, episode);
    }
    _refreshProgress();
  }

  Future<void> _toggleWatched(Channel episode) async {
    final storage = context.read<StorageService>();
    final wasWatched = storage.isFullyWatched(episode.id);
    // Same mark on Trakt / Simkl, when the show is matched there.
    final numbers = _data == null ? null : _episodeNumbers(_data!)[episode.id];
    final tmdb = widget.series.tmdbId;
    if (numbers != null &&
        (widget.imdbId != null || (tmdb != null && tmdb.isNotEmpty))) {
      unawaited(TrackerSync.instance.setWatched(
          TrackedItem.episode(widget.imdbId,
              tmdb: tmdb, season: numbers.$1, episode: numbers.$2),
          watched: !wasWatched));
    }
    await TrackerSync.setLocalWatched(storage, episode.id,
        watched: !wasWatched,
        durationSeconds: _details?.episodes[episode.id]?.durationSeconds ?? 0);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(
            wasWatched ? tr('Marked as unwatched') : tr('Marked as watched')),
        duration: const Duration(seconds: 2),
      ));
  }

  bool get _canDownload =>
      downloadsAvailable && _loaded && _allEpisodes.isNotEmpty;

  /// The episode the Download menu offers: the highlighted one of the
  /// open season, else the next one to watch.
  Channel? _downloadTarget() {
    final season = _season;
    if (season != null) {
      final list = _episodesOf(season);
      final i = _highlight[season];
      if (i != null && i >= 0 && i < list.length) return list[i];
    }
    return _nextUp()?.episode;
  }

  /// Download: this episode, or the season (one after the other, in order).
  /// Episodes already downloaded or queued are left as they are.
  Future<void> _downloadMenu() async {
    if (_preparingDownload) return;
    final rs = RecordingService.instance;
    await rs.init();
    if (!mounted) return;
    final episode = _downloadTarget();
    final season = episode == null ? _season : _seasonOfEpisode[episode.id];
    final seasonEpisodes =
        season == null ? const <Channel>[] : _episodesOf(season);
    final already = episode == null ? null : rs.downloadFor(episode.id);
    final missing =
        seasonEpisodes.where((e) => rs.downloadFor(e.id) == null).toList();
    final choice = await showGlassMenu<String>(
        context: context,
        builder: (ctx) =>
            GlassMenuDialog(title: Text(tr('Download')), children: [
              if (episode != null)
                TvDialogOption(
                    autofocus: true,
                    onPressed: () => Navigator.pop(ctx, 'episode'),
                    child: Text(already != null
                        ? '${_episodeCode(episode)} · ${downloadButtonLook(already).$2}'
                        : tr('This episode: {code}',
                            {'code': _episodeCode(episode)}))),
              if (season != null && missing.isNotEmpty)
                TvDialogOption(
                    autofocus: episode == null,
                    onPressed: () => Navigator.pop(ctx, 'season'),
                    child: Text(missing.length == seasonEpisodes.length
                        ? tr('{season}: all {n} episodes', {
                            'season': _seasonLabel(season),
                            'n': missing.length
                          })
                        : tr('{season}: the {n} not downloaded yet', {
                            'season': _seasonLabel(season),
                            'n': missing.length
                          }))),
              TvDialogOption(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(tr('Cancel'))),
            ]));
    if (!mounted || choice == null) return;
    if (choice == 'episode' && already != null) {
      await downloadMenu(context, already);
      return;
    }
    final episodes = choice == 'season' ? missing : [episode!];
    setState(() => _preparingDownload = true);
    try {
      final custom = widget.downloadEpisodes;
      final items = custom != null
          ? await custom(context, episodes)
          : _iptvDownloadItems(episodes);
      if (items == null || items.isEmpty || !mounted) return;
      await confirmDownload(context, items);
    } finally {
      if (mounted) setState(() => _preparingDownload = false);
    }
  }

  List<DownloadItem> _iptvDownloadItems(List<Channel> episodes) {
    final profile = context
        .read<PlaylistManager>()
        .profiles
        .where((p) => p.id == widget.series.playlistId)
        .firstOrNull;
    return [
      for (final e in episodes)
        DownloadItem(
          sourceId: e.id,
          title: [
            _episodeCode(e),
            if (_episodeTitle(e) case final t?) t,
          ].join(' · '),
          group: widget.series.name,
          url: e.url,
          headers: TuliproxSession.withSession(
              StreamDrm.withoutDrm(e.httpHeaders), e.url),
          playlistId: e.playlistId,
          maxConnections: profile?.maxConnections ?? 1,
          poster: _posterUrl,
          durationSec: _details?.episodes[e.id]?.durationSeconds ?? 0,
        ),
    ];
  }

  void _goBack() {
    // A stray D-pad Select key-up landing on the tile underneath (the one
    // that opened this screen) used to reopen it right after Back —
    // unfocusing before the pop leaves nothing "armed" for it to hit.
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).maybePop();
  }

  Future<void> _seasonMenu(int season) async {
    if (!_loaded) await _load();
    if (!mounted) return;
    final episodes = _episodesOf(season);
    if (episodes.isEmpty) return;
    final storage = context.read<StorageService>();
    final watched = !episodes.every((e) => storage.isFullyWatched(e.id));
    final confirmed = await showGlassMenu<bool>(
        context: context,
        builder: (ctx) =>
            GlassMenuDialog(title: Text(_seasonLabel(season)), children: [
              TvDialogOption(
                  autofocus: true,
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(tr(watched
                      ? 'Mark season watched'
                      : 'Mark season unwatched'))),
              TvDialogOption(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(tr('Cancel'))),
            ]));
    if (confirmed != true || !mounted) return;
    for (final episode in episodes) {
      await TrackerSync.setLocalWatched(storage, episode.id,
          watched: watched,
          durationSeconds:
              _details?.episodes[episode.id]?.durationSeconds ?? 0);
    }
    final numbers = _episodeNumbers(_data!);
    unawaited(TrackerSync.instance.setSeasonWatched(
        TrackedItem.movie(widget.imdbId, tmdb: widget.series.tmdbId),
        season,
        [for (final e in episodes) numbers[e.id]?.$2 ?? _episodeNumber(e)],
        watched: watched));
    if (!mounted) return;
    setState(() {});
    _seasonNode(season).requestFocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(tr(
              watched
                  ? 'Season {season} marked as watched'
                  : 'Season {season} marked as unwatched',
              {'season': season}))));
  }

  /// Phone season picker: every season in a scrollable list.
  Future<void> _pickSeason(int current) async {
    final picked = await showGlassMenu<int>(
      context: context,
      builder: (dialogContext) => GlassMenuDialog(
        title: Text(tr('Seasons')),
        children: [
          for (final x in _seasons)
            TvDialogOption(
              autofocus: x == current,
              onPressed: () => Navigator.of(dialogContext).pop(x),
              child: Row(children: [
                Icon(x == current
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked),
                const SizedBox(width: 12),
                Flexible(child: Text(_seasonLabel(x))),
              ]),
            ),
        ],
      ),
    );
    if (picked != null && mounted) _selectSeason(picked);
  }

  void _selectSeason(int season) {
    if (_season == season) return;
    setState(() => _season = season);
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollEpisodeIntoView(_highlight[season] ?? 0, reset: true));
  }

  // --- Focus / scrolling ----------------------------------------------------

  /// Set from the layout scale on every build.
  double _cardExtent = 182;
  double _rowPadding = 24;

  /// Keeps episode [index] inside the row's viewport — computed from the
  /// fixed item extent, so it works for cards the lazy list hasn't built.
  void _scrollEpisodeIntoView(int index, {bool reset = false}) {
    if (!_episodeScroll.hasClients) return;
    final p = _episodeScroll.position;
    final start = _rowPadding + index * _cardExtent;
    final end = start + _cardExtent;
    var target = reset ? 0.0 : p.pixels;
    if (start - _rowPadding < target) target = start - _rowPadding;
    if (end + _rowPadding > target + p.viewportDimension) {
      target = end + _rowPadding - p.viewportDimension;
    }
    target = target.clamp(p.minScrollExtent, p.maxScrollExtent);
    if (target != p.pixels) _episodeScroll.jumpTo(target);
  }

  void _focusEpisode(int index) {
    final season = _season;
    if (season == null) return;
    final count = _episodesOf(season).length;
    if (count == 0) return;
    final i = index.clamp(0, count - 1);
    _scrollEpisodeIntoView(i);
    final node = _episodeNode(i);
    if (node.context != null) {
      node.requestFocus();
    } else {
      // Not built yet by the lazy row — it will be after the jump above.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _episodeNode(i).requestFocus();
      });
    }
  }

  void _focusSeasonsOrEpisodes() {
    if (_seasons.isNotEmpty && _season != null) {
      _seasonNode(_season!).requestFocus();
    } else {
      _focusEpisode(_highlight[_season] ?? 0);
    }
  }

  /// Vertical page scroll only matters on short windows; on a TV the whole
  /// page fits and this is a no-op.
  void _reveal(GlobalKey key, {required bool atEnd}) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx,
        duration: Duration.zero,
        alignmentPolicy: atEnd
            ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
            : ScrollPositionAlignmentPolicy.keepVisibleAtStart);
  }

  void _revealTop() {
    if (_pageScroll.hasClients && _pageScroll.offset != 0) {
      _pageScroll.jumpTo(0);
    }
  }

  static Map<ShortcutActivator, VoidCallback> _arrows({
    VoidCallback? up,
    VoidCallback? down,
    VoidCallback? left,
    VoidCallback? right,
  }) {
    void none() {}
    return {
      const SingleActivator(LogicalKeyboardKey.arrowUp): up ?? none,
      const SingleActivator(LogicalKeyboardKey.arrowDown): down ?? none,
      const SingleActivator(LogicalKeyboardKey.arrowLeft): left ?? none,
      const SingleActivator(LogicalKeyboardKey.arrowRight): right ?? none,
    };
  }

  // --- Display helpers -----------------------------------------------------

  String get _title => cleanDisplayTitle(widget.series.name);

  String? get _backdropUrl {
    final fromInfo = _details?.firstBackdrop;
    if (fromInfo != null) return fromInfo;
    // TMDB's, then the get_series list's / an earlier visit's (persisted).
    final known = widget.series.anyBackdropUrl;
    if (known != null) return known;
    // An episode still is landscape too — better than cropping the poster.
    for (final e in _allEpisodes.take(3)) {
      final still = e.logoUrl;
      if (still != null &&
          still.isNotEmpty &&
          still != widget.series.coverUrl) {
        return still;
      }
    }
    return null;
  }

  String? get _posterUrl {
    for (final url in [
      widget.series.posterUrl,
      _details?.coverUrl,
      widget.series.coverUrl,
    ]) {
      if (url != null && url.isNotEmpty) return url;
    }
    return null;
  }

  int? get _year =>
      // The name's year, the provider's (get_series_info, its list), TMDB's.
      yearFromTitle(widget.series.name) ??
      _details?.year ??
      widget.series.knownYear;

  String? get _rating {
    final r = _details?.rating ?? widget.series.rating;
    if (r == null) return null;
    final v = double.tryParse(r);
    if (v == null || v <= 0) return null;
    return r;
  }

  List<String> get _metaChips {
    final chips = <String>[];
    final year = _year;
    if (year != null) chips.add('$year');
    if (_loaded) {
      if (_seasons.length > 1) {
        chips.add(tr('{n} seasons', {'n': _seasons.length}));
      }
      final n = _allEpisodes.length;
      if (n > 0) {
        chips.add(n == 1 ? tr('1 episode') : tr('{n} episodes', {'n': n}));
      }
    }
    final runTime = _details?.episodeRunTimeMinutes;
    if (runTime != null && runTime > 0) chips.add(_formatMinutes(runTime));
    final genre = _details?.genre;
    if (genre != null) {
      chips.addAll(genre
          .split(RegExp(r'\s*[,/&|]\s*'))
          .where((g) => g.isNotEmpty)
          .take(2));
    }
    return chips;
  }

  String? get _credits {
    final cast = _details?.cast;
    if (cast != null) {
      final names = cast.split(RegExp(r'\s*,\s*')).take(4).join(', ');
      return tr('Cast: {names}', {'names': names});
    }
    final director = _details?.director;
    if (director != null) return tr('Director: {names}', {'names': director});
    return null;
  }

  List<String> get _castNames => CastBubbles.parseNames(_details?.cast);
  bool get _canCast =>
      widget.discoveryBuilder == null &&
      widget.loadEpisodes == null &&
      (context.read<StorageService>().getTmdbApiKey() ?? '').trim().isNotEmpty;
  bool get _hasDiscovery => widget.discoveryBuilder != null || _canCast;
  Widget _buildDiscovery(VoidCallback onReturn) =>
      widget.discoveryBuilder?.call(_discoveryNode, onReturn) ??
      IptvCastPanel(
          id: widget.series.id,
          title: widget.series.name,
          series: true,
          tmdbId: widget.series.tmdbId,
          year: _details?.year ?? widget.series.knownYear,
          entryNode: _discoveryNode,
          onReturn: onReturn,
          discovery: widget.castDiscovery);

  static String _formatMinutes(int minutes) {
    if (minutes >= 60) {
      return tr('{h} h {m} min', {
        'h': minutes ~/ 60,
        'm': (minutes % 60).toString().padLeft(2, '0'),
      });
    }
    return tr('{m} min', {'m': minutes});
  }

  String _seasonLabel(int season) {
    final name = _details?.seasonNames[season];
    if (season == 0) return name ?? tr('Specials');
    // Panels' own names are usually just "Season 1" in English — only a
    // distinctive one is worth showing over the translated label.
    if (name != null &&
        !RegExp(r'^(season|saison|temporada|stagione)\s*\d+$',
                caseSensitive: false)
            .hasMatch(name.trim())) {
      return name;
    }
    return tr('Season {season}', {'season': season});
  }

  int _episodeNumber(Channel episode) {
    final n = _details?.episodes[episode.id]?.episodeNumber;
    if (n != null) return n;
    final season = _seasonOfEpisode[episode.id];
    final list = season == null ? const <Channel>[] : _episodesOf(season);
    return list.indexOf(episode) + 1;
  }

  String _episodeCode(Channel episode) =>
      'S${_seasonOfEpisode[episode.id] ?? 1}E${_episodeNumber(episode)}';

  /// The episode's own title, or null (caller shows "Episode N").
  String? _episodeTitle(Channel episode) {
    final raw = _details?.episodes[episode.id]?.title ?? episode.name;
    return episodeDisplayTitle(raw, widget.series.name);
  }

  /// An episode card's image fallbacks, in order: its own still, the
  /// series backdrop (the header's), the series poster — each one also
  /// taken over when the previous fails to load (see [_Thumb]).
  List<_ThumbImage> _episodeImages(String? still) {
    final out = <_ThumbImage>[];
    void add(String? url, ImageKind kind) {
      if (url == null || url.isEmpty || out.any((i) => i.url == url)) return;
      out.add((url: url, kind: kind));
    }

    add(still, ImageKind.still);
    add(_backdropUrl, ImageKind.backdrop);
    add(_posterUrl, ImageKind.poster);
    return out;
  }

  _EpisodeInfo _info(Channel episode, StorageService storage) {
    final d = _details?.episodes[episode.id];
    final number = _episodeNumber(episode);
    var durationMs = (d?.durationSeconds ?? 0) * 1000;
    if (durationMs <= 0) durationMs = storage.getLastDuration(episode.id);
    final positionMs = storage.getLastPosition(episode.id);
    final watched = storage.isFullyWatched(episode.id);
    final fraction = watched ? null : storage.getWatchedFraction(episode.id);
    String? durationText;
    if (watched) {
      durationText = tr('Watched');
    } else if (fraction != null && durationMs > 0) {
      final left = ((durationMs - positionMs) / 60000).ceil();
      durationText = tr('{minutes} min left', {'minutes': math.max(left, 1)});
    } else if (durationMs > 0) {
      durationText = _formatMinutes(math.max((durationMs / 60000).round(), 1));
    } else if ((_details?.episodeRunTimeMinutes ?? 0) > 0) {
      durationText = _formatMinutes(_details!.episodeRunTimeMinutes!);
    }
    String? airDate;
    final rawDate = d?.airDate;
    if (rawDate != null) {
      final parsed = DateTime.tryParse(rawDate);
      airDate = parsed != null ? DateFormat.yMMMd().format(parsed) : null;
    }
    final title = _episodeTitle(episode);
    return _EpisodeInfo(
      number: number,
      title: title ?? tr('Episode {n}', {'n': number}),
      hasOwnTitle: title != null,
      plot: d?.plot,
      durationText: durationText,
      airDate: airDate,
      comingSoon:
          EpisodeAiring.parse(rawDate)?.unreleased(DateTime.now()) ?? false,
      watched: watched,
      progress: fraction,
      images: _episodeImages(episode.logoUrl),
    );
  }

  // --- Build ------------------------------------------------------------------

  /// The star, selected in [build] ([_buildActions] runs in a LayoutBuilder):
  /// watching the manager rebuilt the page on every catalog warm-up notify
  /// (frame-cost audit, 2026-11-13).
  bool _favorited = false;

  @override
  Widget build(BuildContext context) {
    _favorited = context.select<PlaylistManager, bool>(
        (p) => p.isSeriesFavorited(widget.series.id));
    return withTvThemeIfNeeded(
      context,
      (context) => Scaffold(
        backgroundColor: Colors.black,
        body: DetailTrailer(
          key: _backgroundTrailer,
          enabled: context.watch<AppPreferences?>()?.autoTrailers ?? false,
          request: _trailerRequest,
          child: SwallowHeldActivate(
            child: CallbackShortcuts(
              bindings: {
                if (isDesktop)
                  const SingleActivator(LogicalKeyboardKey.escape): _goBack,
              },
              child: LayoutBuilder(builder: (context, c) {
                final narrow = c.maxWidth < 640 || c.maxHeight > c.maxWidth;
                final s = narrow
                    ? 1.0
                    : math
                        .min(c.maxWidth / 960, c.maxHeight / 540)
                        .clamp(1.0, 2.2);
                _cardExtent = (168 + 14) * s;
                _rowPadding = 24 * s;
                return DefaultTextStyle.merge(
                  style: const TextStyle(color: Colors.white),
                  child: Stack(fit: StackFit.expand, children: [
                    narrow ? _buildNarrow(c) : _buildWide(c, s),
                    // Fixed over the header art: hidden while the page is
                    // scrolled down to the episodes, so it never covers them.
                    AnimatedBuilder(
                      animation: _pageScroll,
                      builder: (context, _) => CastBubbles(
                        names: _castNames,
                        visible: _showCast &&
                            (!_pageScroll.hasClients ||
                                _pageScroll.offset < 24),
                        area: narrow
                            ? CastBubbles.narrowArea
                            : const Rect.fromLTRB(0.62, 0.08, 0.97, 0.5),
                        scale: s,
                      ),
                    ),
                  ]),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  // --- Wide (TV / Windows / tablet) --------------------------------------------

  Widget _buildWide(BoxConstraints c, double s) {
    final w = c.maxWidth;
    final backdrop = _backdropUrl;
    final poster = backdrop == null ? _posterUrl : null;
    final pad = 32 * s;
    return Stack(
      fit: StackFit.expand,
      children: [
        // The trailer fills this viewport; its readability fade must share
        // those bounds, otherwise the old art panel leaves a dark rectangle.
        Positioned.fill(
          child: DetailBackdrop(url: backdrop, fadeLeft: true),
        ),
        SingleChildScrollView(
          controller: _pageScroll,
          // Below a phone's status bar / beside its notch in landscape: the
          // back arrow sat under the clock (owner, 2026-11-02).
          padding: EdgeInsets.only(
              top: 8 * s + MediaQuery.paddingOf(context).top,
              bottom: 10 * s,
              left: MediaQuery.paddingOf(context).left,
              right: MediaQuery.paddingOf(context).right),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: pad - 8 * s),
                child: _buildBackButton(s),
              ),
              SizedBox(height: 4 * s),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: pad),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (poster != null) ...[
                      DetailPoster(url: poster, width: 116 * s),
                      SizedBox(width: 22 * s),
                    ],
                    ConstrainedBox(
                      constraints: BoxConstraints(
                          maxWidth: math.min(w * 0.6,
                              w - 2 * pad - (poster != null ? 138 * s : 0))),
                      child: _buildHeaderText(s),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12 * s),
              ..._buildEpisodeSection(s, pad),
              if (_hasDiscovery)
                Padding(
                    padding: EdgeInsets.symmetric(horizontal: pad),
                    child: _buildDiscovery(() {
                      if (_loaded && _allEpisodes.isNotEmpty) {
                        _focusEpisode(_highlight[_season] ?? 0);
                      } else {
                        _playNode.requestFocus();
                      }
                    })),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBackButton(double s) {
    return CallbackShortcuts(
      bindings: _arrows(
        down: () =>
            (_loaded && _allEpisodes.isNotEmpty ? _playNode : _fallbackNode)
                .requestFocus(),
      ),
      child: DetailPillButton(
        focusNode: _backNode,
        icon: Icons.arrow_back,
        scale: s,
        compact: true,
        onPressed: _goBack,
        onFocused: _revealTop,
      ),
    );
  }

  Widget _buildHeaderText(double s, {bool narrow = false}) {
    final scheme = Theme.of(context).colorScheme;
    final plot = _data?.plot ??
        context.read<PlaylistManager>().peekCachedDescription(widget.series.id);
    final credits = _credits;
    final rating = _rating;
    final chips = _metaChips;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontSize: (narrow ? 26 : 32) * s,
            fontWeight: FontWeight.w800,
            height: 1.1,
            shadows: GlassBlur.shadows(
                const [Shadow(color: Colors.black87, blurRadius: 12)]),
          ),
        ),
        SizedBox(height: 8 * s),
        Wrap(
          spacing: 6 * s,
          runSpacing: 6 * s,
          children: [
            if (rating != null)
              DetailMetaChip(
                scale: s,
                leading: Icon(Icons.star_rounded,
                    size: 14 * s, color: scheme.primary),
                label: rating,
                strong: true,
              ),
            for (final chip in chips) DetailMetaChip(scale: s, label: chip),
            if (widget.sourceLabel != null)
              DetailMetaChip(scale: s, label: widget.sourceLabel!),
          ],
        ),
        if (_loaded)
          NextEpisodeAirDate(
            details: _details,
            imdbId: widget.imdbId,
            tmdbId: widget.series.tmdbId,
            tmdbKey: context.read<StorageService>().getTmdbApiKey() ?? '',
            scale: s,
          ),
        if (plot != null) ...[
          SizedBox(height: 8 * s),
          DetailDescription(
            text: plot,
            // 2 on a TV: 3 pushed the episode plot strip off the bottom
            // of a 960x540 (logical) Formuler screen.
            maxLines: narrow ? 5 : 2,
            focusNode: _plotNode,
            title: _title,
            onUp: _backNode.requestFocus,
            onDown: () => ((_playNode.context?.mounted ?? false)
                    ? _playNode
                    : _trailerNode)
                .requestFocus(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 13.5 * s,
              height: 1.4,
              shadows: GlassBlur.shadows(
                  const [Shadow(color: Colors.black, blurRadius: 8)]),
            ),
          ),
        ],
        if (credits != null) ...[
          SizedBox(height: 6 * s),
          Text(
            credits,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white54, fontSize: 12 * s),
          ),
        ],
        SizedBox(height: 12 * s),
        _buildActions(s, narrow: narrow),
      ],
    );
  }

  Widget _buildActions(double s, {bool narrow = false}) {
    final favorited = widget.showFavorite && _favorited;
    final next = _loaded ? _nextUp() : null;
    final alerts = _alerts(listen: true);
    final follow = alerts == null ? null : _followTarget();
    final following = follow != null && alerts!.isFollowing(follow.key);
    final watchItem = _watchListItem;
    final nodes = <FocusNode>[
      if (next != null) _playNode,
      _trailerNode,
      if (next != null && next.resume) _restartNode,
      if (widget.showFavorite) _favNode,
      if (follow != null) _notifyNode,
      if (watchItem != null) _watchListNode,
      if (_canDownload) _downloadNode,
      if (_castNames.isNotEmpty || _canCast) _castNode,
    ];
    void move(int delta) {
      final active = nodes.where((node) => node.context != null).toList();
      final i = active.indexWhere((node) => node.hasFocus);
      final next = i + delta;
      if (i >= 0 && next >= 0 && next < active.length) {
        active[next].requestFocus();
      }
    }

    final buttons = <Widget>[
      if (next != null)
        DetailPillButton(
          focusNode: _playNode,
          icon: _startingId != null
              ? Icons.hourglass_top
              : Icons.play_arrow_rounded,
          label: next.resume
              ? tr('Resume {code}', {'code': _episodeCode(next.episode)})
              : tr('Play {code}', {'code': _episodeCode(next.episode)}),
          emphasized: true,
          scale: s,
          onPressed: () => _play(next.episode),
          onFocused: _revealTop,
        )
      else if (!_loaded && !_failed)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12 * s, vertical: 8 * s),
          child: SizedBox(
            width: 22 * s,
            height: 22 * s,
            child: const CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      TrailerButton(
          scale: s,
          onFocused: _revealTop,
          focusNode: _trailerNode,
          beforeOpen: () async => _backgroundTrailer.currentState?.stop(),
          request: _trailerRequest),
      if (next != null && next.resume)
        DetailPillButton(
          focusNode: _restartNode,
          icon: Icons.replay_rounded,
          label: tr('Restart'),
          scale: s,
          onPressed: () => _play(next.episode, restart: true),
          onFocused: _revealTop,
        ),
      if (widget.showFavorite)
        DetailPillButton(
          focusNode: _favNode,
          icon: favorited ? Icons.star_rounded : Icons.star_border_rounded,
          label: tr('Favorites'),
          selected: favorited,
          scale: s,
          onPressed: _toggleFavorite,
          onFocused: _revealTop,
        ),
      if (follow != null)
        DetailPillButton(
          focusNode: _notifyNode,
          icon: following
              ? Icons.notifications_active_rounded
              : Icons.notifications_none_rounded,
          label: tr('Notify me'),
          selected: following,
          scale: s,
          onPressed: () => _toggleNotify(follow),
          onFocused: _revealTop,
        ),
      if (watchItem != null)
        WatchListButton(
          item: watchItem,
          focusNode: _watchListNode,
          scale: s,
          onFocused: _revealTop,
        ),
      if (_canDownload)
        DetailPillButton(
          focusNode: _downloadNode,
          icon:
              _preparingDownload ? Icons.hourglass_top : Icons.download_rounded,
          label: tr('Download'),
          scale: s,
          onPressed: _downloadMenu,
          onFocused: _revealTop,
        ),
      if (_castNames.isNotEmpty || _canCast)
        DetailPillButton(
          focusNode: _castNode,
          icon: Icons.groups_rounded,
          label: tr('Cast'),
          selected: !_canCast && _showCast,
          scale: s,
          onPressed: () => _canCast
              ? _discoveryNode.requestFocus()
              : setState(() => _showCast = !_showCast),
          onFocused: _revealTop,
        ),
    ];
    final row = Wrap(
      spacing: 10 * s,
      runSpacing: 10 * s,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: buttons,
    );
    if (narrow) return row;
    return CallbackShortcuts(
      bindings: _arrows(
        // The buttons can wrap onto a second row (Favorites, Cast).
        up: () => (detailNodeInRow(nodes, down: false) ??
                descriptionOr(_plotNode, _backNode))
            .requestFocus(),
        down: () {
          final below = detailNodeInRow(nodes, down: true);
          if (below != null) {
            below.requestFocus();
          } else if (_loaded && _allEpisodes.isNotEmpty) {
            _focusSeasonsOrEpisodes();
          } else if (_hasDiscovery) {
            _discoveryNode.requestFocus();
          }
        },
        left: () => move(-1),
        right: () => move(1),
      ),
      child: row,
    );
  }

  List<Widget> _buildEpisodeSection(double s, double pad) {
    if (_failed || (_loaded && _allEpisodes.isEmpty)) {
      return [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          child: Text(
            _failed ? _failedText : tr('No episodes found.'),
            style: TextStyle(color: Colors.white70, fontSize: 14 * s),
          ),
        ),
      ];
    }
    if (!_loaded || _season == null) return const [];
    final season = _season!;
    final episodes = _episodesOf(season);
    final storage = context.read<StorageService>();
    final cardW = 168 * s;
    final thumbH = cardW * 9 / 16;
    final focusPad = 10 * s;
    final textH = 44 * s;
    int highlighted() => (_highlight[season] ?? 0)
        .clamp(0, math.max(episodes.length - 1, 0))
        .toInt();

    return [
      KeyedSubtree(
        key: _seasonsKey,
        child: _seasons.isNotEmpty
            ? _buildSeasonChips(s, pad)
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: pad),
                child: Text(
                  _seasonLabel(season),
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15 * s,
                      fontWeight: FontWeight.bold),
                ),
              ),
      ),
      SizedBox(height: 4 * s),
      KeyedSubtree(
        key: _episodesKey,
        child: CallbackShortcuts(
          bindings: _arrows(
            up: () => _seasons.isNotEmpty
                ? _seasonNode(season).requestFocus()
                : _playNode.requestFocus(),
            down: !_hasDiscovery ? null : () => _discoveryNode.requestFocus(),
            left: () => _focusEpisode((_highlight[season] ?? 0) - 1),
            right: () => _focusEpisode((_highlight[season] ?? 0) + 1),
          ),
          child: SizedBox(
            height: thumbH + textH + 2 * focusPad,
            child: SportsRowArrows(
              controller: _episodeScroll,
              arrowAreaHeight: thumbH + 2 * focusPad,
              child: ListView.builder(
                controller: _episodeScroll,
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(
                    horizontal: _rowPadding - 7 * s, vertical: focusPad),
                itemExtent: _cardExtent,
                itemCount: episodes.length,
                itemBuilder: (context, i) {
                  final episode = episodes[i];
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 7 * s),
                    child: ValueListenableBuilder<int>(
                        valueListenable: _episodeTick,
                        builder: (_, __, ___) => _EpisodeCard(
                              info: _info(episode, storage),
                              focusNode: _episodeNode(i),
                              width: cardW,
                              thumbHeight: thumbH,
                              scale: s,
                              highlighted: i == highlighted(),
                              busy: _startingId == episode.id,
                              onTap: () => _play(episode),
                              onHold: () => _holdEpisode(episode),
                              onFocused: () {
                                if (_highlight[season] != i) {
                                  _highlight[season] = i;
                                  _episodeTick.value++;
                                }
                                _scrollEpisodeIntoView(i);
                                _reveal(_episodesKey, atEnd: true);
                              },
                            )),
                  );
                },
              ),
            ),
          ),
        ),
      ),
      if (episodes.isNotEmpty)
        Padding(
          padding: EdgeInsets.fromLTRB(pad, 2 * s, pad, 0),
          child: ValueListenableBuilder<int>(
            valueListenable: _episodeTick,
            builder: (_, __, ___) => _EpisodeStrip(
                info: _info(episodes[highlighted()], storage),
                scale: s,
                maxWidth: 760 * s),
          ),
        ),
    ];
  }

  Widget _buildSeasonChips(double s, double pad) {
    void move(int delta) {
      final i = _seasons.indexWhere((x) => _seasonNode(x).hasFocus);
      final j = i + delta;
      if (i >= 0 && j >= 0 && j < _seasons.length) {
        _seasonNode(_seasons[j]).requestFocus();
      }
    }

    // Non-lazy on purpose: requestFocus on a chip a lazy list hasn't built
    // does nothing (CLAUDE.md §10). Seasons are few.
    return CallbackShortcuts(
      bindings: _arrows(
        up: () => (_allEpisodes.isNotEmpty ? _playNode : _fallbackNode)
            .requestFocus(),
        down: () => _focusEpisode(_highlight[_season] ?? 0),
        left: () => move(-1),
        right: () => move(1),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: pad - 2 * s, vertical: 6 * s),
        child: Row(
          children: [
            for (final season in _seasons)
              Padding(
                padding: EdgeInsets.only(right: 8 * s),
                child: Builder(
                  builder: (chipContext) => DetailPillButton(
                    focusNode: _seasonNode(season),
                    label: _seasonLabel(season),
                    selected: season == _season,
                    scale: s,
                    compact: true,
                    onHold: () => _seasonMenu(season),
                    // Focus already selected it (Apple TV style); Select
                    // drops into that season's episodes.
                    onPressed: () {
                      _selectSeason(season);
                      _focusEpisode(_highlight[season] ?? 0);
                    },
                    onFocused: () {
                      _selectSeason(season);
                      Scrollable.ensureVisible(chipContext,
                          duration: Duration.zero,
                          alignmentPolicy:
                              ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
                      // keepVisibleAtEnd alone never scrolls back: Left to
                      // a chip hidden past the left edge left the row stuck
                      // (38-season show, owner 2026-11-02). Start policy is
                      // a no-op unless the chip's start is off screen.
                      Scrollable.ensureVisible(chipContext,
                          duration: Duration.zero,
                          alignmentPolicy:
                              ScrollPositionAlignmentPolicy.keepVisibleAtStart);
                      _reveal(_episodesKey, atEnd: true);
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // --- Narrow (phone portrait) ---------------------------------------------------

  Widget _buildNarrow(BoxConstraints c) {
    final backdrop = _backdropUrl;
    final poster = backdrop == null ? _posterUrl : null;
    final topInset = MediaQuery.of(context).padding.top;
    final storage = context.read<StorageService>();
    final season = _season;
    final episodes = season == null ? const <Channel>[] : _episodesOf(season);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Stack(
            children: [
              SizedBox(
                width: c.maxWidth,
                height: backdrop != null
                    ? c.maxWidth * 9 / 16 + topInset
                    : 120 + topInset,
                child: DetailBackdrop(url: backdrop, fadeLeft: false),
              ),
              Positioned(
                top: topInset + 8,
                left: 8,
                child: DetailPillButton(
                  focusNode: _backNode,
                  icon: Icons.arrow_back,
                  scale: 1,
                  compact: true,
                  onPressed: _goBack,
                ),
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (poster != null) ...[
                  DetailPoster(url: poster, width: 96),
                  const SizedBox(width: 14),
                ],
                Expanded(child: _buildHeaderText(1, narrow: true)),
              ],
            ),
          ),
        ),
        if (_failed || (_loaded && _allEpisodes.isEmpty))
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _failed ? _failedText : tr('No episodes found.'),
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ),
        if (_loaded && season != null) ...[
          SliverToBoxAdapter(
            // Phone: one Season button that opens a list, not a long
            // sideways row of pills (vision-impaired user, large text,
            // 2026-11-02). Hold = the season menu (mark watched...).
            child: _seasons.length > 1
                ? Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        focusNode: _seasonNode(season),
                        onPressed: () => _pickSeason(season),
                        onLongPress: () => _seasonMenu(season),
                        icon: const Icon(Icons.arrow_drop_down),
                        label: Text(_seasonLabel(season)),
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                    child: Text(
                      _seasonLabel(season),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
          ),
          SliverList.builder(
            itemCount: episodes.length,
            itemBuilder: (context, i) => _EpisodeListRow(
              key: ValueKey(episodes[i].id),
              info: _info(episodes[i], storage),
              onTap: () => _play(episodes[i]),
              onLongPress: () => _toggleWatched(episodes[i]),
            ),
          ),
          if (_hasDiscovery)
            SliverToBoxAdapter(
                child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildDiscovery(() => _playNode.requestFocus()))),
          SliverToBoxAdapter(
            child: SizedBox(height: 24 + MediaQuery.of(context).padding.bottom),
          ),
        ],
      ],
    );
  }
}

// --- Pieces ---------------------------------------------------------------------

class _EpisodeInfo {
  const _EpisodeInfo({
    required this.number,
    required this.title,
    required this.hasOwnTitle,
    required this.plot,
    required this.durationText,
    required this.airDate,
    required this.comingSoon,
    required this.watched,
    required this.progress,
    required this.images,
  });

  final int number;

  /// The clean title, or "Episode N" when [hasOwnTitle] is false.
  final String title;
  final bool hasOwnTitle;
  final String? plot;
  final String? durationText;
  final String? airDate;
  final bool comingSoon;
  final bool watched;

  /// 0-1 for a started, unfinished episode; null otherwise.
  final double? progress;

  /// Fallback chain — see `_SeriesDetailScreenState._episodeImages`.
  final List<_ThumbImage> images;

  /// The card shows the episode's own still (not a series-art stand-in).
  bool get hasOwnStill =>
      images.isNotEmpty && images.first.kind == ImageKind.still;
}

typedef _ThumbImage = ({String url, ImageKind kind});

/// Watched check (top right) and progress bar (bottom) over a thumbnail.
class _ThumbOverlays extends StatelessWidget {
  const _ThumbOverlays({required this.info, required this.scale});

  final _EpisodeInfo info;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = scale;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (info.comingSoon)
          Positioned(
            top: 5 * s,
            left: 5 * s,
            right: info.watched ? 30 * s : 5 * s,
            child: Align(
              alignment: Alignment.topLeft,
              child: Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 6 * s, vertical: 3 * s),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(4 * s),
                ),
                child: Text(tr('Coming soon'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 10 * s,
                        fontWeight: FontWeight.w700,
                        color: scheme.primary)),
              ),
            ),
          ),
        if (info.watched)
          Positioned(
            top: 5 * s,
            right: 5 * s,
            child: Container(
              decoration: const BoxDecoration(
                  color: Colors.black87, shape: BoxShape.circle),
              child: Icon(Icons.check_circle_rounded,
                  size: 20 * s, color: scheme.primary),
            ),
          ),
        if (info.progress != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.7),
              child: Padding(
                padding: EdgeInsets.all(3 * s),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: info.progress,
                    minHeight: 4 * s,
                    backgroundColor: Colors.white24,
                    color: scheme.secondary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.info,
    required this.width,
    required this.height,
    required this.scale,
  });

  final _EpisodeInfo info;
  final double width;
  final double height;
  final double scale;

  /// Image [i] of the fallback chain; a load error moves on to the next,
  /// and past the last one comes the themed placeholder.
  Widget _image(BuildContext context, int i) {
    if (i >= info.images.length) {
      return _ThumbFallback(number: info.number, scale: scale);
    }
    final image = info.images[i];
    // Width-only decode at 1.2x (covers the 1.06 focus zoom); a TMDB
    // still comes as w300 on a TV box (original only on Windows).
    return HdNetworkImage(
      url: image.url,
      kind: image.kind,
      decodeWidth: HdNetworkImage.cardDecodeWidth(context, width),
      fadeInDuration: const Duration(milliseconds: 200),
      errorWidget: (c) => _image(c, i + 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _image(context, 0),
        // Series art standing in for a missing still: darkened, with the
        // episode number on it so a row of them doesn't look identical.
        if (!info.hasOwnStill && info.images.isNotEmpty) ...[
          const ColoredBox(color: Color(0x80000000)),
          Center(child: _EpisodeNumberMark(number: info.number, scale: scale)),
        ],
        _ThumbOverlays(info: info, scale: scale),
      ],
    );
  }
}

class _EpisodeNumberMark extends StatelessWidget {
  const _EpisodeNumberMark({required this.number, required this.scale});

  final int number;
  final double scale;

  @override
  Widget build(BuildContext context) => Text(
        'E$number',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.85),
          fontSize: 30 * scale,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
          shadows: GlassBlur.shadows(
              const [Shadow(color: Colors.black, blurRadius: 10)]),
        ),
      );
}

/// No image at all (or none loaded): an accent-tinted card with the
/// episode number, in the app's palette rather than a flat grey box.
class _ThumbFallback extends StatelessWidget {
  const _ThumbFallback({required this.number, required this.scale});

  final int number;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
                scheme.primary.withValues(alpha: 0.28), Colors.grey.shade900),
            Colors.black,
          ],
        ),
      ),
      child: Center(child: _EpisodeNumberMark(number: number, scale: scale)),
    );
  }
}

/// A landscape (16:9) episode card for the wide layout's row.
class _EpisodeCard extends StatefulWidget {
  const _EpisodeCard({
    required this.info,
    required this.focusNode,
    required this.width,
    required this.thumbHeight,
    required this.scale,
    required this.highlighted,
    required this.onTap,
    required this.onHold,
    required this.onFocused,
    this.busy = false,
  });

  /// Its streams are being looked up: hourglass over the thumbnail.
  final bool busy;
  final _EpisodeInfo info;
  final FocusNode focusNode;
  final double width;
  final double thumbHeight;
  final double scale;
  final bool highlighted;
  final VoidCallback onTap;
  final VoidCallback onHold;
  final VoidCallback onFocused;

  @override
  State<_EpisodeCard> createState() => _EpisodeCardState();
}

class _EpisodeCardState extends State<_EpisodeCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = widget.scale;
    final info = widget.info;
    final radius = 10 * s;
    // Hold OK (or a long mouse/touch press) = mark watched / unwatched.
    return HoldToActivate(
      onTap: widget.onTap,
      onHold: widget.onHold,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          focusNode: widget.focusNode,
          borderRadius: BorderRadius.circular(radius),
          focusColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          // Windows (mouse): the first click focuses (shows this episode's
          // plot below the row), a click on the focused card plays — same
          // "look before you open" idea as PosterCard's Windows handling.
          onTap: () {
            if (isDesktop && !_focused) {
              widget.focusNode.requestFocus();
            } else {
              widget.onTap();
            }
          },
          onFocusChange: (f) {
            setState(() => _focused = f);
            if (f) widget.onFocused();
          },
          child: AnimatedScale(
            scale: _focused ? 1.06 : 1.0,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: widget.width,
                  height: widget.thumbHeight,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(
                      color: _focused
                          ? scheme.primary
                          : widget.highlighted
                              ? scheme.primary.withValues(alpha: 0.45)
                              : Colors.white12,
                      width: _focused ? 3 : 1,
                    ),
                    boxShadow: GlassBlur.shadows(_focused
                        ? [
                            BoxShadow(
                              color: Color.lerp(
                                      scheme.primary, scheme.secondary, 0.5)!
                                  .withValues(alpha: 0.55),
                              blurRadius: 16,
                              spreadRadius: 1,
                            ),
                          ]
                        : const []),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _Thumb(
                        info: info,
                        width: widget.width,
                        height: widget.thumbHeight,
                        scale: s,
                      ),
                      if (widget.busy)
                        ColoredBox(
                          color: Colors.black54,
                          child: Center(
                            child: Icon(Icons.hourglass_top,
                                size: 34 * s, color: scheme.primary),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: 6 * s),
                Text.rich(
                  TextSpan(children: [
                    if (info.hasOwnTitle)
                      TextSpan(
                        text: 'E${info.number}  ',
                        style: TextStyle(
                            color: scheme.primary, fontWeight: FontWeight.w800),
                      ),
                    TextSpan(text: info.title),
                  ]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _focused ? scheme.primary : Colors.white,
                    fontSize: 12.5 * s,
                    fontWeight: _focused ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
                if (info.durationText != null)
                  Padding(
                    padding: EdgeInsets.only(top: 2 * s),
                    child: Text(
                      info.durationText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: info.watched
                            ? scheme.primary.withValues(alpha: 0.85)
                            : Colors.white54,
                        fontSize: 11 * s,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Under the episode row: the highlighted episode's title line and plot.
class _EpisodeStrip extends StatelessWidget {
  const _EpisodeStrip({
    required this.info,
    required this.scale,
    required this.maxWidth,
  });

  final _EpisodeInfo info;
  final double scale;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = scale;
    final meta = [
      if (info.durationText != null) info.durationText!,
      if (info.airDate != null) info.airDate!,
    ].join('  ·  ');
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text.rich(
            TextSpan(children: [
              TextSpan(
                text: tr('Episode {n}', {'n': info.number}),
                style: TextStyle(
                    color: scheme.primary, fontWeight: FontWeight.w800),
              ),
              if (info.hasOwnTitle) TextSpan(text: '  ·  ${info.title}'),
              if (meta.isNotEmpty)
                TextSpan(
                  text: '    $meta',
                  style: TextStyle(
                      color: Colors.white54,
                      fontWeight: FontWeight.normal,
                      fontSize: 12 * s),
                ),
              TextSpan(
                text:
                    '    ${info.watched ? tr('Hold to mark as unwatched') : tr('Hold to mark as watched')}',
                style: TextStyle(
                    color: Colors.white38,
                    fontWeight: FontWeight.normal,
                    fontSize: 11.5 * s),
              ),
            ]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: Colors.white,
                fontSize: 14 * s,
                fontWeight: FontWeight.bold),
          ),
          if (info.plot != null)
            Padding(
              padding: EdgeInsets.only(top: 4 * s),
              child: Text(
                info.plot!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: Colors.white70, fontSize: 12.5 * s, height: 1.4),
              ),
            ),
        ],
      ),
    );
  }
}

/// Phone portrait: one episode per row (thumbnail + text, plot below).
class _EpisodeListRow extends StatelessWidget {
  const _EpisodeListRow({
    super.key,
    required this.info,
    required this.onTap,
    required this.onLongPress,
  });

  final _EpisodeInfo info;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const thumbW = 136.0;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: thumbW,
                  height: thumbW * 9 / 16,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _Thumb(
                      info: info,
                      width: thumbW,
                      height: thumbW * 9 / 16,
                      scale: 1),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(children: [
                          if (info.hasOwnTitle)
                            TextSpan(
                              text: 'E${info.number}  ',
                              style: TextStyle(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w800),
                            ),
                          TextSpan(text: info.title),
                        ]),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600),
                      ),
                      if (info.durationText != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            info.durationText!,
                            style: TextStyle(
                                color: info.watched
                                    ? scheme.primary
                                    : Colors.white54,
                                fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (info.plot != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  info.plot!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white60, fontSize: 12.5, height: 1.35),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
