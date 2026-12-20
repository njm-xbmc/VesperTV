import '../widgets/glass_menu.dart';
import '../widgets/baked_backdrop.dart';
import '../widgets/gold_tag.dart';
import '../widgets/hidden_channel_tag.dart';
import '../utils/refined_finish.dart';
import '../widgets/sports_league_rail.dart';
import '../widgets/sports_mode_live_panel.dart';
import '../widgets/sports_mode_shell.dart';
import '../widgets/sports_mode_toggle.dart';
import '../services/app_exit.dart';
import '../services/viewer_profile_service.dart';
import 'archive_screen.dart';
import 'tv_home_screen.dart';
import 'search_screen.dart';
import 'home_screen.dart';
import 'multiview_screen.dart';
import 'desktop_multiview_screen.dart';
import 'recordings_screen.dart';
import 'settings/settings_menu_screen.dart';
import 'settings/profiles_screen.dart';
import '../services/game_reminders.dart';
import '../widgets/game_reminder_menu_tile.dart';
import '../widgets/game_score_alert_menu_tile.dart';
import '../widgets/game_reminder_timing_menu.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:media_kit/media_kit.dart' show Player;
import 'package:media_kit_video/media_kit_video.dart'
    show NoVideoControls, Video, VideoController;
import 'package:provider/provider.dart';

import '../utils/constants.dart';
import '../models/channel.dart';
import '../models/sports.dart';
import '../services/app_preferences.dart';
import '../services/desktop_mini_player.dart';
import '../services/epg_service.dart';
import '../services/playback_service.dart';
import '../services/guide_key.dart';
import '../services/profile_gate.dart';
import '../services/playlist_manager.dart';
import '../services/recording_service.dart';
import '../services/sports_channel_matcher.dart';
import '../services/sports_channel_library.dart';
import '../services/sports_follows.dart';
import '../services/sports_ranks.dart';
import '../services/sports_service.dart';
import '../widgets/vpn_helper_prompt.dart';
import '../services/storage_service.dart';
import '../services/apple_tv_render_size.dart';
import '../services/external_player.dart';
import '../utils/time_format.dart';
import '../utils/route_observer.dart';
import '../utils/tv_theme.dart';
import '../widgets/video_tap_layer.dart';
import '../widgets/team_match_card.dart';
import '../utils/focus_look.dart';
import '../widgets/hold_to_activate.dart';
import '../widgets/roll_down_menu.dart';
import '../widgets/live_resume_hint.dart';
import '../widgets/player_controls.dart';
import '../widgets/rec_cue.dart';
import '../widgets/sports_matchup_stats.dart';
import '../widgets/settings_scaffold.dart';
import '../widgets/sports_trak_name.dart';
import '../widgets/sports_widgets.dart';
import '../widgets/tv_menu_tile.dart';
import '../widgets/tv_text_field_gate.dart';
import 'desktop_player_screen.dart';
import 'player_screen.dart';
import 'sports_channels_screen.dart';
import 'sports_live_list_screen.dart';
import 'sports_my_teams_screen.dart';
import 'sports_league_manager_screen.dart';
import 'sports_standings_screen.dart';
import 'sports_highlights_screen.dart';
import '../l10n/l10n.dart';
import '../utils/desktop_platform.dart';
import '../widgets/desktop_video_status.dart';
import '../widgets/plane_video.dart';
import '../services/game_highlights.dart';
import '../utils/app_store.dart';
import '../widgets/game_highlights_sheet.dart';

// Keep UI and playback routing on the same Flutter target. This also lets
// Android widget tests on a Windows development PC exercise the TV path.
bool get _desktopSports => usesMediaKitTarget;

/// Hints worded for a mouse and keyboard (Click, Esc): computers only, not
/// Apple TV's remote (it said "Click ... Esc: stop" there).
bool get _mouseHints => _desktopSports && !isAppleTv;

/// [games] grouped by league in [leagues]' order (start order kept inside
/// each league), so a night of NHL + NBA + NFL reads as blocks with a league
/// divider between them (user request: "each league on its own row" — kept
/// as one row per Live / Later / Final instead, so what's live stays first).
///
/// [soonestFirst] (games to come: Later today, the next days): the league
/// whose first game starts soonest leads, the league order only breaks ties.
/// With the league order alone, tonight's NHL games came before the nine
/// Champions League games of the early afternoon, which sat far to the right
/// of the row (dajokahn, 2026-11-25, LOG-5MXR4H).
@visibleForTesting
List<SportsGame> sportsGamesByLeague(
    Iterable<SportsGame> games, List<SportsLeague> leagues,
    {bool soonestFirst = false}) {
  final order = {for (final (i, l) in leagues.indexed) l.id: i};
  final first = <String, DateTime>{};
  if (soonestFirst) {
    for (final g in games) {
      final at = first[g.league.id];
      if (at == null || g.start.isBefore(at)) first[g.league.id] = g.start;
    }
  }
  final list = games.indexed.toList()
    ..sort((a, b) {
      final la = a.$2.league.id, lb = b.$2.league.id;
      if (la != lb) {
        if (soonestFirst) {
          final t = first[la]!.compareTo(first[lb]!);
          if (t != 0) return t;
        }
        final c =
            (order[la] ?? order.length).compareTo(order[lb] ?? order.length);
        return c != 0 ? c : la.compareTo(lb);
      }
      return a.$1.compareTo(b.$1);
    });
  return [for (final e in list) e.$2];
}

/// Sports: today's games across the user's leagues with logos, records,
/// live scores and the IPTV channel each game is on (see
/// [SportsChannelMatcher] for how channels are found). Select a game for its
/// channels; when none was found — or the wrong one — the user picks it once
/// and can have it remembered for that team.
///
/// D-pad layout, top to bottom: league chips, one tools row (live count, day
/// menu, Standings / My Teams / Networks), then one horizontal row per
/// section (Live now / Later today / the next three days / Final; only the
/// picked day's rows on another day). Up/Down move between those
/// zones explicitly (CLAUDE.md §10: default traversal across differently
/// shaped rows is unreliable); Left/Right is plain traversal inside a row.
class SportsScreen extends StatefulWidget {
  const SportsScreen(
      {super.key,
      this.home = false,
      this.service,
      this.initialGameKey,
      this.initialDay});
  final String? initialGameKey;
  final DateTime? initialDay;
  final bool home;

  /// A supplied service lets navigation tests run without live feeds.
  final SportsService? service;

  @override
  State<SportsScreen> createState() => _SportsScreenState();
}

class _Section {
  _Section(this.id, this.label, this.games,
      {String? kind,
      this.league,
      this.head = true,
      this.splittable = false,
      this.team,
      List<SportsGame>? all})
      : kind = kind ?? id,
        all = all ?? games;
  final String id;
  final String label;
  final List<SportsGame> games;

  /// The section this row belongs to ('live', 'pre', 'day1', 'post'...):
  /// [id] itself, or the section a By league row was split from.
  final String kind;

  /// A By league row: its league (one row per league, [head] = the first,
  /// which keeps the section's title and chips).
  final SportsLeague? league;
  final bool head;

  /// Its games span 2+ leagues with every league shown: the By league chip.
  final bool splittable;

  /// Every game of the section (a By league row's [games] is one league's).
  final List<SportsGame> all;

  /// A followed team's own row (kind 'team'): its logo before the title.
  final SportsTeam? team;
}

/// A followed team's own row ([SportsFollows.hasRow]): from its whole
/// schedule (every competition), what is on now, its games of the next 7
/// days, and a game that ended in the last hours; live first, then by
/// start. dvilla116 (Discord): a club in a league, cups and the Champions
/// League, and only that club's games wanted.
List<SportsGame> sportsTeamRowGames(List<SportsGame> schedule, DateTime now) {
  final until = now.add(const Duration(days: 7));
  final ended = now.subtract(const Duration(hours: 8));
  final seen = <String>{};
  final games = [
    for (final g in schedule)
      if ((g.state == GameState.live ||
              (g.state == GameState.pre &&
                  g.start.isBefore(until) &&
                  g.start.isAfter(now.subtract(const Duration(hours: 6)))) ||
              (g.state == GameState.post && g.start.isAfter(ended))) &&
          seen.add(sportsTeamRowId(g)))
        g
  ];
  int rank(SportsGame g) => switch (g.state) {
        GameState.live => 0,
        GameState.pre => 1,
        GameState.post => 2,
      };
  games.sort((a, b) {
    final r = rank(a).compareTo(rank(b));
    return r != 0 ? r : a.start.compareTo(b.start);
  });
  return games;
}

/// One game across sources: a team schedule names a cup by its own
/// competition while the day's scoreboard may carry another league id.
String sportsTeamRowId(SportsGame g) =>
    '${g.id}@${g.start.millisecondsSinceEpoch ~/ 60000}';

/// [g] with each side's missing colours, code and logo from [looks]
/// ([SportsService.teamLooks]); the same game when nothing is missing.
SportsGame sportsGameWithLooks(SportsGame g, Map<String, SportsTeam> looks) {
  SportsTeam fill(SportsTeam t) {
    final l = looks[t.id];
    if (l == null || (t.color != null && t.logoUrl != null)) return t;
    return SportsTeam(
      id: t.id,
      name: t.name,
      shortName: t.shortName,
      abbreviation: t.abbreviation.isNotEmpty ? t.abbreviation : l.abbreviation,
      logoUrl: t.logoUrl ?? l.logoUrl,
      color: t.color ?? l.color,
      altColor: t.altColor ?? l.altColor,
      record: t.record,
      score: t.score,
      pollRank: t.pollRank,
    );
  }

  final home = fill(g.home);
  final away = fill(g.away);
  if (identical(home, g.home) && identical(away, g.away)) return g;
  return SportsGame(
    id: g.id,
    league: g.league,
    start: g.start,
    state: g.state,
    statusText: g.statusText,
    home: home,
    away: away,
    broadcasts: g.broadcasts,
    event: g.event,
    end: g.end,
    leaders: g.leaders,
    situation: g.situation,
    odds: g.odds,
    lastDay: g.lastDay,
  );
}

/// A team row's card day: null today, "Tomorrow", else "Sat, Dec 19" in
/// the app's language (the rows of the next days say their day in their
/// title; a team row mixes days).
String? sportsCardDay(DateTime start, DateTime now) {
  final l = start.toLocal();
  final n = now.toLocal();
  final day = DateTime(l.year, l.month, l.day);
  final today = DateTime(n.year, n.month, n.day);
  final diff = day.difference(today).inHours / 24;
  if (diff.round() == 0) return null;
  if (diff.round() == 1) return tr('Tomorrow');
  return DateFormat.MMMEd().format(l);
}

class _SportsScreenState extends State<SportsScreen> with RouteAware {
  bool _channelsMode = false;
  final _modeShell = GlobalKey<SportsModeShellState>();
  final Map<int, String> _lastModeControls = {};
  bool _modeRailFocused = false;

  // Regular Sports Trak on TV/Windows: the leagues are a left rail of logos
  // (owner, 2026-11-03); its first row's arrow shows the names. Right from
  // the rail returns to the zone it was entered from.
  bool _railExpanded = false;
  int _railReturnZone = 1;

  /// "Play in Multiview" (hold OK on a live game): the live games checked so
  /// far, in order (game keys); null = not choosing.
  List<String>? _mvPicks;

  // Sports Mode's own Live TV (owner, 2026-10-28): groups + see-through guide
  // beside the sports page instead of leaving it for the TV home.
  final _livePanel = GlobalKey<SportsModeLivePanelState>();
  bool _liveOpen = false;

  /// The rail's Live TV is the in-page panel (TV layout), not the TV home.
  bool _livePanelLayout = false;

  // Sports Mode while a game plays (TV): the left column is a feed of the
  // day's games beside the big video ("watching"); Down past its end shows
  // the card rows under a small hero ("browsing"), Up from them comes back
  // (owner, 2026-10-28). One focus node, rows drawn selected (no per-row
  // nodes, like PlayerSidePanel).
  final _feedNode = FocusNode(debugLabel: 'sports-mode-feed');
  final _feedScroll = ScrollController();
  int _feedIndex = 0;
  bool _modeBrowsing = false;
  bool _feedVisible = false;
  bool _feedFocused = false;
  bool _feedSelectDown = false;
  bool _feedHoldFired = false;
  final Stopwatch _feedHeld = Stopwatch();
  static const double _feedRowHeight = 58;

  // Guide layout (Settings > Sports Trak > Games layout, opt-in; a user's
  // mockup, owner 2026-11-07): the day's games as a TV guide-style list in
  // place of the card rows. Like the feed: ONE focus node, the selected row
  // drawn selected, its own arrows (no per-row nodes to lose).
  final _guideNode = FocusNode(debugLabel: 'sports-guide');
  final _guideScroll = ScrollController();
  final Map<String, GlobalKey> _guideRowKeys = {};
  String? _guideKey;
  bool _guideSelectDown = false;
  bool _guideHoldFired = false;
  bool _guideRepeatSeen = false;
  bool _guideTimerElapsed = false;
  Timer? _guideHoldTimer;
  Timer? _guideLeagueTimer;
  bool? _guideWas;
  bool _guideIsCompact = false;
  bool _exitPromptOpen = false;
  SportsService get _service => widget.service ?? SportsService.instance;
  bool get _modeActive => context.read<AppPreferences>().sportsMode;

  late final StorageService _storage;
  late final SportsChannelMatcher _matcher;
  late SportsChannelPicks _picks;
  late SportsFollows _follows;

  late List<SportsLeague> _leagues;
  bool _hideEmptyLeagues = false;
  Set<String> _emptyLeagues = {};
  Set<String>? _movingVisibleLeagues;

  /// Display-only filtering. Saved membership/order and the league manager,
  /// standings, My Teams and matching sources keep the complete league list.
  List<SportsLeague> get _navigationLeagues {
    final moving = _movingVisibleLeagues;
    if (moving != null) {
      return _leagues.where((league) => moving.contains(league.id)).toList();
    }
    if (!_hideEmptyLeagues) {
      return _leagues;
    }
    return _leagues
        .where((league) => !_emptyLeagues.contains(league.id))
        .toList();
  }

