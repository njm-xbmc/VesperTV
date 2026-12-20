// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/m3u_group.dart';
import 'package:nox_iptv/models/xtream_series.dart';
import 'package:nox_iptv/screens/movie_detail_screen.dart';
import 'package:nox_iptv/screens/search_screen.dart';
import 'package:nox_iptv/screens/tv_home_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/route_observer.dart';
import 'package:nox_iptv/widgets/poster_card.dart';
import 'package:nox_iptv/widgets/tv_text_field_gate.dart';
import 'package:nox_iptv/widgets/vesper_keyboard.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Movies' / TV Shows' own search (owner, 2026-12-12, with a photo of the
/// Movies tab: "a little magnifier sitting at the top right of the groups
/// for a quick search into movies or series ... Currently the only way to
/// search a movie or series through IPTV is from the global search").

final _live = Channel(
    id: 'p::live1',
    rawId: 'live1',
    playlistId: 'p',
    name: 'Action live',
    group: 'Sports',
    url: 'http://host/live/u/pw/1.ts');
final _movie = Channel(
    id: 'p::xt_vod_1',
    rawId: 'xt_vod_1',
    playlistId: 'p',
    name: 'Action movie',
    group: 'Action',
    onDemand: true,
    url: 'http://host/movie/u/pw/1.mkv');
final _showItem = Channel(
    id: 'p::show1',
    rawId: 'show1',
    playlistId: 'p',
    name: 'Action show',
    group: 'Drama',
    onDemand: true,
    url: 'http://host/series/u/pw/1.mkv');
final _show = XtreamSeries(
    seriesId: 7, playlistId: 'p', name: 'Action show', categoryId: '3');

class _Playlist extends PlaylistManager {
  _Playlist(StorageService storage, {this.moreGroups = 0})
      : super(storage, CatalogDatabase());

  /// The catalog's search, answering when the test says so (null = the M3U
  /// list, at once).
  static Completer<List<Object>> Function()? search;

  @override
  bool get hasCatalogDb => search != null;
  @override
  Future<List<Channel>> searchVisibleVod(String query, List<String> playlistIds,
          {int limit = 200, bool? hiddenGroups}) async =>
      (await search!().future).cast();
  @override
  Future<List<XtreamSeries>> searchVisibleSeries(
          String query, List<String> playlistIds,
          {int limit = 200, bool? hiddenGroups}) async =>
      (await search!().future).cast();

  /// Movie categories after Action: a column long enough to scroll.
  final int moreGroups;

  @override
  List<Channel> get channels => [_live];
  @override
  List<M3uGroup> get tvGroups => [
        M3uGroup(title: 'Sports', playlistId: 'p', channels: [_live])
      ];
  @override
  List<M3uGroup> get vodGroups => [
        M3uGroup(title: 'Action', playlistId: 'p', channels: [_movie]),
        for (var i = 1; i <= moreGroups; i++)
          M3uGroup(title: 'G$i', playlistId: 'p', channels: [_movie]),
      ];
  @override
  List<M3uGroup> get seriesGroups =>
      [M3uGroup(title: 'Drama', playlistId: 'p', channels: const [])];
  @override
  List<XtreamSeries> visibleSeries(
          {String? playlistId, String? categoryName}) =>
      [_show];
  @override
  Future<void> ensureCategoriesLoaded(
      String playlistId, Iterable<String> categoryNames, String tabCategory,
      {bool gentle = false}) async {}
  @override
  Future<List<Channel>> whatsNewVod({int limit = 5}) async => [_movie];
  @override
  Future<List<XtreamSeries>> whatsNewSeries({int limit = 5}) async => [_show];
  @override
  List<Channel> visibleChannels(
          {String? playlistId, String? groupTitle, required String category}) =>
      switch (category) {
        'vod' => [_movie],
        'series' => [_showItem],
        _ => [_live],
      };
  @override
  bool isPlaylistEnabled(String playlistId) => true;
  @override
  List<Channel> catchupLiveChannels() => const [];
}

class _Platform extends VideoPlayerPlatform {
  @override
  Future<void> init() async {}
  @override
  Widget buildView(int id) => const SizedBox();
  @override
  Future<void> dispose(int id) async {}
}

/// The middle of the group row labelled [label] (the whole row, not its
/// text).
double _rowCentre(WidgetTester tester, String label) => tester
    .getRect(find
        .ancestor(
            of: find.text(label),
            matching: find.byType(CompositedTransformTarget))
        .first)
    .center
    .dy;

