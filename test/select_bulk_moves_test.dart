import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/bulk_move.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Select… > Move up / Move down / Move to top (owner, 2026-12-19): ticked
/// channels or groups move together, in their order, and stay there after a
/// restart.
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

  group('bulkMove', () {
    const items = ['a', 'b', 'c', 'd', 'e'];

    test('up: each ticked one place up, a block together, the top stays', () {
      expect(
          bulkMove(items, {'c', 'e'}, BulkMove.up), ['a', 'c', 'b', 'e', 'd']);
      expect(
          bulkMove(items, {'c', 'd'}, BulkMove.up), ['a', 'c', 'd', 'b', 'e']);
      expect(
          bulkMove(items, {'a', 'c'}, BulkMove.up), ['a', 'c', 'b', 'd', 'e'],
          reason: 'a is at the top already');
    });

    test('down and top', () {
      expect(bulkMove(items, {'a', 'c'}, BulkMove.down),
          ['b', 'a', 'd', 'c', 'e']);
      expect(bulkMove(items, {'d', 'e'}, BulkMove.down), items,
          reason: 'already at the bottom');
      expect(
          bulkMove(items, {'d', 'b'}, BulkMove.top), ['b', 'd', 'a', 'c', 'e'],
          reason: 'in their own order');
    });

    test('what isn\'t shown keeps its slot', () {
      expect(
          withShownOrder(
              ['a', 'H', 'b', 'c'], ['a', 'b', 'c'], ['b', 'a', 'c']),
          ['b', 'H', 'a', 'c']);
    });
  });

  group('saved, real playlist', () {
    late Directory temp;
    late File file;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      temp = await Directory.systemTemp.createTemp('vesper_bulk_');
      addTearDown(() => temp.delete(recursive: true));
      file = File('${temp.path}/list.m3u');
      final groups = ['G1', 'G2', 'G3', 'G4', 'G5'];
      await file.writeAsString([
        '#EXTM3U',
        for (final g in groups)
          for (var i = 1; i <= 3; i++) ...[
            '#EXTINF:-1 tvg-id="$g$i" group-title="$g",$g ch$i',
            'http://x/$g$i.ts',
          ],
        '',
      ].join('\n'));
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    /// A manager on the saved state (a restart reads it again).
    Future<PlaylistManager> open({bool add = false}) async {
      final storage = _DirStorage(temp);
      await storage.init();
      final catalog = CatalogDatabase(
          databasePath:
              '${temp.path}/catalog-${DateTime.now().microsecondsSinceEpoch}.db');
      addTearDown(catalog.close);
      final manager = PlaylistManager(storage, catalog);
      addTearDown(manager.dispose);
      if (add) {
        await manager.addPlaylist(PlaylistProfile(
            id: 'p',
            name: 'Home',
            mode: 'm3u',
            m3uUrl: Uri.file(file.path).toString(),
            sortOrder: 0,
            createdAt: DateTime(2026)));
      } else {
        await manager.init();
      }
      await manager.loadPlaylist('p');
      return manager;
    }

    List<String> groupsOf(PlaylistManager m) =>
        [for (final g in m.tvGroups) g.title];

    test('groups: G2 + G4 up, then to the top; hidden G3 keeps its slot',
        () async {
      var m = await open(add: true);
      await m.setGroupHidden('p', 'G3', true);
      final before = m.liveViewSignature();
      final shown = [
        for (final g in m.tvGroups)
          if (!g.isHidden) g.title
      ];
      expect(shown, ['G1', 'G2', 'G4', 'G5']);
      await m.reorderShownGroups(
          'p', 'tv', bulkMove(shown, {'G2', 'G4'}, BulkMove.up));
      // Shown G1 G2 G4 G5 -> G2 G4 G1 G5 (each one shown place up); hidden
      // G3 stays in its slot.
      expect(groupsOf(m), ['G2', 'G4', 'G3', 'G1', 'G5']);
      expect(m.liveViewSignature(), isNot(before),
          reason: 'the TV tab redraws (CLAUDE.md §10 (18))');
      await m.reorderShownGroups('p', 'tv',
          bulkMove(['G2', 'G4', 'G1', 'G5'], {'G5', 'G1'}, BulkMove.top));
      expect(groupsOf(m), ['G1', 'G5', 'G3', 'G2', 'G4']);
      // After a restart: read back from storage.
      m = await open();
      expect(groupsOf(m), ['G1', 'G5', 'G3', 'G2', 'G4']);
      expect(m.tvGroups.firstWhere((g) => g.title == 'G3').isHidden, isTrue);
    });

    test('channels: two ticked to the top of their group, kept after a restart',
        () async {
      var m = await open(add: true);
      List<String> names(PlaylistManager m) => [
            for (final c in m.visibleChannels(groupTitle: 'G1', category: 'tv'))
              c.name
          ];
      final shown = m.visibleChannels(groupTitle: 'G1', category: 'tv');
      final before = m.liveViewSignature();
      final ids = [for (final c in shown) c.id];
      final picked = {shown[1].id, shown[2].id};
      await m.setChannelOrder('p', 'G1', bulkMove(ids, picked, BulkMove.top));
      expect(names(m), ['G1 ch2', 'G1 ch3', 'G1 ch1']);
      expect(m.liveViewSignature(), isNot(before));
      await m.setChannelOrder(
          'p',
          'G1',
          bulkMove([
            for (final c in m.visibleChannels(groupTitle: 'G1', category: 'tv'))
              c.id
          ], {
            shown[0].id
          }, BulkMove.up));
      expect(names(m), ['G1 ch2', 'G1 ch1', 'G1 ch3']);
      m = await open();
      expect(names(m), ['G1 ch2', 'G1 ch1', 'G1 ch3']);
    });

    test('favourites: two ticked to the top, kept after a restart', () async {
      var m = await open(add: true);
      final all = m.visibleChannels(category: 'tv');
      await m.setLiveFavorites(all.take(4), true);
      List<String> favs(PlaylistManager m) =>
          [for (final c in m.orderedFavoriteLiveChannels()) c.name];
      final ids = [for (final c in m.orderedFavoriteLiveChannels()) c.id];
      final before = m.liveViewSignature();
      await m.orderFavoriteLiveChannels(
          bulkMove(ids, {ids[2], ids[3]}, BulkMove.top));
      expect(favs(m), ['G1 ch3', 'G2 ch1', 'G1 ch1', 'G1 ch2']);
      expect(m.liveViewSignature(), isNot(before));
      m = await open();
      expect(favs(m), ['G1 ch3', 'G2 ch1', 'G1 ch1', 'G1 ch2']);
    });
  });
}
