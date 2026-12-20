// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// "What this device syncs": the parts table and the engine's pass-through
// (SyncEngine.skipKey / takeSynced), two and three devices on the local relay.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart' show isHistoryKey;
import 'package:nox_iptv/services/cloud_transfer.dart';
import 'package:nox_iptv/services/sync_parts.dart';
import 'package:nox_iptv/utils/constants.dart';

class _MemoryStore implements SyncStore {
  SyncState? state;
  @override
  Future<SyncState?> load() async => state;
  @override
  Future<void> save(SyncState? s) async => state = s;
}

class _Device implements SyncData {
  _Device(this.values);
  final Map<String, Object?> values;
  final store = _MemoryStore();
  late final engine = SyncEngine(store, this,
      newestFirst: isHistoryKey, keepWhenMissing: (k) => k.startsWith('file:'));
  int writes = 0;

  void off(Set<SyncPart> parts) => engine.skipKey = syncSkipFor(parts);

  @override
  Future<Map<String, Object?>> exportForSync() async => Map.of(values);

  @override
  Future<void> applySyncChanges(
      Map<String, Object?> changed, Set<String> removed) async {
    writes++;
    values
      ..removeWhere((k, _) => removed.contains(k))
      ..addAll(changed);
  }
}

Map<String, Object?> i(int v) => {'t': 'i', 'v': v};
Map<String, Object?> s(String v) => {'t': 's', 'v': v};

