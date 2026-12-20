import 'package:cached_network_image/cached_network_image.dart';
import '../widgets/game_poster.dart';
import '../services/epg_service.dart' show normalizeEpgId;
import '../widgets/glass_menu.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../services/dispatcharr.dart';
import '../services/network_files.dart';
import '../services/playlist_manager.dart';
import '../services/recording_service.dart';
import '../services/tuliprox.dart';
import '../utils/constants.dart';
import '../utils/time_format.dart';
import '../utils/tv_theme.dart';
import '../widgets/dispatcharr_record.dart';
import '../widgets/download_sheet.dart';
import '../widgets/hold_to_activate.dart';
import '../widgets/hd_network_image.dart';
import '../utils/image_urls.dart';
import '../widgets/settings_scaffold.dart';
import '../widgets/sports_widgets.dart';
import '../widgets/tv_menu_tile.dart';
import '../widgets/tv_dialog_option.dart';
import 'player_screen.dart';
import '../widgets/ink_layer.dart';
import '../utils/refined_finish.dart';

/// OK on a recording (the Recordings tab, Home's Recent recordings): one
/// still recording plays live from the recorder's tap, a finished one from
/// its file. False = nothing to play (the caller shows its menu).
Future<bool> playRecording(BuildContext context, RecordingEntry r) async {
  if (r.state == RecState.recording) {
    // Live, from the recorder's tap (PlaybackService.openUrlFor).
    await _pushRecording(context, recordingLiveChannel(r));
    return true;
  }
  if (r.playable) {
    await _pushRecording(context, RecordingService.instance.channelFor(r));
    return true;
  }
  return false;
}

/// The channel a recording in progress records (Watch live).
Channel recordingLiveChannel(RecordingEntry r) {
  final i = r.channelId.indexOf('::');
  return Channel(
    id: r.channelId,
    rawId: i < 0 ? r.channelId : r.channelId.substring(i + 2),
    playlistId: r.playlistId,
    name: r.channelName,
    group: r.league,
    url: r.url,
    logoUrl: r.channelLogo,
  );
}

Future<void> _pushRecording(BuildContext context, Channel c) =>
    RecordingService.supported
        ? Navigator.of(context)
            .push(PlayerPageRoute(builder: (_) => PlayerScreen(channel: c)))
        : playDownloadChannel(context, c);

/// The Recordings tab (Android): what's recording or downloading, what's
/// scheduled, and what's been recorded or downloaded. Apple TV and other
/// devices that neither record nor download
/// ([RecordingService.serverRecordingsOnly]): the Tuliprox server's part,
/// and on Apple TV / iPhone the network folder's videos (what an Android
/// box recorded there: OK plays, hold = Play / Delete).
/// A game shows as a Sports Trak style card with
/// both teams (never the score); a channel recording as a card with the
/// channel's logo and the guide programme that was on. OK = play (a
/// recording in progress plays live through the recorder's tap), hold
/// OK = Play from the start / Stop / Cancel / Delete.
class RecordingsScreen extends StatefulWidget {
  const RecordingsScreen({super.key});

  @override
  State<RecordingsScreen> createState() => _RecordingsScreenState();
}

class _RecordingsScreenState extends State<RecordingsScreen> {
  final _service = RecordingService.instance;

  /// The network folder's videos (other devices' downloads and
  /// recordings): copied here for watching offline, or played from there.
  List<NetworkFile> _netFiles = const [];
  String? _netError;
  bool _netLoading = false;

  /// Recordings on the Tuliprox servers of the playlists (their DVR,
  /// Player API), per playlist user.
  List<TuliproxServerRecordings> _server = const [];

  /// Weekly rules' channel names from the playlist, by server channel id.
  Map<String, String> _ruleNames = const {};

  /// [_server] has been read once (the server-only page says Loading… until).
  bool _serverRead = false;

  /// The viewer's Dispatcharr's recordings and series rules (its DVR).
  DispatcharrServerRecordings? _dispatcharr;
  bool _dispatcharrRead = false;

  /// Playlist channel logos by Dispatcharr channel id (Xtream playlists).
  Map<int, String> _dispatcharrLogos = const {};

  /// Reads [_dispatcharr] again while something there records or starts
  /// soon (its status changes on the server).
  Timer? _dispatcharrPoll;

  @override
  void initState() {
    super.initState();
    _service.addListener(_changed);
    Tuliprox.instance.recordingsChanged.addListener(_serverChanged);
    DispatcharrDvr.instance.recordingsChanged.addListener(_dispatcharrChanged);
    unawaited(_service.init().then((_) async {
      await _service.refreshStatus();
      await _loadNetwork();
    }));
    unawaited(_loadServer());
    unawaited(_loadDispatcharr());
  }

  void _dispatcharrChanged() => unawaited(_loadDispatcharr());

  /// The viewer's Dispatcharr (Settings > Dispatcharr), when this account
  /// may see its recordings and a playlist of this profile plays from it.
  Future<void> _loadDispatcharr() async {
    _dispatcharrPoll?.cancel();
    if (!mounted) return;
    final manager = context.read<PlaylistManager>();
    await manager.ensureLiveChannelsLoaded();
    if (!mounted) return;
    final channels = manager.visibleChannels(category: 'tv');
    final at = await DispatcharrDvr.instance.serverRecordings(channels);
    if (!mounted) return;
    final logos = <int, String>{};
    if (at != null) {
      final wanted = {for (final r in at.recordings) r.channelId};
      final playlists = {
        for (final c in DispatcharrDvr.instance.onePerPlaylist(channels))
          c.playlistId
      };
      for (final c in channels) {
        if (!playlists.contains(c.playlistId) || c.logoUrl == null) continue;
        final id = Dispatcharr.instance.refOf(c)?.id;
        if (id != null && wanted.contains(id)) logos[id] ??= c.logoUrl!;
        if (logos.length == wanted.length) break;
      }
      final now = DateTime.now();
      debugPrint('DispatcharrDvr: Recordings page: '
          '${at.recordings.length} recording(s) '
          '(${at.recordings.where((r) => r.finished).length} done, '
          '${at.recordings.where((r) => r.running).length} recording, '
          '${at.recordings.where((r) => r.upcoming(now)).length} to come), '
          '${at.rules.length} series rule(s), ${at.access.name}');
      // A status changes on the server: read again while one records,
      // starts within 10 minutes or just ended.
      final busy = at.recordings.any((r) =>
          r.running ||
          (r.upcoming(now) &&
              r.start.difference(now) < const Duration(minutes: 10)) ||
          (!r.finished &&
              now.difference(r.end) < const Duration(minutes: 5) &&
              !r.end.isAfter(now)));
      if (busy) {
        _dispatcharrPoll = Timer(
            const Duration(seconds: 30), () => unawaited(_loadDispatcharr()));
      }
    }
    setState(() {
      _dispatcharr = at;
      _dispatcharrLogos = logos;
      _dispatcharrRead = true;
    });
  }

  void _serverChanged() => unawaited(_loadServer());

