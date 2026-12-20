// A playlist that belongs to one profile (profile-first sync, step 5,
// 2026-12-17): Add Playlist's question, Playlist Manager's Belongs to row,
// and Sports Trak's Preferred playlist leaving another profile's out.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/screens/settings/playlist_owner.dart';
import 'package:nox_iptv/screens/settings/settings_menu_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/widgets/tv_menu_tile.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Playlists extends PlaylistManager {
  _Playlists(StorageService storage) : super(storage, CatalogDatabase());
  final owners = <String, String?>{};
  final sets = <(String, String?)>[];

  @override
  String? playlistOwner(String playlistId) => owners[playlistId];

  @override
  Future<void> setPlaylistOwner(String playlistId, String? viewerId) async {
    sets.add((playlistId, viewerId));
    owners[playlistId] = viewerId;
    notifyListeners();
  }
}

PlaylistProfile profile(String id, {String? owner}) => PlaylistProfile(
    id: id,
    name: 'Provider $id',
    mode: 'm3u',
    enabled: true,
    sortOrder: 0,
    createdAt: DateTime.utc(2026),
    owner: owner);

void main() {
  late StorageService storage;
  late _Playlists playlists;
  late ViewerProfileService viewers;

  Future<void> pump(WidgetTester tester, Widget home,
      {bool twoProfiles = true}) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    L10n.code = 'en';
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage)..isTelevision = true;
    await prefs.init();
    playlists = _Playlists(storage);
    viewers = ViewerProfileService(
        storage, playlists, PlaybackService(storage, playlists));
    if (twoProfiles) {
      await viewers.createProfile(
          name: 'Bella', colorIndex: 2, isRestricted: false);
    }
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider.value(value: storage),
        ChangeNotifierProvider.value(value: prefs),
        ChangeNotifierProvider<PlaylistManager>.value(value: playlists),
        ChangeNotifierProvider.value(value: viewers),
      ],
      child: MaterialApp(theme: ThemeData.dark(), home: home),
    ));
    await tester.pumpAndSettle();
  }

  Finder tile(String title) => find.widgetWithText(TvMenuTile, title);

  Widget asker() => Builder(
      builder: (context) => Scaffold(
          body: TextButton(
              onPressed: () => askPlaylistOwner(
                  context, context.read<PlaylistManager>() as _Playlists, 'p1'),
              child: const Text('save'))));

  testWidgets('Add Playlist asks who it is for: Everyone focused, Just me',
      (tester) async {
    await pump(tester, asker());
    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();
    expect(find.text('Who is this playlist for?'), findsOneWidget);
    expect(tester.widget<TvMenuTile>(tile('Everyone in this home')).autofocus,
        isTrue);
    await tester.tap(tile('Just me (Main)'));
    await tester.pumpAndSettle();
    expect(playlists.sets, [('p1', 'main')]);
  });

  testWidgets('Everyone or Back leaves the playlist for everyone',
      (tester) async {
    await pump(tester, asker());
    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();
    await tester.tap(tile('Everyone in this home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(playlists.sets, isEmpty);
  });

  testWidgets('one profile: no question', (tester) async {
    await pump(tester, asker(), twoProfiles: false);
    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();
    expect(find.text('Who is this playlist for?'), findsNothing);
    expect(playlists.sets, isEmpty);
  });

  testWidgets('Belongs to: Everyone, then a profile, then back to everyone',
      (tester) async {
    await pump(
        tester, const Scaffold(body: PlaylistOwnerRow(playlistId: 'p1')));
    expect(find.text('Everyone in this home'), findsOneWidget);
    await tester.tap(find.text('Belongs to'));
    await tester.pumpAndSettle();
    expect(tile('Main'), findsOneWidget);
    expect(tile('Bella'), findsOneWidget);
    await tester.tap(tile('Bella'));
    await tester.pumpAndSettle();
    expect(playlists.sets.last, ('p1', viewers.profiles.last.id));
    expect(find.text('Bella'), findsOneWidget);
    await tester.tap(find.text('Belongs to'));
    await tester.pumpAndSettle();
    expect(tester.widget<TvMenuTile>(tile('Bella')).autofocus, isTrue);
    await tester.tap(tile('Everyone in this home'));
    await tester.pumpAndSettle();
    expect(playlists.sets.last, ('p1', null));
  });

  testWidgets(
      "Sports Trak's Preferred playlist leaves out another profile's own",
      (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    L10n.code = 'en';
    SharedPreferences.setMockInitialValues({});
    final store = StorageService();
    await store.init();
    await store.setPlaylists([
      profile('a'),
      profile('mine', owner: 'main'),
      profile('theirs', owner: 'someone-else'),
    ]);
    final prefs = AppPreferences(store);
    await prefs.init();
    addTearDown(prefs.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider.value(value: store),
        ChangeNotifierProvider.value(value: prefs),
      ],
      child: MaterialApp(
          theme: ThemeData.dark(),
          home: const SettingsCategoryScreen(categoryId: 'sports')),
    ));
    await tester.pumpAndSettle();
    final row = find.byKey(const ValueKey('setting-sports_playlist'));
    await tester.scrollUntilVisible(row, 160,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text('Provider a'), findsWidgets);
    expect(find.text('Provider mine'), findsWidgets);
    expect(find.text('Provider theirs'), findsNothing);
  });
}
