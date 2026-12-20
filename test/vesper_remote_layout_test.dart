// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nox_iptv/l10n/l10n.dart';
import 'package:nox_iptv/screens/vesper_remote/vesper_remote_screen.dart';
import 'package:nox_iptv/services/vesper_remote/remote_protocol.dart';
import 'package:nox_iptv/widgets/vesper_remote_parts.dart';

/// Owner on 1337 (phone remote on the Homatics): the volume row "just way
/// too big", the tiles smaller, the D-pad's size first, News as "news".
void main() {
  setUp(() => L10n.code = 'en');

  test('the pad: 64-78 % of a phone, never under, room for its switch', () {
    for (final w in [360.0, 375.0, 393.0, 430.0]) {
      final (least, most) = remotePadRange(w, 46);
      expect(least, greaterThanOrEqualTo(w * 0.6), reason: '$w');
      expect(most, greaterThanOrEqualTo(least));
      expect(most, lessThanOrEqualTo(w - 2 * 46 - 16));
    }
  });

  testWidgets('the volume row is one slim pill with its level inside',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: SizedBox(
          width: 355,
          child: RemoteVolumePill(
              line: 'Box volume 100 %',
              muted: false,
              onMute: () {},
              onDown: () {},
              onUp: () {},
              onRelease: () {}),
        ),
      ),
    ));
    expect(tester.getSize(find.byType(RemoteVolumePill)).height,
        lessThanOrEqualTo(RemoteVolumePill.height));
    expect(find.text('Box volume 100 %'), findsOneWidget);
    // Icons only: no key labels under them.
    expect(find.text('Volume up'), findsNothing);
    expect(find.text('Mute'), findsNothing);
  });

  testWidgets('section tiles: five to a 355 px row, compact, >= 44 px',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: SizedBox(
          width: (355 - 4 * 8) / 5,
          child: RemoteSectionTile(
              tab: const RemoteTab('sports', 'Sports Trak'),
              lit: false,
              onTap: () {}),
        ),
      ),
    ));
    final h = tester.getSize(find.byType(RemoteSectionTile)).height;
    expect(h, inInclusiveRange(44, 64));
  });

  test('News: its name and the News tab icon (a TV sending the id too)', () {
    expect(RemoteSectionTile.labelOf(const RemoteTab('news', 'news')), 'News');
    expect(RemoteSectionTile.labelOf(const RemoteTab('news', 'News')), 'News');
    expect(RemoteSectionTile.iconOf('news'), Icons.newspaper);
  });
}
