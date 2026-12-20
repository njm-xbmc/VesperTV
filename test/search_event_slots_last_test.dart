// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/screens/search_screen.dart';
import 'package:nox_iptv/services/channel_name_events.dart';
import 'package:nox_iptv/services/vesper_ai/vesper_tools.dart';
import 'package:nox_iptv/utils/title_search.dart';

/// Search: "TSN" / "ESPN" lists the real networks before the event slots
/// (owner, 2026-12-16).
void main() {
  var n = 0;
  Channel ch(String name) => Channel(
      id: 'p::${n++}',
      rawId: '$n',
      playlistId: 'p',
      name: name,
      group: 'Sports',
      url: 'http://x/live/u/p/$n.ts');

  // The provider's order: event slots first (as many lists put them).
  final slots = [
    for (var i = 1; i <= 150; i++)
      ch('CA| TSN+ ${i.toString().padLeft(2, '0')}'
          '${i.isEven ? ': NO EVENT' : ': Leafs @ Habs 16 Dec 07:00 PM ET'}'),
    for (var i = 1; i <= 150; i++)
      ch('US| ESPN+ $i: NCAA Hockey @ Dec 16 7:00PM ET'),
  ];
  final real = [
    for (final t in ['TSN 1', 'TSN 2', 'TSN 3', 'TSN 4', 'TSN 5'])
      ch('CA| $t HD'),
    ch('CA| TSN 4K'),
    ch('CA| TSN 1 FHD'),
    ch('US| ESPN'),
    ch('US| ESPN 2'),
    ch('US| ESPN News'),
  ];
  final all = [...slots, ...real];

  List<Channel> search(String q) => rankSearchChannels(all, TitleSearch(q),
      slotsLast: !queryNamesEventSlot(q),
      named: (c) => (TitleSearch.prepare(c.name), isEventSlotName(c.name)));

  test('which names are slots', () {
    expect(isEventSlotName('CA| TSN+ 05'), isTrue);
    expect(isEventSlotName('TSN+ 07: NO EVENT'), isTrue);
    expect(isEventSlotName('ESPN+ 123: Leafs @ Habs Dec 16 7:00PM ET'), isTrue);
    expect(isEventSlotName('NBA 01: Nuggets vs. Pacers @ 7 Nov 04:58 PM ET'),
        isTrue);
    for (final r in [
      'CA| TSN 1 HD',
      'TSN 4K',
      'US| ESPN 2',
      'ESPN+',
      'US: ESPN News',
      'Sportsnet 360'
    ]) {
      expect(isEventSlotName(r), isFalse, reason: r);
    }
    expect(queryNamesEventSlot('tsn'), isFalse);
    expect(queryNamesEventSlot('tsn+'), isTrue);
    expect(queryNamesEventSlot('TSN+ 05'), isTrue);
  });

  test('"tsn" / "espn": every real channel before the 300 slots', () {
    for (final q in ['tsn', 'TSN', 'espn']) {
      final found = search(q);
      final firstSlot = found.indexWhere((c) => isEventSlotName(c.name));
      final lastReal = found.lastIndexWhere((c) => !isEventSlotName(c.name));
      expect(lastReal, lessThan(firstSlot), reason: q);
      // The list cap (150) keeps all of them.
      final shown = found.take(150).where((c) => !isEventSlotName(c.name));
      expect(shown.length,
          real.where((c) => TitleSearch(q).matches(c.name)).length,
          reason: q);
    }
    // Slots kept, in their own order.
    final tsnSlots = search('tsn').where((c) => isEventSlotName(c.name));
    expect(tsnSlots.length, 150);
    expect(tsnSlots.first.name, startsWith('CA| TSN+ 01'));
  });

  test('a query naming the slot finds it first', () {
    expect(search('tsn+ 05').first.name, startsWith('CA| TSN+ 05'));
    expect(search('espn+ 123').first.name, startsWith('US| ESPN+ 123'));
  });

  test('Vesper / AI apps: findLive puts slots last too', () {
    final top = rankByName(all, 'espn', (c) => c.name,
        limit: 5, last: (c) => isEventSlotName(c.name));
    // The three real ESPN channels, then slots.
    expect(top.take(3).every((c) => !isEventSlotName(c.name)), isTrue);
    expect(isEventSlotName(top.last.name), isTrue);
    expect(top.first.name, 'US| ESPN');
  });
}
