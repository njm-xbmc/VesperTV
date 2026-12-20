/// Sports tab data model — provider-neutral, so a second data source (a
/// BYOK API, see dev-notes/sports-tab.md) is one more adapter producing
/// these, not a UI change. All times are UTC; convert only for display.
library;

import 'game_highlight.dart';

/// Team sports are two sides with a score. The others are "event sports":
/// ESPN lists athletes instead of teams, so they get their own parsing and
/// cards (see [SportsEventInfo]).
enum SportsKind {
  team,

  /// One multi-day tournament per event, a leaderboard of 70-150 players.
  golf,

  /// One event per race weekend; each session (qualifying, sprint, race)
  /// becomes its own card.
  racing,

  /// One event per fight card; the main event's two fighters play the part
  /// of the two teams.
  fight,

  /// One event per tournament; each main-draw singles match is its own card,
  /// the two players playing the part of the two teams (score = sets won).
  tennis,
}

/// Which side of international cricket a [SportsLeague.cricketInternational]
/// league shows.
enum CricketInternational { men, women }

class SportsLeague {
  const SportsLeague({
    required this.id,
    required this.espnPath,
    this.sportsDbId,
    required this.name,
    required this.shortName,
    required this.logoUrl,
    this.soccer = false,
    this.region,
    this.hasStandings = true,
    this.kind = SportsKind.team,
    this.seriesPhrases = const [],
    this.homeTags = const [],
    this.espnGroup,
    this.espnScoreboardGroup,
    this.cityNames = false,
    this.cricketInternational,
  });

  /// Matches between countries (Tests, ODIs, T20Is), read from ESPN's cricket
  /// scorepanel: every series on a date, each tour its own ESPN league
  /// ("India tour of New Zealand 2026/27"), so no single scoreboard has them.
  /// Kept: matches whose `class.internationalClassId` is set (0 = domestic,
  /// 1-3 = men's Test / ODI / T20I, others = women's). Null for every other
  /// league.
  final CricketInternational? cricketInternational;

  /// One team per city: event channels may name a game by the cities
  /// alone ("QMJHL 05: Cape Breton @ Quebec", owner's provider,
  /// 2026-11-09), so the channel matcher accepts the city (the team's name
  /// without its nickname) as well as the team. Never for leagues with
  /// two teams in a city (New York, Los Angeles).
  final bool cityNames;

  /// ESPN `groups=` sent on scoreboard calls only (never standings) when
  /// [espnGroup] is unset. College basketball's plain scoreboard lists only
  /// ESPN's featured games: 9 of 72 men's (2 of 45 women's) on 2026-11-06;
  /// "50" = all of Division I. College football's plain feed already lists
  /// every FBS game; hockey/volleyball/baseball list everything.
  final String? espnScoreboardGroup;

  /// ESPN conference id for a college conference league ("20" = Big Sky
  /// football, "5" = Big Sky basketball): its scoreboard and standings
  /// are the whole sport's, filtered to that conference (`groups=` /
  /// `group=`). The sport's own feed only lists ESPN's featured games, so
  /// a conference like Big Sky (FCS) almost never showed (user request,
  /// 2026-10-21).
  final String? espnGroup;

  /// Country tags of the league's own channels ("gr"): those rank first
  /// for its games, not last as foreign feeds (SportsChannelMatcher).
  final List<String> homeTags;

  final SportsKind kind;

  /// Event sports: how channels and guide titles name the series ("formula
  /// 1", "nascar", "pga tour"), lower-case (Greek: raw spellings) — the channel matcher's fallback
  /// when no channel names the event itself.
  final List<String> seriesPhrases;

  /// Golf and racing — no two sides, a leaderboard instead.
  bool get isField => kind == SportsKind.golf || kind == SportsKind.racing;

  /// Stable id stored in prefs (`nhl`, `eng.1`, ...).
  final String id;

  /// `{sport}/{league}` segment of ESPN's site API. A [sportsDbId] league
  /// is never requested from ESPN; only its `{sport}` part is read.
  final String espnPath;

  /// TheSportsDB league id — set for leagues ESPN doesn't cover; every
  /// request then goes to `services/sports_db_source.dart` instead.
  final String? sportsDbId;
  final String name;
  final String shortName;
  final String logoUrl;

  /// Soccer reads "Home vs Away" and shows a minute clock; North American
  /// leagues read "Away at Home".
  final bool soccer;

  /// Bank leagues only: the League manager's group heading (English, shown
  /// through `tr`). Null for the base leagues.
  final String? region;

  /// False for cups/tournaments ESPN has no table for — kept out of
  /// Standings instead of showing "could not be loaded".
  final bool hasStandings;

  bool get isBase => region == null;

  /// CFL's ESPN feed stopped in 2022; use the league's own scores/stats.
  bool get isCfl => id == 'cfl';

  /// The `{sport}` part of [espnPath]: "hockey", "rugby", "cricket"...
  String get sport => espnPath.split('/').first;

  /// False for cricket: ESPN has no cricket team schedule (404) and a
  /// league scoreboard takes no date range, so a team's season can't be
  /// loaded: no My Teams follow, no Schedule calendar.
  bool get hasTeamSchedules => sport != 'cricket';

  /// PDC darts: tournament days, not matches (see the bank entry).
  bool get isDarts => sport == 'darts';

  /// TheSportsDB gives this league's events no session time (00:00 UTC):
  /// shown as a date-only card on that day, never the evening before.
  bool get dateOnlyAtMidnight => isDarts || id == 'boxing.bkfc';

  /// Reads "Home vs Away" like soccer (rugby and cricket list the home
  /// side first, and so does British hockey); North American leagues read
  /// "Away at Home".
  bool get homeFirst =>
      soccer ||
      const {'rugby', 'rugby-league', 'cricket'}.contains(sport) ||
      id == 'hockey.eihl';
}

