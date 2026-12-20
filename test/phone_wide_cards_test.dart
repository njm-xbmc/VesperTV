// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/m3u_group.dart';
import 'package:nox_iptv/models/xtream_series.dart';
import 'package:nox_iptv/screens/group_catalog_screen.dart';
import 'package:nox_iptv/screens/tv_home_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/device_memory_service.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/desktop_platform.dart';
import 'package:nox_iptv/utils/poster_look.dart';
import 'package:nox_iptv/widgets/poster_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Posters: Wide on a phone (owner, 2026-12-18, Xiaomi, 1.0.77-dev.1346):
/// the setting's preview showed wide cards, but a portrait phone's Movies
/// rows and Expand catalog kept vertical posters. Now Wide applies there
/// too: the rows' cards a little smaller (about 1.8 across a 390 px
/// screen), Expand catalog two a line; on its side as before.

class _Storage extends StorageService {
  @override
  Future<void> writeCacheFile(String name, String content) async {}
}

Channel _movie(String id, String name, String group) => Channel(
    id: 'p::$id',
    rawId: id,
    playlistId: 'p',
    name: name,
    group: group,
    url: 'https://example.com/$id.mp4',
    onDemand: true);

/// Movies rows; Xtream ids, so wide cards ask for their backdrops
/// ([asked]); none comes back (the poster-beside look, as on a TV).
class _Movies extends PlaylistManager {
  _Movies(StorageService storage, String tag)
      : groups = [
          for (final g in ['Action', 'Drama'])
            M3uGroup(title: g, playlistId: 'p', channels: [
              for (var i = 0; i < 12; i++)
                _movie('xt_vod_$tag$g$i', '$g $i', g),
            ]),
        ],
        super(storage, CatalogDatabase());

  final List<M3uGroup> groups;
  final asked = <String>{};

  @override
  List<M3uGroup> get vodGroups => groups;

  @override
  bool isPlaylistEnabled(String playlistId) => playlistId == 'p';

  @override
  bool canSeeMovie(Channel movie) => true;

  @override
  Future<Map<String, XtreamSeries>> seriesByIds(List<String> ids) async =>
      const {};

  @override
  Future<String?> getHeroVodDescription(Channel channel) async {
    asked.add(channel.rawId);
    return null;
  }
}

class _NoGuide extends EpgService {
  _NoGuide(super.storage);

  @override
  List<EpgProgram> getPrograms(String channelId) => [];
}

class _Catalog extends CatalogDatabase {
  _Catalog(this.movies);
  final List<Channel> movies;

  @override
  Future<List<Channel>> getVodCategory(String playlistId, String categoryName,
          {int? limit, String? orderBy}) async =>
      movies;
}

const _portrait = Size(390, 844);
const _landscape = Size(844, 390);

