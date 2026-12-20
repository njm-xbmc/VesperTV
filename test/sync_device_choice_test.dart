// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// What each device syncs + the mother ship, through CloudSyncService (the
// phone) and a second device's engine (the box) on the local relay.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/cloud_transfer.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/sync_device_choice.dart';
import 'package:nox_iptv/services/sync_parts.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryStore implements SyncStore {
  SyncState? state;
  @override
  Future<SyncState?> load() async => state;
  @override
  Future<void> save(SyncState? s) async => state = s;
}

class _Device implements SyncData {
  final values = <String, Object?>{};
  final store = _MemoryStore();
  late final engine = SyncEngine(store, this, newestFirst: isHistoryKey);
  String get slot => syncDeviceSlot(store.state!.deviceId!);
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

const pos = '${AppConstants.keyLastPositionPrefix}ep1';
const look = AppConstants.keyPosterLook;
String entryKey(String slot) => '${AppConstants.keySyncDevicePrefix}$slot';
Map<String, Object?> s(String v) => {'t': 's', 'v': v};
Map<String, Object?> i(int v) => {'t': 'i', 'v': v};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an entry round-trips; unknown parts from a newer build are left out',
      () {
    const c = SyncDeviceChoice(
        name: 'Box',
        off: {SyncPart.history, SyncPart.music},
        profilesHidden: {'kid'},
        locked: true,
        by: 'ship',
        at: 5);
    final back = SyncDeviceChoice.decode(c.encode())!;
    expect(back.off, c.off);
    expect(back.profilesHidden, {'kid'});
    expect(back.locked, isTrue);
    expect(back.by, 'ship');
    final newer = SyncDeviceChoice.decode(jsonEncode({
      'off': ['history', 'holograms'],
      'by': 'x',
      'at': 1
    }))!;
    expect(newer.off, {SyncPart.history});
    expect(SyncDeviceChoice.decode('nope'), isNull);
    expect(SyncMothership.decode(const SyncMothership('a', 2).encode())!.slot,
        'a');
  });

  group('two devices', () {
    Process? relay;
    Directory? vault;

    setUpAll(() async {
      HttpOverrides.global = null;
      vault = await Directory.systemTemp.createTemp('sync_choice_vault');
      const port = 18961;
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

    late Directory temp;
    late StorageService storage;
    late _MemoryStore store;
    late CloudSyncService phone;
    late _Device box;

    /// The phone sets up the sync (position 10, poster look tall), the box
    /// joins; both synced.
    Future<void> pair() async {
      SharedPreferences.setMockInitialValues({
        pos: 10,
        look: 'tall',
        AppConstants.keyProfilesHiddenHere: ['kid'],
      });
      CloudSyncService.describe =
          () async => const SyncDeviceLabel(name: 'Phone', kind: 'phone');
      temp = await Directory.systemTemp.createTemp('vesper_sync_choice_');
      addTearDown(() => temp.delete(recursive: true));
      storage = _DirStorage(temp);
      await storage.init();
      await storage.setViewerProfiles([
        ViewerProfile.main(),
        ViewerProfile(
            id: 'kid',
            name: 'Kid',
            colorIndex: 1,
            isRestricted: false,
            createdAt: DateTime(2026)),
      ]);
      store = _MemoryStore();
      phone = CloudSyncService(storage, store: store);
      addTearDown(phone.dispose);
      await phone.init();
      await phone.setUp();
      await phone.syncNow();
      box = _Device();
      await box.engine.start(store.state!.secret);
      await box.engine.sync();
      await phone.syncNow();
    }

    Future<void> boxWrites(String key, Object? value) async {
      if (value == null) {
        box.values.remove(key);
      } else {
        box.values[key] = value;
      }
      await box.engine.sync();
    }

    test('the first sync writes this device\'s entry, Part 1\'s profiles in it',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      final own = phone.ownSlot!;
      final entry = phone.choiceOf(own);
      expect(entry.name, 'Phone');
      expect(entry.profilesHidden, {'kid'});
      expect(entry.off, isEmpty);
      // It reached the box (always synced).
      expect(box.values.containsKey(entryKey(own)), isTrue);
      expect(storage.getProfilesHiddenHere(), {'kid'});
    });

    test('a part off here: the box\'s changes don\'t arrive, ours don\'t leave',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      await phone.setPartsOff(phone.ownSlot!, {SyncPart.history});
      await phone.syncNow();
      expect(phone.partsOff, {SyncPart.history});
      await boxWrites(pos, i(500));
      await phone.syncNow();
      expect(storage.exportForSync()[pos], i(10));
      // Our own edit stays here.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(pos, 77);
      await phone.syncNow();
      await box.engine.sync();
      expect(box.values[pos], i(500));
      // The entry says so on the box.
      final there = SyncDeviceChoice.decode(
          (box.values[entryKey(phone.ownSlot!)] as Map)['v'] as String)!;
      expect(there.off, {SyncPart.history});
    });

    test(
        'cold start: a key held from an earlier sync is not written when its '
        'part is off now', () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      // A live sync holds the poster look (not live-safe) for the launch.
      await boxWrites(look, s('wide'));
      await phone.initAndPullAfterLaunch();
      expect(store.state!.deferred.containsKey(look), isTrue);
      expect(storage.exportForSync()[look], s('tall'));
      // Appearance turned off here before the app closed.
      final own = phone.ownSlot!;
      await storage.setSyncDeviceChoice(
          own,
          phone
              .choiceOf(own)
              .copyWith(off: {SyncPart.appearance}, by: own, at: 1));

      final storage2 = _DirStorage(temp);
      await storage2.init();
      final relaunched = CloudSyncService(storage2, store: store);
      addTearDown(relaunched.dispose);
      await relaunched.applyHeldBeforeLoad();
      expect(storage2.exportForSync()[look], s('tall'),
          reason: 'this device keeps its own look');
      expect(store.state!.deferred.containsKey(look), isFalse);
    });

    test('the mother ship turning a part back on takes the synced copy',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      final own = phone.ownSlot!;
      await phone.setPartsOff(own, {SyncPart.history});
      await phone.syncNow();
      await box.engine.sync();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(pos, 77);
      await boxWrites(pos, i(500));
      await phone.syncNow();
      expect(storage.exportForSync()[pos], i(77));

      // The box is the mother ship and turns history on for the phone.
      final entry = SyncDeviceChoice.decode(
          (box.values[entryKey(own)] as Map)['v'] as String)!;
      box.values[AppConstants.keySyncMothership] =
          s(SyncMothership(box.slot, 2).encode());
      await boxWrites(entryKey(own),
          s(entry.copyWith(off: {}, by: box.slot, at: 3).encode()));
      await phone.syncNow();
      expect(phone.partsOff, isEmpty);
      expect(storage.exportForSync()[pos], i(500),
          reason: 'the phone\'s own 77 replaced by the synced one');
      expect(phone.isMothership, isFalse);
      await box.engine.sync();
      expect(box.values[pos], i(500), reason: 'the 77 never went up');
    });

    test('locked by the mother ship: the phone can\'t change its own',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      final own = phone.ownSlot!;
      expect(phone.canEdit(own), isTrue);
      expect(phone.canEdit(box.slot), isFalse, reason: 'no mother ship yet');
      final entry = SyncDeviceChoice.decode(
          (box.values[entryKey(own)] as Map)['v'] as String)!;
      box.values[AppConstants.keySyncMothership] =
          s(SyncMothership(box.slot, 2).encode());
      await boxWrites(
          entryKey(own),
          s(entry
              .copyWith(locked: true, profilesHidden: {}, by: box.slot, at: 3)
              .encode()));
      await phone.syncNow();
      expect(phone.canEdit(own), isFalse);
      expect(storage.syncChoiceLockedHere(), isTrue);
      expect(storage.getProfilesHiddenHere(), isEmpty,
          reason: 'the mother ship showed the kid profile here');
      // The phone takes the mother ship over: it edits every device again.
      await phone.makeMothership();
      expect(phone.isMothership, isTrue);
      expect(phone.canEdit(own), isTrue);
      expect(phone.canEdit(box.slot), isTrue);
      expect(storage.syncChoiceLockedHere(), isFalse);
      await phone.setLocked(box.slot, true);
      await phone.syncNow();
      await box.engine.sync();
      expect(
          SyncDeviceChoice.decode(
                  (box.values[entryKey(box.slot)] as Map)['v'] as String)!
              .locked,
          isTrue);
      expect(
          SyncMothership.decode((box.values[AppConstants.keySyncMothership]
                  as Map)['v'] as String)!
              .slot,
          own);
    });

    test(
        'Playlists off here: removing a playlist and the playlists-off list '
        'here deletes nothing on the box', () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      const fav = '${AppConstants.keyFavorites}_pl1';
      await boxWrites(AppConstants.keyPlaylists, s('[{"id":"pl1"}]'));
      await boxWrites(fav, {
        't': 'l',
        'v': ['pl1::a']
      });
      await phone.syncNow();
      await phone.setPartsOff(phone.ownSlot!, {SyncPart.playlists});
      await phone.syncNow();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.keyPlaylists);
      await prefs.setStringList(AppConstants.keyPlaylistsOff, ['pl1']);
      await phone.syncNow();
      await box.engine.sync();
      expect(box.values[AppConstants.keyPlaylists], s('[{"id":"pl1"}]'));
      expect(box.values.containsKey(AppConstants.keyPlaylistsOff), isFalse);
      expect((box.values[fav] as Map)['v'], ['pl1::a']);
    });

    test(
        'an entry the mother ship wrote first never shows profiles this '
        'device hid (Part 1)', () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      final own = phone.ownSlot!;
      // The mother ship writes an entry with a part off and no profiles in
      // it (it never saw the phone's own).
      final prefs = await SharedPreferences.getInstance();
      await box.engine.sync();
      box.values[AppConstants.keySyncMothership] =
          s(SyncMothership(box.slot, 2).encode());
      await boxWrites(
          entryKey(own),
          s(SyncDeviceChoice(off: const {SyncPart.music}, by: box.slot, at: 9)
              .encode()));
      await phone.syncNow();
      expect(storage.getProfilesHiddenHere(), {'kid'});
      expect(prefs.getStringList(AppConstants.keyProfilesHiddenHere), ['kid']);
      final entry = phone.choiceOf(own);
      expect(entry.profilesHidden, {'kid'}, reason: 'filled in by the phone');
      expect(entry.off, {SyncPart.music});
    });

    test('joining another sync never takes the old sync\'s entries along',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      await storage.setSyncDeviceChoice(
          'ghost', const SyncDeviceChoice(locked: true, by: 'x', at: 1));
      await storage.setSyncMothership(const SyncMothership('ghost', 1));
      // Removed from the sync on another device, then linked to a new one.
      final other = _Device();
      final secret = newSyncSecret();
      await other.engine.start(secret);
      await other.engine.sync();
      await phone.joinWithRecoveryCode(syncRecoveryCode(secret));
      await phone.syncNow();
      await other.engine.sync();
      expect(other.values.containsKey(entryKey('ghost')), isFalse);
      expect(other.values.containsKey(AppConstants.keySyncMothership), isFalse);
      expect(storage.getSyncDeviceChoice('ghost'), isNull);
      // Its own new entry went up instead.
      expect(other.values.containsKey(entryKey(phone.ownSlot!)), isTrue);
    });

    test('removing a device takes its entry; stopping clears them here',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      await box.engine.sync();
      final boxSlot = box.slot;
      await storage.setSyncDeviceChoice(
          boxSlot, SyncDeviceChoice(name: 'Box', by: boxSlot, at: 1));
      await storage.setSyncMothership(SyncMothership(boxSlot, 1));
      await phone.removeDevice(boxSlot);
      expect(storage.getSyncDeviceChoice(boxSlot), isNull);
      expect(storage.getSyncMothership(), isNull);
      await phone.stop();
      expect(storage.getSyncOwnSlot(), isNull);
      expect(storage.getSyncDeviceChoices(), isEmpty);
      expect(storage.getProfilesHiddenHere(), {'kid'},
          reason: 'Part 1\'s key stays the fallback');
    });
  });
}
