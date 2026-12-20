import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:nox_iptv/l10n/fr.dart';
import 'package:nox_iptv/screens/vesper_remote/web_remote_qr_screen.dart';
import 'package:nox_iptv/services/play_on_tv/play_on_tv_protocol.dart';
import 'package:nox_iptv/services/play_on_tv/play_on_tv_receiver.dart';
import 'package:nox_iptv/services/vesper_remote/remote_protocol.dart';
import 'package:nox_iptv/services/vesper_remote/remote_server.dart';
import 'package:nox_iptv/services/vesper_remote/web_remote_page.dart';

/// Vesper Remote on the web (owner, 2026-12-15): the page the TV serves
/// (assets/remote/remote.html, tested with node in web_remote.test.mjs)
/// and the TV's side of it. The vectors below were made with node's own
/// ChaCha20-Poly1305 and HKDF: the page's JavaScript must give the same
/// bytes (web_remote.test.mjs checks the same ones), and so must Dart.
void main() {
  final base = List<int>.generate(32, (i) => i);
  List<int> hex(String h) => [
        for (var i = 0; i < h.length; i += 2)
          int.parse(h.substring(i, i + 2), radix: 16)
      ];
  String toHex(List<int> b) =>
      b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

  const session =
      '9ef57cf04b55ed64696a1543ddf997bb6aac69ee602c727158c35dbbcb9bcb2f';

  group('the same bytes as the page', () {
    test('the session key (HKDF-SHA256, as the app)', () async {
      expect(
          toHex(await deriveRemoteSessionKey(
              base, 'chal-123', 'nonce-abcdefghijklmnop')),
          session);
    });

    test('frames both ways (ChaCha20-Poly1305)', () async {
      final tv = RemoteCipher(hex(session),
          sending: RemoteDirection.toPhone,
          receiving: RemoteDirection.toTv,
          web: true);
      final phoneFrame = hex('0000000000000001408cd4ea9e0689e8a535a565fab148'
          'a8387eba56acccd5522efc8629a1c016');
      final opened = await tv.open(phoneFrame);
      expect(opened?.json, {'y': 'p', 't': 1});
      final ack = await tv.seal(const RemoteAck(1, 250).toJson());
      expect(
          toHex(ack.frame),
          '0000000000000001cce5710aa0f6ba4ebe55e317e3ad750c180c9abc40e2e33ee3'
          '1366cbe055789d6037dbb28e6921f5f1');
      // The app's own frames are still AES-GCM: a web frame doesn't open
      // there.
      final app = RemoteCipher(hex(session),
          sending: RemoteDirection.toPhone, receiving: RemoteDirection.toTv);
      expect(await app.open(phoneFrame), isNull);
    });

    test('the join box opens with the QR key, for that TV and challenge',
        () async {
      const box = 'AmRlZmdoaWprbG1ub08z1eiihx8Ck7F7GtCl-vhS_LBD-jLJgeRL1IjLTx'
          'UnvN5pBBhZ8fynsdTCZcU';
      final aad = RemoteAad.join('web', 'tv-id-1', 'chal-123');
      expect(await openRemoteWebJson(base, box, aad),
          {'n': 'iPhone', 'k': 'web', 't': 1});
      expect(
          await openRemoteWebJson(
              base, box, RemoteAad.join('web', 'tv-id-1', 'chal-999')),
          isNull);
      expect(await openRemoteWebJson(List.filled(32, 1), box, aad), isNull);
      // And Dart's own box opens again.
      final mine = await sealRemoteWebJson(base, {'n': 'x'}, aad);
      expect(await openRemoteWebJson(base, mine, aad), {'n': 'x'});
    });
  });

  group('the QR key', () {
    test('fragment and allowed-list forms come back the same', () {
      final key = WebRemoteKey.create('tv-id-1');
      final back = WebRemoteKey.parse(key.fragment)!;
      expect(back.tvId, 'tv-id-1');
      expect(back.keyId, key.keyId);
      expect(back.key, key.key);
      final stored = WebRemoteKey.fromStored(key.stored)!;
      expect(stored.keyId, key.keyId);
      expect(stored.key, key.key);
      // A phone's X25519 key in the same list is not a web remote.
      expect(WebRemoteKey.fromStored('AbCdEf0123'), isNull);
      expect(WebRemoteKey.parse('tv.kid'), isNull);
      expect(WebRemoteKey.parse('tv.kid.short'), isNull);
    });
  });

  group('the TV serving the page and taking its join (real sockets)', () {
    late PlayOnTvReceiver tv;
    late _Host host;
    late List<PlayOnTvAllowed> allowed;
    late List<String> asked;
    final identity = PlayOnTvIdentity.fromSeed('tv-id-1', List.filled(32, 7));

    setUp(() async {
      HttpOverrides.global = null;
      host = _Host();
      allowed = [];
      asked = [];
      final udp = await RawDatagramSocket.bind(InternetAddress.loopbackIPv4, 0);
      final udpPort = udp.port;
      udp.close();
      tv = PlayOnTvReceiver(
        identity: () => identity,
        name: () => 'Living room',
        trust: _Trust(() => allowed, (l) => allowed = l),
        syncAccess: () async => null,
        handler: (m, {required via}) async =>
            const PlayOnTvAnswer(PlayOnTvResult.playing),
        askAllow: (phone) async {
          asked.add(phone);
          return true;
        },
        appHeaders: const {},
        discoveryPort: udpPort,
        httpPort: 0,
        bindAddress: InternetAddress.loopbackIPv4,
        log: (_) {},
      );
      tv.webFile = (path) async => switch (path) {
            '/remote' => (
                bytes: utf8.encode('<html>page</html>'),
                type: ContentType.html
              ),
            '/remote/icon.png' => (
                bytes: [1, 2, 3],
                type: ContentType('image', 'png')
              ),
            _ => null,
          };
      tv.remote = VesperRemoteServer(
        identity: () => identity,
        name: () => 'Living room',
        syncAccess: () async => null,
        allow: tv.allowRemote,
        webKey: tv.webRemoteKey,
        webJoined: tv.webRemoteJoined,
        host: () => host,
        log: (_) {},
      );
      await tv.start();
    });

    tearDown(() => tv.stop());

    Future<void> until(bool Function() done) async {
      final end = DateTime.now().add(const Duration(seconds: 5));
      while (!done()) {
        if (DateTime.now().isAfter(end)) fail('timed out');
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    }

    test('the page, its icon; a socket path it doesn\'t know: 404', () async {
      final client = HttpClient();
      addTearDown(client.close);
      Future<HttpClientResponse> get(String path) async =>
          (await client.get('127.0.0.1', tv.port!, path)).close();
      final page = await get('/remote');
      expect(page.statusCode, 200);
      expect(page.headers.contentType?.mimeType, 'text/html');
      expect(page.headers.value('content-security-policy'),
          contains("connect-src 'self' ws:"));
      expect(page.headers.value('x-frame-options'), 'DENY');
      expect(await utf8.decodeStream(page), '<html>page</html>');
      final icon = await get('/remote/icon.png');
      expect(icon.statusCode, 200);
      await icon.drain<void>();
      final none = await get('/remote/nothing');
      expect(none.statusCode, 404);
      await none.drain<void>();
      // No remote on this TV (an Apple TV, a computer): no page either.
      final remote = tv.remote;
      tv.remote = null;
      final off = await get('/remote');
      expect(off.statusCode, 404);
      await off.drain<void>();
      tv.remote = remote;
    });

    test('the QR key joins with no question, then stays allowed', () async {
      final key = tv.newWebRemote('tv-id-1');
      final first = await _webJoin(tv.port!, key);
      expect(first.result, 'ok');
      expect(asked, isEmpty);
      expect(host.joinedPhone, 'iPhone');
      // The TV's frames are the web's (ChaCha20-Poly1305): its state opens.
      final state = await first.next();
      expect(state?['y'], 's');
      await first.send(const RemoteKey(RemoteKeys.ok, RemoteKeyAction.press));
      await until(() => host.keys.contains('23p'));
      expect(allowed.single.name, 'iPhone');
      expect(WebRemoteKey.fromStored(allowed.single.key)?.keyId, key.keyId);
      await first.close();
      // From the Home screen later: the same key, from the allowed list now.
      final again = await _webJoin(tv.port!, key);
      expect(again.result, 'ok');
      expect(allowed, hasLength(1));
      await again.close();
    });

    test('an unknown key, the wrong key, a forgotten one: refused', () async {
      final key = tv.newWebRemote('tv-id-1');
      final stranger = WebRemoteKey.create('tv-id-1');
      expect((await _webJoin(tv.port!, stranger)).result, 'refused');
      final wrong = WebRemoteKey(
          tvId: 'tv-id-1', keyId: key.keyId, key: List.filled(32, 9));
      expect((await _webJoin(tv.port!, wrong)).result, 'refused');
      final ok = await _webJoin(tv.port!, key);
      expect(ok.result, 'ok');
      await ok.close();
      // Settings > Play on TV > Forget allowed phones.
      allowed = [];
      tv.forgetWebPending();
      expect((await _webJoin(tv.port!, key)).result, 'refused');
      // A QR code shown but never used is forgotten too.
      final unused = tv.newWebRemote('tv-id-1');
      tv.forgetWebPending();
      expect((await _webJoin(tv.port!, unused)).result, 'refused');
      expect(host.keys, isEmpty);
    });
  });

  group('the page in the TV\'s language', () {
    test('every text the page shows is one the TV translates', () {
      final html = File('assets/remote/remote.html').readAsStringSync();
      final used = {
        for (final m
            in RegExp(r"""\bt\('((?:[^'\\]|\\.)*)'""").allMatches(html))
          m.group(1)!.replaceAll(r"\'", "'"),
        for (final m in RegExp(r'\bt\("((?:[^"\\]|\\.)*)"').allMatches(html))
          m.group(1)!,
      };
      expect(used.difference(WebRemotePage.strings.toSet()), isEmpty);
      for (final en in WebRemotePage.strings) {
        expect(kFr[en], isNotNull, reason: en);
      }
    });

    test('the words go into the page, and no text can close its script', () {
      const html = '<script>const STRINGS = /*VTV_STRINGS*/{};</script>';
      final out = WebRemotePage.pageIn(
          html,
          (en) => switch (en) {
                'Settings' => 'Paramètres',
                'Back' => '</script><b>',
                _ => en,
              });
      expect(out, contains('"Settings":"Paramètres"'));
      expect(out, isNot(contains('</script><b>')));
      expect(out, contains(r'\u003c/script>\u003cb>'));
      // English words aren't repeated.
      expect(out, isNot(contains('"Home"')));
    });

    test('Add to Home Screen keeps the address it opened (no start_url)', () {
      final m = jsonDecode(WebRemotePage.manifest) as Map;
      expect(m['display'], 'standalone');
      expect(m.containsKey('start_url'), isFalse);
      expect((m['icons'] as List).single['src'], '/remote/icon.png');
    });
  });

  group('the TV\'s QR screen', () {
    testWidgets('shows the code and the address, never the key as text',
        (tester) async {
      const link = 'http://10.0.0.64:47632/remote#tv.kid.KEYKEYKEY';
      await tester.pumpWidget(
          MaterialApp(
          home: WebRemoteQrScreen(computer: false, link: () async => link)));
      await tester.pump();
      await tester.pump();
      final qr = tester
          .widget<QrImageView>(find.byKey(const ValueKey('web-remote-qr')));
      expect(qr, isNotNull);
      expect(find.text('http://10.0.0.64:47632/remote'), findsOneWidget);
      expect(find.textContaining('KEYKEYKEY'), findsNothing);
    });

    testWidgets('no address on a home network: says to connect the Wi-Fi',
        (tester) async {
      await tester.pumpWidget(
          MaterialApp(
          home: WebRemoteQrScreen(computer: false, link: () async => null)));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.text('Connect this TV to Wi-Fi to use Vesper Remote.'),
          findsOneWidget);
      expect(find.byType(QrImageView), findsNothing);
    });
  });
}