/// The base leagues — always available in the League manager, in the
/// default order. Extra leagues come from [kSportsLeagueBank].
const List<SportsLeague> kSportsLeagues = [
  SportsLeague(
      id: 'nhl',
      espnPath: 'hockey/nhl',
      name: 'NHL',
      shortName: 'NHL',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/leagues/500/nhl.png'),
  SportsLeague(
      id: 'nfl',
      espnPath: 'football/nfl',
      name: 'NFL',
      shortName: 'NFL',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/leagues/500/nfl.png'),
  SportsLeague(
      id: 'cfl',
      espnPath: 'football/cfl',
      name: 'CFL',
      shortName: 'CFL',
      logoUrl: 'https://cflscoreboard.cfl.ca/favicon.png',
      homeTags: ['ca']),
  SportsLeague(
      id: 'nba',
      espnPath: 'basketball/nba',
      name: 'NBA',
      shortName: 'NBA',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/leagues/500/nba.png'),
  SportsLeague(
      id: 'mlb',
      espnPath: 'baseball/mlb',
      name: 'MLB',
      shortName: 'MLB',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/leagues/500/mlb.png'),
  SportsLeague(
      id: 'college-football',
      espnPath: 'football/college-football',
      name: 'College Football',
      shortName: 'NCAAF',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-football-college.png'),
  SportsLeague(
      id: 'wnba',
      espnPath: 'basketball/wnba',
      name: 'WNBA',
      shortName: 'WNBA',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/leagues/500/wnba.png'),
  SportsLeague(
      id: 'usa.1',
      espnPath: 'soccer/usa.1',
      name: 'MLS',
      shortName: 'MLS',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/19.png',
      soccer: true),
  SportsLeague(
      id: 'eng.1',
      espnPath: 'soccer/eng.1',
      name: 'Premier League',
      shortName: 'EPL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/23.png',
      soccer: true),
  SportsLeague(
      id: 'uefa.champions',
      espnPath: 'soccer/uefa.champions',
      name: 'Champions League',
      shortName: 'UCL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2.png',
      soccer: true),
  SportsLeague(
      id: 'esp.1',
      espnPath: 'soccer/esp.1',
      name: 'LaLiga',
      shortName: 'LaLiga',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/15.png',
      soccer: true),
  SportsLeague(
      id: 'ger.1',
      espnPath: 'soccer/ger.1',
      name: 'Bundesliga',
      shortName: 'BUN',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/10.png',
      soccer: true),
  SportsLeague(
      id: 'ita.1',
      espnPath: 'soccer/ita.1',
      name: 'Serie A',
      shortName: 'SA',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/12.png',
      soccer: true),
  SportsLeague(
      id: 'fra.1',
      espnPath: 'soccer/fra.1',
      name: 'Ligue 1',
      shortName: 'L1',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/9.png',
      soccer: true),
];

/// Shown until the user picks their own set in Edit leagues.
const List<String> kDefaultSportsLeagueIds = [
  'nhl',
  'nfl',
  'cfl',
  'nba',
  'mlb',
  'eng.1',
  'uefa.champions',
];

/// Extra leagues the user can add in the League manager (and remove again,
/// which sends them back here). The initial ESPN entries were checked against
/// scoreboard (+ standings for team sports) on 2026-10-14 (see
/// dev-notes/sports-tab.md); later soccer additions and provider limits are in
/// dev-notes/soccer-league-expansion.md. Golf, fighting and motorsport are event
/// sports ([SportsKind]); of those only motorsport has standings (the drivers' /
/// constructors' championship). ESPN's UFC rankings are frozen around 2021
/// and golf's points race lists 600 unsorted athlete links — both left out.
const List<SportsLeague> kSportsLeagueBank = [
  SportsLeague(
      id: 'golf.pga',
      espnPath: 'golf/pga',
      name: 'PGA Tour',
      shortName: 'PGA',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/leagues/500/pgatour.png',
      region: 'Golf',
      hasStandings: false,
      kind: SportsKind.golf,
      seriesPhrases: ['pga tour', 'golf channel']),
  SportsLeague(
      id: 'golf.lpga',
      espnPath: 'golf/lpga',
      name: 'LPGA Tour',
      shortName: 'LPGA',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/leagues/500/lpga.png',
      region: 'Golf',
      hasStandings: false,
      kind: SportsKind.golf,
      seriesPhrases: ['lpga', 'golf channel']),
  SportsLeague(
      id: 'golf.eur',
      espnPath: 'golf/eur',
      name: 'DP World Tour',
      shortName: 'DPWT',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/i/espn/teamlogos/500/european_tour.png',
      region: 'Golf',
      hasStandings: false,
      kind: SportsKind.golf,
      seriesPhrases: ['dp world tour', 'golf channel']),
  SportsLeague(
      id: 'golf.liv',
      espnPath: 'golf/liv',
      name: 'LIV Golf',
      shortName: 'LIV',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/leagues/500/livgolf.png',
      region: 'Golf',
      hasStandings: false,
      kind: SportsKind.golf,
      seriesPhrases: ['liv golf', 'golf channel']),
  SportsLeague(
      id: 'mma.ufc',
      espnPath: 'mma/ufc',
      name: 'UFC',
      shortName: 'UFC',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/leagues/500/ufc.png',
      region: 'Fighting',
      hasStandings: false,
      kind: SportsKind.fight,
      seriesPhrases: ['ufc']),
  SportsLeague(
      id: 'mma.pfl',
      espnPath: 'mma/pfl',
      name: 'PFL',
      shortName: 'PFL',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/leagues/500/pfl.png',
      region: 'Fighting',
      hasStandings: false,
      kind: SportsKind.fight,
      seriesPhrases: ['pfl']),
  SportsLeague(
      id: 'boxing',
      espnPath: 'boxing/boxing',
      sportsDbId: '4445',
      name: 'Boxing',
      shortName: 'BOXING',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/j14hx41784791003.png',
      region: 'Fighting',
      hasStandings: false,
      kind: SportsKind.fight,
      seriesPhrases: ['boxing']),
  // Bare Knuckle Fighting Championship (owner, 2026-12-01: "Add bkfc in the
  // leagues"). ESPN has none; TheSportsDB's "BKFC" (4567, "Bare Knuckle
  // Boxing") lists every card with no start time (midnight UTC): a
  // date-only card like the PDC's ([SportsLeague.dateOnlyAtMidnight]).
  SportsLeague(
      id: 'boxing.bkfc',
      espnPath: 'boxing/bkfc',
      sportsDbId: '4567',
      name: 'BKFC',
      shortName: 'BKFC',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/7pngwh1564344078.png',
      region: 'Fighting',
      hasStandings: false,
      kind: SportsKind.fight,
      seriesPhrases: ['bkfc', 'bare knuckle']),
  SportsLeague(
      id: 'wrestling.wwe',
      espnPath: 'wrestling/wwe',
      sportsDbId: '4444',
      name: 'WWE',
      shortName: 'WWE',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/ywtxyv1453504109.png',
      region: 'Fighting',
      hasStandings: false,
      kind: SportsKind.fight,
      seriesPhrases: ['wwe']),
  SportsLeague(
      id: 'wrestling.aew',
      espnPath: 'wrestling/aew',
      sportsDbId: '4563',
      name: 'AEW',
      shortName: 'AEW',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/zb3zn01708517335.png',
      region: 'Fighting',
      hasStandings: false,
      kind: SportsKind.fight,
      seriesPhrases: ['aew']),
  SportsLeague(
      id: 'racing.f1',
      espnPath: 'racing/f1',
      name: 'Formula 1',
      shortName: 'F1',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/leagues/500/f1.png',
      region: 'Motorsport',
      hasStandings: true,
      kind: SportsKind.racing,
      seriesPhrases: ['formula 1', 'formula one', 'sky sports f1']),
  SportsLeague(
      id: 'racing.nascar-premier',
      espnPath: 'racing/nascar-premier',
      name: 'NASCAR Cup Series',
      shortName: 'NASCAR',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/redesign/assets/img/icons/ESPN-icon-NASCAR.png',
      region: 'Motorsport',
      hasStandings: true,
      kind: SportsKind.racing,
      seriesPhrases: ['nascar cup', 'nascar']),
  SportsLeague(
      id: 'racing.irl',
      espnPath: 'racing/irl',
      name: 'IndyCar',
      shortName: 'INDYCAR',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/i/espn/teamlogos/500/indycar_series.png',
      region: 'Motorsport',
      hasStandings: true,
      kind: SportsKind.racing,
      seriesPhrases: ['indycar']),
  SportsLeague(
      id: 'tennis.atp',
      espnPath: 'tennis/atp',
      name: 'ATP Tour',
      shortName: 'ATP',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/redesign/assets/img/icons/ESPN-icon-tennis.png',
      region: 'Tennis',
      hasStandings: false,
      kind: SportsKind.tennis,
      seriesPhrases: ['atp', 'tennis channel', 'tennis']),
  SportsLeague(
      id: 'tennis.wta',
      espnPath: 'tennis/wta',
      name: 'WTA Tour',
      shortName: 'WTA',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/redesign/assets/img/icons/ESPN-icon-tennis.png',
      region: 'Tennis',
      hasStandings: false,
      kind: SportsKind.tennis,
      seriesPhrases: ['wta', 'tennis channel', 'tennis']),
  SportsLeague(
      id: 'usa.ncaa.m.1',
      espnPath: 'soccer/usa.ncaa.m.1',
      name: "NCAA Men's Soccer",
      shortName: 'NCAAMS',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/redesign/assets/img/icons/sports-soccer-solid.png',
      region: 'Americas',
      soccer: true),
  SportsLeague(
      id: 'usa.ncaa.w.1',
      espnPath: 'soccer/usa.ncaa.w.1',
      name: "NCAA Women's Soccer",
      shortName: 'NCAAWS',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/redesign/assets/img/icons/sports-soccer-solid.png',
      region: 'Americas',
      soccer: true),
  SportsLeague(
      id: 'ger.2',
      espnPath: 'soccer/ger.2',
      name: '2. Bundesliga',
      shortName: 'BUN2',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/97.png',
      region: 'Germany',
      soccer: true),
  SportsLeague(
      id: 'eng.2',
      espnPath: 'soccer/eng.2',
      name: 'EFL Championship',
      shortName: 'EFL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/24.png',
      region: 'England',
      soccer: true),
  SportsLeague(
      id: 'eng.3',
      espnPath: 'soccer/eng.3',
      name: 'EFL League One',
      shortName: 'EFL1',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/25.png',
      region: 'England',
      soccer: true),
  SportsLeague(
      id: 'eng.4',
      espnPath: 'soccer/eng.4',
      name: 'EFL League Two',
      shortName: 'EFL2',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/26.png',
      region: 'England',
      soccer: true),
  SportsLeague(
      id: 'eng.5',
      espnPath: 'soccer/eng.5',
      name: 'National League',
      shortName: 'NAT LGE',
      logoUrl: '',
      region: 'England',
      soccer: true),
  SportsLeague(
      id: 'esp.2',
      espnPath: 'soccer/esp.2',
      name: 'LALIGA 2',
      shortName: 'LALIGA2',
      logoUrl: 'http://a.espncdn.com/i/leaguelogos/soccer/500/107.png',
      region: 'Spain',
      soccer: true),
  // Spanish federation groups: TheSportsDB, checked 2026-11-04.
  SportsLeague(
      id: 'esp.3.1',
      espnPath: 'soccer/esp.3.1',
      sportsDbId: '5086',
      homeTags: ['es'],
      name: 'Primera Federación (Group 1)',
      shortName: '1RFEF G1',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/bnkh2y1689803190.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.3.2',
      espnPath: 'soccer/esp.3.2',
      sportsDbId: '5088',
      homeTags: ['es'],
      name: 'Primera Federación (Group 2)',
      shortName: '1RFEF G2',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/pseiy91689803230.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.4.1',
      espnPath: 'soccer/esp.4.1',
      sportsDbId: '5087',
      homeTags: ['es'],
      name: 'Segunda Federación (Group 1)',
      shortName: '2RFEF G1',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/7hgkcr1689804228.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.4.2',
      espnPath: 'soccer/esp.4.2',
      sportsDbId: '5089',
      homeTags: ['es'],
      name: 'Segunda Federación (Group 2)',
      shortName: '2RFEF G2',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/2d0pgi1689804233.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.4.3',
      espnPath: 'soccer/esp.4.3',
      sportsDbId: '5090',
      homeTags: ['es'],
      name: 'Segunda Federación (Group 3)',
      shortName: '2RFEF G3',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/bhav7f1689804239.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.4.4',
      espnPath: 'soccer/esp.4.4',
      sportsDbId: '5091',
      homeTags: ['es'],
      name: 'Segunda Federación (Group 4)',
      shortName: '2RFEF G4',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/hzl3601689804245.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.4.5',
      espnPath: 'soccer/esp.4.5',
      sportsDbId: '5092',
      homeTags: ['es'],
      name: 'Segunda Federación (Group 5)',
      shortName: '2RFEF G5',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/ushxxf1689804250.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.1',
      espnPath: 'soccer/esp.5.1',
      sportsDbId: '5538',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 1)',
      shortName: '3RFEF G1',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/wc70fv1735915594.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.2',
      espnPath: 'soccer/esp.5.2',
      sportsDbId: '5539',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 2)',
      shortName: '3RFEF G2',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/hfblqs1735916034.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.3',
      espnPath: 'soccer/esp.5.3',
      sportsDbId: '5540',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 3)',
      shortName: '3RFEF G3',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/v45ir61735917052.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.4',
      espnPath: 'soccer/esp.5.4',
      sportsDbId: '5541',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 4)',
      shortName: '3RFEF G4',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/r35jgo1735917693.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.5',
      espnPath: 'soccer/esp.5.5',
      sportsDbId: '5542',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 5)',
      shortName: '3RFEF G5',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/ykql4g1735918078.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.6',
      espnPath: 'soccer/esp.5.6',
      sportsDbId: '5543',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 6)',
      shortName: '3RFEF G6',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/y52wn81735918718.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.7',
      espnPath: 'soccer/esp.5.7',
      sportsDbId: '5544',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 7)',
      shortName: '3RFEF G7',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/bvvgps1735919293.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.8',
      espnPath: 'soccer/esp.5.8',
      sportsDbId: '5545',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 8)',
      shortName: '3RFEF G8',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/ij9mb01735919692.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.9',
      espnPath: 'soccer/esp.5.9',
      sportsDbId: '5546',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 9)',
      shortName: '3RFEF G9',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/qbzkul1735920629.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.10',
      espnPath: 'soccer/esp.5.10',
      sportsDbId: '5547',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 10)',
      shortName: '3RFEF G10',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/3lvp0z1735922316.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.11',
      espnPath: 'soccer/esp.5.11',
      sportsDbId: '5548',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 11)',
      shortName: '3RFEF G11',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/59jb781735922834.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.12',
      espnPath: 'soccer/esp.5.12',
      sportsDbId: '5549',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 12)',
      shortName: '3RFEF G12',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/7dlq8p1735923150.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.13',
      espnPath: 'soccer/esp.5.13',
      sportsDbId: '5550',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 13)',
      shortName: '3RFEF G13',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/olsh461735923475.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.14',
      espnPath: 'soccer/esp.5.14',
      sportsDbId: '5551',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 14)',
      shortName: '3RFEF G14',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/k23gyr1735923988.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.15',
      espnPath: 'soccer/esp.5.15',
      sportsDbId: '5552',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 15)',
      shortName: '3RFEF G15',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/epkzlm1735924518.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.16',
      espnPath: 'soccer/esp.5.16',
      sportsDbId: '5553',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 16)',
      shortName: '3RFEF G16',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/xzvjrk1735925534.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.17',
      espnPath: 'soccer/esp.5.17',
      sportsDbId: '5554',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 17)',
      shortName: '3RFEF G17',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/zoenwp1735943116.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'esp.5.18',
      espnPath: 'soccer/esp.5.18',
      sportsDbId: '5555',
      homeTags: ['es'],
      name: 'Tercera Federación (Group 18)',
      shortName: '3RFEF G18',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/r4o5j81735943458.png',
      region: 'Spain',
      soccer: true),
  SportsLeague(
      id: 'ita.2',
      espnPath: 'soccer/ita.2',
      name: 'Serie B',
      shortName: 'SB',
      logoUrl: 'http://a.espncdn.com/i/leaguelogos/soccer/500/99.png',
      region: 'Italy',
      soccer: true),
  SportsLeague(
      id: 'fra.2',
      espnPath: 'soccer/fra.2',
      name: 'Ligue 2',
      shortName: 'L2',
      logoUrl: 'http://a.espncdn.com/i/leaguelogos/soccer/500/96.png',
      region: 'France',
      soccer: true),
  SportsLeague(
      id: 'ned.1',
      espnPath: 'soccer/ned.1',
      name: 'Eredivisie',
      shortName: 'ERE',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/11.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'por.1',
      espnPath: 'soccer/por.1',
      name: 'Primeira Liga',
      shortName: 'LIGA PT',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/14.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'tur.1',
      espnPath: 'soccer/tur.1',
      name: 'Turkish Super Lig',
      shortName: 'SÜPER LIG',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/18.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'sco.1',
      espnPath: 'soccer/sco.1',
      name: 'Scottish Premiership',
      shortName: 'SPFL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/45.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'bel.1',
      espnPath: 'soccer/bel.1',
      name: 'Belgian Pro League',
      shortName: 'JPL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/6.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'aut.1',
      espnPath: 'soccer/aut.1',
      name: 'Austrian Bundesliga',
      shortName: 'AUT',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/5.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'gre.1',
      espnPath: 'soccer/gre.1',
      homeTags: ['gr'],
      name: 'Greek Super League',
      shortName: 'GRE',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/98.png',
      region: 'Europe',
      soccer: true),
  // Discord request (Jacek, 2026-11-18: more European domestic leagues):
  // checked on ESPN's scoreboard that day.
  SportsLeague(
      id: 'sui.1',
      espnPath: 'soccer/sui.1',
      homeTags: ['ch'],
      name: 'Swiss Super League',
      shortName: 'SUI',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/17.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'ned.2',
      espnPath: 'soccer/ned.2',
      homeTags: ['nl'],
      name: 'Eerste Divisie',
      shortName: 'NED 2',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/105.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'irl.1',
      espnPath: 'soccer/irl.1',
      homeTags: ['ie'],
      name: 'League of Ireland Premier Division',
      shortName: 'IRL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/116.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'rus.1',
      espnPath: 'soccer/rus.1',
      name: 'Russian Premier League',
      shortName: 'RPL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/106.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'den.1',
      espnPath: 'soccer/den.1',
      name: 'Danish Superliga',
      shortName: 'DEN',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/i/teamlogos/soccer/500/default-team-logo-500.png&w=100&h=100',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'nor.1',
      espnPath: 'soccer/nor.1',
      name: 'Norwegian Eliteserien',
      shortName: 'NOR',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/i/teamlogos/soccer/500/default-team-logo-500.png&w=100&h=100',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'swe.1',
      espnPath: 'soccer/swe.1',
      name: 'Swedish Allsvenskan',
      shortName: 'ALLSV',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/16.png',
      region: 'Europe',
      soccer: true),
  // Not on ESPN at all: TheSportsDB (Jacek, Discord 2026-11-18: Wisła
  // Kraków plays in I liga). Fixtures checked that day.
  SportsLeague(
      id: 'pol.1',
      espnPath: 'soccer/pol.1',
      homeTags: ['pl'],
      sportsDbId: '4422',
      name: 'Ekstraklasa',
      shortName: 'EKS',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/l3jovw1516960585.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'pol.2',
      espnPath: 'soccer/pol.2',
      homeTags: ['pl'],
      sportsDbId: '4661',
      name: 'Polish I liga',
      shortName: 'I LIGA',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/kf2y521760289353.png',
      region: 'Europe',
      soccer: true),
  // Not on ESPN (its rou.1 stopped updating in 2025): TheSportsDB instead,
  // checked 2026-10-20 (see [SportsLeague.sportsDbId]).
  SportsLeague(
      id: 'rou.1',
      espnPath: 'soccer/rou.1',
      homeTags: ['ro'],
      sportsDbId: '4691',
      name: 'Romanian Liga I',
      shortName: 'LIGA 1',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/x9ordh1662657856.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'rou.2',
      espnPath: 'soccer/rou.2',
      homeTags: ['ro'],
      sportsDbId: '4665',
      name: 'Romanian Liga II',
      shortName: 'LIGA 2',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/m7b7xt1580764061.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'cro.1',
      espnPath: 'soccer/cro.1',
      homeTags: ['hr'],
      sportsDbId: '4629',
      name: 'Croatian HNL',
      shortName: 'HNL',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/bgo85e1781975278.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'srb.1',
      espnPath: 'soccer/srb.1',
      homeTags: ['rs'],
      sportsDbId: '4671',
      name: 'Serbian SuperLiga',
      shortName: 'SSL',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/lu8cvs1578940052.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'bul.1',
      espnPath: 'soccer/bul.1',
      homeTags: ['bg'],
      sportsDbId: '4626',
      name: 'Bulgarian First League',
      shortName: 'EFBET',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/nujbma1730047938.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'gre.2',
      espnPath: 'soccer/gre.2',
      sportsDbId: '4640',
      homeTags: ['gr'],
      name: 'Greek Super League 2',
      shortName: 'SL2',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/kosnhq1698212674.png',
      region: 'Europe',
      soccer: true),
  SportsLeague(
      id: 'mex.1',
      espnPath: 'soccer/mex.1',
      name: 'Liga MX',
      shortName: 'LIGA MX',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/22.png',
      region: 'Americas',
      soccer: true),
  // Honduras on ESPN (checked 2026-12-07: scoreboard and a 12-team table).
  SportsLeague(
      id: 'hon.1',
      espnPath: 'soccer/hon.1',
      homeTags: ['hn'],
      name: 'Honduran Liga Nacional',
      shortName: 'HON',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2247.png',
      region: 'Americas',
      soccer: true),
  SportsLeague(
      id: 'per.1',
      espnPath: 'soccer/per.1',
      homeTags: ['pe'],
      name: 'Peruvian Liga 1',
      shortName: 'PER L1',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/1813.png',
      region: 'Americas',
      soccer: true),
  // Chile on ESPN (checked 2026-11-02: league with standings, Copa Chile,
  // Supercopa).
  SportsLeague(
      id: 'chi.1',
      espnPath: 'soccer/chi.1',
      homeTags: ['cl'],
      name: 'Chilean Primera División',
      shortName: 'CHI',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/86.png',
      region: 'Americas',
      soccer: true),
  SportsLeague(
      id: 'chi.2',
      espnPath: 'soccer/chi.2',
      sportsDbId: '4899',
      homeTags: ['cl'],
      name: 'Chilean Primera B',
      shortName: 'CHI B',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/t1vndf1738858796.png',
      region: 'Americas',
      soccer: true),
  SportsLeague(
      id: 'chi.copa_chi',
      espnPath: 'soccer/chi.copa_chi',
      homeTags: ['cl'],
      name: 'Copa Chile',
      shortName: 'COPA CHI',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2331.png',
      region: 'Americas',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'chi.super_cup',
      espnPath: 'soccer/chi.super_cup',
      homeTags: ['cl'],
      name: 'Chilean Supercopa',
      shortName: 'SUPERCOPA',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/86.png',
      region: 'Americas',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'arg.1',
      espnPath: 'soccer/arg.1',
      name: 'Liga Profesional (ARG)',
      shortName: 'LPF',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/1.png',
      region: 'Americas',
      soccer: true),
  SportsLeague(
      id: 'bra.1',
      espnPath: 'soccer/bra.1',
      homeTags: ['br'],
      name: 'Brasileirão Série A',
      shortName: 'BRA',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/85.png',
      region: 'Americas',
      soccer: true),
  // Brazil, checked 2026-12-14: ESPN has Série B (table), Copa do Brasil (no
  // table) and Copa do Nordeste (group tables); Campeonato Baiano is only on
  // TheSportsDB. No bare "serie b" phrase: Italy has a Serie B too.
  SportsLeague(
      id: 'bra.2',
      espnPath: 'soccer/bra.2',
      homeTags: ['br'],
      seriesPhrases: ['brasileirao serie b', 'brasileiro serie b'],
      name: 'Brasileirão Série B',
      shortName: 'BRA B',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2299.png',
      region: 'Americas',
      soccer: true),
  SportsLeague(
      id: 'bra.copa_do_brazil',
      espnPath: 'soccer/bra.copa_do_brazil',
      homeTags: ['br'],
      seriesPhrases: ['copa do brasil'],
      name: 'Copa do Brasil',
      shortName: 'COPA BR',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/528.png',
      region: 'Americas',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'bra.copa_do_nordeste',
      espnPath: 'soccer/bra.copa_do_nordeste',
      homeTags: ['br'],
      seriesPhrases: ['copa do nordeste'],
      name: 'Copa do Nordeste',
      shortName: 'NORDESTE',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/su831d1795670062.png',
      region: 'Americas',
      soccer: true),
  SportsLeague(
      id: 'bra.camp.baiano',
      espnPath: 'soccer/bra.camp.baiano',
      sportsDbId: '5684',
      homeTags: ['br'],
      seriesPhrases: ['campeonato baiano', 'baianao'],
      name: 'Campeonato Baiano',
      shortName: 'BAIANO',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/ehk7hw1756631450.png',
      region: 'Americas',
      soccer: true),
  SportsLeague(
      id: 'jpn.1',
      espnPath: 'soccer/jpn.1',
      name: 'J1 League',
      shortName: 'J1',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2199.png',
      region: 'World',
      soccer: true),
  SportsLeague(
      id: 'chn.1',
      espnPath: 'soccer/chn.1',
      name: 'Chinese Super League',
      shortName: 'CSL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2350.png',
      region: 'World',
      soccer: true),
  SportsLeague(
      id: 'aus.1',
      espnPath: 'soccer/aus.1',
      name: 'A-League Men',
      shortName: 'A-LEAGUE',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/1308.png',
      region: 'World',
      soccer: true),
  SportsLeague(
      id: 'ind.1',
      espnPath: 'soccer/ind.1',
      name: 'Indian Super League',
      shortName: 'ISL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2334.png',
      region: 'World',
      soccer: true),
  SportsLeague(
      id: 'rsa.1',
      espnPath: 'soccer/rsa.1',
      name: 'South African Premiership',
      shortName: 'RSA',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/i/teamlogos/soccer/500/default-team-logo-500.png&w=100&h=100',
      region: 'World',
      soccer: true),
  SportsLeague(
      id: 'uefa.europa',
      espnPath: 'soccer/uefa.europa',
      name: 'UEFA Europa League',
      shortName: 'UEL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2310.png',
      region: 'Cups',
      soccer: true),
  SportsLeague(
      id: 'uefa.europa.conf',
      espnPath: 'soccer/uefa.europa.conf',
      name: 'UEFA Conference League',
      shortName: 'UECL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/20296.png',
      region: 'Cups',
      soccer: true),
  SportsLeague(
      id: 'uefa.champions_qual',
      espnPath: 'soccer/uefa.champions_qual',
      name: 'UEFA Champions League Qualifying',
      shortName: 'UCL Q',
      logoUrl: '',
      region: 'Cups',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'uefa.super_cup',
      espnPath: 'soccer/uefa.super_cup',
      name: 'UEFA Super Cup',
      shortName: 'SUPER CUP',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/1272.png',
      region: 'Cups',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'uefa.euro',
      espnPath: 'soccer/uefa.euro',
      name: 'UEFA EURO',
      shortName: 'EURO',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/74.png',
      region: 'Cups',
      soccer: true),
  SportsLeague(
      id: 'uefa.nations',
      espnPath: 'soccer/uefa.nations',
      name: 'UEFA Nations League',
      shortName: 'UNL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2395.png',
      region: 'Cups',
      soccer: true),
  SportsLeague(
      id: 'uefa.youth',
      espnPath: 'soccer/uefa.youth',
      sportsDbId: '5417',
      name: 'UEFA Youth League',
      shortName: 'UYL',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/fz8b671705073849.png',
      region: 'Cups',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'eng.fa',
      espnPath: 'soccer/eng.fa',
      name: 'English FA Cup',
      shortName: 'FA CUP',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/40.png',
      region: 'England',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'eng.league_cup',
      espnPath: 'soccer/eng.league_cup',
      name: 'Carabao Cup',
      shortName: 'EFL CUP',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/41.png',
      region: 'England',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'eng.charity',
      espnPath: 'soccer/eng.charity',
      name: 'FA Community Shield',
      shortName: 'COMM SHIELD',
      logoUrl: '',
      region: 'England',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'eng.trophy',
      espnPath: 'soccer/eng.trophy',
      name: 'EFL Trophy',
      shortName: 'EFL TROPHY',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/42.png',
      region: 'England',
      soccer: true),
  SportsLeague(
      id: 'ger.dfb_pokal',
      espnPath: 'soccer/ger.dfb_pokal',
      name: 'DFB-Pokal',
      shortName: 'POKAL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2061.png',
      region: 'Germany',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'esp.copa_del_rey',
      espnPath: 'soccer/esp.copa_del_rey',
      name: 'Spanish Copa del Rey',
      shortName: 'COPA',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/80.png',
      region: 'Spain',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'ita.coppa_italia',
      espnPath: 'soccer/ita.coppa_italia',
      name: 'Coppa Italia',
      shortName: 'COPPA',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2192.png',
      region: 'Italy',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'esp.super_cup',
      espnPath: 'soccer/esp.super_cup',
      name: 'Spanish Supercopa',
      shortName: 'SUPERCOPA',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/431.png',
      region: 'Spain',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'ita.super_cup',
      espnPath: 'soccer/ita.super_cup',
      name: 'Italian Supercoppa',
      shortName: 'SUPERCOPPA',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/i/teamlogos/soccer/500/default-team-logo-500.png&w=100&h=100',
      region: 'Italy',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'fra.coupe_de_france',
      espnPath: 'soccer/fra.coupe_de_france',
      name: 'Coupe de France',
      shortName: 'CDF',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/182.png',
      region: 'France',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'fifa.world',
      espnPath: 'soccer/fifa.world',
      name: 'FIFA World Cup',
      shortName: 'WORLD CUP',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/4.png',
      region: 'Cups',
      soccer: true),
  SportsLeague(
      id: 'fifa.wwc',
      espnPath: 'soccer/fifa.wwc',
      name: "FIFA Women's World Cup",
      shortName: 'WWC',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/60.png',
      region: 'Cups',
      soccer: true),
  SportsLeague(
      id: 'fifa.worldq.concacaf',
      espnPath: 'soccer/fifa.worldq.concacaf',
      name: 'World Cup Qualifying (Concacaf)',
      shortName: 'WCQ',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/64.png',
      region: 'Cups',
      soccer: true),
  SportsLeague(
      id: 'afc.champions',
      espnPath: 'soccer/afc.champions',
      name: 'AFC Champions League Elite',
      shortName: 'ACL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2200.png',
      region: 'World',
      soccer: true),
  SportsLeague(
      id: 'caf.champions',
      espnPath: 'soccer/caf.champions',
      name: 'CAF Champions League',
      shortName: 'CAF CL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2391.png',
      region: 'World',
      soccer: true),
  SportsLeague(
      id: 'afc.asian.cup',
      espnPath: 'soccer/afc.asian.cup',
      name: 'AFC Asian Cup',
      shortName: 'ASIAN CUP',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/i/leaguelogos/soccer/500/2243.png',
      region: 'World',
      soccer: true),
  SportsLeague(
      id: 'caf.nations',
      espnPath: 'soccer/caf.nations',
      name: 'Africa Cup of Nations',
      shortName: 'AFCON',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/76.png',
      region: 'World',
      soccer: true),
  SportsLeague(
      id: 'concacaf.champions',
      espnPath: 'soccer/concacaf.champions',
      name: 'Concacaf Champions Cup',
      shortName: 'CCC',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2298.png',
      region: 'Americas',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'concacaf.gold',
      espnPath: 'soccer/concacaf.gold',
      name: 'Concacaf Gold Cup',
      shortName: 'GOLD CUP',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/59.png',
      region: 'Americas',
      soccer: true),
  SportsLeague(
      id: 'conmebol.libertadores',
      espnPath: 'soccer/conmebol.libertadores',
      name: 'CONMEBOL Libertadores',
      shortName: 'LIBERTADORES',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/58.png',
      region: 'Americas',
      soccer: true),
  SportsLeague(
      id: 'usa.open',
      espnPath: 'soccer/usa.open',
      name: 'U.S. Open Cup',
      shortName: 'US OPEN CUP',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/69.png',
      region: 'Americas',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'eng.w.1',
      espnPath: 'soccer/eng.w.1',
      name: "Women's Super League",
      shortName: 'WSL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2314.png',
      region: 'Women',
      soccer: true),
  SportsLeague(
      id: 'eng.w.league_cup',
      espnPath: 'soccer/eng.w.league_cup',
      name: "Women's League Cup (England)",
      shortName: 'WSL CUP',
      logoUrl: '',
      region: 'Women',
      soccer: true),
  SportsLeague(
      id: 'ita.w.1',
      espnPath: 'soccer/ita.w.1',
      sportsDbId: '5205',
      homeTags: ['it'],
      name: 'Serie A Women',
      shortName: 'SA WOMEN',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/4jzsvd1755765302.png',
      region: 'Women',
      soccer: true),
  SportsLeague(
      id: 'esp.w.1',
      espnPath: 'soccer/esp.w.1',
      name: 'Liga F',
      shortName: 'LIGA F',
      logoUrl: '',
      region: 'Women',
      soccer: true),
  SportsLeague(
      id: 'fra.w.1',
      espnPath: 'soccer/fra.w.1',
      name: 'Première Ligue (women)',
      shortName: 'D1F',
      logoUrl: '',
      region: 'Women',
      soccer: true),
  SportsLeague(
      id: 'usa.nwsl',
      espnPath: 'soccer/usa.nwsl',
      name: 'NWSL',
      shortName: 'NWSL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2323.png',
      region: 'Women',
      soccer: true),
  SportsLeague(
      id: 'uefa.wchampions',
      espnPath: 'soccer/uefa.wchampions',
      name: "UEFA Women's Champions League",
      shortName: 'UWCL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2408.png',
      region: 'Women',
      soccer: true),
  SportsLeague(
      id: 'uefa.w.europa',
      espnPath: 'soccer/uefa.w.europa',
      name: "UEFA Women's Europa Cup",
      shortName: 'UWEC',
      logoUrl: '',
      region: 'Women',
      soccer: true,
      hasStandings: false),
  SportsLeague(
      id: 'uefa.weuro',
      espnPath: 'soccer/uefa.weuro',
      name: "UEFA Women's European Championship",
      shortName: 'W EURO',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2381.png',
      region: 'Women',
      soccer: true),
  // Not on ESPN (its euroleague feed is empty): TheSportsDB, 2026-10-20.
  SportsLeague(
      id: 'basketball.euroleague',
      espnPath: 'basketball/euroleague',
      sportsDbId: '4546',
      name: 'EuroLeague',
      shortName: 'EL',
      // Greek guides name the competition but spell the clubs in Greek.
      // Greek spellings stay raw: the guide query is a plain LIKE (accents
      // and Greek case aren't folded); matching normalizes them.
      seriesPhrases: ['euroleague', 'Ευρωλίγκα', 'Ευρωλιγκα', 'ΕΥΡΩΛΙΓΚΑ'],
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/7xjtuy1554397263.png',
      region: 'Basketball',
      // TheSportsDB's free key has no basketball tables (empty reply).
      hasStandings: false),
  // Discord request (Black1914), 2026-11-11: EuroCup and the Basketball
  // Champions League, same TheSportsDB path as EuroLeague (ids checked
  // against lookupleague.php). Series phrases are the full names only: a
  // bare "champions league" would pull in the football competition.
  SportsLeague(
      id: 'basketball.eurocup',
      espnPath: 'basketball/eurocup',
      sportsDbId: '4547',
      name: 'EuroCup Basketball',
      shortName: 'EC',
      // Greek spellings stay raw (see EuroLeague above); unverified against
      // a real Greek guide.
      seriesPhrases: ['eurocup', 'Γιουρόκαπ', 'Γιουροκάπ', 'ΓΙΟΥΡΟΚΑΠ'],
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/w54nor1554757326.png',
      region: 'Basketball',
      // TheSportsDB's free key has no basketball tables.
      hasStandings: false),
  SportsLeague(
      id: 'basketball.bcl',
      espnPath: 'basketball/bcl',
      sportsDbId: '4548',
      name: 'Basketball Champions League',
      shortName: 'BCL',
      seriesPhrases: [
        'basketball champions league',
        'champions league basketball'
      ],
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/6dfp5j1576751638.png',
      region: 'Basketball',
      // TheSportsDB's free key has no basketball tables.
      hasStandings: false),
  SportsLeague(
      id: 'basketball.gre.1',
      espnPath: 'basketball/gre.1',
      sportsDbId: '4452',
      homeTags: ['gr'],
      name: 'Greek Basket League',
      shortName: 'GBL',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/z39ouv1667032625.png',
      region: 'Basketball',
      // TheSportsDB's free key has no basketball tables (empty reply).
      hasStandings: false),
  SportsLeague(
      id: 'basketball.mex.lnbp',
      espnPath: 'basketball/mex.lnbp',
      sportsDbId: '5119',
      homeTags: ['mx'],
      name: 'Mexican LNBP',
      shortName: 'LNBP',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/4ik2mh1782888850.png',
      region: 'Basketball',
      // TheSportsDB's free key has no basketball tables.
      hasStandings: false),
  SportsLeague(
      id: 'basketball.mens-college-basketball',
      espnPath: 'basketball/mens-college-basketball',
      name: "NCAA Men's Basketball",
      shortName: 'NCAAM',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-basketball.png',
      region: 'Basketball',
      espnScoreboardGroup: '50'),
  SportsLeague(
      id: 'basketball.womens-college-basketball',
      espnPath: 'basketball/womens-college-basketball',
      name: "NCAA Women's Basketball",
      shortName: 'NCAAW',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-basketball.png',
      region: 'Basketball',
      espnScoreboardGroup: '50'),
  SportsLeague(
      id: 'baseball.college-baseball',
      espnPath: 'baseball/college-baseball',
      name: 'NCAA Baseball',
      shortName: 'CBASE',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/redesign/assets/img/icons/ESPN-icon-baseball.png',
      region: 'Baseball'),
  // Mexico, not on ESPN: TheSportsDB (checked 2026-11-02). LMB plays the
  // summer, the Pacific league (LMP) the winter.
  SportsLeague(
      id: 'baseball.mex.lmb',
      espnPath: 'baseball/mex.lmb',
      sportsDbId: '5064',
      homeTags: ['mx'],
      name: 'Liga Mexicana de Béisbol',
      shortName: 'LMB',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/ri85ae1778742910.png',
      region: 'Baseball',
      hasStandings: false),
  SportsLeague(
      id: 'baseball.mex.lmp',
      espnPath: 'baseball/mex.lmp',
      sportsDbId: '5109',
      homeTags: ['mx'],
      name: 'Liga Mexicana del Pacífico',
      shortName: 'LMP',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/vefg091641808224.png',
      region: 'Baseball',
      hasStandings: false),
  SportsLeague(
      id: 'hockey.mens-college-hockey',
      espnPath: 'hockey/mens-college-hockey',
      name: "NCAA Men's Ice Hockey",
      shortName: 'NCAAH',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-hockey.png',
      region: 'Hockey'),
  SportsLeague(
      id: 'hockey.womens-college-hockey',
      espnPath: 'hockey/womens-college-hockey',
      name: "NCAA Women's Hockey",
      shortName: 'CWHOC',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-hockey.png',
      region: 'Hockey'),
  // Not on ESPN (hockey/ahl and hockey/echl have no events endpoint):
  // TheSportsDB, checked 2026-10-21. Weekly rounds of ~30 games, so a
  // capped day loads its round. No tables on the free key (empty reply).
  SportsLeague(
      id: 'hockey.ahl',
      espnPath: 'hockey/ahl',
      sportsDbId: '4738',
      name: 'American Hockey League',
      shortName: 'AHL',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/bm25ej1582197507.png',
      region: 'Hockey',
      hasStandings: false),
  SportsLeague(
      id: 'hockey.echl',
      espnPath: 'hockey/echl',
      sportsDbId: '4916',
      name: 'ECHL',
      shortName: 'ECHL',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/im9a7w1783325344.png',
      region: 'Hockey',
      hasStandings: false),
  // QMJHL / LHJMQ (owner request, 2026-11-09): not on ESPN either.
  // TheSportsDB 5161, checked 2026-11-09: weekly rounds of ~19 games (a
  // capped day loads its round), finals as FT / AOT, no table on the free
  // key. Teams show by nickname (sportsDbTeamShortName) so French guide
  // titles ("Remparts de Québec") match the English feed names.
  SportsLeague(
      id: 'hockey.qmjhl',
      espnPath: 'hockey/qmjhl',
      sportsDbId: '5161',
      name: 'QMJHL / LHJMQ',
      shortName: 'QMJHL',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/8jqk3a1786013896.png',
      region: 'Hockey',
      hasStandings: false,
      homeTags: ['ca'],
      cityNames: true),
  // Elite Ice Hockey League, UK (a user via the owner, 2026-12-02). Not on
  // ESPN; TheSportsDB 4381 ("UK Elite Ice Hockey League"), checked
  // 2026-12-02: fixtures with face-off times, results as FT, no table on
  // the free key. British listings name the home side first.
  SportsLeague(
      id: 'hockey.eihl',
      espnPath: 'hockey/eihl',
      sportsDbId: '4381',
      name: 'Elite Ice Hockey League',
      shortName: 'EIHL',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/b3ohv51743268423.png',
      region: 'Hockey',
      hasStandings: false,
      seriesPhrases: ['elite league', 'eihl']),
  SportsLeague(
      id: 'australian-football.afl',
      espnPath: 'australian-football/afl',
      name: 'AFL',
      shortName: 'AFL',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/leagues/500/afl.png',
      region: 'Other'),
  SportsLeague(
      id: 'rugby.270557',
      espnPath: 'rugby/270557',
      name: 'United Rugby Championship',
      shortName: 'URC',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/redesign/assets/img/icons/ESPN-icon-rugby.png',
      region: 'Other'),
  SportsLeague(
      id: 'rugby.164205',
      espnPath: 'rugby/164205',
      name: 'Rugby World Cup',
      shortName: 'RWC',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/redesign/assets/img/icons/ESPN-icon-rugby.png',
      region: 'Other'),
  SportsLeague(
      id: 'volleyball.womens-college-volleyball',
      espnPath: 'volleyball/womens-college-volleyball',
      name: "NCAA Women's Volleyball",
      shortName: 'NCAA WVB',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/redesign/assets/img/icons/sports-volleyball-solid.png',
      region: 'Other'),
  SportsLeague(
      id: 'college-football.big-sky',
      espnPath: 'football/college-football',
      espnGroup: '20',
      name: 'Big Sky Football',
      shortName: 'BSKY',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/ncaa_conf/500/20.png',
      region: 'College'),
  SportsLeague(
      id: 'mens-college-basketball.big-sky',
      espnPath: 'basketball/mens-college-basketball',
      espnGroup: '5',
      name: 'Big Sky Basketball',
      shortName: 'BSKY',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/ncaa_conf/500/20.png',
      region: 'College'),
  // Rugby (ESPN, checked 2026-11-01: scoreboards + tables; ESPN has no
  // per-competition rugby logos, so the generic rugby icon). Cricket is
  // ESPN too since 2026-11-19 (it was TheSportsDB: runs only, 3 games a
  // day, no tables): `cricket/{ESPN league id}`, the same id every season,
  // live scores + tables; ESPN has no cricket team schedules
  // ([SportsLeague.hasTeamSchedules]). PDC darts comes from TheSportsDB:
  // one card per tournament day, no matches or scores, and usually no
  // start time (a date-only card).
  SportsLeague(
      id: 'rugby.six-nations',
      espnPath: 'rugby/180659',
      name: 'Six Nations',
      shortName: '6N',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-rugby.png',
      region: 'Rugby'),
  SportsLeague(
      id: 'rugby.championship',
      espnPath: 'rugby/244293',
      name: 'The Rugby Championship',
      shortName: 'TRC',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-rugby.png',
      region: 'Rugby',
      hasStandings: false),
  SportsLeague(
      id: 'rugby.world-cup',
      espnPath: 'rugby/164205',
      name: 'Rugby World Cup',
      shortName: 'RWC',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-rugby.png',
      region: 'Rugby'),
  SportsLeague(
      id: 'rugby.tests',
      espnPath: 'rugby/289234',
      name: 'Rugby Test Matches',
      shortName: 'TESTS',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-rugby.png',
      region: 'Rugby',
      hasStandings: false),
  SportsLeague(
      id: 'rugby.prem',
      espnPath: 'rugby/267979',
      name: 'Premiership Rugby',
      shortName: 'PREM',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-rugby.png',
      region: 'Rugby'),
  SportsLeague(
      id: 'rugby.urc',
      espnPath: 'rugby/270557',
      name: 'United Rugby Championship',
      shortName: 'URC',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-rugby.png',
      region: 'Rugby'),
  SportsLeague(
      id: 'rugby.top14',
      espnPath: 'rugby/270559',
      name: 'Top 14',
      shortName: 'TOP14',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-rugby.png',
      region: 'Rugby',
      homeTags: ['fr']),
  SportsLeague(
      id: 'rugby.champions-cup',
      espnPath: 'rugby/271937',
      name: 'Champions Cup',
      shortName: 'ECC',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-rugby.png',
      region: 'Rugby'),
  SportsLeague(
      id: 'rugby.super-rugby',
      espnPath: 'rugby/242041',
      name: 'Super Rugby Pacific',
      shortName: 'SRP',
      logoUrl:
          'https://a.espncdn.com/redesign/assets/img/icons/ESPN-icon-rugby.png',
      region: 'Rugby'),
  SportsLeague(
      id: 'rugby-league.nrl',
      espnPath: 'rugby-league/3',
      name: 'NRL',
      shortName: 'NRL',
      logoUrl: 'https://a.espncdn.com/i/teamlogos/leagues/500/nrl.png',
      region: 'Rugby'),
  // English rugby league (a user via the owner, 2026-12-01: "English RFL
  // ... Super League and Championship leagues, games and teams"). ESPN's
  // rugby league is the NRL only; TheSportsDB 4415 / 4589 have fixtures and
  // results with kick-off times, no table on the free key (empty reply, like
  // basketball). A season's fixtures show once the RFL publishes them.
  // "Super League" alone also names football leagues (Greek, Swiss,
  // Chinese): the guide fallback says "rugby league".
  SportsLeague(
      id: 'rugby-league.superleague',
      espnPath: 'rugby-league/superleague',
      sportsDbId: '4415',
      name: 'Super League',
      shortName: 'SL',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/gp2sfv1641835011.png',
      region: 'Rugby',
      hasStandings: false,
      seriesPhrases: ['rugby league']),
  SportsLeague(
      id: 'rugby-league.championship',
      espnPath: 'rugby-league/championship',
      sportsDbId: '4589',
      name: 'RFL Championship',
      shortName: 'RFL',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/t5nqmu1765970321.png',
      region: 'Rugby',
      hasStandings: false,
      seriesPhrases: ['rugby league']),
  // Matches between countries come from ESPN's cricket scorepanel (all
  // series of a date; see [SportsLeague.cricketInternational]). The path is
  // only read for its sport.
  SportsLeague(
      id: 'cricket.international',
      espnPath: 'cricket/international',
      name: 'International Cricket',
      shortName: 'INTL',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/redesign/assets/img/icons/ESPN-icon-cricket.png',
      region: 'Cricket',
      hasStandings: false,
      cricketInternational: CricketInternational.men),
  SportsLeague(
      id: 'cricket.international-women',
      espnPath: 'cricket/international-women',
      name: "Women's International Cricket",
      shortName: 'INTL W',
      logoUrl:
          'https://a.espncdn.com/combiner/i?img=/redesign/assets/img/icons/ESPN-icon-cricket.png',
      region: 'Cricket',
      hasStandings: false,
      cricketInternational: CricketInternational.women),
  SportsLeague(
      id: 'cricket.ipl',
      espnPath: 'cricket/8048',
      name: 'Indian Premier League',
      shortName: 'IPL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/cricket/500/8048.png',
      region: 'Cricket'),
  SportsLeague(
      id: 'cricket.bbl',
      espnPath: 'cricket/8044',
      name: 'Big Bash League',
      shortName: 'BBL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/cricket/500/8044.png',
      region: 'Cricket'),
  SportsLeague(
      id: 'cricket.psl',
      espnPath: 'cricket/8679',
      name: 'Pakistan Super League',
      shortName: 'PSL',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/4xo0kt1709121687.png',
      region: 'Cricket'),
  SportsLeague(
      id: 'cricket.sa20',
      espnPath: 'cricket/21275',
      name: 'SA20',
      shortName: 'SA20',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/aakvuk1734183412.png',
      region: 'Cricket'),
  SportsLeague(
      id: 'cricket.cpl',
      espnPath: 'cricket/8623',
      name: 'Caribbean Premier League',
      shortName: 'CPL',
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/cricket/500/8623.png',
      region: 'Cricket'),
  SportsLeague(
      id: 'cricket.t20-blast',
      espnPath: 'cricket/8053',
      name: 'T20 Blast',
      shortName: 'BLAST',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/m1lsns1649766933.png',
      region: 'Cricket'),
  SportsLeague(
      id: 'darts.pdc',
      espnPath: 'darts/pdc',
      sportsDbId: '4554',
      name: 'PDC Darts',
      shortName: 'PDC',
      logoUrl:
          'https://r2.thesportsdb.com/images/media/league/badge/isf07m1555602216.png',
      region: 'Darts',
      hasStandings: false,
      kind: SportsKind.fight,
      seriesPhrases: ['pdc', 'darts']),
];

