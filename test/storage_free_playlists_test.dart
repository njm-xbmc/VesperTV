import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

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
}

/// Storage > Free space from turned-off playlists (only from that button):
/// a playlist no profile uses loses its catalog rows, one that is gone too,
/// a turned-on one keeps everything.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('only turned-off and gone playlists lose their catalog', () async {
    SharedPreferences.setMockInitialValues({});
    final temp = await Directory.systemTemp.createTemp('vesper_free_');
    addTearDown(() => temp.delete(recursive: true));
    final storage = _DirStorage(temp);
    await storage.init();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final catalog = CatalogDatabase(databasePath: '${temp.path}/catalog.db');
    addTearDown(catalog.close);
    final manager = PlaylistManager(storage, catalog);
    addTearDown(manager.dispose);
    for (final (id, enabled) in [('home', true), ('sports', false)]) {
      final file = File('${temp.path}/$id.m3u');
      await file.writeAsString('#EXTM3U\n#EXTINF:-1 tvg-id="$id-1" '
          'group-title="NEWS",$id\nhttp://x/$id.ts\n');
      await manager.addPlaylist(PlaylistProfile(
          id: id,
          name: id,
          mode: 'm3u',
          m3uUrl: Uri.file(file.path).toString(),
          enabled: enabled,
          sortOrder: enabled ? 0 : 1,
          createdAt: DateTime(2026)));
    }
    Future<void> rows(String playlist) =>
        catalog.upsertVodCategory(playlist, 'Movies', [
          for (var i = 0; i < 50; i++)
            Channel(
                id: '$playlist::m$i',
                rawId: 'm$i',
                playlistId: playlist,
                name: 'Movie $i',
                group: 'Movies',
                url: 'http://x/$i.mkv',
                onDemand: true)
        ]);
    await rows('home');
    await rows('sports');
    await rows('removed-long-ago');

    final idle = await manager.idleCatalogPlaylists();
    expect(idle.off, {'sports'});
    expect(idle.gone, {'removed-long-ago'});

    expect(await manager.freeTurnedOffPlaylists(), 2);
    final left = await catalog.rowsPerPlaylist();
    expect(left, {'home': 50});
    // Still listed, still off: it downloads again when turned back on.
    expect(storage.getPlaylists().map((p) => p.id), contains('sports'));
  });
}