  /// A refresh can remove a focused chip or move it across the top-five
  /// rail boundary. Keep its node when possible, otherwise land on a real
  /// visible league/All control after the new widgets have mounted.
  void _updateLeagueNavigation(VoidCallback update) {
    final focused = _chipNodes.entries
        .where(
            (entry) => entry.key.startsWith('league:') && entry.value.hasFocus)
        .firstOrNull;
    final before = _navigationLeagues.map((league) => league.id).join('|');
    final wasRail = _modeRailFocused;
    setState(update);
    if (focused == null ||
        before == _navigationLeagues.map((league) => league.id).join('|')) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_navigationLeagues
          .any((league) => 'league:${league.id}' == focused.key)) {
        focused.value.requestFocus();
      } else if (_modeActive && wasRail) {
        _modeShell.currentState?.focusRail();
      } else {
        _focusModeNode('league:all');
      }
    });
  }

  String? _leagueFilter;
  int _dayOffset = 0;
  bool _notificationFocused = false;

  /// Empty day with one league picked: that league's next game (from
  /// [SportsService.nextGameStart]), offered as a jump. Null = none found.
  DateTime? _nextGame;
  bool _nextGameLooked = false;
  bool _hideScores = false;

  List<SportsGame> _games = const [];

  /// Today: the next [_upcomingDays] days as rows of their own under Later
  /// today (owner, 2026-11-13: scroll down instead of picking each day), in
  /// Sports Mode too since +790 (cards, guide and the feed beside the video;
  /// its day menu still picks one day). (day offset, games), a game shown
  /// once.
  static const _upcomingDays = 3;
  List<(int, List<SportsGame>)> _upcoming = const [];
  String? _upcomingFor;

  bool get _showsUpcoming => _dayOffset == 0;

  /// What [_upcoming] was loaded for: another day or league is another list.
  String get _upcomingKey => '${_leagueFilter ?? ''}|$_dayOffset';

  /// Today's games and the coming days' (lookups by game key).
  List<SportsGame> get _allGames => _upcoming.isEmpty && _teamRows.isEmpty
      ? _games
      : [
          ..._games,
          for (final (_, games) in _upcoming) ...games,
          for (final (_, _, games) in _teamRows) ...games,
        ];

  /// Followed teams with a row of their own ([sportsTeamRowGames]), in My
  /// Teams' order; a game shows in the first such row only. Today only.
  List<(FollowedTeam, SportsTeam, List<SportsGame>)> _teamRows = const [];
  String? _teamRowsSig;

  /// [sportsTeamRowId]s of every game in [_teamRows]: those games leave
  /// the other rows (one card, one focus node per game).
  Set<String> _teamRowIds = const {};

  /// Team row games no day row has (another competition, a later day):
  /// matched on their own, today's at once, the other days one at a time
  /// in the background or when the remote reaches one ([_matchTeamDay]).
  final Map<String, List<ChannelMatch>> _teamMatches = {};
  final Map<String, DateTime> _teamDaysMatched = {};
  final Set<String> _teamDaysInFlight = {};
  Set<String> _teamOnlyKeys = const {};

  /// Bumped on a remote step between games (cards, guide rows, the feed):
  /// the hero, the team glow and the selected row listen to it. A setState
  /// per step rebuilt every row of the page, like Media Hub's 380 ms per
  /// Up/Down on the Homatics (2026-11-13).
  final _heroTick = ValueNotifier<int>(0);
  late final _guideRepaint = Listenable.merge([_guideNode, _heroTick]);
  late final _feedRepaint = Listenable.merge([_feedNode, _heroTick]);

  /// Last visit's channels, shown at once on the way back in while the
  /// silent re-match confirms them (owner: reopening Sports said
  /// "Looking…" again for channels it had just found).
  static Map<String, List<ChannelMatch>> _lastMatches = const {};
  Map<String, List<ChannelMatch>> _matches = _lastMatches;
  bool _loading = true;
  bool _matching = false;
  String? _error;

  /// ESPN refused this connection behind a VPN: what the empty page offers
  /// (add the VPN helper / leave it out of the VPN). Checked again when the
  /// app comes back (Android's installer, the VPN app).
  VpnHelperNeed _vpnNeed = VpnHelperNeed.none;
  AppLifecycleListener? _vpnLife;

  Future<void> _checkVpnHelper() async {
    if (!_service.lastRefused) {
      if (_vpnNeed != VpnHelperNeed.none && mounted) {
        setState(() => _vpnNeed = VpnHelperNeed.none);
      }
      return;
    }
    final need = await VpnHelper.check(VpnHelperFor.scores);
    if (mounted && need != _vpnNeed) setState(() => _vpnNeed = need);
  }
  int _loadToken = 0;

  SportsGame? _heroGame;
  Timer? _pollTimer;
  bool _covered = false;

  /// Android: the game whose channel plays in the hero (Play/Pause on its
  /// card, or back from its fullscreen) — see [_setPreview]. Only counts
  /// while [PlaybackService] still plays [_previewChannel] (see
  /// [_livePreview]); a CH+/CH- zap in the player ends it.
  SportsGame? _previewGame;
  Channel? _previewChannel;

  /// Focusing another card shows its details beside the still-playing video.
  /// OK previews it; Back returns to the playing game's information.
  /// Cleared by any [_setPreview].
  SportsGame? _heroPick;

  /// The game previewing in the hero when Networks opened: back from
  /// Networks it plays there again ([_closeNetworks]).
  SportsGame? _gameBeforeNetworks;
  Channel? _channelBeforeNetworks;

  void _openNetworks() {
    final live = _livePreview(context.read<PlaybackService>()) != null;
    _gameBeforeNetworks = live ? _previewGame : null;
    _channelBeforeNetworks = live ? _previewChannel : null;
    setState(() => _channelsMode = true);
  }

  /// Back from Networks (owner: the mini player stopped). The hero shows a
  /// game, so: the same stream still playing goes back to its game (no
  /// restart); another channel picked in Networks gives way to the game
  /// that played before; a Networks-only preview stops (nothing left
  /// playing unseen behind Games).
  void _closeNetworks() {
    final game = _gameBeforeNetworks;
    final channel = _channelBeforeNetworks;
    _gameBeforeNetworks = null;
    _channelBeforeNetworks = null;
    setState(() => _channelsMode = false);
    if (_modeActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusModeNode('networks');
      });
    }
    final playing = _previewChannel;
    if (game != null && channel != null) {
      if (playing?.id == channel.id) {
        if (_previewGame == null) setState(() => _previewGame = game);
      } else {
        unawaited(_setPreview(game, channel));
      }
    } else if (playing != null && _previewGame == null) {
      unawaited(_setPreview(null, null));
    }
  }

  /// Preview starts/stops run one at a time (see [_setPreview]).
  Future<void> _previewChain = Future.value();
  Completer<void>? _previewOpened;
  bool _fullScreenPending = false;
  int _previewSeq = 0;
  int? _previewFeedFocusSeq;

  /// The "Hold > to resume" pill covered the cards and Standings' table;
  /// hidden for as long as Sports (and anything pushed over it) is open.
  late final VoidCallback _showResumeHint;

  // Focus bookkeeping — see the class doc for the zone model.
  // Zones: 0 league chips, 1 day chips, 2 Standings button, 3+ game rows.
  static const _firstRowZone = 3;
  int _zone = _firstRowZone;
  final Map<String, FocusNode> _chipNodes = {};
  final Map<String, FocusNode> _cardNodes = {};
  final Map<String, String> _lastCardInRow = {};

  /// Section kinds shown one row per league (the By league chip, per
  /// viewer: `StorageService.getSportsByLeague`).
  late Set<String> _byLeagueOn;
  final Map<String, GlobalKey> _rowKeys = {};

  /// Per card row, for the Windows ‹ › mouse arrows (SportsRowArrows).
  final Map<String, ScrollController> _rowScrolls = {};
  bool _initialFocusDone = false;

  @override
  void initState() {
    super.initState();
    _showResumeHint = LiveResumeHint.hideWhileMounted();
    FocusManager.instance.addListener(_rememberModeControlFocus);
    FocusManager.instance.addListener(_followGuideLeague);
    // Sports Mode root: the remote's Guide button opens Live TV on its
    // guide, through the rail's own page path ([GuideKey]).
    if (widget.home) GuideKey.registerOpener(this, _openGuide);
    // Windows: the hero plays through DesktopMiniPlayer, not PlaybackService.
    if (_desktopSports) {
      DesktopMiniPlayer.instance.channel.addListener(_onMiniPlayerChanged);
    }
    // Settings > Playback > Live TV > Keep playing on Home and Sports Trak
    // off: a channel playing behind Sports Trak stops however it opened (the
    // tabs park it first; a Home or launcher game card doesn't).
    if (!widget.home &&
        !(context.read<AppPreferences?>()?.keepLiveOnPages ?? true)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) TvHomeScreen.parkLiveForPage();
      });
    }
    // After ESPN refused this connection (a VPN), opening Sports Trak tries
    // once more: the viewer may have turned the VPN off since.
    _service.retryIfRefused();
    _vpnLife = AppLifecycleListener(onResume: () {
      if (!_service.lastRefused) return;
      _service.retryIfRefused();
      unawaited(_checkVpnHelper());
      unawaited(_load(silent: true));
    });
    _storage = context.read<StorageService>();
    _matcher = SportsChannelMatcher.shared(context.read<EpgService>());
    _picks = SportsChannelPicks.load(_storage);
    _follows = SportsFollows.load(_storage);
    _leagues = _savedLeagues();
    _hideEmptyLeagues = _storage.getSportsHideEmptyLeagues();
    // Opens on the favourite league (League manager, hold OK), if any, unless
    // Settings > Sports Trak > Open on my favourite league is off (= All).
    _leagueFilter = _storage.getSportsOpenFavourite()
        ? favoriteSportsLeague(_storage)?.id
        : null;
    if (widget.initialGameKey case final target?) {
      final split = target.indexOf(':');
      final league =
          split <= 0 ? null : sportsLeagueById(target.substring(0, split));
      if (league != null) {
        if (!_leagues.any((l) => l.id == league.id)) {
          _leagues = [..._leagues, league];
        }
        _leagueFilter = league.id;
      }
      final day = widget.initialDay?.toLocal();
      final now = DateTime.now();
      if (day != null) {
        _dayOffset = DateTime.utc(day.year, day.month, day.day)
            .difference(DateTime.utc(now.year, now.month, now.day))
            .inDays;
      }
    }
    _hideScores = _storage.getSportsHideScores();
    _byLeagueOn = _storage.getSportsByLeague();
    _railExpanded = _storage.getSportsRailExpanded();
    if (_modeActive) _ensureInitialFocus();
    unawaited(_load());
    // Live scores tick while the screen is visible; SportsService's own
    // freshness window decides whether a tick actually hits the network.
    _pollTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!_covered && mounted) unawaited(_load(silent: true));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Apple TV: its mini player shows the guide's channel (never a cover).
    AppleTvRenderSize.markVideoRoute(ModalRoute.of(context));
    if (context.watch<AppPreferences>().hideLiveTv && _liveOpen) {
      _liveOpen = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          _modeShell.currentState?.focusRail();
        }
      });
    }
    final route = ModalRoute.of(context);
    if (route is PageRoute<void>) appRouteObserver.subscribe(this, route);
  }

  @override
  void didPushNext() => _covered = true;

  void _onMiniPlayerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didPopNext() {
    _covered = false;
    if (context.read<AppPreferences>().hideLiveTv) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          _modeShell.currentState?.focusRail();
        }
      });
    }
    unawaited(_load(silent: true));
  }

  @override
  void dispose() {
    _vpnLife?.dispose();
    GuideKey.unregisterOpener(this);
    _previewSeq++;
    appRouteObserver.unsubscribe(this);
    FocusManager.instance.removeListener(_rememberModeControlFocus);
    FocusManager.instance.removeListener(_followGuideLeague);
    _guideLeagueTimer?.cancel();
    _guideHoldTimer?.cancel();
    if (_desktopSports) {
      DesktopMiniPlayer.instance.channel.removeListener(_onMiniPlayerChanged);
    }
    _showResumeHint();
    _pollTimer?.cancel();
    for (final n in _chipNodes.values) {
      n.dispose();
    }
    for (final n in _cardNodes.values) {
      n.dispose();
    }
    for (final c in _rowScrolls.values) {
      c.dispose();
    }
    _feedNode.dispose();
    _feedScroll.dispose();
    _guideNode.dispose();
    _guideScroll.dispose();
    _heroTick.dispose();
    super.dispose();
  }

  DateTime get _day {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day + _dayOffset);
  }

  List<SportsLeague> get _shownLeagues => _leagueFilter == null
      ? _leagues
      : _leagues.where((l) => l.id == _leagueFilter).toList();

  Future<void> _load({bool silent = false}) async {
    final token = ++_loadToken;
    final viewer = _storage.viewerGeneration;
    final day = _day;
    final hideEmpty = _storage.getSportsHideEmptyLeagues();
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    final dayGames =
        await _service.gamesForDay(hideEmpty ? _leagues : _shownLeagues, day);
    if (!mounted ||
        token != _loadToken ||
        viewer != _storage.viewerGeneration) {
      return;
    }
    if (day != _day) return _load(silent: silent);
    final active = dayGames.map((game) => game.league.id).toSet();
    final empty = <String>{
      if (hideEmpty)
        for (final league in _leagues)
          if (!active.contains(league.id) &&
              _service.hasReliableSchedule(league, day))
            league.id,
    };
    final filter = empty.contains(_leagueFilter) ? null : _leagueFilter;
    final games = hideEmpty && filter != null
        ? dayGames.where((game) => game.league.id == filter).toList()
        : dayGames;
    final filtered = sportsLeagueById(filter ?? '');
    DateTime? next;
    if (games.isEmpty && filtered != null) {
      next = await _service.nextGameStart(filtered, day);
      if (!mounted ||
          token != _loadToken ||
          viewer != _storage.viewerGeneration) {
        return;
      }
    }
    final error = games.isEmpty ? _service.lastError : null;
    final gamesSig = _gamesSig(games);
    // The 30 s poll: nothing new (no score, no clock) = no rebuild of the
    // whole page (it landed in the middle of remote steps).
    final unchanged = silent &&
        !_loading &&
        gamesSig == _shownGamesSig &&
        hideEmpty == _hideEmptyLeagues &&
        setEquals(empty, _emptyLeagues) &&
        filter == _leagueFilter &&
        next == _nextGame &&
        error == _error;
    if (!unchanged) {
      _updateLeagueNavigation(() {
        _hideEmptyLeagues = hideEmpty;
        _emptyLeagues = empty;
        _leagueFilter = filter;
        _nextGame = next;
        _nextGameLooked = games.isEmpty && filtered != null;
        _games = games;
        _shownGamesSig = gamesSig;
        if (!_showsUpcoming || _upcomingFor != _upcomingKey) {
          _upcoming = const [];
          _upcomingFor = null;
        }
        _loading = false;
        _error = error;
        if (error == null) _vpnNeed = VpnHelperNeed.none;
        final heroKey = _heroGame == null ? null : _gameKey(_heroGame!);
        _heroGame =
            _allGames.where((g) => _gameKey(g) == heroKey).firstOrNull ??
                _defaultHero(games);
      });
    }
    if (error != null) unawaited(_checkVpnHelper());
    _ensureInitialFocus();
    if (!_notificationFocused && widget.initialGameKey != null) {
      final game = games
          .where((g) => '${g.league.id}:${g.id}' == widget.initialGameKey)
          .firstOrNull;
      if (game != null) {
        _notificationFocused = true;
        _focusGame(game);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final sections = _sections;
          final r = sections.indexWhere((s) => s.games
              .any((g) => g.id == game.id && g.league.id == game.league.id));
          if (r < 0) return;
          _lastCardInRow[sections[r].id] = _gameKey(game);
          _focusZone(_firstRowZone + r, sections);
        });
      }
    }
    // Team ranks beside the names, from the cached standings tables.
    unawaited(SportsRanks.ensure(games.map((g) => g.league)).then((changed) {
      if (changed && mounted) setState(() {});
    }));
    await _rematch(token: token, quiet: silent);
    await _loadUpcoming(token);
    await _loadTeamRows(token);
  }

  /// Reads the schedule of each followed team shown on its own row (the
  /// service keeps it 3 h, 50 s while a game is on) and builds the rows.
  Future<void> _loadTeamRows(int token) async {
    final viewer = _storage.viewerGeneration;
    final teams = [
      for (final t in _follows.rowTeams)
        if (sportsLeagueById(t.leagueId) case final league?)
          if (_showsUpcoming &&
              (_leagueFilter == null || _leagueFilter == league.id))
            (t, league)
    ];
    final schedules = await Future.wait([
      for (final (t, league) in teams)
        _service.teamSeason(league, t.teamId, forRow: true),
    ]);
    if (!mounted ||
        token != _loadToken ||
        viewer != _storage.viewerGeneration) {
      return;
    }
    // The day rows' copy of a game is the fresher one (30 s scoreboard).
    final fresh = {
      for (final g in _games) sportsTeamRowId(g): g,
      for (final (_, games) in _upcoming)
        for (final g in games) sportsTeamRowId(g): g,
    };
    final now = DateTime.now();
    // Schedule events name the opponent without colours: the competition's
    // team list fills them in, or the card falls back to the plain look.
    bool bare(SportsGame g) =>
        !fresh.containsKey(sportsTeamRowId(g)) &&
        (g.home.color == null || g.away.color == null);
    final bareLeagues = <String, SportsLeague>{
      for (final schedule in schedules)
        for (final g in sportsTeamRowGames(schedule?.games ?? const [], now))
          if (bare(g)) g.league.id: g.league,
    };
    final looksList = await Future.wait([
      for (final l in bareLeagues.values) _service.teamLooks(l),
    ]);
    if (!mounted ||
        token != _loadToken ||
        viewer != _storage.viewerGeneration) {
      return;
    }
    final looks = {
      for (final (i, l) in bareLeagues.values.indexed) l.id: looksList[i],
    };
    final seen = <String>{};
    final rows = <(FollowedTeam, SportsTeam, List<SportsGame>)>[];
    for (var i = 0; i < teams.length; i++) {
      final (t, _) = teams[i];
      final schedule = schedules[i];
      if (schedule == null) continue;
      final games = [
        for (final g in sportsTeamRowGames(schedule.games, now))
          if (seen.add(sportsTeamRowId(g)))
            fresh[sportsTeamRowId(g)] ??
                sportsGameWithLooks(g, looks[g.league.id] ?? const {})
      ];
      if (games.isNotEmpty) rows.add((t, schedule.team, games));
    }
    final sig = [
      for (final (t, _, games) in rows) '${t.key}:${_gamesSig(games)}',
    ].join('#');
    final teamOnly = {
      for (final (_, _, games) in rows)
        for (final g in games)
          if (!fresh.containsKey(sportsTeamRowId(g))) _gameKey(g)
    };
    if (sig != _teamRowsSig) {
      setState(() {
        _teamRows = rows;
        _teamRowsSig = sig;
        _teamRowIds = {
          for (final (_, _, games) in rows)
            for (final g in games) sportsTeamRowId(g)
        };
        _teamOnlyKeys = teamOnly;
      });
    }
    await _matchTeamRows(token);
  }

  static String _dayKey(DateTime t) {
    final l = t.toLocal();
    return '${l.year}-${l.month}-${l.day}';
  }

  /// The team rows' own games by local day ([_teamOnlyKeys]).
  Map<String, List<SportsGame>> get _teamOnlyByDay {
    final byDay = <String, List<SportsGame>>{};
    for (final (_, _, games) in _teamRows) {
      for (final g in games) {
        if (!_teamOnlyKeys.contains(_gameKey(g))) continue;
        final day = g.state == GameState.live
            ? _dayKey(DateTime.now())
            : _dayKey(g.start);
        (byDay[day] ??= []).add(g);
      }
    }
    return byDay;
  }

  /// Today's team games now; the other days one at a time, 1.5 s apart
  /// (one match scans a 36 h guide window: a weak box does one per step).
  Future<void> _matchTeamRows(int token) async {
    final byDay = _teamOnlyByDay;
    final today = _dayKey(DateTime.now());
    await _matchTeamDay(today, force: true);
    for (final day in byDay.keys.toList()..sort()) {
      if (day == today) continue;
      final at = _teamDaysMatched[day];
      if (at != null &&
          DateTime.now().difference(at) < const Duration(minutes: 5)) {
        continue;
      }
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      if (!mounted || token != _loadToken) return;
      await _matchTeamDay(day);
    }
  }

  /// Channels for the team rows' own games of [day] (local `y-m-d`).
  /// [force]: again even when matched less than 5 minutes ago (today).
  Future<void> _matchTeamDay(String day, {bool force = false}) async {
    final games = _teamOnlyByDay[day];
    if (games == null || games.isEmpty || !mounted) return;
    final at = _teamDaysMatched[day];
    if (!force &&
        at != null &&
        DateTime.now().difference(at) < const Duration(minutes: 5)) {
      return;
    }
    if (!_teamDaysInFlight.add(day)) return;
    try {
      final playlist = context.read<PlaylistManager>();
      await playlist.ensureLiveChannelsLoaded();
      if (!mounted) return;
      final live = playlist.sportsChannels();
      await _matcher.prepare(live, hidden: playlist.sportsHiddenChannels());
      if (!mounted) return;
      final found = await _matcher.matchDay(games, _picks);
      if (!mounted) return;
      SportsChannelLists(_storage)
          .mergeAddedSources(games, found, live, _picks);
      _teamDaysMatched[day] = DateTime.now();
      for (final g in games) {
        _teamMatches[_gameKey(g)] = found[_gameKey(g)] ?? const [];
      }
      _lastMatches = {..._lastMatches, ...found};
      setState(() => _matches = {..._matches, ..._teamMatches});
    } finally {
      _teamDaysInFlight.remove(day);
    }
  }

  /// A team row game with no channels looked for yet (not "No channel").
  bool _teamMatchPending(SportsGame g) =>
      _teamOnlyKeys.contains(_gameKey(g)) &&
      !_teamMatches.containsKey(_gameKey(g));

  /// What the cards show of [games]: a poll with the same text skips its
  /// rebuild ([_load]).
  String? _shownGamesSig;
  String? _shownUpcomingSig;
  DateTime? _daysMatchedAt;

  static String _gamesSig(List<SportsGame> games) => [
        for (final g in games)
          '${_gameKey(g)}|${g.state.name}|${g.statusText}|'
              '${g.start.millisecondsSinceEpoch}|${g.first.score}|'
              '${g.second.score}|${g.first.record}|${g.second.record}|'
              '${g.odds?.line}|'
              '${g.event?.leaders.map((e) => '${e.position}${e.name}${e.value}').join(',')}',
      ].join(';');

  /// Today's rows are on screen: the next days' games, then their channels
  /// ([_rematch] matches each day on its own guide window).
  Future<void> _loadUpcoming(int token) async {
    if (!_showsUpcoming) return;
    final viewer = _storage.viewerGeneration;
    final key = _upcomingKey;
    final leagues = _shownLeagues;
    final today = _day;
    final days = await Future.wait([
      for (var i = 1; i <= _upcomingDays; i++)
        _service.gamesForDay(
            leagues, DateTime(today.year, today.month, today.day + i)),
    ]);
    if (!mounted ||
        token != _loadToken ||
        viewer != _storage.viewerGeneration ||
        !_showsUpcoming ||
        key != _upcomingKey) {
      return;
    }
    // A golf week or a game carried past midnight sits on the first of its
    // days only (one card, one focus node per game).
    final seen = {for (final g in _games) _gameKey(g)};
    final upcoming = [
      for (final (i, games) in days.indexed)
        (
          i + 1,
          [
            for (final g in games)
              if (seen.add(_gameKey(g))) g
          ]
        ),
    ];
    final sig = _gamesSig([for (final (_, games) in upcoming) ...games]);
    if (_upcomingFor == key && sig == _shownUpcomingSig) return;
    setState(() {
      _upcoming = upcoming;
      _upcomingFor = key;
      _shownUpcomingSig = sig;
      final heroKey = _heroGame == null ? null : _gameKey(_heroGame!);
      _heroGame = _allGames.where((g) => _gameKey(g) == heroKey).firstOrNull ??
          _heroGame ??
          _defaultHero(_allGames);
      // Their cards say "Looking…" until [_rematch] has their channels.
      _matching = true;
      _daysMatchedAt = null;
    });
    await _rematch(token: token, quiet: true);
  }

  /// Channels for today's games and the coming days' rows. [quiet]: the
  /// poll, cards keep their channels while it runs (no "Looking…" flash),
  /// and the same channels again change nothing on screen.
  Future<void> _rematch({int? token, bool quiet = false}) async {
    final myToken = token ?? _loadToken;
    if (!quiet) setState(() => _matching = true);
    final playlist = context.read<PlaylistManager>();
    await playlist.ensureLiveChannelsLoaded();
    if (!mounted) return;
    final live = playlist.sportsChannels();
    await _matcher.prepare(live, hidden: playlist.sportsHiddenChannels());
    _picks = SportsChannelPicks.load(_storage);
    final games = _games;
    // The coming days on the 30 s poll: every 5 minutes, their channels
    // barely move ([_loadUpcoming] matches a changed list at once).
    final daysDue = !quiet ||
        _daysMatchedAt == null ||
        DateTime.now().difference(_daysMatchedAt!) > const Duration(minutes: 5);
    final upcoming = daysDue ? _upcoming : const <(int, List<SportsGame>)>[];
    final matches = await _matcher.matchDay(games, _picks);
    // One day at a time: one match scans a 36 h guide window.
    for (final (_, day) in upcoming) {
      if (!mounted || myToken != _loadToken) return;
      if (day.isNotEmpty) matches.addAll(await _matcher.matchDay(day, _picks));
    }
    if (!mounted || myToken != _loadToken) return;
    SportsChannelLists(context.read<StorageService>()).mergeAddedSources(
        [...games, for (final (_, day) in upcoming) ...day],
        matches,
        live,
        _picks);
    if (daysDue) {
      _daysMatchedAt = DateTime.now();
    } else {
      for (final (_, day) in _upcoming) {
        for (final g in day) {
          final key = _gameKey(g);
          if (_matches[key] case final kept?) matches[key] = kept;
        }
      }
    }
    // The team rows' own games keep what [_matchTeamDay] found.
    for (final e in _teamMatches.entries) {
      matches.putIfAbsent(e.key, () => e.value);
    }
    final redZones = _findRedZones(live);
    final redZone =
        redZones.where((c) => c.id == _picks.redZoneChannelId).firstOrNull ??
            redZones.firstOrNull;
    _lastMatches = {..._lastMatches, ...matches};
    if (!_matching &&
        redZone?.id == _redZone?.id &&
        _matchesSig(matches) == _matchesSig(_matches)) {
      _matches = matches;
      _redZoneChoices = redZones;
      return;
    }
    setState(() {
      _redZoneChoices = redZones;
      _redZone = redZone;
      _matches = matches;
      _matching = false;
    });
  }

  static String _matchesSig(Map<String, List<ChannelMatch>> matches) => [
        for (final e in matches.entries)
          '${e.key}=${e.value.map((m) => '${m.channel.id}/${m.reason.name}').join(',')}',
      ].join(';');

  static String _gameKey(SportsGame g) => SportsChannelPicks.eventKey(g);

  /// The playlist's NFL RedZone channels for the pill next to Standings /
  /// My Teams: names with "redzone"/"red zone", best first — ones also
  /// saying "NFL", then the shortest name (the plain channel, not an event
  /// copy). The first is the automatic choice; hold the pill to pick
  /// another (e.g. a 4K one) — see [_chooseRedZone].
  static List<Channel> _findRedZones(Iterable<Channel> channels) {
    final re = RegExp(r'red\s*zone', caseSensitive: false);
    int score(Channel c) =>
        (c.name.toLowerCase().contains('nfl') ? 1000 : 0) - c.name.length;
    return channels.where((c) => re.hasMatch(c.name)).toList()
      ..sort((a, b) => score(b).compareTo(score(a)));
  }

  List<Channel> _redZoneChoices = const [];

  /// The pill's channel: the held-pill pick if it's still in the playlist,
  /// else the automatic one. Null hides the pill.
  Channel? _redZone;

  /// Hold on the RedZone pill: pick which RedZone channel it plays.
  Future<void> _chooseRedZone() async {
    final choices = _redZoneChoices;
    if (choices.isEmpty) return;
    final savedId = _picks.redZoneChannelId;
    final auto = choices.first;
    final picked = await showGlassMenu<Object>(
      context: context,
      // Opened by a hold: drop the held OK's repeats.
      builder: (context) => SwallowHeldActivate(
        child: GlassMenuDialog(
          title: Text(tr('NFL RedZone channel')),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TvMenuTile(
                    autofocus: savedId == null,
                    icon: Icons.auto_awesome,
                    title: tr('Automatic'),
                    subtitle: auto.name,
                    trailing: savedId == null
                        ? const Icon(Icons.check, color: Colors.white)
                        : const SizedBox.shrink(),
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                  for (final c in choices)
                    TvMenuTile(
                      autofocus: c.id == savedId,
                      icon: Icons.sports_football,
                      title: c.name,
                      subtitle: c.group,
                      trailing: c.id == savedId
                          ? const Icon(Icons.check, color: Colors.white)
                          : const SizedBox.shrink(),
                      onTap: () => Navigator.of(context).pop(c),
                    ),
                  TvMenuTile(
                    icon: Icons.visibility_off_outlined,
                    title: tr('Hide this button'),
                    subtitle: tr('Settings > {tab} brings it back.',
                        {'tab': AppConstants.sportsTabName}),
                    onTap: () => Navigator.of(context).pop('hide'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    if (picked == 'hide') {
      await _storage.setSportsHideRedZone(true);
      if (!mounted) return;
      setState(() {});
      // The focused button is gone: the one before it.
      _chipNode('networks').requestFocus();
      return;
    }
    await _picks.setRedZone(picked is Channel ? picked.id : null);
    if (!mounted) return;
    setState(() => _redZone = picked is Channel ? picked : auto);
  }

  /// Only with all leagues or the NFL shown, and not hidden (Settings >
  /// Sports Trak > NFL RedZone button, or Hide this button in its hold
  /// menu: a viewer found it distracting, 2026-11-14).
  bool get _showRedZone =>
      _redZone != null &&
      (_leagueFilter == null || _leagueFilter == 'nfl') &&
      !_storage.getSportsHideRedZone();

  SportsGame? _defaultHero(List<SportsGame> games) {
    if (games.isEmpty) return null;
    return games.where((g) => g.state == GameState.live).firstOrNull ??
        games.where((g) => g.state == GameState.pre).firstOrNull ??
        games.first;
  }

  /// [sportsGamesByLeague] in the user's league order.
  List<SportsGame> _byLeague(Iterable<SportsGame> games,
          {bool soonestFirst = false}) =>
      sportsGamesByLeague(games, _leagues, soonestFirst: soonestFirst);

  List<_Section> get _sections {
    final mode = _modeActive;
    // A followed team's own row takes its games out of the other rows.
    final rowIds = _teamRowIds;
    bool shown(SportsGame g) =>
        rowIds.isEmpty || !rowIds.contains(sportsTeamRowId(g));
    final dayGames = _games.where(shown);
    final followed =
        mode ? dayGames.where(_follows.involves).toList() : <SportsGame>[];
    final remaining =
        dayGames.where((game) => !mode || !_follows.involves(game));
    // My Teams' games first (stable: start order kept within each half),
    // then the rest by league.
    List<SportsGame> followedFirst(Iterable<SportsGame> games,
            {bool soonestFirst = false}) =>
        [
          ...games.where(_follows.involves),
          ..._byLeague(games.where((g) => !_follows.involves(g)),
              soonestFirst: soonestFirst),
        ];
    final live =
        followedFirst(remaining.where((g) => g.state == GameState.live));
    final pre = followedFirst(remaining.where((g) => g.state == GameState.pre),
        soonestFirst: true);
    final post = _byLeague(remaining.where((g) => g.state == GameState.post));
    final laterLabel = switch (_dayOffset) {
      0 => tr('Later today'),
      1 => tr('Tomorrow'),
      _ when _dayOffset < 0 => tr('Not played'),
      _ => tr('Scheduled'),
    };
    final sections = [
      if (followed.isNotEmpty) _Section('teams', tr('My Teams'), followed),
      for (final (t, team, games) in _teamRows)
        _Section('team:${t.key}', team.name, games, kind: 'team', team: team),
      if (live.isNotEmpty) _Section('live', tr('Live now'), live),
      if (pre.isNotEmpty) _Section('pre', laterLabel, pre),
      // Today: the next days right under Later today (owner, 2026-11-13).
      if (_showsUpcoming)
        for (final (offset, all) in _upcoming)
          if (all.where(shown).toList() case final games
              when games.isNotEmpty)
            _Section('day$offset', _dayLabel(offset),
                followedFirst(games, soonestFirst: true)),
      if (post.isNotEmpty) _Section('post', tr('Final'), post),
    ];
    // By league (owner, 2026-12-10): a section with games of 2+ leagues
    // gets the chip; turned on, it is one card row per league, stacked.
    // Cards only (the Guide layout has its own league lines).
    if (_guideLayout || _leagueFilter != null) return sections;
    return [
      for (final s in sections)
        if (s.id == 'teams' ||
            s.kind == 'team' ||
            s.games.map((g) => g.league.id).toSet().length < 2)
          s
        else if (!_byLeagueOn.contains(_byLeagueKind(s.id)))
          _Section(s.id, s.label, s.games, splittable: true)
        else
          ..._splitByLeague(s),
    ];
  }

  /// A section's By league setting is kept per kind: the next days share
  /// one ('day').
  static String _byLeagueKind(String kind) =>
      kind.startsWith('day') ? 'day' : kind;

  /// [s] as one row per league, in the viewer's league order; inside a
  /// league the section's own order (My Teams' games first).
  List<_Section> _splitByLeague(_Section s) {
    final ids = <String>{for (final g in _byLeague(s.games)) g.league.id};
    return [
      for (final (i, id) in ids.indexed)
        _Section(
            '${s.id}|$id',
            s.label,
            [
              for (final g in s.games)
                if (g.league.id == id) g
            ],
            kind: s.id,
            league: s.games.firstWhere((g) => g.league.id == id).league,
            head: i == 0,
            splittable: true,
            all: s.games),
    ];
  }

  /// The By league chip: one mixed row <-> one row per league. The chip
  /// keeps the focus (its section's first row is rebuilt under it).
  Future<void> _toggleByLeague(_Section s) async {
    final kind = _byLeagueKind(s.kind);
    final on = !_byLeagueOn.contains(kind);
    setState(() {
      _byLeagueOn = {..._byLeagueOn};
      on ? _byLeagueOn.add(kind) : _byLeagueOn.remove(kind);
    });
    final node = _chipNode(_byLeagueChipId(s));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_cardBuilt(node)) node.requestFocus();
      _ensureRowVisible(
          _sections.firstWhere((x) => x.kind == s.kind, orElse: () => s).id);
    });
    await _storage.setSportsByLeague(_byLeagueOn);
  }

  String _byLeagueChipId(_Section s) => 'byleague-${s.kind}';

  // ---------------------------------------------------------------- focus

  FocusNode _chipNode(String id) =>
      _chipNodes[id] ??= FocusNode(debugLabel: 'sports-chip-$id');

  FocusNode _cardNode(String key) =>
      _cardNodes[key] ??= FocusNode(debugLabel: 'sports-card-$key');

  String get _leagueChipId => 'league:${_leagueFilter ?? 'all'}';

  void _ensureInitialFocus() {
    if (_initialFocusDone) return;
    _initialFocusDone = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_modeActive) {
        _modeShell.currentState?.focusRail();
        return;
      }
      // The league row, not the first game card (owner's request).
      _focusZone(0, _sections);
    });
  }

  void _focusZone(int zone, List<_Section> sections) {
    if (_modeActive && _feedVisible && zone >= _firstRowZone) {
      _focusFeed();
      return;
    }
    if (_modeActive && zone < _firstRowZone) {
      final ids = _modeControlIds(zone);
      if (ids.isEmpty) return;
      final remembered = _lastModeControls[zone];
      final selected = zone == 0 ? _leagueChipId : ids.first;
      final id = ids.contains(remembered)
          ? remembered!
          : ids.contains(selected)
              ? selected
              : ids.first;
      _focusModeNode(id);
      _zone = zone;
      return;
    }
    if (zone >= _firstRowZone && sections.isNotEmpty) {
      zone = zone.clamp(_firstRowZone, _firstRowZone + sections.length - 1);
    }
    if (zone == 0) {
      // requestFocus alone doesn't scroll the chip row to it.
      final node = _chipNode(_leagueChipId);
      node.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = node.context;
        if (ctx != null) Scrollable.ensureVisible(ctx, alignment: 0.5);
      });
    } else if (zone == 1 || zone == 2) {
      // One tools row led by the day menu (zone 1 folds into it).
      zone = 2;
      _chipNode('day:menu').requestFocus();
    } else if (sections.isEmpty) {
      if (_modeActive && _chipNode('nextgame').context == null) {
        _focusZone(0, sections);
        return;
      }
      _chipNode('nextgame').requestFocus();
    } else {
      final s = sections[zone - _firstRowZone];
      final remembered = _lastCardInRow[s.id];
      final key = s.games.any((g) => _gameKey(g) == remembered)
          ? remembered!
          : _gameKey(s.games.first);
      if (_guideLayout) {
        _focusGuide(key);
      } else if (_modeActive || !_cardBuilt(_cardNode(key))) {
        // Sports Mode reveals the card in its row; a card off its lazy row
        // (either layout) is scrolled to first.
        _focusRowCard(s, key);
      } else {
        _cardNode(key).requestFocus();
      }
    }
    _zone = zone;
  }

  static const _liveAllId = 'liveall';
  static const _mvOpenId = 'mvopen';

  /// "See all" beside Live now: with 2+ live games (owner, 2026-10-17).
  bool get _showLiveAll =>
      _games.where((g) => g.state == GameState.live).length >= 2;

  /// Later / Final rows this long get "See all" (a grid of the row).
  static const _seeAllMin = 5;

  /// The chip in [s]'s header: Live now's "See all" (live card grid),
  /// or "See all" (grid, [_openSectionGrid]); null = none.
  String? _headerChipId(_Section s) => !s.head
      ? null
      : s.kind == 'live'
          ? (_mvPicks != null
              ? _mvOpenId
              : _showLiveAll
                  ? _liveAllId
                  : null)
          : (s.all.length >= _seeAllMin ? 'seeall-${s.kind}' : null);

  /// [s]'s By league chip, when it has one (not while picking Multiview
  /// screens: Live now's header holds Open Multiview / Cancel then).
  String? _byLeagueChip(_Section s) =>
      s.head && s.splittable && _mvPicks == null ? _byLeagueChipId(s) : null;

  /// Every chip in [s]'s header, first = where Up from its cards lands.
  List<String> _headerChipIds(_Section s) => [
        if (_headerChipId(s) case final id?) id,
        if (s.kind == 'live' && _mvPicks != null) 'mvcancel',
        if (_byLeagueChip(s) case final id?) id,
      ];

  /// Up from any card in a row reaches its header chip (was only the first
  /// two cards, the ones under it; owner 2026-11-06: a long row's chip was
  /// out of reach). Down from the chip goes back to the card it came from
  /// ([_lastCardInRow]), Up to the row (or header) above.
  bool _headerChipStep(int delta, List<_Section> sections) {
    for (final (i, s) in sections.indexed) {
      final ids = _headerChipIds(s);
      if (ids.isEmpty) continue;
      final id = ids.first;
      final zone = _firstRowZone + i;
      if (ids.any((c) => _chipNodes[c]?.hasFocus ?? false)) {
        if (!_backToFeed(delta, zone)) {
          _focusZone(delta < 0 ? zone - 1 : zone, sections);
        }
        return true;
      }
      if (delta > 0 || _zone != zone) continue;
      final c =
          s.games.indexWhere((g) => _cardNodes[_gameKey(g)]?.hasFocus ?? false);
      if (c < 0) return false;
      _chipNode(id).requestFocus();
      _ensureRowVisible(s.id);
      return true;
    }
    return false;
  }

  /// "See all" on a long row: its games as a grid; OK on one comes back to
  /// it in the row (selected, like moving there with the remote). Hold OK
  /// opens the game's menu right there, like in the row; watching from it
  /// plays full screen, as from the live list (issue #16: hold did what OK
  /// does, so the channel couldn't be picked from See all).
  Future<void> _openSectionGrid(_Section s) async {
    final picked = await Navigator.of(context).push<SportsGame>(
      MaterialPageRoute(
        builder: (pageContext) => _SectionGridScreen(
          title: s.label,
          games: s.all,
          cardFor: (g, focusNode, onTap) => _GameCard(
            focusNode: focusNode,
            game: g,
            match: _matches[_gameKey(g)]?.firstOrNull,
            matching: _matching,
            hideScores: _hideScores,
            starred: _follows.involves(g),
            previewing: false,
            onFocus: () {},
            onTap: onTap,
            onHold: () => unawaited(_openGame(
                g, null, (channel, _) => _watchFromPage(pageContext, channel))),
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    final sections = _sections;
    final key = _gameKey(picked);
    // Its row: the section's, or its league's row when By league is on.
    final i = sections.indexWhere(
        (x) => x.kind == s.kind && x.games.any((g) => _gameKey(g) == key));
    if (i < 0) return;
    s = sections[i];
    _lastCardInRow[s.id] = key;
    // The row is lazy: scroll near the card first, then focus it.
    final index = sections[i].games.indexWhere((g) => _gameKey(g) == key);
    final c = _rowScrolls[s.id];
    if (index >= 0 && c != null && c.hasClients) {
      c.jumpTo((index * (_GameCard.widthOf(context) + 12))
          .clamp(c.position.minScrollExtent, c.position.maxScrollExtent));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusZone(_firstRowZone + i, sections);
      final ctx = _cardNodes[key]?.context;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(ctx, alignment: 0.5);
      }
      _ensureRowVisible(s.id);
    });
  }

  /// Full screen from a page over Sports Trak (See all grid): Back lands on
  /// that page, where the stream would keep playing unseen.
  Future<void> _watchFromPage(BuildContext page, Channel channel) async {
    await _play(channel, source: page);
    if (!mounted || usesMediaKit) return;
    final playback = context.read<PlaybackService>();
    if (playback.currentChannel?.id == channel.id) await playback.stop();
  }

  Future<void> _openLiveList() async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (pageContext) => SportsLiveListScreen(
        leagues: _shownLeagues,
        day: _day,
        follows: _follows,
        hideScores: _hideScores,
        matchGames: _matchGames,
        onWatch: (channel) => _play(channel, source: pageContext),
        onMenu: (game, matches, watch) => _openGame(game, matches, watch),
        initialGames: _games,
        initialMatches: _matches,
        cardWidth: _GameCard.widthOf(context),
        cardBuilder: (game, match, matching, node, onFocus, onTap, onHold) =>
            _GameCard(
          focusNode: node,
          game: game,
          match: match,
          matching: matching,
          hideScores: _hideScores,
          starred: _follows.involves(game),
          previewing: false,
          onFocus: onFocus,
          onTap: onTap,
          onHold: onHold,
        ),
      ),
    ));
  }

  void _moveZone(int delta) {
    final sections = _sections;
    if (_modeActive && _feedVisible && delta > 0 && _zone == 2) {
      _focusFeed();
      return;
    }
    // Up from the first card row while browsing: straight back to the big
    // player (before its See all chip, owner 2026-10-29).
    if (_backToFeed(delta, _zone)) return;
    if (_headerChipStep(delta, sections)) return;
    var target = _zone + delta;
    // Zone 1 (the old day strip) is the tools row's day menu now.
    if (target == 1) target += delta;
    if (_railLayout && target == 0) return;
    // Guide: one list for every section, back on the row it was on.
    if (_guideLayout && sections.isNotEmpty && target >= _firstRowZone) {
      if (delta > 0) _focusGuide();
      return;
    }
    final rows = sections.isEmpty && _nextGame != null ? 1 : sections.length;
    if (target < 0 || target >= _firstRowZone + rows) return;
    _focusZone(target, sections);
  }

  /// A phone (touch, no remote): the whole page scrolls (see [build]).
  bool get _touch =>
      defaultTargetPlatform == TargetPlatform.android &&
      !context.read<AppPreferences>().isTelevision;

  /// Portrait phone: the hero stacks and the side padding shrinks.
  bool get _narrow => MediaQuery.sizeOf(context).width < 600;

  void _ensureRowVisible(String sectionId) {
    // A tap focuses the card; scrolling the page then would yank it away.
    if (_touch) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _rowKeys[sectionId]?.currentContext;
      if (ctx != null && ctx.mounted) {
        // A jump, like the TV home's columns and Media Hub's rows: a 200 ms
        // glide restarted on every held Down (CLAUDE.md §10).
        Scrollable.ensureVisible(ctx, alignment: 0.05);
      }
    });
  }

  // ------------------------------------------------------------ league rail

  /// Regular Sports Trak with a remote or mouse: leagues in the left rail.
  /// Phones keep the chip row (no room beside the cards).
  bool get _railLayout => !_modeActive && !_touch && !_narrow;

  List<String> _railIds() => [
        'rail:expand',
        'league:all',
        for (final l in _navigationLeagues) 'league:${l.id}',
        'league:edit',
        'league:scores',
        'league:mode',
      ];

  void _toggleRail() {
    setState(() => _railExpanded = !_railExpanded);
    unawaited(_storage.setSportsRailExpanded(_railExpanded));
  }

  /// Left from the page's left edge: the selected league in the rail.
  void _focusRail() {
    if (_zone >= 1) _railReturnZone = _zone;
    _focusZone(0, _sections);
  }

  KeyEventResult _onRailKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final up = key == LogicalKeyboardKey.arrowUp;
    final down = key == LogicalKeyboardKey.arrowDown;
    final sideways = key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight;
    if (_movingLeague != null) {
      if (up || down) _moveLeague(up ? -1 : 1);
      return up || down || sideways
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.arrowLeft) return KeyEventResult.handled;
    if (key == LogicalKeyboardKey.arrowRight) {
      _focusZone(_railReturnZone, _sections);
      return KeyEventResult.handled;
    }
    if (!up && !down) return KeyEventResult.ignored;
    final ids = _railIds();
    final i = ids.indexWhere((id) => _chipNodes[id]?.hasFocus ?? false);
    final target = i + (up ? -1 : 1);
    if (i >= 0 && target >= 0 && target < ids.length) {
      _chipNode(ids[target]).requestFocus();
    }
    return KeyEventResult.handled;
  }

  /// Left on the first chip of the day / tools row, or on a row's header
  /// chip: the rail (default traversal can't be trusted across it).
  KeyEventResult _onContentKey(FocusNode _, KeyEvent event) {
    if ((event is! KeyDownEvent && event is! KeyRepeatEvent) ||
        _movingLeague != null) {
      return KeyEventResult.ignored;
    }
    final left = event.logicalKey == LogicalKeyboardKey.arrowLeft;
    if (!left && event.logicalKey != LogicalKeyboardKey.arrowRight) {
      return KeyEventResult.ignored;
    }
    bool has(String id) => _chipNodes[id]?.hasFocus ?? false;
    if (!left) return KeyEventResult.ignored;
    final edge = has('day:menu') ||
        has('nextgame') ||
        has(_liveAllId) ||
        has(_mvOpenId) ||
        _chipNodes.entries.any((e) =>
            (e.key.startsWith('seeall-') || e.key.startsWith('byleague-')) &&
            e.value.hasFocus);
    if (!edge) return KeyEventResult.ignored;
    _focusRail();
    return KeyEventResult.handled;
  }

  Widget _buildLeagueRail() {
    final enabled = _movingLeague == null;
    SportsLeagueRailItem tool(
            String id, String label, IconData icon, VoidCallback onTap,
            {bool selected = false, bool divider = false}) =>
        SportsLeagueRailItem(
          id: id,
          label: label,
          icon: icon,
          focusNode: _chipNode(id),
          selected: selected,
          enabled: enabled,
          dividerBefore: divider,
          onFocus: () => _zone = 0,
          onTap: onTap,
        );
    return SportsLeagueRail(
      expanded: _railExpanded,
      onKeyEvent: _onRailKey,
      items: [
        tool(
            'rail:expand',
            _railExpanded ? tr('Hide league names') : tr('Show league names'),
            _railExpanded ? Icons.chevron_left : Icons.chevron_right,
            _toggleRail),
        SportsLeagueRailItem(
          id: 'league:all',
          label: tr('All leagues'),
          icon: Icons.layers,
          focusNode: _chipNode('league:all'),
          selected: _leagueFilter == null,
          enabled: enabled,
          onFocus: () => _zone = 0,
          onTap: () => _setLeagueFilter(null),
          onHold: enabled ? _openLeagueMenu : null,
        ),
        for (final l in _navigationLeagues)
          SportsLeagueRailItem(
            id: 'league:${l.id}',
            label: l.shortName,
            logoUrl: l.logoUrl,
            focusNode: _chipNode('league:${l.id}'),
            selected: _leagueFilter == l.id,
            enabled: enabled || _movingLeague == l.id,
            moving: _movingLeague == l.id,
            onFocus: () => _zone = 0,
            onTap: () => _tapLeague(l.id),
            onHold: () => _startLeagueMove(l.id),
          ),
        tool('league:edit', tr('Edit leagues'), Icons.tune, _editLeagues,
            divider: true),
        tool(
            'league:scores',
            _hideScores ? tr('Scores hidden') : tr('Scores shown'),
            _hideScores ? Icons.visibility_off : Icons.visibility,
            _toggleScores),
        tool('league:mode', tr('Sports Mode'), Icons.sports,
            _openSportsModeSettings,
            selected: _modeActive),
      ],
    );
  }

  // ------------------------------------------------------ Multiview picks

  /// Hold OK on a live game > Play in Multiview: OK checks more live games,
  /// Play/Pause, hold OK or "Open Multiview" opens them, Back cancels.
  void _startMultiviewPicks(SportsGame game) {
    if (_desktopSports) {
      debugPrint('DesktopMultiview: Sports Trak Play in Multiview started on '
          '${game.league.id} ${game.away.abbreviation}@'
          '${game.home.abbreviation}');
    }
    setState(() => _mvPicks = [_gameKey(game)]);
    _toast(tr('Check up to 4 live games, then choose Open Multiview'));
  }

  void _toggleMultiviewPick(SportsGame game) {
    final picks = _mvPicks;
    if (picks == null) return;
    final key = _gameKey(game);
    if (picks.contains(key)) {
      setState(() => picks.remove(key));
      return;
    }
    if (game.state != GameState.live) {
      _toast(tr('Only live games can be added'));
      return;
    }
    if (_matches[key]?.firstOrNull == null) {
      _toast(tr('No channel found for this game'));
      return;
    }
    if (picks.length >= 4) {
      _toast(tr('Multiview shows up to 4 screens'));
      return;
    }
    setState(() => picks.add(key));
  }

  void _cancelMultiviewPicks() => setState(() => _mvPicks = null);

  Future<void> _openMultiviewPicks() async {
    final picks = _mvPicks;
    if (picks == null) return;
    final channels = [
      for (final key in picks)
        if (_matches[key]?.firstOrNull case final m?) m.channel,
    ];
    setState(() => _mvPicks = null);
    if (_desktopSports) {
      debugPrint('DesktopMultiview: Sports Trak Open Multiview with '
          '${picks.length} pick(s), ${channels.length} with a channel'
          '${channels.isEmpty ? '' : ': ${channels.map((c) => c.name).join(' | ')}'}');
    }
    if (channels.isEmpty) {
      _toast(tr('Check at least one live game'));
      return;
    }
    // The hero's stream must stop first or it keeps playing underneath
    // (CLAUDE.md §10, "Open in Multiview").
    final playback = context.read<PlaybackService>();
    await _setPreview(null, null);
    if (_desktopSports) {
      // media_kit (computers, iPhone, Apple TV): Multiview runs its own
      // players, so the small player lets go of whatever it plays (a
      // background channel too): one connection per screen.
      DesktopMiniPlayer.instance.clear();
    } else {
      await playback.stop();
    }
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => _desktopSports
            ? DesktopMultiviewScreen(initialChannels: channels)
            : MultiviewScreen(initialChannels: channels)));
  }

  // -------------------------------------------------------------- actions

  /// Sports Mode's All dropdown (hold All in regular Sports Trak): every
  /// enabled league, including sidebar/off-screen ones, with its game / live
  /// counts for the day shown — pick one to
  /// filter to it (owner, 2026-10-22). With a league filter on, only its
  /// games are loaded, so the day is fetched for every league (cached).
  Future<void> _openLeagueMenu() async {
    final anchor = rollDownAnchorOf(_chipNode('league:all').context);
    List<SportsGame> games;
    try {
      games = _leagueFilter == null
          ? _games
          : await _service.gamesForDay(_leagues, _day);
    } catch (_) {
      games = _games;
    }
    if (!mounted) return;
    final counts = <String, (int, int)>{};
    for (final g in games) {
      final (n, live) = counts[g.league.id] ?? (0, 0);
      counts[g.league.id] = (n + 1, live + (g.state == GameState.live ? 1 : 0));
    }
    // Every league in the bar (owner: ECHL / AHL were missing on a day
    // without their games), in bar order; a quiet one says No games.
    final shown = _navigationLeagues;
    String gamesLabel(int n) =>
        n == 1 ? tr('1 game') : tr('{n} games', {'n': n});
    final picked = await showRollDownMenu<String>(
      context,
      anchor: anchor,
      centered: false,
      width: 340,
      title: tr('Your leagues'),
      items: [
        RollDownMenuItem(
          value: '',
          icon: Icons.apps,
          label: tr('All leagues'),
          subtitle: gamesLabel(games.length),
          selected: _leagueFilter == null,
        ),
        for (final l in shown)
          RollDownMenuItem(
            value: l.id,
            icon: SportsBackdrop.sportIcon(l),
            label: l.name,
            subtitle: switch (counts[l.id]) {
              null => tr('No games'),
              (final n, 0) => gamesLabel(n),
              (final n, final live) =>
                '${gamesLabel(n)} · ${tr('{live} live', {'live': live})}',
            },
            selected: _leagueFilter == l.id,
          ),
      ],
    );
    if (picked == null || !mounted) return;
    _setLeagueFilter(picked.isEmpty ? null : picked);
  }

  void _setLeagueFilter(String? id) {
    if (_leagueFilter == id) return;
    setState(() => _leagueFilter = id);
    unawaited(_load());
  }

  void _jumpToNextGame() {
    final next = _nextGame;
    if (next == null) return;
    final n = DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final day = DateTime(next.year, next.month, next.day);
    // Calendar-day difference, safe across a DST change.
    final offset = (day.difference(today).inHours / 24).round();
    _setDay(offset);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _chipNode('day:menu').requestFocus();
      }
    });
  }

  void _setDay(int offset) {
    if (_dayOffset == offset) return;
    setState(() {
      _dayOffset = offset;
      _emptyLeagues = {};
      _heroGame = null;
    });
    unawaited(_load());
  }

  Future<void> _toggleScores() async {
    setState(() => _hideScores = !_hideScores);
    await context.read<AppPreferences>().setSportsHideScores(_hideScores);
  }

  /// Shown leagues from storage: base leagues plus bank leagues the user
  /// added (a bank id that was sent back is dropped).
  List<SportsLeague> _savedLeagues() => savedSportsLeagues(_storage);

  Future<void> _editLeagues() async {
    final changed = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const SportsLeagueManagerScreen()));
    if (changed != true || !mounted) return;
    setState(() {
      _leagues = _savedLeagues();
      if (_leagueFilter != null &&
          !_leagues.any((l) => l.id == _leagueFilter)) {
        _leagueFilter = null;
      }
    });
    unawaited(_load());
  }

  // ------------------------------------------------------- league reorder

  /// League chip in "move" mode (hold OK on it), or null. Same model as the
  /// TV groups column's `_movingGroupKey`: focus stays on the chip,
  /// Left/Right move it, OK or Back is "done". Saved on every step.
  String? _movingLeague;

  void _tapLeague(String id) {
    if (_movingLeague != null) {
      _endLeagueMove();
    } else {
      _setLeagueFilter(id);
    }
  }

  void _startLeagueMove(String id) => setState(() {
        _movingVisibleLeagues =
            _navigationLeagues.map((league) => league.id).toSet();
        _movingLeague = id;
      });

  void _endLeagueMove() {
    if (_movingLeague == null) return;
    _updateLeagueNavigation(() {
      _movingLeague = null;
      _movingVisibleLeagues = null;
    });
  }

  void _moveLeague(int delta) {
    final id = _movingLeague;
    if (id == null) return;
    final visible = _navigationLeagues;
    final index = visible.indexWhere((l) => l.id == id);
    final target = index + delta;
    if (index < 0 || target < 0 || target >= visible.length) return;
    final from = _leagues.indexWhere((l) => l.id == id);
    final to = _leagues.indexWhere((l) => l.id == visible[target].id);
    setState(() {
      final l = _leagues.removeAt(from);
      _leagues.insert(to, l);
    });
    unawaited(_storage.setSportsLeagues([for (final l in _leagues) l.id]));
    // The chip keeps its node (keyed by league id) and focus; just keep it on
    // screen. Zero duration = jump (CLAUDE.md §10).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final node = _chipNode('league:$id');
      if (_modeActive) node.requestFocus();
      final ctx = node.context;
      if (ctx != null && ctx.mounted) Scrollable.ensureVisible(ctx);
    });
  }

  /// A phone has no Left / Right keys: while a league is in move mode
  /// (hold its chip) this bar moves it and Done ends it (owner, 2026-11-11:
  /// moving a league on the phone did nothing).
  Widget _buildTouchMoveBar() {
    final id = _movingLeague!;
    final visible = _navigationLeagues;
    final i = visible.indexWhere((l) => l.id == id);
    // Sports Mode's rail stands beside the page on a wide screen.
    final vertical = _modeActive && MediaQuery.sizeOf(context).width >= 800;
    return SafeArea(
      top: false,
      child: Container(
        color: Colors.black.withValues(alpha: 0.85),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Row(children: [
          IconButton.filledTonal(
            tooltip: vertical ? tr('Move up') : tr('Move left'),
            icon: Icon(vertical ? Icons.arrow_upward : Icons.arrow_back),
            onPressed: i > 0 ? () => _moveLeague(-1) : null,
          ),
          Expanded(
            child: Text(sportsLeagueById(id)?.shortName ?? id,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          IconButton.filledTonal(
            tooltip: vertical ? tr('Move down') : tr('Move right'),
            icon: Icon(vertical ? Icons.arrow_downward : Icons.arrow_forward),
            onPressed:
                i >= 0 && i < visible.length - 1 ? () => _moveLeague(1) : null,
          ),
          const SizedBox(width: 12),
          FilledButton(onPressed: _endLeagueMove, child: Text(tr('Done'))),
        ]),
      ),
    );
  }

  Future<void> _openStandings() async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (pageContext) => SportsStandingsScreen(
        leagues: _leagues,
        initialLeague: sportsLeagueById(_leagueFilter ?? '') ?? _leagues.first,
        follows: _follows,
        hideScores: _hideScores,
        matchGames: _matchGames,
        onActivate: (game, matches) =>
            _activateFromPage(pageContext, game, matches),
        onMenu: _openGame,
      ),
    ));
    // Show on its own row may have changed there.
    if (mounted) unawaited(_loadTeamRows(_loadToken));
  }

  Future<void> _openMyTeams() async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (pageContext) => SportsMyTeamsScreen(
        leagues: _leagues,
        follows: _follows,
        hideScores: _hideScores,
        matchGames: _matchGames,
        onActivate: (game, matches) =>
            _activateFromPage(pageContext, game, matches),
        onMenu: _openGame,
      ),
    ));
    if (mounted) unawaited(_loadTeamRows(_loadToken));
  }

  /// Sports Trak > Highlights: the leagues' finished games and their
  /// videos, the league picked above first.
  Future<void> _openHighlights() async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SportsHighlightsScreen(
        leagues: _leagues,
        initialLeague: sportsLeagueById(_leagueFilter ?? ''),
        follows: _follows,
        hideScores: _hideScores,
        onMenu: _openGame,
      ),
    ));
  }

  /// Channel matches for games outside the day being shown (My Teams).
  Future<Map<String, List<ChannelMatch>>> _matchGames(
      List<SportsGame> games) async {
    final playlist = context.read<PlaylistManager>();
    await playlist.ensureLiveChannelsLoaded();
    await _matcher.prepare(playlist.sportsChannels(),
        hidden: playlist.sportsHiddenChannels());
    _picks = SportsChannelPicks.load(_storage);
    return _matcher.matchDay(games, _picks);
  }

  /// Focus shows the matchup; a first activation starts its matched stream in
  /// the hero and another opens that same session full screen. Hold stays menu.
  Future<void> _activateGame(SportsGame game,
      [List<ChannelMatch>? matches]) async {
    if (_previewRequested(game)) {
      return _play(_previewChannel!, game: game);
    }
    final best = (matches ?? _matches[_gameKey(game)])?.firstOrNull;
    if (best == null) return _openGame(game, matches);
    await _setPreview(game, best.channel);
  }

  // Schedule pages have no mini-player surface. Keep their watch action
  // visible by opening the player on that page, reusing an existing preview.
  Future<void> _activateFromPage(
      BuildContext page, SportsGame game, List<ChannelMatch>? matches) async {
    final best = matches?.firstOrNull;
    if (best == null) return _openGame(game, matches);
    await _play(best.channel, game: game, source: page);
  }

  bool _previewRequested(SportsGame game) =>
      _previewGame != null &&
      _previewChannel != null &&
      _gameKey(_previewGame!) == _gameKey(game) &&
      (_previewOpened?.isCompleted == false || _isPreviewing(game));

  void _focusGame(SportsGame game) {
    // A team row's game of a later day: its channels now, not in turn.
    if (_teamMatchPending(game)) {
      final day = game.state == GameState.live
          ? _dayKey(DateTime.now())
          : _dayKey(game.start);
      unawaited(_matchTeamDay(day));
    }
    // No hero on screen yet (a day without games of its own): build it.
    final appears = _heroGame == null;
    _heroGame = game;
    // Looking at another card changes information, never the playing stream.
    _heroPick = _livePreview(context.read<PlaybackService>()) != null &&
            !_isPreviewing(game)
        ? game
        : null;
    if (appears) {
      setState(() {});
    } else {
      _heroTick.value++;
    }
  }

  /// The card picked to look at beside the playing [preview] (see
  /// [_heroPick]), refreshed from the latest scores; null = none.
  SportsGame? _shownPick(SportsGame? preview) {
    final pick = _heroPick;
    if (preview == null || pick == null) return null;
    final key = _gameKey(pick);
    if (key == _gameKey(preview)) return null;
    return _allGames.where((g) => _gameKey(g) == key).firstOrNull ?? pick;
  }

  /// A channel chosen from the game's menu plays in the hero (OK there =
  /// full screen).
  Future<void> _watch(Channel channel, SportsGame game) =>
      _setPreview(game, channel);

  /// What plays now: Windows' mini player (DesktopPlayerScreen hands a live
  /// channel to it on Back), else PlaybackService.
  static Channel? _playingNow(PlaybackService playback) => _desktopSports
      ? DesktopMiniPlayer.instance.channel.value
      : playback.currentChannel;

  // ------------------------------------------------------------- preview

  /// The game playing in the hero, refreshed from the latest scores, or null
  /// when nothing Sports started is still what [PlaybackService] plays.
  SportsGame? _livePreview(PlaybackService playback) {
    final game = _previewGame;
    final channel = _previewChannel;
    if (game == null || channel == null) return null;
    if (_playingNow(playback)?.id != channel.id) return null;
    final key = _gameKey(game);
    return _allGames.where((g) => _gameKey(g) == key).firstOrNull ?? game;
  }

  bool _isPreviewing(SportsGame game) =>
      _livePreview(context.read<PlaybackService>()) != null &&
      _gameKey(_previewGame!) == _gameKey(game);

  SportsGame? _focusedCardGame() {
    if (_guideNode.hasFocus) return _guideGame;
    for (final g in _allGames) {
      if (_cardNodes[_gameKey(g)]?.hasFocus ?? false) return g;
    }
    return null;
  }

  /// Play/Pause on a game card: its channel plays in the hero; again on the
  /// same card stops it. No channel yet = the menu, to pick one.
  void _onPlayKey() {
    if (_movingLeague != null) return;
    if (_mvPicks != null) {
      unawaited(_openMultiviewPicks());
      return;
    }
    final game = _focusedCardGame();
    if (game == null) return;
    if (_isPreviewing(game)) {
      unawaited(_setPreview(null, null));
      return;
    }
    final best = _matches[_gameKey(game)]?.firstOrNull;
    if (best == null) {
      unawaited(_openGame(game));
      return;
    }
    unawaited(_setPreview(game, best.channel));
  }

  /// Starts [channel] for [game] in the hero, or stops the hero's stream
  /// (null). [PlaybackService.play] closes whatever played before (a
  /// background channel too), so audio never overlaps — but only if two
  /// plays never run at once: overlapping calls can leave the first stream
  /// orphaned and still playing (same family as Multiview's audio-underneath
  /// bug). So presses run one at a time, and a press superseded while
  /// waiting is skipped. Each start also waits for the stream to open (max
  /// 10 s) before the next one: 1-connection accounts reject a new
  /// connection while the old one is still closing.
  /// [waitReady]: hold the chain until the stream is up, so a quick second
  /// Play/Pause can't start a stream over one still connecting. OK skips it:
  /// it goes full screen at once (waiting kept the Fire Stick showing the
  /// hero for seconds first, owner 2026-10-18).
  Future<void> _setPreview(SportsGame? game, Channel? channel,
      {bool waitReady = true}) {
    final seq = ++_previewSeq;
    final stopId = _previewChannel?.id;
    final playback = context.read<PlaybackService>();
    final storage = context.read<StorageService>();
    final feedHadFocus = _feedFocused;
    // Sports Mode: the first game opens the big player beside the feed;
    // once Down has moved to the cards (small player), a game picked there
    // keeps playing in the small player (owner, 2026-10-29).
    final stayOnCards = _modeActive && game != null && _modeBrowsing;
    _previewFeedFocusSeq =
        _modeActive && game != null && !stayOnCards ? seq : null;
    setState(() {
      _previewGame = game;
      _previewChannel = channel;
      _heroPick = null;
      _modeBrowsing = stayOnCards;
    });
    if (_modeActive && game == null && feedHadFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted ||
            seq != _previewSeq ||
            !(ModalRoute.of(context)?.isCurrent ?? false)) {
          return;
        }
        _feedFocused = false;
        _focusZone(_firstRowZone, _sections);
      });
    }
    final opened = Completer<void>();
    _previewOpened = opened;
    return _previewChain = _previewChain.then((_) async {
      try {
        if (seq != _previewSeq) return;
        if (_desktopSports) {
          final mini = DesktopMiniPlayer.instance;
          if (channel == null) {
            if (stopId != null && mini.channel.value?.id == stopId) {
              mini.clear();
            }
          } else {
            mini.play(channel);
            unawaited(storage.setLastChannelId(channel.id));
            unawaited(playback.recordWatched(channel));
          }
          return;
        }
        if (channel == null) {
          if (stopId != null && playback.currentChannel?.id == stopId) {
            await playback.stop();
          }
          return;
        }
        // Which game and channel copy a card started; the next LivePlay line
        // names the stream (dajokahn's card vs guide stutter, 2026-11-25).
        if (game != null) {
          debugPrint('SportsPlay: ${game.league.id} '
              '${game.away.abbreviation}@${game.home.abbreviation} -> '
              '${channel.name} | group ${channel.group}');
        }
        await playback.play(channel);
        // Full screen may reuse the opening session without waiting for the
        // separate ready/buffering reserve or issuing another play request.
        opened.complete();
        if (waitReady) {
          await playback.initFuture
              ?.timeout(const Duration(seconds: 10), onTimeout: () {});
        }
      } catch (_) {
        // The playback services report their own errors; keep the chain alive.
      } finally {
        if (!opened.isCompleted) opened.complete();
      }
    });
  }

  Future<bool> _ensurePreviewForFullScreen(
      Channel channel, SportsGame? game) async {
    final sameRequest = _previewChannel?.id == channel.id &&
        (game == null ||
            _previewGame != null &&
                _gameKey(_previewGame!) == _gameKey(game)) &&
        (_previewOpened?.isCompleted == false ||
            _playingNow(context.read<PlaybackService>())?.id == channel.id);
    if (!sameRequest) {
      final pending = _setPreview(game, channel, waitReady: false);
      final seq = _previewSeq;
      await pending;
      return mounted && seq == _previewSeq;
    }
    final seq = _previewSeq;
    // Full screen returns to the view it was opened from.
    setState(() => _heroPick = null);
    await _previewOpened?.future;
    return mounted && seq == _previewSeq;
  }

  /// [watch]: how a chosen channel plays — the hero by default; the live
  /// list passes its own (full screen, back to the list). It also turns
  /// "Play here" into "Play" full screen (no hero there).
  Future<void> _openGame(SportsGame game,
      [List<ChannelMatch>? gameMatches,
      Future<void> Function(Channel, SportsGame)? watch]) async {
    // The mixed My Teams schedule only scans a near-day window. An explicitly
    // opened future game gets its own bounded lookup (and shares the cache).
    if (game.start.isAfter(DateTime.now().add(const Duration(hours: 36)))) {
      final found = await _matchGames([game]);
      if (!mounted) return;
      gameMatches = found[_gameKey(game)];
    }
    final play = watch ?? _watch;
    final playlist = context.read<PlaylistManager>();
    final store = SportsChannelLists(context.read<StorageService>());
    final saved = store.sourcesFor(game, _gameKey(game));
    var matches = <ChannelMatch>[
      for (final c in playlist.sportsChannels())
        if (saved.contains(c.id))
          ChannelMatch(c, MatchReason.pick,
              _picks.channelIdFor(game) == c.id ? 1000 : 950,
              detail: tr('Your added source')),
      for (final m
          in gameMatches ?? _matches[_gameKey(game)] ?? const <ChannelMatch>[])
        if (!saved.contains(m.channel.id)) m,
    ];
    matches.sort((a, b) => b.score.compareTo(a.score));
    matches = _picks.orderMatches(matches);
    final result = await showGlassMenu<_GameAction>(
      context: context,
      // Opened by a hold too: drop the held OK's repeats (see the widget).
      builder: (_) => SwallowHeldActivate(
          child: _GameDialog(
        game: game,
        matches: matches,
        matching: gameMatches == null && _matching,
        hideScores: _hideScores,
        hasPick: _picks.channelIdFor(game) != null,
        offerPlayHere: watch != null || !_isPreviewing(game),
        offerMultiview: watch == null &&
            game.state == GameState.live &&
            matches.isNotEmpty &&
            !context.read<AppPreferences>().hideMultiview,
        playFullScreen: watch != null,
        recording: RecordingService.supported
            ? RecordingService.instance.entryFor(game)
            : null,
        autoTeam: RecordingService.supported
            ? RecordingService.instance.autoTeam
            : null,
      )),
    );
    if (result == null || !mounted) return;
    Future<void> watchChannel(Channel channel) async {
      // Watching another of the listed channels makes it this game's
      // default (owner: the card kept showing the first match) — a game
      // pick only; team-wide picks stay a deliberate "Pick a channel".
      // Compared with what the card shows (its list is also spread by
      // distinctCopiesFirst), not this menu's first row: choosing a first
      // row the card didn't show was never saved, so the card went back.
      final shown =
          (gameMatches ?? _matches[_gameKey(game)])?.firstOrNull?.channel.id;
      if (channel.id != shown) {
        await _picks.pickForGame(game, channel.id);
        unawaited(_rematch());
      }
      await play(channel, game);
    }

    switch (result) {
      case _WatchAction(:final channel):
        await watchChannel(channel);
      case _StatsAction():
        // Watch on a channel there = that channel from the menu.
        final channel = await showDialog<Channel>(
          context: context,
          builder: (_) => SwallowHeldActivate(
            child: SportsGameDetailsDialog(
              game: game,
              matches: matches,
              hideScores: _hideScores,
              service: _service,
            ),
          ),
        );
        if (channel != null && mounted) await watchChannel(channel);
      case _PickAction():
        await _pickChannel(game, play);
      case _MultiviewAction():
        _startMultiviewPicks(game);
      case _ReminderAction(:final edit):
        final reminders = context.read<GameReminders>();
        if (!reminders.isSet(game) && !reminders.canSet(game)) {
          _toast(tr('This game has already started.'));
          return;
        }
        try {
          final bool enabled;
          if (reminders.isSet(game) && !edit) {
            enabled = await reminders.toggle(game);
          } else {
            final lead =
                await showGameReminderTimingMenu(context, game, reminders);
            if (lead == null || !mounted) return;
            await reminders.setReminder(game, leadMinutes: lead);
            enabled = true;
          }
          if (mounted) {
            _toast(enabled ? tr('Reminder set') : tr('Reminder cancelled'));
          }
        } catch (_) {
          if (mounted) _toast(tr('Could not save reminder.'));
        }

      case _AddSourcesAction():
        await _addSources(game);
      case _MoreSourcesAction():
        final found = await _matcher.matchDay([game], _picks, limit: 100000);
        if (!mounted) return;
        final all = found[_gameKey(game)] ?? [];
        await showGlassMenu<void>(
            context: context,
            builder: (dialog) =>
                GlassMenuDialog(title: Text(tr('More sources')), children: [
                  SizedBox(
                      width: 600,
                      height: MediaQuery.sizeOf(context).height * 0.65,
                      child: SportsChannelTiles(
                          channels: all.map((m) => m.channel).toList(),
                          onTap: (c) {
                            Navigator.pop(dialog);
                            play(c, game);
                          })),
                ]));
      case _ForgetPickAction():
        await _picks.clearFor(game);
        await _rematch();
      case _RecordAction(:final channel):
        await _record(game, channel);
      case _StopRecordAction(:final entry):
        await RecordingService.instance.stop(entry);
        _toast(tr('Recording cancelled'));
      case _AutoTeamAction(:final team):
        await _setAutoTeam(game, team);
      case _HighlightsAction():
        await showGameHighlights(context, game);
    }
  }

  Future<void> _addSources(SportsGame game) async {
    final playlist = context.read<PlaylistManager>();
    final store = SportsChannelLists(context.read<StorageService>());
    final library =
        SportsChannelLibrary(playlist.sportsChannels(), store: store);
    final listId = await showGlassMenu<String>(
        context: context,
        builder: (dialog) =>
            GlassMenuDialog(title: Text(tr('Add sources')), children: [
              TvMenuTile(
                  icon: Icons.live_tv,
                  title: tr('Browse all channels'),
                  onTap: () => Navigator.pop(dialog, 'all')),
              for (final list in store.lists)
                TvMenuTile(
                    icon: Icons.list,
                    title: list.name,
                    onTap: () => Navigator.pop(dialog, list.id)),
            ]));
    if (listId == null || !mounted) return;
    final list = store.lists.where((l) => l.id == listId).firstOrNull;
    final chosen = await Navigator.push<Set<String>>(
        context,
        MaterialPageRoute(
            builder: (_) => SportsChannelPicker(
                channels:
                    list == null ? library.channels : library.members(list),
                selected: store.sourcesFor(game, _gameKey(game)))));
    if (chosen == null || !mounted) return;
    final scope = await showGlassMenu<String>(
        context: context,
        builder: (dialog) =>
            GlassMenuDialog(title: Text(tr('Add sources')), children: [
              TvMenuTile(
                  icon: Icons.event,
                  title: tr('This game'),
                  onTap: () =>
                      Navigator.pop(dialog, 'event:${_gameKey(game)}')),
              for (final team in [game.home, game.away])
                TvMenuTile(
                    icon: Icons.groups,
                    title: team.name,
                    onTap: () => Navigator.pop(
                        dialog, 'team:${game.league.id}:${team.id}')),
              TvMenuTile(
                  icon: Icons.sports,
                  title: game.league.name,
                  onTap: () =>
                      Navigator.pop(dialog, 'league:${game.league.id}')),
            ]));
    if (scope == null) return;
    await store.setSources(scope, chosen, event: scope.startsWith('event:'));
    if (mounted) await _rematch();
  }

  Future<void> _record(SportsGame game, Channel channel) async {
    final service = RecordingService.instance;
    await service.askNotifications();
    if (!await service.hasRoom()) {
      _toast(tr('Not enough free space to record'));
      return;
    }
    if (!mounted) return;
    await service.handOver(channel, context.read<PlaybackService>(),
        () => service.recordGame(game, channel));
    if (!mounted) return;
    _toast(game.state == GameState.live
        ? tr('Recording {title}', {'title': game.title})
        : tr('{title} will be recorded', {'title': game.title}));
    setState(() {});
  }

  Future<void> _setAutoTeam(SportsGame game, SportsTeam? team) async {
    final service = RecordingService.instance;
    if (team == null) {
      final name = service.autoTeam?.teamName ?? '';
      await service.clearAutoTeam();
      _toast(tr('No longer recording every {team} game', {'team': name}));
      return;
    }
    await service.askNotifications();
    await service.setAutoTeam(game.league, team);
    _toast(tr('Every {team} game will be recorded', {'team': team.shortName}));
    if (!mounted) return;
    final playlist = context.read<PlaylistManager>();
    await playlist.ensureLiveChannelsLoaded();
    await service.refreshAutoTeam(
      viewerLeagues: _leagues,
      matcher: _matcher,
      picks: _picks,
      channels: playlist.sportsChannels(),
      hiddenChannels: playlist.sportsHiddenChannels(),
    );
  }

  void _toast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickChannel(SportsGame game,
      [Future<void> Function(Channel, SportsGame)? watch]) async {
    final channel = await pickChannelForGame(context, game, _matcher);
    if (channel == null || !mounted) return;
    await _rematch();
    if (!mounted) return;
    await (watch ?? _watch)(channel, game);
  }

  /// Fullscreen [channel]. With [game] (Android), it goes through the hero
  /// preview, so Back from the player shows it there (one stream, no
  /// reconnect — the hero's VideoPlayerPane stays under the player the same
  /// way the TV guide's preview box does).
  Future<void> _play(Channel channel,
      {SportsGame? game,
      bool keepPreview = false,
      BuildContext? source}) async {
    if (_fullScreenPending) return;
    _fullScreenPending = true;
    final origin = source ?? context;
    try {
      // Same split as SearchScreen._openChannel: Windows has its own player.
      // A game takes the hero's session full screen (no reconnect); Back
      // there hands it back to DesktopMiniPlayer, i.e. the hero again.
      if (_desktopSports) {
        final mini = DesktopMiniPlayer.instance;
        (Player, VideoController)? session;
        if (game != null || keepPreview) {
          if (!await _ensurePreviewForFullScreen(channel, game)) return;
          if (!mounted ||
              _previewChannel?.id != channel.id ||
              !origin.mounted ||
              (source == null &&
                  !(ModalRoute.of(origin)?.isCurrent ?? false))) {
            return;
          }
          if (mini.channel.value?.id == channel.id) session = mini.take();
        } else {
          _previewSeq++;
          setState(() {
            _previewGame = null;
            _previewChannel = null;
          });
          mini.clear();
        }
        await Navigator.of(origin).push(MaterialPageRoute(
            builder: (_) => DesktopPlayerScreen(
                  channel: channel,
                  existingPlayer: session?.$1,
                  existingController: session?.$2,
                )));
        _refocusAfterFeed();
        return;
      }
      // Settings > Playback > external player: a preview start still
      // waiting in the chain is skipped and the hand-off stops the hero's
      // preview, so only the other app holds the provider's connection.
      if (ExternalPlayer.instance.wants(channel)) {
        _previewSeq++;
        await _previewChain;
        if (!mounted) return;
        if (await ExternalPlayer.instance.handOff(channel)) {
          // Its preview stopped for the other app (not when a recording's
          // question was answered Cancel: it plays on).
          if (mounted &&
              context.read<PlaybackService>().currentChannel == null) {
            setState(() {
              _previewGame = null;
              _previewChannel = null;
            });
          }
          _refocusAfterFeed();
          return;
        }
        if (!mounted) return;
      }
      if (game != null || keepPreview) {
        if (!await _ensurePreviewForFullScreen(channel, game)) return;
      } else {
        // RedZone: not a game; the hero goes back to normal and a preview
        // still waiting in the chain is skipped.
        _previewSeq++;
        setState(() {
          _previewGame = null;
          _previewChannel = null;
        });
        await _previewChain;
        if (!mounted) return;
        await context.read<PlaybackService>().play(channel);
      }
      if (!mounted ||
          !origin.mounted ||
          (source == null && !(ModalRoute.of(origin)?.isCurrent ?? false))) {
        return;
      }
      if ((game != null || keepPreview) && _previewChannel?.id != channel.id) {
        return;
      }
      await Navigator.of(origin).push(
          PlayerPageRoute(builder: (_) => PlayerScreen(channel: channel)));
      _refocusAfterFeed();
    } finally {
      _fullScreenPending = false;
    }
  }

  /// Back from full screen returns focus to the mounted game feed, or to
  /// the cards when a channel change has ended that feed's preview.
  void _refocusAfterFeed() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !_modeActive ||
          !(ModalRoute.of(context)?.isCurrent ?? false)) {
        return;
      }
      // Full screen from the Live TV guide: back on the guide, not the
      // feed under it (user report, Shield 1.0.48: the selector sat under
      // the see-through guide and the arrows scrolled the page).
      if (_liveOpen) {
        _livePanel.currentState?.focusLast();
        return;
      }
      if (_feedVisible) {
        _focusFeed();
        return;
      }
      if (!_feedFocused) return;
      _feedFocused = false;
      _focusZone(_firstRowZone, _sections);
    });
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<AppPreferences>().sportsMode;
    final channelPage = SportsChannelsScreen(
      // What the Games hero plays carries into Networks' hero.
      initialPreview: _desktopSports
          ? DesktopMiniPlayer.instance.channel.value
          : (_livePreview(context.read<PlaybackService>()) != null
              ? _previewChannel
              : null),
      onGames: _closeNetworks,
      onPreview: (channel) => _setPreview(null, channel),
      onFullScreen: (channel) => _play(channel, keepPreview: true),
    );
    final sections = _sections;
    // Games layout switched in Settings: the focused card (or the guide)
    // is gone, so the same zone gets focus in the new layout.
    final guide = _guideLayout;
    if (_guideWas != null && _guideWas != guide) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
        final p = FocusManager.instance.primaryFocus;
        if (p == null || p.context == null || p is FocusScopeNode) {
          _focusZone(_zone, _sections);
        }
      });
    }
    _guideWas = guide;
    final playback = context.watch<PlaybackService>();
    final preview = _livePreview(playback);
    // Sports Mode: a Live TV guide channel plays in the same big player.
    final channelOnly = _modeActive && _panelPreview(playback) != null;
    // Focus can show another matchup beside the same video ([_shownPick]).
    // Which game the hero shows is read where it's drawn, on each
    // [_heroTick] (a remote step), never by this build.
    SportsGame? heroGame() => _shownPick(preview) ?? preview ?? _heroGame;
    final hasHero = (preview ?? _heroGame) != null;
    Widget heroWidget({double? playingHeight, _HeroPart? part}) =>
        ValueListenableBuilder<int>(
          valueListenable: _heroTick,
          builder: (context, _, __) {
            final pick = _shownPick(preview);
            final hero = pick ?? preview ?? _heroGame;
            if (hero == null) return const SizedBox.shrink();
            return _Hero(
              game: hero,
              service: _service,
              matches: _matches[_gameKey(hero)],
              matching: _matching,
              hideScores: _hideScores,
              playing: preview != null || channelOnly,
              showingOther: pick != null,
              touch: _touch,
              narrow: _narrow,
              playingHeight: playingHeight,
              part: part,
              // Tap/click the playing video = full screen on the same stream
              // (owner, 2026-10-18); a remote keeps OK.
              onVideoTap: (_touch || _desktopSports) &&
                      _previewGame != null &&
                      _previewChannel != null
                  ? () => _play(_previewChannel!, game: _previewGame)
                  : null,
            );
          },
        );
    final header = [
      _buildLeagueBar(mode: mode),
      const SizedBox(height: 8),
      // One row (live count, day menu, tools), like Sports Mode (owner,
      // 2026-11-13: the day strip + tools took two rows in Cards too).
      _buildModeTools(),
      const SizedBox(height: 4),
      if (hasHero && !_guideHidesHero(preview, channelOnly)) heroWidget(),
    ];
    // Back while moving a league chip = "done", not leave Sports; Back while
    // the hero plays stops it first.
    final gamesPage = PopScope(
      // Networks handles Back itself (back to Games, never out of Sports
      // Trak: leaving from there moved its preview to the main player).
      canPop: !_channelsMode &&
          _mvPicks == null &&
          !_liveOpen &&
          _movingLeague == null &&
          preview == null &&
          !channelOnly &&
          (!mode || (!widget.home && _modeRailFocused)),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _channelsMode) return;
        if (_mvPicks != null) {
          _cancelMultiviewPicks();
        } else if (_liveOpen) {
          _liveBack();
        } else if (_movingLeague != null) {
          _endLeagueMove();
        } else if (_shownPick(preview) != null) {
          setState(() => _heroPick = null);
        } else if (!mode && preview != null) {
          unawaited(_setPreview(null, null));
        } else if (mode && !_modeRailFocused) {
          // Sports Mode (owner, 2026-10-29): Back opens the rail and the
          // player keeps playing; Back on the rail stops it; Back again
          // quits (Who's watching / exit prompt).
          _modeShell.currentState?.backToMenu();
        } else if (mode && (preview != null || channelOnly)) {
          unawaited(_setPreview(null, null));
        } else if (mode && widget.home) {
          unawaited(_confirmModeExit());
        }
      },
      child: SportsScreenFrame(
          child: withTvThemeIfNeeded(
        context,
        (context) => Stack(
          children: [
            const Positioned.fill(child: SettingsGradientBackground()),
            // The picked league's banner (none on "All").
            if (_leagueFilter != null)
              Positioned.fill(
                child: Builder(builder: (context) {
                  final league = sportsLeagueById(_leagueFilter!);
                  return SportsBackdrop(
                      logoUrl: league?.logoUrl, league: league);
                }),
              ),
            // Its own layer: the 400 ms fade on a card step repaints only it.
            Positioned.fill(
                child: RepaintBoundary(
                    child: ValueListenableBuilder<int>(
                        valueListenable: _heroTick,
                        builder: (_, __, ___) => _TeamGlow(game: heroGame())))),
            Scaffold(
              backgroundColor: Colors.transparent,
              bottomNavigationBar:
                  _touch && _movingLeague != null ? _buildTouchMoveBar() : null,
              body: SafeArea(
                child: CallbackShortcuts(
                  bindings: _movingLeague != null
                      ? {
                          const SingleActivator(LogicalKeyboardKey.arrowLeft):
                              () => _moveLeague(-1),
                          const SingleActivator(LogicalKeyboardKey.arrowRight):
                              () => _moveLeague(1),
                          // Stay on the chip until OK/Back says "done".
                          const SingleActivator(LogicalKeyboardKey.arrowUp):
                              () {},
                          const SingleActivator(LogicalKeyboardKey.arrowDown):
                              () {},
                        }
                      : {
                          const SingleActivator(LogicalKeyboardKey.arrowUp):
                              () => _moveZone(-1),
                          const SingleActivator(LogicalKeyboardKey.arrowDown):
                              () => _moveZone(1),
                          // Remotes send one combined key or separate ones.
                          const SingleActivator(
                              LogicalKeyboardKey.mediaPlayPause): _onPlayKey,
                          const SingleActivator(LogicalKeyboardKey.mediaPlay):
                              _onPlayKey,
                          const SingleActivator(LogicalKeyboardKey.mediaPause):
                              _onPlayKey,
                        },
                  child: mode
                      ? _buildSportsMode(header.first,
                          hasHero ? heroWidget : null, sections, preview,
                          channelOnly: channelOnly)
                      : _touch
                          // Phones: the bars and hero left the game rows a
                          // sliver of the screen, so nothing could be swiped
                          // (owner, 2026-10-18). The whole page scrolls instead.
                          ? SingleChildScrollView(
                              padding: EdgeInsets.fromLTRB(_narrow ? 12 : 24,
                                  _narrow ? 4 : 12, _narrow ? 12 : 24, 32),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ...header,
                                  _buildBody(sections, preview, inPage: true),
                                ],
                              ),
                            )
                          : !_railLayout
                              ? Padding(
                                  // Phones (iPhone): the page starts right
                                  // under the status bar.
                                  padding: EdgeInsets.fromLTRB(
                                      _narrow ? 12 : 24,
                                      _narrow ? 4 : 12,
                                      _narrow ? 12 : 24,
                                      0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ...header,
                                      Expanded(
                                          child: RepaintBoundary(
                                              child: _buildBody(
                                                  sections, preview))),
                                    ],
                                  ),
                                )
                              // TV / Windows: leagues in the left rail, the
                              // day and tools rows on top of the page
                              // (owner's layout, 2026-11-03).
                              : Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _buildLeagueRail(),
                                    Expanded(
                                      child: Focus(
                                        canRequestFocus: false,
                                        skipTraversal: true,
                                        onKeyEvent: _onContentKey,
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 12, 24, 0),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              // Not the league bar (in the rail).
                                              ...header.skip(2),
                                              // Rows apart from the hero:
                                              // a card step redraws the hero.
                                              Expanded(
                                                  child: RepaintBoundary(
                                                      child: _buildBody(
                                                          sections, preview))),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                ),
              ),
            ),
          ],
        ),
      )),
    );
    // Channels is built only while shown: hidden in the stack it ran its
    // whole-catalogue grouping on every Games rebuild and took the focus
    // (Fire Stick froze on opening Sports Trak, owner 2026-10-22).
    return IndexedStack(index: _channelsMode ? 1 : 0, children: [
      ExcludeFocus(excluding: _channelsMode, child: gamesPage),
      if (_channelsMode) channelPage else const SizedBox.shrink(),
    ]);
  }

  void _openSportsModeSettings() {
    // A queued preview must not restart after the switch releases the player.
    _previewSeq++;
    showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
              title: Text(tr('Sports Mode')),
              content: const SizedBox(width: 520, child: SportsModeToggle()),
            ));
  }

  List<String> _modeControlIds(int zone) => switch (zone) {
        0 => [
            'league:all',
            for (final l in _navigationLeagues.skip(5)) 'league:${l.id}',
            'league:edit',
            'league:scores',
            'league:mode'
          ],
        // Sports Mode has no day strip (owner, 2026-10-28: room for a bigger
        // video): the day is one menu chip leading the tools row.
        1 => [],
        2 => [
            'day:menu',
            if (_showStandingsChip) 'standings',
            'myteams',
            'networks',
            if (_showRedZone) 'redzone'
          ],
        _ => [],
      };

  /// Settings > Sports Trak > Games layout = Guide (opt-in, per viewer).
  bool get _guideLayout => _storage.getSportsLayout() == 'guide';

  /// Guide: the big matchup panel only while something plays in it (its
  /// mini player). Otherwise the selected row already says the same and
  /// the panel left room for two games on a TV (owner photo, 2026-11-07).
  bool _guideHidesHero(SportsGame? preview, bool channelOnly) =>
      _guideLayout && preview == null && !channelOnly;

  /// Guide: moving through the leagues (rail, Sports Mode rail and bar)
  /// shows their games without OK, like a TV guide's groups (owner,
  /// 2026-11-07). A short wait so fast scrolling doesn't load every league.
  void _followGuideLeague() {
    if (!mounted || !_guideLayout || _movingLeague != null) return;
    String? focused;
    for (final e in _chipNodes.entries) {
      if (e.value.hasPrimaryFocus && e.key.startsWith('league:')) {
        focused = e.key.substring('league:'.length);
        break;
      }
    }
    _guideLeagueTimer?.cancel();
    if (focused == null) return;
    final id = focused == 'all' ? null : focused;
    if (id != null && sportsLeagueById(id) == null) return; // edit, scores...
    _guideLeagueTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted || _movingLeague != null) return;
      if (!(_chipNodes['league:$focused']?.hasPrimaryFocus ?? false)) return;
      if (_leagueFilter == id) return;
      _guideKey = null;
      _setLeagueFilter(id);
    });
  }

  void _rememberModeControlFocus() {
    if (!mounted || !_modeActive) return;
    for (var zone = 0; zone < _firstRowZone; zone++) {
      for (final id in _modeControlIds(zone)) {
        if (_chipNodes[id]?.hasFocus ?? false) {
          _lastModeControls[zone] = id;
          _zone = zone;
          return;
        }
      }
    }
  }

  void _focusModeNode(String id) {
    final node = _chipNode(id);
    node.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = node.context;
      if (mounted && ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(ctx);
      }
    });
  }

  KeyEventResult _onModeControlKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final delta = event.logicalKey == LogicalKeyboardKey.arrowLeft
        ? -1
        : event.logicalKey == LogicalKeyboardKey.arrowRight
            ? 1
            : 0;
    if (delta == 0 || _movingLeague != null) return KeyEventResult.ignored;
    final ids = _modeControlIds(_zone);
    final index = ids.indexWhere((id) => _chipNodes[id]?.hasFocus ?? false);
    if (index >= 0) {
      final target = index + delta;
      if (target < 0) {
        _leftFromContent();
      } else if (target < ids.length) {
        _focusModeNode(ids[target]);
      }
      return KeyEventResult.handled;
    }
    // Row headers and the empty-day action have no horizontal neighbours.
    if (_chipNodes.values.any((node) => node.hasFocus)) {
      if (delta < 0) {
        _leftFromContent();
      } else {
        _focusZone(_zone, _sections);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Future<void> _openModePage(Widget page,
      {bool settings = false, bool stopPlayback = false}) async {
    if (settings) {
      final unlocked =
          await context.read<ViewerProfileService>().requireUnlock(context);
      if (!unlocked || !mounted) return;
    }
    // Share one stream owner with the destination, just as the normal sports
    // Back path does. Preserve rail focus when the destination is closed.
    await _setPreview(null, null);
    if (!mounted) return;
    // Multiview runs its own players: no other stream may keep playing
    // underneath (same as the Live TV column's Multiview row).
    if (stopPlayback) {
      if (_desktopSports) {
        DesktopMiniPlayer.instance.clear();
      } else {
        await context.read<PlaybackService>().stop();
      }
      if (!mounted) return;
    }
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    if (!mounted) return;
    // A closed destination has no video surface on the sports home. Release
    // its player instead of leaving an unseen stream consuming a connection.
    if (_desktopSports) {
      DesktopMiniPlayer.instance.clear();
    } else {
      await context.read<PlaybackService>().stop();
    }
    if (mounted) _modeShell.currentState?.focusRail();
  }

  /// The remote's Guide button on the Sports Mode root ([GuideKey]): the
  /// rail's Live TV panel on the playing channel's group, the game in the
  /// small player keeps playing (owner, 2026-10-29: the TV home stopped
  /// it). Touch/narrow layouts have no panel: the TV home, as the rail does.
  void _openGuide() {
    if (context.read<AppPreferences>().hideLiveTv) return;
    if (!_livePanelLayout) {
      GuideKey.openGuideOnNextHome();
      unawaited(_openModePage(const TvHomeScreen()));
      return;
    }
    if (!_liveOpen) setState(() => _liveOpen = true);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _livePanel.currentState?.openGuide());
  }

  /// Left from the page's left edge: the Live TV panel when it's open (its
  /// guide, else its groups; owner 2026-10-29), else the rail.
  void _leftFromContent() {
    final panel = _liveOpen ? _livePanel.currentState : null;
    if (panel != null) {
      panel.focusLast();
    } else {
      _modeShell.currentState?.focusRail();
    }
  }

  void _openLive() {
    if (context.read<AppPreferences>().hideLiveTv) return;
    if (_liveOpen) {
      _livePanel.currentState?.focusLast();
      return;
    }
    setState(() => _liveOpen = true);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _livePanel.currentState?.focusGroups());
  }

  /// Back with the Live TV panel open: guide -> groups -> closed, then the
  /// page again (the rail stays hidden: all three collapsed). From the rail
  /// it closes the panel at once.
  void _liveBack() {
    final panel = _livePanel.currentState;
    if (!_modeRailFocused && panel != null && panel.back()) return;
    setState(() => _liveOpen = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_modeRailFocused) {
        _modeShell.currentState?.focusRail();
      } else {
        _focusZone(_zone, _sections);
      }
    });
  }

  /// The channel previewing from the Live TV panel (no game, so the hero
  /// stays as it is), while it really plays.
  Channel? _panelPreview(PlaybackService playback) {
    final channel = _previewChannel;
    if (_previewGame != null || channel == null) return null;
    return _playingNow(playback)?.id == channel.id ? channel : null;
  }

  /// OK on a guide channel plays it in the Sports Mode player itself (the
  /// big video beside the feed, same spot as a game; owner, 2026-10-29),
  /// like the TV guide's preview; one stream, so a game's preview ends. OK
  /// again on it: full screen on the same session; Back returns with it
  /// still playing (the channel full screen ended on, after CH+/-). It
  /// stays when the guide/panel close; Back on the page stops it.
  Future<void> _playLive(Channel channel, List<Channel> list) async {
    if (!_desktopSports) {
      context.read<PlaybackService>().zapList = list;
    }
    if (_previewGame != null || _previewChannel?.id != channel.id) {
      await _setPreview(null, channel);
      return;
    }
    await _play(channel, keepPreview: true);
    if (!mounted) return;
    final now = _playingNow(context.read<PlaybackService>());
    if (_previewGame == null && now != null && now.id != _previewChannel?.id) {
      setState(() => _previewChannel = now);
    }
    if (mounted && _liveOpen) _livePanel.currentState?.focusLast();
  }

  /// The guide's channel the remote stayed on (Preview on highlight): the
  /// preview plays it, as the first OK does; OK then goes full screen.
  void _previewLive(Channel channel, List<Channel> list) {
    if (_previewGame == null && _previewChannel?.id == channel.id) return;
    if (!_desktopSports) {
      context.read<PlaybackService>().zapList = list;
    }
    unawaited(_setPreview(null, channel));
  }

  /// Sports Mode root Back leaves the app like the TV home's
  /// ([AppExit.back]: warm on Android, asks first on a computer).
  Future<void> _confirmModeExit() async {
    if (_exitPromptOpen) return;
    if (ProfileGate.backToSelector()) return;
    _exitPromptOpen = true;
    try {
      await AppExit.back(() async {
        final exit = await showDialog<bool>(
            context: context,
            builder: (dialog) => AlertDialog(
                  title: Text(
                      tr('Exit {appName}?', {'appName': AppConstants.appName})),
                  content: Text(tr('Are you sure you want to exit {appName}?',
                      {'appName': AppConstants.appName})),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.of(dialog).pop(true),
                        child: Text(tr('Exit'))),
                    TextButton(
                        autofocus: true,
                        onPressed: () => Navigator.of(dialog).pop(false),
                        child: Text(tr('Stay'))),
                  ],
                ));
        return exit == true && mounted;
      });
    } finally {
      _exitPromptOpen = false;
    }
  }

  bool get _previewOn => _livePreview(context.read<PlaybackService>()) != null;

  /// Up from the top card row while browsing: back to the feed + big video.
  bool _backToFeed(int delta, int zone) {
    if (!_modeActive ||
        !_modeBrowsing ||
        delta > 0 ||
        zone != _firstRowZone ||
        !_previewOn) {
      return false;
    }
    setState(() => _modeBrowsing = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusFeed(last: true);
    });
    return true;
  }

  /// The feed beside Sports Mode's big video: My Teams and Live now only
  /// (owner photo, 2026-11-14: games not playing don't belong beside the
  /// video). Everything else (Later today, the next days, Final) is in the
  /// card rows under it (Down past the end).
  List<_Section> get _feedSections => [
        for (final s in _sections)
          if (s.kind == 'teams' || s.kind == 'live')
            s
          // A team's own row: its game on now.
          else if (s.kind == 'team')
            if (s.games.where((g) => g.state == GameState.live).toList()
                case final live when live.isNotEmpty)
              _Section(s.id, s.label, live, kind: 'team', team: s.team)
      ];

  List<SportsGame> get _feedGames =>
      [for (final s in _feedSections) ...s.games];

  /// Every game of the page, in its rows' order (the Guide layout).
  List<SportsGame> get _guideGames => [for (final s in _sections) ...s.games];

  void _focusFeed({SportsGame? game, bool last = false}) {
    _zone = _firstRowZone;
    final games = _feedGames;
    if (game != null) {
      final i = games.indexWhere((g) => _gameKey(g) == _gameKey(game));
      if (i >= 0) _feedIndex = i;
    } else if (last) {
      _feedIndex = games.length - 1;
    }
    _selectFeed(_feedIndex.clamp(0, games.isEmpty ? 0 : games.length - 1));
    _feedNode.requestFocus();
  }

  /// Position of game [index] in the feed's list, section headers included.
  int _feedItemOf(int index) {
    var item = 0;
    var seen = 0;
    for (final s in _feedSections) {
      item++; // its header
      if (index < seen + s.games.length) return item + index - seen;
      item += s.games.length;
      seen += s.games.length;
    }
    return item;
  }

  void _selectFeed(int index) {
    // The rows listen ([_feedRepaint]): no rebuild of the page per step.
    _feedIndex = index;
    _heroTick.value++;
    // Keep the row on screen - jumpTo, never animateTo (CLAUDE.md 10).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_feedScroll.hasClients) return;
      final pos = _feedScroll.position;
      final item = _feedItemOf(index);
      // A section's header comes along with its first row.
      final top = (item - 1) * _feedRowHeight;
      final bottom = (item + 1) * _feedRowHeight;
      if (top < pos.pixels) {
        _feedScroll.jumpTo(top.clamp(0.0, pos.maxScrollExtent));
      } else if (bottom > pos.pixels + pos.viewportDimension) {
        _feedScroll.jumpTo(
            (bottom - pos.viewportDimension).clamp(0.0, pos.maxScrollExtent));
      }
    });
  }

  /// OK on a feed row: the game plays in the big video (OK on the playing
  /// one = full screen); no channel yet = its menu.
  Future<void> _watchFeedGame(SportsGame game) async {
    await _activateGame(game);
  }

  /// Hold OK on a feed row: its stats, as from the player's side panel.
  Future<void> _feedStats(SportsGame game) async {
    final channel = await showDialog<Channel>(
      context: context,
      builder: (_) => SwallowHeldActivate(
        child: SportsGameDetailsDialog(
          game: game,
          matches: _matches[_gameKey(game)] ?? const [],
          hideScores: _hideScores,
        ),
      ),
    );
    if (!mounted) return;
    if (channel != null) {
      await _setPreview(game, channel);
    } else {
      _feedNode.requestFocus();
    }
  }

  KeyEventResult _onFeedKey(FocusNode _, KeyEvent event) {
    final games = _feedGames;
    final key = event.logicalKey;
    final selected =
        games.isEmpty ? null : games[_feedIndex.clamp(0, games.length - 1)];
    if (key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.gameButtonA) {
      // Tap = watch (on key-up), hold = stats; a hold needs the remote's
      // own repeats, as in HoldToActivate / PlayerSidePanel.
      if (event is KeyDownEvent) {
        _feedSelectDown = true;
        _feedHoldFired = false;
        _feedHeld
          ..reset()
          ..start();
      } else if (event is KeyRepeatEvent) {
        if (_feedSelectDown &&
            !_feedHoldFired &&
            _feedHeld.elapsed >= const Duration(milliseconds: 550)) {
          _feedHoldFired = true;
          if (selected != null) unawaited(_feedStats(selected));
        }
      } else if (event is KeyUpEvent) {
        final tap = _feedSelectDown && !_feedHoldFired;
        _feedSelectDown = false;
        _feedHeld.stop();
        if (tap && selected != null) unawaited(_watchFeedGame(selected));
      }
      return KeyEventResult.handled;
    }
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.mediaPlayPause ||
        key == LogicalKeyboardKey.mediaPlay ||
        key == LogicalKeyboardKey.mediaPause) {
      if (event is KeyDownEvent && selected != null) {
        if (_isPreviewing(selected)) {
          unawaited(_setPreview(null, null));
        } else {
          unawaited(_watchFeedGame(selected));
        }
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      if (_feedIndex > 0) {
        _selectFeed(_feedIndex - 1);
      } else {
        _focusZone(2, _sections);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      if (_feedIndex < games.length - 1) {
        _selectFeed(_feedIndex + 1);
      } else if (_sections.isNotEmpty) {
        _browseCards();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      _leftFromContent();
      return KeyEventResult.handled;
    }
    // Right no longer opens full screen (owner, 2026-10-31): OK plays in
    // the player, OK again goes full screen.
    if (key == LogicalKeyboardKey.arrowRight) return KeyEventResult.handled;
    return KeyEventResult.ignored;
  }

  // ------------------------------------------------------------ guide layout

  double get _guideTextScale =>
      (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 1.6);

  /// Narrow screens (phones): two-line rows.
  bool _guideCompact(double width) => width < 640;

  // Dense on purpose: the point of Guide is many games at once (owner,
  // 2026-11-07: 72 px rows showed two games on the Formuler).
  double _guideRowExtent(bool compact) =>
      (compact ? 70.0 : 54.0) * _guideTextScale;
  double get _guideHeaderExtent => 30.0 * _guideTextScale;
  double get _guideLeagueExtent => 28.0 * _guideTextScale;
  static const _guideTopPad = 6.0;

  /// Phones' Guide: compact rows have no league tag, so a league line
  /// starts each league's run of games (owner's iPhone photo, 2026-11-19:
  /// Stars then Colts, hockey into football with nothing between). Not
  /// when one league is picked: every row is that league.
  bool _guideLeagueLines(bool compact) => compact && _leagueFilter == null;

  static bool _leagueLineBefore(List<SportsGame> games, int i) =>
      i == 0 || games[i].league.id != games[i - 1].league.id;

  SportsGame? get _guideGame {
    final games = _guideGames;
    if (games.isEmpty) return null;
    return games.where((g) => _gameKey(g) == _guideKey).firstOrNull ??
        games.first;
  }

  /// Focus the guide on [key] (else the remembered row, else the first).
  void _focusGuide([String? key]) {
    final games = _guideGames;
    if (games.isEmpty) return;
    bool known(String? k) => k != null && games.any((g) => _gameKey(g) == k);
    final target = known(key)
        ? key!
        : known(_guideKey)
            ? _guideKey!
            : _gameKey(games.first);
    _selectGuide(target);
    _guideNode.requestFocus();
  }

  /// Selects a row: the hero shows that game (like focusing a card), and
  /// the row is kept on screen with jumpTo (never animateTo, CLAUDE.md 10).
  void _selectGuide(String key) {
    final sections = _sections;
    final r =
        sections.indexWhere((s) => s.games.any((g) => _gameKey(g) == key));
    if (r < 0) return;
    final game = sections[r].games.firstWhere((g) => _gameKey(g) == key);
    _zone = _firstRowZone + r;
    _lastCardInRow[sections[r].id] = key;
    // The rows listen ([_guideRepaint]): no rebuild of the page per step.
    _guideKey = key;
    _heroTick.value++;
    if (_heroGame != game || _heroPick != null) _focusGame(game);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_guideScroll.hasClients) {
        _guideKeepVisible(sections, key);
      } else {
        // In-page list (phones / short screens): the page scrolls.
        final ctx = _guideRowKeys[key]?.currentContext;
        if (ctx != null && ctx.mounted && !_touch) {
          Scrollable.ensureVisible(ctx,
              duration: Duration.zero, alignment: 0.3);
        }
      }
    });
  }

  void _guideKeepVisible(List<_Section> sections, String key) {
    final pos = _guideScroll.position;
    final row = _guideRowExtent(_guideIsCompact);
    final lines = _guideLeagueLines(_guideIsCompact);
    var offset = _guideTopPad;
    double? top;
    for (final s in sections) {
      final headerTop = offset;
      offset += _guideHeaderExtent;
      for (final (i, g) in s.games.indexed) {
        final lineTop = offset;
        if (lines && _leagueLineBefore(s.games, i)) {
          offset += _guideLeagueExtent;
        }
        if (_gameKey(g) == key) {
          // A section's header (and a league line) come along with the row.
          top = i == 0 ? headerTop : lineTop;
          break;
        }
        offset += row;
      }
      if (top != null) break;
    }
    if (top == null) return;
    final bottom = offset + row;
    if (top < pos.pixels) {
      _guideScroll.jumpTo(top.clamp(0.0, pos.maxScrollExtent));
    } else if (bottom > pos.pixels + pos.viewportDimension) {
      _guideScroll.jumpTo(
          (bottom - pos.viewportDimension + 8).clamp(0.0, pos.maxScrollExtent));
    }
  }

  /// OK on a row: the same as OK on its card (first press previews, the
  /// next one is full screen; no channel = the game menu).
  void _guideTap(SportsGame game) {
    if (_mvPicks != null) {
      _toggleMultiviewPick(game);
    } else {
      unawaited(_activateGame(game));
    }
  }

  /// Hold OK on a row: the game menu, as on a card.
  void _guideHold(SportsGame game) {
    if (_mvPicks != null) {
      unawaited(_openMultiviewPicks());
    } else {
      unawaited(_openGame(game));
    }
  }

  KeyEventResult _onGuideKey(FocusNode _, KeyEvent event) {
    final games = _guideGames;
    final selected = _guideGame;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.gameButtonA) {
      // HoldToActivate's rule: tap on key-up; a hold needs 550 ms AND the
      // remote's own repeats (a late key-up on a busy Fire Stick is no
      // hold). A key-up without our key-down (focus just arrived) is
      // ignored.
      void fireHold() {
        if (_guideHoldFired || !_guideSelectDown) return;
        _guideHoldFired = true;
        if (selected != null) _guideHold(selected);
      }

      if (event is KeyDownEvent) {
        _guideSelectDown = true;
        _guideHoldFired = false;
        _guideRepeatSeen = false;
        _guideTimerElapsed = false;
        _guideHoldTimer?.cancel();
        _guideHoldTimer = Timer(const Duration(milliseconds: 550), () {
          _guideTimerElapsed = true;
          if (_guideRepeatSeen) fireHold();
        });
      } else if (event is KeyRepeatEvent) {
        if (_guideSelectDown) {
          _guideRepeatSeen = true;
          if (_guideTimerElapsed) fireHold();
        }
      } else if (event is KeyUpEvent) {
        _guideHoldTimer?.cancel();
        final tap = _guideSelectDown && !_guideHoldFired;
        _guideSelectDown = false;
        if (tap && selected != null) _guideTap(selected);
      }
      return KeyEventResult.handled;
    }
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (_movingLeague != null) return KeyEventResult.ignored;
    final i = selected == null
        ? -1
        : games.indexWhere((g) => _gameKey(g) == _gameKey(selected));
    if (key == LogicalKeyboardKey.arrowUp) {
      if (i > 0) {
        _selectGuide(_gameKey(games[i - 1]));
      } else if (!_backToFeed(-1, _firstRowZone)) {
        _focusZone(2, _sections);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      if (i >= 0 && i < games.length - 1) _selectGuide(_gameKey(games[i + 1]));
      return KeyEventResult.handled;
    }
    // CH+/CH- and page keys: a page of rows at a time.
    final pageUp =
        key == LogicalKeyboardKey.channelUp || key == LogicalKeyboardKey.pageUp;
    final pageDown = key == LogicalKeyboardKey.channelDown ||
        key == LogicalKeyboardKey.pageDown;
    if ((pageUp || pageDown) && i >= 0) {
      final t = (i + (pageUp ? -6 : 6)).clamp(0, games.length - 1);
      _selectGuide(_gameKey(games[t]));
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      if (_modeActive) {
        _leftFromContent();
      } else if (_railLayout) {
        _focusRail();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) return KeyEventResult.handled;
    return KeyEventResult.ignored;
  }

  Widget _buildGuide(List<_Section> sections, SportsGame? preview,
      {bool inPage = false}) {
    return LayoutBuilder(builder: (context, constraints) {
      final compact = _guideCompact(constraints.maxWidth);
      _guideIsCompact = compact; // for the scroll math in _guideKeepVisible
      final rowExtent = _guideRowExtent(compact);
      // Once per build: every row compares against it.
      final allKeys = [
        for (final s in sections)
          for (final g in s.games) _gameKey(g)
      ];
      final keySet = allKeys.toSet();
      final firstKey = allKeys.firstOrNull;
      Widget header(_Section s) => SizedBox(
            height: _guideHeaderExtent,
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: s.label.toUpperCase(),
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w800)),
                    TextSpan(
                        text: '   ${s.games.length}',
                        style: const TextStyle(color: Colors.white54)),
                  ]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),
          );
      Widget row(SportsGame g) {
        final key = _gameKey(g);
        return SizedBox(
          key: _guideRowKeys[key] ??= GlobalKey(),
          height: rowExtent,
          child: ListenableBuilder(
            listenable: _guideRepaint,
            builder: (context, _) => _GuideRow(
              key: ValueKey('guide-row-$key'),
              game: g,
              compact: compact,
              match: _matches[key]?.firstOrNull,
              matching: _matching,
              hideScores: _hideScores,
              starred: _follows.involves(g),
              previewing: preview != null && _gameKey(preview) == key,
              selected: _guideNode.hasFocus &&
                  key == (keySet.contains(_guideKey) ? _guideKey : firstKey),
              checked: _mvPicks == null || g.state != GameState.live
                  ? null
                  : _mvPicks!.contains(key),
              onTap: () {
                _selectGuide(key);
                _guideNode.requestFocus();
                _guideTap(g);
              },
              onLongPress: () {
                _selectGuide(key);
                _guideHold(g);
              },
            ),
          ),
        );
      }

      Widget leagueLine(SportsLeague l, String id) => SizedBox(
            key: ValueKey('guide-league-$id'),
            height: _guideLeagueExtent,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 10, 2),
              child: Row(children: [
                SportsLogo(url: l.logoUrl, size: 14, fallback: l.shortName),
                const SizedBox(width: 6),
                Text(l.shortName.toUpperCase(),
                    maxLines: 1,
                    style: const TextStyle(
                        fontSize: 11,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70)),
                const SizedBox(width: 10),
                const Expanded(
                    child: Divider(height: 1, color: Colors.white24)),
              ]),
            ),
          );
      final lines = _guideLeagueLines(compact);
      final items = <Object>[
        for (final s in sections) ...[
          s,
          for (final (i, g) in s.games.indexed) ...[
            if (lines && _leagueLineBefore(s.games, i))
              (league: g.league, id: '${s.id}-$i'),
            g,
          ],
        ]
      ];
      Widget build(Object item) => switch (item) {
            _Section s => header(s),
            (league: SportsLeague l, id: String id) => leagueLine(l, id),
            _ => row(item as SportsGame),
          };
      final list = inPage
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: _guideTopPad),
                for (final item in items) build(item),
              ],
            )
          : ListView.builder(
              key: const ValueKey('sports-guide'),
              controller: _guideScroll,
              padding: const EdgeInsets.only(top: _guideTopPad, bottom: 24),
              itemCount: items.length,
              itemBuilder: (context, i) => build(items[i]),
            );
      return Focus(
        focusNode: _guideNode,
        onKeyEvent: _onGuideKey,
        onFocusChange: (focused) {
          if (focused && _guideKey == null) {
            final first = _guideGames.firstOrNull;
            if (first != null) _selectGuide(_gameKey(first));
          }
        },
        child: inPage
            ? list
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: list),
                  if (!_touch)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                      child: _KeyHintText(
                          tr(
                              'OK: watch  ·  OK again: full screen  ·  Hold OK: game menu'),
                          style: const TextStyle(
                              fontSize: 12, color: Colors.white54)),
                    ),
                ],
              ),
      );
    });
  }

  /// Down past the feed: the card rows under a small hero.
  void _browseCards() {
    setState(() => _modeBrowsing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusZone(_firstRowZone, _sections);
    });
  }

  Widget _buildFeed(List<_Section> sections) {
    final scheme = Theme.of(context).colorScheme;
    final items = <Object>[
      for (final s in sections) ...[s, ...s.games]
    ];
    var gameIndex = -1;
    final indexOf = <int, int>{};
    for (final (i, item) in items.indexed) {
      if (item is SportsGame) indexOf[i] = ++gameIndex;
    }
    return Focus(
      focusNode: _feedNode,
      onKeyEvent: _onFeedKey,
      onFocusChange: (focused) {
        _feedFocused = focused;
        if (mounted) setState(() {});
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                        tr('No games from your leagues are live right now.'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70)))
                : ListView.builder(
                    key: const ValueKey('sports-mode-feed'),
                    controller: _feedScroll,
                    itemCount: items.length,
                    itemExtent: _feedRowHeight,
                    itemBuilder: (context, i) {
                      final item = items[i];
                      if (item is _Section) {
                        return Align(
                          alignment: Alignment.bottomLeft,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                            child: Text('${item.label}  ${item.games.length}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white)),
                          ),
                        );
                      }
                      final game = item as SportsGame;
                      final index = indexOf[i]!;
                      return ListenableBuilder(
                          listenable: _feedRepaint,
                          builder: (context, _) => _FeedRow(
                                key: ValueKey('feed-${_gameKey(game)}'),
                                game: game,
                                channel: _isPreviewing(game)
                                    ? _previewChannel
                                    : _matches[_gameKey(game)]
                                        ?.firstOrNull
                                        ?.channel,
                                selected:
                                    index == _feedIndex && _feedNode.hasFocus,
                                watching: _isPreviewing(game),
                                starred: _follows.involves(game),
                                hideScores: _hideScores,
                                accent: scheme.primary,
                                onTap: () {
                                  _feedIndex = index;
                                  _feedNode.requestFocus();
                                  unawaited(_watchFeedGame(game));
                                },
                                onLongPress: () {
                                  _feedIndex = index;
                                  unawaited(_feedStats(game));
                                },
                              ));
                    },
                  ),
          ),
          GestureDetector(
            onTap: items.isEmpty ? null : _browseCards,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
              child: _KeyHintText(
                  tr('OK: watch  ·  OK again: full screen  ·  Hold OK: stats  ·  ▼ all games'),
                  style: const TextStyle(fontSize: 12, color: Colors.white54)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSportsMode(
      Widget leagueBar,
      Widget Function({double? playingHeight, _HeroPart? part})? hero,
      List<_Section> sections,
      SportsGame? preview,
      {bool channelOnly = false}) {
    final prefs = context.watch<AppPreferences>();
    final scrollPage =
        _touch || _narrow || MediaQuery.sizeOf(context).height < 500;
    if (scrollPage) _feedVisible = false;
    _livePanelLayout = !scrollPage;
    SportsModeRailEntry app(String id, String label, IconData icon, Widget page,
            {bool settings = false, bool stopPlayback = false}) =>
        SportsModeRailEntry(
          id: id,
          label: label,
          icon: icon,
          focusNode: _chipNode('mode:$id'),
          enabled: _movingLeague == null,
          onTap: () => _openModePage(page,
              settings: settings, stopPlayback: stopPlayback),
        );
    return SportsModeShell(
      key: _modeShell,
      // TV: the rail hides while the content has focus and Left brings it
      // back, like the Live TV columns (owner, 2026-10-28: bigger video).
      collapse: !scrollPage,
      moving: _movingLeague != null,
      onMove: _moveLeague,
      topCount: 1 + (prefs.homeHidden ? 0 : 1) + (prefs.hideMultiview ? 0 : 1),
      leagueCount: _navigationLeagues.take(5).length,
      entries: [
        // The top of the Live TV tabs column, so Sports Mode keeps every
        // destination in its own rail (owner, 2026-10-28).
        if (!prefs.homeHidden)
          app('home', tr('Home'), Icons.home_outlined, const HomeScreen()),
        app('search', tr('Search'), Icons.search,
            const SearchScreen(initialScope: 'TV')),
        if (!prefs.hideMultiview)
          app(
              'multiview',
              tr('Multiview'),
              Icons.grid_view,
              _desktopSports
                  ? const DesktopMultiviewScreen()
                  : const MultiviewScreen(),
              stopPlayback: true),
        for (final league in _navigationLeagues.take(5))
          SportsModeRailEntry(
            id: 'league:${league.id}',
            label: league.shortName,
            focusNode: _chipNode('league:${league.id}'),
            logoUrl: league.logoUrl,
            selected: _leagueFilter == league.id,
            enabled: _movingLeague == null || _movingLeague == league.id,
            moving: _movingLeague == league.id,
            onTap: () => _tapLeague(league.id),
            onHold: () => _startLeagueMove(league.id),
          ),
        // TV: the Live TV panel inside Sports Mode; touch/narrow layouts
        // keep the TV home (the panel needs the side-by-side room).
        if (!prefs.hideLiveTv)
          scrollPage
              ? app('tv', tr('Live TV'), Icons.live_tv, const TvHomeScreen())
              : SportsModeRailEntry(
                  id: 'tv',
                  label: tr('Live TV'),
                  icon: Icons.live_tv,
                  focusNode: _chipNode('mode:tv'),
                  enabled: _movingLeague == null,
                  selected: _liveOpen,
                  onTap: _openLive),
        if (!prefs.hideMovies)
          app('movies', tr('Movies'), Icons.movie_outlined,
              const TvHomeScreen(initialTab: 'Movies')),
        if (!prefs.hideShows)
          app('series', tr('TV Shows'), Icons.video_library_outlined,
              const TvHomeScreen(initialTab: 'TV Shows')),
        // Settings > Appearance > Tabs > Favourites (off by default).
        if (!prefs.isTabHidden(AppPreferences.favouritesTab))
          app('favourites_tab', tr('Favourites'), Icons.star_outline,
              const TvHomeScreen(initialTab: AppPreferences.favouritesTab)),
        if (!prefs.hideArchive)
          app('hub', tr('Media Hub'), Icons.explore_outlined,
              const ArchiveScreen()),
        if (!_desktopSports && !prefs.hideRecordings)
          app('recordings', tr('Recordings'), Icons.fiber_manual_record,
              const RecordingsScreen()),
        if (!prefs.hideProfiles)
          app('profiles', tr('Profiles'), Icons.people_outline,
              const ProfilesScreen()),
        app('settings', tr('Settings'), Icons.settings_outlined,
            const SettingsMenuScreen(),
            settings: true),
        SportsModeRailEntry(
            id: 'mode',
            label: tr('Sports Mode'),
            icon: Icons.sports,
            focusNode: _chipNode('mode:toggle'),
            enabled: _movingLeague == null,
            selected: true,
            onTap: _openSportsModeSettings),
        // The full Live TV's Exit row, last (a Windows user, 2026-11-14).
        // Never on an iPhone (iOS apps don't quit themselves).
        if (!isIosTarget)
          SportsModeRailEntry(
              id: 'exit',
              label: tr('Exit {appName}', {'appName': AppConstants.appName}),
              icon: Icons.power_settings_new,
              focusNode: _chipNode('mode:exit'),
              enabled: _movingLeague == null,
              onTap: () => unawaited(AppExit.full())),
      ],
      onEnterContent: () => _liveOpen
          ? _livePanel.currentState?.focusLast()
          : _feedVisible
              ? _focusFeed()
              : _focusZone(_zone, sections),
      live: _liveOpen && !scrollPage
          ? SportsModeLivePanel(
              key: _livePanel,
              onPlay: _playLive,
              onHighlight: _previewLive,
              onLeft: () => _modeShell.currentState?.focusRail(),
              onRight: () =>
                  _feedVisible ? _focusFeed() : _focusZone(_zone, sections),
              onOpenFull: () => _openModePage(const TvHomeScreen()))
          : null,
      onRailFocusChanged: (value) {
        if (mounted && value != _modeRailFocused) {
          setState(() => _modeRailFocused = value);
        }
      },
      bar: Focus(
          canRequestFocus: false,
          onKeyEvent: _onModeControlKey,
          child: leagueBar),
      content: Focus(
        canRequestFocus: false,
        onKeyEvent: _onModeControlKey,
        child: scrollPage
            ? SingleChildScrollView(
                key: const ValueKey('sports-mode-content'),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      _buildModeTools(),
                      const SizedBox(height: 6),
                      if (hero != null &&
                          !_guideHidesHero(preview, channelOnly))
                        hero(),
                      _buildBody(sections, preview, inPage: true),
                    ]),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: LayoutBuilder(builder: (context, constraints) {
                  const tools = 50.0;
                  _feedVisible = hero != null &&
                      (preview != null || channelOnly) &&
                      !_modeBrowsing;
                  if (_feedVisible && _previewFeedFocusSeq == _previewSeq) {
                    final seq = _previewSeq;
                    _previewFeedFocusSeq = null;
                    // Playback can open several frames after OK. Transfer
                    // focus only once the replacement feed is mounted.
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted ||
                          seq != _previewSeq ||
                          !_feedVisible ||
                          !(ModalRoute.of(context)?.isCurrent ?? false)) {
                        return;
                      }
                      _focusFeed(game: preview);
                    });
                  }
                  // A guide channel on a day without games (no hero to
                  // lend its player): the same player at the same spot.
                  if (channelOnly && hero == null) {
                    final height = math
                        .min(
                            (constraints.maxWidth - _GameCard.width - 56) *
                                9 /
                                16,
                            constraints.maxHeight - tools - 32)
                        .clamp(_Hero.height - 8, 600.0);
                    return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          _buildModeTools(),
                          const SizedBox(height: 6),
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _buildBody(sections, preview)),
                                const SizedBox(width: 16),
                                _HeroVideo(
                                    key: const ValueKey('sports-mode-player'),
                                    width: height * 16 / 9,
                                    height: height),
                              ],
                            ),
                          ),
                        ]);
                  }
                  if (!_feedVisible) {
                    return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          _buildModeTools(),
                          const SizedBox(height: 6),
                          if (hero != null &&
                              !_guideHidesHero(preview, channelOnly))
                            hero(),
                          Expanded(child: _buildBody(sections, preview)),
                        ]);
                  }
                  // Playing: a big video on the right, the game and its rows
                  // in a column on its left (owner, 2026-10-28: the cards
                  // were cut off under a wider hero). The left column keeps
                  // room for one card; the video takes the rest, below its
                  // frame (8) and hint line (24).
                  final videoHeight = math
                      .min(
                          (constraints.maxWidth - _GameCard.width - 56) *
                              9 /
                              16,
                          constraints.maxHeight - tools - 32)
                      .clamp(_Hero.height - 8, 600.0);
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        _buildModeTools(),
                        const SizedBox(height: 6),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _buildFeed(_feedSections)),
                              const SizedBox(width: 16),
                              hero!(
                                  part: _HeroPart.video,
                                  playingHeight: videoHeight + 8),
                            ],
                          ),
                        ),
                      ]);
                }),
              ),
      ),
    );
  }

  List<Widget> _leagueControls({bool mode = false}) => [
        // Sports Mode makes the existing menu visible and one press away.
        // Regular Sports Trak retains short OK = All, hold OK = league menu.
        HoldToActivate(
          key: const ValueKey('league:all'),
          onTap: mode ? _openLeagueMenu : () => _setLeagueFilter(null),
          onHold: _movingLeague == null ? _openLeagueMenu : null,
          child: SportsChip(
            focusNode: _chipNode('league:all'),
            enabled: _movingLeague == null,
            label: tr('All'),
            dropdown: mode,
            selected: _leagueFilter == null,
            onFocus: () => _zone = 0,
            onTap: mode ? _openLeagueMenu : () => _setLeagueFilter(null),
          ),
        ),
        for (final l in _navigationLeagues.skip(mode ? 5 : 0))
          HoldToActivate(
            // Keyed: the list reorders in move mode, and unkeyed chips
            // swapped focus nodes — focus dropped and stale "focused"
            // outlines stuck on other chips (owner: three focuses).
            key: ValueKey('league:${l.id}'),
            onTap: () => _tapLeague(l.id),
            onHold: () => _startLeagueMove(l.id),
            child: SportsChip(
              focusNode: _chipNode('league:${l.id}'),
              enabled: _movingLeague == null || _movingLeague == l.id,
              label: l.shortName,
              logoUrl: l.logoUrl,
              selected: _leagueFilter == l.id,
              moving: _movingLeague == l.id,
              onFocus: () => _zone = 0,
              onTap: () => _tapLeague(l.id),
            ),
          ),
        SportsChip(
          key: const ValueKey('league:edit'),
          focusNode: _chipNode('league:edit'),
          enabled: _movingLeague == null,
          label: tr('Edit leagues'),
          icon: Icons.tune,
          selected: false,
          onFocus: () => _zone = 0,
          onTap: _editLeagues,
        ),
        SportsChip(
          key: const ValueKey('league:scores'),
          focusNode: _chipNode('league:scores'),
          enabled: _movingLeague == null,
          label: _hideScores ? tr('Scores hidden') : tr('Scores shown'),
          icon: _hideScores ? Icons.visibility_off : Icons.visibility,
          selected: false,
          onFocus: () => _zone = 0,
          onTap: _toggleScores,
        ),
        SportsChip(
          key: const ValueKey('league:mode'),
          focusNode: _chipNode('league:mode'),
          enabled: _movingLeague == null,
          label: tr('Sports Mode'),
          icon: Icons.sports,
          selected: _modeActive,
          onFocus: () => _zone = 0,
          onTap: _openSportsModeSettings,
        ),
      ];

  Widget _buildLeagueBar({bool mode = false}) {
    if (mode) {
      return SizedBox(
          height: 40,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: _leagueControls(mode: true)),
          ));
    }
    final text = Theme.of(context).textTheme;
    // Flexible: a narrow screen with large text overflowed here.
    final title = Flexible(
      child: Text(AppConstants.sportsTabName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: (_narrow ? text.titleLarge : text.headlineSmall)
              ?.copyWith(fontWeight: FontWeight.w800)),
    );
    // Not a lazy ListView: Up from the day row focuses the selected
    // league's chip, and once enough leagues are added it sat off
    // screen, unbuilt — Up did nothing. ~20 chips, all built is fine.
    final leagues = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: _leagueControls(mode: mode)),
    );
    if (_narrow) {
      // Phones (owner, 2026-11-19, iPhone photo): beside the big title only
      // two leagues fit. The TV tab's short wordmark ("Sports" + a small
      // gold "Trak") leads the chips and scrolls away with them.
      return SizedBox(
        height: 44,
        child: Row(children: [
          const SportsBackButton(),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                SportsTrakName(
                    style: (text.titleLarge ?? const TextStyle())
                        .copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(width: 12),
                ..._leagueControls(mode: mode),
              ]),
            ),
          ),
        ]),
      );
    }
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          const SportsBackButton(),
          title,
          const SizedBox(width: 16),
          Expanded(child: leagues),
        ],
      ),
    );
  }

  String _dayLabel(int offset) {
    if (offset == -1) return tr('Yesterday');
    if (offset == 0) return tr('Today');
    if (offset == 1) return tr('Tomorrow');
    final n = DateTime.now();
    return DateFormat(offset < -1 || offset > 6 ? 'EEE d MMM' : 'EEE d')
        .format(DateTime(n.year, n.month, n.day + offset));
  }

  /// The day chip: Yesterday to six days ahead in a roll-down menu.
  Future<void> _openDayMenu() async {
    final node = _chipNode('day:menu');
    final picked = await showRollDownMenu<int>(
      context,
      anchor: rollDownAnchorOf(node.context),
      centered: false,
      width: 260,
      title: tr('Day'),
      items: [
        for (final o in [
          for (var o = -1; o <= 6; o++) o,
          if (_dayOffset < -1 || _dayOffset > 6) _dayOffset,
        ])
          RollDownMenuItem(
            value: o,
            icon: o == 0 ? Icons.today : Icons.event,
            label: _dayLabel(o),
            selected: o == _dayOffset,
          ),
      ],
    );
    if (!mounted) return;
    if (picked != null) _setDay(picked);
    node.requestFocus();
  }

  /// The one tools row (Sports Mode and regular Sports Trak): live count,
  /// day menu, Standings / My Teams / Networks / RedZone (zone 2).
  Widget _buildModeTools() {
    final live = _games.where((g) => g.state == GameState.live).length;
    // The time at the right end, pinned while the chips scroll (owner,
    // 2026-11-21: Show clock didn't reach Sports Trak).
    return Row(children: [
      Expanded(
        child: Align(
          alignment: Alignment.centerLeft,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_dayOffset == 0)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _LiveCount(count: live),
                  ),
                SportsChip(
                  focusNode: _chipNode('day:menu'),
                  label: _dayLabel(_dayOffset),
                  icon: Icons.calendar_month,
                  dropdown: true,
                  selected: false,
                  compact: true,
                  onFocus: () => _zone = 2,
                  onTap: _openDayMenu,
                ),
                ..._toolChips(),
              ],
            ),
          ),
        ),
      ),
      const _SportsClock(),
    ]);
  }

  /// In the tools row beside the day menu (was the last chip of the league
  /// bar — owner: hard to find there). Names the filtered league so it's
  /// clear which table opens. Golf, fighting, racing and cups have no table.
  bool get _showStandingsChip =>
      sportsLeagueById(_leagueFilter ?? '')?.hasStandings ?? true;

  List<Widget> _toolChips() {
    final league = sportsLeagueById(_leagueFilter ?? '');
    return [
      if (_showStandingsChip)
        SportsChip(
          focusNode: _chipNode('standings'),
          label: league == null
              ? tr('Standings')
              : league.kind == SportsKind.racing
                  ? tr('{name} championship', {'name': league.name})
                  : tr('{name} standings', {'name': league.name}),
          icon: Icons.leaderboard,
          selected: false,
          compact: true,
          onFocus: () => _zone = 2,
          onTap: _openStandings,
        ),
      SportsChip(
        focusNode: _chipNode('myteams'),
        label: tr('My Teams'),
        icon: Icons.star,
        selected: false,
        compact: true,
        onFocus: () => _zone = 2,
        onTap: _openMyTeams,
      ),
      // Finished games' videos by league, day and team (owner, 2026-12-05).
      // Never in an App Store build (the const leaves the page out).
      if (!kAppStoreBinary)
        SportsChip(
          focusNode: _chipNode('highlights'),
          label: tr('Highlights'),
          icon: Icons.smart_display_outlined,
          selected: false,
          compact: true,
          onFocus: () => _zone = 2,
          onTap: _openHighlights,
        ),
      // Sports networks (TSN, ESPN…) as cards (SportsChannelsScreen).
      SportsChip(
        focusNode: _chipNode('networks'),
        label: tr('Networks'),
        icon: Icons.live_tv,
        selected: false,
        compact: true,
        onFocus: () => _zone = 2,
        onTap: _openNetworks,
      ),
      if (_showRedZone)
        RedZonePill(
          focusNode: _chipNode('redzone'),
          onFocus: () => _zone = 2,
          onTap: () => _play(_redZone!),
          onHold: _chooseRedZone,
        ),
    ];
  }

  /// [inPage]: inside the phone's page scroll — a plain column (an Expanded
  /// or a nested vertical ListView has no height to fill there).
  Widget _buildBody(List<_Section> sections, SportsGame? preview,
      {bool inPage = false}) {
    if (inPage && (sections.isEmpty || (_loading && _games.isEmpty))) {
      return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 280),
          child: _buildBody(sections, preview, inPage: false));
    }
    if (_guideLayout && sections.isNotEmpty && !(_loading && _games.isEmpty)) {
      return _buildGuide(sections, preview, inPage: inPage);
    }
    if (inPage) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, s) in sections.indexed)
              _buildSection(s, preview, _firstRowZone + i),
          ],
        ),
      );
    }
    if (_loading && _games.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (sections.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_error != null ? Icons.cloud_off : Icons.event_busy,
                size: 44, color: Colors.white38),
            const SizedBox(height: 10),
            if (_error != null && _vpnNeed != VpnHelperNeed.none) ...[
              // A VPN blocked: say so and offer the fix, not just a line.
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Text(VpnHelper.message(VpnHelperFor.scores, _vpnNeed),
                    textAlign: TextAlign.center,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 16)),
              ),
              const SizedBox(height: 14),
              SportsChip(
                focusNode: _chipNode('nextgame'),
                label: VpnHelper.action(_vpnNeed),
                icon: Icons.vpn_lock_outlined,
                selected: false,
                onFocus: () => _zone = _firstRowZone,
                onTap: () => unawaited(VpnHelper.run(_vpnNeed)),
              ),
            ] else
              Text(_error ?? tr('No games on this day for your leagues'),
                  style: const TextStyle(color: Colors.white70, fontSize: 16)),
            if (_error == null && _nextGame != null) ...[
              const SizedBox(height: 14),
              SportsChip(
                focusNode: _chipNode('nextgame'),
                label: tr('Next game: {date}', {
                  'date': DateFormat('EEE d MMM').format(_nextGame!),
                }),
                icon: Icons.event,
                selected: false,
                onFocus: () => _zone = _firstRowZone,
                onTap: _jumpToNextGame,
              ),
            ] else if (_error == null && _nextGameLooked) ...[
              const SizedBox(height: 4),
              Text(tr('No upcoming games listed yet for this league.'),
                  style: const TextStyle(color: Colors.white38, fontSize: 13)),
            ] else if (_error == null) ...[
              const SizedBox(height: 4),
              Text(tr('Try another day, or add leagues with Edit leagues.'),
                  style: const TextStyle(color: Colors.white38, fontSize: 13)),
            ],
          ],
        ),
      );
    }
    if (_modeActive) {
      return SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: _buildBody(sections, preview, inPage: true),
      );
    }
    // Not a lazy ListView: Down focuses a card in the next row, and with the
    // coming days' rows that row could be off screen and unbuilt, so the
    // focus stayed put (CLAUDE.md §10). Each row is still a lazy list.
    // The page clips above and below only: its own clip cut the left frame
    // off a row's focused first card (1.05 zoom past the page's edge, into
    // its margin; owner photo, regular Sports Trak, 2026-11-16). The rows
    // still clip their sides (_RowSideClipper).
    return ClipRect(
      clipper: _PageClipper(_zoomRoom(context) + 4),
      child: SingleChildScrollView(
        clipBehavior: Clip.none,
        padding: const EdgeInsets.only(top: 8, bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, s) in sections.indexed)
              _buildSection(s, preview, _firstRowZone + i),
          ],
        ),
      ),
    );
  }

  /// A card's node keeps the context of the card it had after that card left
  /// its lazy row (scrolled away, or every row built again after the big
  /// player): Flutter's FocusAttachment.detach leaves FocusNode.context set.
  /// Built = a mounted context, never just a non-null one. LOG-HH6T7J (onn
  /// 4K box): Later today's remembered card looked built, so its row never
  /// jumped to it and focus stayed put while the zone moved on: the next
  /// Down / Up skipped the row, and Later today was out of reach.
  static bool _cardBuilt(FocusNode node) => node.context?.mounted ?? false;

  /// Each request to focus a card: one still waiting for its card to be
  /// built gives way to a newer one (two quick presses on a slow box).
  int _cardFocusSeq = 0;

  /// Focuses [key]'s card in [section]'s row. A card off its lazy row is
  /// scrolled to first and takes focus once that frame is laid out; when
  /// the row's estimated length still kept it out, the nearest built card of
  /// the row takes it, so a row is never passed over.
  void _focusRowCard(_Section section, String key) {
    final index = section.games.indexWhere((game) => _gameKey(game) == key);
    if (index < 0) return;
    final seq = ++_cardFocusSeq;
    final from = FocusManager.instance.primaryFocus;
    void focus(int tries) {
      if (!mounted || seq != _cardFocusSeq) return;
      // The remote went somewhere else meanwhile (a chip, the feed, the
      // rail). A scope means the old card left the row: carry on.
      final now = FocusManager.instance.primaryFocus;
      if (tries > 0 && now != from && now != null && now is! FocusScopeNode) {
        return;
      }
      var target = key;
      if (!_cardBuilt(_cardNode(target))) {
        if (tries < 2) {
          // The row's length is an estimate until its cards are laid out:
          // jump, and once more with the better estimate.
          _jumpRowTo(section, index);
          WidgetsBinding.instance
            ..addPostFrameCallback((_) => focus(tries + 1))
            ..scheduleFrame();
          return;
        }
        final near = _nearestBuiltCard(section, index);
        if (near == null) return;
        target = near;
      }
      final node = _cardNode(target);
      final ctx = node.context!;
      node.requestFocus();
      // Left/Right: scroll only as far as needed (a plain ensureVisible put
      // every card at the row's left edge: jumpy, and under the Live TV
      // groups, owner photos 1.0.51). After the frame, on the whole card:
      // its hold hint appears on focus and widens it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !ctx.mounted) return;
        var reveal = ctx;
        ctx.visitAncestorElements((e) {
          if (e.widget.key == ValueKey('card-$target')) {
            reveal = e;
            return false;
          }
          return true;
        });
        _revealInRow(reveal);
      });
    }

    focus(0);
  }

  /// Jumps [section]'s row to its card [index] so the lazy row builds it.
  /// Distances are measured on a card the row has built, the nearest one:
  /// its left edge and its width (the Hold hint under a card can be wider
  /// than the card, a long translation or a wide font, and then every card
  /// is wider than [_GameCard.widthOf]), plus a league divider (64) before
  /// each league's first card when the row mixes leagues.
  void _jumpRowTo(_Section section, int index) {
    final positions = _rowScrolls[section.id]?.positions;
    if (positions == null || positions.length != 1) return;
    final position = positions.single;
    final games = section.games;
    final mixed = _leagueFilter == null &&
        games.any((game) => game.league.id != games.first.league.id);
    double divider(int i) =>
        mixed && (i == 0 || games[i - 1].league.id != games[i].league.id)
            ? 64
            : 0;
    var extent = _GameCard.widthOf(context) + 12;
    var known = -1;
    var left = 0.0;
    for (var d = 0; d < games.length && known < 0; d++) {
      for (final i in {index - d, index + d}) {
        if (i < 0 || i >= games.length) continue;
        final card = _cardElement(games[i]);
        final box = card?.findRenderObject();
        final view = card == null
            ? null
            : Scrollable.maybeOf(card)?.context.findRenderObject();
        if (box is! RenderBox ||
            view is! RenderBox ||
            !box.attached ||
            !view.attached ||
            !box.hasSize) {
          continue;
        }
        known = i;
        left =
            position.pixels + box.localToGlobal(Offset.zero, ancestor: view).dx;
        extent = box.size.width;
        break;
      }
    }
    var offset = left;
    if (known < 0) {
      // Nothing built to measure: from the row's start.
      offset = index * extent;
      for (var i = 0; i <= index; i++) {
        offset += divider(i);
      }
    } else if (index > known) {
      for (var i = known + 1; i <= index; i++) {
        offset += extent + divider(i);
      }
    } else {
      for (var i = index + 1; i <= known; i++) {
        offset -= extent + divider(i);
      }
    }
    position.jumpTo(
        offset.clamp(position.minScrollExtent, position.maxScrollExtent));
  }

  /// [game]'s card in its row (the keyed `_GameCard`) while it is built.
  Element? _cardElement(SportsGame game) {
    final key = _gameKey(game);
    final ctx = _cardNodes[key]?.context;
    if (ctx == null || !ctx.mounted) return null;
    Element? card;
    ctx.visitAncestorElements((e) {
      if (e.widget.key == ValueKey('card-$key')) {
        card = e;
        return false;
      }
      return true;
    });
    return card;
  }

  /// The built card of [section]'s row nearest to card [index], or null.
  String? _nearestBuiltCard(_Section section, int index) {
    for (var d = 1; d < section.games.length; d++) {
      for (final i in [index - d, index + d]) {
        if (i < 0 || i >= section.games.length) continue;
        final key = _gameKey(section.games[i]);
        final node = _cardNodes[key];
        if (node != null && _cardBuilt(node)) return key;
      }
    }
    return null;
  }

  /// Scrolls the card's row sideways just enough to show [card] with a
  /// 20 px margin (its focus zoom, frame and shadow), and nothing else: an
  /// ensureVisible re-aligned cards already in view (jumpy), and walking up
  /// to the page scrolled it too; the first card then lost its left edge
  /// behind the collapsed Sports Mode rail (owner photos, 1.0.51). The page
  /// itself follows through [_ensureRowVisible].
  static void _revealInRow(BuildContext card) {
    final scrollable = Scrollable.maybeOf(card);
    final box = card.findRenderObject();
    final view = scrollable?.context.findRenderObject();
    if (scrollable == null ||
        box is! RenderBox ||
        view is! RenderBox ||
        !box.attached ||
        !view.attached) {
      return;
    }
    const margin = 20.0;
    final left = box.localToGlobal(Offset.zero, ancestor: view).dx;
    final right = left + box.size.width;
    final position = scrollable.position;
    final double to;
    if (left < margin) {
      to = position.pixels + left - margin;
    } else if (right > view.size.width - margin) {
      to = position.pixels + right - (view.size.width - margin);
    } else {
      return;
    }
    position
        .jumpTo(to.clamp(position.minScrollExtent, position.maxScrollExtent));
  }

  /// Left/Right along a game row, explicitly (CLAUDE.md §10): the row is a
  /// lazy list, and holding Right on a long row (a full NHL night) reached
  /// a card not built yet — default traversal then jumped to the nearest
  /// card it could find, in the row below (owner, 2026-10-17). An unbuilt
  /// neighbour is scrolled into existence first, then focused.
  KeyEventResult _onRowKey(_Section s, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final delta = event.logicalKey == LogicalKeyboardKey.arrowRight
        ? 1
        : event.logicalKey == LogicalKeyboardKey.arrowLeft
            ? -1
            : 0;
    if (delta == 0 || _movingLeague != null) return KeyEventResult.ignored;
    final i =
        s.games.indexWhere((g) => _cardNodes[_gameKey(g)]?.hasFocus ?? false);
    if (i < 0) return KeyEventResult.ignored;
    final target = i + delta;
    // Row ends: stay put rather than leave the row.
    if (target < 0 || target >= s.games.length) {
      if (target < 0 && _modeActive) _leftFromContent();
      if (target < 0 && _railLayout) _focusRail();
      return KeyEventResult.handled;
    }
    if (_modeActive) {
      _focusRowCard(s, _gameKey(s.games[target]));
      return KeyEventResult.handled;
    }
    final node = _cardNode(_gameKey(s.games[target]));
    void focus() {
      final ctx = node.context;
      if (ctx == null || !ctx.mounted) return;
      node.requestFocus();
      // No duration = a jump (CLAUDE.md §10).
      Scrollable.ensureVisible(ctx,
          alignmentPolicy: delta > 0
              ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
              : ScrollPositionAlignmentPolicy.keepVisibleAtStart);
    }

    if (_cardBuilt(node)) {
      focus();
    } else {
      final c = _rowScrolls[s.id];
      if (c != null && c.hasClients) {
        final p = c.position;
        c.jumpTo((p.pixels + delta * (_GameCard.widthOf(context) + 12))
            .clamp(p.minScrollExtent, p.maxScrollExtent));
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) focus();
      });
    }
    return KeyEventResult.handled;
  }

  /// Left / Right along a section header's chips (See all, By league,
  /// Open Multiview / Cancel). Left on the first one goes on (the rail);
  /// Right on the last one stays.
  KeyEventResult _onHeaderChipKey(_Section s, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final left = event.logicalKey == LogicalKeyboardKey.arrowLeft;
    if (!left && event.logicalKey != LogicalKeyboardKey.arrowRight) {
      return KeyEventResult.ignored;
    }
    final ids = _headerChipIds(s);
    // One chip: as before (default moves).
    if (ids.length < 2) return KeyEventResult.ignored;
    final at = ids.indexWhere((id) => _chipNodes[id]?.hasFocus ?? false);
    if (at < 0) return KeyEventResult.ignored;
    final next = at + (left ? -1 : 1);
    if (next >= 0 && next < ids.length) {
      _chipNode(ids[next]).requestFocus();
      return KeyEventResult.handled;
    }
    return left ? KeyEventResult.ignored : KeyEventResult.handled;
  }

  Widget _buildSection(_Section s, SportsGame? preview, int zoneIndex) {
    // Settings > Sports Trak > Game card size scales the card's box; the
    // row and its scroll math use the same scaled size.
    final cardHeight = _GameCard.height *
        (MediaQuery.textScalerOf(context).scale(14) / 14)
            .clamp(1.0, double.infinity);
    final cardScale = _GameCard.scaleOf(context);
    final rowKey = _rowKeys[s.id] ??= GlobalKey();
    return Padding(
      key: rowKey,
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (s.head)
            Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: (_, event) => _onHeaderChipKey(s, event),
              child: Row(
                children: [
                  if (s.team case final team?) ...[
                    SportsLogo(
                        url: team.logoUrl,
                        size: 26,
                        fallback: team.abbreviation,
                        color: team.color),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                      child: Text(s.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Colors.white))),
                  const SizedBox(width: 8),
                  Text('${s.all.length}',
                      style:
                          const TextStyle(fontSize: 15, color: Colors.white54)),
                  if (s.kind == 'live' && _mvPicks != null) ...[
                    const SizedBox(width: 14),
                    SportsChip(
                      focusNode: _chipNode(_mvOpenId),
                      label:
                          tr('Open Multiview ({n})', {'n': _mvPicks!.length}),
                      icon: Icons.grid_view,
                      compact: true,
                      selected: true,
                      onFocus: () => _zone = zoneIndex,
                      onTap: () => unawaited(_openMultiviewPicks()),
                    ),
                    const SizedBox(width: 8),
                    SportsChip(
                      focusNode: _chipNode('mvcancel'),
                      label: tr('Cancel'),
                      icon: Icons.close,
                      compact: true,
                      selected: false,
                      onFocus: () => _zone = zoneIndex,
                      onTap: _cancelMultiviewPicks,
                    ),
                  ] else if (s.kind == 'live' && _showLiveAll) ...[
                    const SizedBox(width: 14),
                    SportsChip(
                      focusNode: _chipNode(_liveAllId),
                      label: tr('See all'),
                      icon: Icons.grid_view,
                      compact: true,
                      selected: false,
                      onFocus: () {
                        _zone = zoneIndex;
                      },
                      onTap: _openLiveList,
                    ),
                  ] else if (_headerChipId(s) case final id?) ...[
                    const SizedBox(width: 14),
                    SportsChip(
                      focusNode: _chipNode(id),
                      label: tr('See all'),
                      icon: Icons.grid_view,
                      compact: true,
                      selected: false,
                      onFocus: () => _zone = zoneIndex,
                      onTap: () => _openSectionGrid(s),
                    ),
                  ],
                  if (_byLeagueChip(s) case final id?) ...[
                    const SizedBox(width: 8),
                    SportsChip(
                      focusNode: _chipNode(id),
                      label: tr('By league'),
                      icon: s.league != null
                          ? Icons.expand_less
                          : Icons.expand_more,
                      compact: true,
                      selected: s.league != null,
                      onFocus: () => _zone = zoneIndex,
                      onTap: () => unawaited(_toggleByLeague(s)),
                    ),
                  ],
                ],
              ),
            ),
          if (s.league case final league?) ...[
            SizedBox(height: s.head ? 10 : 0),
            _LeagueHeader(league: league, count: s.games.length),
          ],
          const SizedBox(height: 8),
          SizedBox(
            height: cardHeight * cardScale + 18 + _HoldHint.height,
            child: SportsRowArrows(
              controller: _rowScrolls[s.id] ??= ScrollController(),
              arrowAreaHeight: cardHeight * cardScale,
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: (_, event) => _onRowKey(s, event),
                // Clip.none below lets the focused card zoom past the row,
                // but scrolled-away cards also drew to the left of it, under
                // the Sports Mode Live TV groups (owner photo, 1.0.51): clip
                // the sides just past the zoom room, never top/bottom.
                child: ClipRect(
                  clipper: _RowSideClipper(_zoomRoom(context) + 4),
                  child: ListView(
                    controller: _rowScrolls[s.id],
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    // Room for the focused card's 1.05 zoom: the page's scroll
                    // view clipped its left edge in Sports Mode (owner photo).
                    padding: _modeActive
                        ? EdgeInsets.symmetric(horizontal: _zoomRoom(context))
                        : null,
                    children: [
                      for (final (k, g) in s.games.indexed) ...[
                        // A league divider where the league changes (and
                        // before the first card) when the row mixes leagues.
                        if (_leagueFilter == null &&
                            s.games.any((x) => x.league.id != g.league.id) &&
                            (k == 0 || s.games[k - 1].league.id != g.league.id))
                          _LeagueDivider(league: g.league),
                        _GameCard(
                          key: ValueKey('card-${_gameKey(g)}'),
                          cardHeight: cardHeight,
                          focusNode: _cardNode(_gameKey(g)),
                          game: g,
                          match: _matches[_gameKey(g)]?.firstOrNull,
                          matching: _matching || _teamMatchPending(g),
                          hideScores: _hideScores,
                          starred: _follows.involves(g),
                          previewing: preview != null &&
                              _gameKey(preview) == _gameKey(g),
                          onFocus: () {
                            _zone = zoneIndex;
                            _lastCardInRow[s.id] = _gameKey(g);
                            _ensureRowVisible(s.id);
                            if (_heroGame != g || _heroPick != null) {
                              _focusGame(g);
                            }
                          },
                          checked: _mvPicks == null || g.state != GameState.live
                              ? null
                              : _mvPicks!.contains(_gameKey(g)),
                          teamRow: s.kind == 'team',
                          onTap: _mvPicks != null
                              ? () => _toggleMultiviewPick(g)
                              : () => _activateGame(g),
                          onHold: _mvPicks != null
                              ? () => unawaited(_openMultiviewPicks())
                              : () => _openGame(g),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =================================================================== widgets

/// A game row's clip: 10 px past each side (the focused card's 1.05 zoom),
/// unbounded above and below (the zoom and the hold hint).
class _RowSideClipper extends CustomClipper<Rect> {
  const _RowSideClipper(this.margin);

  final double margin;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-margin, -1000, size.width + margin, size.height + 1000);

  @override
  bool shouldReclip(_RowSideClipper oldClipper) => oldClipper.margin != margin;
}

/// The regular Sports Trak page's clip: its top and bottom (rows scroll
/// under the hero), [margin] past each side for a focused card's zoom.
class _PageClipper extends CustomClipper<Rect> {
  const _PageClipper(this.margin);

  final double margin;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-margin, 0, size.width + margin, size.height);

  @override
  bool shouldReclip(_PageClipper oldClipper) => oldClipper.margin != margin;
}

/// How far a focused game card's 1.05 zoom reaches past its side, plus its
/// frame. Cards grow with the text size: at a large one the fixed 8-10 px
/// cut the focused card's left frame off (user photo, Homatics, 2026-11-16).
double _zoomRoom(BuildContext context) =>
    (_GameCard.widthOf(context) * 0.025).ceilToDouble() + 4;

/// A By league row's title: the league's logo, name and its game count
/// over the row (the [_LeagueDivider] look, laid flat). Not focusable.
class _LeagueHeader extends StatelessWidget {
  const _LeagueHeader({required this.league, required this.count});
  final SportsLeague league;
  final int count;

  @override
  Widget build(BuildContext context) {
    return ExcludeFocus(
      child: Row(children: [
        SportsLogo(url: league.logoUrl, size: 24, fallback: league.shortName),
        const SizedBox(width: 8),
        Flexible(
          child: Text(league.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70)),
        ),
        const SizedBox(width: 8),
        Text('$count',
            style: const TextStyle(fontSize: 13, color: Colors.white38)),
        const SizedBox(width: 10),
        const Expanded(child: Divider(height: 1, color: Colors.white12)),
      ]),
    );
  }
}

/// Between two leagues' blocks in a game row: the league's logo and short
/// name over a thin line. Not focusable (row navigation is by game).
class _LeagueDivider extends StatelessWidget {
  const _LeagueDivider({required this.league});
  final SportsLeague league;

  @override
  Widget build(BuildContext context) {
    return ExcludeFocus(
      child: SizedBox(
        width: 64,
        height: _GameCard.height * _GameCard.scaleOf(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SportsLogo(
                url: league.logoUrl, size: 34, fallback: league.shortName),
            const SizedBox(height: 6),
            Text(league.shortName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Colors.white60)),
            const SizedBox(height: 6),
            Container(width: 2, height: 28, color: Colors.white12),
          ],
        ),
      ),
    );
  }
}

/// "See all": one row's games as a grid (user request: "multiple rows
/// instead of one row scrolling right"). Not lazy, so D-pad traversal
/// always has its neighbour built; OK returns the game to the row.
class _SectionGridScreen extends StatefulWidget {
  const _SectionGridScreen(
      {required this.title, required this.games, required this.cardFor});
  final String title;
  final List<SportsGame> games;
  final Widget Function(SportsGame, FocusNode, VoidCallback) cardFor;

  @override
  State<_SectionGridScreen> createState() => _SectionGridScreenState();
}

class _SectionGridScreenState extends State<_SectionGridScreen> {
  late final List<FocusNode> _nodes = [
    for (final _ in widget.games) FocusNode()
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _nodes.isNotEmpty) _nodes.first.requestFocus();
    });
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SportsScreenFrame(
      child: withTvThemeIfNeeded(
        context,
        (context) => Stack(
          children: [
            const Positioned.fill(child: SettingsGradientBackground()),
            Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                title: Text('${widget.title} · ${widget.games.length}'),
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final (i, g) in widget.games.indexed)
                      SizedBox(
                        width: _GameCard.widthOf(context),
                        child: widget.cardFor(
                            g, _nodes[i], () => Navigator.of(context).pop(g)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _timeLabel(DateTime utc) => TimeFormat.hm.format(utc.toLocal());

/// What a not-yet-started card shows: the start time — except golf, which
/// ESPN dates at midnight with no tee time; it reads "Oct 15 – 18" (US
/// Eastern dates, see SportsService._tournamentDay).
String _preLabel(SportsGame g) {
  final end = g.end;
  if (end == null) return _timeLabel(g.start);
  DateTime eastern(DateTime utc) => utc.subtract(const Duration(hours: 4));
  final a = eastern(g.start);
  final b = eastern(end);
  final first = DateFormat.MMMd().format(a);
  if (a.year == b.year && a.month == b.month && a.day == b.day) return first;
  return '$first – ${a.month == b.month ? DateFormat.d().format(b) : DateFormat.MMMd().format(b)}';
}

/// Golf / racing card body: the event's name, then the top three — or,
/// before it starts (or with scores hidden), the session and venue.
class _EventCardBody extends StatelessWidget {
  const _EventCardBody({required this.game, required this.hideScores});
  final SportsGame game;
  final bool hideScores;

  @override
  Widget build(BuildContext context) {
    final ev = game.event;
    final leaders =
        hideScores ? const <SportsEventEntry>[] : (ev?.leaders ?? const []);
    var details = [
      if (ev?.session != null) trSports(ev!.session!),
      if (ev?.venue != null) ev!.venue!,
    ].join(' · ');
    // Golf lists no course; the network is the next useful thing.
    if (details.isEmpty) details = game.broadcasts.take(2).join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(game.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white)),
        const SizedBox(height: 3),
        if (leaders.isEmpty)
          Text(details,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Colors.white60))
        else
          for (final e in leaders.take(3))
            _EventLeaderLine(entry: e, fontSize: 12.5, flagSize: 13),
      ],
    );
  }
}

class _EventLeaderLine extends StatelessWidget {
  const _EventLeaderLine(
      {required this.entry, required this.fontSize, required this.flagSize});
  final SportsEventEntry entry;
  final double fontSize;
  final double flagSize;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: fontSize, color: Colors.white);
    return Padding(
      padding: const EdgeInsets.only(bottom: 1),
      child: Row(
        children: [
          SizedBox(
            width: fontSize * 2.2,
            child: Text(entry.position,
                style: style.copyWith(color: Colors.white54)),
          ),
          if (entry.flagUrl != null) ...[
            CachedNetworkImage(
              imageUrl: sportsLogoUrl(entry.flagUrl, size: 64) ?? '',
              width: flagSize * 1.4,
              height: flagSize,
              fit: BoxFit.cover,
              memCacheWidth: 64,
              errorWidget: (_, __, ___) => SizedBox(width: flagSize * 1.4),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(entry.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style.copyWith(fontWeight: FontWeight.w600)),
          ),
          if (entry.value != null)
            Text(entry.value!,
                style: style.copyWith(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

/// The hero for golf / racing: league logo and the event on the left, the
/// status and channel in the middle (same as a game), the top five right.
class _EventHero extends StatelessWidget {
  const _EventHero(
      {required this.game, required this.center, required this.hideScores});
  final SportsGame game;
  final Widget center;
  final bool hideScores;

  @override
  Widget build(BuildContext context) {
    final ev = game.event;
    final leaders =
        hideScores ? const <SportsEventEntry>[] : (ev?.leaders ?? const []);
    return LayoutBuilder(builder: (context, constraints) {
      if (game.league.kind == SportsKind.fight && constraints.maxWidth < 650) {
        return SizedBox(
            height: 168,
            child: Row(children: [
              Expanded(
                  child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(game.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700)),
                  if (ev?.venue case final venue?)
                    Text(venue,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12)),
                ],
              )),
              SizedBox(width: constraints.maxWidth * 0.45, child: center),
            ]));
      }
      return SizedBox(
        height: 168,
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  SportsLogo(
                      url: game.league.logoUrl,
                      size: 92,
                      fallback: game.league.shortName),
                  const SizedBox(width: 14),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(game.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                        if (ev?.session != null)
                          Text(trSports(ev!.session!),
                              style: const TextStyle(
                                  fontSize: 15, color: Colors.white70)),
                        if (ev?.venue != null)
                          Text(ev!.venue!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 13, color: Colors.white54)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 230, child: center),
            Expanded(
              child: leaders.isEmpty
                  ? const SizedBox()
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final e in leaders.take(5))
                          _EventLeaderLine(
                              entry: e, fontSize: 15, flagSize: 15),
                      ],
                    ),
            ),
          ],
        ),
      );
    });
  }
}