/// Bank group headings, in display order.
const List<String> kSportsLeagueRegions = [
  'England',
  'Spain',
  'Germany',
  'Italy',
  'France',
  'Europe',
  'Cups',
  'Americas',
  'World',
  'Women',
  'Basketball',
  'College',
  'Hockey',
  'Baseball',
  'Rugby',
  'Cricket',
  'Golf',
  'Tennis',
  'Fighting',
  'Darts',
  'Motorsport',
  'Other',
];

SportsLeague? sportsLeagueById(String id) {
  for (final l in kSportsLeagues) {
    if (l.id == id) return l;
  }
  for (final l in kSportsLeagueBank) {
    if (l.id == id) return l;
  }
  return null;
}

/// ESPN serves original logos up to 500 px (~100 KB each); its own resizer
/// returns a ~8 KB version — what a weak TV box should download and decode.
String? sportsLogoUrl(String? url, {int size = 96}) {
  if (url == null || url.isEmpty) return null;
  // TheSportsDB's `/tiny` is 100 px (~13 KB); the original is 500+ px.
  if (url.startsWith('https://r2.thesportsdb.com/') && url.endsWith('.png')) {
    return '$url/tiny';
  }
  const host = 'https://a.espncdn.com/';
  if (!url.startsWith(host) || url.contains('/combiner/')) return url;
  final path = url.substring(host.length - 1);
  return '${host}combiner/i?img=$path&w=$size&h=$size';
}