  /// One channel per playlist tells whether it plays from a Tuliprox (its
  /// first channel decides: never a parse of every channel).
  Future<void> _loadServer() async {
    final manager = context.read<PlaylistManager>();
    await manager.ensureLiveChannelsLoaded();
    if (!mounted) return;
    final tuliprox = Tuliprox.instance
        .onePerPlaylist(manager.visibleChannels(category: 'tv'));
    if (tuliprox.isEmpty) {
      debugPrint('TuliproxRec: Recordings page: no Tuliprox playlist '
          '(serverOnly=${RecordingService.serverRecordingsOnly})');
      setState(() => _serverRead = true);
      return;
    }
    final list = await Tuliprox.instance.serverRecordings(tuliprox);
    if (!mounted) return;
    debugPrint('TuliproxRec: Recordings page: ${tuliprox.length} Tuliprox '
        'playlist(s), ${list.length} with a DVR: '
        '${list.map((s) => 'tasks=${s.snapshot.tasks.length} '
            '(done=${s.snapshot.tasks.where((r) => r.completed).length}) '
            'rules=${s.rules.length} (own=${s.rules.where((r) => r.own).length})').join('; ')} '
        '(serverOnly=${RecordingService.serverRecordingsOnly})');
    // A weekly rule names its channel by the server's id (and guide id):
    // the playlist's own channel name instead ("ADDIKTV.CA", owner's box).
    final want = {
      for (final s in list)
        for (final r in s.rules) r.virtualId
    };
    final names = <String, String>{};
    if (want.isNotEmpty) {
      final playlists = {for (final s in list) s.channel.playlistId};
      for (final c in manager.visibleChannels(category: 'tv')) {
        if (!playlists.contains(c.playlistId)) continue;
        final id = Tuliprox.instance.refOf(c)?.id;
        if (id != null && want.contains('$id')) names['$id'] ??= c.name;
        if (names.length == want.length) break;
      }
    }
    setState(() {
      _server = list;
      _ruleNames = names;
      _serverRead = true;
    });
  }

  Future<void> _loadNetwork() async {
    if (_service.settings.network == null) return;
    setState(() => _netLoading = true);
    final r = await _service.networkFiles();
    if (!mounted) return;
    setState(() {
      _netLoading = false;
      _netFiles = r.files;
      _netError = r.error;
    });
  }

  @override
  void dispose() {
    _service.removeListener(_changed);
    Tuliprox.instance.recordingsChanged.removeListener(_serverChanged);
    DispatcharrDvr.instance.recordingsChanged
        .removeListener(_dispatcharrChanged);
    _dispatcharrPoll?.cancel();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _open(RecordingEntry r) async {
    if (r.isDownload) {
      return r.complete ? playDownload(context, r) : downloadMenu(context, r);
    }
    if (!await playRecording(context, r) && mounted) await _menu(r);
  }

  Channel _liveChannel(RecordingEntry r) => recordingLiveChannel(r);

  Future<void> _push(Channel c) => _pushRecording(context, c);

  Future<void> _menu(RecordingEntry r) async {
    if (r.isDownload) return downloadMenu(context, r);
    final action = await showGlassMenu<String>(
      context: context,
      builder: (context) => SwallowHeldActivate(
        child: GlassMenuDialog(
          title: Text(r.title, maxLines: 2, overflow: TextOverflow.ellipsis),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (r.state == RecState.recording) ...[
                  TvMenuTile(
                    autofocus: true,
                    icon: Icons.live_tv,
                    title: tr('Watch live'),
                    subtitle: r.channelName,
                    onTap: () => Navigator.of(context).pop('live'),
                  ),
                  if (r.bytes > 0)
                    TvMenuTile(
                      icon: Icons.replay,
                      title: tr('Play from the start'),
                      subtitle: tr('What has been recorded so far'),
                      onTap: () => Navigator.of(context).pop('play'),
                    ),
                  TvMenuTile(
                    icon: Icons.stop_circle_outlined,
                    title: tr('Stop recording'),
                    subtitle: tr('Keeps what has been recorded'),
                    onTap: () => Navigator.of(context).pop('stop'),
                  ),
                ] else if (r.state == RecState.scheduled ||
                    r.state == RecState.waiting)
                  TvMenuTile(
                    autofocus: true,
                    icon: Icons.event_busy,
                    title: tr('Cancel recording'),
                    subtitle: _when(r),
                    onTap: () => Navigator.of(context).pop('stop'),
                  )
                else if (r.playable)
                  TvMenuTile(
                    autofocus: true,
                    icon: Icons.play_arrow,
                    title: tr('Play'),
                    subtitle: _size(r.bytes),
                    onTap: () => Navigator.of(context).pop('play'),
                  ),
                if (r.state != RecState.scheduled &&
                    r.state != RecState.waiting &&
                    r.state != RecState.recording)
                  TvMenuTile(
                    autofocus: !r.playable,
                    icon: Icons.delete_outline,
                    title: tr('Delete recording'),
                    subtitle: r.bytes > 0
                        ? tr('Frees {size}', {'size': _size(r.bytes)})
                        : tr('Removes it from the list'),
                    onTap: () => Navigator.of(context).pop('delete'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'live':
        await _push(_liveChannel(r));
      case 'play':
        await _push(_service.channelFor(r));
      case 'stop':
        await _service.stop(r);
      case 'delete':
        await _service.delete(r);
    }
  }

  Future<void> _seriesMenu(SeriesRule rule) async {
    final scheduled = _service.scheduledCount(rule);
    final action = await showGlassMenu<String>(
      context: context,
      builder: (context) => SwallowHeldActivate(
        child: GlassMenuDialog(
          title: Text(rule.title, maxLines: 2, overflow: TextOverflow.ellipsis),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TvMenuTile(
                  autofocus: true,
                  icon: Icons.event_busy,
                  title: tr('Stop series recording'),
                  subtitle: scheduled == 0
                      ? tr('Recordings made stay.')
                      : tr('Cancels {count} scheduled. Recordings made stay.',
                          {'count': '$scheduled'}),
                  onTap: () => Navigator.of(context).pop('stop'),
                ),
                TvMenuTile(
                  icon: Icons.close,
                  title: tr('Close'),
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted || action != 'stop') return;
    await _service.stopSeries(rule);
  }

  String _seriesStatus(SeriesRule rule) {
    final next = _service.nextOf(rule);
    final count = _service.scheduledCount(rule);
    if (next == null) return tr('Waiting for the guide');
    return '${tr('{count} scheduled', {
          'count': '$count'
        })} · ${tr('Next: {when}', {'when': _when(next)})}';
  }

  static String _size(int bytes) {
    if (bytes >= 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
    return '${(bytes / (1024 * 1024)).round()} MB';
  }

  static String _when(RecordingEntry r) {
    final start = r.startAt;
    final now = DateTime.now();
    final sameDay = start.year == now.year &&
        start.month == now.month &&
        start.day == now.day;
    final day = sameDay ? tr('Today') : DateFormat('EEE d MMM').format(start);
    return '$day ${TimeFormat.hm.format(start)}–${TimeFormat.hm.format(r.endAt)}';
  }

  @override
  Widget build(BuildContext context) {
    final all =
        _service.items.where((r) => r.state != RecState.cancelled).toList();
    final now = all
        .where((r) => !r.isDownload && r.state == RecState.recording)
        .toList();
    // Oldest start first: the order the recorder takes them in.
    final downloading = all
        .where((r) =>
            r.isDownload &&
            (r.state == RecState.recording || r.state == RecState.queued))
        .toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
    final upcoming = all
        .where(
            (r) => r.state == RecState.scheduled || r.state == RecState.waiting)
        .toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
    bool finished(RecordingEntry r) =>
        r.state != RecState.recording &&
        r.state != RecState.queued &&
        r.state != RecState.scheduled &&
        r.state != RecState.waiting;
    final downloads = all.where((r) => r.isDownload && finished(r)).toList();
    final done = all.where((r) => !r.isDownload && finished(r)).toList();
    final auto = _service.autoTeam;
    final series = _service.series;
    final offered = _service.networkFilesToOffer(_netFiles);
    final networkBytes =
        all.fold<int>(0, (s, r) => r.onNetwork ? s + r.bytes : s);
    final serverOnly = RecordingService.serverRecordingsOnly;
    var first = true;
    Widget section(String title, List<RecordingEntry> list) {
      final autofocus = first;
      first = false;
      return Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title.toUpperCase(),
                style: const TextStyle(
                    fontSize: 12, letterSpacing: 1.2, color: Colors.white54)),
            const SizedBox(height: 8),
            Wrap(
              children: [
                for (var i = 0; i < list.length; i++)
                  list[i].isDownload
                      ? _DownloadCard(
                          entry: list[i],
                          autofocus: autofocus && i == 0,
                          status: _status(list[i]),
                          onTap: () => _open(list[i]),
                          onHold: () => _menu(list[i]),
                        )
                      : _RecordingCard(
                          entry: list[i],
                          autofocus: autofocus && i == 0,
                          status: _status(list[i]),
                          onTap: () => _open(list[i]),
                          onHold: () => _menu(list[i]),
                        ),
              ],
            ),
          ],
        ),
      );
    }

    Widget seriesSection() {
      final autofocus = first;
      first = false;
      return Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('Series recordings').toUpperCase(),
                style: const TextStyle(
                    fontSize: 12, letterSpacing: 1.2, color: Colors.white54)),
            const SizedBox(height: 8),
            Wrap(children: [
              for (var i = 0; i < series.length; i++)
                _SeriesCard(
                  rule: series[i],
                  status: _seriesStatus(series[i]),
                  autofocus: autofocus && i == 0,
                  onTap: () => _seriesMenu(series[i]),
                ),
            ]),
          ],
        ),
      );
    }

    return withTvThemeIfNeeded(
      context,
      (context) => SettingsScaffold(
        // A multi-pane tool: the glass panel spans the screen.
        wide: true,
        // Windows has downloads only; Apple TV the server's recordings only.
        title: RecordingService.supported || serverOnly
            ? tr('Recordings')
            : tr('Downloads'),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          children: [
            if (auto != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(children: [
                  Icon(Icons.event_repeat,
                      size: 18, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                      tr('Recording every {team} game',
                          {'team': auto.teamName}),
                      style: const TextStyle(color: Colors.white70)),
                ]),
              ),
            // With a network folder on a server-only device (Apple TV) its
            // own section says what's there.
            if (all.isEmpty &&
                series.isEmpty &&
                offered.isEmpty &&
                !_server.any(_serverHasItems) &&
                !_dispatcharrHasItems(_dispatcharr) &&
                !_netLoading &&
                !(serverOnly && _service.settings.network != null))
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Text(
                  serverOnly
                      ? _serverRead && _dispatcharrRead
                          ? _server.isEmpty && _dispatcharr != null
                              ? tr(
                                  'Nothing on the Dispatcharr server yet. Hold OK on a live channel and pick Record on the server.')
                              : tr(
                                  'Nothing on the Tuliprox server yet. Hold OK on a live channel and pick Record on the server.')
                          : tr('Loading…')
                      : '${tr('Nothing recorded yet. Hold OK on a game in {tab} and pick Record, or hold OK on a live channel.', {
                              'tab': AppConstants.sportsTabName
                            })}\n${tr('Downloads: the Download button on a movie or show page.')}',
                  style: const TextStyle(color: Colors.white60, fontSize: 16),
                ),
              ),
            if (now.isNotEmpty) section(tr('Recording now'), now),
            if (downloading.isNotEmpty) section(tr('Downloading'), downloading),
            if (upcoming.isNotEmpty) section(tr('Scheduled'), upcoming),
            if (series.isNotEmpty) seriesSection(),
            if (downloads.isNotEmpty) section(tr('Downloads'), downloads),
            if (done.isNotEmpty) section(tr('Recorded'), done),
            if (_service.settings.network != null)
              _networkSection(offered, autofocus: first),
            for (final at in _server)
              if (_serverSection(at,
                      autofocus: first, several: _server.length > 1)
                  case final section?)
                section,
            if (_dispatcharr case final at?)
              if (_dispatcharrSection(at, autofocus: first) case final section?)
                section,
            if (all.isNotEmpty)
              Text(
                [
                  tr('{used} of {cap} GB used', {
                    'used': _size(_service.usedBytes),
                    'cap': _service.settings.capGb,
                  }),
                  // The cap is this device's; the share has its own disk.
                  if (networkBytes > 0)
                    tr('{size} in the network folder',
                        {'size': _size(networkBytes)}),
                ].join(' · '),
                style: const TextStyle(color: Colors.white38, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  /// [_serverSection] has something to show for [at].
  static bool _serverHasItems(TuliproxServerRecordings at) =>
      at.snapshot.tasks.any((r) => r.status != 'cancelled') ||
      at.rules.any((r) => r.own);

  /// "On the Tuliprox server": what the server records for this playlist
  /// user (its DVR, even with this box off) and its weekly rules. Null when
  /// there is nothing to show.
  Widget? _serverSection(TuliproxServerRecordings at,
      {required bool autofocus, required bool several}) {
    if (!_serverHasItems(at)) return null;
    final tasks = [
      for (final r in at.snapshot.tasks)
        if (r.status != 'cancelled') r
    ]..sort((a, b) => (b.programStart ?? b.completedAt ?? DateTime(0))
        .compareTo(a.programStart ?? a.completedAt ?? DateTime(0)));
    final rules = [
      for (final r in at.rules)
        if (r.own) r
    ];
    final limit = at.snapshot.privateLimitBytes;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
              (several
                      ? tr('On the Tuliprox server ({server})',
                          {'server': at.server})
                      : tr('On the Tuliprox server'))
                  .toUpperCase(),
              style: const TextStyle(
                  fontSize: 12, letterSpacing: 1.2, color: Colors.white54)),
          const SizedBox(height: 8),
          Wrap(children: [
            for (var i = 0; i < rules.length; i++)
              _RecordingCard(
                entry: _ruleEntry(rules[i],
                    channelName: _ruleNames[rules[i].virtualId]),
                autofocus: autofocus && i == 0,
                status: tr('Weekly'),
                onTap: () => _ruleMenu(at, rules[i]),
                onHold: () => _ruleMenu(at, rules[i]),
              ),
            for (var i = 0; i < tasks.length; i++)
              _RecordingCard(
                entry: _serverEntry(tasks[i]),
                autofocus: autofocus && rules.isEmpty && i == 0,
                status: _serverStatus(tasks[i]),
                onTap: () => _serverOpen(at, tasks[i]),
                onHold: () => _serverMenu(at, tasks[i]),
              ),
          ]),
          if (at.snapshot.privateUsedBytes > 0)
            Text(
                limit == null
                    ? tr('{used} used on the server', {
                        'used': _size(at.snapshot.privateUsedBytes),
                      })
                    : tr('{used} of {cap} used on the server', {
                        'used': _size(at.snapshot.privateUsedBytes),
                        'cap': _size(limit),
                      }),
                style: const TextStyle(color: Colors.white38, fontSize: 12)),
        ],
      ),
    );
  }

  /// A server recording drawn like a channel recording.
  static RecordingEntry _serverEntry(TuliproxRecording r) {
    final start = r.programStart ?? r.completedAt ?? DateTime.now();
    return RecordingEntry(
      id: 'tpx:${r.id}',
      title: r.title,
      league: '',
      gameKey: '',
      leagueId: '',
      gameStart: start,
      startAt: start,
      endAt: r.programEnd ?? start,
      channelId: '',
      channelName: r.channelName.isEmpty ? 'Tuliprox' : r.channelName,
      playlistId: '',
      url: '',
      path: '',
      program: r.title,
      bytes: r.transferredBytes,
      state: r.completed
          ? RecState.done
          : r.running
              ? RecState.recording
              : r.status == 'failed'
                  ? RecState.failed
                  : RecState.scheduled,
    );
  }

  /// A weekly server rule drawn like a channel recording.
  static RecordingEntry _ruleEntry(TuliproxRecordingRule r,
      {String? channelName}) {
    final day = DateFormat('EEEE')
        .format(DateTime(2024, 1, 1).add(Duration(days: r.weekday - 1)));
    return RecordingEntry(
      id: 'tpxrule:${r.id}',
      title: day,
      league: '',
      gameKey: '',
      leagueId: '',
      gameStart: DateTime.now(),
      startAt: DateTime.now(),
      endAt: DateTime.now(),
      channelId: '',
      channelName: channelName ??
          (r.channelId.isNotEmpty
              ? r.channelId
              : tr('Channel {id}', {'id': r.virtualId})),
      playlistId: '',
      url: '',
      path: '',
      program:
          tr('Every {day} at {time}', {'day': day, 'time': r.localStartTime}),
      seriesId: r.id,
      state: RecState.scheduled,
    );
  }

  String _serverStatus(TuliproxRecording r) {
    if (r.completed) {
      final at = r.completedAt ?? r.programStart;
      return [
        if (at != null) DateFormat('EEE d MMM').format(at),
        if (r.transferredBytes > 0) _size(r.transferredBytes),
      ].join(' · ');
    }
    if (r.running) {
      return tr('REC · {size}', {'size': _size(r.transferredBytes)});
    }
    return switch (r.status) {
      'failed' => tr('Failed'),
      'cancelling' => tr('Stopping'),
      'waiting_for_capacity' => tr('Waiting for a connection'),
      _ => r.programStart == null
          ? tr('Scheduled')
          : TimeFormat.dayTime(r.programStart!),
    };
  }

  Future<void> _serverOpen(TuliproxServerRecordings at, TuliproxRecording r) =>
      r.completed
          ? _push(Tuliprox.instance.recordingChannel(at, r))
          : _serverMenu(at, r);

  /// Play / Stop / Cancel / Delete, as the server allows now.
  Future<void> _serverMenu(
      TuliproxServerRecordings at, TuliproxRecording r) async {
    final action = await showGlassMenu<String>(
      context: context,
      builder: (context) => SwallowHeldActivate(
        child: GlassMenuDialog(
          title: Text(r.title, maxLines: 2, overflow: TextOverflow.ellipsis),
          children: [
            if (r.completed)
              TvDialogOption(
                autofocus: true,
                onPressed: () => Navigator.of(context).pop('play'),
                child: Text(tr('Play')),
              ),
            if (r.actions.contains('cancel'))
              TvDialogOption(
                autofocus: !r.completed,
                onPressed: () => Navigator.of(context).pop('cancel'),
                child: Text(
                    r.running ? tr('Stop recording') : tr('Cancel recording')),
              ),
            if (r.actions.contains('remove'))
              TvDialogOption(
                onPressed: () => Navigator.of(context).pop('remove'),
                child: Text(tr('Delete from the server')),
              ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr('Close')),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    if (action == 'play') {
      await _push(Tuliprox.instance.recordingChannel(at, r));
      return;
    }
    String? error;
    try {
      if (action == 'cancel') {
        await Tuliprox.instance.api.cancelRecording(at.login, r.id);
      } else if (action == 'remove') {
        await Tuliprox.instance.api.deleteRecording(at.login, r.id);
      }
    } catch (e) {
      error = tuliproxRecordingErrorText(e);
    }
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
    Tuliprox.instance.recordingsChanged.value++;
  }

  /// Stop a weekly server rule; the recordings it made stay unless asked.
  Future<void> _ruleMenu(
      TuliproxServerRecordings at, TuliproxRecordingRule r) async {
    final action = await showGlassMenu<String>(
      context: context,
      builder: (context) => SwallowHeldActivate(
        child: GlassMenuDialog(
          title: Text(_ruleEntry(r).program,
              maxLines: 2, overflow: TextOverflow.ellipsis),
          children: [
            TvDialogOption(
              autofocus: true,
              onPressed: () => Navigator.of(context).pop('retain'),
              child: Text(tr('Stop weekly recording')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop('cancel'),
              child: Text(tr('Stop it and cancel the ones coming up')),
            ),
            TvDialogOption(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr('Close')),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    try {
      await Tuliprox.instance.api.deleteRecordingRule(at.login, r.id,
          cancelFuture: action == 'cancel');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tuliproxRecordingErrorText(e))));
      }
    }
    Tuliprox.instance.recordingsChanged.value++;
  }

  /// [_dispatcharrSection] has something to show for [at]: recordings,
  /// rules, or (an account that may not record) why there's no Record on
  /// the server.
  static bool _dispatcharrHasItems(DispatcharrServerRecordings? at) =>
      at != null &&
      (at.recordings.isNotEmpty ||
          at.rules.isNotEmpty ||
          at.weekly.isNotEmpty ||
          !at.access.canRecord);

  /// "On the Dispatcharr server": its series and weekly rules (each with
  /// how many it has to come and the next one), then what records now,
  /// the one-off recordings to come and what it recorded. An account that
  /// may only watch gets one line on what recording needs. Null when
  /// there is nothing.
  Widget? _dispatcharrSection(DispatcharrServerRecordings at,
      {required bool autofocus}) {
    if (!_dispatcharrHasItems(at)) return null;
    final now = DateTime.now();
    final rules = at.rules;
    final weeklyIds = {for (final w in at.weekly) w.id};
    bool ruled(DispatcharrRecording r) =>
        weeklyIds.contains(r.ruleId) || rules.any((rule) => rule.covers(r));
    final running = [
      for (final r in at.recordings)
        if (r.running) r
    ]..sort((a, b) => a.start.compareTo(b.start));
    // A rule's airings show on its card, not one by one.
    final coming = [
      for (final r in at.recordings)
        if (r.upcoming(now) && !ruled(r)) r
    ]..sort((a, b) => a.start.compareTo(b.start));
    final past = [
      for (final r in at.recordings)
        if (r.finished || r.failed(now)) r
    ]..sort((a, b) => b.start.compareTo(a.start));
    final cards = <Widget>[];
    void add(Widget Function(bool autofocus) card) =>
        cards.add(card(autofocus && cards.isEmpty));
    for (final rule in rules) {
      add((focus) => _RecordingCard(
            entry: _dispatcharrRuleEntry(at, rule, now),
            artTitle: rule.title,
            autofocus: focus,
            status: _dispatcharrRuleStatus(at, rule, now),
            onTap: () => _dispatcharrRuleMenu(at, rule),
            onHold: () => _dispatcharrRuleMenu(at, rule),
          ));
    }
    for (final rule in at.weekly) {
      add((focus) => _RecordingCard(
            entry: _dispatcharrWeeklyEntry(at, rule, now),
            artTitle:
                _dispatcharrArtTitle(_dispatcharrWeeklyEntry(at, rule, now)),
            autofocus: focus,
            status: _dispatcharrWeeklyStatus(at, rule, now),
            onTap: () => _dispatcharrWeeklyMenu(at, rule),
            onHold: () => _dispatcharrWeeklyMenu(at, rule),
          ));
    }
    for (final r in [...running, ...coming, ...past]) {
      add((focus) => _RecordingCard(
            entry: _dispatcharrEntry(at, r, now),
            artTitle: r.title.isEmpty ? null : r.title,
            artChannel: _playlistChannelFor(r.tvgId, at.channelNames[r.channelId]),
            autofocus: focus,
            status: _dispatcharrStatus(r, now),
            onTap: () => _dispatcharrOpen(at, r),
            onHold: () => _dispatcharrMenu(at, r),
          ));
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('On the Dispatcharr server').toUpperCase(),
              style: const TextStyle(
                  fontSize: 12, letterSpacing: 1.2, color: Colors.white54)),
          const SizedBox(height: 8),
          if (!at.access.canRecord) const DispatcharrNeedsManage(),
          if (cards.isNotEmpty) Wrap(children: cards),
        ],
      ),
    );
  }

  /// The programme title a card's TMDB picture is looked up by: none when
  /// the card only names its channel.
  static String? _dispatcharrArtTitle(RecordingEntry e) =>
      e.title.isEmpty || e.title == e.channelName ? null : e.title;

  /// A Dispatcharr recording drawn like a channel recording.
  /// The playlist channel a Dispatcharr recording is on: the one with its
  /// programme's guide id, else the one named like the server's channel
  /// (first copy). Null when none, or the playlists aren't loaded.
  Channel? _playlistChannelFor(String tvgId, String? name) {
    final key = '$tvgId\u0000${name ?? ''}';
    if (_artChannels.containsKey(key)) return _artChannels[key];
    final playlist = context.read<PlaylistManager?>();
    if (playlist == null) return null;
    final id = tvgId.isEmpty ? '' : normalizeEpgId(tvgId);
    final wanted = (name ?? '').trim().toLowerCase();
    Channel? byName;
    Channel? found;
    for (final c in playlist.sportsChannels()) {
      if (id.isNotEmpty && normalizeEpgId(c.epgId) == id) {
        found = c;
        break;
      }
      if (byName == null &&
          wanted.isNotEmpty &&
          c.name.trim().toLowerCase() == wanted) {
        byName = c;
      }
    }
    return _artChannels[key] = found ?? byName;
  }

  /// [_playlistChannelFor]'s answers while this page is open.
  final Map<String, Channel?> _artChannels = {};

  RecordingEntry _dispatcharrEntry(
      DispatcharrServerRecordings at, DispatcharrRecording r, DateTime now) {
    final channel = at.channelNames[r.channelId] ?? 'Dispatcharr';
    final title = r.title.isEmpty ? channel : r.title;
    return RecordingEntry(
      id: 'dsp:${r.id}',
      title: title,
      league: '',
      gameKey: '',
      leagueId: '',
      gameStart: r.start,
      startAt: r.start,
      endAt: r.end,
      channelId: '',
      channelName: channel,
      channelLogo: _dispatcharrLogos[r.channelId],
      playlistId: '',
      url: '',
      path: '',
      program: r.subtitle.isEmpty ? title : '$title · ${r.subtitle}',
      bytes: r.bytes,
      state: r.running
          ? RecState.recording
          : r.status == 'interrupted'
              ? RecState.interrupted
              : r.finished
                  ? RecState.done
                  : r.failed(now)
                      ? RecState.failed
                      : RecState.scheduled,
    );
  }

  /// A Dispatcharr series rule drawn like a channel recording: its title,
  /// which airings, and the next one.
  RecordingEntry _dispatcharrRuleEntry(DispatcharrServerRecordings at,
      DispatcharrSeriesRule rule, DateTime now) {
    final id = rule.channelId;
    final channel = (id == null ? null : at.channelNames[id]) ??
        (rule.tvgId.isEmpty ? 'Dispatcharr' : rule.tvgId);
    final next = _dispatcharrComing(at, rule, now).firstOrNull;
    return RecordingEntry(
      id: 'dsprule:${rule.tvgId}|${rule.title}',
      title: rule.title,
      league: '',
      gameKey: '',
      leagueId: '',
      gameStart: now,
      startAt: now,
      endAt: now,
      channelId: '',
      channelName: channel,
      channelLogo: id == null ? null : _dispatcharrLogos[id],
      playlistId: '',
      url: '',
      path: '',
      program: [
        '${rule.title} · ${rule.newOnly ? tr('New episodes only') : tr('Every airing')}',
        if (next != null)
          tr('Next: {when}', {'when': _when(_dispatcharrEntry(at, next, now))}),
      ].join('\n'),
      seriesId: 'dsprule:${rule.tvgId}|${rule.title}',
      state: RecState.scheduled,
    );
  }

  /// The airings [rule] has to come, soonest first.
  static List<DispatcharrRecording> _dispatcharrComing(
          DispatcharrServerRecordings at,
          DispatcharrSeriesRule rule,
          DateTime now) =>
      [
        for (final r in at.recordings)
          if (r.upcoming(now) && rule.covers(r)) r
      ]..sort((a, b) => a.start.compareTo(b.start));

  /// "3 scheduled", or waiting for the server's guide to list one.
  String _dispatcharrRuleStatus(DispatcharrServerRecordings at,
      DispatcharrSeriesRule rule, DateTime now) {
    final count = _dispatcharrComing(at, rule, now).length;
    return count == 0
        ? tr('Waiting for the guide')
        : tr('{count} scheduled', {'count': '$count'});
  }

  /// The recordings weekly [rule] has to come, soonest first.
  static List<DispatcharrRecording> _dispatcharrWeeklyComing(
          DispatcharrServerRecordings at,
          DispatcharrRecurringRule rule,
          DateTime now) =>
      [
        for (final r in at.recordings)
          if (r.ruleId == rule.id && r.upcoming(now)) r
      ]..sort((a, b) => a.start.compareTo(b.start));

  /// A Dispatcharr weekly rule drawn like a channel recording: its name,
  /// days and time (this device's clock: from its next recording when
  /// there is one), and its last day.
  RecordingEntry _dispatcharrWeeklyEntry(DispatcharrServerRecordings at,
      DispatcharrRecurringRule rule, DateTime now) {
    final channel = at.channelNames[rule.channelId] ?? 'Dispatcharr';
    final next = _dispatcharrWeeklyComing(at, rule, now).firstOrNull;
    String dayName(int d) =>
        DateFormat('EEEE').format(DateTime(2024, 1, 1).add(Duration(days: d)));
    final String days;
    final String time;
    if (next != null && rule.days.length <= 1) {
      days = DateFormat('EEEE').format(next.start);
      time = TimeFormat.hm.format(next.start);
    } else {
      // Dispatcharr's own clock (a rule made in its page, or none to come).
      days = rule.days.map(dayName).join(', ');
      final parts = rule.startTime.split(':');
      time = TimeFormat.hm.format(DateTime(
          2024,
          1,
          1,
          int.tryParse(parts.first) ?? 0,
          parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0));
    }
    final name = rule.name.isEmpty ? channel : rule.name;
    final end = rule.endDate;
    return RecordingEntry(
      id: 'dspweekly:${rule.id}',
      title: name,
      league: '',
      gameKey: '',
      leagueId: '',
      gameStart: now,
      startAt: now,
      endAt: now,
      channelId: '',
      channelName: channel,
      channelLogo: _dispatcharrLogos[rule.channelId],
      playlistId: '',
      url: '',
      path: '',
      program: [
        '$name · ${tr('Every {day} at {time}', {'day': days, 'time': time})}',
        if (end != null) tr('Until {date}', {'date': dispatcharrEndDate(end)}),
      ].join('\n'),
      seriesId: 'dspweekly:${rule.id}',
      state: RecState.scheduled,
    );
  }

  /// "4 scheduled", or Weekly when none is left to come.
  String _dispatcharrWeeklyStatus(DispatcharrServerRecordings at,
      DispatcharrRecurringRule rule, DateTime now) {
    final count = _dispatcharrWeeklyComing(at, rule, now).length;
    return count == 0
        ? tr('Weekly')
        : tr('{count} scheduled', {'count': '$count'});
  }

  /// Stop a weekly rule: Dispatcharr cancels the recordings it has to come
  /// (one recording now and the finished ones stay).
  Future<void> _dispatcharrWeeklyMenu(
      DispatcharrServerRecordings at, DispatcharrRecurringRule rule) async {
    if (!at.access.canRecord) return;
    final scheduled = _dispatcharrWeeklyComing(at, rule, DateTime.now()).length;
    final action = await showGlassMenu<String>(
      context: context,
      builder: (context) => SwallowHeldActivate(
        child: GlassMenuDialog(
          title: Text(rule.name.isEmpty ? 'Dispatcharr' : rule.name,
              maxLines: 2, overflow: TextOverflow.ellipsis),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TvMenuTile(
                  autofocus: true,
                  icon: Icons.event_busy,
                  title: tr('Stop weekly recording'),
                  subtitle: scheduled == 0
                      ? tr('Recordings made stay.')
                      : tr('Cancels {count} scheduled. Recordings made stay.',
                          {'count': '$scheduled'}),
                  onTap: () => Navigator.of(context).pop('stop'),
                ),
                TvMenuTile(
                  icon: Icons.close,
                  title: tr('Close'),
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (action != 'stop' || !mounted) return;
    try {
      await DispatcharrDvr.instance.deleteWeekly(at, rule);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(dispatcharrRecordingErrorText(e))));
      }
    }
  }

  String _dispatcharrStatus(DispatcharrRecording r, DateTime now) {
    if (r.running) return tr('REC');
    if (r.status == 'interrupted') {
      return r.bytes > 0
          ? tr('Interrupted · {size}', {'size': _size(r.bytes)})
          : tr('Failed');
    }
    if (r.finished) {
      return [
        DateFormat('EEE d MMM').format(r.start),
        if (r.status == 'stopped') tr('Stopped'),
        if (r.bytes > 0) _size(r.bytes),
      ].join(' · ');
    }
    if (r.failed(now)) return tr('Failed');
    return TimeFormat.dayTime(r.start);
  }

  /// OK: a finished recording plays; anything else opens its menu.
  Future<void> _dispatcharrOpen(
          DispatcharrServerRecordings at, DispatcharrRecording r) =>
      r.finished
          ? _push(DispatcharrDvr.instance.recordingChannel(at, r))
          : _dispatcharrMenu(at, r);

  /// Play / Stop / Cancel / Delete, as the account may (Dispatcharr's DVR
  /// access: watching only = Play).
  Future<void> _dispatcharrMenu(
      DispatcharrServerRecordings at, DispatcharrRecording r) async {
    final now = DateTime.now();
    final manage = at.access.canRecord;
    final playable = r.finished || r.running;
    final action = await showGlassMenu<String>(
      context: context,
      builder: (context) => SwallowHeldActivate(
        child: GlassMenuDialog(
          title: Text(r.title.isEmpty ? 'Dispatcharr' : r.title,
              maxLines: 2, overflow: TextOverflow.ellipsis),
          children: [
            if (playable)
              TvDialogOption(
                autofocus: true,
                onPressed: () => Navigator.of(context).pop('play'),
                child: Text(tr('Play')),
              ),
            if (manage && r.running)
              TvDialogOption(
                onPressed: () => Navigator.of(context).pop('stop'),
                child: Text(tr('Stop recording')),
              ),
            if (manage && r.upcoming(now))
              TvDialogOption(
                autofocus: !playable,
                onPressed: () => Navigator.of(context).pop('delete'),
                child: Text(tr('Cancel recording')),
              )
            else if (manage)
              TvDialogOption(
                autofocus: !playable,
                onPressed: () => Navigator.of(context).pop('delete'),
                child: Text(tr('Delete from the server')),
              ),
            TvDialogOption(
              autofocus: !playable && !manage,
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr('Close')),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    if (action == 'play') {
      await _push(DispatcharrDvr.instance.recordingChannel(at, r));
      return;
    }
    try {
      if (action == 'stop') {
        await DispatcharrDvr.instance.stop(at, r);
      } else if (action == 'delete') {
        await DispatcharrDvr.instance.delete(at, r);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(dispatcharrRecordingErrorText(e))));
      }
    }
  }

  /// Stop a series rule: the server also cancels the airings it has to
  /// come; what it recorded stays.
  Future<void> _dispatcharrRuleMenu(
      DispatcharrServerRecordings at, DispatcharrSeriesRule rule) async {
    if (!at.access.canRecord) return;
    final now = DateTime.now();
    final scheduled =
        at.recordings.where((r) => r.upcoming(now) && rule.covers(r)).length;
    final action = await showGlassMenu<String>(
      context: context,
      builder: (context) => SwallowHeldActivate(
        child: GlassMenuDialog(
          title: Text(rule.title, maxLines: 2, overflow: TextOverflow.ellipsis),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TvMenuTile(
                  autofocus: true,
                  icon: Icons.event_busy,
                  title: tr('Stop series recording'),
                  subtitle: scheduled == 0
                      ? tr('Recordings made stay.')
                      : tr('Cancels {count} scheduled. Recordings made stay.',
                          {'count': '$scheduled'}),
                  onTap: () => Navigator.of(context).pop('stop'),
                ),
                TvMenuTile(
                  icon: Icons.close,
                  title: tr('Close'),
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (action != 'stop' || !mounted) return;
    try {
      await DispatcharrDvr.instance.deleteRule(at, rule);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(dispatcharrRecordingErrorText(e))));
      }
    }
  }

  /// "Network folder": what other devices saved there. OK = Copy to this
  /// device / Play from the network folder.
  Widget _networkSection(List<NetworkFile> files, {required bool autofocus}) {
    Widget note(String text) => Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 6),
          child: Text(text,
              style: const TextStyle(color: Colors.white38, fontSize: 12)),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('On the network folder').toUpperCase(),
              style: const TextStyle(
                  fontSize: 12, letterSpacing: 1.2, color: Colors.white54)),
          const SizedBox(height: 8),
          if (_netLoading && files.isEmpty)
            note(tr('Looking in the network folder…'))
          else if (_netError != null)
            note(tr("The network folder can't be reached: {reason}",
                {'reason': tr(_netError!)}))
          else if (files.isEmpty)
            note(tr(
                'Nothing new there. Downloads and recordings that another device saves there show up here.'))
          else
            Wrap(children: [
              for (var i = 0; i < files.length; i++)
                _DownloadCard(
                  entry: _displayEntry(files[i]),
                  autofocus: autofocus && i == 0,
                  status: _size(files[i].size),
                  icon: Icons.folder_shared_outlined,
                  // Apple TV / iPhone can't copy: OK plays at once.
                  onTap: () => RecordingService.downloadsSupported
                      ? _openNetworkFile(files[i])
                      : playDownloadChannel(context, files[i].toChannel()),
                  onHold: () => _openNetworkFile(files[i]),
                ),
            ]),
        ],
      ),
    );
  }

  Future<void> _openNetworkFile(NetworkFile f) async {
    if (!await networkFileMenu(context, f) || !mounted) return;
    setState(() => _netFiles = [
          for (final n in _netFiles)
            if (n.path != f.path) n
        ]);
    unawaited(_loadNetwork());
  }

  /// A network file drawn like a download card (poster, title, show).
  static RecordingEntry _displayEntry(NetworkFile f) => RecordingEntry(
        id: f.path,
        title: f.title,
        league: f.group,
        gameKey: '',
        leagueId: '',
        gameStart: f.modified,
        startAt: f.modified,
        endAt: f.modified,
        channelId: '',
        channelName: '',
        playlistId: '',
        url: '',
        path: f.path,
        kind: 'download',
        poster: f.poster,
        state: RecState.done,
        bytes: f.size,
        totalBytes: f.size,
      );

  String _status(RecordingEntry r) {
    if (r.isDownload) return _downloadStatus(r);
    return switch (r.state) {
      RecState.recording => tr('REC · {size}', {'size': _size(r.bytes)}),
      RecState.queued => tr('Waiting'),
      RecState.scheduled => _when(r),
      RecState.waiting => tr('Waiting for a channel'),
      RecState.done ||
      RecState.stopped =>
        '${DateFormat('EEE d MMM').format(r.gameStart)} · ${_size(r.bytes)}',
      RecState.interrupted =>
        tr('Interrupted · {size}', {'size': _size(r.bytes)}),
      RecState.missed => tr('Missed'),
      RecState.failed => tr('Failed'),
      RecState.cancelled => '',
    };
  }

  String _percent(RecordingEntry r) =>
      r.progress == null ? _size(r.bytes) : '${(r.progress! * 100).floor()}%';

  String _downloadStatus(RecordingEntry r) => switch (r.state) {
        RecState.recording => r.progress == null
            ? _size(r.bytes)
            : '${_percent(r)} · ${_size(r.bytes)} / ${_size(r.totalBytes)}',
        RecState.queued => r.note == 'connection'
            ? tr('Waits for a free connection')
            : tr('Waiting its turn'),
        RecState.scheduled => downloadStartLabel(r.startAt, DateTime.now()),
        RecState.done when r.complete =>
          tr('Downloaded · {size}', {'size': _size(r.bytes)}),
        RecState.interrupted => tr('Interrupted · {pct}', {'pct': _percent(r)}),
        RecState.failed => tr('Failed'),
        RecState.missed => tr('Missed'),
        _ => tr('Stopped · {pct}', {'pct': _percent(r)}),
      };
}