/// Soft glow of the focused game's two team colours behind everything —
/// the screen takes on the matchup's identity instead of a flat panel.
/// Settings > Appearance > Show clock in Sports Trak's top row: the TV
/// home's time, same size and colour. Its own widget: the row is built
/// inside LayoutBuilders, where `context.select` asserts (CLAUDE.md §10).
class _SportsClock extends StatefulWidget {
  const _SportsClock();

  @override
  State<_SportsClock> createState() => _SportsClockState();
}

class _SportsClockState extends State<_SportsClock> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  /// One redraw per minute, on the minute.
  void _schedule() {
    final now = DateTime.now();
    _timer = Timer(
        Duration(seconds: 60 - now.second, milliseconds: -now.millisecond), () {
      if (!mounted) return;
      setState(() {});
      _schedule();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool show;
    try {
      show = context.select<AppPreferences, bool>((p) => p.showClock);
    } on ProviderNotFoundException {
      show = false;
    }
    if (!show) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 4),
      child: Text(TimeFormat.hm.format(DateTime.now()),
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(color: Colors.white70)),
    );
  }
}

class _TeamGlow extends StatelessWidget {
  const _TeamGlow({required this.game});
  final SportsGame? game;

  @override
  Widget build(BuildContext context) {
    final a = sportsTeamColor(game?.first.color) ?? Colors.transparent;
    final b = sportsTeamColor(game?.second.color) ?? Colors.transparent;
    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        // SizedBox.expand: AnimatedSwitcher lays children out loosely, so
        // a bare DecoratedBox would collapse to zero size.
        // Baked once into a small image: the two full-screen gradients cost
        // 20 ms of every frame on the Homatics (BakedBackdrop).
        child: SizedBox.expand(
          key: ValueKey('${game?.id}'),
          child: BakedBackdrop(layers: [
            BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.topRight,
                colors: [
                  a.withValues(alpha: 0.32),
                  Colors.transparent,
                  b.withValues(alpha: 0.32),
                ],
                stops: const [0, 0.5, 1],
              ),
            ),
            const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black],
                stops: [0.3, 0.85],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _LiveCount extends StatelessWidget {
  const _LiveCount({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final on = count > 0;
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? Colors.redAccent : Colors.white24,
          ),
        ),
        const SizedBox(width: 6),
        Text(tr('Live now  {count}', {'count': count}),
            style: TextStyle(
                color: on ? Colors.white : Colors.white54,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

/// Big summary of the focused game above the rows.
/// One game in Sports Mode's feed beside the big video: the fullscreen
/// player's side-panel row (logos, scores, league / status / channel).
class _FeedRow extends StatelessWidget {
  const _FeedRow({
    super.key,
    required this.game,
    required this.channel,
    required this.selected,
    required this.watching,
    required this.starred,
    required this.hideScores,
    required this.accent,
    required this.onTap,
    required this.onLongPress,
  });

  final SportsGame game;
  final Channel? channel;
  final bool selected;
  final bool watching;
  final bool starred;
  final bool hideScores;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final g = game;
    final status = switch (g.state) {
      GameState.pre => TimeFormat.hm.format(g.start.toLocal()),
      _ => trSports(g.statusText),
    };
    final showScore = !hideScores && g.state != GameState.pre && !g.isEventOnly;
    final scoreStyle = TextStyle(color: accent, fontWeight: FontWeight.w800);
    final sub = [
      g.league.shortName,
      status,
      if (channel != null) channel!.name,
    ].join('  ·  ');
    Widget team(SportsTeam t) => SizedBox(
          width: 32,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SportsLogo(
                  url: t.logoUrl,
                  size: 26,
                  fallback: t.abbreviation,
                  color: t.color),
              if (showScore)
                Text(t.score ?? '',
                    maxLines: 1,
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70)),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: InkWell(
        canRequestFocus: false,
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: selected
                ? Color.lerp(Colors.black, accent, 0.25)
                : watching
                    ? accent.withValues(alpha: .10)
                    : Colors.transparent,
            border: Border.all(
                color: selected
                    ? accent
                    : watching
                        ? accent.withValues(alpha: .5)
                        : Colors.transparent,
                width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              if (g.isEventOnly)
                SportsLogo(
                    url: g.league.logoUrl,
                    size: 30,
                    fallback: g.league.shortName)
              else ...[
                team(g.first),
                const SizedBox(width: 2),
                team(g.second),
              ],
              const SizedBox(width: 8),
              if (watching)
                Icon(Icons.play_arrow, color: accent, size: 16)
              else if (g.state == GameState.live)
                const Icon(Icons.circle, color: Colors.redAccent, size: 8),
              if (watching || g.state == GameState.live)
                const SizedBox(width: 6),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                        g.isEventOnly
                            ? TextSpan(text: g.title)
                            : TextSpan(children: [
                                if (starred) const TextSpan(text: '★ '),
                                TextSpan(text: '${g.first.abbreviation} '),
                                if (showScore) ...[
                                  TextSpan(
                                      text: g.first.score ?? '',
                                      style: scoreStyle),
                                  const TextSpan(text: '  -  '),
                                  TextSpan(
                                      text: g.second.score ?? '',
                                      style: scoreStyle),
                                ] else
                                  TextSpan(text: tr(g.joiner)),
                                TextSpan(text: ' ${g.second.abbreviation}'),
                              ]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                    Text(sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A Guide layout row: one game as a floating glass bubble (league tag,
/// both teams, a status pill and a channel pill), drawn selected by the
/// guide's single focus node, never focusable itself.
class _GuideRow extends StatelessWidget {
  const _GuideRow({
    super.key,
    required this.game,
    required this.compact,
    required this.match,
    required this.matching,
    required this.hideScores,
    required this.starred,
    required this.previewing,
    required this.selected,
    required this.checked,
    required this.onTap,
    required this.onLongPress,
  });

  final SportsGame game;
  final bool compact;
  final ChannelMatch? match;
  final bool matching;
  final bool hideScores;
  final bool starred;
  final bool previewing;
  final bool selected;
  final bool? checked;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final g = game;
    final live = g.state == GameState.live;
    final showScore = !hideScores && g.state != GameState.pre && !g.isEventOnly;

    Widget team(SportsTeam t, {required double logo}) {
      final mine = int.tryParse(t.score ?? '');
      final other = int.tryParse(
          (identical(t, g.first) ? g.second.score : g.first.score) ?? '');
      final lost = g.state == GameState.post &&
          t.score != 'W' &&
          (mine == null || other == null || mine <= other);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SportsLogo(
              url: t.logoUrl,
              size: logo,
              fallback: t.abbreviation,
              color: t.color),
          const SizedBox(width: 8),
          Flexible(
            child: Text(SportsRanks.name(g.league, t),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: lost ? Colors.white70 : Colors.white)),
          ),
        ],
      );
    }

    final matchup = g.isEventOnly
        ? Row(children: [
            SportsLogo(
                url: g.league.logoUrl, size: 22, fallback: g.league.shortName),
            const SizedBox(width: 8),
            Expanded(
              child: Text(g.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ),
          ])
        : Row(children: [
            Flexible(child: team(g.first, logo: 22)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(tr(g.joiner),
                  style: const TextStyle(fontSize: 12, color: Colors.white54)),
            ),
            Flexible(child: team(g.second, logo: 22)),
          ]);

    final score = showScore && !g.isEventOnly
        ? '${g.first.score ?? ''} - ${g.second.score ?? ''}'
        : null;
    final statusText = switch (g.state) {
      GameState.pre => _preLabel(g),
      GameState.live =>
        g.statusText.isEmpty ? tr('LIVE') : trSports(g.statusText),
      GameState.post =>
        g.statusText.isEmpty ? tr('Final') : trSports(g.statusText),
    };
    // On the selected row's bright sheen a dark pill keeps the text
    // readable (owner photo: "End of 1st" vanished on the pink row).
    final status = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: selected
            ? Colors.black.withValues(alpha: 0.45)
            : live
                ? Colors.redAccent.withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: live
                ? Colors.redAccent.withValues(alpha: 0.6)
                : selected
                    ? Colors.white24
                    : Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (live)
            Container(
              width: 7,
              height: 7,
              margin: const EdgeInsets.only(right: 6),
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: Colors.redAccent),
            )
          else if (g.state == GameState.pre)
            const Padding(
              padding: EdgeInsets.only(right: 5),
              child: Icon(Icons.schedule, size: 13, color: Colors.white54),
            ),
          // One text, so a long status shortens instead of overflowing.
          Flexible(
            child: Text.rich(
                TextSpan(children: [
                  if (score != null) ...[
                    TextSpan(
                        text: score,
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    const TextSpan(
                        text: '  ·  ', style: TextStyle(color: Colors.white38)),
                  ],
                  TextSpan(text: statusText),
                ]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: live
                        ? Colors.redAccent
                        : selected
                            ? Colors.white
                            : Colors.white70)),
          ),
        ],
      ),
    );

    final matched = match != null;
    final channelColor = selected
        ? Colors.white
        : matched
            ? scheme.primary
            : Colors.white38;
    final channelText = match?.channel.name ??
        (matching
            ? tr('Looking…')
            : SportsChannelMatcher.sharedWhyNoMatch(g)?.card ??
                tr('Pick a channel'));
    final channel = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(matched ? Icons.live_tv : Icons.add_circle_outline,
            size: 13, color: channelColor),
        const SizedBox(width: 6),
        Flexible(
          child: Text(channelText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      matched || selected ? FontWeight.w700 : FontWeight.w400,
                  color: channelColor)),
        ),
      ],
    );

    final leagueTag = Container(
      padding: const EdgeInsets.fromLTRB(4, 2, 7, 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SportsLogo(
              url: g.league.logoUrl, size: 14, fallback: g.league.shortName),
          const SizedBox(width: 5),
          Flexible(
            child: Text(g.league.shortName.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 9.5,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70)),
          ),
        ],
      ),
    );

    final badges = [
      if (starred)
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: Icon(Icons.star, size: 14, color: scheme.primary),
        ),
      if (previewing)
        Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.fromLTRB(4, 2, 7, 2),
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.play_arrow, size: 13, color: scheme.onPrimary),
              const SizedBox(width: 2),
              Text(tr('Watching').toUpperCase(),
                  style: TextStyle(
                      fontSize: 9.5,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w800,
                      color: scheme.onPrimary)),
            ],
          ),
        ),
      RecPill(game: g, small: true),
    ];

    final content = compact
        ? Row(children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [...badges, Expanded(child: matchup)]),
                  const SizedBox(height: 5),
                  Row(children: [
                    Flexible(child: status),
                    const SizedBox(width: 8),
                    Expanded(child: channel),
                  ]),
                ],
              ),
            ),
            if (checked != null) ...[
              const SizedBox(width: 8),
              _MultiviewCheck(checked: checked!),
            ],
          ])
        : Row(children: [
            ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 70, maxWidth: 110),
                child: leagueTag),
            const SizedBox(width: 12),
            ...badges,
            Expanded(flex: 5, child: matchup),
            const SizedBox(width: 12),
            Expanded(
                flex: 3,
                child: Align(alignment: Alignment.centerLeft, child: status)),
            const SizedBox(width: 10),
            Expanded(flex: 3, child: channel),
            if (checked != null) ...[
              const SizedBox(width: 8),
              _MultiviewCheck(checked: checked!),
            ],
          ]);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      child: InkWell(
        canRequestFocus: false,
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        onLongPress: onLongPress,
        child: AnimatedContainer(
          key: selected ? const ValueKey('guide-selected') : null,
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: RefinedFinish.decorate(
              context,
              BoxDecoration(
                color: selected
                    ? null
                    : previewing
                        ? scheme.primary.withValues(alpha: 0.14)
                        : Colors.white.withValues(alpha: 0.06),
                gradient: selected ? sportsFocusSheen(scheme) : null,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: selected
                        ? scheme.primary
                        : previewing
                            ? scheme.primary.withValues(alpha: 0.6)
                            : Colors.white10,
                    width: selected ? 2.5 : (previewing ? 1.5 : 1)),
                boxShadow: GlassBlur.shadows(selected
                    ? [
                        BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.35),
                            blurRadius: 12)
                      ]
                    : null),
              ),
              focused: selected),
          child: content,
        ),
      ),
    );
  }
}

