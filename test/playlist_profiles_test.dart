import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/sync_merge.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Playlists per profile (owner, 2026-12-01: "I enabled two playlist on my
/// main profile and they got enabled on my wife's profile"). The Settings
/// switch changes the profile in use only; a playlist off for a profile is
/// hidden everywhere for it and keeps loading while another profile uses it.
class _DirStorage extends StorageService {
  _DirStorage(this.dir);
  final Directory dir;
  @override
  Future<String> rawCachePath(String name, String ext) async =>
      '${dir.path}/$name.$ext';
  @override
  Future<String?> cacheFilePath(String name) async {
    final f = File('${dir.path}/$name.json');
    return await f.exists() ? f.path : null;
  }

  @override
  Future<void> writeCacheFile(String name, String content) =>
      File('${dir.path}/$name.json').writeAsString(content);

  @override
  Future<void> deleteCacheFile(String name) async {
    final f = File('${dir.path}/$name.json');
    if (await f.exists()) await f.delete();
  }
}

ViewerProfile _viewer(String id, {bool kids = false}) => ViewerProfile(
    id: id,
    name: id,
    colorIndex: 1,
    isRestricted: kids,
    createdAt: DateTime(2026));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PlaylistManager manager;
  late StorageService storage;
  const main = AppConstants.mainViewerId;

  Future<void> addList(Directory temp, String id, String channel,
      {bool enabled = true}) async {
    final file = File('${temp.path}/$id.m3u');
    await file.writeAsString([
      '#EXTM3U',
      '#EXTINF:-1 tvg-id="$id-1" group-title="NEWS",$channel',
      'http://x/$id.ts',
      '',
    ].join('\n'));
    await manager.addPlaylist(PlaylistProfile(
        id: id,
        name: id,
        mode: 'm3u',
        m3uUrl: Uri.file(file.path).toString(),
        enabled: enabled,
        sortOrder: id == 'home' ? 0 : 1,
        createdAt: DateTime(2026)));
    await manager.loadPlaylist(id);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final temp = await Directory.systemTemp.createTemp('vesper_pl_profiles_');
    addTearDown(() => temp.delete(recursive: true));
    storage = _DirStorage(temp);
    await storage.init();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final catalog = CatalogDatabase(databasePath: '${temp.path}/catalog.db');
    addTearDown(catalog.close);
    manager = PlaylistManager(storage, catalog);
    addTearDown(manager.dispose);
    await storage.setViewerProfiles([ViewerProfile.main(), _viewer('wife')]);
    await addList(temp, 'home', 'CNN');
    await addList(temp, 'sports', 'TSN', enabled: false);
  });

  Future<void> switchTo(String viewer) async {
    await storage.setActiveViewerId(viewer);
    manager.applyActiveViewer();
  }

  List<String> names() =>
      [for (final c in manager.visibleChannels(category: 'tv')) c.name];

  test('turning a playlist on in one profile leaves the other alone', () async {
    expect(names(), ['CNN']);
    await manager.setPlaylistShown('sports', true);
    expect(manager.isPlaylistLoaded('sports'), isTrue,
        reason: 'it loads now: a profile uses it');
    expect(manager.isPlaylistEnabled('sports'), isTrue);
    expect(names(), unorderedEquals(['CNN', 'TSN']));
    expect(manager.playlistViewers('sports'), {main});

    await switchTo('wife');
    expect(manager.isPlaylistEnabled('sports'), isFalse);
    expect(names(), ['CNN'], reason: 'the bug: it showed up for her too');
    expect([for (final p in manager.shownProfiles) p.id], ['home']);
    expect(manager.isPlaylistLoaded('sports'), isTrue);
  });

  test('off in the last profile that used it = off for the household',
      () async {
    await manager.setPlaylistShown('sports', true);
    await manager.setPlaylistShown('sports', false);
    expect(manager.isPlaylistLoaded('sports'), isFalse,
        reason: 'nobody uses it: it stops loading (frees the stream slot)');
    expect(storage.getPlaylistsOff(viewerId: 'wife'), isEmpty,
        reason: 'each profile\'s own choice is cleared with it');
    expect(manager.playlistViewers('sports'), isEmpty);
  });

  test('off in one profile keeps it on for the others', () async {
    await switchTo('wife');
    await manager.setPlaylistShown('home', false);
    expect(manager.isPlaylistEnabled('home'), isFalse);
    expect(manager.visibleChannels(category: 'tv'), isEmpty);
    expect(manager.isPlaylistLoaded('home'), isTrue);
    expect(manager.liveViewSignature(), isNot(0));
    // Recall lists and the computers' / Apple player leave it out.
    expect(manager.isPlaylistOffForViewer('home'), isTrue);
    expect(manager.isPlaylistOffForViewer('sports'), isFalse,
        reason: 'off for the household is not this profile\'s own choice');
    await switchTo(main);
    expect(manager.isPlaylistOffForViewer('home'), isFalse);
    expect(manager.isPlaylistEnabled('home'), isTrue);
    expect(names(), ['CNN']);
  });

  // Profile-first sync step 5: Add Playlist's "Just me".
  test('a playlist that belongs to one profile shows to that profile only',
      () async {
    await manager.setPlaylistOwner('home', 'wife');
    expect(manager.playlistOwner('home'), 'wife');
    expect(storage.getPlaylists().firstWhere((p) => p.id == 'home').owner,
        'wife');
    expect(names(), isEmpty, reason: "Main doesn't see the wife's playlist");
    expect(manager.isPlaylistEnabled('home'), isFalse);
    expect(manager.isPlaylistOffForViewer('home'), isTrue);
    expect(manager.playlistViewers('home'), {'wife'});
    expect(manager.isPlaylistLoaded('home'), isTrue);
    await switchTo('wife');
    expect(names(), ['CNN']);
    expect([for (final p in manager.shownProfiles) p.id], ['home']);
    // Everyone's again.
    await manager.setPlaylistOwner('home', null);
    await switchTo(main);
    expect(names(), ['CNN']);
    expect(storage.getPlaylists().firstWhere((p) => p.id == 'home').owner,
        isNull);
  });

  test('the Profiles row picks exactly who sees it', () async {
    await storage.setViewerProfiles(
        [ViewerProfile.main(), _viewer('wife'), _viewer('kid', kids: true)]);
    await manager.setPlaylistProfiles('sports', {'wife', 'kid'});
    expect(manager.isPlaylistLoaded('sports'), isTrue);
    expect(manager.playlistViewers('sports'), {'wife', 'kid'});
    expect(manager.isPlaylistEnabled('sports'), isFalse, reason: 'Main');
    expect(storage.getPlaylistsOff(viewerId: main), {'sports'});
    await manager.setPlaylistProfiles('sports', {});
    expect(manager.isPlaylistLoaded('sports'), isFalse);
    expect(storage.getPlaylistsOff(viewerId: main), isEmpty);
  });

  test('the TV redraws when the profile\'s playlists change', () async {
    final before = manager.liveViewSignature();
    await switchTo('wife');
    final wife = manager.liveViewSignature();
    await manager.setPlaylistShown('home', false);
    expect(manager.liveViewSignature(), isNot(wife));
    expect(before, isNot(wife), reason: 'the viewer is in it already');
  });

  test('a new profile keeps a playlist some regular profile has off', () async {
    await manager.setPlaylistShown('sports', true); // Main only.
    await storage.copyMainToViewer('vp1', const {}, restricted: false);
    expect(storage.getPlaylistsOff(viewerId: 'vp1'), {'sports'});
  });

  test('a deleted playlist leaves no one\'s list', () async {
    // Deleting asks for the app's folder (a copied M3U file).
    final folder = await Directory.systemTemp.createTemp('vesper_pl_files_');
    addTearDown(() => folder.delete(recursive: true));
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => folder.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await manager.setPlaylistShown('sports', true);
    expect(storage.getPlaylistsOff(viewerId: 'wife'), {'sports'});
    await manager.removePlaylist('sports');
    expect(storage.getPlaylistsOff(viewerId: 'wife'), isEmpty);
  });

  test('one profile: the switch works as it always did', () async {
    await storage.setViewerProfiles([ViewerProfile.main()]);
    await manager.setPlaylistShown('sports', true);
    expect(manager.isPlaylistLoaded('sports'), isTrue);
    expect(storage.getPlaylistsOff(viewerId: main), isEmpty);
    await manager.setPlaylistShown('home', false);
    expect(manager.isPlaylistLoaded('home'), isFalse);
  });

  test('synced: the list follows a playlist id matched on another device', () {
    Map<String, Object?> tagged(Object v) =>
        {'t': v is List ? 'l' : 's', 'v': v};
    Map<String, Object?> pl(String id) => {
          'id': id,
          'name': 'Home',
          'mode': 'xtream',
          'xtreamServer': 'https://example.invalid',
          'xtreamUsername': 'Viewer',
          'xtreamPassword': 'fixture-only',
        };
    final local = {
      AppConstants.keyPlaylists: tagged(jsonEncode([pl('local')])),
      '${AppConstants.keyPlaylistsOff}${AppConstants.viewerKeySuffix}wife':
          tagged(['local']),
    };
    final remote = {
      AppConstants.keyPlaylists: tagged(jsonEncode([pl('remote')])),
    };
    final out = matchSyncPlaylists(local, remote);
    expect(
        (out['${AppConstants.keyPlaylistsOff}${AppConstants.viewerKeySuffix}wife']
            as Map)['v'],
        ['remote']);
    expect(StorageService.isLiveSyncKey(AppConstants.keyPlaylistsOff), isTrue);
  });
}
