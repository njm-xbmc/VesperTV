import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/play_on_tv/play_on_tv_protocol.dart';
import 'package:nox_iptv/services/play_on_tv/play_on_tv_receiver.dart';
import 'package:nox_iptv/services/vesper_remote/remote_client.dart';
import 'package:nox_iptv/services/vesper_remote/remote_protocol.dart';
import 'package:nox_iptv/services/vesper_remote/remote_server.dart';

/// Vesper Remote over real loopback sockets: the TV's Play on TV server
/// with the remote on it, the phone's client, a fake TV app behind it.
void main() {
  final syncSecret = List<int>.generate(16, (i) => i * 3);

  Future<PlayOnTvSyncAccess> access(List<int> secret, String device) async =>
      PlayOnTvSyncAccess(
          syncId: 'sync',
          token: 'token',
          deviceId: device,
          keys: await PlayOnTvSyncKeys.fromSecret(secret));

  late PlayOnTvReceiver tv;
  late _FakeHost host;
  late List<String> asked;
  late bool allowAnswer;
  late List<PlayOnTvAllowed> allowedStore;
  PlayOnTvSyncAccess? tvAccess;

  setUp(() async {
    HttpOverrides.global = null;
    host = _FakeHost();
    asked = [];
    allowAnswer = true;
    allowedStore = [];
    final identity = PlayOnTvIdentity.fromSeed('tv-id-1', List.filled(32, 7));
    tvAccess = await access(syncSecret, 'tv-device-0001');
    final udp = await RawDatagramSocket.bind(InternetAddress.loopbackIPv4, 0);
    final udpPort = udp.port;
    udp.close();
    tv = PlayOnTvReceiver(
      identity: () => identity,
      name: () => 'Living room',
      trust: _Trust(() => allowedStore, (l) => allowedStore = l),
      syncAccess: () async => tvAccess,
      handler: (m, {required via}) async =>
          const PlayOnTvAnswer(PlayOnTvResult.playing),
      askAllow: (phone) async {
        asked.add('play:$phone');
        return allowAnswer;
      },
      askRemote: (phone) async {
        asked.add('remote:$phone');
        return allowAnswer;
      },
      appHeaders: const {},
      discoveryPort: udpPort,
      httpPort: 0,
      bindAddress: InternetAddress.loopbackIPv4,
      log: (_) {},
    );
    tv.remote = VesperRemoteServer(
      identity: () => identity,
      name: () => 'Living room',
      syncAccess: () async => tvAccess,
      allow: tv.allowRemote,
      host: () => host,
      log: (_) {},
    );
    await tv.start();
  });

  tearDown(() => tv.stop());

  VesperRemoteClient phone({PlayOnTvSyncAccess? sync, int seed = 9}) =>
      VesperRemoteClient(
        identity: () =>
            PlayOnTvIdentity.fromSeed('phone', List.filled(32, seed)),
        name: () => 'Pixel 8',
        syncAccess: () async => sync,
        log: (_) {},
      );

  Future<void> until(bool Function() done,
      {Duration limit = const Duration(seconds: 5)}) async {
    final end = DateTime.now().add(limit);
    while (!done()) {
      if (DateTime.now().isAfter(end)) fail('timed out');
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  Future<VesperRemoteClient> joined(
      {PlayOnTvSyncAccess? sync, int seed = 9}) async {
    final c = phone(sync: sync, seed: seed);
    await c.connect(InternetAddress.loopbackIPv4, tv.port!, tvId: 'tv-id-1');
    await until(() => c.status == RemoteStatus.connected);
    return c;
  }

  test('a phone on the TV\'s sync joins without a question', () async {
    final c = await joined(sync: await access(syncSecret, 'phone-device'));
    expect(c.trust, 'sync');
    expect(c.tvName, 'Living room');
    expect(asked, isEmpty);
    expect(host.sessions, 1);
    expect(host.joinedPhone, 'Pixel 8');
    await until(() => c.state != null);
    expect(c.state!.pillTabs.map((t) => t.id), ['Home', 'TV', 'sports']);
    await c.close();
    await until(() => host.sessions == 0);
  });

  test('an unknown phone: the TV asks once, then it is allowed', () async {
    final c = await joined();
    expect(c.trust, 'pair');
    expect(asked, ['remote:Pixel 8']);
    expect(allowedStore, hasLength(1));
    await c.close();
    // Allowed now: no question the next time (Play on TV's list too).
    final again = await joined();
    expect(asked, ['remote:Pixel 8']);
    await again.close();
  });

  test('the viewer says no: refused, nothing remembered', () async {
    allowAnswer = false;
    final c = phone();
    await c.connect(InternetAddress.loopbackIPv4, tv.port!);
    await until(() => c.status == RemoteStatus.refused);
    expect(allowedStore, isEmpty);
    expect(host.keys, isEmpty);
    await c.close();
  });

  test('keys arrive in order; a hold is down then up; each is acked', () async {
    final c = await joined(sync: await access(syncSecret, 'phone-device'));
    c.key(RemoteKeys.right, RemoteKeyAction.down);
    c.key(RemoteKeys.right, RemoteKeyAction.up);
    c.key(RemoteKeys.ok, RemoteKeyAction.down);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    c.key(RemoteKeys.ok, RemoteKeyAction.up);
    c.action('home');
    c.key(3, RemoteKeyAction.press); // Android's Home: never sent on
    await until(() => host.actions.isNotEmpty && c.latency.presses >= 4);
    expect(host.keys, ['22d', '22u', '23d', '23u']);
    expect(host.actions, ['home']);
    expect(c.latency.p50, isNotNull);
    expect(c.latency.summary, startsWith('press -> TV '));
    await c.close();
  });

  test('a session that ends mid-hold lets the key go', () async {
    final c = await joined(sync: await access(syncSecret, 'phone-device'));
    c.key(RemoteKeys.down, RemoteKeyAction.down);
    await until(() => host.keys.isNotEmpty);
    await c.close();
    await until(() => host.released > 0);
  });

  test('pings come back as round trips', () async {
    final c = await joined(sync: await access(syncSecret, 'phone-device'));
    await until(() => c.latency.rttP50 != null);
    expect(c.latency.presses, 0);
    await c.close();
  });

  test('reorder round trip: the phone\'s order becomes the TV\'s', () async {
    final c = await joined(sync: await access(syncSecret, 'phone-device'));
    await until(() => c.state != null);
    c.reorder(['sports', 'Home'], ['TV']);
    // Shown on the phone at once.
    expect(c.state!.pillTabs.map((t) => t.id), ['sports', 'Home']);
    await until(() => host.orders.isNotEmpty);
    expect(host.orders.single.$1, ['sports', 'Home']);
    expect(host.orders.single.$2, ['TV']);
    // The TV's next state confirms it.
    await until(() => c.state!.moreTabs.map((t) => t.id).join() == 'TV');
    expect(c.state!.pillTabs.map((t) => t.id), ['sports', 'Home']);
    await c.close();
  });

  test('text round trip: a focused field shows, typing reaches it', () async {
    final c = await joined(sync: await access(syncSecret, 'phone-device'));
    host.field = const RemoteField(
        id: 'f1', label: 'Search', action: 'search', value: '');
    tv.remote!.changed();
    await until(() => c.state?.field?.id == 'f1');
    c.text('f1', 'the off');
    c.text('f1', 'the office', submit: true);
    c.text('old', 'lost'); // a field that lost focus: dropped by the TV
    await until(() => host.texts.length == 3);
    expect(host.texts.take(2), ['f1=the off', 'f1=the office!']);
    await until(() => c.state?.field?.value == 'the office');
    // Focus leaves the field: the phone's box goes.
    host.field = null;
    tv.remote!.changed();
    await until(() => c.state != null && c.state!.field == null);
    await c.close();
  });

  test('a replayed frame is taken once by the TV', () async {
    // A hand-made phone on the sync: hello, join, then one key frame sent
    // twice on the socket.
    final ws = await WebSocket.connect(
        'ws://${InternetAddress.loopbackIPv4.address}:${tv.port}$kRemotePath');
    final texts = StreamController<String>();
    ws.listen((d) {
      if (d is String) texts.add(d);
    });
    final reader = StreamIterator(texts.stream);
    expect(await reader.moveNext(), isTrue);
    final hello = RemoteHello.fromJson(jsonDecode(reader.current))!;
    final keys = tvAccess!.keys;
    final nonce = RemoteJoin.newNonce();
    ws.add(jsonEncode(RemoteJoin(
            mode: 'sync',
            nonce: nonce,
            sealed: await sealPlayOnTvJson(keys.key, RemoteJoin.whoJson('Raw'),
                RemoteAad.join('sync', hello.id, hello.challenge)))
        .toJson()));
    expect(await reader.moveNext(), isTrue);
    expect(jsonDecode(reader.current)['j'], 'ok');
    final cipher = RemoteCipher(
        await deriveRemoteSessionKey(keys.key, hello.challenge, nonce),
        sending: RemoteDirection.toTv,
        receiving: RemoteDirection.toPhone);
    final frame = await cipher
        .seal(const RemoteKey(RemoteKeys.left, RemoteKeyAction.press).toJson());
    ws.add(frame.frame);
    ws.add(frame.frame);
    final next = await cipher
        .seal(const RemoteKey(RemoteKeys.up, RemoteKeyAction.press).toJson());
    ws.add(next.frame);
    await until(() => host.keys.length >= 2);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(host.keys, ['21p', '19p']);
    await ws.close();
    // Not awaited: its iterator isn't reading, so the done never lands.
    unawaited(texts.close());
  });

  test('a sealed join for another TV\'s challenge is refused', () async {
    final ws = await WebSocket.connect(
        'ws://${InternetAddress.loopbackIPv4.address}:${tv.port}$kRemotePath');
    final texts = StreamController<String>();
    ws.listen((d) {
      if (d is String) texts.add(d);
    }, onDone: texts.close);
    final reader = StreamIterator(texts.stream);
    expect(await reader.moveNext(), isTrue);
    final hello = RemoteHello.fromJson(jsonDecode(reader.current))!;
    ws.add(jsonEncode(RemoteJoin(
            mode: 'sync',
            nonce: RemoteJoin.newNonce(),
            sealed: await sealPlayOnTvJson(
                tvAccess!.keys.key,
                RemoteJoin.whoJson('Raw'),
                RemoteAad.join('sync', hello.id, 'an-old-challenge')))
        .toJson()));
    expect(await reader.moveNext(), isTrue);
    expect(jsonDecode(reader.current)['j'], 'refused');
    expect(host.sessions, 0);
  });
}

class _FakeHost implements RemoteTvHost {
  final keys = <String>[];
  final actions = <String>[];
  final texts = <String>[];
  final orders = <(List<String>, List<String>)>[];
  int sessions = 0;
  int released = 0;
  String? joinedPhone;
  RemoteField? field;
  List<String> tabs = ['Home', 'TV', 'sports'];
  List<String> more = ['recordings'];

  @override
  Future<void> key(int code, RemoteKeyAction action) async =>
      keys.add('$code${action.code}');

  @override
  Future<void> releaseKeys() async => released++;
  @override
  String? keyNotes() => null;

  @override
  Future<void> action(String id) async => actions.add(id);

  @override
  Future<bool> open(String tab) async => true;

  @override
  Future<bool> text(String f, String value, {required bool submit}) async {
    texts.add('$f=$value${submit ? '!' : ''}');
    final current = field;
    if (current == null || current.id != f) return false;
    field = RemoteField(
        id: current.id,
        label: current.label,
        action: current.action,
        value: value);
    return true;
  }

  @override
  Future<void> reorder(List<String> t, List<String> m) async {
    orders.add((t, m));
    tabs = t;
    more = m;
  }

  @override
  RemoteState state() => RemoteState(
        now: const RemoteNow(kind: 'live', title: 'TSN 1'),
        section: 'TV',
        tabs: [
          for (final t in tabs) RemoteTab(t, t),
          for (final t in more) RemoteTab(t, t, inMore: true),
        ],
        field: field,
      );

  @override
  void sessionsChanged(int open, {String? phone}) {
    sessions = open;
    if (phone != null) joinedPhone = phone;
  }
}

class _Trust implements PlayOnTvTrust {
  _Trust(this._load, this._save);
  final List<PlayOnTvAllowed> Function() _load;
  final void Function(List<PlayOnTvAllowed>) _save;
  @override
  List<PlayOnTvAllowed> load() => _load();
  @override
  Future<void> save(List<PlayOnTvAllowed> allowed) async => _save(allowed);
}