/// Sports Mode's split playing hero: the game (left column, above the rows)
/// or the video with its hint (right).
enum _HeroPart { info, video }

/// The Sports Mode / hero player's video frame. Shared by the game hero and
/// a Live TV guide channel on a day without games, so a stream always sits
/// in the same player.
class _HeroVideo extends StatelessWidget {
  const _HeroVideo(
      {super.key, required this.width, required this.height, this.onTap});

  final double width;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final playingChannel = _desktopSports
        ? DesktopMiniPlayer.instance.channel.value
        : context.read<PlaybackService>().currentChannel;
    final miniController =
        _desktopSports ? DesktopMiniPlayer.instance.controller : null;
    return VideoTapLayer(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: scheme.primary, width: 2),
            borderRadius: BorderRadius.circular(6),
          ),
          child: SizedBox(
            width: width,
            height: height,
            child: playingChannel == null
                ? const SizedBox()
                : miniController != null
                    // Windows: media_kit renders the mini player's texture.
                    ? DesktopVideoWithSpinner(
                        player: miniController.player,
                        video: PlaneVideo(
                            player: miniController.player,
                            why: 'Sports Trak',
                            child: Video(
                                controller: miniController,
                                controls: NoVideoControls,
                                pauseUponEnteringBackgroundMode:
                                    mediaKitPausesInBackground)))
                    : VideoPlayerPane(
                        key: ValueKey(playingChannel.id),
                        showEpgBar: false,
                        showControls: false),
          ),
        ));
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.game,
    required this.service,
    required this.matches,
    required this.matching,
    required this.hideScores,
    required this.playing,
    this.showingOther = false,
    this.touch = false,
    this.narrow = false,
    this.onVideoTap,
    this.playingHeight,
    this.part,
  });

  /// Playing only: build just this part of the hero (null = both).
  final _HeroPart? part;

  /// Sports Mode on a TV: the playing hero's height (bigger video), sized
  /// by the screen to the room the rows leave; null = [height].
  final double? playingHeight;

  /// Touch/mouse: the playing video goes full screen when tapped.
  final VoidCallback? onVideoTap;

  /// [playing], but [game] is a card picked with OK, not the one whose
  /// stream the video shows (see `_heroPick`): its own channel is named.
  final bool showingOther;

  static const double height = 168;

  final SportsGame game;
  final SportsService service;
  final List<ChannelMatch>? matches;
  final bool matching;
  final bool hideScores;

  /// [game]'s channel is what [PlaybackService] plays: video on the left,
  /// the game compacted to the right (see [_buildPlaying]).
  final bool playing;

  /// A phone: the hint speaks of taps, not remote keys.
  final bool touch;

  /// Portrait phone: teams stacked over their names, the playing video
  /// above the game instead of beside it.
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final showScore = game.state != GameState.pre && !hideScores;
    if (playing) return _buildPlaying(context, showScore);
    if (game.isEventOnly) {
      return _EventHero(
          game: game, center: _center(context, false), hideScores: hideScores);
    }
    if (narrow) {
      return Column(mainAxisSize: MainAxisSize.min, children: [
        _narrowInfo(context, showScore),
        _stats(context),
      ]);
    }
    return SizedBox(
      height: height,
      child: Column(children: [
        Expanded(
            child: Row(children: [
          Expanded(
              child:
                  _side(context, game.first, alignEnd: false, compact: true)),
          SizedBox(width: 230, child: _center(context, showScore)),
          Expanded(
              child:
                  _side(context, game.second, alignEnd: true, compact: true)),
        ])),
        _stats(context, compact: true),
      ]),
    );
  }

  Widget _stats(BuildContext context, {bool compact = false}) =>
      SportsMatchupStats(
          game: game,
          service: service,
          hideScores: hideScores,
          compact: compact,
          showOdds: context.read<StorageService>().getSportsShowOdds());

  /// The playing hero. Rules from the platform-view bugs (CLAUDE.md §10,
  /// LiveResumeHint, PlayerControls):
  /// * the video is the same [VideoPlayerPane] the TV guide's preview box
  ///   uses, keyed by channel id, so a new stream gets a fresh platform view
  ///   (an in-place rebind kept the old channel's last frame frozen);
  /// * it is the only video of that stream on this screen (cards never show
  ///   one) and it stays mounted under a pushed fullscreen player, exactly
  ///   like that preview box — hiding/re-adding it per push raced the
  ///   platform view teardown (the old Live Island bug);
  /// * it always sits at the same place in this tree so score refreshes
  ///   don't recreate it, and nothing is drawn over it or clips it (overlays
  ///   and rounded clips on a platform view cost weak boxes a lot) — the
  ///   gold frame is a border around it.
  Widget _buildPlaying(BuildContext context, bool showScore) {
    final playingChannel = _desktopSports
        ? DesktopMiniPlayer.instance.channel.value
        : context.read<PlaybackService>().currentChannel;
    // The channel named under the score: the picked game's own match, not
    // the stream still playing.
    final channel = showingOther ? null : playingChannel;
    final heroHeight = playingHeight ?? height;
    final videoHeight = heroHeight - 8;
    // The normal VS layout, smaller, beside the video (owner: the stacked
    // version wasn't nice).
    final info = game.isEventOnly
        ? Row(
            children: [
              Expanded(
                child: Text(game.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
              ),
              SizedBox(
                  width: 190, child: _center(context, false, channel: channel)),
            ],
          )
        : Row(
            children: [
              Expanded(
                  child: _side(context, game.first,
                      alignEnd: false, compact: true)),
              SizedBox(
                  width: 190,
                  child: _center(context, showScore, channel: channel)),
              Expanded(
                  child: _side(context, game.second,
                      alignEnd: true, compact: true)),
            ],
          );

    Widget video(double w, double h) =>
        _HeroVideo(width: w, height: h, onTap: onVideoTap);
    final hint = _KeyHintText(
        showingOther
            ? touch
                ? tr('Tap: watch here  ·  Hold: pick the channel')
                : _mouseHints
                    ? tr('Click: watch here  ·  Hold: pick the channel')
                    : tr('OK: watch here  ·  Hold: pick the channel')
            : touch
                ? tr('Tap the game again: full screen  ·  Back: stop')
                : _mouseHints
                    ? tr(
                        'Click the game again or Enter: full screen  ·  Esc: stop')
                    : tr('OK: full screen  ·  ▶❚❚ or Back: stop'),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, color: Colors.white54));

    if (part == _HeroPart.video) {
      final videoHint = touch || _desktopSports || showingOther
          ? hint
          // Sports Mode: Back opens the rail, the player keeps playing.
          : _KeyHintText(tr('OK again on a game: full screen  ·  ▶❚❚: stop'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.white54));
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          video(videoHeight * 16 / 9, videoHeight),
          const SizedBox(height: 6),
          SizedBox(width: videoHeight * 16 / 9 + 8, child: videoHint),
        ],
      );
    }
    if (part == _HeroPart.info) {
      return game.isEventOnly
          ? SizedBox(
              height: 130, child: _center(context, false, channel: channel))
          : Column(mainAxisSize: MainAxisSize.min, children: [
              _narrowInfo(context, showScore, channel: channel),
              _stats(context, compact: true),
            ]);
    }
    if (narrow) {
      // Portrait phone: no room beside the video, so the game sits under it.
      return Column(
        children: [
          LayoutBuilder(builder: (context, c) {
            final w = c.maxWidth - 8;
            return video(w, w * 9 / 16);
          }),
          const SizedBox(height: 8),
          if (game.isEventOnly)
            SizedBox(
                height: 130, child: _center(context, false, channel: channel))
          else
            _narrowInfo(context, showScore, channel: channel),
          if (!game.isEventOnly) _stats(context),
          hint,
        ],
      );
    }

    return SizedBox(
      height: heroHeight,
      child: Row(
        children: [
          video(videoHeight * 16 / 9, videoHeight),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [
                Expanded(child: info),
                if (!game.isEventOnly) _stats(context, compact: true),
                hint,
                const SizedBox(height: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Portrait phone VS layout: each team's logo above its name, the time or
  /// score in a narrower middle.
  Widget _narrowInfo(BuildContext context, bool showScore, {Channel? channel}) {
    Widget side(SportsTeam t) => Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SportsLogo(
                url: t.logoUrl,
                size: 52,
                fallback: t.abbreviation,
                color: t.color),
            const SizedBox(height: 6),
            Text(SportsRanks.name(game.league, t),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
            if (t.record != null)
              Text(t.record!,
                  style: const TextStyle(fontSize: 12, color: Colors.white60)),
          ],
        );
    return SizedBox(
      height: 140,
      child: Row(
        children: [
          Expanded(child: side(game.first)),
          SizedBox(
              width: 150,
              child:
                  _center(context, showScore, channel: channel, small: true)),
          Expanded(child: side(game.second)),
        ],
      ),
    );
  }

  Widget _side(BuildContext context, SportsTeam t,
      {required bool alignEnd, bool compact = false}) {
    final logo = SportsLogo(
        url: t.logoUrl,
        size: compact ? 56 : 92,
        fallback: t.abbreviation,
        color: t.color);
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(SportsRanks.name(game.league, t),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: compact ? 19 : 26,
                fontWeight: FontWeight.w800,
                color: Colors.white)),
        if (t.record != null)
          Text(t.record!,
              style: TextStyle(
                  fontSize: compact ? 13 : 15, color: Colors.white60)),
      ],
    );
    final gap = SizedBox(width: compact ? 10 : 14);
    return Row(
      mainAxisAlignment:
          alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: alignEnd
          ? [Flexible(child: text), gap, logo]
          : [logo, gap, Flexible(child: text)],
    );
  }

  /// [channel]: what the playing hero shows (it may not be the best match).
  Widget _center(BuildContext context, bool showScore,
      {Channel? channel, bool small = false}) {
    final scheme = Theme.of(context).colorScheme;
    final best = matches?.firstOrNull;
    final channelName = channel?.name ?? best?.channel.name;
    String status;
    Color statusColor = Colors.white70;
    switch (game.state) {
      case GameState.live:
        status =
            game.statusText.isEmpty ? tr('Live') : trSports(game.statusText);
        statusColor = Colors.redAccent;
      case GameState.post:
        status =
            game.statusText.isEmpty ? tr('Final') : trSports(game.statusText);
      case GameState.pre:
        final until = game.start.difference(DateTime.now().toUtc());
        status = game.end != null
            // Golf: no tee time to count down to.
            ? DateFormat.MMMEd()
                .format(game.start.subtract(const Duration(hours: 4)))
            : until.inMinutes > 0 && until.inHours < 24
                ? tr('Starts in {p}{p2}m', {
                    'p': until.inHours > 0
                        ? tr('{h}h ', {'h': until.inHours})
                        : '',
                    'p2': until.inMinutes % 60
                  })
                : DateFormat.MMMEd().format(game.start.toLocal());
        statusColor = scheme.primary;
    }
    final ev = game.event;
    return LayoutBuilder(
        builder: (context, constraints) => FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
                width: constraints.maxWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // A fight card's name ("UFC 320: Ankalaev vs. Pereira 2") says more
                    // than "UFC".
                    Text(
                        (game.league.kind == SportsKind.fight ||
                                    game.league.kind == SportsKind.tennis) &&
                                ev != null
                            ? ev.title
                            : game.league.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12,
                            letterSpacing: 1.2,
                            color: Colors.white54)),
                    const SizedBox(height: 4),
                    if (game.isEventOnly)
                      Text(
                          game.state == GameState.pre
                              ? _preLabel(game)
                              : trSports(ev?.session ?? game.league.shortName),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: Colors.white))
                    else if (showScore)
                      Text(
                          '${game.first.score ?? '-'}  -  ${game.second.score ?? '-'}',
                          maxLines: 1,
                          style: TextStyle(
                              fontSize: small ? 28 : 38,
                              fontWeight: FontWeight.w800,
                              color: Colors.white))
                    else
                      Text(
                          game.state == GameState.pre
                              ? _timeLabel(game.start)
                              : game.joiner,
                          maxLines: 1,
                          style: TextStyle(
                              fontSize: small ? 24 : 30,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(status,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor)),
                        ),
                        RecPill(game: game, small: true),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (channelName != null)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.live_tv,
                                  size: 15, color: scheme.primary),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(channelName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: scheme.primary,
                                        fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                        ],
                      )
                    else
                      Text(
                          matching
                              ? tr('Looking for the channel…')
                              : SportsChannelMatcher.sharedWhyNoMatch(game)
                                      ?.short ??
                                  tr('No channel found — OK to pick one'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.white54)),
                  ],
                ))));
  }
}

