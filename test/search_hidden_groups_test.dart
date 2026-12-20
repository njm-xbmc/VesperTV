import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Settings > Appearance > Live TV > Search in hidden groups (owner,
/// 2026-12-17: "a toggle to allow search to look through hidden groups" +
/// "Even the ai could if search in hidden groups is mentioned"): Search's
/// channels also come from hidden groups; channels hidden one by one and
/// PIN-locked groups stay out; never on a kids profile.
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PlaylistManager manager;
  late StorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final temp = await Directory.systemTemp.createTemp('vesper_search_hidden_');
    addTearDown(() => temp.delete(recursive: true));
    final file = File('${temp.path}/list.m3u');
    await file.writeAsString([
      '#EXTM3U',
      '#EXTINF:-1 tvg-id="tsn1" group-title="SPORTS",TSN 1',
      'http://x/1.ts',
      '#EXTINF:-1 tvg-id="rds" group-title="SPORTS",RDS',
      'http://x/2.ts',
      '#EXTINF:-1 tvg-id="espn01" group-title="EVENTS",ESPN+ 01',
      'http://x/3.ts',
      '#EXTINF:-1 tvg-id="espn02" group-title="EVENTS",ESPN+ 02',
      'http://x/4.ts',
      '#EXTINF:-1 tvg-id="cnn" group-title="NEWS",CNN',
      'http://x/5.ts',
      '',
    ].join('\n'));
    storage = _DirStorage(temp);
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
    // A group hidden to keep the TV tidy, and one channel hidden by hand
    // in a shown group and one in the hidden group.
    await manager.setGroupHidden('p', 'EVENTS', true);
    Channel named(String name) => manager
        .visibleChannels(category: 'tv')
        .followedBy(manager.hiddenLiveChannels())
        .firstWhere((c) => c.name == name);
    await manager.toggleChannelHidden(named('RDS'));
    await manager.toggleChannelHidden(named('ESPN+ 02'));
  });

  List<String> names(List<Channel> list) => [for (final c in list) c.name];

  test('off (the default): Search sees only what the TV shows', () {
    expect(storage.getSearchHiddenGroups(), isFalse);
    expect(manager.searchesHiddenGroups, isFalse);
    expect(names(manager.searchChannels()), ['TSN 1', 'CNN']);
  });

  test('on: hidden groups are searched, channels hidden one by one are not',
      () async {
    await storage.setSearchHiddenGroups(true);
    expect(manager.searchesHiddenGroups, isTrue);
    final channels = manager.searchChannels();
    expect(names(channels), ['TSN 1', 'CNN', 'ESPN+ 01']);
    expect({for (final c in channels) c.id}, hasLength(channels.length));
    expect(manager.isInHiddenGroup(channels.last), isTrue);
    // The TV and Sports Trak are unchanged.
    expect(names(manager.visibleChannels(category: 'tv')), ['TSN 1', 'CNN']);
    expect(names(manager.sportsChannels()), ['TSN 1', 'CNN']);
  });

  test('the AI asks for hidden groups with the setting off', () {
    expect(names(manager.searchChannels(hiddenGroups: true)),
        ['TSN 1', 'CNN', 'ESPN+ 01']);
    expect(names(manager.searchChannels()), ['TSN 1', 'CNN'],
        reason: 'one ask, the setting stays off');
  });

  test('a PIN-locked group stays out', () async {
    await storage.setSearchHiddenGroups(true);
    // Hidden AND locked: the lock wins.
    await manager.setGroupLocked('p', 'EVENTS', true);
    expect(names(manager.searchChannels()), ['TSN 1', 'CNN']);
    expect(names(manager.searchChannels(hiddenGroups: true)), ['TSN 1', 'CNN']);
  });

  test('a kids profile never searches hidden groups', () async {
    await storage.setViewerProfiles([
      ViewerProfile.main(),
      ViewerProfile(
          id: 'kid',
          name: 'Kid',
          colorIndex: 1,
          isRestricted: true,
          createdAt: DateTime(2026)),
    ]);
    await storage.setActiveViewerId('kid');
    await storage.setShownGroups('p', {'SPORTS'});
    await storage.setSearchHiddenGroups(true);
    manager.applyActiveViewer();
    expect(manager.searchesHiddenGroups, isFalse);
    expect(names(manager.searchChannels()),
        names(manager.visibleChannels(category: 'tv')));
    expect(names(manager.searchChannels(hiddenGroups: true)),
        names(manager.visibleChannels(category: 'tv')),
        reason: 'not even when an AI asks');
  });

  test('saved for each viewer', () async {
    await storage.setSearchHiddenGroups(true);
    await storage.setActiveViewerId('other');
    expect(storage.getSearchHiddenGroups(), isFalse);
  });
}
