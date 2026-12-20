// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/sports.dart';

void main() {
  test('the Brazilian competitions are in the league bank', () {
    for (final (id, sportsDb, table) in [
      ('bra.2', null, true),
      ('bra.copa_do_brazil', null, false),
      ('bra.copa_do_nordeste', null, true),
      ('bra.camp.baiano', '5684', true),
    ]) {
      final league = sportsLeagueById(id)!;
      expect(kSportsLeagueBank, contains(league), reason: 'offered: $id');
      expect(league.espnPath, 'soccer/$id');
      expect(league.sportsDbId, sportsDb, reason: id);
      expect(league.hasStandings, table, reason: id);
      expect(league.region, 'Americas');
      expect(league.soccer, isTrue);
      expect(league.homeTags, ['br']);
    }
    expect(sportsLeagueById('bra.1')!.homeTags, ['br']);
  });
}