String _name(Size s) => '${s.width.round()}x${s.height.round()}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    DeviceTypeService.television = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
            'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
            (_) async => const StandardMessageCodec().encodeMessage([null]));
  });
  tearDown(() {
    PosterLook.current = PosterLook.standard;
    DeviceTypeService.television = false;
  });

  // The TV home's browse cards are 1.26x on a computer (these tests run on
  // one); a phone is 1.
  final desk = isDesktop ? 1.26 : 1.0;

  group('TV home Movies rows', () {
    for (final (screen, wide) in [
      (_portrait, true),
      (_portrait, false),
      (_landscape, true),
      (_landscape, false),
    ]) {
      testWidgets('${_name(screen)}, ${wide ? 'Wide' : 'Vertical'}',
          (tester) async {
        tester.view.physicalSize = screen;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues(
            {AppConstants.keyShowClock: false});
        final storage = _Storage();
        await storage.init();
        final prefs = AppPreferences(storage);
        await prefs.init();
        prefs.isTelevision = false;
        prefs.setHideWhatsNew(true);
        prefs.setWideCards(wide);
        final playlist =
            _Movies(storage, '${_name(screen)}${wide ? 'w' : 'v'}');
        final playback = PlaybackService(storage, playlist);
        final epg = _NoGuide(storage);
        final viewers = ViewerProfileService(storage, playlist, playback);
        await tester.pumpWidget(MultiProvider(providers: [
          Provider<StorageService>.value(value: storage),
          ChangeNotifierProvider.value(value: prefs),
          ChangeNotifierProvider<PlaylistManager>.value(value: playlist),
          ChangeNotifierProvider.value(value: playback),
          ChangeNotifierProvider<EpgService>.value(value: epg),
          ChangeNotifierProvider.value(value: viewers),
        ], child: const MaterialApp(home: TvHomeScreen(initialTab: 'Movies'))));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          playback.dispose();
          viewers.dispose();
          playlist.dispose();
          prefs.dispose();
          epg.dispose();
          await tester.pump();
        });

        final cards = find.byType(PosterCard);
        expect(cards, findsWidgets, reason: 'the Movies rows show');
        final first = tester.widget<PosterCard>(cards.first);
        for (final card in tester.widgetList<PosterCard>(cards)) {
          expect(card.wideStyle, wide, reason: card.title);
        }
        // A portrait phone draws its wide cards at 0.85; on its side as
        // they were.
        final fit = screen == _portrait ? 0.85 : 1.0;
        if (wide) {
          expect(first.cardWidth,
              closeTo(PosterCard.wideStyleWidth * desk * fit, 0.01));
          expect(first.cardPosterHeight,
              closeTo(PosterCard.wideStylePosterHeight * desk * fit, 0.01));
          expect(first.loadBackdrop, isNotNull,
              reason: 'a movie asks for its backdrop');
        } else {
          expect(first.cardWidth, closeTo(PosterCard.width * desk, 0.01));
          expect(first.loadBackdrop, isNull);
        }
        // ignore: avoid_print
        print('VALUE ${_name(screen)} wide=$wide card '
            '${first.cardWidth.toStringAsFixed(1)} x '
            '${first.cardPosterHeight.toStringAsFixed(1)}, '
            '${(screen.width / (first.cardWidth + PosterCard.gap)).toStringAsFixed(2)}'
            ' across');
        if (wide) {
          // The wide cards on screen asked for their backdrops (none came:
          // they keep the poster beside the title area, as on a TV).
          expect(playlist.asked, isNotEmpty);
          if (screen == _portrait) {
            // About two across: the second card starts on screen, the
            // third past its edge.
            Rect at(String title) => tester.getRect(find
                .descendant(
                    of: find.widgetWithText(PosterCard, title),
                    matching: find.byType(InkWell))
                .first);
            expect(at('Action 0').left, greaterThanOrEqualTo(0));
            expect(at('Action 0').right, lessThanOrEqualTo(screen.width));
            expect(at('Action 1').left, lessThan(screen.width));
            final third = find.widgetWithText(PosterCard, 'Action 2');
            if (third.evaluate().isNotEmpty) {
              expect(tester.getRect(third).left,
                  greaterThanOrEqualTo(screen.width - 1));
            }
          }
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Expand catalog', () {
    for (final (screen, wide, device) in [
      (_portrait, true, 'phone'),
      (_portrait, false, 'phone'),
      (_landscape, true, 'phone'),
      (_landscape, false, 'phone'),
      // A TV box and a computer window keep their grid exactly.
      (const Size(960, 540), true, 'tv'),
      (_landscape, true, 'computer'),
    ]) {
      testWidgets('$device ${_name(screen)}, ${wide ? 'Wide' : 'Vertical'}',
          (tester) async {
        DeviceTypeService.television = device == 'tv';
        if (device == 'computer') {
          debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        }
        SharedPreferences.setMockInitialValues({});
        final storage = StorageService();
        await storage.init();
        final prefs = AppPreferences(storage);
        await prefs.init();
        prefs.isTelevision = false;
        prefs.setWideCards(wide);
        tester.view.physicalSize = screen;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final catalog = _Catalog([
          for (var i = 0; i < 12; i++)
            _movie('xt_vod_cat$i', 'Film $i', 'Crime'),
        ]);
        await tester.pumpWidget(MultiProvider(
          providers: [
            Provider<StorageService>.value(value: storage),
            Provider<CatalogDatabase>.value(value: catalog),
            ChangeNotifierProvider.value(value: prefs),
            ChangeNotifierProvider<PlaylistManager>(
                create: (_) => PlaylistManager(storage, catalog)),
          ],
          child: const MaterialApp(
            home: GroupCatalogScreen(
                category: 'vod', playlistId: 'p', title: 'Crime'),
          ),
        ));
        await tester.pumpAndSettle();

        final first = tester
            .widget<PosterCard>(find.widgetWithText(PosterCard, 'Film 0'));
        for (final card
            in tester.widgetList<PosterCard>(find.byType(PosterCard))) {
          expect(card.wideStyle, wide, reason: card.title);
        }
        // Cards on the first line.
        final top = tester.getRect(find.widgetWithText(PosterCard, 'Film 0'));
        var columns = 0;
        for (var i = 0; i < 12; i++) {
          final f = find.widgetWithText(PosterCard, 'Film $i');
          if (f.evaluate().isEmpty) break;
          final r = tester.getRect(f);
          if ((r.top - top.top).abs() > 0.5) break;
          expect(r.right, lessThanOrEqualTo(screen.width + 0.5),
              reason: 'Film $i on screen');
          columns++;
        }
        // ignore: avoid_print
        print('VALUE catalog $device ${_name(screen)} wide=$wide '
            'columns=$columns card ${first.cardWidth.toStringAsFixed(1)} x '
            '${first.cardPosterHeight.toStringAsFixed(1)}');
        if (device != 'phone') {
          // The grid as it was: the card at its own size.
          expect(first.wideStyle, isTrue);
          expect(first.cardWidth, closeTo(PosterCard.wideStyleWidth, 0.01));
          expect(first.cardPosterHeight,
              closeTo(PosterCard.wideStylePosterHeight, 0.01));
          debugDefaultTargetPlatformOverride = null;
        } else if (wide) {
          // 16:9 at the look's shape, filling its cell.
          expect(
              first.cardWidth / first.cardPosterHeight,
              closeTo(
                  PosterCard.wideStyleWidth / PosterCard.wideStylePosterHeight,
                  0.001));
          expect(first.loadBackdrop, isNotNull,
              reason: 'a movie asks for its backdrop');
          final cell =
              tester.getSize(find.widgetWithText(PosterCard, 'Film 0')).width;
          expect(first.cardWidth + PosterCard.gap, closeTo(cell, 0.5),
              reason: 'the card fills its cell');
          if (screen == _portrait) {
            expect(columns, 2);
          } else {
            // On its side: the count the grid had, 16:9 now.
            expect(columns, 4);
          }
        } else {
          expect(first.cardWidth, closeTo(PosterCard.width, 0.01));
          expect(columns, greaterThanOrEqualTo(3));
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('PosterLook.phoneWideGrid', () {
    test('a 390 px phone: two a line, each filling its cell', () {
      final g = PosterLook.phoneWideGrid(
          width: 390 - 48, cardWidth: 234.67, gap: 12, spacing: 8);
      expect(g.columns, 2);
      const cell = (342 - 8) / 2;
      expect(234.67 * g.fit + 12, closeTo(cell, 0.01));
    });

    test('small cards: more a line, never bigger than they are', () {
      final g = PosterLook.phoneWideGrid(
          width: 342, cardWidth: 115, gap: 12, spacing: 8);
      expect(g.columns, 3);
      expect(g.fit, lessThanOrEqualTo(1.0));
    });

    test('big cards still two a line', () {
      final g = PosterLook.phoneWideGrid(
          width: 342, cardWidth: 366, gap: 12, spacing: 8);
      expect(g.columns, 2);
      expect(g.fit, lessThan(0.5));
    });
  });
}
