import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/cloud_transfer.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The owner's phone (LOG-3C4VEC, 2026-12-14): the box turned Main's
/// playlists on, the phone pulled that live, the owner turned one of them
/// off again on the phone, and after the next cold start the phone pushed
/// the list from BEFORE the pull: the box's change was undone everywhere.
class _MemoryStore implements SyncStore {
  SyncState? state;
  @override
  Future<SyncState?> load() async => state;
  @override
  Future<void> save(SyncState? s) async => state = s;
}

/// The box: another device on the same sync.
class _Device implements SyncData {
  final values = <String, Object?>{};
  final store = _MemoryStore();
  late final engine = SyncEngine(store, this, newestFirst: isHistoryKey);
  @override
  Future<Map<String, Object?>> exportForSync() async => Map.of(values);
  @override
  Future<void> applySyncChanges(
      Map<String, Object?> changed, Set<String> removed) async {
    values
      ..removeWhere((k, _) => removed.contains(k))
      ..addAll(changed);
  }
}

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

ViewerProfile _viewer(String id) => ViewerProfile(
    id: id,
    name: id,
    colorIndex: 1,
    isRestricted: false,
    createdAt: DateTime(2026));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Process? relay;
  Directory? vault;

  setUpAll(() async {
    HttpOverrides.global = null;
    vault = await Directory.systemTemp.createTemp('sync_vault');
    const port = 18941;
    for (final exe in ['python3', 'python']) {
      try {
        relay = await Process.start(exe, [
          'tools/pair_relay/relay.py'
        ], environment: {
          'PAIR_PORT': '$port',
          'PAIR_PAGE': 'assets/pair/pair.html',
          'PAIR_VAULT_DIR': vault!.path,
          'PAIR_SYNC_REQUIRE_DEVICE': '0',
        });
        break;
      } on ProcessException {
        continue;
      }
    }
    cloudTransferBase = 'http://127.0.0.1:$port';
    for (var n = 0; n < 50; n++) {
      try {
        final s = await Socket.connect('127.0.0.1', port);
        s.destroy();
        return;
      } catch (_) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
    relay?.kill();
    relay = null;
  });

  tearDownAll(() async {
    relay?.kill();
    await vault?.delete(recursive: true);
  });

  test(
      'a list pulled live, then one playlist turned off here, survives the '
      'next cold start (LOG-3C4VEC)', () async {
    if (relay == null) return markTestSkipped('python not found');
    SharedPreferences.setMockInitialValues({});
    final temp = await Directory.systemTemp.createTemp('vesper_sync_revert_');
    addTearDown(() => temp.delete(recursive: true));
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    const off = AppConstants.keyPlaylistsOff; // Main's: no viewer suffix

    // The phone: 4 profiles, 3 playlists Main doesn't show (the others do).
    final storage = _DirStorage(temp);
    await storage.init();
    await storage.setViewerProfiles([
      ViewerProfile.main(),
      _viewer('wife'),
      _viewer('kid'),
      _viewer('gran')
    ]);
    final catalog = CatalogDatabase(databasePath: '${temp.path}/catalog.db');
    addTearDown(catalog.close);
    var manager = PlaylistManager(storage, catalog);
    for (final (i, id) in ['ott', 'blck', 'nox'].indexed) {
      final file = File('${temp.path}/$id.m3u');
      await file.writeAsString('#EXTM3U\n'
          '#EXTINF:-1 tvg-id="$id-1" group-title="NEWS",$id one\n'
          'http://x/$id.ts\n');
      await manager.addPlaylist(PlaylistProfile(
          id: id,
          name: id,
          mode: 'm3u',
          m3uUrl: Uri.file(file.path).toString(),
          enabled: true,
          sortOrder: i,
          createdAt: DateTime(2026)));
      await manager.loadPlaylist(id);
    }
    await storage.setPlaylistsOff({'ott', 'blck', 'nox'});
    manager.applyActiveViewer();

    final store = _MemoryStore();
    final phone = CloudSyncService(storage, store: store);
    await phone.init();
    await phone.setUp();
    final code = (await phone.recoveryCode())!;
    phone.onApplied = (_) => manager.applyActiveViewer();
    phone.startAutomatic();

    // The box joins. El Capitain turns Main's three playlists on one by
    // one; the box syncs after the first (21:55:28), the phone pulls that
    // (21:55:45), the other two follow, and the last one empties Main's
    // list: no key at all (setPlaylistsOff with nothing in it).
    final box = _Device();
    await box.engine.start(parseSyncRecoveryCode(code)!);
    await box.engine.sync();
    expect(box.values[off], {
      't': 'l',
      'v': ['blck', 'nox', 'ott']
    });
    // A playlists change too (held on the running phone until its launch).
    final lists = (jsonDecode(
                (box.values[AppConstants.keyPlaylists] as Map)['v'] as String)
            as List)
        .cast<Map<String, Object?>>();
    lists.first['name'] = 'ott renamed on the box';
    box.values[AppConstants.keyPlaylists] = {'t': 's', 'v': jsonEncode(lists)};
    box.values[off] = {
      't': 'l',
      'v': ['nox', 'ott']
    };
    await box.engine.sync();

    await phone.syncNow();
    expect(storage.getPlaylistsOff(), {'nox', 'ott'});
    expect(phone.restartNeeded, isTrue);

    box.values.remove(off);
    await box.engine.sync();

    // 21:56:00 on the phone (before it hears of the other two): only
    // Blcktv off for Main, on top of what it pulled.
    await manager.setPlaylistShown('blck', false);
    expect(storage.getPlaylistsOff(), {'blck', 'nox', 'ott'});
    // The app leaves the screen before its 2-minute upload.
    phone.dispose();
    manager.dispose();

    // 22:00:40 cold start (Fast startup): held settings, the services,
    // the pull behind the launch, then the own changes go up.
    final storage2 = _DirStorage(temp);
    await storage2.init();
    final relaunched = CloudSyncService(storage2, store: store);
    await relaunched.applyHeldBeforeLoad();
    expect(storage2.getPlaylistsOff(), {'blck', 'nox', 'ott'},
        reason: 'nothing pulled yet: the phone\'s own list');
    manager = PlaylistManager(storage2, catalog);
    addTearDown(manager.dispose);
    await manager.init();
    relaunched.onApplied = (_) => manager.applyActiveViewer();
    relaunched.startAutomatic();
    await relaunched.initAndPullAfterLaunch();
    await relaunched.pushPending();
    addTearDown(relaunched.dispose);
    expect(storage2.getPlaylistsOff(), {'blck'},
        reason: 'the box turned OTT and nox on; the phone turned Blcktv off');

    // 22:01:59 the box pulls: only Blcktv is off for Main (it had all
    // three off again, LOG-3C4VEC).
    await box.engine.sync();
    expect(box.values[off], {
      't': 'l',
      'v': ['blck']
    });
  });
}