/// ESPN's dark-background variant of a team/league logo (`/500-dark/`) —
/// navy or black logos (Capitals, Nets, Raiders) vanish on the app's black
/// theme otherwise. Not every team has one (404) — callers fall back to the
/// original. Null when the URL isn't an ESPN `/500/` logo.
String? sportsDarkLogoUrl(String? url) {
  if (url == null) return null;
  for (final segment in const ['/500/scoreboard/', '/500/']) {
    if (url.contains(segment)) return url.replaceFirst(segment, '/500-dark/');
  }
  return null;
}

enum GameState { pre, live, post }

class SportsTeam {
  const SportsTeam({
    required this.id,
    required this.name,
    required this.shortName,
    required this.abbreviation,
    this.logoUrl,
    this.color,
    this.altColor,
    this.record,
    this.score,
    this.pollRank,
  });

  final String id;

  /// College poll rank on the scoreboard (ESPN `curatedRank`, AP / CFP);
  /// null = unranked or not college.
  final int? pollRank;

  /// Full name ("Detroit Red Wings").
  final String name;

  /// Nickname ("Red Wings"; soccer: "Bremen").
  final String shortName;
  final String abbreviation;
  final String? logoUrl;

  /// Hex without `#`, e.g. `e30526`.
  final String? color;

