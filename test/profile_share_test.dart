// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// Profile-first sync, step 6: Share on another TV. Anna's profile has its
// own sync; another home's TV (this test's CloudSyncService) adds it with a
// code, keeps it out of its own household, and lets it go when Anna stops
// sharing. On the local relay.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/cloud_transfer.dart';
import 'package:nox_iptv/services/parental_pin.dart';
import 'package:nox_iptv/services/profile_sync.dart';
import 'package:nox_iptv/services/storage_service.dart';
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
  _Device(String name) {
    engine.deviceLabel =
        SyncDeviceLabel(name: name, syncFeatures: const [kProfileSyncFeature])
            .encode();
    engine
      ..leaveOut = ((server) => {
            ...profileSyncViewersIn(server),
          })
      ..leavesOutKey = householdLeavesOut;
  }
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

const sfx = AppConstants.viewerKeySuffix;
const pos = '${AppConstants.keyLastPositionPrefix}ep1';
const frost = AppConstants.keyFrostTheme;
Map<String, Object?> i(int v) => {'t': 'i', 'v': v};
Map<String, Object?> s(String v) => {'t': 's', 'v': v};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Process? relay;
  Directory? vault;

  setUpAll(() async {
    HttpOverrides.global = null;
    vault = await Directory.systemTemp.createTemp('profile_share_vault');
    const port = 18965;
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

  late StorageService storage;
  late _MemoryStore store;
  late CloudSyncService tv;
  late int changes;

  /// The boyfriend's TV: its own Main, [household] = its own sync on (with
  /// a box beside it).
  Future<_Device?> boyfriendsTv({bool household = true}) async {
    SharedPreferences.setMockInitialValues({pos: 7});
    CloudSyncService.describe =
        () async => const SyncDeviceLabel(name: 'Living room', kind: 'tv');
    final temp = await Directory.systemTemp.createTemp('vesper_share_');
    addTearDown(() => temp.delete(recursive: true));
    storage = _DirStorage(temp);
    await storage.init();
    await storage.setViewerProfiles([ViewerProfile.main()]);
    store = _MemoryStore();
    final profileStores = <String, _MemoryStore>{};
    tv = CloudSyncService(storage,
        store: store,
        profileStore: (id) => profileStores.putIfAbsent(id, _MemoryStore.new));
    addTearDown(tv.dispose);
    changes = 0;
    tv.onProfilesChanged = () => changes++;
    await tv.init();
    if (!household) return null;
    await tv.setUp();
    final box = _Device('His box');
    await box.engine.start(store.state!.secret);
    await box.engine.sync();
    await tv.syncNow();
    return box;
  }

  /// Anna's own sync with her settings, as her phone keeps it; and a code
  /// for it.
  Future<(_Device, String)> annasSync({bool kids = false}) async {
    final phone = _Device("Anna's phone");
    phone.values
      ..[pos] = i(42)
      ..[frost] = {'t': 'b', 'v': true}
      ..[AppConstants.keyProfileRecord] = s(jsonEncode({
        'name': 'Anna',
        'colorIndex': 3,
        'isRestricted': kids,
      }))
      ..[AppConstants.keyProfilePlaylists] = s(jsonEncode([
        PlaylistProfile(
                id: 'annas',
                name: "Anna's provider",
                mode: 'm3u',
                m3uUrl: 'http://example.com/a.m3u',
                sortOrder: 0,
                createdAt: DateTime(2026))
            .toJson()
      ]));
    final secret = newSyncSecret();
    await phone.engine.start(secret);
    await phone.engine.sync();
    final code = await uploadCloudTransfer(
        {'s': base64Url.encode(secret)}, kSyncLinkLifetime,
        kind: kProfileShareKind, once: true);
    return (phone, code.code);
  }

  /// What his household's server holds (a device joining it fresh).
  Future<Map<String, Object?>> hisHousehold() async {
    final fresh = _Device('Fresh');
    await fresh.engine.start(store.state!.secret);
    await fresh.engine.sync();
    await fresh.engine.stop(leave: true);
    return fresh.values;
  }

  test('his TV adds Anna; nothing of her goes into his household', () async {
    if (relay == null) return markTestSkipped('python not found');
    await boyfriendsTv();
    final (anna, code) = await annasSync();
    final added = await tv.addSharedProfile(code);
    expect(added.name, 'Anna');
    expect(added.colorIndex, 3);
    expect(changes, 1);
    final id = added.id;
    expect(id, isNot(AppConstants.mainViewerId));
    expect(tv.isSharedHere(id), isTrue);
    expect(storage.getViewerProfiles().map((p) => p.id),
        [AppConstants.mainViewerId, id]);
    final here = storage.exportForSync();
    expect(here['$pos$sfx$id'], i(42));
    expect(here[pos], i(7), reason: "his Main keeps his own");
    final pl = storage.getPlaylists().singleWhere((p) => p.id == 'annas');
    expect(pl.owner, id);

    await tv.syncNow();
    final house = await hisHousehold();
    expect(house.keys.where((k) => k.endsWith('$sfx$id')), isEmpty);
    expect(house.containsKey(AppConstants.keyGuestProfiles), isFalse);
    final profiles = jsonDecode(
        (house[AppConstants.keyViewerProfiles] as Map)['v'] as String) as List;
    expect(profiles.map((p) => (p as Map)['id']), [AppConstants.mainViewerId]);
    final lists =
        jsonDecode((house[AppConstants.keyPlaylists] as Map)['v'] as String)
            as List;
    expect(lists, isEmpty, reason: "Anna's playlist stays hers");

    // Her changes arrive, his TV's go to her sync.
    anna.values[pos] = i(50);
    await anna.engine.sync();
    await tv.syncNow();
    expect(storage.exportForSync()['$pos$sfx$id'], i(50));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('$pos$sfx$id', 60);
    await tv.syncNow();
    await anna.engine.sync();
    expect(anna.values[pos], i(60));
  });

  // Review #3: Transfer and backups leave her out and keep her.
  test('Transfer and backups leave Anna out; a restore keeps her', () async {
    if (relay == null) return markTestSkipped('python not found');
    await boyfriendsTv();
    final (anna, code) = await annasSync();
    final id = (await tv.addSharedProfile(code)).id;
    for (final out in [
      storage.exportForTransfer(),
      storage.exportForBackup()
    ]) {
      expect(out.keys.where((k) => k.endsWith('$sfx$id')), isEmpty);
      final lists =
          jsonDecode((out[AppConstants.keyPlaylists] as Map)['v'] as String)
              as List;
      expect(lists.where((e) => (e as Map)['id'] == 'annas'), isEmpty);
    }
    // A backup of his setup restored: Anna stays, nothing goes to her home.
    final backup = storage.exportForBackup();
    await storage.importForBackup(backup);
    expect(storage.exportForSync()['$pos$sfx$id'], i(42));
    expect(storage.getPlaylists().where((p) => p.id == 'annas'), hasLength(1));
    await storage.importForTransfer(storage.exportForTransfer());
    expect(storage.exportForSync()['$pos$sfx$id'], i(42));
    await tv.syncNow();
    await anna.engine.sync();
    expect(anna.values[pos], i(42));
    expect(anna.values.containsKey(AppConstants.keyProfilePlaylists), isTrue);
  });

  test('works on a TV that does not sync itself', () async {
    if (relay == null) return markTestSkipped('python not found');
    await boyfriendsTv(household: false);
    expect(tv.status, SyncStatus.off);
    final (anna, code) = await annasSync(kids: true);
    final added = await tv.addSharedProfile(code);
    expect(added.isRestricted, isTrue, reason: 'a Kids profile stays one');
    anna.values[pos] = i(99);
    await anna.engine.sync();
    await tv.syncNow();
    expect(storage.exportForSync()['$pos$sfx${added.id}'], i(99));
  });

  // cillfog (2026-12-18): Play on TV / the remote away from the Wi-Fi went
  // through the household's sync only; a phone on Anna's sync alone never
  // found the TV.
  group('Play on TV through Anna\'s sync', () {
    tearDown(() => CloudSyncService.playOnTvLabel = null);

    Future<void> check({required bool household}) async {
      await boyfriendsTv(household: household);
      final (anna, code) = await annasSync();
      final id = (await tv.addSharedProfile(code)).id;
      await tv.syncNow();
      final accesses = await tv.playOnTvAccesses();
      final annaSync =
          (await VaultKeys.fromMaster(anna.store.state!.secret)).id;
      expect(accesses.map((a) => (a.viewer, a.syncId)), [
        if (household) (null, (await tv.playOnTvAccess())!.syncId),
        (id, annaSync),
      ]);
      // The TV's place there is its household's when it has one.
      final onAnna = accesses.last;
      if (household) {
        expect(onAnna.deviceId, store.state!.deviceId);
      }
      // Listening: its label (Play on TV id) goes to Anna's sync too, where
      // her phone looks for TVs.
      CloudSyncService.playOnTvLabel =
          () => (id: 'tv-play-1', host: null, port: null, features: const []);
      await tv.refreshPlayOnTvLabel();
      final phone = await SyncClient.forSecret(anna.store.state!.secret,
          deviceId: anna.store.state!.deviceId);
      try {
        final seen = (await phone.devices())
            .devices
            .where((d) => d.label?.playId == 'tv-play-1')
            .toList();
        expect(seen, hasLength(1), reason: 'the TV on her sync, findable');
        expect(seen.single.id, syncDeviceSlot(onAnna.deviceId));
      } finally {
        phone.close();
      }
      // And the TV lists her sync's devices (her phone) through it.
      final there = await tv.playOnTvDevicesOn(onAnna);
      expect(there.devices.map((d) => d.label?.name),
          contains("Anna's phone"));
    }

    test('his TV with its own sync: both syncs', () async {
      if (relay == null) return markTestSkipped('python not found');
      await check(household: true);
    });

    test('his TV without a sync of its own: Anna\'s alone', () async {
      if (relay == null) return markTestSkipped('python not found');
      await check(household: false);
    });
  });

  test("a Kids profile's own PIN guards it on his TV", () async {
    if (relay == null) return markTestSkipped('python not found');
    await boyfriendsTv();
    final (anna, code) = await annasSync(kids: true);
    // Her home set the kid's own PIN (2468) before sharing (the record made
    // here under a spare id, then taken away).
    await ParentalPin(storage, viewerId: 'spare').setPin('2468');
    final record = storage.getProfilePin('spare')!;
    await storage.setProfilePin('spare', null);
    anna.values[AppConstants.keyProfilePin] = s(jsonEncode(record));
    await anna.engine.sync();
    final kid = await tv.addSharedProfile(code);
    expect(storage.getProfilePin(kid.id), record);
    await storage.setActiveViewerId(kid.id);
    expect(await ParentalPin(storage).verify('2468'), isTrue);
  });

  test('the same code twice keeps one profile', () async {
    if (relay == null) return markTestSkipped('python not found');
    await boyfriendsTv();
    final (anna, code) = await annasSync();
    final first = await tv.addSharedProfile(code);
    final again = await uploadCloudTransfer(
        {'s': base64Url.encode(anna.store.state!.secret)}, kSyncLinkLifetime,
        kind: kProfileShareKind, once: true);
    final second = await tv.addSharedProfile(again.code);
    expect(second.id, first.id);
    expect(storage.getGuestProfileIds(), {first.id});
  });

  test('Anna removes his TV: the profile leaves it', () async {
    if (relay == null) return markTestSkipped('python not found');
    await boyfriendsTv();
    final (anna, code) = await annasSync();
    final id = (await tv.addSharedProfile(code)).id;
    final client = await SyncClient.forSecret(anna.store.state!.secret);
    final devices = (await client.devices()).devices;
    final his = devices.firstWhere((d) => d.label?.name == 'Living room');
    await client.removeDevice(his.id);
    client.close();
    await tv.syncNow();
    expect(tv.isSharedHere(id), isFalse);
    expect(storage.getViewerProfiles().map((p) => p.id),
        [AppConstants.mainViewerId]);
    expect(storage.exportForSync().keys.where((k) => k.endsWith('$sfx$id')),
        isEmpty);
    expect(storage.getPlaylists().where((p) => p.id == 'annas'), isEmpty);
    expect(changes, 2);
  });

  test('a new key for Anna cuts his TV off', () async {
    if (relay == null) return markTestSkipped('python not found');
    await boyfriendsTv();
    final (anna, code) = await annasSync();
    final id = (await tv.addSharedProfile(code)).id;
    final client = await SyncClient.forSecret(anna.store.state!.secret);
    await client.revoke();
    client.close();
    await tv.syncNow();
    expect(tv.isSharedHere(id), isFalse);
  });

  test("deleting Anna in his Profiles takes her playlists too", () async {
    if (relay == null) return markTestSkipped('python not found');
    await boyfriendsTv();
    final (_, code) = await annasSync();
    final id = (await tv.addSharedProfile(code)).id;
    await storage.setViewerProfiles([
      for (final p in storage.getViewerProfiles())
        if (p.id != id) p,
    ]);
    expect(storage.getPlaylists().where((p) => p.id == 'annas'), isEmpty);
    await tv.syncNow();
    final lists = jsonDecode(((await hisHousehold())[AppConstants.keyPlaylists]
        as Map)['v'] as String) as List;
    expect(lists, isEmpty);
  });

  test('he takes Anna off his TV himself', () async {
    if (relay == null) return markTestSkipped('python not found');
    await boyfriendsTv();
    final (anna, code) = await annasSync();
    final id = (await tv.addSharedProfile(code)).id;
    await tv.removeSharedProfile(id);
    expect(tv.isSharedHere(id), isFalse);
    final client = await SyncClient.forSecret(anna.store.state!.secret);
    expect((await client.devices()).devices.map((d) => d.label?.name),
        ["Anna's phone"],
        reason: 'his place on her sync is freed');
    client.close();
  });

  group("Anna's side", () {
    late StorageService annaStorage;
    late CloudSyncService annasPhone;
    late Map<String, _MemoryStore> profileStores;

    /// Anna's phone with her Kid profile, its own household with a box.
    Future<_Device> annasHome() async {
      SharedPreferences.setMockInitialValues({pos: 1, '$pos${sfx}kid': 2});
      CloudSyncService.describe =
          () async => const SyncDeviceLabel(name: "Anna's phone");
      final temp = await Directory.systemTemp.createTemp('vesper_share_a_');
      addTearDown(() => temp.delete(recursive: true));
      annaStorage = _DirStorage(temp);
      await annaStorage.init();
      await annaStorage.setViewerProfiles([
        ViewerProfile.main(),
        ViewerProfile(
            id: 'kid',
            name: 'Kid',
            colorIndex: 2,
            isRestricted: false,
            createdAt: DateTime(2026)),
      ]);
      final household = _MemoryStore();
      profileStores = {};
      annasPhone = CloudSyncService(annaStorage,
          store: household,
          profileStore: (id) =>
              profileStores.putIfAbsent(id, _MemoryStore.new));
      addTearDown(annasPhone.dispose);
      await annasPhone.init();
      await annasPhone.setUp();
      final box = _Device('Family box');
      await box.engine.start(household.state!.secret);
      await box.engine.sync();
      await annasPhone.syncNow();
      return box;
    }

    test('Share gives the profile its own sync and a code for it', () async {
      if (relay == null) return markTestSkipped('python not found');
      await annasHome();
      final share = await annasPhone.shareProfile('kid');
      expect(annasPhone.hasOwnSync('kid'), isTrue);
      final data =
          await downloadCloudTransfer(share.code, kind: kProfileShareKind);
      expect(base64Url.decode(data['s'] as String),
          annaStorage.getProfileSyncs()['kid']!.secret);
      // A sync link code doesn't read it.
      await expectLater(downloadSyncLink(share.code), throwsA(anything));
    });

    test('a Kids profile needs its own PIN before it is shared', () async {
      if (relay == null) return markTestSkipped('python not found');
      await annasHome();
      await annaStorage.setViewerProfiles([
        ViewerProfile.main(),
        ViewerProfile(
            id: 'kid',
            name: 'Kid',
            colorIndex: 2,
            isRestricted: true,
            createdAt: DateTime(2026)),
      ]);
      await expectLater(
          annasPhone.shareProfile('kid'), throwsA(isA<ProfileSyncNeedsPin>()));
      await ParentalPin(annaStorage, viewerId: 'kid').setPin('1357');
      expect((await annasPhone.shareProfile('kid')).code, isNotEmpty);
    });

    test('a guardian manages the kid without the PIN, on any TV', () async {
      if (relay == null) return markTestSkipped('python not found');
      await annasHome();
      await annasPhone.addGuardian('kid', AppConstants.mainViewerId);
      expect(annasPhone.hasOwnSync(AppConstants.mainViewerId), isTrue,
          reason: 'a guardian needs its own sync');
      final mainId = await annasPhone.profileSyncId(AppConstants.mainViewerId);
      expect(annasPhone.guardiansOf('kid').single.id, mainId);
      await annaStorage.setActiveViewerId(AppConstants.mainViewerId);
      expect(await annasPhone.activeIsGuardianOf('kid'), isTrue);
      await annaStorage.setActiveViewerId('kid');
      expect(await annasPhone.activeIsGuardianOf('kid'), isFalse);
      await annasPhone.removeGuardian('kid', mainId!);
      await annaStorage.setActiveViewerId(AppConstants.mainViewerId);
      expect(await annasPhone.activeIsGuardianOf('kid'), isFalse);
    });

    test("its Devices page lists the TV it is shared to; Remove frees it",
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await annasHome();
      await annasPhone.giveOwnSync('kid');
      final secret = annaStorage.getProfileSyncs()['kid']!.secret;
      final his = _Device("His TV");
      await his.engine.start(secret);
      await his.engine.sync();
      final rows = await annasPhone.profileDevices('kid');
      final shared = rows.where((r) => r.sharedTo).toList();
      expect(shared.map((r) => r.slot.label?.name), ['His TV']);
      await annasPhone.removeProfileFrom(shared.single.slot.id, 'kid',
          sharedTo: true);
      await expectLater(his.engine.sync(), throwsA(isA<SyncRemoved>()));
    });

    test('a new key: her own devices follow, the TV it was shared to stops',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await annasHome();
      await annasPhone.giveOwnSync('kid');
      final old = annaStorage.getProfileSyncs()['kid']!.secret;
      final his = _Device('His TV');
      await his.engine.start(old);
      await his.engine.sync();
      await annasPhone.changeProfileKey('kid');
      final now = annaStorage.getProfileSyncs()['kid']!.secret;
      expect(now, isNot(old));
      expect(profileStores['kid']!.state!.secret, now);
      await expectLater(his.engine.sync(), throwsA(isA<SyncRevoked>()));
      // Her settings are on the new key.
      final fresh = _Device('Fresh');
      await fresh.engine.start(now);
      await fresh.engine.sync();
      expect(fresh.values[pos], i(2));
    });
  });
}
