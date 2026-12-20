// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/archive_models.dart';
import 'package:nox_iptv/utils/image_urls.dart';
import 'package:nox_iptv/widgets/hub_spotlight.dart';
import 'package:nox_iptv/widgets/hd_network_image.dart';

/// The slideshow crossfades its slides itself (450 ms): a 500 ms picture
/// fade-in on top of it doubled the frames drawn on a weak box.
List<ArchiveMeta> _films(int n) => [
      for (var i = 1; i <= n; i++)
        ArchiveMeta(
            id: 'film$i',
            type: ArchiveType.movie,
            name: 'Film $i',
            year: '2026',
            genres: const ['Drama'],
            backgroundUrl: 'https://img.example/back$i.jpg',
            logoUrl: 'https://img.example/logo$i.png')
    ];

void main() {
  Future<void> pump(WidgetTester tester) => tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: HubSpotlight(
            items: _films(3),
            height: 360,
            onPlay: (_) {},
            onOpen: (_) {},
          ),
        ),
      ));

  testWidgets("the next slide's picture is asked for under the widget's key",
      (tester) async {
    final asked = <(String, ImageKind, int)>[];
    HdNetworkImage.debugPrecache = (u, k, w) => asked.add((u, k, w));
    addTearDown(() => HdNetworkImage.debugPrecache = null);
    await pump(tester);
    await tester.pump();
    final back = asked.firstWhere((a) => a.$1.endsWith('back2.jpg'));
    // The key a slide's own backdrop fills: OctoImage's ResizeImage (width
    // only) around the CachedNetworkImageProvider.
    await tester.pump(HubSpotlight.advanceEvery);
    await tester.pump(const Duration(milliseconds: 50));
    final octo = tester
        .widgetList(find
            .byWidgetPredicate((w) => w.runtimeType.toString() == 'OctoImage'))
        .map((w) => (w as dynamic).image as ImageProvider)
        .firstWhere((p) =>
            p is ResizeImage &&
            (p.imageProvider as CachedNetworkImageProvider)
                .url
                .contains('back2'));
    final widgetKey = await octo.obtainKey(ImageConfiguration.empty);
    final askedKey =
        await HdNetworkImage.precacheProvider(back.$1, back.$2, back.$3)
            .obtainKey(ImageConfiguration.empty);
    expect(askedKey, widgetKey);
  });

  testWidgets("the next slide's pictures are asked for before it shows",
      (tester) async {
    final asked = <String>[];
    HdNetworkImage.debugPrecache = (url, kind, width) => asked.add(url);
    addTearDown(() => HdNetworkImage.debugPrecache = null);
    await pump(tester);
    await tester.pump();
    expect(asked, contains('https://img.example/back2.jpg'));
    expect(asked, contains('https://img.example/logo2.png'));
    expect(asked.any((u) => u.contains('back3')), isFalse);
    asked.clear();
    await tester.pump(HubSpotlight.advanceEvery);
    await tester.pump();
    expect(asked, contains('https://img.example/back3.jpg'));
  });
}