void main() {
  setUp(() {
    final previous = VideoPlayerPlatform.instance;
    VideoPlayerPlatform.instance = _Platform();
    addTearDown(() => VideoPlayerPlatform.instance = previous);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler(
        'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
        (_) async => const StandardMessageCodec().encodeMessage([null]));
    messenger.setMockMethodCallHandler(
        const MethodChannel('vespertv/stats'), (_) async => null);
  });

  group('the magnifier over the groups (TV home)', () {
    Future<void> pumpHome(WidgetTester tester,
        {required bool pill,
        Size size = const Size(1280, 720),
        String uiSize = 'normal',
        bool whatsNew = true,
        bool tv = true,
        bool wide = false,
        int moreGroups = 0}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues(
          {AppConstants.keyShowClock: false});
      final storage = StorageService();
      await storage.init();
      final prefs = AppPreferences(storage);
      await prefs.init();
      prefs.isTelevision = tv;
      prefs.guideViewMode = 'list';
      prefs.guideFullVideo = false;
      prefs.setMainTabs(pill ? 'pill' : 'column');
      prefs.setUiSize(uiSize);
      prefs.hideWhatsNew = !whatsNew;
      if (wide) prefs.setWideCards(true);
      final playlist = _Playlist(storage, moreGroups: moreGroups);
      final playback = PlaybackService(storage, playlist);
      final epg = EpgService(storage);
      final viewers = ViewerProfileService(storage, playlist, playback);
      await tester.pumpWidget(MultiProvider(
          providers: [
            Provider.value(value: storage),
            ChangeNotifierProvider.value(value: prefs),
            ChangeNotifierProvider<PlaylistManager>.value(value: playlist),
            ChangeNotifierProvider.value(value: playback),
            ChangeNotifierProvider<EpgService>.value(value: epg),
            ChangeNotifierProvider.value(value: viewers),
            ChangeNotifierProvider(create: (_) => ArchiveService(storage)),
          ],
          child: MaterialApp(
              navigatorObservers: [appRouteObserver],
              home: const TvHomeScreen())));
      await tester.pumpAndSettle();
      addTearDown(() async {
        await playback.stop();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 20));
        playback.dispose();
        viewers.dispose();
        playlist.dispose();
        prefs.dispose();
        epg.dispose();
        await tester.pump();
      });
    }

    Future<void> key(WidgetTester tester, LogicalKeyboardKey k) async {
      await tester.sendKeyEvent(k);
      await tester.pumpAndSettle();
    }

    String? focused() => FocusManager.instance.primaryFocus?.debugLabel;
    String scope() {
      final primary = FocusManager.instance.primaryFocus!;
      return FocusScope.of(primary.context!).debugLabel ?? '';
    }

    bool onRow(WidgetTester tester, String label) =>
        Focus.of(tester.element(find.text(label))).hasFocus;

    Future<void> onGroup(WidgetTester tester, String label) async {
      Focus.of(tester.element(find.text(label))).requestFocus();
      await tester.pumpAndSettle();
    }

    /// On the Movies tab, the remote on its first group (What's New, else
    /// Favourites).
    Future<void> onMovies(WidgetTester tester,
        {String first = "What's New"}) async {
      // As a viewer picks it: the pill's On Demand > Movies, or the column's
      // Movies.
      if (find.text('On Demand').evaluate().isNotEmpty) {
        await tester.tap(find.text('On Demand'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Movies').last);
      await tester.pumpAndSettle();
      Focus.of(tester.element(find.text(first))).requestFocus();
      await tester.pumpAndSettle();
    }

    // Owner, 2026-12-13, with a photo: "it takes a Up arrow to reach ... I
    // would like it up with the first group ... and have a right arrow get
    // into it. Only if you're on that first group. Down from the search
    // (without a OK) moves into the current window".
    for (final pill in [true, false]) {
      final layout = pill ? 'top pill' : 'left column';
      testWidgets(
          '$layout: Right on the first group = the magnifier; Left / Back = '
          'the group again', (tester) async {
        await pumpHome(tester, pill: pill);
        await onMovies(tester);
        expect(find.byKey(const ValueKey('tv-tab-search')), findsOneWidget);
        await key(tester, LogicalKeyboardKey.arrowRight);
        expect(focused(), 'tv-tab-search');
        await key(tester, LogicalKeyboardKey.arrowLeft);
        expect(onRow(tester, "What's New"), isTrue);
        await key(tester, LogicalKeyboardKey.arrowRight);
        expect(focused(), 'tv-tab-search');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(onRow(tester, "What's New"), isTrue);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
          '$layout: Down or Right on the magnifier = the current window, '
          'where Right from a group lands', (tester) async {
        await pumpHome(tester, pill: pill);
        await onMovies(tester);
        // Where Right from another group lands.
        Focus.of(tester.element(find.text('Favourites'))).requestFocus();
        await tester.pumpAndSettle();
        await key(tester, LogicalKeyboardKey.arrowRight);
        expect(scope(), 'tv-col2', reason: 'other groups: straight in');
        expect(focused(), isNot('tv-tab-search'));
        final window = FocusManager.instance.primaryFocus;
        for (final k in [
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.arrowRight
        ]) {
          // Back to the groups, up to the first one.
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(scope(), 'tv-col1');
          await onGroup(tester, 'Favourites');
          await key(tester, LogicalKeyboardKey.arrowUp);
          expect(onRow(tester, "What's New"), isTrue);
          await key(tester, LogicalKeyboardKey.arrowRight);
          expect(focused(), 'tv-tab-search');
          await key(tester, k);
          expect(scope(), 'tv-col2', reason: k.keyLabel);
          expect(FocusManager.instance.primaryFocus, window,
              reason: k.keyLabel);
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets(
          '$layout: Up from the first group or the magnifier never goes to '
          'the magnifier${pill ? ', it goes to the pill' : ''}',
          (tester) async {
        await pumpHome(tester, pill: pill);
        await onMovies(tester);
        await key(tester, LogicalKeyboardKey.arrowUp);
        expect(focused(), isNot('tv-tab-search'));
        if (pill) {
          expect(scope(), 'tv-tabs', reason: 'the top pill');
        }
        final above = FocusManager.instance.primaryFocus;
        await onGroup(tester, "What's New");
        await key(tester, LogicalKeyboardKey.arrowRight);
        await key(tester, LogicalKeyboardKey.arrowUp);
        if (pill) {
          expect(scope(), 'tv-tabs');
          expect(FocusManager.instance.primaryFocus, above);
        } else {
          expect(focused(), 'tv-tab-search', reason: 'nothing above');
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets(
          '$layout, What\'s New off: the magnifier belongs to Favourites',
          (tester) async {
        await pumpHome(tester, pill: pill, whatsNew: false);
        await onMovies(tester, first: 'Favourites');
        final button =
            tester.getRect(find.byKey(const ValueKey('tv-tab-search')));
        expect(button.center.dy,
            moreOrLessEquals(_rowCentre(tester, 'Favourites'), epsilon: 1));
        await key(tester, LogicalKeyboardKey.arrowRight);
        expect(focused(), 'tv-tab-search');
        await key(tester, LogicalKeyboardKey.arrowLeft);
        expect(onRow(tester, 'Favourites'), isTrue);
        expect(tester.takeException(), isNull);
      });

      for (final uiSize in ['normal', 'large', 'compact']) {
        testWidgets('$layout, $uiSize: level with the first group row',
            (tester) async {
          await pumpHome(tester, pill: pill, uiSize: uiSize);
          await onMovies(tester);
          final button =
              tester.getRect(find.byKey(const ValueKey('tv-tab-search')));
          expect(button.center.dy,
              moreOrLessEquals(_rowCentre(tester, "What's New"), epsilon: 1));
        });
      }
    }

    // Owner on 1284: "It's not very clean. Can it be floating", then on
    // 1285: "Just have it outside of the groups column but attached to it
    // sticking out a little bit".
    for (final size in [const Size(960, 540), const Size(1280, 720)]) {
      testWidgets(
          "a tab on the column's edge at ${size.width.toInt()}: the column "
          'unchanged, nothing of it covered', (tester) async {
        await pumpHome(tester, pill: true, size: size);
        await onMovies(tester);
        final button =
            tester.getRect(find.byKey(const ValueKey('tv-tab-search')));
        final list = tester.getRect(find
            .ancestor(
                of: find.text("What's New"), matching: find.byType(ListView))
            .first);
        // Not a row of the list: What's New starts at the column's top.
        expect(
            find.descendant(
                of: find.byType(ListView),
                matching: find.byKey(const ValueKey('tv-tab-search'))),
            findsNothing);
        expect(tester.getTopLeft(find.text("What's New")).dy - list.top,
            lessThan(40));
        // Outside the column, attached to its right edge (the divider
        // between), at the top.
        expect(button.left, greaterThanOrEqualTo(list.right - 1));
        expect(button.left - list.right, lessThan(4));
        expect(button.top - list.top, lessThan(20));
        expect(button.overlaps(list.deflate(1)), isFalse);
        // The labels' own text (a row's Text fills its width).
        for (final label in ["What's New", 'Favourites']) {
          final text = tester.renderObject<RenderParagraph>(find.text(label));
          final left = tester.getTopLeft(find.text(label)).dx;
          final top = tester.getTopLeft(find.text(label)).dy;
          final ink = Rect.fromLTWH(left, top,
              text.getMaxIntrinsicWidth(double.infinity), text.size.height);
          expect(ink.overlaps(button), isFalse, reason: label);
        }
      });
    }

    // Owner on 1284: "can the search happen directly inside the movie
    // section. Not just a shortcut to the global search".
    testWidgets(
        'OK = the field in the section; typing shows this tab\'s '
        'titles in place; Down / Up; Back ends it', (tester) async {
      await pumpHome(tester, pill: true);
      await onMovies(tester);
      await key(tester, LogicalKeyboardKey.arrowRight);
      await key(tester, LogicalKeyboardKey.select);
      // No page opened: the field sits in the section, focused, no keyboard
      // until OK (a TV).
      expect(find.byType(SearchScreen), findsNothing);
      expect(find.byKey(const ValueKey('tv-tab-search-field')), findsOneWidget);
      expect(focused(), 'tv-tab-search-field');
      await key(tester, LogicalKeyboardKey.select);
      await tester.enterText(
          find.descendant(
              of: find.byKey(const ValueKey('tv-tab-search-field')),
              matching: find.byType(TextField)),
          'action');
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      expect(find.text('1 movies'), findsOneWidget);
      expect(find.text('Action movie'), findsWidgets);
      expect(find.text('Action live'), findsNothing,
          reason: 'live channels out');
      expect(find.text('Action show'), findsNothing, reason: 'shows out');
      // The magnifier with the search open: Down = the field.
      TvTextFieldGate.stopEditing(FocusManager.instance.primaryFocus!);
      await tester.pumpAndSettle();
      await key(tester, LogicalKeyboardKey.arrowUp);
      await key(tester, LogicalKeyboardKey.arrowLeft);
      expect(scope(), 'tv-col1');
      Focus.of(tester.element(find.text("What's New"))).requestFocus();
      await tester.pumpAndSettle();
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(focused(), 'tv-tab-search');
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(focused(), 'tv-tab-search-field');
      // The keyboard closed: Down = the results, Up = the field.
      TvTextFieldGate.stopEditing(FocusManager.instance.primaryFocus!);
      await tester.pumpAndSettle();
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(scope(), 'tv-col2', reason: 'a result has the remote');
      expect(focused(), isNot('tv-tab-search-field'));
      await key(tester, LogicalKeyboardKey.arrowUp);
      expect(focused(), 'tv-tab-search-field');
      // Back: the search ends, the slideshow / rows back, the remote on
      // the magnifier.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('tv-tab-search-field')), findsNothing);
      expect(find.text('1 movies'), findsNothing);
      expect(focused(), 'tv-tab-search');
      expect(tester.takeException(), isNull);
    });

    // Owner on 1291: "Hitting Search on the keyboard brought the focus to the
    // top pill instead of down in the results".
    final titles = [
      for (var i = 1; i <= 12; i++)
        Channel(
            id: 'p::xt_vod_${100 + i}',
            rawId: 'xt_vod_${100 + i}',
            playlistId: 'p',
            name: 'Found $i',
            group: 'Action',
            onDemand: true,
            url: 'http://host/movie/u/pw/${100 + i}.mkv')
    ];
    final shows = [
      for (var i = 1; i <= 12; i++)
        XtreamSeries(
            seriesId: 100 + i,
            playlistId: 'p',
            name: 'Found $i',
            categoryId: '3')
    ];
    String? onCard() => FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<PosterCard>()
        ?.title;
    Finder input() => find.descendant(
        of: find.byKey(const ValueKey('tv-tab-search-field')),
        matching: find.byType(TextField));

    for (final pill in [true, false]) {
      for (final movies in [true, false]) {
        final where = '${pill ? 'top pill' : 'left column'}, '
            '${movies ? 'Movies' : 'TV Shows'}';

        /// The search open with the keyboard up and [text] typed; each ask's
        /// answer in the list returned.
        Future<List<Completer<List<Object>>>> typing(
            WidgetTester tester, String text) async {
          final asked = <Completer<List<Object>>>[];
          _Playlist.search = () {
            asked.add(Completer());
            return asked.last;
          };
          addTearDown(() => _Playlist.search = null);
          await pumpHome(tester, pill: pill);
          if (pill) {
            await tester.tap(find.text('On Demand'));
            await tester.pumpAndSettle();
          }
          await tester.tap(find
              .text(movies
                  ? 'Movies'
                  : pill
                      ? 'Series'
                      : 'TV Shows')
              .last);
          await tester.pumpAndSettle();
          Focus.of(tester.element(find.text("What's New"))).requestFocus();
          await tester.pumpAndSettle();
          await key(tester, LogicalKeyboardKey.arrowRight);
          await key(tester, LogicalKeyboardKey.select);
          await key(tester, LogicalKeyboardKey.select);
          expect(TvTextFieldGate.isEditing(FocusManager.instance.primaryFocus),
              isTrue);
          await tester.enterText(input(), text);
          return asked;
        }

        List<Object> found([int n = 12]) =>
            (movies ? titles as List<Object> : shows).take(n).toList();

        for (final action in [
          TextInputAction.search,
          TextInputAction.done,
          TextInputAction.next
        ]) {
          testWidgets(
              '$where: the keyboard\'s ${action.name} before the answer = the '
              'field, then the first result', (tester) async {
            final asked = await typing(tester, 'found');
            await tester.testTextInput.receiveAction(action);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
            expect(focused(), 'tv-tab-search-field', reason: 'searching');
            expect(asked, hasLength(1));
            asked.single.complete(found());
            await tester.pumpAndSettle();
            expect(onCard(), 'Found 1');
            // The wait for a pause doesn't ask again and take it away.
            await tester.pump(const Duration(seconds: 3));
            await tester.pumpAndSettle();
            expect(asked, hasLength(1));
            expect(onCard(), 'Found 1');
            expect(tester.takeException(), isNull);
          });
        }

        testWidgets(
            '$where: Search with the results there; along the row and a second '
            'search; nothing found stays', (tester) async {
          final asked = await typing(tester, 'found');
          await tester.pump(const Duration(milliseconds: 1600));
          asked.single.complete(found());
          await tester.pumpAndSettle();
          expect(focused(), 'tv-tab-search-field');
          await tester.testTextInput.receiveAction(TextInputAction.search);
          await tester.pumpAndSettle();
          expect(onCard(), 'Found 1');

          // Walked along the row, then the same words again: the first card
          // is on screen.
          for (var i = 0; i < 11; i++) {
            await key(tester, LogicalKeyboardKey.arrowRight);
          }
          expect(onCard(), 'Found 12');
          await key(tester, LogicalKeyboardKey.arrowUp);
          expect(focused(), 'tv-tab-search-field');
          await key(tester, LogicalKeyboardKey.select);
          await tester.testTextInput.receiveAction(TextInputAction.search);
          await tester.pumpAndSettle();
          expect(onCard(), 'Found 1');
          expect(
              tester
                  .getRect(find.byWidgetPredicate(
                      (w) => w is PosterCard && w.title == 'Found 1'))
                  .left,
              greaterThanOrEqualTo(0));
          expect(asked, hasLength(1));

          // Other words.
          await key(tester, LogicalKeyboardKey.arrowUp);
          await key(tester, LogicalKeyboardKey.select);
          await tester.enterText(input(), 'other');
          await tester.testTextInput.receiveAction(TextInputAction.search);
          await tester.pump(const Duration(milliseconds: 100));
          asked.last.complete(found().reversed.take(3).toList());
          await tester.pumpAndSettle();
          expect(onCard(), 'Found 12');

          // Nothing found: the field keeps the remote, and stays usable.
          await key(tester, LogicalKeyboardKey.arrowUp);
          await key(tester, LogicalKeyboardKey.select);
          await tester.enterText(input(), 'nothing');
          await tester.testTextInput.receiveAction(TextInputAction.search);
          await tester.pump(const Duration(milliseconds: 100));
          asked.last.complete([]);
          await tester.pumpAndSettle();
          expect(focused(), 'tv-tab-search-field');
          await key(tester, LogicalKeyboardKey.arrowDown);
          expect(focused(), 'tv-tab-search-field');
          expect(tester.takeException(), isNull);
        });

        testWidgets(
            '$where: the viewer moved to the groups while it searched: left '
            'alone', (tester) async {
          final asked = await typing(tester, 'found');
          await tester.testTextInput.receiveAction(TextInputAction.search);
          await tester.pump(const Duration(milliseconds: 100));
          await key(tester, LogicalKeyboardKey.arrowLeft);
          expect(scope(), 'tv-col1');
          asked.single.complete(found());
          await tester.pumpAndSettle();
          expect(scope(), 'tv-col1');
        });
      }
    }

    for (final own in [false, true]) {
      testWidgets(
          "${own ? "VesperTV's keyboard" : 'the TV keyboard'} closed by Back = "
          'the first result', (tester) async {
        await pumpHome(tester, pill: true);
        if (own) {
          Provider.of<AppPreferences>(tester.element(find.byType(TvHomeScreen)),
                  listen: false)
              .setTvKeyboard(true);
        }
        await onMovies(tester);
        await key(tester, LogicalKeyboardKey.arrowRight);
        await key(tester, LogicalKeyboardKey.select);
        Future<void> opened() async {
          await key(tester, LogicalKeyboardKey.select);
          expect(VesperKeyboard.isOpen, own);
          if (!own) {
            tester.view.viewInsets = const FakeViewPadding(bottom: 200);
            await tester.pumpAndSettle();
          }
        }

        Future<void> back() async {
          if (own) {
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          } else {
            tester.view.resetViewInsets();
          }
          await tester.pumpAndSettle();
          await tester.pump(const Duration(seconds: 1));
          await tester.pumpAndSettle();
        }

        Future<void> type(String text) async {
          if (own) {
            VesperKeyboard.current!.debugFocus('a');
            await key(tester, LogicalKeyboardKey.select);
          } else {
            await tester.enterText(input(), text);
          }
        }

        // Nothing typed: Back only closes the keyboard.
        await opened();
        await back();
        expect(focused(), 'tv-tab-search-field');
        // Back before the pause: searched now.
        await opened();
        await type('action');
        await back();
        expect(onCard(), 'Action movie');
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets(
        'Gboard closed on Back without telling the app: Down = the first '
        'result, not the second row', (tester) async {
      TvTextFieldGate.debugKeyboardShown = () async => false;
      addTearDown(() => TvTextFieldGate.debugKeyboardShown = null);
      final many = [
        ...titles,
        for (var i = 13; i <= 20; i++)
          Channel(
              id: 'p::xt_vod_${100 + i}',
              rawId: 'xt_vod_${100 + i}',
              playlistId: 'p',
              name: 'Found $i',
              group: 'Action',
              onDemand: true,
              url: 'http://host/movie/u/pw/${100 + i}.mkv')
      ];
      _Playlist.search = () => Completer()..complete(many);
      addTearDown(() => _Playlist.search = null);
      await pumpHome(tester, pill: true);
      await onMovies(tester);
      await key(tester, LogicalKeyboardKey.arrowRight);
      await key(tester, LogicalKeyboardKey.select);
      await key(tester, LogicalKeyboardKey.select);
      await tester.enterText(input(), 'found');
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(onCard(), 'Found 1');
    });

    for (final pill in [true, false]) {
      testWidgets(
          '${pill ? 'top pill' : 'left column'}: Back from the search with the '
          'groups scrolled far down = a magnifier on screen', (tester) async {
        await pumpHome(tester, pill: pill, moreGroups: 60);
        await onMovies(tester);
        await key(tester, LogicalKeyboardKey.arrowRight);
        await key(tester, LogicalKeyboardKey.select);
        expect(focused(), 'tv-tab-search-field');
        await key(tester, LogicalKeyboardKey.arrowLeft);
        expect(scope(), 'tv-col1');
        await onGroup(tester, "What's New");
        for (var i = 0; i < 35; i++) {
          await key(tester, LogicalKeyboardKey.arrowDown);
        }
        expect(find.text("What's New"), findsNothing,
            reason: 'the first row has left the list');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(focused(), 'tv-tab-search');
        expect(find.byKey(const ValueKey('tv-tab-search')).hitTestable(),
            findsOneWidget);
        await key(tester, LogicalKeyboardKey.arrowLeft);
        expect(onRow(tester, "What's New"), isTrue);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets(
        'TV Shows: its own titles; no match says so; a group picked '
        'ends the search', (tester) async {
      await pumpHome(tester, pill: false);
      await tester.tap(find.text('TV Shows').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('tv-tab-search')));
      await tester.pumpAndSettle();
      await key(tester, LogicalKeyboardKey.select);
      final field = find.descendant(
          of: find.byKey(const ValueKey('tv-tab-search-field')),
          matching: find.byType(TextField));
      await tester.enterText(field, 'action');
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      expect(find.text('1 shows'), findsOneWidget);
      expect(find.text('Action show'), findsWidgets);
      expect(find.text('Action movie'), findsNothing);
      await tester.enterText(field, 'zzzz');
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      expect(find.text('No shows match this search.'), findsOneWidget);
      // Left to the groups, OK on a group (What's New): the search ends.
      TvTextFieldGate.stopEditing(FocusManager.instance.primaryFocus!);
      await tester.pumpAndSettle();
      await key(tester, LogicalKeyboardKey.arrowLeft);
      expect(scope(), 'tv-col1');
      Focus.of(tester.element(find.text("What's New"))).requestFocus();
      await tester.pumpAndSettle();
      await key(tester, LogicalKeyboardKey.select);
      expect(find.byKey(const ValueKey('tv-tab-search-field')), findsNothing);
    });

    testWidgets('a result\'s page returns to the results', (tester) async {
      await pumpHome(tester, pill: true);
      await onMovies(tester);
      await tester.tap(find.byKey(const ValueKey('tv-tab-search')));
      await tester.pumpAndSettle();
      await key(tester, LogicalKeyboardKey.select);
      await tester.enterText(
          find.descendant(
              of: find.byKey(const ValueKey('tv-tab-search-field')),
              matching: find.byType(TextField)),
          'action');
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      // The remote: the keyboard closed = the result, OK.
      TvTextFieldGate.stopEditing(FocusManager.instance.primaryFocus!);
      await tester.pumpAndSettle();
      expect(
          FocusManager.instance.primaryFocus!.context!
              .findAncestorWidgetOfExactType<PosterCard>()
              ?.title,
          'Action movie');
      await key(tester, LogicalKeyboardKey.select);
      expect(find.byType(MovieDetailScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(MovieDetailScreen), findsNothing);
      expect(find.text('1 movies'), findsOneWidget, reason: 'still searched');
      expect(find.byKey(const ValueKey('tv-tab-search-field')), findsOneWidget);
    });

    // Owner, 2026-12-13: "Holding OK on the result show also show : show
    // results in grid layout".
    group('results in a grid', () {
      List<Object> many(bool movies, int n) => [
            for (var i = 1; i <= n; i++)
              movies
                  ? Channel(
                      id: 'p::xt_vod_${200 + i}',
                      rawId: 'xt_vod_${200 + i}',
                      playlistId: 'p',
                      name: 'Found $i',
                      group: 'Action',
                      onDemand: true,
                      url: 'http://host/movie/u/pw/${200 + i}.mkv')
                  : XtreamSeries(
                      seriesId: 200 + i,
                      playlistId: 'p',
                      name: 'Found $i',
                      categoryId: '3')
          ];
      const grid = ValueKey('tv-tab-search-grid');
      Finder card(String title) =>
          find.byWidgetPredicate((w) => w is PosterCard && w.title == title);

      /// [n] results, the remote on the first.
      Future<void> searched(WidgetTester tester,
          {bool movies = true,
          int n = 40,
          Size size = const Size(960, 540),
          bool open = true}) async {
        _Playlist.search = () => Completer()..complete(many(movies, n));
        addTearDown(() => _Playlist.search = null);
        if (open) {
          await pumpHome(tester, pill: false, size: size);
          await tester.tap(find.text(movies ? 'Movies' : 'TV Shows').last);
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byKey(const ValueKey('tv-tab-search')));
        await tester.pumpAndSettle();
        await key(tester, LogicalKeyboardKey.select);
        await tester.enterText(input(), 'found');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(onCard(), 'Found 1');
      }

      /// Hold OK on the card with the remote, then [entry].
      Future<void> pick(WidgetTester tester, String entry) async {
        final title = onCard()!;
        tester.widget<PosterCard>(card(title)).onToggleFavorite!();
        await tester.pumpAndSettle();
        expect(find.text('Add to Favourites'), findsOneWidget);
        await tester.ensureVisible(find.text(entry));
        await tester.pumpAndSettle();
        await tester.tap(find.text(entry));
        await tester.pumpAndSettle();
        expect(onCard(), title, reason: 'the remote stays on the title');
      }

      /// The focused card is whole on screen, under the field.
      void seen(WidgetTester tester) {
        final box = tester.getRect(card(onCard()!));
        final list = tester.getRect(find.byKey(grid));
        expect(box.top, greaterThanOrEqualTo(list.top - 1), reason: onCard());
        expect(box.bottom, lessThanOrEqualTo(list.bottom + 1),
            reason: onCard());
      }

      int columns(WidgetTester tester) {
        final top = tester.getRect(card('Found 1')).top;
        var n = 1;
        while (card('Found ${n + 1}').evaluate().isNotEmpty &&
            (tester.getRect(card('Found ${n + 1}')).top - top).abs() < 1) {
          n++;
        }
        return n;
      }

      StorageService store(WidgetTester tester) =>
          Provider.of<StorageService>(tester.element(find.byType(TvHomeScreen)),
              listen: false);

      for (final movies in [true, false]) {
        final tab = movies ? 'Movies' : 'TV Shows';
        testWidgets(
            '$tab: hold OK switches, the remote on the same title; remembered '
            'for this tab only', (tester) async {
          await searched(tester, movies: movies);
          for (var i = 0; i < 9; i++) {
            await key(tester, LogicalKeyboardKey.arrowRight);
          }
          await key(tester, LogicalKeyboardKey.arrowDown);
          await key(tester, LogicalKeyboardKey.arrowRight);
          await key(tester, LogicalKeyboardKey.arrowRight);
          final title = onCard();
          expect(title, isNot('Found 1'));
          await pick(tester, 'Show results in a grid');
          expect(find.byKey(grid), findsOneWidget);
          expect(find.text(movies ? '40 movies' : '40 shows'), findsOneWidget);
          seen(tester);
          expect(store(tester).getTabSearchGrid(movies: movies), isTrue);
          expect(store(tester).getTabSearchGrid(movies: !movies), isFalse);
          // Far down the grid, then back to rows: the same title.
          for (var i = 0; i < 2; i++) {
            await key(tester, LogicalKeyboardKey.arrowDown);
          }
          final far = onCard();
          expect(far, isNot(title));
          await pick(tester, 'Show results in rows');
          expect(onCard(), far);
          expect(find.byKey(grid), findsNothing);
          final box = tester.getRect(card(far!));
          expect(box.left, greaterThanOrEqualTo(0));
          expect(box.right, lessThanOrEqualTo(960));
          expect(store(tester).getTabSearchGrid(movies: movies), isFalse);
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets(
          'the next search opens in the grid: its first title, also after '
          'scrolling; a page down and up', (tester) async {
        await searched(tester);
        await pick(tester, 'Show results in a grid');
        for (var i = 0; i < 4; i++) {
          await key(tester, LogicalKeyboardKey.arrowDown);
          seen(tester);
        }
        expect(card('Found 1').hitTestable(), findsNothing);
        final before = onCard();
        await key(tester, LogicalKeyboardKey.channelUp);
        expect(onCard(), isNot(before));
        seen(tester);
        await key(tester, LogicalKeyboardKey.channelDown);
        expect(onCard(), before);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byKey(grid), findsNothing);
        await searched(tester, open: false);
        expect(find.byKey(grid), findsOneWidget);
        seen(tester);
      });

      testWidgets('the remote in the grid: lines, edges, the last line',
          (tester) async {
        await searched(tester, size: const Size(1280, 720));
        await pick(tester, 'Show results in a grid');
        final n = columns(tester);
        expect(n, greaterThan(3));
        await key(tester, LogicalKeyboardKey.arrowDown);
        expect(onCard(), 'Found ${n + 1}');
        // The end of a line goes on to the next.
        await key(tester, LogicalKeyboardKey.arrowUp);
        for (var i = 0; i < n; i++) {
          await key(tester, LogicalKeyboardKey.arrowRight);
        }
        expect(onCard(), 'Found ${n + 1}');
        // Up from the top line = the field, Down = the first title.
        await key(tester, LogicalKeyboardKey.arrowUp);
        await key(tester, LogicalKeyboardKey.arrowUp);
        expect(focused(), 'tv-tab-search-field');
        await key(tester, LogicalKeyboardKey.arrowDown);
        expect(onCard(), 'Found 1');
        // Down to the end stops on the last line; the last title too.
        for (var i = 0; i < 15; i++) {
          await key(tester, LogicalKeyboardKey.arrowDown);
        }
        final last = (39 ~/ n) * n + 1;
        expect(onCard(), 'Found $last');
        for (var i = 0; i < n + 2; i++) {
          await key(tester, LogicalKeyboardKey.arrowRight);
        }
        expect(onCard(), 'Found 40');
        seen(tester);
        // A longer line above a shorter last one: Down = its last title.
        if (40 % n != 0) {
          await key(tester, LogicalKeyboardKey.arrowUp);
          for (var i = 0; i < n; i++) {
            if (onCard() == 'Found ${last - 1}') break;
            await key(tester, LogicalKeyboardKey.arrowRight);
          }
          expect(onCard(), 'Found ${last - 1}');
          await key(tester, LogicalKeyboardKey.arrowDown);
          expect(onCard(), 'Found 40');
        }
        // Left: along the line; held, it stops on the first column; a new
        // press = the groups, and Right = the field as before.
        await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowLeft);
        for (var i = 0; i < n + 5; i++) {
          await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowLeft);
          await tester.pump();
        }
        await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        expect(onCard(), 'Found $last');
        await key(tester, LogicalKeyboardKey.arrowLeft);
        expect(scope(), 'tv-col1');
        expect(tester.takeException(), isNull);
      });

      testWidgets("Back from a title's page lands on it, in the grid",
          (tester) async {
        await searched(tester);
        await pick(tester, 'Show results in a grid');
        for (var i = 0; i < 3; i++) {
          await key(tester, LogicalKeyboardKey.arrowDown);
        }
        await key(tester, LogicalKeyboardKey.arrowRight);
        final title = onCard();
        await key(tester, LogicalKeyboardKey.select);
        expect(find.byType(MovieDetailScreen), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(MovieDetailScreen), findsNothing);
        expect(onCard(), title);
        seen(tester);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the menu entry only on a search result', (tester) async {
        await pumpHome(tester, pill: false, whatsNew: false);
        await tester.tap(find.text('Movies').last);
        await tester.pumpAndSettle();
        tester
            .widget<PosterCard>(card('Action movie').first)
            .onToggleFavorite!();
        await tester.pumpAndSettle();
        expect(find.text('Add to Favourites'), findsOneWidget);
        expect(find.text('Show results in a grid'), findsNothing);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
      });

      testWidgets('1920 wide: as many columns as fit', (tester) async {
        await searched(tester, size: const Size(1920, 1080));
        await pick(tester, 'Show results in a grid');
        final n = columns(tester);
        final w = tester.getSize(card('Found 1')).width;
        final room = tester.getSize(find.byKey(grid)).width - 12;
        expect(n * w, lessThanOrEqualTo(room + 1));
        expect((n + 1) * w, greaterThan(room - 1));
        expect(tester.takeException(), isNull);
      });

      testWidgets('phone: a long press has the entry, the grid fits',
          (tester) async {
        _Playlist.search = () => Completer()..complete(many(true, 40));
        addTearDown(() => _Playlist.search = null);
        await pumpHome(tester,
            pill: false, size: const Size(390, 844), tv: false);
        await tester.tap(find.text('On Demand'));
        await tester.pumpAndSettle();
        if (find.byKey(const ValueKey('tv-tab-search')).evaluate().isEmpty) {
          await tester.tap(find.text('Movies').last);
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byKey(const ValueKey('tv-tab-search')));
        await tester.pumpAndSettle();
        await tester.enterText(input(), 'found');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        await tester.longPress(card('Found 2'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Show results in a grid'));
        await tester.tap(find.text('Show results in a grid'));
        await tester.pumpAndSettle();
        expect(find.byKey(grid), findsOneWidget);
        final n = columns(tester);
        expect(n, 3);
        expect(tester.getRect(card('Found $n')).right, lessThanOrEqualTo(390));
        // A swipe scrolls.
        await tester.drag(find.byKey(grid), const Offset(0, -600));
        await tester.pumpAndSettle();
        expect(card('Found 1').hitTestable(), findsNothing);
        await tester.longPress(card('Found ${n * 4 + 1}'));
        await tester.pumpAndSettle();
        expect(find.text('Show results in rows'), findsOneWidget);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        // (A phone: one tap opens; this test's own machine is a computer.)
        final under =
            tester.widget<PosterCard>(card('Found ${n * 4 + 1}').first);
        expect(under.tapToPreview, isFalse);
        under.onTap();
        await tester.pumpAndSettle();
        expect(find.byType(MovieDetailScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
      // Posters: Wide on a portrait phone (2026-12-18: it kept posters):
      // two 16:9 cards a line, smaller.
      testWidgets('phone, Wide: two wide cards a line', (tester) async {
        _Playlist.search = () => Completer()..complete(many(true, 40));
        addTearDown(() => _Playlist.search = null);
        await pumpHome(tester,
            pill: false, size: const Size(390, 844), tv: false, wide: true);
        await tester.tap(find.text('On Demand'));
        await tester.pumpAndSettle();
        if (find.byKey(const ValueKey('tv-tab-search')).evaluate().isEmpty) {
          await tester.tap(find.text('Movies').last);
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byKey(const ValueKey('tv-tab-search')));
        await tester.pumpAndSettle();
        await tester.enterText(input(), 'found');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(tester.widget<PosterCard>(card('Found 1')).wideStyle, isTrue,
            reason: 'the rows show wide cards');
        // (The row's second card is mostly past the edge.)
        await tester.longPress(card('Found 1'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Show results in a grid'));
        await tester.tap(find.text('Show results in a grid'));
        await tester.pumpAndSettle();
        expect(find.byKey(grid), findsOneWidget);
        expect(columns(tester), 2);
        final first = tester.widget<PosterCard>(card('Found 1'));
        expect(first.wideStyle, isTrue);
        expect(
            first.cardWidth / first.cardPosterHeight,
            closeTo(
                PosterCard.wideStyleWidth / PosterCard.wideStylePosterHeight,
                0.001));
        expect(tester.getRect(card('Found 2')).right, lessThanOrEqualTo(390));
        expect(tester.takeException(), isNull);
      });
    });

    testWidgets('not on the TV tab', (tester) async {
      await pumpHome(tester, pill: false);
      expect(find.byKey(const ValueKey('tv-tab-search')), findsNothing);
    });
  });
}