/// The page's join, in Dart (the node test checks the page does the same).
Future<
    ({
      String result,
      Future<Map<String, Object?>?> Function() next,
      Future<void> Function(RemoteMessage) send,
      Future<void> Function() close,
    })> _webJoin(int port, WebRemoteKey key) async {
  final ws = await WebSocket.connect('ws://127.0.0.1:$port$kRemotePath');
  final frames = StreamIterator(ws);
  await frames.moveNext();
  final hello = RemoteHello.fromJson(jsonDecode(frames.current as String))!;
  final nonce = RemoteJoin.newNonce();
  final sealed = await sealRemoteWebJson(
      key.key,
      RemoteJoin.whoJson('iPhone', kind: 'web'),
      RemoteAad.join('web', hello.id, hello.challenge));
  ws.add(jsonEncode(
      RemoteJoin(mode: 'web', nonce: nonce, sealed: sealed, keyId: key.keyId)
          .toJson()));
  var result = 'closed';
  if (await frames.moveNext() && frames.current is String) {
    result = (jsonDecode(frames.current as String) as Map)['j'] as String;
  }
  final cipher = RemoteCipher(
      await deriveRemoteSessionKey(key.key, hello.challenge, nonce),
      sending: RemoteDirection.toTv,
      receiving: RemoteDirection.toPhone,
      web: true);
  return (
    result: result,
    next: () async {
      if (!await frames.moveNext()) return null;
      final data = frames.current;
      return data is List<int> ? (await cipher.open(data))?.json : null;
    },
    send: (RemoteMessage m) async =>
        ws.add((await cipher.seal(m.toJson())).frame),
    close: () async {
      await ws.close();
      await frames.cancel();
    },
  );
}

class _Host implements RemoteTvHost {
  final keys = <String>[];
  String? joinedPhone;

  @override
  Future<void> key(int code, RemoteKeyAction action) async =>
      keys.add('$code${action.code}');
  @override
  Future<void> releaseKeys() async {}
  @override
  String? keyNotes() => null;
  @override
  Future<void> action(String id) async {}
  @override
  Future<bool> open(String tab) async => true;
  @override
  Future<bool> text(String f, String value, {required bool submit}) async =>
      false;
  @override
  Future<void> reorder(List<String> t, List<String> m) async {}
  @override
  RemoteState state() => const RemoteState(
      now: RemoteNow(kind: 'live', title: 'TSN 1'),
      tabs: [RemoteTab('TV', 'TV')]);
  @override
  void sessionsChanged(int open, {String? phone}) {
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
  Future<void> save(List<PlayOnTvAllowed> list) async => _save(list);
}