/// A hint whose "▶❚❚" (the remote's Play/Pause key, in every language's
/// string) is drawn as plain white play / pause icons — as text, Android
/// renders ▶ as an orange emoji (owner, 2026-10-18).
class _KeyHintText extends StatelessWidget {
  const _KeyHintText(this.text, {required this.style, this.textAlign});
  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final parts = text.split('▶❚❚');
    final size = (style.fontSize ?? 12) + 2;
    final keys = WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.play_arrow, size: size, color: Colors.white),
          Text('/', style: style.copyWith(color: Colors.white)),
          Icon(Icons.pause, size: size, color: Colors.white),
        ],
      ),
    );
    return Text.rich(
      TextSpan(children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0) keys,
          TextSpan(text: parts[i]),
        ],
      ]),
      textAlign: textAlign,
      style: style,
    );
  }
}

/// Small hint under the focused game card (owner: the floating pill was too
/// big). The first-press preview and hold are spelled out. Its height is
/// always reserved in the row so focus moves don't shift the layout.
class _HoldHint extends StatelessWidget {
  const _HoldHint({required this.visible});
  final bool visible;

  static const double height = 22;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: height,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 120),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: scheme.primary.withValues(alpha: 0.6), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.touch_app, size: 11, color: scheme.primary),
                const SizedBox(width: 4),
                _KeyHintText(
                    _mouseHints
                        ? tr('Click: watch here  ·  Hold: pick the channel')
                        : !context.read<AppPreferences>().isTelevision
                            ? tr('Tap: watch here  ·  Hold: pick the channel')
                            : tr('OK: watch here  ·  Hold: pick the channel'),
                    style:
                        const TextStyle(fontSize: 10, color: Colors.white70)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The render tool (tool/team_cards_sheet_test.dart): Sports Trak's own
/// game card.
@visibleForTesting
Widget debugSportsGameCard(SportsGame game,
        {required FocusNode focusNode,
        ChannelMatch? match,
        bool starred = false,
        bool previewing = false}) =>
    _GameCard(
      focusNode: focusNode,
      game: game,
      match: match,
      matching: false,
      hideScores: false,
      starred: starred,
      previewing: previewing,
      onFocus: () {},
      onTap: () {},
      onHold: () {},
    );

class _GameCard extends StatefulWidget {
  const _GameCard({
    super.key,
    this.cardHeight = height,
    required this.focusNode,
    required this.game,
    required this.match,
    required this.matching,
    required this.hideScores,
    required this.starred,
    required this.previewing,
    required this.onFocus,
    required this.onTap,
    required this.onHold,
    this.checked,
    this.teamRow = false,
  });

  static const double width = 268;
  static const double height = 132;

  /// Settings > Sports Trak > Game card size (1.0 = Large, the original;
  /// Medium and Small fit more games for viewers sitting closer).
  static double scaleOf(BuildContext context) =>
      switch (context.read<StorageService>().getSportsCardSize()) {
        'medium' => 0.85,
        'small' => 0.72,
        _ => 1.0,
      };

  /// The card's on-screen width at the viewer's size: rows, See all and the
  /// live list space and scroll by this.
  static double widthOf(BuildContext context) => width * scaleOf(context);

  final double cardHeight;
  final FocusNode focusNode;
  final SportsGame game;
  final ChannelMatch? match;
  final bool matching;
  final bool hideScores;

  /// One of My Teams plays.
  final bool starred;

  /// Its channel is playing in the hero.
  final bool previewing;
  final VoidCallback onFocus;
  final VoidCallback onTap;
  final VoidCallback onHold;

  /// Choosing games for Multiview: checked or not; null = not choosing.
  final bool? checked;

  /// In a followed team's own row: games of several days and competitions,
  /// so the card says its day and its competition's name (+ logo).
  final bool teamRow;

  @override
  State<_GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<_GameCard> {
  bool _focused = false;

  /// The walkthrough's light round a focused colour card (TeamCardSweep).
  Widget _withSweep(bool team, Widget card) =>
      team ? TeamCardSweep(focused: _focused, radius: 16, child: card) : card;

  /// Game card size: the card is laid out at its original size and drawn
  /// smaller as one piece (text, logos, padding), so nothing inside can
  /// overflow, and its box is the scaled size the rows' math uses.
  Widget _scaled(Widget card) {
    final scale = _GameCard.scaleOf(context);
    if (scale == 1.0) return card;
    return SizedBox(
      width: _GameCard.width * scale,
      height: widget.cardHeight * scale,
      child: FittedBox(
        alignment: Alignment.topLeft,
        child: card,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final g = widget.game;
    final live = g.state == GameState.live;
    final showScore = g.state != GameState.pre && !widget.hideScores;
    // Settings > Sports Trak > Betting odds (off by default).
    final odds = g.state != GameState.post &&
            context.read<StorageService>().getSportsShowOdds()
        ? g.odds?.line
        : null;
    final day = widget.teamRow && g.state == GameState.pre
        ? sportsCardDay(g.start, DateTime.now())
        : null;
    final status = switch (g.state) {
      GameState.pre => day == null ? _preLabel(g) : '$day · ${_preLabel(g)}',
      GameState.live =>
        g.statusText.isEmpty ? tr('LIVE') : trSports(g.statusText),
      GameState.post =>
        g.statusText.isEmpty ? tr('Final') : trSports(g.statusText),
    };
    // Both teams' colours fill the card when the feed has them
    // (TeamCardColors): the time or score moves to the middle, between the
    // logos; the status line keeps only LIVE.
    final teams = TeamCardColors.of(g);
    final effects = teams != null && TeamCardSweep.enabled(context);
    final quiet = FocusLook.of(context);
    final teamMiddle = g.state == GameState.pre
        ? _timeLabel(g.start)
        : showScore
            ? '${g.first.score ?? ''} – ${g.second.score ?? ''}'
            : status;
    final teamSub = g.state != GameState.pre && showScore ? status : day;

    Widget teamLine(SportsTeam t, {required bool leading}) {
      final firstScore = int.tryParse(g.first.score ?? '');
      final secondScore = int.tryParse(g.second.score ?? '');
      final mine = int.tryParse(t.score ?? '');
      final other = identical(t, g.first) ? secondScore : firstScore;
      final winning = g.state == GameState.post &&
          (t.score == 'W' || (mine != null && other != null && mine > other));
      return Row(
        children: [
          SizedBox(
            width: 22,
            child: leading
                ? const SizedBox()
                : Text(g.joiner,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.white54)),
          ),
          SportsLogo(
              url: t.logoUrl,
              size: 30,
              fallback: t.abbreviation,
              color: t.color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(SportsRanks.name(g.league, t),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: g.state == GameState.post && !winning
                        ? Colors.white70
                        : Colors.white)),
          ),
          if (showScore)
            Text(t.score ?? '',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: winning || live ? Colors.white : Colors.white70))
          else if (t.record != null)
            Text(t.record!,
                style: const TextStyle(fontSize: 13, color: Colors.white54)),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.only(right: 12, top: 4, bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Remote OK: short = watch, hold = channel menu (key path). Mouse/touch
          // long-press opens the menu too; a plain click keeps InkWell's onTap.
          HoldToActivate(
            onTap: widget.onTap,
            onHold: widget.onHold,
            child: InkWell(
              focusNode: widget.focusNode,
              borderRadius: BorderRadius.circular(16),
              // Pointer focus and activation are one action, just like OK on
              // a remote: first press previews, next press is full screen.
              onTap: () {
                widget.focusNode.requestFocus();
                widget.onTap();
              },
              onFocusChange: (f) {
                setState(() => _focused = f);
                if (f) widget.onFocus();
              },
              child: Stack(clipBehavior: Clip.none, children: [
                AnimatedScale(
                  scale: _focused ? 1.05 : 1.0,
                  duration: const Duration(milliseconds: 140),
                  curve: Curves.easeOut,
                  child: _scaled(_withSweep(
                      teams != null,
                      Container(
                        width: _GameCard.width,
                        height: widget.cardHeight,
                        clipBehavior: Clip.antiAlias,
                        decoration: RefinedFinish.decorate(
                            context,
                            BoxDecoration(
                              // Watching: a light gold tint + thin frame (the
                              // "WATCHING" pill is the main cue; a thick frame read
                              // like the focused card, owner 2026-10-17). A colour
                              // card keeps its colours and gets a thin light edge.
                              color: teams != null || _focused
                                  ? null
                                  : widget.previewing
                                      ? scheme.primary.withValues(alpha: 0.14)
                                      : Colors.white.withValues(alpha: 0.07),
                              gradient: _focused && teams == null
                                  ? sportsFocusSheen(scheme)
                                  : null,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: _focused
                                      ? (teams != null && quiet
                                          ? FocusLook.outline
                                          : scheme.primary)
                                      : widget.previewing
                                          ? scheme.primary
                                              .withValues(alpha: 0.6)
                                          : teams != null
                                              ? Colors.white
                                                  .withValues(alpha: 0.14)
                                              : Colors.white10,
                                  // A colour card: a thin ring, a softer glow.
                                  width: _focused
                                      ? (teams != null ? 1.5 : 2.5)
                                      : (widget.previewing ? 1.5 : 1)),
                              boxShadow: GlassBlur.shadows(_focused &&
                                      (teams == null || effects)
                                  ? [
                                      BoxShadow(
                                          color: scheme.primary.withValues(
                                              alpha:
                                                  teams != null ? 0.45 : 0.35),
                                          blurRadius: teams != null ? 22 : 16)
                                    ]
                                  : null),
                            ),
                            focused: _focused),
                        child: Stack(children: [
                          if (teams != null)
                            Positioned.fill(
                                child: TeamMatchBackground(
                                    colors: teams, game: g, bands: true)),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (widget.starred)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(right: 4),
                                        child: Icon(Icons.star,
                                            size: 13, color: scheme.primary),
                                      ),
                                    if (widget.teamRow) ...[
                                      if (g.league.logoUrl.isNotEmpty)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(right: 4),
                                          child: SportsLogo(
                                              url: g.league.logoUrl, size: 14),
                                        ),
                                      Flexible(
                                        flex: 3,
                                        child: Text(g.league.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 11,
                                                color: Colors.white70)),
                                      ),
                                    ] else
                                      Text(g.league.shortName.toUpperCase(),
                                          style: const TextStyle(
                                              fontSize: 11,
                                              letterSpacing: 1,
                                              color: Colors.white54)),
                                    const SizedBox(width: 6),
                                    // The game playing in the hero (it can be another
                                    // card's details the hero shows, see _heroPick).
                                    if (widget.previewing)
                                      Container(
                                        margin: const EdgeInsets.only(right: 6),
                                        padding: const EdgeInsets.fromLTRB(
                                            4, 2, 7, 2),
                                        decoration: BoxDecoration(
                                          color: scheme.primary,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.play_arrow,
                                                size: 13,
                                                color: scheme.onPrimary),
                                            const SizedBox(width: 2),
                                            Text(tr('Watching').toUpperCase(),
                                                style: TextStyle(
                                                    fontSize: 9.5,
                                                    letterSpacing: 0.6,
                                                    fontWeight: FontWeight.w800,
                                                    color: scheme.onPrimary)),
                                          ],
                                        ),
                                      ),
                                    RecPill(game: g, small: true),
                                    // Takes the rest of the row (status right-aligned)
                                    // and shrinks a long status next to the pill.
                                    Expanded(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          if (live)
                                            Container(
                                              width: 7,
                                              height: 7,
                                              margin: const EdgeInsets.only(
                                                  right: 5),
                                              decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.redAccent),
                                            ),
                                          // A colour card: the time / score / clock
                                          // are in its middle; LIVE stays here.
                                          if (teams == null || live)
                                            Flexible(
                                              child: Text(
                                                  teams != null
                                                      ? tr('LIVE')
                                                      : status,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: live
                                                          ? Colors.redAccent
                                                          : Colors.white)),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                if (teams != null)
                                  Expanded(
                                    child: Center(
                                      child: TeamCardFace(
                                        game: g,
                                        colors: teams,
                                        middle: teamMiddle,
                                        sub: teamSub,
                                        logoSize: 50,
                                        codeSize: 11,
                                        middleSize: 23,
                                      ),
                                    ),
                                  )
                                else if (g.isEventOnly)
                                  _EventCardBody(
                                      game: g, hideScores: widget.hideScores)
                                else ...[
                                  teamLine(g.first, leading: true),
                                  const SizedBox(height: 4),
                                  teamLine(g.second, leading: false),
                                ],
                                if (teams == null) const Spacer(),
                                Row(
                                  children: [
                                    Icon(
                                        widget.match != null
                                            ? Icons.live_tv
                                            : Icons.add_circle_outline,
                                        size: 13,
                                        color: widget.match != null
                                            ? scheme.primary
                                            : Colors.white38),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        widget.match?.channel.name ??
                                            (widget.matching
                                                ? tr('Looking…')
                                                : SportsChannelMatcher
                                                            .sharedWhyNoMatch(g)
                                                        ?.card ??
                                                    tr('Pick a channel')),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: widget.match != null
                                                ? scheme.primary
                                                : Colors.white38),
                                      ),
                                    ),
                                    if (odds != null && odds.isNotEmpty)
                                      ConstrainedBox(
                                        constraints:
                                            const BoxConstraints(maxWidth: 140),
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(left: 6),
                                          child: Text(odds,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white70)),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ]),
                      ))),
                ),
                // Choosing games for Multiview: a check in the corner.
                if (widget.checked != null)
                  Positioned(
                    top: -6,
                    right: -6,
                    child: _MultiviewCheck(checked: widget.checked!),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 6),
          // A smaller card keeps its hint to the card's width (a wider hint
          // would widen the item and throw off the row's scroll math).
          if (_GameCard.scaleOf(context) < 1.0)
            SizedBox(
              width: _GameCard.widthOf(context),
              height: _HoldHint.height,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _HoldHint(visible: _focused),
              ),
            )
          else
            _HoldHint(visible: _focused),
        ],
      ),
    );
  }
}

