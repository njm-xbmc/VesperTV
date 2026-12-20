// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/perf_diagnostics.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The owner's Homatics froze 7 s after Who's watching (LOG-CD29S7,
/// 2026-12-18): the live lists of four playlists were decoded on four
/// isolates at once, three of them for other profiles, and the UI waited
/// for the first to finish. They load one at a time now, the viewer's own
/// playlists first, and a call still completes with every list in.
class _DirStorage extends StorageService {
  _DirStorage(this.dir);
  final Directory dir;
  File _f(String name) => File('${dir.path}/$name.json');
  @override
  Future<String?> cacheFilePath(String name) async =>
      await _f(name).exists() ? _f(name).path : null;
  @override
  Future<String?> readCacheFile(String name) async =>
      await _f(name).exists() ? _f(name).readAsString() : null;
  @override
  Future<void> writeCacheFile(String name, String content) =>
      _f(name).writeAsString(content);
  @override
  Future<void> deleteCacheFile(String name) async {
    if (await _f(name).exists()) await _f(name).delete();
  }
}

/// id, channels. The shown one is third in the playlists' order.
const _lists = [('pa', 300), ('pb', 200), ('shown', 250), ('pd', 400)];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;
  late StorageService storage;
  late CatalogDatabase catalog;
  late PlaylistManager manager;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    temp = await Directory.systemTemp.createTemp('vesper_liveorder_');
    storage = _DirStorage(temp);
    await storage.init();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    catalog = CatalogDatabase(databasePath: '${temp.path}/catalog.db');
    var order = 0;
    final profiles = <PlaylistProfile>[];
    for (final (id, n) in _lists) {
      profiles.add(PlaylistProfile(
          id: id,
          name: id,
          mode: 'xtream',
          xtreamServer: 'http://h.invalid',
          xtreamUsername: 'u',
          xtreamPassword: 'p',
          sortOrder: order++,
          createdAt: DateTime(2026)));
      await storage.writeCacheFile(
          'xtream_live_categories_$id',
          jsonEncode([
            for (var g = 0; g < 5; g++) {'id': '$g', 'name': 'G$g'}
          ]));
      await storage.writeCacheFile('xtream_vod_categories_$id', '[]');
      await storage.writeCacheFile('xtream_series_categories_$id', '[]');
      await storage.writeCacheFile(
          'xtream_live_channels_$id',
          jsonEncode([
            for (var i = 0; i < n; i++)
              Channel(
                      id: '$id::xt_live_$i',
                      rawId: 'xt_live_$i',
                      playlistId: id,
                      name: 'Channel $i',
                      group: 'G${i % 5}',
                      url: 'http://h.invalid/live/u/p/$i.ts')
                  .toJson()
          ]));
    }
    await storage.setPlaylists(profiles);
    // Main sees one playlist; the other three are other profiles'.
    await storage.setPlaylistsOff({'pa', 'pb', 'pd'});
    manager = PlaylistManager(storage, catalog);
    await manager.init();
  });

  tearDown(() async {
    manager.dispose();
    await catalog.close();
    try {
      await temp.delete(recursive: true);
    } catch (_) {}
  });

  int loaded(String id) => manager.editorSession(id)!.liveChannels.length;

  test('the shown list comes first, the loads never overlap, all are in',
      () async {
    final readyOrder = <String>[];
    var mostAtOnce = 0;
    manager.addListener(() {
      // Each load notifies when it starts and when it ends, inside its task.
      final atOnce =
          PerfDiagnostics.activeJobs.where((j) => j == 'liveLoad').length;
      if (atOnce > mostAtOnce) mostAtOnce = atOnce;
      for (final (id, _) in _lists) {
        if (loaded(id) > 0 && !readyOrder.contains(id)) readyOrder.add(id);
      }
    });

    // Three callers at once, as the TV home's build, Home and the resume do.
    await Future.wait([
      manager.ensureLiveChannelsLoaded(),
      manager.ensureLiveChannelsLoaded(),
      manager.ensureShownLiveChannelsLoaded(),
    ]);

    expect(mostAtOnce, 1, reason: 'one list at a time');
    expect(readyOrder.first, 'shown');
    expect(readyOrder.toSet(), {'pa', 'pb', 'shown', 'pd'});
    for (final (id, n) in _lists) {
      expect(loaded(id), n, reason: '$id loaded once, in full');
    }
    expect(manager.visibleChannels(category: 'tv').length, 250);
  });

  test('the shown load completes before the others are in', () async {
    final shown = manager.ensureShownLiveChannelsLoaded();
    final all = manager.ensureLiveChannelsLoaded();
    await shown;
    expect(loaded('shown'), 250);
    expect(loaded('pd'), 0, reason: 'the last list still to come');
    await all;
    expect(loaded('pd'), 400);
  });

  test('a call during the run still waits for every list', () async {
    final first = manager.ensureLiveChannelsLoaded();
    await manager.ensureShownLiveChannelsLoaded();
    // Joins the run that is on its way through the other lists.
    await manager.ensureLiveChannelsLoaded();
    for (final (id, n) in _lists) {
      expect(loaded(id), n);
    }
    await first;
  });

  test('a profile that sees every playlist: all loaded, in playlist order',
      () async {
    await storage.setPlaylistsOff({});
    manager.applyActiveViewer();
    final order = <String>[];
    manager.addListener(() {
      for (final (id, _) in _lists) {
        if (loaded(id) > 0 && !order.contains(id)) order.add(id);
      }
    });
    await manager.ensureShownLiveChannelsLoaded();
    expect(order, ['pa', 'pb', 'shown', 'pd']);
  });
}
