import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/cloud_transfer.dart';
import 'package:nox_iptv/services/storage_service.dart';

// Reddit user, 2026-11-29: "How can I see which devices are limited so I
// can manage them and avoid waiting 30 days for a slot to become
// available?" Settings > Sync > Devices on this sync.

class _MemoryStore implements SyncStore {
  SyncState? state;
  @override
  Future<SyncState?> load() async => state;
  @override
  Future<void> save(SyncState? s) async => state = s;
}

class _Device implements SyncData {
  _Device(String name, {String kind = 'tv'})
      : label = SyncDeviceLabel(name: name, kind: kind, app: '1.0.74').encode();
  final String label;
  final values = <String, Object?>{};
  final store = _MemoryStore();
  late final engine = SyncEngine(store, this)..deviceLabel = label;

  @override
  Future<Map<String, Object?>> exportForSync() async => Map.of(values);
  @override
  Future<void> applySyncChanges(
      Map<String, Object?> changed, Set<String> removed) async {
    values
      ..removeWhere((k, _) => removed.contains(k))
      ..addAll(changed);
  }

  Future<SyncClient> client() async => SyncClient.forSecret(store.state!.secret,
      deviceId: store.state!.deviceId);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Process? relay;
  Directory? vault;

  setUpAll(() async {
    HttpOverrides.global = null;
    vault = await Directory.systemTemp.createTemp('sync_devices_vault');
    const port = 18933;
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

  test('names are sealed: the relay lists places, each device reads names',
      () async {
    if (relay == null) return markTestSkipped('python not found');
    final secret = newSyncSecret();
    final tv = _Device('Living room TV');
    final phone = _Device('Pixel 9', kind: 'phone');
    await tv.engine.start(secret);
    await tv.engine.sync();
    await phone.engine.start(secret);
    await phone.engine.sync();

    final client = await tv.client();
    final list = await client.devices();
    client.close();
    expect(list.max, kSyncMaxDevices);
    expect(list.devices, hasLength(2));
    final byName = {for (final d in list.devices) d.label!.name: d};
    expect(byName.keys, containsAll(['Living room TV', 'Pixel 9']));
    expect(byName['Living room TV']!.you, isTrue);
    expect(byName['Pixel 9']!.you, isFalse);
    expect(byName['Pixel 9']!.label!.kind, 'phone');
    expect(byName['Pixel 9']!.id, syncDeviceSlot(phone.store.state!.deviceId!));
    // The server only ever saw ciphertext.
    for (final f in vault!.listSync().whereType<File>()) {
      final text = String.fromCharCodes(f.readAsBytesSync());
      expect(text.contains('Living room'), isFalse, reason: f.path);
      expect(text.contains('Pixel'), isFalse, reason: f.path);
    }
  });

  test('a removed device stops at its next sync; its place is free', () async {
    if (relay == null) return markTestSkipped('python not found');
    final secret = newSyncSecret();
    final a = _Device('A'), b = _Device('B');
    await a.engine.start(secret);
    await a.engine.sync();
    await b.engine.start(secret);
    await b.engine.sync();
    final slotB = syncDeviceSlot(b.store.state!.deviceId!);

    final client = await a.client();
    await client.removeDevice(slotB);
    expect((await client.devices()).devices.map((d) => d.id),
        isNot(contains(slotB)));
    client.close();
    await expectLater(b.engine.sync(), throwsA(isA<SyncRemoved>()));
  });

  test('a device refused for the limit lists the places, makes room, joins',
      () async {
    if (relay == null) return markTestSkipped('python not found');
    final secret = newSyncSecret();
    final four = [for (var n = 1; n <= kSyncMaxDevices; n++) _Device('Box $n')];
    for (final d in four) {
      await d.engine.start(secret);
      await d.engine.sync();
    }

    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    CloudSyncService.describe =
        () async => const SyncDeviceLabel(name: 'New phone', kind: 'phone');
    final service = CloudSyncService(storage, store: _MemoryStore());
    await service.init();
    await expectLater(service.joinWithRecoveryCode(syncRecoveryCode(secret)),
        throwsA(isA<SyncDeviceLimit>()));
    expect(service.status, SyncStatus.full);
    expect(service.canListDevices, isTrue);

    final list = await service.devices();
    expect(list.devices.map((d) => d.label?.name),
        unorderedEquals([for (var n = 1; n <= kSyncMaxDevices; n++) 'Box $n']));
    expect(list.devices.any((d) => d.you), isFalse);

    final box2 = list.devices.firstWhere((d) => d.label?.name == 'Box 2');
    await service.removeDevice(box2.id);
    await service.joinAgain();
    expect(service.status, SyncStatus.on);
    final after = await service.devices();
    expect(
        after.devices.map((d) => d.label?.name),
        unorderedEquals([
          for (var n = 1; n <= kSyncMaxDevices; n++)
            if (n != 2) 'Box $n',
          'New phone'
        ]));
    expect(after.devices.singleWhere((d) => d.you).label?.name, 'New phone');

    // The box that was removed is told so.
    await expectLater(four[1].engine.sync(), throwsA(isA<SyncRemoved>()));
  });

  test('a device removed elsewhere shows it and stops syncing', () async {
    if (relay == null) return markTestSkipped('python not found');
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    CloudSyncService.describe =
        () async => const SyncDeviceLabel(name: 'TV', kind: 'tv');
    final store = _MemoryStore();
    final service = CloudSyncService(storage, store: store);
    await service.init();
    await service.setUp();
    final other = _Device('Other');
    await other.engine.start(store.state!.secret);
    await other.engine.sync();
    final client = await other.client();
    await client.removeDevice(syncDeviceSlot(store.state!.deviceId!));
    client.close();

    await service.syncNow();
    expect(service.status, SyncStatus.removed);
    expect(store.state, isNull);
  });

  test('device names: the name given in Android settings wins over the model',
      () {
    String pick(String? g) => pickSyncDeviceName(g, 'Formuler', 'Z11 Pro MAX',
        fallback: 'Android TV');
    expect(pick('Living room box'), 'Living room box');
    expect(pick('  Basement  '), 'Basement');
    // The factory default is not a choice.
    expect(pick('Z11 Pro MAX'), 'Formuler Z11 Pro MAX');
    expect(pick('Formuler Z11 Pro MAX'), 'Formuler Z11 Pro MAX');
    expect(pick('formuler z11pro max'), 'Formuler Z11 Pro MAX');
    // None / blank / unreadable.
    expect(pick(null), 'Formuler Z11 Pro MAX');
    expect(pick('   '), 'Formuler Z11 Pro MAX');
    expect(
        pickSyncDeviceName(null, '', '', fallback: 'Android TV'), 'Android TV');
    expect(pick('x' * 60).length, 40);
    // A generic name says less than the model.
    for (final g in [
      'Android TV',
      'Google TV',
      'smart tv',
      'TV Box',
      'Fire TV'
    ]) {
      expect(pick(g), 'Formuler Z11 Pro MAX', reason: g);
    }
    // Amazon's account-made names carry a first name: never shown.
    for (final g in [
      "Alex's Fire TV",
      'Alex\u2019s 2nd Fire TV Stick',
      "Sam's Fire TV Cube"
    ]) {
      expect(pick(g), 'Formuler Z11 Pro MAX', reason: g);
    }
    expect(pick("Alex's den"), "Alex's den");
    // A cut never splits an emoji.
    expect(pick('${'a' * 39}👨‍👩‍👧 end'), '${'a' * 39}👨‍👩‍👧');
  });

  test('device names: the model alone when it carries the maker', () {
    expect(syncDeviceName('onn', 'onn 4K Pro Streaming Device', fallback: 'x'),
        'onn 4K Pro Streaming Device');
    expect(syncDeviceName('homatics', 'Box R 4K Plus', fallback: 'x'),
        'Homatics Box R 4K Plus');
    expect(syncDeviceName('', '', fallback: 'Android TV'), 'Android TV');
    expect(const SyncDeviceLabel(name: 'x', kind: 'tv', app: '1.0.74').encode(),
        '{"n":"x","k":"tv","a":"1.0.74"}');
    expect(SyncDeviceLabel.decode('{"n":"Fire TV"}')?.kind, 'other');
    expect(SyncDeviceLabel.decode('garbage'), isNull);
  });
}