  /// The team's second colour (ESPN `alternateColor`), hex without `#`:
  /// the colour card takes it when both teams' colours look alike
  /// (TeamCardColors).
  final String? altColor;

  /// "1-3-1" (W-L-OTL / W-D-L).
  final String? record;
  final String? score;
}

class SportsGame {
  const SportsGame({
    required this.id,
    required this.league,
    required this.start,
    required this.state,
    required this.statusText,
    required this.home,
    required this.away,
    this.broadcasts = const [],
    this.event,
    this.end,
    this.leaders = const [],
    this.situation,
    this.odds,
    this.lastDay,
  });

  /// Multi-day cricket (Tests) still being played: the last scheduled day.
  /// The match shows on every local day from [start] to here (a five-day
  /// Test is one ESPN event). Not [end]: that makes a card read like golf
  /// and a recording run until it.
  final DateTime? lastDay;

  /// Betting lines from the scoreboard (ESPN lists one sportsbook's), only
  /// before / during a game. Shown only with Settings > Sports Trak >
  /// Betting odds on.
  final SportsOdds? odds;

  /// The scoreboard's top performers (in-game once it starts), at most one
  /// per stat — the live list's fantasy line. Team sports only.
  final List<SportsLeader> leaders;

  /// Football: down & distance / red zone; baseball: count, outs, bases.
  final SportsSituation? situation;

