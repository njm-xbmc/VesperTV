import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/m3u_group.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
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
import 'package:nox_iptv/utils/live_group_sort.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Owner, 2026-11-29: a switch to hide the TV tab's History group, Hide in
/// hold OK > Select…, and the Select bar says "Hold OK: see options".

/// The TV screen's live column, with hiding done in memory.
class _Live extends PlaylistManager {
  _Live(StorageService storage) : super(storage, CatalogDatabase());

  static Channel _ch(String id, String name) => Channel(
      id: 'p::$id',
      rawId: id,
      playlistId: 'p',
      name: name,
      group: 'Liga',
      url: 'https://example.com/$id');

  final all = [for (var i = 1; i <= 5; i++) _ch('a$i', 'Liga $i')];
  final hidden = <String>{};
  List<Channel> get shown => [
        for (final c in all)
          if (!hidden.contains(c.rawId)) c
      ];
  List<Channel>? lastHidden;

  @override
  List<Channel> get channels => shown;

  /// Live groups in the column's order (Select… on groups moves them).
  List<String> groupNames = ['Liga', 'Bravo', 'Charlie'];
  List<String>? lastGroupOrder;
  List<String>? lastChannelOrder;

  @override
  List<M3uGroup> get tvGroups => [
        for (final t in groupNames)
          M3uGroup(
              title: t,
              playlistId: 'p',
              channels: t == 'Liga' ? shown : const []),
      ];

  @override
  Future<void> reorderShownGroups(
      String playlistId, String type, List<String> shownNow) async {
    lastGroupOrder = shownNow;
    groupNames = shownNow;
    notifyListeners();
  }

  @override
  Future<bool> setChannelOrder(
      String playlistId, String group, List<String> ids) async {
    lastChannelOrder = ids;
    final byId = {for (final c in all) c.id: c};
    all
      ..clear()
      ..addAll([for (final id in ids) byId[id]!]);
    notifyListeners();
    return true;
  }

  @override
  List<Channel> visibleChannels(
          {String? playlistId, String? groupTitle, required String category}) =>
      [
        for (final c in shown)
          if (groupTitle == null || c.group == groupTitle) c
      ];

  @override
  Future<int> setChannelsHidden(Iterable<Channel> channels, bool hide) async {
    lastHidden = channels.toList();
    hidden.addAll(channels.map((c) => c.rawId));
    notifyListeners();
    return lastHidden!.length;
  }

  @override
  int liveViewSignature() => Object.hash(super.liveViewSignature(),
      hidden.length, Object.hashAll(groupNames), Object.hashAll(all));
}

class _NoGuide extends EpgService {
  _NoGuide(super.storage);

