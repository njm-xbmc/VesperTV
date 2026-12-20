import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/m3u_group.dart';
import 'package:nox_iptv/screens/tv_home_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/user_vod_groups.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/route_observer.dart';
import 'package:nox_iptv/widgets/poster_card.dart';
import 'package:nox_iptv/widgets/section_label.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'native_live_zap_test.dart' show ZapStorage;
import 'wide_guide_back_test.dart' show GuideEpg, MovieGuidePlaylist;

/// The own groups' rows show their titles (from the films the fake lists);
/// the groups themselves are the real ones (PlaylistManager / UserVodGroups).
class _OwnGroupsPlaylist extends MovieGuidePlaylist {
  _OwnGroupsPlaylist(super.storage);

  @override
  Future<void> ensureVodGroupRows(String kind) async {}

  @override
  List<Object> vodGroupItems(String kind, String title) => [
        for (final c in movies)
          if (vodGroupNamed(kind, title)?.contains(kind, c.id) ?? false) c
      ];

  @override
  List<M3uGroup> visibleCatalogCategories(String kind,
          {bool catalogOnly = true}) =>
      vodGroups;
}

/// Own Movies / TV Shows groups on the TV (owner, 2026-12-18: an AI sorts
/// titles into "Netflix"...): a row of posters near Favourites, an entry in
/// the groups column, hold OK on a title = Remove from {group}.
void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
            'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
            (_) async => const StandardMessageCodec().encodeMessage([null]));
  });

  Future<_OwnGroupsPlaylist> pumpMovies(WidgetTester tester,
      {bool hideCategories = false, bool fromStorage = false}) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({AppConstants.keyShowClock: false});
    final storage = ZapStorage();
    await storage.init();
    lastStorage = storage;
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = true;
    prefs.guideViewMode = 'timeline';
    prefs.guideFullVideo = false;
    final playlist = _OwnGroupsPlaylist(storage);
    await playlist
        .addToVodGroup('vod', 'Netflix', ['p::xt_vod_0', 'p::xt_vod_3']);
    if (hideCategories) await playlist.setVodCategoriesHidden('vod', true);
    if (fromStorage) {
      // A restart: the groups are only in storage, read again on first use
      // (owner, 2026-12-19: gone after a restart, back after an AI listed
      // them). This fake never loads rows, so only the column can ask.
      await tester.pump(const Duration(milliseconds: 50));
      expect(storage.getMyVodGroups(), contains('Netflix'),
          reason: 'saved before the restart');
      playlist.applyActiveViewer();
      expect(playlist.vodGroupsOf('vod'), isEmpty, reason: 'not read yet');
    }
    final playback = PlaybackService(storage, playlist);
    final epg = GuideEpg(storage);
    final viewers = ViewerProfileService(storage, playlist, playback);
    await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<StorageService>.value(value: storage),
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
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 16));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 20));
      playback.dispose();
      viewers.dispose();
      playlist.dispose();
      prefs.dispose();
      epg.dispose();
      await tester.pump();
    });
    final movies = find.byWidgetPredicate((w) =>
        w.runtimeType.toString() == '_SelectableRow' &&
        ((w as dynamic).focusNode as FocusNode?)?.debugLabel ==
            'tv-tab-Movies');
    ((tester.widget(movies) as dynamic).focusNode as FocusNode).requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    // What's New is the first rail entry: All shows the poster rows.
    await tester.tap(railRow('All'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    return playlist;
  }

  testWidgets('after a restart the groups column reads the saved groups',
      (tester) async {
    final playlist = await pumpMovies(tester, fromStorage: true);
    expect(playlist.vodGroupsOf('vod').map((g) => g.title), ['Netflix']);
    expect(groupRow('Netflix'), findsOneWidget);
  });

  testWidgets('a row of its titles near Favourites, an entry in the groups',
      (tester) async {
    await pumpMovies(tester);
    expect(groupRow('Netflix'), findsOneWidget);
    expect(find.widgetWithText(SectionLabel, 'Netflix (2)'), findsOneWidget);
    // Above the provider's categories, still there with their titles.
    expect(
        tester.getTopLeft(find.widgetWithText(SectionLabel, 'Netflix (2)')).dy,
        lessThan(tester
            .getTopLeft(find.widgetWithText(SectionLabel, 'Movie group 0 (1)'))
            .dy));
    expect(poster('Film 0'), findsNWidgets(2),
        reason: 'copied: in Netflix and in its category');
  });

  testWidgets('hold OK on a title: Remove from Netflix first, it leaves',
      (tester) async {
    final playlist = await pumpMovies(tester);
    await tester.longPress(poster('Film 0').first);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Remove from Netflix'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Remove from Netflix')).dy,
        lessThan(tester.getTopLeft(find.text('Add to Favourites')).dy));
    await tester.tap(find.text('Remove from Netflix'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(playlist.vodGroupNamed('vod', 'Netflix')!.count, 1);
    expect(find.widgetWithText(SectionLabel, 'Netflix (1)'), findsOneWidget);
    expect(poster('Film 0'), findsOneWidget, reason: 'still in its category');
  });

  // Own groups by hand (owner, 2026-12-19), not only by an AI.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  /// The groups as they are saved (what the next start reads).
  UserVodGroups saved(PlaylistManager playlist) =>
      UserVodGroups.decode(lastStorage.getMyVodGroups());

  Future<void> typeGroupName(WidgetTester tester, String name) async {
    // The TV's gated field: OK opens typing.
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    tester.testTextInput.enterText(name);
    await tester.pump();
    await tester.tap(find.text('Create'));
    await settle(tester);
  }

  testWidgets('hold OK on a title > Add to group… > a group: copied in, saved',
      (tester) async {
    final playlist = await pumpMovies(tester);
    await playlist.createVodGroup('vod', 'Kids');
    await settle(tester);
    await tester.longPress(poster('Film 0').first);
    await settle(tester);
    await tester.tap(find.text('Add to group…'));
    await settle(tester);
    expect(find.text('Add Film 0 to'), findsOneWidget);
    // In Netflix already: a check there.
    expect(
        find.descendant(
            of: find.widgetWithText(Row, 'Netflix'),
            matching: find.byIcon(Icons.check)),
        findsOneWidget);
    await tester.tap(find.text('Kids').last);
    await settle(tester);
    expect(
        playlist.vodGroupNamed('vod', 'Kids')!.contains('vod', 'p::xt_vod_0'),
        isTrue);
    expect(find.text('Added to Kids'), findsOneWidget);
    final stored = saved(playlist).of('vod');
    expect(stored.named('Kids')!.contains('vod', 'p::xt_vod_0'), isTrue,
        reason: 'saved: there after a restart');
    expect(stored.named('Netflix')!.contains('vod', 'p::xt_vod_0'), isTrue,
        reason: 'in several groups');

    // Again into Netflix: it is in already, nothing doubles.
    await tester.longPress(poster('Film 0').first);
    await settle(tester);
    await tester.tap(find.text('Add to group…'));
    await settle(tester);
    await tester.tap(find.text('Netflix').last);
    await settle(tester);
    expect(find.text('Already in Netflix'), findsOneWidget);
    expect(playlist.vodGroupNamed('vod', 'Netflix')!.count, 2);
  });

  testWidgets('Add to group… > New group…: made by hand (no auto), saved',
      (tester) async {
    final playlist = await pumpMovies(tester);
    await tester.longPress(poster('Film 0').first);
    await settle(tester);
    await tester.tap(find.text('Add to group…'));
    await settle(tester);
    await tester.tap(find.text('New group…'));
    await settle(tester);
    await typeGroupName(tester, 'Weekend');
    final g = playlist.vodGroupNamed('vod', 'Weekend')!;
    expect(g.contains('vod', 'p::xt_vod_0'), isTrue);
    expect(g.auto, isNull, reason: 'the streaming sort keeps hand-made groups');
    final stored = saved(playlist).of('vod').named('Weekend')!;
    expect((stored.auto, stored.contains('vod', 'p::xt_vod_0')), (null, true));
  });

  testWidgets('hold OK on All > New group…: an empty own group',
      (tester) async {
    final playlist = await pumpMovies(tester);
    await tester.longPress(railRow('All'));
    await settle(tester);
    await tester.tap(find.text('New group…'));
    await settle(tester);
    await typeGroupName(tester, 'Date night');
    final g = playlist.vodGroupNamed('vod', 'Date night')!;
    expect((g.count, g.auto), (0, null));
    expect(saved(playlist).of('vod').named('Date night'), isNotNull);
    expect(groupRow('Date night'), findsOneWidget);
  });

  testWidgets('hold OK on a category > New group…', (tester) async {
    final playlist = await pumpMovies(tester);
    await tester.longPress(groupRow('Movie group 0'));
    await settle(tester);
    await tester.tap(find.text('New group…'));
    await settle(tester);
    await typeGroupName(tester, 'Classics');
    expect(playlist.vodGroupNamed('vod', 'Classics'), isNotNull);
  });

  testWidgets('hold OK on the group: Rename… and Delete', (tester) async {
    final playlist = await pumpMovies(tester, hideCategories: true);
    // Hide the provider's categories: only the own group's row.
    expect(
        find.widgetWithText(SectionLabel, 'Movie group 0 (1)'), findsNothing);
    expect(find.widgetWithText(SectionLabel, 'Netflix (2)'), findsOneWidget);
    await tester.longPress(groupRow('Netflix'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Rename…'), findsOneWidget);
    expect(find.text('Expand catalog'), findsOneWidget);
    expect(find.text("Show the provider's categories again"), findsOneWidget);
    await tester.tap(find.text("Show the provider's categories again"));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(playlist.vodCategoriesHidden('vod'), isFalse);
    expect(
        find.widgetWithText(SectionLabel, 'Movie group 0 (1)'), findsOneWidget);

    await tester.longPress(groupRow('Netflix'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.tap(find.text('Delete this group'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(playlist.vodGroupTitles('vod'), isEmpty);
    expect(groupRow('Netflix'), findsNothing);
  });
}

late StorageService lastStorage;

/// The groups rail's entry [label] (not the tabs column's row).
Finder railRow(String label) => find.byWidgetPredicate((w) =>
    w.runtimeType.toString() == '_SelectableRow' &&
    (w as dynamic).label == label &&
    !(((w as dynamic).focusNode as FocusNode?)?.debugLabel ?? '')
        .startsWith('tv-tab-'));

Finder groupRow(String label) => find.byWidgetPredicate((w) =>
    w.runtimeType.toString() == '_GroupRow' && (w as dynamic).label == label);

/// A poster (not the hero over the rows).
Finder poster(String title) =>
    find.descendant(of: find.byType(PosterCard), matching: find.text(title));
