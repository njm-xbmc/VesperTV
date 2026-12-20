import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart' hide group;
import 'package:flutter_test/flutter_test.dart' as ft show group;
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/m3u_group.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/screens/tv_home_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/guide_key.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/favorite_live_sort.dart';
import 'package:nox_iptv/utils/route_observer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'native_live_zap_test.dart' show ZapStorage;

/// Back from full screen left Favourites for the channel's own group, "9
/// times out of 10", sometimes on another channel (Thefibertek, Shield, and
/// the owner, 2026-12-14).
Channel _ch(String id, String group, {bool star = false, String list = 'p'}) =>
    Channel(
        id: '$list::$id',
        rawId: id,
        playlistId: list,
        name: 'Ch $id',
        group: group,
        isFavorite: star,
        url: 'https://example.com/$list/$id');

/// 100 starred channels (with some long names: taller rows), then a starred
/// group's 20 channels; the same channel from a second playlist too.
class _Playlist extends PlaylistManager {
  _Playlist(StorageService storage) : super(storage, CatalogDatabase());

  late List<Channel> starred = [
    for (var i = 0; i < 100; i++) _ch('s$i', 'Origin ${i % 7}', star: true),
    _ch('s5', 'Origin 5', star: true, list: 'q'),
  ];
  late final inGroup = [
    for (var i = 0; i < 20; i++) _ch('g$i', 'Entertainment'),
  ];
  late final outside = [for (var i = 0; i < 60; i++) _ch('o$i', 'News')];

  @override
  List<Channel> get channels => [...starred, ...inGroup, ...outside];
  @override
  List<M3uGroup> get tvGroups => [
        for (var i = 0; i < 7; i++)
          M3uGroup(title: 'Origin $i', playlistId: 'p', channels: const []),
        M3uGroup(title: 'Entertainment', playlistId: 'p', channels: inGroup),
        M3uGroup(title: 'News', playlistId: 'p', channels: outside),
      ];
  @override
  List<Channel> visibleChannels(
          {String? playlistId, String? groupTitle, required String category}) =>
      [
        for (final c in channels)
          if (groupTitle == null || c.group == groupTitle) c
      ];
  @override
  String liveGroupOf(Channel channel) => channel.group;
  @override
  List<Channel> get favoriteLiveChannels => starred;
  @override
  List<Channel> get favoriteLiveChannelsWithGroups => [...starred, ...inGroup];
  @override
  bool isPlaylistEnabled(String playlistId) => true;
}

/// Plays nothing: only says what plays.
class _Playback extends PlaybackService {
  _Playback(super.storage, super.playlist);
  @override
  Future<void> play(Channel channel,
      {bool recordHistory = true, bool switchSource = false}) async {
    currentChannel = channel;
    notifyListeners();
  }
}

class _Epg extends EpgService {
  _Epg(super.storage);