  final String id;
  final SportsLeague league;
  final DateTime start;

  /// Golf only: the tournament's last day (ESPN's US-Eastern midnight). The
  /// event shows on every day from [start] to here.
  final DateTime? end;

  /// Event sports only (golf / racing / fight): what the card shows instead
  /// of two teams. For golf and racing [home]/[away] are placeholders named
  /// after the event; for a fight card they're the main event's fighters.
  final SportsEventInfo? event;
  final GameState state;

  /// Provider's short status ("End of 2nd", "73'", "Final", "7:00 PM").
  final String statusText;
  final SportsTeam home;
  final SportsTeam away;

  /// TV networks the provider lists ("ESPN", "TNT", "MSGB").
  final List<String> broadcasts;

  /// The two sides in on-screen order (see [SportsLeague.soccer]).
  /// Fights read "A vs B" in the order ESPN bills them, like soccer.
  bool get _homeFirst => league.homeFirst || league.kind != SportsKind.team;
  SportsTeam get first => _homeFirst ? home : away;
  SportsTeam get second => _homeFirst ? away : home;
  String get joiner => _homeFirst ? 'vs' : 'at';

  /// Show-level combat events have no announced two-fighter matchup.
  bool get isEventOnly =>
      league.isField ||
      (league.kind == SportsKind.fight &&
          (home.name.isEmpty || away.name.isEmpty));