// A position (Watch history), a palette (Appearance), the profiles (always).
const pos = '${AppConstants.keyLastPositionPrefix}ep1';
const look = AppConstants.keyPosterLook;
const profiles = AppConstants.keyViewerProfiles;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('parts table', () {
    test('keys go to their part, per-viewer and per-playlist forms too', () {
      expect(syncPartOf(AppConstants.keyPlaylists), SyncPart.playlists);
      expect(syncPartOf('${AppConstants.keyFavorites}_pl1__vp_kid'),
          SyncPart.favourites);
      expect(syncPartOf(AppConstants.keyMyGroups), SyncPart.favourites);
      expect(syncPartOf('${AppConstants.keyLastPositionPrefix}xt_vod_9'),
          SyncPart.history);
      expect(syncPartOf('file:recently_played_vp_kid'), SyncPart.history);
      expect(syncPartOf(AppConstants.keyVesperWatchList), SyncPart.history);
      expect(syncPartOf(AppConstants.keyPosterLook), SyncPart.appearance);
      expect(syncPartOf('${AppConstants.keyPaletteId}__vp_kid'),
          SyncPart.appearance);
      expect(syncPartOf(AppConstants.keyAudioDelayMs), SyncPart.playback);
      expect(syncPartOf(AppConstants.keyArchiveSources), SyncPart.mediaHub);
      expect(syncPartOf(AppConstants.keySportsLeagues), SyncPart.sports);
      expect(syncPartOf(AppConstants.keyMusicLibrary), SyncPart.music);
    });

    test('the longest prefix wins', () {
      // vesper_archive_history is Watch history, vesper_archive_* Media Hub.
      expect(syncPartOf(AppConstants.keyArchiveHistory), SyncPart.history);
      expect(syncPartOf(AppConstants.keyArchiveFavorites), SyncPart.mediaHub);
    });

    test('a key no part names is Appearance (never silently unsynced)', () {
      expect(syncPartOf('vesper_some_new_setting'), SyncPart.appearance);
    });

    test('profiles, the PIN, sync keys and device choices always sync', () {
      for (final k in [
        AppConstants.keyViewerProfiles,
        AppConstants.keyParentalPin,
        AppConstants.keySyncHome,
        '${AppConstants.keySyncDevicePrefix}abc',
        AppConstants.keySyncMothership,
      ]) {
        expect(syncPartOf(k), isNull, reason: k);
      }
      final skip = syncSkipFor(SyncPart.values.toSet())!;
      expect(skip(AppConstants.keyViewerProfiles), isFalse);
      expect(skip(look), isTrue);
    });

    test('nothing off = no filter', () {
      expect(syncSkipFor(const {}), isNull);
    });

    test('part ids round-trip', () {
      for (final p in SyncPart.values) {
        expect(SyncPart.byId(p.id), p);
      }
      expect(SyncPart.byId('nope'), isNull);
    });
  });

  group('engine pass-through', () {
    Process? relay;
    Directory? vault;

    setUpAll(() async {
      HttpOverrides.global = null;
      vault = await Directory.systemTemp.createTemp('sync_parts_vault');
      const port = 18963;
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
          final sock = await Socket.connect('127.0.0.1', port);
          sock.destroy();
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

    /// A and B on one sync, both holding [values] as synced.
    Future<(_Device, _Device)> pair(Map<String, Object?> values) async {
      final a = _Device(Map.of(values));
      final b = _Device(Map.of(values));
      final secret = newSyncSecret();
      await a.engine.start(secret);
      await a.engine.sync();
      await b.engine.start(secret);
      await b.engine.sync();
      return (a, b);
    }

    test('a change from the server is not written here; the server keeps it',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      final (a, b) = await pair({pos: i(10), look: s('tall')});
      b.off({SyncPart.history});
      a.values[pos] = i(500);
      a.values[look] = s('wide');
      await a.engine.sync();
      await b.engine.sync();
      expect(b.values[pos], i(10), reason: 'B keeps its own position');
      expect(b.values[look], s('wide'), reason: 'other parts still sync');
      // B's upload (if any) never sent its 10 back.
      await a.engine.sync();
      expect(a.values[pos], i(500));
    });

    test('a key edited here is never uploaded', () async {
      if (relay == null) return markTestSkipped('python not found');
      final (a, b) = await pair({pos: i(10)});
      b.off({SyncPart.history});
      b.values[pos] = i(77);
      expect(await b.engine.hasLocalChanges(), isFalse);
      final r = await b.engine.sync();
      expect(r!.pushed, isFalse);
      await a.engine.sync();
      expect(a.values[pos], i(10));
      expect(b.values[pos], i(77));
    });

    test('a key missing here never makes another device delete it (#29)',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      final (a, b) = await pair({pos: i(10), look: s('tall')});
      b.off({SyncPart.history});
      b.values.remove(pos);
      await b.engine.sync();
      await a.engine.sync();
      expect(a.values[pos], i(10));
      expect(b.values.containsKey(pos), isFalse, reason: 'own copy (none)');
    });

    test('a key only this device has stays here and off the server', () async {
      if (relay == null) return markTestSkipped('python not found');
      final (a, b) = await pair({look: s('tall')});
      b.off({SyncPart.history});
      b.values[pos] = i(3);
      await b.engine.sync();
      await a.engine.sync();
      expect(a.values.containsKey(pos), isFalse);
      expect(b.values[pos], i(3));
    });

    test('a removal on the server is not written here', () async {
      if (relay == null) return markTestSkipped('python not found');
      final (a, b) = await pair({pos: i(10), look: s('tall')});
      b.off({SyncPart.history});
      a.values.remove(pos);
      await a.engine.sync();
      await b.engine.sync();
      expect(b.values[pos], i(10));
      await a.engine.sync();
      expect(a.values.containsKey(pos), isFalse, reason: 'B never re-adds');
    });

    test('always-synced keys pass even with every part off', () async {
      if (relay == null) return markTestSkipped('python not found');
      final (a, b) = await pair({profiles: s('[main]'), look: s('tall')});
      b.off(SyncPart.values.toSet());
      a.values[profiles] = s('[main,kid]');
      a.values[look] = s('wide');
      await a.engine.sync();
      await b.engine.sync();
      expect(b.values[profiles], s('[main,kid]'));
      expect(b.values[look], s('tall'));
    });

    test('three devices: A reaches C while B keeps its own', () async {
      if (relay == null) return markTestSkipped('python not found');
      final (a, b) = await pair({pos: i(10)});
      final c = _Device({});
      await c.engine.start(a.store.state!.secret);
      await c.engine.sync();
      expect(c.values[pos], i(10));
      b.off({SyncPart.history});
      b.values[pos] = i(5);
      a.values[pos] = i(900);
      await a.engine.sync();
      await b.engine.sync();
      await c.engine.sync();
      expect(c.values[pos], i(900));
      expect(b.values[pos], i(5));
    });

    test('joining with a part off keeps this device\'s copy', () async {
      if (relay == null) return markTestSkipped('python not found');
      final a = _Device({pos: i(10), look: s('tall')});
      final secret = newSyncSecret();
      await a.engine.start(secret);
      await a.engine.sync();
      final b = _Device({pos: i(99)});
      b.off({SyncPart.history});
      await b.engine.start(secret);
      await b.engine.sync();
      expect(b.values[pos], i(99));
      expect(b.values[look], s('tall'));
      await a.engine.sync();
      expect(a.values[pos], i(10));
    });

    test('turning a part back on takes the synced copy', () async {
      if (relay == null) return markTestSkipped('python not found');
      final (a, b) = await pair({pos: i(10)});
      b.off({SyncPart.history});
      b.values[pos] = i(5);
      const own = '${AppConstants.keyLastPositionPrefix}only_b';
      b.values[own] = i(1);
      a.values[pos] = i(900);
      await a.engine.sync();
      await b.engine.sync();
      expect(b.values[pos], i(5));

      b.off(const {});
      final n =
          await b.engine.takeSynced((k) => syncPartOf(k) == SyncPart.history);
      expect(n, 2);
      await b.engine.sync();
      expect(b.values[pos], i(900));
      expect(b.values.containsKey(own), isFalse);
      // Nothing of B's own copy went up.
      await a.engine.sync();
      expect(a.values[pos], i(900));
      expect(a.values.containsKey(own), isFalse);
      // And it syncs both ways again.
      b.values[pos] = i(42);
      await b.engine.sync();
      await a.engine.sync();
      expect(a.values[pos], i(42));
    });

    test('a part back on while the app runs holds what it can\'t write',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      final (a, b) = await pair({look: s('tall')});
      b.off({SyncPart.appearance});
      b.values[look] = s('mine');
      a.values[look] = s('wide');
      await a.engine.sync();
      await b.engine.sync();
      b.off(const {});
      await b.engine.takeSynced((k) => syncPartOf(k) == SyncPart.appearance);
      // The poster look isn't written live: held for the cold start.
      final r = await b.engine.sync(applyNow: (_) => false);
      expect(b.values[look], s('mine'));
      expect(r!.deferred, greaterThan(0));
      await a.engine.sync();
      expect(a.values[look], s('wide'), reason: 'B\'s own never uploaded');
      await b.engine.applyHeld();
      expect(b.values[look], s('wide'));
    });

    test('a key held for the cold start is dropped when its part goes off',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      final (a, b) = await pair({look: s('tall')});
      a.values[look] = s('wide');
      await a.engine.sync();
      await b.engine.sync(applyNow: (_) => false); // held
      expect(b.store.state!.deferred.containsKey(look), isTrue);
      b.off({SyncPart.appearance});
      await b.engine.sync();
      await b.engine.applyHeld();
      expect(b.values[look], s('tall'));
      expect(b.store.state!.deferred.containsKey(look), isFalse);
    });
  });
}
