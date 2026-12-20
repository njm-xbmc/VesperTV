import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nox_iptv/services/play_on_tv/play_on_tv_protocol.dart';
import 'package:nox_iptv/services/play_on_tv/play_on_tv_receiver.dart';
import 'package:nox_iptv/services/play_on_tv/play_on_tv_sender.dart';

/// Play on TV through a profile's own sync (cillfog, 2026-12-18): a phone
/// on profile A's sync only and a Fire Stick with A shared to it found each
/// other on the Wi-Fi, never away from it. The TV polls every sync it is on;
/// the phone looks for TVs on every sync it is on and sends through the one
/// the TV was found on; what comes through A's sync plays only while A is on
/// screen.
void main() {
  const root = 'https://relay.test/api/sync';
  final homeSecret = List<int>.generate(16, (i) => i * 3);
  final profileSecret = List<int>.generate(16, (i) => 200 - i);
  const item = PlayOnTvItem(
      kind: PlayOnTvKind.live, name: 'TSN 1', rawId: 'xt_live_100');

  Future<PlayOnTvSyncAccess> access(List<int> secret, String device,
          {String? viewer}) async =>
      PlayOnTvSyncAccess(
          syncId: 'sync-${secret.first}',
          token: 'token-${secret.first}',
          deviceId: device,
          keys: await PlayOnTvSyncKeys.fromSecret(secret),
          viewer: viewer,
          relayRoot: root);

  Future<int> freeUdpPort() async {
    final s = await RawDatagramSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = s.port;
    s.close();
    return port;
  }

  setUp(() => HttpOverrides.global = null);

  group('the TV', () {
    late PlayOnTvSyncAccess home, profile, phoneOnProfile;
    late List<PlayOnTvMessage> played;
    late String onScreen;
    late List<(String, String)> told;
    late List<String> polled;
    late PlayOnTvReceiver tv;

    setUp(() async {
      home = await access(homeSecret, 'tv-device-0001');
      // A shared here: the TV's place there is its household id.
      profile =
          await access(profileSecret, 'tv-device-0001', viewer: 'guest-a');
      phoneOnProfile = await access(profileSecret, 'phone-device-01');
      played = [];
      onScreen = 'guest-a';
      told = [];
      polled = [];
    });
    tearDown(() => tv.stop());

    Future<Map> sendThroughProfileSync() async {
      final message = PlayOnTvMessage(item: item, fromName: 'Pixel 8');
      final sealed = await sealPlayOnTv(
          phoneOnProfile.keys.key,
          utf8.encode(jsonEncode(message.toJson())),
          PlayOnTvAad.relay(profile.slot));
      final replied = Completer<Map>();
      var handed = false;
      final relay = MockClient((req) async {
        if (req.method == 'GET' && req.url.path.endsWith('/play')) {
          final sync = req.url.pathSegments[req.url.pathSegments.length - 2];
          polled.add(sync);
          if (sync == profile.syncId && !handed) {
            expect(req.headers['X-Vault-Token'], profile.token);
            handed = true;
            return http.Response(
                jsonEncode({
                  'id': 'r1',
                  'from': phoneOnProfile.slot,
                  'b': base64Url.encode(sealed)
                }),
                200);
          }
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return http.Response('', 204);
        }
        if (req.method == 'POST' && req.url.path.endsWith('/play/reply')) {
          expect(req.url.path, contains(profile.syncId));
          final body = jsonDecode(req.body) as Map;
          final answer = await openPlayOnTvJson(
              profile.keys.key, body['b'], PlayOnTvAad.answer(message.id));
          replied.complete(answer!);
          return http.Response('', 204);
        }
        return http.Response('', 404);
      });
      tv = PlayOnTvReceiver(
        identity: () =>
            PlayOnTvIdentity.fromSeed('tv-id-1', List.filled(32, 7)),
        name: () => 'Fire Stick',
        trust: _Trust(),
        syncAccess: () async => home,
        profileAccesses: () async => [profile],
        viewerOnScreen: (v) => v == onScreen,
        onOtherProfile: (phone, viewer) => told.add((phone, viewer)),
        handler: (m, {required via}) async {
          played.add(m);
          return const PlayOnTvAnswer(PlayOnTvResult.playing, title: 'TSN 1');
        },
        askAllow: (_) async => fail('a synced phone is never asked about'),
        appHeaders: const {},
        discoveryPort: await freeUdpPort(),
        httpPort: 0,
        bindAddress: InternetAddress.loopbackIPv4,
        client: relay,
        log: (_) {},
      );
      await tv.start();
      return replied.future.timeout(const Duration(seconds: 5));
    }

    test('polls the household sync and the profile sync; A on screen plays',
        () async {
      final answer = await sendThroughProfileSync();
      expect(answer['r'], 'playing');
      expect(played, hasLength(1));
      expect(polled.toSet(), {home.syncId, profile.syncId});
      expect(tv.polling, {home.syncId, profile.syncId});
      expect(told, isEmpty);
    });

    test('another profile on screen: not played, the phone and TV are told',
        () async {
      onScreen = 'main';
      final answer = await sendThroughProfileSync();
      expect(answer['r'], 'otherprofile');
      expect(played, isEmpty);
      expect(told, [('Pixel 8', 'guest-a')]);
      // A phone from before reads it as "failed".
      expect(PlayOnTvResult.parse('otherprofile'), PlayOnTvResult.otherprofile);
      expect(PlayOnTvResult.parse('nothing-known'), PlayOnTvResult.failed);
    });

    test('another profile sync shows up: its poll starts at the next poll',
        () async {
      var profiles = <PlayOnTvSyncAccess>[];
      final relay = MockClient((req) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return http.Response('', 204);
      });
      tv = PlayOnTvReceiver(
        identity: () =>
            PlayOnTvIdentity.fromSeed('tv-id-1', List.filled(32, 7)),
        name: () => 'Fire Stick',
        trust: _Trust(),
        syncAccess: () async => home,
        profileAccesses: () async => profiles,
        handler: (m, {required via}) async =>
            const PlayOnTvAnswer(PlayOnTvResult.playing),
        askAllow: (_) async => false,
        appHeaders: const {},
        discoveryPort: await freeUdpPort(),
        httpPort: 0,
        bindAddress: InternetAddress.loopbackIPv4,
        client: relay,
        log: (_) {},
      );
      await tv.start();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(tv.polling, {home.syncId});
      profiles = [profile]; // switched to A
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(tv.polling, {home.syncId, profile.syncId});
      profiles = []; // switched away
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(tv.polling, {home.syncId});
    });

    test('a profile sync this TV leaves stops its poll', () async {
      var profiles = [profile];
      final relay = MockClient((req) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return http.Response('', 204);
      });
      tv = PlayOnTvReceiver(
        identity: () =>
            PlayOnTvIdentity.fromSeed('tv-id-1', List.filled(32, 7)),
        name: () => 'Fire Stick',
        trust: _Trust(),
        syncAccess: () async => null,
        profileAccesses: () async => profiles,
        handler: (m, {required via}) async =>
            const PlayOnTvAnswer(PlayOnTvResult.playing),
        askAllow: (_) async => false,
        appHeaders: const {},
        discoveryPort: await freeUdpPort(),
        httpPort: 0,
        bindAddress: InternetAddress.loopbackIPv4,
        client: relay,
        log: (_) {},
      );
      await tv.start();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(tv.polling, {profile.syncId},
          reason: 'no household sync: the profile sync alone');
      profiles = [];
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(tv.polling, isEmpty);
    });
  });

  group('the phone', () {
    late PlayOnTvSyncAccess home, profile;
    late int udpPort;

    setUp(() async {
      home = await access(homeSecret, 'phone-device-01');
      profile = await access(profileSecret, 'phone-device-01', viewer: 'a');
      udpPort = await freeUdpPort();
    });

    const tvOnProfile = PlayOnTvSyncedDevice(
        slot: 'tvslot0000000000000000000000000a',
        name: 'Fire Stick',
        kind: 'tv',
        receiverId: 'tv-id-1',
        online: true);

    PlayOnTvSender phone(
            {PlayOnTvSyncAccess? household,
            List<PlayOnTvSyncedDevice> homeDevices = const [],
            required List<PlayOnTvSyncedDevice> profileDevices,
            http.Client? client}) =>
        PlayOnTvSender(
          identity: () =>
              PlayOnTvIdentity.fromSeed('phone', List.filled(32, 9)),
          name: () => 'Pixel 8',
          syncAccess: () async => household,
          syncedDevices: () async => homeDevices,
          profileAccesses: () async => [profile],
          syncedDevicesOn: (a) async {
            expect(a.syncId, profile.syncId);
            return profileDevices;
          },
          appHeaders: const {},
          discoveryPort: udpPort,
          probeTargets: () async => [InternetAddress.loopbackIPv4],
          client: client,
          log: (_) {},
        );

    test('only a profile sync: the TV is found there and reached through it',
        () async {
      final sent = <String>[];
      final relay = MockClient((req) async {
        sent.add(req.url.path);
        expect(req.headers['X-Vault-Token'], profile.token);
        final slot = req.url.pathSegments.last;
        final m = PlayOnTvMessage.fromJson(await openPlayOnTvJson(
            profile.keys.key,
            base64Url.encode(req.bodyBytes),
            PlayOnTvAad.relay(slot)));
        expect(m, isNotNull, reason: 'sealed with the profile sync\'s key');
        return http.Response.bytes(
            await sealPlayOnTv(
                profile.keys.key,
                utf8.encode(jsonEncode({'r': 'playing'})),
                PlayOnTvAad.answer(m!.id)),
            200);
      });
      final sender = phone(profileDevices: [tvOnProfile], client: relay);
      final tvs = await sender.targets();
      expect(tvs, hasLength(1));
      final tv = tvs.single;
      expect((tv.id, tv.slot, tv.relayOnline, tv.via?.syncId),
          ('tv-id-1', tvOnProfile.slot, true, profile.syncId));
      expect((await sender.send(tv, item)).result, PlayOnTvResult.playing);
      expect(sent, ['/api/sync/${profile.syncId}/play/${tvOnProfile.slot}']);
    });

    test('a TV on both syncs is listed once, through the household\'s',
        () async {
      const onHome = PlayOnTvSyncedDevice(
          slot: 'homeslot00000000000000000000000a',
          name: 'Fire Stick',
          kind: 'tv',
          receiverId: 'tv-id-1',
          online: true);
      final tvs = await phone(
          household: home,
          homeDevices: [onHome],
          profileDevices: [tvOnProfile]).targets();
      expect(tvs, hasLength(1));
      expect((tvs.single.slot, tvs.single.via?.syncId),
          (onHome.slot, home.syncId));
    });

    test('the household says it is closed, the profile sync open: that one',
        () async {
      const closedHome = PlayOnTvSyncedDevice(
          slot: 'homeslot00000000000000000000000a',
          name: 'Fire Stick',
          kind: 'tv',
          receiverId: 'tv-id-1');
      final tvs = await phone(
          household: home,
          homeDevices: [closedHome],
          profileDevices: [tvOnProfile]).targets();
      expect(tvs, hasLength(1));
      expect((tvs.single.slot, tvs.single.via?.syncId, tvs.single.relayOnline),
          (tvOnProfile.slot, profile.syncId, true));
    });
  });
}

class _Trust implements PlayOnTvTrust {
  var _allowed = <PlayOnTvAllowed>[];
  @override
  List<PlayOnTvAllowed> load() => List.of(_allowed);
  @override
  Future<void> save(List<PlayOnTvAllowed> allowed) async => _allowed = allowed;
}