class _MultiviewCheck extends StatelessWidget {
  const _MultiviewCheck({required this.checked});
  final bool checked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: checked ? scheme.primary : Colors.black.withValues(alpha: .7),
        border: Border.all(
            color: checked ? scheme.primary : Colors.white70, width: 2),
      ),
      child:
          checked ? Icon(Icons.check, size: 20, color: scheme.onPrimary) : null,
    );
  }
}

// =================================================================== dialogs

sealed class _GameAction {}

class _WatchAction extends _GameAction {
  _WatchAction(this.channel);
  final Channel channel;
}

class _PickAction extends _GameAction {}

/// Game stats: the stats window ([SportsGameDetailsDialog]).
class _StatsAction extends _GameAction {}

class _MultiviewAction extends _GameAction {}

class _ReminderAction extends _GameAction {
  _ReminderAction({this.edit = false});
  final bool edit;
}

class _AddSourcesAction extends _GameAction {}

class _MoreSourcesAction extends _GameAction {}

class _ForgetPickAction extends _GameAction {}

class _RecordAction extends _GameAction {
  _RecordAction(this.channel);
  final Channel channel;
}

class _StopRecordAction extends _GameAction {
  _StopRecordAction(this.entry);
  final RecordingEntry entry;
}

/// Record every game of [team] (null = stop auto-recording).
class _AutoTeamAction extends _GameAction {
  _AutoTeamAction(this.team);
  final SportsTeam? team;
}

