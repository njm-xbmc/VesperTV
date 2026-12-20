// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// Profile-first sync, step 3: a profile's own sync, through CloudSyncService
// (the phone), a box on the household's sync and a tablet on the profile's
// own sync, on the local relay.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/services/app_log.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/cloud_transfer.dart';
import 'package:nox_iptv/services/profile_sync.dart';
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

/// A device that only runs an engine. [knowsProfileSyncs]: a current build
/// (leaves out the profiles with their own sync, says so in its label).
class _Device implements SyncData {
  _Device({this.knowsProfileSyncs = true, String name = 'Box'}) {
    engine.deviceLabel = SyncDeviceLabel(
            name: name,
            syncFeatures:
                knowsProfileSyncs ? const [kProfileSyncFeature] : null)
        .encode();
    if (knowsProfileSyncs) {
      engine
        ..leaveOut = ((server) => {
              ...profileSyncViewersIn(server),
            })
        ..leavesOutKey = householdLeavesOut;
    }
  }
  final bool knowsProfileSyncs;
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

const sfx = AppConstants.viewerKeySuffix;
const pos = '${AppConstants.keyLastPositionPrefix}ep1';
const kidPos = '$pos${sfx}kid';
const frost = AppConstants.keyFrostTheme;
const kidFrost = '$frost${sfx}kid';
const lang = AppConstants.keyLanguage;
const favs = AppConstants.keyFavorites;
Map<String, Object?> i(int v) => {'t': 'i', 'v': v};
Map<String, Object?> b(bool v) => {'t': 'b', 'v': v};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the note round-trips and names its profiles', () {
    final link = ProfileSyncLink(secret: newSyncSecret(), by: 'a', at: 3);
    final back = ProfileSyncLink.decode(link.encode())!;
    expect(back.secret, link.secret);
    expect(back.by, 'a');
    expect(
        profileSyncViewersIn({
          '${AppConstants.keySyncProfileSyncs}kid': {
            't': 's',
            'v': link.encode()
          },
          '${AppConstants.keySyncProfileSyncs}bad': {'t': 's', 'v': 'nope'},
          pos: i(1),
        }),
        {'kid'});
    expect(ProfileSyncLink.decode('nope'), isNull);
    expect(householdLeavesOut(kidPos, {'kid'}), isTrue);
    expect(householdLeavesOut(pos, {'kid'}), isFalse, reason: "Main's");
    expect(householdLeavesOut(lang, {'kid'}), isFalse);
  });

  group('a profile with its own sync', () {
    Process? relay;
    Directory? vault;

    setUpAll(() async {
      HttpOverrides.global = null;
      vault = await Directory.systemTemp.createTemp('profile_sync_vault');
      const port = 18962;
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
    late Map<String, _MemoryStore> profileStores;
    late CloudSyncService phone;
    late _Device box;

    /// The phone: Main at 10, Kid at 20 with Frost on, the app in French;
    /// it sets up the household, the box joins.
    Future<void> pair({bool boxKnows = true}) async {
      SharedPreferences.setMockInitialValues({
        pos: 10,
        kidPos: 20,
        kidFrost: true,
        lang: 'fr',
      });
      CloudSyncService.describe =
          () async => const SyncDeviceLabel(name: 'Phone', kind: 'phone');
      temp = await Directory.systemTemp.createTemp('vesper_profile_sync_');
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
        ViewerProfile(
            id: 'wife',
            name: 'Wife',
            colorIndex: 2,
            isRestricted: false,
            createdAt: DateTime(2026)),
      ]);
      store = _MemoryStore();
      profileStores = {};
      phone = CloudSyncService(storage,
          store: store,
          profileStore: (id) =>
              profileStores.putIfAbsent(id, _MemoryStore.new));
      addTearDown(phone.dispose);
      await phone.init();
      await phone.setUp();
      box = _Device(knowsProfileSyncs: boxKnows);
      await box.engine.start(store.state!.secret);
      await box.engine.sync();
      await phone.syncNow();
    }

    /// What the household's server holds now: a device joining it fresh.
    Future<Map<String, Object?>> household() async {
      final fresh = _Device(name: 'Fresh');
      await fresh.engine.start(store.state!.secret);
      await fresh.engine.sync();
      // Frees its place: a sync holds 4 devices.
      await fresh.engine.stop(leave: true);
      return fresh.values;
    }

    /// A tablet on Kid's own sync (its secret from the household's note).
    Future<_Device> kidTablet() async {
      await box.engine.sync();
      final link = ProfileSyncLink.decode(
          (box.values['${AppConstants.keySyncProfileSyncs}kid'] as Map)['v']
              as String)!;
      final tablet = _Device(name: 'Tablet');
      await tablet.engine.start(link.secret);
      await tablet.engine.sync();
      return tablet;
    }

    test('waits while a device of the household is on an older version',
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair(boxKnows: false);
      await expectLater(
          phone.giveOwnSync('kid'), throwsA(isA<ProfileSyncNotReady>()));
      expect(phone.hasOwnSync('kid'), isFalse);
      expect((await household())[kidPos], i(20), reason: 'nothing moved');
    });

    test("its settings leave the household's sync and live in its own",
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      expect((await household())[kidPos], i(20));
      await phone.giveOwnSync('kid');
      expect(phone.hasOwnSync('kid'), isTrue);
      await box.engine.sync();

      final house = await household();
      expect(house.containsKey(kidPos), isFalse);
      expect(house.containsKey(kidFrost), isFalse);
      expect(house[pos], i(10), reason: "Main's stay");
      expect(house[lang], isNotNull, reason: 'household settings stay');
      expect(
          house.containsKey('${AppConstants.keySyncProfileSyncs}kid'), isTrue);
      // The box knows: it keeps its copy, nothing is read as removed.
      expect(box.values[kidPos], i(20));

      final tablet = await kidTablet();
      expect(tablet.values[pos], i(20), reason: "Kid's, under Main's name");
      expect(tablet.values[frost], b(true));
      expect(tablet.values.containsKey(lang), isFalse,
          reason: 'no household or device setting in a profile sync');
      expect(
          tablet.values.containsKey(AppConstants.keyViewerProfiles), isFalse);
    });

    test("the Send log's sync section says where devices and profiles stand",
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair(boxKnows: false);
      var text = await AppLog.syncSection!();
      expect(text, startsWith('== Sync'));
      expect(text, contains('Status: on'));
      expect(text, contains('Profile syncs known by 1 of 2 device(s)'));
      expect(text, contains('(this one): phone, VesperTV'));
      expect(text, isNot(contains('Phone,')), reason: 'never a name');
      expect(text, contains('profile syncs no'), reason: "the box's version");

      await box.engine.stop(leave: true);
      box = _Device();
      await box.engine.start(store.state!.secret);
      await box.engine.sync();
      await phone.giveOwnSync('kid');
      await box.engine.sync();
      text = await AppLog.syncSection!();
      expect(text, contains('Profile syncs known by 2 of 2 device(s)'));
      expect(text, contains('Profile Main: regular, shown here yes'));
      expect(text, contains('syncs with the household'));
      expect(text, contains('Profile kid: regular, shown here yes'));
      expect(text, contains('own sync given by'));
      expect(text, contains('joined here, 0 unsent, 0 held'));
      expect(text, contains('left out for 1 profile(s)'));
      final secret = base64Url.encode(storage.getProfileSyncs()['kid']!.secret);
      expect(text, isNot(contains(secret)), reason: 'never a secret');
      expect(text, isNot(contains(base64Url.encode(store.state!.secret))));
    });

    test('changes travel both ways through the profile sync only', () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      await phone.giveOwnSync('kid');
      final tablet = await kidTablet();

      tablet.values[pos] = i(99);
      await tablet.engine.sync();
      await phone.syncNow();
      expect(storage.exportForSync()[kidPos], i(99));
      expect(storage.exportForSync()[pos], i(10), reason: "Main's untouched");

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(kidPos, 55);
      await phone.syncNow();
      await tablet.engine.sync();
      expect(tablet.values[pos], i(55));
      expect((await household()).containsKey(kidPos), isFalse);
    });

    test('a device that stops showing the profile leaves its sync', () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      await phone.giveOwnSync('kid');
      expect(profileStores['kid']!.state, isNotNull);
      await storage.setProfilesHiddenHere({'kid'});
      await phone.syncNow();
      expect(profileStores['kid']!.state, isNull);
      expect((await household()).containsKey(kidPos), isFalse,
          reason: 'still out of the household');
      // Shown again: it joins again.
      await storage.setProfilesHiddenHere({});
      await phone.syncNow();
      expect(profileStores['kid']!.state, isNotNull);
    });

    test('back in the household', () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      await phone.giveOwnSync('kid');
      await phone.returnToHousehold('kid');
      expect(phone.hasOwnSync('kid'), isFalse);
      final house = await household();
      expect(house[kidPos], i(20));
      expect(house[kidFrost], b(true));
      expect(profileStores['kid']!.state, isNull);
    });

    // Owner, 2026-12-17: "the same profile sync for my box and my phone with
    // different appearance settings" + "a profile has also a tab with
    // devices. Where I would see my phone and my box and toggle".
    test("a profile's Devices page: Appearance off for Main on the phone",
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      final own = phone.ownSlot!;
      expect(phone.canEditProfileOn(own, 'main'), isTrue);
      await phone.setProfilePartsOff(own, 'main', {SyncPart.appearance});
      expect(phone.choiceOf(own).offFor['main'], {SyncPart.appearance});
      // The box changes Main's look and the app's language.
      box.values[frost] = b(true);
      box.values[lang] = {'t': 's', 'v': 'de'};
      await box.engine.sync();
      await phone.syncNow();
      final here = storage.exportForSync();
      expect(here.containsKey(frost), isFalse, reason: "Main's look stays");
      expect(here[lang], {'t': 's', 'v': 'de'},
          reason: 'a device-wide setting still follows');
      // Kid's look on this phone isn't Main's choice.
      box.values[kidFrost] = b(false);
      await box.engine.sync();
      await phone.syncNow();
      expect(storage.exportForSync()[kidFrost], b(false));
      // The box sees the phone's choice for Main.
      final there = SyncDeviceChoice.decode(
          (box.values['${AppConstants.keySyncDevicePrefix}$own'] as Map)['v']
              as String)!;
      expect(there.offFor['main'], {SyncPart.appearance});
      // Back on: the phone takes the synced look.
      await phone.setProfilePartsOff(own, 'main', const {});
      await phone.syncNow();
      expect(storage.exportForSync()[frost], b(true));
    });

    test("a profile's Devices page lists the devices showing it", () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      final rows = await phone.profileDevices('kid');
      expect(rows.first.slot.you, isTrue);
      expect(rows.length, 2);
      final boxSlot = rows.last.slot.id;
      await phone.removeProfileFrom(boxSlot, 'kid');
      expect((await phone.profileDevices('kid')).length, 1);
      expect((await phone.profileDevices('main')).length, 2);
    });

    test("a playlist that belongs to a profile goes with the profile's sync",
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      PlaylistProfile pl(String id, {String? owner}) => PlaylistProfile(
          id: id,
          name: id,
          mode: 'm3u',
          m3uUrl: 'http://example.com/$id.m3u',
          sortOrder: 0,
          createdAt: DateTime(2026),
          owner: owner);
      await storage.setPlaylists([pl('home'), pl('kids', owner: 'kid')]);
      await phone.syncNow();
      List<String> ids(Object? tagged) => [
            for (final e in jsonDecode((tagged as Map)['v'] as String) as List)
              (e as Map)['id'] as String
          ];
      expect(
          ids((await household())[AppConstants.keyPlaylists]), ['home', 'kids'],
          reason: 'with the household until Kid has its own sync');

      await phone.giveOwnSync('kid');
      await box.engine.sync();
      expect(ids((await household())[AppConstants.keyPlaylists]), ['home']);
      // A household device keeps its copy when the household's list comes
      // without it: with the note already here, or arriving in the same
      // changes (real storage; the test box is a plain map).
      final note = storage.getProfileSyncs();
      final homeOnly = {
        't': 's',
        'v': jsonEncode([pl('home').toJson()])
      };
      await storage
          .applySyncChanges({AppConstants.keyPlaylists: homeOnly}, const {});
      expect(storage.getPlaylists().map((p) => p.id),
          containsAll(['home', 'kids']));
      await storage.setProfileSyncs(const {});
      await storage.applySyncChanges({
        AppConstants.keyPlaylists: homeOnly,
        '${AppConstants.keySyncProfileSyncs}kid': {
          't': 's',
          'v': note['kid']!.encode()
        },
      }, const {});
      expect(storage.getPlaylists().map((p) => p.id),
          containsAll(['home', 'kids']));
      expect(storage.getProfileSyncs().keys, ['kid']);
      final tablet = await kidTablet();
      final theirs = jsonDecode((tablet.values[AppConstants.keyProfilePlaylists]
          as Map)['v'] as String) as List;
      expect([for (final e in theirs) (e as Map)['id']], ['kids']);
      expect((theirs.single as Map).containsKey('owner'), isFalse);

      // Renamed on the tablet: it comes back as Kid's, the phone keeps both.
      tablet.values[AppConstants.keyProfilePlaylists] = {
        't': 's',
        'v': jsonEncode([
          {...theirs.single as Map, 'name': 'Cartoons'}
        ]),
      };
      await tablet.engine.sync();
      await phone.syncNow();
      final here = storage.getPlaylists();
      expect(here.map((p) => p.id), containsAll(['home', 'kids']));
      final kids = here.firstWhere((p) => p.id == 'kids');
      expect(kids.name, 'Cartoons');
      expect(kids.owner, 'kid');
      expect(ids((await household())[AppConstants.keyPlaylists]), ['home']);

      // Back in the household: the playlist is the household's to sync again.
      await phone.returnToHousehold('kid');
      expect(ids((await household())[AppConstants.keyPlaylists]),
          containsAll(['home', 'kids']));
    });

    // Review 2026-12-17 #1: another device put Kid back; this phone's old
    // copy must give way to that device's (its stamps are later).
    test("a profile put back by another device takes that device's copy",
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('$favs${sfx}kid', ['x', 'y']);
      await phone.syncNow();
      await phone.giveOwnSync('kid');
      await box.engine.sync();
      // The phone stops showing Kid: its copy gets old.
      await storage.setProfilesHiddenHere({'kid'});
      await phone.syncNow();
      // On the tablet (Kid's own sync): newer values, y removed.
      final tablet = await kidTablet();
      tablet.values
        ..[pos] = i(77)
        ..[frost] = b(false)
        ..[favs] = {
          't': 'l',
          'v': ['x']
        };
      await tablet.engine.sync();
      // The box takes Kid's latest and puts Kid back into the household.
      box.values
        ..[kidPos] = i(77)
        ..[kidFrost] = b(false)
        ..['$favs${sfx}kid'] = {
          't': 'l',
          'v': ['x']
        }
        ..remove('${AppConstants.keySyncProfileSyncs}kid');
      await box.engine.sync(); // the note goes (Kid still left out here)
      await box.engine.sync(); // Kid's settings go up
      await phone.syncNow(); // the note's change arrives
      await phone.syncNow(); // Kid's settings: the box's copy
      final here = storage.exportForSync();
      expect(here[kidPos], i(77));
      expect(here[kidFrost], b(false));
      expect(
          here['$favs${sfx}kid'],
          {
            't': 'l',
            'v': ['x']
          },
          reason: 'y was removed: it must not come back');
      expect((await household())[kidPos], i(77));
    });

    test('showing the profile again takes its sync\'s copy', () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('$favs${sfx}kid', ['x', 'y']);
      await phone.syncNow();
      await phone.giveOwnSync('kid');
      await storage.setProfilesHiddenHere({'kid'});
      await phone.syncNow();
      final tablet = await kidTablet();
      tablet.values[favs] = {
        't': 'l',
        'v': ['x']
      };
      await tablet.engine.sync();
      await storage.setProfilesHiddenHere({});
      await phone.syncNow();
      await phone.syncNow();
      expect(storage.exportForSync()['$favs${sfx}kid'], {
        't': 'l',
        'v': ['x']
      });
      expect(profileStores['kid']!.state!.deferred, isEmpty,
          reason: 'nothing left held: no restart asked for');
    });

    // Review #4: one note entry per profile.
    test('two devices giving two profiles their own sync keep both', () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      // The box gives "wife" its own sync (its note entry), at the same time.
      box.values['${AppConstants.keySyncProfileSyncs}wife'] = {
        't': 's',
        'v': ProfileSyncLink(secret: newSyncSecret()).encode(),
      };
      await phone.giveOwnSync('kid');
      await box.engine.sync();
      await phone.syncNow();
      expect(storage.getProfileSyncs().keys, containsAll(['kid', 'wife']));
      final house = await household();
      expect(
          house.keys
              .where((k) => k.startsWith(AppConstants.keySyncProfileSyncs)),
          hasLength(2));
    });

    // Review #2: a playlist given back to everyone on another device.
    test("a playlist given back to everyone comes in as the household's",
        () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      PlaylistProfile pl(String id, {String? owner}) => PlaylistProfile(
          id: id,
          name: id,
          mode: 'm3u',
          m3uUrl: 'http://example.com/$id.m3u',
          sortOrder: 0,
          createdAt: DateTime(2026),
          owner: owner);
      await storage.setPlaylists([pl('home'), pl('kids', owner: 'kid')]);
      await phone.giveOwnSync('kid');
      await storage.applySyncChanges({
        AppConstants.keyPlaylists: {
          't': 's',
          'v': jsonEncode([pl('home').toJson(), pl('kids').toJson()]),
        },
      }, const {});
      expect(storage.getPlaylists().firstWhere((p) => p.id == 'kids').owner,
          isNull);
      // Kid's sync then drops it from Kid's playlists: it stays.
      await storage.setProfilePlaylists('kid', null);
      expect(storage.getPlaylists().map((p) => p.id),
          containsAll(['home', 'kids']));
    });

    test('stop syncing ends the profile syncs here too', () async {
      if (relay == null) return markTestSkipped('python not found');
      await pair();
      await phone.giveOwnSync('kid');
      await phone.stop();
      expect(profileStores['kid']!.state, isNull);
      expect(storage.getProfileSyncs(), isEmpty);
      expect(storage.exportForSync()[kidPos], i(20),
          reason: 'its settings stay on the device');
    });
  });
}
