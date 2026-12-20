import '../models/sports.dart';
import 'storage_service.dart';

/// The viewer's My Teams list (followed via Standings, hold OK on a team).
/// Stored per viewer profile, in follow order.
class SportsFollows {
  SportsFollows.load(this._storage)
      : _teams = [
          for (final raw in _storage.getSportsFollowedTeams())
            if (FollowedTeam.parse(raw) case final t?) t,
        ],
        _rows = {..._storage.getSportsTeamRows()};

  final StorageService _storage;
  final List<FollowedTeam> _teams;

  /// Followed teams shown on a row of their own in Sports Trak (their games
  /// of the next 7 days in every competition; dvilla116, Discord). Off by
  /// default; kept with My Teams (per viewer, synced).
  final Set<String> _rows;

  bool hasRow(FollowedTeam team) =>
      _rows.contains(team.key) && _teams.contains(team);

  /// The followed teams with a row, in My Teams' order.
  List<FollowedTeam> get rowTeams => [
        for (final t in _teams)
          if (_rows.contains(t.key)) t
      ];

  Future<void> setRow(FollowedTeam team, bool on) {
    if (on == _rows.contains(team.key)) return Future.value();
    on ? _rows.add(team.key) : _rows.remove(team.key);
    return _storage.setSportsTeamRows([
      for (final t in _teams)
        if (_rows.contains(t.key)) t.key
    ]);
  }

  List<FollowedTeam> get teams => List.unmodifiable(_teams);
  bool get isEmpty => _teams.isEmpty;

  bool isFollowed(String leagueId, String teamId) =>
      _teams.contains(FollowedTeam(leagueId, teamId));

  /// True when either side of [g] is followed.
  bool involves(SportsGame g) =>
      isFollowed(g.league.id, g.home.id) || isFollowed(g.league.id, g.away.id);

  Future<void> follow(String leagueId, String teamId) {
    final t = FollowedTeam(leagueId, teamId);
    if (_teams.contains(t)) return Future.value();
    _teams.add(t);
    return _save();
  }

  Future<void> unfollow(String leagueId, String teamId) async {
    final t = FollowedTeam(leagueId, teamId);
    _teams.remove(t);
    await _save();
    if (_rows.contains(t.key)) await setRow(t, false);
  }

  Future<void> _save() =>
      _storage.setSportsFollowedTeams([for (final t in _teams) t.key]);
}