class _HighlightsAction extends _GameAction {}

class _GameDialog extends StatelessWidget {
  const _GameDialog({
    required this.game,
    required this.matches,
    required this.matching,
    required this.hideScores,
    required this.hasPick,
    this.recording,
    this.autoTeam,
    required this.offerPlayHere,
    this.offerMultiview = false,
    this.playFullScreen = false,
  });

  final SportsGame game;
  final List<ChannelMatch> matches;
  final bool matching;
  final bool hideScores;
  final bool hasPick;

  /// First entry "Play here" (the hero mini player): some remotes have no
  /// Play/Pause key (user report, 2026-10-18), so hold OK > OK starts it.
  final bool offerPlayHere;

  /// Live list: that first entry is "Play" (full screen) — no hero there.
  final bool playFullScreen;

  /// A live game: "Play in Multiview", then check other live games.
  final bool offerMultiview;

  /// This game's recording (scheduled / running / done), null = none.
  final RecordingEntry? recording;

  /// The team whose every game is recorded, if any.
  final AutoTeam? autoTeam;

  /// Record / Stop recording / Record every <team> game (Android).
  List<Widget> _recordTiles(BuildContext context) {
    if (!RecordingService.supported) return const [];
    final rec = recording;
    final tiles = <Widget>[];
    if (rec != null &&
        (rec.state == RecState.scheduled ||
            rec.state == RecState.waiting ||
            rec.state == RecState.recording)) {
      final running = rec.state == RecState.recording;
      tiles.add(TvMenuTile(
        icon: running ? Icons.stop_circle_outlined : Icons.event_busy,
        title: running ? tr('Stop recording') : tr('Cancel recording'),
        subtitle: rec.state == RecState.waiting
            ? tr('Waiting for a channel in the guide')
            : '${rec.channelName} · ${_timeLabel(rec.startAt)}–${_timeLabel(rec.endAt)}',
        onTap: () => Navigator.of(context).pop(_StopRecordAction(rec)),
      ));
    } else if (game.state != GameState.post && matches.isNotEmpty) {
      tiles.add(TvMenuTile(
        icon: Icons.fiber_manual_record,
        title: tr('Record'),
        subtitle: game.state == GameState.live
            ? tr('{channel} · starts now',
                {'channel': matches.first.channel.name})
            : tr('{channel} · from {time}', {
                'channel': matches.first.channel.name,
                'time': _timeLabel(game.start),
              }),
        onTap: () =>
            Navigator.of(context).pop(_RecordAction(matches.first.channel)),
      ));
    }
    if (!game.isEventOnly) {
      for (final team in [game.first, game.second]) {
        final isAuto = RecordingService.instance.isAutoTeam(game, team);
        tiles.add(TvMenuTile(
          icon: isAuto ? Icons.event_repeat : Icons.repeat,
          title: isAuto
              ? tr('Stop recording every {team} game', {'team': team.shortName})
              : tr('Record every {team} game', {'team': team.shortName}),
          subtitle: isAuto
              ? tr('Recordings already made are kept')
              : autoTeam == null
                  ? tr('One team at a time, on the channel {tab} picks',
                      {'tab': AppConstants.sportsTabName})
                  : tr('Replaces {team}', {'team': autoTeam!.teamName}),
          onTap: () =>
              Navigator.of(context).pop(_AutoTeamAction(isAuto ? null : team)),
        ));
      }
    }
    return tiles;
  }