  @override
  List<EpgProgram> getPrograms(String channelId) => [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PlaylistManager.setChannelsHidden (real playlists)', () {
    late PlaylistManager manager;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final temp = await Directory.systemTemp.createTemp('vesper_sel_hide_');
      addTearDown(() => temp.delete(recursive: true));
      final file = File('${temp.path}/list.m3u');
      await file.writeAsString([
        '#EXTM3U',
        for (var i = 1; i <= 4; i++) ...[
          '#EXTINF:-1 tvg-id="c$i" group-title="NEWS",News $i',
          'http://x/$i.ts',
        ],
        '',
      ].join('\n'));
      final storage = StorageService();
      await storage.init();
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final catalog = CatalogDatabase(databasePath: '${temp.path}/catalog.db');
      addTearDown(catalog.close);
      manager = PlaylistManager(storage, catalog);
      addTearDown(manager.dispose);
      await manager.addPlaylist(PlaylistProfile(
          id: 'p',
          name: 'Home',
          mode: 'm3u',
          m3uUrl: Uri.file(file.path).toString(),
          sortOrder: 0,
          createdAt: DateTime(2026)));
      await manager.loadPlaylist('p');
    });

    List<String> names() =>
        [for (final c in manager.visibleChannels(category: 'tv')) c.name];

    test('hides the ticked channels in one go, and back', () async {
      final ticked = manager
          .visibleChannels(category: 'tv')
          .where((c) => c.name == 'News 2' || c.name == 'News 3')
          .toList();
      var notifies = 0;
      manager.addListener(() => notifies++);
      expect(await manager.setChannelsHidden(ticked, true), 2);
      expect(notifies, 1, reason: 'one save, one redraw');
      expect(names(), ['News 1', 'News 4']);
      expect(manager.hiddenChannelsFor('p').map((c) => c.name),
          unorderedEquals(['News 2', 'News 3']),
          reason: 'listed in Settings > Hidden Channels');
      expect(await manager.setChannelsHidden(ticked, true), 0,
          reason: 'already hidden');
      expect(await manager.setChannelsHidden(ticked, false), 2);
      expect(names(), ['News 1', 'News 2', 'News 3', 'News 4']);
    });
  });

  group('the TV screen', () {
    setUp(() {
      DeviceTypeService.television = true;
      addTearDown(() => DeviceTypeService.television = false);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMessageHandler(
              'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
              (_) async => const StandardMessageCodec().encodeMessage([null]));
    });

    Future<(_Live, AppPreferences)> pumpHome(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues(
          {AppConstants.keyShowClock: false});
      final storage = StorageService();
      await storage.init();
      final prefs = AppPreferences(storage);
      await prefs.init();
      prefs.isTelevision = true;
      prefs.guideViewMode = 'live';
      prefs.keepGroupsOpen = true;
      final playlist = _Live(storage);
      final playback = PlaybackService(storage, playlist);
      final epg = _NoGuide(storage);
      final viewers = ViewerProfileService(storage, playlist, playback);
      await tester.pumpWidget(MultiProvider(providers: [
        Provider.value(value: storage),
        ChangeNotifierProvider.value(value: prefs),
        ChangeNotifierProvider<PlaylistManager>.value(value: playlist),
        ChangeNotifierProvider.value(value: playback),
        ChangeNotifierProvider<EpgService>.value(value: epg),
        ChangeNotifierProvider.value(value: viewers),
      ], child: const MaterialApp(home: TvHomeScreen())));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 16));
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        playback.dispose();
        viewers.dispose();
        playlist.dispose();
        prefs.dispose();
        epg.dispose();
        await tester.pump();
      });
      return (playlist, prefs);
    }

    Future<void> settle(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
    }

    Finder row(String label) => find.descendant(
        of: find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == '_SelectableRow'),
        matching: find.text(label));

    Finder groupRow(String label) => find.descendant(
        of: find
            .byWidgetPredicate((w) => w.runtimeType.toString() == '_GroupRow'),
        matching: find.text(label));

    Future<void> focus(WidgetTester tester, String label,
        {bool group = false}) async {
      Focus.of(tester.element((group ? groupRow(label) : row(label)).first))
          .requestFocus();
      await settle(tester);
    }

    Future<void> press(WidgetTester tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await settle(tester);
    }

    Future<void> hold(WidgetTester tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      await settle(tester);
    }

    Future<void> tapMenu(WidgetTester tester, String text) async {
      final f = find.text(text).last;
      await tester.ensureVisible(f);
      await tester.tap(f);
      await settle(tester);
    }

    /// The label of the row the remote is on, if it's a row.
    String? focusedRow() {
      final ctx = FocusManager.instance.primaryFocus?.context;
      if (ctx == null) return null;
      String? label;
      ctx.visitAncestorElements((e) {
        if (e.widget.runtimeType.toString() == '_SelectableRow') {
          final texts = find
              .descendant(
                  of: find.byWidget(e.widget), matching: find.byType(Text))
              .evaluate()
              .map((t) => (t.widget as Text).data)
              .whereType<String>();
          label = texts.isEmpty ? null : texts.first;
          return false;
        }
        return true;
      });
      return label;
    }

    testWidgets('History group: shown by default, gone with the switch off',
        (tester) async {
      final (_, prefs) = await pumpHome(tester);
      expect(row('History'), findsOneWidget);
      expect(prefs.hideHistoryGroup, isFalse);

      prefs.setHideHistoryGroup(true);
      await settle(tester);
      expect(row('History'), findsNothing);
      expect(row('Favourites'), findsOneWidget, reason: 'the rest stays');

      prefs.setHideHistoryGroup(false);
      await settle(tester);
      expect(row('History'), findsOneWidget);
    });

    testWidgets(
        'Select…: the bar says "see options", Hide these channels hides the '
        'ticked ones and the remote stays on the list', (tester) async {
      final (playlist, _) = await pumpHome(tester);
      await focus(tester, 'Liga', group: true);
      await press(tester);
      expect(row('Liga 2'), findsOneWidget);

      // Hold OK on Liga 2 > Select… (it starts ticked), OK ticks Liga 3.
      await focus(tester, 'Liga 2');
      await hold(tester);
      await tapMenu(tester, 'Select…');
      expect(find.textContaining('Hold OK: see options'), findsOneWidget);
      expect(find.textContaining('Hold OK: add them'), findsNothing);
      await focus(tester, 'Liga 3');
      await press(tester);
      expect(find.textContaining('2 selected'), findsOneWidget);

      // Hold OK = the options, with Hide.
      await hold(tester);
      expect(find.text('Add to Favourites'), findsOneWidget);
      expect(find.text('Add to group…'), findsOneWidget);
      await tapMenu(tester, 'Hide these channels');

      expect(playlist.lastHidden?.map((c) => c.name),
          unorderedEquals(['Liga 2', 'Liga 3']));
      expect(row('Liga 2'), findsNothing);
      expect(row('Liga 3'), findsNothing);
      expect(row('Liga 4'), findsOneWidget);
      expect(find.textContaining('2 hidden'), findsOneWidget);
      expect(find.textContaining('selected · OK: tick'), findsNothing,
          reason: 'selecting ended');
      expect(focusedRow(), isIn(['Liga 1', 'Liga 4', 'Liga 5']),
          reason: 'the remote stays on the channel list, never on nothing');
    });

    testWidgets(
        'Select…: Move to Top / Move down move the ticked channels together',
        (tester) async {
      final (playlist, _) = await pumpHome(tester);
      await focus(tester, 'Liga', group: true);
      await press(tester);
      await focus(tester, 'Liga 3');
      await hold(tester);
      await tapMenu(tester, 'Select…');
      await focus(tester, 'Liga 5');
      await press(tester);
      await hold(tester);
      expect(find.text('Move up'), findsOneWidget);
      expect(find.text('Move down'), findsOneWidget);
      expect(find.text('Move to group…'), findsOneWidget);
      await tapMenu(tester, 'Move to Top');
      expect(playlist.lastChannelOrder,
          ['p::a3', 'p::a5', 'p::a1', 'p::a2', 'p::a4']);
      expect(find.textContaining('2 selected'), findsOneWidget,
          reason: 'still selecting: press again to go on');
      await hold(tester);
      await tapMenu(tester, 'Move down');
      expect(playlist.lastChannelOrder,
          ['p::a1', 'p::a3', 'p::a5', 'p::a2', 'p::a4']);
    });

    testWidgets('Select… on the groups: tick two, Move to Top', (tester) async {
      final (playlist, _) = await pumpHome(tester);
      await focus(tester, 'Charlie', group: true);
      await hold(tester);
      await tapMenu(tester, 'Select…');
      expect(find.textContaining('1 selected'), findsOneWidget);
      await focus(tester, 'Bravo', group: true);
      await press(tester);
      expect(find.textContaining('2 selected'), findsOneWidget,
          reason: 'OK ticks a group instead of opening it');
      await hold(tester);
      expect(find.text('Hide these groups'), findsOneWidget);
      await tapMenu(tester, 'Move to Top');
      expect(playlist.lastGroupOrder, ['Bravo', 'Charlie', 'Liga']);
      // Back ends it.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.textContaining('selected · OK: tick'), findsNothing);
    });

    testWidgets('groups sorted A–Z: nothing moves, it says why',
        (tester) async {
      final (playlist, prefs) = await pumpHome(tester);
      prefs.setLiveGroupSort(LiveGroupSort.aToZ);
      await settle(tester);
      await focus(tester, 'Charlie', group: true);
      await hold(tester);
      await tapMenu(tester, 'Select…');
      await hold(tester);
      await tapMenu(tester, 'Move up');
      expect(playlist.lastGroupOrder, isNull);
      expect(find.text('Groups are sorted A–Z: switch to Provider order to move.'),
          findsOneWidget);
    });
  });
}