  String get title => isEventOnly
      ? (event?.title ?? first.name)
      : '${first.shortName} $joiner ${second.shortName}';
}

/// One game's betting lines as ESPN's scoreboard gives them (American odds
/// as text: "-115", "+215"). Display only: the app never links to or
/// places a bet.
class SportsOdds {
  const SportsOdds({
    this.provider,
    this.details,
    this.total,
    this.homeMoneyline,
    this.awayMoneyline,
    this.drawMoneyline,
    this.homeSpread,
    this.awaySpread,
    this.homeSpreadOdds,
    this.awaySpreadOdds,
    this.overOdds,
    this.underOdds,
  });

  /// The sportsbook ESPN quotes ("DraftKings").
  final String? provider;

  /// The favourite and its line ("BOS -14.5", "VGK -115").
  final String? details;

  /// Over/under ("234.5").
  final String? total;
  final String? homeMoneyline;
  final String? awayMoneyline;

  /// Soccer: the draw.
  final String? drawMoneyline;
  final String? homeSpread;
  final String? awaySpread;
  final String? homeSpreadOdds;
  final String? awaySpreadOdds;
  final String? overOdds;
  final String? underOdds;

  /// The card's one line: "BOS -14.5 · O/U 234.5".
  String get line => [
        if (details != null) details!,
        if (total != null) 'O/U $total',
      ].join(' · ');