/// A download in the Recordings tab: poster, title, how far it got.
class _DownloadCard extends StatefulWidget {
  const _DownloadCard({
    required this.entry,
    required this.status,
    required this.onTap,
    required this.onHold,
    this.autofocus = false,
    this.icon,
  });

  final RecordingEntry entry;
  final String status;
  final VoidCallback onTap;
  final VoidCallback onHold;
  final bool autofocus;

  /// Instead of the download state's icon (a file in the network folder).
  final IconData? icon;

  @override
  State<_DownloadCard> createState() => _DownloadCardState();
}

class _DownloadCardState extends State<_DownloadCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final r = widget.entry;
    final active = r.state == RecState.recording;
    final bad = r.state == RecState.failed || r.state == RecState.missed;
    final progress = r.progress;
    final poster = (r.poster?.isEmpty ?? true) ? null : r.poster;
    return Padding(
      padding: const EdgeInsets.only(right: 12, top: 4, bottom: 8),
      child: HoldToActivate(
        onTap: widget.onTap,
        onHold: widget.onHold,
        child: InkLayer(
            child: InkWell(
          autofocus: widget.autofocus,
          borderRadius: BorderRadius.circular(16),
          onTap: widget.onTap,
          onLongPress: widget.onHold,
          // The border + glow is the focus look (InkWell's grey highlight
          // showed around the unscaled card).
          focusColor: Colors.transparent,
          onFocusChange: (f) => setState(() => _focused = f),
          child: AnimatedScale(
            scale: _focused ? 1.05 : 1.0,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: Container(
              width: _RecordingCard.width,
              height: _RecordingCard.height,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                // With a poster, the card is the poster's own colours (a soft
                // copy behind a dark scrim), not the Sports Trak sheen: that
                // turned the whole card a flat gold block (owner photo,
                // 2026-11-10).
                color: poster == null
                    ? (_focused ? null : Colors.white.withValues(alpha: 0.07))
                    : Colors.black,
                gradient: poster == null && _focused
                    ? sportsFocusSheen(scheme)
                    : null,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: _focused ? scheme.primary : Colors.white10,
                    width: _focused ? 2.5 : 1),
                boxShadow: GlassBlur.shadows(_focused
                    ? [
                        BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.35),
                            blurRadius: 16)
                      ]
                    : null),
              ),
              child: Stack(children: [
                if (poster != null) ...[
                  // A tiny decode stretched over the card reads as a blur
                  // without a blur filter's cost (PosterCard does the same).
                  Positioned.fill(
                    child: HdNetworkImage(
                      url: poster,
                      kind: ImageKind.poster,
                      fit: BoxFit.cover,
                      decodeWidth: 24,
                      errorWidget: (_) => const SizedBox.shrink(),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Colors.black.withValues(alpha: 0.45),
                            Colors.black.withValues(alpha: 0.78),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.all(9),
                  child: Row(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 76,
                        height: double.infinity,
                        child: poster == null
                            ? Container(
                                color: Colors.white10,
                                child: const Icon(Icons.movie_outlined,
                                    color: Colors.white38))
                            : HdNetworkImage(
                                url: poster,
                                kind: ImageKind.poster,
                                decodeWidth: 160,
                                fit: BoxFit.cover,
                                errorWidget: (_) =>
                                    Container(color: Colors.white10)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (r.league.isNotEmpty)
                            Text(r.league.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 10.5,
                                    letterSpacing: 1,
                                    color: Colors.white54)),
                          Text(r.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 14.5,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                  color: _focused
                                      ? scheme.primary
                                      : Colors.white)),
                          const Spacer(),
                          if (progress != null && !r.complete) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 4,
                                backgroundColor: Colors.white12,
                                color: active ? scheme.primary : Colors.white38,
                              ),
                            ),
                            const SizedBox(height: 5),
                          ],
                          Row(children: [
                            Icon(
                                widget.icon ??
                                    (r.complete
                                        ? Icons.download_done_rounded
                                        : active
                                            ? Icons.downloading_rounded
                                            : Icons.download_rounded),
                                size: 14,
                                color: bad ? Colors.redAccent : Colors.white60),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(widget.status,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: bad
                                          ? Colors.redAccent
                                          : Colors.white70)),
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
          ),
        )),
      ),
    );
  }
}