  /// The programmes on now moved by this: a guide update replaced them.
  Duration shift = Duration.zero;
  final _now = DateTime.now();
  final _lists = <(String, Duration), List<EpgProgram>>{};
  @override
  List<EpgProgram> getPrograms(String channelId) =>
      _lists[(channelId, shift)] ??= [
        EpgProgram(
            channelId: channelId,
            title: 'On $channelId',
            start: _now.subtract(const Duration(minutes: 20) + shift),
            stop: _now.add(const Duration(hours: 1) + shift)),
      ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PlaybackService playback;
  late _Playlist playlist;
  late AppPreferences prefs;
  late _Epg epg;

  Future<void> pumpHome(WidgetTester tester, String view,
      {Channel? playing}) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
            'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
            (_) async => const StandardMessageCodec().encodeMessage([null]));
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({AppConstants.keyShowClock: false});
    final storage = ZapStorage();
    await storage.init();
    prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = true;
    prefs.guideViewMode = view;
    playlist = _Playlist(storage);
    playback = _Playback(storage, playlist)..currentChannel = playing;
    epg = _Epg(storage);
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
    await tester.pump(const Duration(seconds: 20));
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
  }

  /// The group the groups column marks as shown.
  String? group(WidgetTester tester) {
    for (final w in tester.widgetList(find.byWidgetPredicate((w) =>
        w.runtimeType.toString() == '_SelectableRow' &&
        (w as dynamic).selected == true))) {
      final label = (w as dynamic).label as String?;
      if (label != null && !label.startsWith('Ch ') && label != 'TV') {
        return label;
      }
    }
    return null;
  }

  /// The channel whose row holds the remote.
  String? row() {
    final ctx = FocusManager.instance.primaryFocus?.context;
    if (ctx == null) return null;
    String? found;
    void visit(Element e) {
      if (found != null) return;
      if (e.widget case Text(:final data?)) {
        found = RegExp(r'^(?:On|Ch) (\w+)$').firstMatch(data)?.group(1);
      }
      e.visitChildren(visit);
    }

    visit(ctx as Element);
    return found;
  }

  /// Full screen on [from], where the channel becomes [to], then Back.
  Future<void> fullScreen(WidgetTester tester, Channel from,
      {Channel? to, void Function()? during}) async {
    playback.currentChannel = from;
    playback.notifyListeners();
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    playback.setFullscreenActive(true);
    unawaited(nav.push(MaterialPageRoute<void>(
        builder: (_) => const Scaffold(backgroundColor: Colors.black))));
    await tester.pumpAndSettle();
    if (to != null) {
      playback.currentChannel = to;
      playback.notifyListeners();
      await tester.pumpAndSettle();
    }
    if (during != null) {
      during();
      await tester.pumpAndSettle();
    }
    nav.pop();
    await tester.pumpAndSettle();
    playback.setFullscreenActive(false);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  for (final view in ['live', 'timeline']) {
    group0('$view:', () {
      testWidgets('a channel of a starred group stays in Favourites',
          (tester) async {
        await pumpHome(tester, view);
        for (final i in [0, 7, 19]) {
          await fullScreen(tester, playlist.inGroup[i]);
          expect(group(tester), 'Favourites', reason: 'g$i');
          expect(row(), 'g$i');
        }
      });

      testWidgets('a starred channel anywhere in a long list gets the remote',
          (tester) async {
        await pumpHome(tester, view);
        for (final i in [0, 50, 99, 3, 72]) {
          await fullScreen(tester, playlist.starred[i]);
          expect(group(tester), 'Favourites', reason: 's$i');
          expect(row(), 's$i');
        }
      });

      testWidgets('its copy from another playlist: that copy\'s own row',
          (tester) async {
        await pumpHome(tester, view);
        for (final c in [playlist.starred[5], playlist.starred[100]]) {
          await fullScreen(tester, c);
          expect(group(tester), 'Favourites');
          expect(row(), 's5');
          // Which of the two: the row right after it.
          final f = FocusManager.instance.primaryFocus!.rect;
          final after = c.playlistId == 'q' ? 'Ch g0' : 'Ch s6';
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          expect(row(), after.substring(3), reason: 'from $f');
        }
      });

      testWidgets('changed in full screen: inside Favourites, then outside',
          (tester) async {
        await pumpHome(tester, view);
        await fullScreen(tester, playlist.starred[2], to: playlist.inGroup[9]);
        expect((group(tester), row()), ('Favourites', 'g9'));
        await fullScreen(tester, playlist.starred[2], to: playlist.outside[45]);
        expect(group(tester), isNot('Favourites'));
        expect(row(), 'o45', reason: 'its own group, its own row');
      });

      testWidgets('sorted Z-A with the playlists mixed', (tester) async {
        await pumpHome(tester, view);
        prefs.setMixFavoritePlaylists(true);
        await playlist.setFavoriteLiveSort(FavoriteLiveSort.zToA);
        await tester.pumpAndSettle();
        await fullScreen(tester, playlist.starred[1]);
        expect((group(tester), row()), ('Favourites', 's1'));
        await fullScreen(tester, playlist.inGroup[4]);
        expect((group(tester), row()), ('Favourites', 'g4'));
      });

      testWidgets('nothing plays any more: the group stays', (tester) async {
        await pumpHome(tester, view);
        playback.currentChannel = playlist.starred[4];
        final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
        playback.setFullscreenActive(true);
        unawaited(nav.push(MaterialPageRoute<void>(
            builder: (_) => const Scaffold(backgroundColor: Colors.black))));
        await tester.pumpAndSettle();
        playback.currentChannel = null;
        nav.pop();
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 1));
        expect(group(tester), 'Favourites');
      });

      testWidgets('the launch\'s full-screen resume of a starred channel',
          (tester) async {
        await pumpHome(tester, view, playing: playlist.starred[60]);
        GuideKey.showPlayingGroupOnHome();
        await tester.pumpAndSettle();
        await fullScreen(tester, playlist.starred[60]);
        expect((group(tester), row()), ('Favourites', 's60'));
      });
    });
  }

  testWidgets('a guide update behind full screen never pulls the remote back',
      (tester) async {
    await pumpHome(tester, 'timeline');
    await fullScreen(tester, playlist.starred[1]);
    expect(row(), 's1');
    epg.shift = const Duration(minutes: 5);
    await fullScreen(tester, playlist.starred[1], to: playlist.starred[4]);
    expect(row(), 's4', reason: 's1, still on screen, had the remote');
  });

  for (final view in ['live', 'timeline']) {
    testWidgets('$view: Favourites shown after a launch stays the list',
        (tester) async {
      // The launch's resume leaves no group picked: Favourites only showed
      // because a starred channel played.
      await pumpHome(tester, view, playing: playlist.starred[2]);
      GuideKey.showPlayingGroupOnHome();
      await tester.pumpAndSettle();
      await fullScreen(tester, playlist.starred[2]);
      expect((group(tester), row()), ('Favourites', 's2'));
      // OK on the next one (preview), full screen, CH+ to a channel that is
      // there through its starred group.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(playback.currentChannel?.name, 'Ch s3');
      expect(playback.zapList?.length, 121);
      await fullScreen(tester, playlist.starred[3], to: playlist.inGroup[3]);
      expect((group(tester), row()), ('Favourites', 'g3'));
    });
  }

  for (final view in ['live', 'timeline']) {
    testWidgets('$view: the list refreshed behind full screen: same row',
        (tester) async {
      await pumpHome(tester, view);
      final playing = playlist.starred[30];
      await fullScreen(tester, playing, during: () {
        // New objects, same ids, as an hourly live-list refresh makes.
        playlist.starred = [for (final c in playlist.starred) c.copyWith()];
        playlist.notifyListeners();
      });
      expect((group(tester), row()), ('Favourites', 's30'));
    });

    testWidgets(
        '$view: a refresh gave the playing channel another id: the '
        'group stays', (tester) async {
      await pumpHome(tester, view);
      await fullScreen(tester, playlist.starred[30], during: () {
        // Another channel now carries its EPG id ([Channel.withUniqueIds]).
        playlist.starred = [
          for (final c in playlist.starred)
            c.rawId == 's30' ? c.copyWith(id: 'p::s30#9', rawId: 's30#9') : c
        ];
        playlist.notifyListeners();
      });
      expect(group(tester), 'Favourites');
    });
  }

  testWidgets('a guide filter that leaves the new channel out is cleared',
      (tester) async {
    await pumpHome(tester, 'timeline');
    await tester.tap(find.bySemanticsLabel('Search channels').first);
    await tester.pumpAndSettle();
    for (final k in ['S', '1']) {
      await tester.tap(find.text(k).first);
      await tester.pumpAndSettle();
    }
    expect(find.text('Ch s2'), findsNothing);
    await fullScreen(tester, playlist.starred[1], to: playlist.starred[12]);
    expect(row(), 's12', reason: 'still matches: the filter stays');
    expect(find.text('Ch s2'), findsNothing);
    await fullScreen(tester, playlist.starred[1], to: playlist.starred[30]);
    expect((group(tester), row()), ('Favourites', 's30'));
  });

  test('a star counts by the group the TV lists the channel in', () async {
    SharedPreferences.setMockInitialValues({});
    final temp = await Directory.systemTemp.createTemp('vesper_fav_return_');
    addTearDown(() => temp.delete(recursive: true));
    final storage = ZapStorage();
    await storage.init();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final catalog = CatalogDatabase(databasePath: '${temp.path}/catalog.db');
    addTearDown(catalog.close);
    final manager = PlaylistManager(storage, catalog);
    addTearDown(manager.dispose);
    final file = File('${temp.path}/home.m3u');
    await file.writeAsString([
      '#EXTM3U',
      '#EXTINF:-1 tvg-id="cnn" group-title="NEWS",CNN',
      'http://x/cnn.ts',
      '#EXTINF:-1 tvg-id="oxy" group-title="HIDDEN",Oxygen',
      'http://x/oxy.ts',
      '#EXTINF:-1 tvg-id="tlc" group-title="HIDDEN",TLC',
      'http://x/tlc.ts',
      '',
    ].join('\n'));
    await manager.addPlaylist(PlaylistProfile(
        id: 'home',
        name: 'home',
        mode: 'm3u',
        m3uUrl: Uri.file(file.path).toString(),
        enabled: true,
        sortOrder: 0,
        createdAt: DateTime(2026)));
    await manager.loadPlaylist('home');
    for (final c in manager.channels.toList()) {
      await manager.toggleFavorite(c);
    }
    await manager.moveChannelToGroup(
        manager.channels.firstWhere((c) => c.name == 'Oxygen'), 'Mine');
    await manager.setGroupHidden('home', 'HIDDEN', true);
    List<String> names(List<Channel> l) => [for (final c in l) c.name];
    expect(names(manager.favoriteLiveChannelsWithGroups), ['CNN', 'Oxygen'],
        reason: 'what Favourites lists: moved out of the hidden group');
    expect(names(manager.favoriteLiveChannels), ['CNN', 'Oxygen']);
  });
}

void group0(String name, void Function() body) => ft.group(name, body);
