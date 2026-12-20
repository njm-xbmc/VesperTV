// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// The household cap (owner, 2026-12-18): a household's devices across its
// own sync and every profile sync it owns stay at 6 on VesperTV's server,
// each physical device counted once; an own Tuliprox / Dispatcharr has no
// limit. The phone (CloudSyncService) + a box on the household's sync, Kid's
// own sync, TVs of other homes on it; on the local relay.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/cloud_transfer.dart';
import 'package:nox_iptv/services/profile_sync.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryStore implements SyncStore {
  SyncState? state;
  @override
  Future<SyncState?> load() async => state;
  @override
  Future<void> save(SyncState? s) async => state = s;
}

/// A device that only runs an engine (a current build).
class _Device implements SyncData {
  _Device(String name) {
    engine
      ..deviceLabel =
          SyncDeviceLabel(name: name, syncFeatures: const [kProfileSyncFeature])
              .encode()
      ..leaveOut = ((server) => {...profileSyncViewersIn(server)})
      ..leavesOutKey = householdLeavesOut;
  }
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

SyncDeviceSlot _slot(String id, {String? play}) => SyncDeviceSlot(
    id: id,
    seen: DateTime(2026),
    label: play == null
        ? null
        : const SyncDeviceLabel(name: 'TV').withPlayOnTv(playId: play));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('each physical device counts once across the syncs', () {
    expect(householdDeviceCount(const []), 0);
    // The household's phone + box, and Kid's sync with the same phone and
    // a TV of another home.
    expect(
        householdDeviceCount(
            [_slot('phone'), _slot('box'), _slot('phone'), _slot('guest')]),
        3);
    // A device under another id on a profile sync, with the same Play on TV
    // id in its labels, is still one.
    expect(
        householdDeviceCount([
          _slot('box', play: 'p1'),
          _slot('box-on-kid', play: 'p1'),
          _slot('guest', play: 'p2'),
        ]),
        2);
    // Linked through either: box ~ box2 (Play id), box3 joins them later
    // (its place again, now with box's Play id).
    expect(
        householdDeviceCount([
          _slot('box', play: 'p1'),
          _slot('box2', play: 'p1'),
          _slot('box3'),
          _slot('box3', play: 'p1'),
        ]),
        1);
  });

  test('room: under the cap, at the cap, an own server has no limit', () {
    expect(kHouseholdMaxDevices, 6);
    expect(kSyncMaxDevices, 6);
    expect(householdHasRoom(5), isTrue);
    expect(householdHasRoom(6), isFalse);
    expect(householdHasRoom(6, adding: 0), isTrue);
    expect(householdHasRoom(7, adding: 0), isFalse);
    const tuliprox =
        SyncServer('https://tpx.example/api/v1/sync', tuliprox: true);
    expect(householdHasRoom(6, server: tuliprox), isTrue);
    expect(householdHasRoom(500, adding: 3, server: tuliprox), isTrue);
    expect(const SyncHouseholdFull(6, 6), isA<SyncDeviceLimit>());
  });

  group('on the relay', () {
    Process? relay;
    Directory? vault;

    setUpAll(() async {
      HttpOverrides.global = null;
      vault = await Directory.systemTemp.createTemp('household_cap_vault');
      const port = 18967;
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

    late CloudSyncService phone;
    late StorageService storage;
    late _MemoryStore store;
    late _Device box;

    /// The phone sets up the household, the box joins, Kid gets their own
    /// sync (the phone is on it, under its household id).
    Future<void> household() async {
      SharedPreferences.setMockInitialValues({});
      CloudSyncService.describe =
          () async => const SyncDeviceLabel(name: 'Phone', kind: 'phone');
      final temp = await Directory.systemTemp.createTemp('vesper_cap_');
      addTearDown(() => temp.delete(recursive: true));
      storage = _DirStorage(temp);
      await storage.init();
      await storage.setViewerProfiles([
        ViewerProfile.main(),
        for (final id in ['kid', 'wife'])
          ViewerProfile(
              id: id,
              name: id,
              colorIndex: 1,
              isRestricted: false,
              createdAt: DateTime(2026)),
      ]);
      store = _MemoryStore();
      final profileStores = <String, _MemoryStore>{};
      phone = CloudSyncService(storage,
          store: store,
          profileStore: (id) =>
              profileStores.putIfAbsent(id, _MemoryStore.new));
      addTearDown(phone.dispose);
      await phone.init();
      await phone.setUp();
      box = _Device('Box');
      await box.engine.start(store.state!.secret);
      await box.engine.sync();
      await phone.syncNow();
      await phone.giveOwnSync('kid');
    }

    List<int> kidSecret() => storage.getProfileSyncs()['kid']!.secret;

    /// [n] TVs of other homes on Kid's sync (their own ids).
    Future<void> guests(int n) async {
      for (var g = 0; g < n; g++) {
        final tv = _Device('Guest $g');
        await tv.engine.start(kidSecret());
        await tv.engine.sync();
      }
    }

    test('under the cap: the household and the shared TVs, each once',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await household();
      // Phone + box; the phone on Kid's sync is the same device.
      expect(await phone.householdDevices(), 2);
      // The box shows Kid too: it joins Kid's sync with its household id.
      final boxOnKid = _Device('Box');
      await boxOnKid.engine
          .start(kidSecret(), deviceId: box.store.state!.deviceId);
      await boxOnKid.engine.sync();
      expect(await phone.householdDevices(), 2, reason: 'still one box');
      // Shared homes count on top.
      await guests(3);
      expect(await phone.householdDevices(), 5);
      // Under the cap: a share code and a link code come.
      expect(await phone.shareProfile('kid'), isA<CloudTransfer>());
      expect(await phone.createLinkCode(), isA<CloudTransfer>());
    });

    test('at the cap: no share code, no link code; their own sync still',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await household();
      await guests(4);
      expect(await phone.householdDevices(), 6);
      await expectLater(
          phone.shareProfile('kid'),
          throwsA(isA<SyncHouseholdFull>()
              .having((e) => e.max, 'max', 6)
              .having((e) => e.devices, 'devices', 6)));
      await expectLater(
          phone.createLinkCode(), throwsA(isA<SyncHouseholdFull>()));
      // Wife's sync would hold the household's own devices only.
      await phone.giveOwnSync('wife');
      expect(phone.hasOwnSync('wife'), isTrue);
      expect(await phone.householdDevices(), 6);
      // One shared TV removed (Devices): room again.
      final client = await SyncClient.forSecret(kidSecret());
      final slots = (await client.devices()).devices;
      final guest = slots.firstWhere((d) => d.label?.name == 'Guest 0');
      await client.removeDevice(guest.id);
      client.close();
      expect(await phone.householdDevices(), 5);
      expect(await phone.shareProfile('kid'), isA<CloudTransfer>());
    });
  });
}