class _RecordingCard extends StatefulWidget {
  const _RecordingCard({
    required this.entry,
    required this.status,
    required this.onTap,
    required this.onHold,
    this.autofocus = false,
    this.artTitle,
    this.artChannel,
  });

  final RecordingEntry entry;
  final String status;
  final VoidCallback onTap;
  final VoidCallback onHold;
  final bool autofocus;

  /// The programme whose TMDB picture fills the card (Dispatcharr server
  /// cards, ProgrammeArtBuilder); null = the channel logo as before.
  final String? artTitle;

  /// The playlist channel it records (a Dispatcharr recording's, found by
  /// its guide id or name): the guide's own picture and the game poster
  /// ([ProgrammePictureBuilder]) look there. Null = TMDB only.
  final Channel? artChannel;

  // Same size as a Sports Trak game card.
  static const double width = 268;
  static const double height = 132;

  @override
  State<_RecordingCard> createState() => _RecordingCardState();
}

class _RecordingCardState extends State<_RecordingCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final title = widget.artTitle;
    if (title == null) return _card(context, null);
    final r = widget.entry;
    return ProgrammePictureBuilder(
        channel: widget.artChannel,
        start: widget.artChannel == null ? null : r.startAt,
        stop: widget.artChannel == null ? null : r.endAt,
        title: title,
        builder: _card);
  }

  Widget _card(BuildContext context, ProgrammePicture? picture) {
    final art = picture?.tmdb;
    final image = picture?.imageUrl;
    final game = picture?.game;
    final scheme = Theme.of(context).colorScheme;
    final r = widget.entry;
    final rec = r.state == RecState.recording;
    final bad = r.state == RecState.failed ||
        r.state == RecState.missed ||
        r.state == RecState.interrupted;

    Widget teamLine(String? logo, String name, String abbr, String? color,
        {String? joiner}) {
      return Row(children: [
        SizedBox(
          width: 22,
          child: joiner == null
              ? const SizedBox()
              : Text(joiner,
                  style: const TextStyle(fontSize: 12, color: Colors.white54)),
        ),
        SportsLogo(url: logo, size: 30, fallback: abbr, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
        ),
      ]);
    }

    final body = r.isChannel && picture != null
        // The picture shows the programme: its words, the logo in a corner.
        ? Text(r.program.isEmpty ? tr('Live channel') : r.program,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 15,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                shadows: GlassBlur.shadows(
                    const [Shadow(blurRadius: 6, color: Colors.black)])))
        : r.isChannel
            ? Row(children: [
                SportsLogo(
                    url: r.channelLogo,
                    size: 52,
                    fallback: r.channelName.isEmpty
                        ? 'TV'
                        : r.channelName.substring(0, 1),
                    color: null),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                      r.program.isEmpty ? tr('Live channel') : r.program,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
              ])
            : r.team2.isEmpty
                // Golf / racing: one line, the event.
                ? teamLine(r.logo, r.team1, r.abbr1, r.color1)
                : Column(children: [
                    teamLine(r.logo, r.team1, r.abbr1, r.color1),
                    const SizedBox(height: 4),
                    teamLine(r.logo2, r.team2, r.abbr2, r.color2, joiner: 'vs'),
                  ]);

    return Padding(
      padding: const EdgeInsets.only(right: 12, top: 4, bottom: 8),
      child: HoldToActivate(
        onTap: widget.onTap,
        onHold: widget.onHold,
        child: InkLayer(
            child: InkWell(
          autofocus: widget.autofocus,
          borderRadius: BorderRadius.circular(16),
          onTap: widget.onTap,
          onLongPress: widget.onHold,
          onFocusChange: (f) => setState(() => _focused = f),
          child: AnimatedScale(
            scale: _focused ? 1.05 : 1.0,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: Container(
              width: _RecordingCard.width,
              height: _RecordingCard.height,
              clipBehavior: picture == null ? Clip.none : Clip.antiAlias,
              decoration: BoxDecoration(
                color: _focused ? null : Colors.white.withValues(alpha: 0.07),
                gradient: _focused ? sportsFocusSheen(scheme) : null,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: _focused
                        ? scheme.primary
                        : rec
                            ? Colors.redAccent.withValues(alpha: 0.6)
                            : Colors.white10,
                    width: _focused ? 2.5 : 1),
                boxShadow: GlassBlur.shadows(_focused
                    ? [
                        BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.35),
                            blurRadius: 16)
                      ]
                    : null),
              ),
              child: Stack(children: [
                // A game Sports Trak knows: its drawn poster is the card,
                // the status in a corner.
                if (game != null) ...[
                  Positioned.fill(child: GamePoster(game: game)),
                  Positioned(
                    top: 6,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(4)),
                      child: Text(widget.status,
                          maxLines: 1,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: rec || bad
                                  ? Colors.redAccent
                                  : Colors.white)),
                    ),
                  ),
                ],
                if (image != null || art != null) ...[
                  Positioned.fill(
                    child: image != null
                        ? ProgrammeImageFill(
                            url: image, fallback: const SizedBox.shrink())
                        : CachedNetworkImage(
                      imageUrl: art!.backdropUrl((_RecordingCard.width *
                              MediaQuery.devicePixelRatioOf(context))
                          .round()),
                      fit: BoxFit.cover,
                      // Decoded at the card's size (CLAUDE.md §10 (6)).
                      memCacheWidth: (_RecordingCard.width *
                              MediaQuery.devicePixelRatioOf(context))
                          .round(),
                      placeholder: (_, __) => const SizedBox.shrink(),
                      errorWidget: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                  // A card-sized shade so the words stay readable.
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Color(0xCC000000), Color(0x66000000)],
                        ),
                      ),
                    ),
                  ),
                  if (r.channelLogo != null)
                    Positioned(
                      right: 10,
                      bottom: 8,
                      child: SportsLogo(
                          url: r.channelLogo,
                          size: 24,
                          fallback: r.channelName.isEmpty
                              ? 'TV'
                              : r.channelName.substring(0, 1),
                          color: null),
                    ),
                ],
                if (game == null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Flexible(
                          child: Text(
                              (r.isChannel ? r.channelName : r.league)
                                  .toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 11,
                                  letterSpacing: 1,
                                  color: Colors.white54)),
                        ),
                        const SizedBox(width: 6),
                        if (r.seriesId.isNotEmpty)
                          const Padding(
                            padding: EdgeInsets.only(right: 4),
                            child: Icon(Icons.event_repeat,
                                size: 13, color: Colors.white54),
                          ),
                        if (rec)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 5),
                            decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.redAccent),
                          ),
                        Text(widget.status,
                            maxLines: 1,
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: rec || bad
                                    ? Colors.redAccent
                                    : Colors.white)),
                      ]),
                      const Spacer(),
                      body,
                      const Spacer(),
                      if (!r.isChannel && r.channelName.isNotEmpty)
                        Text(r.channelName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 11.5, color: Colors.white54)),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        )),
      ),
    );
  }
}