  bool get isEmpty =>
      line.isEmpty && homeMoneyline == null && awayMoneyline == null;
}

/// A stat leader from the scoreboard ("PASS  G. Stockton  181 YDS, 1 TD").
class SportsLeader {
  const SportsLeader({
    required this.stat,
    required this.name,
    required this.value,
    this.teamId,
    this.position,
  });

  /// ESPN's short label ("PASS", "G", "Pts", "HR").
  final String stat;

  /// "G. Stockton".
  final String name;

  /// Game line ("11/18, 181 YDS, 1 TD") or a bare number ("29").
  final String value;
  final String? teamId;

  /// "QB", "C".
  final String? position;
}

/// Live game state beyond the clock.
class SportsSituation {
  const SportsSituation({
    this.text,
    this.possessionTeamId,
    this.redZone = false,
    this.lastPlay,
  });

  /// "3rd & 8 at AUB 28" / "2 out · 1st, 3rd".
  final String? text;
  final String? possessionTeamId;
  final bool redZone;
  final String? lastPlay;
}

/// The game-detail pop-up's data (ESPN `summary`), see
/// [SportsService.gameSummary].
class SportsGameSummary {
  const SportsGameSummary({
    this.teamStats = const [],
    this.players = const {},
    this.leaders = const {},
    this.injuries = const {},
    this.goals = const [],
    this.scoringPlays = const [],
    this.tables = const [],
    this.videos = const [],
  });

  /// ESPN's videos of the game (`espnHighlight`): Sports Trak > a finished
  /// game > Highlights.
  final List<GameHighlight> videos;

  /// Side by side: (label, away value, home value).
  final List<(String, String, String)> teamStats;

  /// Box score per team id: a few columns of the top players per category.
  final Map<String, List<SportsPlayerGroup>> players;

  /// Per team id, ESPN's leader categories ("Passing Yards" → line).
  final Map<String, List<SportsLeader>> leaders;

  /// Per team id: "T. Badie RB · Questionable (Thumb)".
  final Map<String, List<SportsInjury>> injuries;

  /// Every goal, in order (soccer and hockey) — the box score only lists a
  /// few players per position, so it can't say who scored.
  final List<SportsGoal> goals;

  /// Football touchdowns and field goals, in order, for the goals alert only:
  /// [SportsGoal.scorer] is the card text ("TD: Josh Jacobs"), [SportsGoal.period]
  /// "Q2"/"OT", [SportsGoal.score] the score after the play (with its kick).
  final List<SportsGoal> scoringPlays;

  /// The standings groups that hold either team.
  final List<SportsSummaryTable> tables;

  bool get isEmpty =>
      teamStats.isEmpty &&
      players.isEmpty &&
      leaders.isEmpty &&
      goals.isEmpty &&
      tables.isEmpty;
}

class SportsPlayerGroup {
  const SportsPlayerGroup(
      {required this.title, required this.labels, required this.rows});

  /// "passing", "forwards", "batting" — translated at the display site.
  final String title;
  final List<String> labels;

  /// (short name, values in [labels] order).
  final List<(String, List<String>)> rows;
}

class SportsInjury {
  const SportsInjury(
      {required this.name, required this.status, this.position, this.detail});
  final String name;
  final String status;
  final String? position;
  final String? detail;
}

class SportsGoal {
  const SportsGoal(
      {required this.minute,
      required this.scorer,
      this.teamId,
      this.penalty = false,
      this.period,
      this.assists = const [],
      this.score});
  final String minute;
  final String scorer;
  final String? teamId;
  final bool penalty;

  /// Hockey: "1st", "2nd", "OT" ([minute] is then the period clock).
  final String? period;

  /// Hockey: the assisting players' short names.
  final List<String> assists;

  /// The score right after this goal, away-home ("0-3").
  final String? score;
}

class SportsSummaryTable {
  const SportsSummaryTable(
      {required this.title, required this.labels, required this.rows});

  /// "Metropolitan Division".
  final String title;
  final List<String> labels;

  /// (team id, team name, values in [labels] order).
  final List<(String, String, List<String>)> rows;
}

/// One line of an event's leaderboard / running order.
class SportsEventEntry {
  const SportsEventEntry({
    required this.position,
    required this.name,
    this.flagUrl,
    this.value,
  });

  /// "1", "T3" (golf ties).
  final String position;

  /// "M. Verstappen".
  final String name;
  final String? flagUrl;

  /// Golf: score to par ("-12", "E"). Racing: none.
  final String? value;
}

/// What an event-sport card shows ([SportsKind.golf], `racing`, `fight`).
class SportsEventInfo {
  const SportsEventInfo({
    required this.title,
    this.session,
    this.venue,
    this.leaders = const [],
  });

  /// "Singapore Airlines Singapore Grand Prix", "UFC Fight Night: Allen vs.
  /// Duncan", "Butterfield Bermuda Championship".
  final String title;

  /// "Race", "Qualifying", "Round 2" (English, shown through `tr`), or a
  /// fight's weight class.
  final String? session;

  /// Circuit / arena / city.
  final String? venue;

  /// Top of the leaderboard (golf, racing), best first. Empty for fights.
  final List<SportsEventEntry> leaders;
}

/// One team's line in a standings table. [stats] is keyed by the provider's
/// stat name (`wins`, `points`, `streak`, ...) with display-ready values, so
/// each sport can pick its own columns without the model knowing them.
class SportsStandingRow {
  const SportsStandingRow({
    required this.team,
    required this.position,
    required this.stats,
    this.noteColor,
    this.note,
  });

  final SportsTeam team;

  /// 1-based place in its group (after sorting).
  final int position;
  final Map<String, String> stats;

  /// Soccer qualification zone ("Champions League", "Relegation") and its
  /// hex colour (no `#`).
  final String? noteColor;
  final String? note;

  String stat(String name) => stats[name] ?? '';
}

/// A conference, division or league table.
class SportsStandingGroup {
  const SportsStandingGroup({required this.name, required this.rows});
  final String name;
  final List<SportsStandingRow> rows;
}

/// A team in My Teams. Team ids are only unique within a league.
class FollowedTeam {
  const FollowedTeam(this.leagueId, this.teamId);

  final String leagueId;
  final String teamId;

  /// Stored form, `leagueId|teamId`; null when malformed.
  static FollowedTeam? parse(String raw) {
    final i = raw.indexOf('|');
    if (i <= 0 || i == raw.length - 1) return null;
    return FollowedTeam(raw.substring(0, i), raw.substring(i + 1));
  }

  String get key => '$leagueId|$teamId';

  @override
  bool operator ==(Object other) =>
      other is FollowedTeam &&
      other.leagueId == leagueId &&
      other.teamId == teamId;

  @override
  int get hashCode => Object.hash(leagueId, teamId);
}

/// One team's season: who they are, where they stand, every game.
class SportsTeamSchedule {
  const SportsTeamSchedule({
    required this.league,
    required this.team,
    required this.games,
    this.standingSummary,
  });

  final SportsLeague league;

  /// [SportsTeam.record] is the season record ("1-3-2").
  final SportsTeam team;

  /// "8th in Atlantic Division".
  final String? standingSummary;

  /// Oldest first.
  final List<SportsGame> games;

  /// The game being played now, else the next one, else null.
  SportsGame? get nextGame =>
      games.where((g) => g.state == GameState.live).firstOrNull ??
      games.where((g) => g.state == GameState.pre).firstOrNull;

  SportsGame? get lastGame =>
      games.where((g) => g.state == GameState.post).lastOrNull;

  /// Live and upcoming games starting within [days] days.
  List<SportsGame> upcoming({int days = 14}) {
    final until = DateTime.now().toUtc().add(Duration(days: days));
    return [
      for (final g in games)
        if (g.state == GameState.live ||
            (g.state == GameState.pre && g.start.isBefore(until)))
          g,
    ];
  }
}

class SportsStandings {
  const SportsStandings({
    required this.league,
    required this.groups,
    this.season,
    this.preseason = false,
  });

  final SportsLeague league;
  final List<SportsStandingGroup> groups;

  /// "2026-27".
  final String? season;

  /// Exhibition-game records (the NBA publishes those before opening night).
  final bool preseason;
}