  @override
  Widget build(BuildContext context) {
    final showScore =
        game.state != GameState.pre && !hideScores && !game.isEventOnly;
    final playlistsMixed =
        matches.map((m) => m.channel.playlistId).toSet().length > 1;
    return GlassMenuDialog.custom(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SportsLogo(
                      url: game.first.logoUrl,
                      size: 44,
                      fallback: game.first.abbreviation,
                      color: game.first.color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            showScore
                                ? '${game.first.shortName} ${game.first.score ?? ''}  ${game.joiner}  ${game.second.shortName} ${game.second.score ?? ''}'
                                : game.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                        Text(
                            '${game.league.name} · ${game.state == GameState.pre ? '${DateFormat('EEE').format(game.start.toLocal())} ${_timeLabel(game.start)}' : trSports(game.statusText)}'
                            '${game.broadcasts.isEmpty ? '' : ' · ${game.broadcasts.take(3).join(', ')}'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.white60)),
                      ],
                    ),
                  ),
                  // Golf/racing: both "sides" are the league placeholder.
                  if (!game.isEventOnly) ...[
                    const SizedBox(width: 10),
                    SportsLogo(
                        url: game.second.logoUrl,
                        size: 44,
                        fallback: game.second.abbreviation,
                        color: game.second.color),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Text(
                  matches.isEmpty
                      ? (matching
                          ? tr('Still looking for channels…')
                          : SportsChannelMatcher.sharedWhyNoMatch(game)
                                  ?.reason ??
                              tr('No channel found for this game'))
                      : tr('On {matches} channel{s}', {
                          'matches': matches.length,
                          's': matches.length == 1 ? '' : 's'
                        }),
                  style: const TextStyle(
                      fontSize: 12, letterSpacing: 1, color: Colors.white54)),
              const SizedBox(height: 6),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    // A finished game's videos (owner, 2026-12-04): first,
                    // and where the remote starts.
                    if (GameHighlights.offered(game))
                      TvMenuTile(
                        autofocus: true,
                        icon: Icons.smart_display_outlined,
                        title: tr('Highlights'),
                        onTap: () =>
                            Navigator.of(context).pop(_HighlightsAction()),
                      ),
                    GameScoreAlertMenuTile(game: game),
                    GameReminderMenuTile(
                        game: game,
                        onEdit: () =>
                            Navigator.pop(context, _ReminderAction(edit: true)),
                        onTap: () => Navigator.pop(context, _ReminderAction())),
                    TvMenuTile(
                        icon: Icons.playlist_add,
                        title: tr('Add sources'),
                        onTap: () =>
                            Navigator.pop(context, _AddSourcesAction())),
                    TvMenuTile(
                        icon: Icons.list,
                        title: tr('More sources'),
                        onTap: () =>
                            Navigator.pop(context, _MoreSourcesAction())),
                    // The stats straight from the game (Kal-el23, Discord,
                    // 2026-12-05). Just above Play here (without it, the
                    // first channel or Pick the channel has the focus): the
                    // list opens scrolled to the focused row, so this one
                    // shows with it (at the top it was out of sight).
                    TvMenuTile(
                        icon: Icons.scoreboard_outlined,
                        title: tr('Game stats'),
                        onTap: () => Navigator.pop(context, _StatsAction())),
                    if (offerPlayHere && matches.isNotEmpty)
                      TvMenuTile(
                        autofocus: true,
                        icon: Icons.play_arrow,
                        title: playFullScreen ? tr('Play') : tr('Play here'),
                        subtitle: playFullScreen
                            ? tr('{channel} · full screen',
                                {'channel': matches.first.channel.name})
                            : tr('{channel} · plays at the top of {tab}', {
                                'channel': matches.first.channel.name,
                                'tab': AppConstants.sportsTabName,
                              }),
                        onTap: () => Navigator.of(context)
                            .pop(_WatchAction(matches.first.channel)),
                      ),
                    if (offerMultiview)
                      TvMenuTile(
                        icon: Icons.grid_view,
                        title: tr('Play in Multiview'),
                        subtitle:
                            tr('Check other live games to watch together'),
                        onTap: () =>
                            Navigator.of(context).pop(_MultiviewAction()),
                      ),
                    for (var i = 0; i < matches.length; i++)
                      TvMenuTile(
                        autofocus: i == 0 && !offerPlayHere,
                        titleMaxLines: 2,
                        leading: _ChannelLogo(channel: matches[i].channel),
                        title: matches[i].channel.name,
                        subtitle: [
                          // Two providers' TSN 1 look alike: name the
                          // playlist when the sources come from several
                          // (same rule as the player's "This game" tab).
                          if (playlistsMixed)
                            context
                                .read<PlaylistManager>()
                                .playlistNameFor(matches[i].channel.playlistId)
                                .trim(),
                          matches[i].detail == null ||
                                  matches[i].reason == MatchReason.name
                              ? matches[i].reason.label
                              : '${matches[i].reason.label} · ${matches[i].detail}',
                        ].where((s) => s.isNotEmpty).join(' · '),
                        // Found in a hidden group (Find games in hidden
                        // groups).
                        trailing: context
                                .read<PlaylistManager>()
                                .isInHiddenGroup(matches[i].channel)
                            ? const HiddenChannelTag()
                            : null,
                        onTap: () => Navigator.of(context)
                            .pop(_WatchAction(matches[i].channel)),
                      ),
                    TvMenuTile(
                      autofocus: matches.isEmpty,
                      icon: Icons.search,
                      title: matches.isEmpty
                          ? tr('Pick the channel')
                          : tr('Choose a different channel'),
                      subtitle: tr(
                          'Search your channels — it can be remembered for this game or team'),
                      onTap: () => Navigator.of(context).pop(_PickAction()),
                    ),
                    if (hasPick)
                      TvMenuTile(
                        icon: Icons.restart_alt,
                        title: tr('Forget my pick'),
                        subtitle: tr('Go back to the automatic match'),
                        onTap: () =>
                            Navigator.of(context).pop(_ForgetPickAction()),
                      ),
                    ..._recordTiles(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChannelLogo extends StatelessWidget {
  const _ChannelLogo({required this.channel});
  final Channel channel;

  @override
  Widget build(BuildContext context) {
    final url = channel.logoUrl;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(4),
      child: url == null || url.isEmpty
          ? const Icon(Icons.live_tv, color: Colors.white54, size: 20)
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.contain,
              memCacheWidth: 96,
              errorWidget: (_, __, ___) =>
                  const Icon(Icons.live_tv, color: Colors.white54, size: 20),
            ),
    );
  }
}

/// "Choose a different channel" for [game]: the channel search (team-name
/// chips + any word), then "Remember this channel?" (this game, a team or
/// the series), saved as the game's pick. The channel picked, null =
/// cancelled at either step. Sports Trak's game menu and the full-screen
/// player's Sources drawer (a provider naming its channels differently,
/// 2026-11-18) share it; the caller plays the channel.
Future<Channel?> pickChannelForGame(
    BuildContext context, SportsGame game, SportsChannelMatcher matcher) async {
  final storage = context.read<StorageService>();
  final channel = await Navigator.of(context).push<Channel>(
    MaterialPageRoute(
      builder: (_) => _ChannelPickerScreen(game: game, matcher: matcher),
    ),
  );
  if (channel == null || !context.mounted) return null;
  final scope = await showGlassMenu<_PickScope>(
    context: context,
    builder: (_) => _PickScopeDialog(game: game, channel: channel),
  );
  if (scope == null) return null;
  final picks = SportsChannelPicks.load(storage);
  switch (scope) {
    case _PickScope.game:
      await picks.pickForGame(game, channel.id);
    case _PickScope.first when game.league.kind != SportsKind.team:
      await picks.pickForSeries(game, channel.id);
    case _PickScope.first:
      await picks.pickForTeam(game, game.first, channel.id);
    case _PickScope.second:
      await picks.pickForTeam(game, game.second, channel.id);
  }
  return channel;
}

enum _PickScope { game, first, second }

class _PickScopeDialog extends StatelessWidget {
  const _PickScopeDialog({required this.game, required this.channel});
  final SportsGame game;
  final Channel channel;

  @override
  Widget build(BuildContext context) {
    return GlassMenuDialog(
      title: Text(tr('Remember this channel?')),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(channel.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            TvMenuTile(
              autofocus: true,
              icon: Icons.event,
              title: tr('Just this game'),
              subtitle: tr('Best for channels named after one game'),
              onTap: () => Navigator.of(context).pop(_PickScope.game),
            ),
            // Event sports: one "always" choice for the whole series (Sky
            // Sports F1, Golf Channel) — remembering a channel per golfer or
            // fighter would never come up again.
            if (game.league.kind != SportsKind.team)
              TvMenuTile(
                leading: SportsLogo(
                    url: game.league.logoUrl,
                    size: 36,
                    fallback: game.league.shortName),
                title: tr('Always for {name}', {'name': game.league.name}),
                subtitle:
                    tr('Best for a channel that carries the whole series'),
                onTap: () => Navigator.of(context).pop(_PickScope.first),
              )
            else
              for (final (scope, team) in [
                (_PickScope.first, game.first),
                (_PickScope.second, game.second),
              ])
                TvMenuTile(
                  leading: SportsLogo(
                      url: team.logoUrl,
                      size: 36,
                      fallback: team.abbreviation,
                      color: team.color),
                  title: tr('Always for the {shortName}',
                      {'shortName': team.shortName}),
                  subtitle:
                      tr('Best for a regular channel, like a regional network'),
                  onTap: () => Navigator.of(context).pop(scope),
                ),
          ],
        ),
      ),
    );
  }
}

/// Manual "which channel is this game on" search. Quick chips (team names,
/// league, networks) avoid typing — on a Fire Stick the on-screen keyboard
/// is slow and swallows Back (CLAUDE.md §10) — but a text field is there
/// for anything else.
class _ChannelPickerScreen extends StatefulWidget {
  const _ChannelPickerScreen({required this.game, required this.matcher});
  final SportsGame game;
  final SportsChannelMatcher matcher;

  @override
  State<_ChannelPickerScreen> createState() => _ChannelPickerScreenState();
}

class _ChannelPickerScreenState extends State<_ChannelPickerScreen> {
  final _controller = TextEditingController();
  late final List<FocusNode> _chipNodes;
  late final FocusNode _fieldNode = FocusNode(onKeyEvent: _onFieldKey);
  final _firstResult = FocusNode();
  late String _query;
  late final List<String> _suggestions;

  @override
  void initState() {
    super.initState();
    final g = widget.game;
    // Golf/racing have no team names: offer the series ("Formula 1", "PGA
    // Tour") and the network. Fighters go by last name on event channels.
    String lastName(SportsTeam t) =>
        t.name.split(' ').where((w) => w.length > 3).lastOrNull ?? t.name;
    _suggestions = (g.isEventOnly
            ? {
                g.league.name,
                g.league.shortName,
                ...g.broadcasts.take(4),
              }
            : g.league.kind == SportsKind.fight ||
                    g.league.kind == SportsKind.tennis
                ? {
                    lastName(g.second),
                    lastName(g.first),
                    g.league.shortName,
                    ...g.broadcasts.take(4),
                  }
                : {
                    g.first.shortName,
                    g.second.shortName,
                    // Both team codes ("TOR BOS" finds "TOR @ BOS"; GiladG2,
                    // Discord 2026-11-18).
                    if (g.first.abbreviation.trim().length >= 2 &&
                        g.second.abbreviation.trim().length >= 2)
                      '${g.first.abbreviation.trim()} '
                          '${g.second.abbreviation.trim()}',
                    g.league.shortName,
                    ...g.broadcasts.take(4),
                  })
        .toList();
    _chipNodes = [for (final _ in _suggestions) FocusNode()];
    _query = _suggestions.first == g.first.shortName
        ? g.second.shortName
        : _suggestions.first;
    _controller.text = _query;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _chipNodes[_suggestions.indexOf(_query)].requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    for (final n in _chipNodes) {
      n.dispose();
    }
    _fieldNode.dispose();
    _firstResult.dispose();
    super.dispose();
  }

  /// `EditableText` keeps the arrow keys for itself, so after Back closes the
  /// keyboard (Formuler) the D-pad had no way out of the field. The field's
  /// own node sees keys before EditableText's shortcuts do: Down -> results,
  /// Up -> suggestion chips — same idea as Add Playlist's
  /// `_handleFieldEscapeKey`.
  KeyEventResult _onFieldKey(FocusNode node, KeyEvent event) {
    if (TvTextFieldGate.isEditing(node)) return KeyEventResult.ignored;
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      if (_firstResult.context == null) return KeyEventResult.ignored;
      _firstResult.requestFocus();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      final i = _suggestions.indexOf(_query);
      _chipNodes[i < 0 ? 0 : i].requestFocus();
      return KeyEventResult.handled;
    }
    // OK = keyboard is TvTextFieldGate's job (this also reopened it on the
    // Enter Fire OS sends when Back closes its keyboard).
    return KeyEventResult.ignored;
  }

  void _setQuery(String q) {
    _controller.text = q;
    setState(() => _query = q);
  }

  /// The game above the search: both crests, the matchup and its time.
  Widget _gameHeader(BuildContext context) {
    final g = widget.game;
    final status =
        g.state == GameState.pre ? _timeLabel(g.start) : trSports(g.statusText);
    Widget crest(String? url, String? fallback) =>
        SportsLogo(url: url, size: 40, fallback: fallback);
    return Row(
      children: [
        if (g.isEventOnly)
          crest(g.league.logoUrl, g.league.shortName)
        else ...[
          crest(g.first.logoUrl, g.first.abbreviation),
          const SizedBox(width: 6),
          crest(g.second.logoUrl, g.second.abbreviation),
        ],
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(g.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700)),
              Text('${g.league.shortName}  ·  $status',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _pill(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide(color: color, width: width),
      );

  // Searched once per query: a build also runs on every frame of the
  // keyboard sliding in or out (viewInsets below), and each one scanned all
  // channel names again (owner, 2026-11-21: the page was laggy).
  String? _resultsFor;
  List<Channel> _results = const [];

  @override
  Widget build(BuildContext context) {
    if (_resultsFor != _query) {
      _resultsFor = _query;
      _results = widget.matcher.search(_query);
    }
    final results = _results;
    final epg = context.read<EpgService>();
    final playlists = context.read<PlaylistManager>();
    // Two providers' TSN 1 look alike: every row names its playlist as soon
    // as the viewer has more than one (owner, 2026-11-10).
    final namePlaylists = playlists.profiles.length > 1;
    return SportsScreenFrame(
        child: withTvThemeIfNeeded(
      context,
      (context) => SettingsScaffold(
        // A multi-pane tool: the glass panel spans the screen.
        wide: true,
        title: tr('Pick the channel'),
        body: Stack(
          children: [
            Positioned.fill(
              child: SportsBackdrop(
                  logoUrl: widget.game.league.logoUrl,
                  league: widget.game.league),
            ),
            Positioned.fill(child: _TeamGlow(game: widget.game)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hidden while the keyboard is up: chips + field +
                  // results must still fit above it.
                  if (MediaQuery.viewInsetsOf(context).bottom == 0) ...[
                    _gameHeader(context),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final (i, s) in _suggestions.indexed)
                          SportsChip(
                            focusNode: _chipNodes[i],
                            label: s,
                            selected: _query == s,
                            compact: true,
                            onFocus: () {},
                            onTap: () => _setQuery(s),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // TV: keyboard only on OK, so Down from the chips can pass
                  // the field to the results (Fire OS: the keyboard took the
                  // remote as soon as the field was focused).
                  TvTextFieldGate(
                    focusNode: _fieldNode,
                    builder: (context, readOnly) => TextField(
                      controller: _controller,
                      focusNode: _fieldNode,
                      readOnly: readOnly,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.06),
                        prefixIcon: const Icon(Icons.search, size: 20),
                        hintText: tr('Search channels'),
                        border: _pill(Colors.white24),
                        enabledBorder: _pill(Colors.white24),
                        focusedBorder:
                            _pill(Theme.of(context).colorScheme.primary, 2),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                      // Done / Fire OS Back: on to the results, never nothing.
                      onSubmitted: (_) {
                        if (_firstResult.context != null) {
                          _firstResult.requestFocus();
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    // Settings' list look: only the focused row draws its
                    // glass, idle rows nothing, on a plain outline. A glass
                    // panel (fill, gradient, shadow) under glass rows was
                    // drawn again on every frame over the page's backdrop and
                    // the live video's memory traffic (owner, 2026-11-21:
                    // "still slow", 70 ms frames).
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: GlassRowScope(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                            child: Text(
                                results.isEmpty
                                    ? tr('No channels match "{query}"',
                                        {'query': _query})
                                    : tr('{results}{p} channels', {
                                        'results': results.length,
                                        'p': results.length >= 200 ? '+' : ''
                                      }),
                                style: const TextStyle(
                                    color: Colors.white54, fontSize: 12)),
                          ),
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
                              itemCount: results.length,
                              itemBuilder: (context, i) {
                                final c = results[i];
                                final now =
                                    epg.getCurrentProgram(c.epgId)?.title;
                                final name = namePlaylists
                                    ? playlists
                                        .playlistNameFor(c.playlistId)
                                        .trim()
                                    : '';
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  child: TvMenuTile(
                                    focusNode: i == 0 ? _firstResult : null,
                                    titleMaxLines: 2,
                                    leading: _ChannelLogo(channel: c),
                                    title: c.name,
                                    subtitle: now == null
                                        ? c.group
                                        : tr('{group} · Now: {now}',
                                            {'group': c.group, 'now': now}),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (playlists.isInHiddenGroup(c)) ...[
                                          const HiddenChannelTag(),
                                          const SizedBox(width: 4),
                                        ],
                                        if (name.isNotEmpty)
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(
                                                maxWidth: 180),
                                            child: GoldTag(label: name),
                                          ),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.chevron_right,
                                            color: Colors.white54),
                                      ],
                                    ),
                                    onTap: () => Navigator.of(context).pop(c),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      )),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ));
  }
}