/// One series recording (hold OK on a guide programme > Record series):
/// same size as a recording card, OK = Stop series recording.
class _SeriesCard extends StatefulWidget {
  const _SeriesCard({
    required this.rule,
    required this.status,
    required this.onTap,
    this.autofocus = false,
  });

  final SeriesRule rule;
  final String status;
  final VoidCallback onTap;
  final bool autofocus;

  @override
  State<_SeriesCard> createState() => _SeriesCardState();
}

class _SeriesCardState extends State<_SeriesCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rule = widget.rule;
    return Padding(
      padding: const EdgeInsets.only(right: 12, top: 4, bottom: 8),
      child: HoldToActivate(
        onTap: widget.onTap,
        onHold: widget.onTap,
        child: InkLayer(
            child: InkWell(
          autofocus: widget.autofocus,
          borderRadius: BorderRadius.circular(16),
          onTap: widget.onTap,
          onLongPress: widget.onTap,
          onFocusChange: (f) => setState(() => _focused = f),
          child: AnimatedScale(
            scale: _focused ? 1.05 : 1.0,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: Container(
              width: _RecordingCard.width,
              height: _RecordingCard.height,
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
              decoration: BoxDecoration(
                color: _focused ? null : Colors.white.withValues(alpha: 0.07),
                gradient: _focused ? sportsFocusSheen(scheme) : null,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: _focused ? scheme.primary : Colors.white10,
                    width: _focused ? 2.5 : 1),
                boxShadow: GlassBlur.shadows(_focused
                    ? [
                        BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.35),
                            blurRadius: 16)
                      ]
                    : null),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Flexible(
                      child: Text(rule.channelName.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11,
                              letterSpacing: 1,
                              color: Colors.white54)),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.event_repeat, size: 15, color: scheme.primary),
                    if (rule.skipRepeats) ...[
                      const SizedBox(width: 4),
                      Text(tr('No repeats'),
                          style: const TextStyle(
                              fontSize: 11, color: Colors.white60)),
                    ],
                  ]),
                  const Spacer(),
                  Row(children: [
                    SportsLogo(
                        url: rule.channelLogo,
                        size: 44,
                        fallback: rule.channelName.isEmpty
                            ? 'TV'
                            : rule.channelName.substring(0, 1),
                        color: null),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(rule.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 15,
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ),
                  ]),
                  const Spacer(),
                  Text(widget.status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11.5, color: Colors.white70)),
                ],
              ),
            ),
          ),
        )),
      ),
    );
  }
}
