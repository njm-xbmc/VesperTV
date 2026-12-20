// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
//
// B2B VESPER TV: the panel's Sports page decides which sports and leagues
// every viewer gets. The app sends the panel its full league list
// (base + League bank, grouped by sport); the panel answers with the
// leagues it hides and whether viewers may change their list:
// - lock: every viewer sees exactly the leagues the panel ticked (their own
//   order kept), whatever they pick in the League manager;
// - user: each time the panel saves, every viewer's list is reset once to
//   the ticked leagues; they can change it afterwards.
// Leagues of a hidden sport, and hidden leagues, never show in either mode.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/sports.dart';

class B2BSports {
  B2BSports._();

  static const _kPolicy = 'b2b_sports_policy';
  static const _kRevPrefix = 'b2b_sports_rev_';

  static SharedPreferences? _prefs;
  static Set<String> _hidden = const {};
  static bool _locked = false;
  static int _rev = 0;

  /// The panel has made a choice (it saved its Sports page at least once).
  static bool get active => _rev > 0;
  static bool get locked => active && _locked;

  /// The sport group a league is listed under (same groups as the League
  /// manager's bank).
  static String sportOf(SportsLeague l) => switch (l.sport) {
        'mma' || 'boxing' || 'wrestling' => 'fighting',
        'rugby-league' => 'rugby',
        final s => s,
      };

  static const sportNames = {
    'football': 'American football',
    'soccer': 'Football (soccer)',
    'hockey': 'Hockey',
    'basketball': 'Basketball',
    'baseball': 'Baseball',
    'golf': 'Golf',
    'fighting': 'Fighting',
    'racing': 'Motorsport',
    'tennis': 'Tennis',
    'rugby': 'Rugby',
    'cricket': 'Cricket',
    'darts': 'Darts',
    'volleyball': 'Volleyball',
    'australian-football': 'Australian football',
  };

  /// Every league the app knows: base leagues first, then the bank.
  static List<SportsLeague> get all => [...kSportsLeagues, ...kSportsLeagueBank];

  /// What the panel's Sports page lists: sports with their leagues.
  static List<Map<String, Object>> catalog() {
    final bySport = <String, List<SportsLeague>>{};
    for (final l in all) {
      (bySport[sportOf(l)] ??= []).add(l);
    }
    final order = [
      ...sportNames.keys.where(bySport.containsKey),
      ...bySport.keys.where((k) => !sportNames.containsKey(k)),
    ];
    return [
      for (final s in order)
        {
          'key': s,
          'name': sportNames[s] ?? s,
          'leagues': [
            for (final l in bySport[s]!)
              {
                'slug': l.id,
                'name': l.region == null || l.region == 'Other'
                    ? l.name
                    : '${l.name} (${l.region})',
                if (kDefaultSportsLeagueIds.contains(l.id)) 'on': true,
              }
          ],
        }
    ];
  }

  /// A short fingerprint of [catalog], so the app sends it again after an
  /// update that adds leagues.
  static String catalogVersion() {
    final ids = all.map((l) => l.id).join(',');
    var h = 0;
    for (final c in ids.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return '${all.length}-$h';
  }

  static Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    _read(_prefs!.getString(_kPolicy));
  }

  static void _read(String? raw) {
    try {
      final j = jsonDecode(raw ?? '{}');
      if (j is! Map) return;
      final hiddenSports = {
        for (final s in (j['hidden_sports'] as List? ?? const [])) '$s'
      };
      _hidden = {
        for (final l in (j['hidden_leagues'] as List? ?? const [])) '$l',
        for (final l in all)
          if (hiddenSports.contains(sportOf(l)) ||
              hiddenSports.contains(l.sport))
            l.id,
      };
      _locked = j['leagues_mode'] != 'user';
      _rev = j['leagues_rev'] is int ? j['leagues_rev'] as int : 0;
    } catch (_) {}
  }

  /// The panel's answer ('sports' in sign-in / start-up check).
  static Future<void> apply(Object? sports) async {
    if (sports is! Map) return;
    _prefs ??= await SharedPreferences.getInstance();
    final raw = jsonEncode({
      'hidden_sports': sports['hidden_sports'] ?? const [],
      'hidden_leagues': sports['hidden_leagues'] ?? const [],
      'leagues_mode': sports['leagues_mode'] ?? 'lock',
      'leagues_rev': sports['leagues_rev'] is int ? sports['leagues_rev'] : 0,
    });
    await _prefs!.setString(_kPolicy, raw);
    _read(raw);
  }

  /// False for a league the panel hides.
  static bool allows(String id) => !active || !_hidden.contains(id);

  /// The leagues the panel ticked, in the app's own order.
  static List<String> get ticked =>
      [for (final l in all) if (!_hidden.contains(l.id)) l.id];

  /// [viewer]'s list under the panel's choice: null = no choice from the
  /// panel (the app's usual list). [saved] is the viewer's saved order.
  /// In "users can change" mode the first call after each panel save hands
  /// back the ticked leagues to save as the viewer's new list ([reset]).
  static ({List<String> ids, bool reset})? listFor(
      String viewer, List<String>? saved) {
    if (!active) return null;
    if (_locked) {
      final allowed = ticked.toSet();
      final ids = [
        for (final id in saved ?? const <String>[])
          if (allowed.remove(id)) id,
        ...ticked.where(allowed.contains),
      ];
      return (ids: ids, reset: false);
    }
    final key = '$_kRevPrefix$viewer';
    if ((_prefs?.getInt(key) ?? 0) != _rev) {
      _prefs?.setInt(key, _rev);
      return (ids: ticked, reset: true);
    }
    return (
      ids: [
        for (final id in saved ?? const <String>[])
          if (!_hidden.contains(id)) id
      ],
      reset: false
    );
  }
}
