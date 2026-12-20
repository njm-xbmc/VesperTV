import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart'
    show playlistServerLogin;
import 'package:nox_iptv/services/device_transfer.dart';
import 'package:nox_iptv/services/tuliprox.dart';
import 'package:nox_iptv/services/tuliprox_session_id.dart';

/// uzumaki (Tuliprox), via the owner 2026-12-01: Tuliprox users' sync could
/// live on their own server, "that way they could sync as many devices as
/// they wish". Tuliprox 3.3.215 (PR #1018) keeps it under the Player API
/// (`/api/v1/me/vesper-sync`, Bearer sign-in, no device limit), announced in
/// `GET /api/v1/me/capabilities` (`vesper_sync`, `vesper_sync_path`).
void main() {
  const tpx = SyncServer('https://tpx.example.com/admin/api/v1/me/vesper-sync',
      tuliprox: true,
      base: 'https://tpx.example.com/admin',
      user: 'viewer1',
      pass: 's3cret');

  group('SyncState remembers its server', () {
    final secret = List<int>.generate(kSyncSecretLength, (i) => i);

    test('saved and read back with its sign-in; none = our relay', () {
      final s = SyncState(secret: secret, deviceId: 'dev0123456789abcd');
      expect(SyncState.fromJson(s.toJson())!.server, isNull);
      final moved = s.copyWith(server: tpx);
      final back = SyncState.fromJson(jsonDecode(jsonEncode(moved.toJson())))!;
      expect(back.server, tpx);
      expect(back.server!.user, 'viewer1');
      expect(back.server!.pass, 's3cret');
      expect('${back.server}', isNot(contains('s3cret')),
          reason: 'logs name the host only');
      expect(back.server!.host, 'tpx.example.com');
    });

    test('copyWith keeps it unless told; relay clears it', () {
      final s = SyncState(secret: secret, server: tpx);
      expect(s.copyWith(version: 3).server, tpx);
      expect(s.copyWith(server: SyncState.relay).server, isNull);
    });

    test('a moved state keeps unsent changes, takes the given base', () {
      final s = SyncState(
          secret: secret,
          deviceId: 'dev0123456789abcd',
          version: 9,
          pending: const {'fav': 5},
          server: tpx);
      final back = s.movedTo(null, version: 0, base: null);
      expect(back.server, isNull);
      expect(back.version, 0);
      expect(back.base, isNull);
      expect(back.pending, {'fav': 5});
      expect(back.deviceId, 'dev0123456789abcd');
    });

    test('a saved server that is not a web address is ignored', () {
      expect(SyncServer.fromJson({'root': 'file:///etc'}), isNull);
      expect(SyncServer.fromJson({'root': '/relative'}), isNull);
      expect(SyncServer.fromJson({'root': 'https://a.b/x/'})!.root,
          'https://a.b/x');
      expect(SyncServer.fromJson({'root': 'https://a.b/x', 'tuliprox': true}),
          isNull,
          reason: 'a Tuliprox needs its Player API address and user');
    });
  });

  group('the client on a Tuliprox', () {
    late HttpServer server;
    final seen = <String>[];
    final auth = <String?>[];
    final apps = <String>[];
    var signIns = 0;

    /// What the fake Tuliprox answers to the next sync GET.
    late ({int status, String body}) Function(HttpRequest req) answer;

    setUp(() async {
      seen.clear();
      auth.clear();
      apps.clear();
      signIns = 0;
      SyncClient.appVersion = '1.0.76';
      answer = (_) => (status: 404, body: '');
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) async {
        seen.add('${req.method} ${req.uri.path}');
        auth.add(req.headers.value('authorization'));
        apps.add('${req.headers.value('x-player-app')} | '
            '${req.headers.value('x-vespertv-app')}');
        await req.drain<void>();
        final res = req.response;
        if (req.headers.value('authorization') == null) {
          res.statusCode = 401;
        } else if (req.method == 'GET' && req.uri.path.endsWith('/devices')) {
          res.headers.contentType = ContentType.json;
          res.write(jsonEncode({
            'max': 0,
            'idle': 2592000,
            'now': 1764590000,
            'devices': [
              {'id': 'h1', 'seen': 1764590000, 'you': true},
              {'id': 'h2', 'seen': 1764500000, 'you': false},
            ],
          }));
        } else if (req.method == 'GET') {
          final a = answer(req);
          res.statusCode = a.status;
          res.write(a.body);
        } else {
          res.statusCode = 204;
        }
        await res.close();
      });
      SyncServer.authFor = (s, {bool fresh = false}) async {
        if (!s.tuliprox) return const {};
        signIns++;
        return {'Authorization': 'Bearer token-$signIns'};
      };
    });

    tearDown(() async {
      SyncServer.authFor = null;
      await server.close(force: true);
    });

    SyncServer local() => SyncServer(
        'http://127.0.0.1:${server.port}/admin/api/v1/me/vesper-sync',
        tuliprox: true,
        base: 'http://127.0.0.1:${server.port}/admin',
        user: 'u',
        pass: 'p');

    Future<SyncClient> client() => SyncClient.forSecret(
        List<int>.generate(kSyncSecretLength, (i) => 7 * i),
        deviceId: 'dev0123456789abcd',
        server: local());

    test('every request goes under its root, signed in; no device limit',
        () async {
      final c = await client();
      final id = c.keys.id;
      final remote = await c.fetch();
      expect(remote.version, 0, reason: 'nothing there yet');
      final slots = await c.devices();
      expect(slots.max, 0, reason: 'a Tuliprox sync has no device limit');
      expect(slots.devices, hasLength(2));
      await c.removeDevice('h2');
      await c.leave();
      c.close();
      expect(seen, [
        'GET /admin/api/v1/me/vesper-sync/$id',
        'GET /admin/api/v1/me/vesper-sync/$id/devices',
        'DELETE /admin/api/v1/me/vesper-sync/$id/devices/h2',
        'DELETE /admin/api/v1/me/vesper-sync/$id/device',
      ]);
      expect(auth, everyElement('Bearer token-1'));
      expect(apps, everyElement('vespertv/1.0.76 | 1.0.76'),
          reason: 'the app named both ways (Tuliprox generic sync rename)');
    });

    test('our relay keeps its own app header only', () async {
      final c = await SyncClient.forSecret(
          List<int>.generate(kSyncSecretLength, (i) => 7 * i),
          deviceId: 'dev0123456789abcd',
          server: SyncServer('http://127.0.0.1:${server.port}/api/sync'));
      try {
        await c.fetch();
      } catch (_) {
        // The fake answers 401 without a sign-in: only the headers matter.
      }
      c.close();
      expect(apps, ['null | 1']);
    });

    test('a 401 signs in again once, then the request goes through', () async {
      var first = true;
      answer = (req) {
        if (first) {
          first = false;
          return (status: 401, body: '');
        }
        return (status: 404, body: '');
      };
      final c = await client();
      expect((await c.fetch()).version, 0);
      expect(auth, ['Bearer token-1', 'Bearer token-2']);
      c.close();
    });

    test('still 401 after signing in again = the sign-in is refused', () async {
      answer = (_) => (status: 401, body: '');
      final c = await client();
      await expectLater(
          c.fetch(),
          throwsA(isA<SyncServerRefused>()
              .having((e) => e.problem, 'problem', SyncServerProblem.signIn)));
      c.close();
    });

    test('Vesper sync turned off for the user = refused, not "unreachable"',
        () async {
      answer = (_) => (status: 403, body: 'feature_disabled');
      final c = await client();
      await expectLater(
          c.fetch(),
          throwsA(isA<SyncServerRefused>()
              .having((e) => e.problem, 'problem', SyncServerProblem.off)));
      c.close();
    });

    test('out of room (507) = refused with its own reason', () async {
      answer = (_) => (status: 507, body: '');
      final c = await client();
      await expectLater(
          c.fetch(),
          throwsA(isA<SyncServerRefused>()
              .having((e) => e.problem, 'problem', SyncServerProblem.full)));
      c.close();
    });

    test('our relay: no sign-in, a 403 / 507 keeps the old meaning', () async {
      final c = await SyncClient.forSecret(
          List<int>.generate(kSyncSecretLength, (i) => i),
          client:
              MockClient((_) async => http.Response('feature_disabled', 403)));
      expect(c.root, SyncServer.relayRoot);
      expect(c.auth, isEmpty);
      expect(c.reauth, isNull);
      await expectLater(c.fetch(), throwsA(isA<TransferException>()));
    });
  });

  group('Tuliprox keeps the sync (capabilities)', () {
    final t = Tuliprox.instance;
    late List<String> asked;

    /// The sync part of the capabilities for a user who has it (old names:
    /// a server from before Tuliprox's rename).
    late Map<String, Object> Function() syncCaps;

    setUp(() {
      asked = [];
      syncCaps = () => {
            'vesper_sync': true,
            'vesper_sync_path': '/admin/api/v1/me/vesper-sync',
          };
      t.api = TuliproxApi(client: MockClient((req) async {
        asked.add('${req.method} ${req.url.path}');
        if (req.url.path.endsWith('/auth/token')) {
          final body = jsonDecode(req.body) as Map;
          if (body['password'] != 'right') return http.Response('', 403);
          return http.Response(
              jsonEncode({'token': 'tok-${body['username']}'}), 200);
        }
        if (req.url.path.endsWith('/api/v1/me/capabilities')) {
          // Each new-names test has its own user: capabilities are kept
          // 5 min per user on the shared Tuliprox.
          final on =
              '${req.headers['authorization']}'.startsWith('Bearer tok-syncer');
          return http.Response(
              jsonEncode({
                'source_switch': true,
                if (on) ...syncCaps() else 'vesper_sync': false,
              }),
              200);
        }
        return http.Response('', 404);
      }));
      t.noteServer('https://tpx.example.com/player_api.php', '/admin');
    });

    tearDown(() => t.api = TuliproxApi());

    test('capabilities name vesper_sync and its path', () {
      final caps = TuliproxCapabilities.fromJson({
        'vesper_sync': true,
        'vesper_sync_path': '/portal/api/v1/me/vesper-sync',
      });
      expect(caps.vesperSync, isTrue);
      expect(caps.vesperSyncPath, '/portal/api/v1/me/vesper-sync');
      final off = TuliproxCapabilities.fromJson({'vesper_sync': false});
      expect(off.vesperSync, isFalse);
      expect(off.vesperSyncPath, isNull);
    });

    test('the generic sync names (Tuliprox rename) win over the old ones', () {
      TuliproxCapabilities caps(Map<String, Object> j) =>
          TuliproxCapabilities.fromJson(j);
      // A server from before the rename: only the old names.
      expect(
          caps({
            'vesper_sync': true,
            'vesper_sync_path': '/admin/api/v1/me/vesper-sync',
          }).syncRoutes,
          '/admin/api/v1/me/vesper-sync');
      // After it: both, the new path is used.
      expect(
          caps({
            'vesper_sync': true,
            'vesper_sync_path': '/admin/api/v1/me/vesper-sync',
            'sync': true,
            'sync_path': '/admin/api/v1/me/sync',
          }).syncRoutes,
          '/admin/api/v1/me/sync');
      // Later: only the new names.
      expect(
          caps({'sync': true, 'sync_path': '/admin/api/v1/me/sync'}).syncRoutes,
          '/admin/api/v1/me/sync');
      // An old server saying vesper_sync without a path: the old routes.
      expect(caps({'vesper_sync': true}).syncRoutes, Tuliprox.oldSyncRoutes);
      // Neither on (or sync without a path and no old name): no sync.
      expect(caps({}).syncRoutes, isNull);
      expect(
          caps({
            'vesper_sync': false,
            'sync': false,
            'sync_path': '/admin/api/v1/me/sync',
          }).syncRoutes,
          isNull);
      expect(caps({'sync': true}).syncRoutes, isNull);
    });

    test('the new routes are put on the base like the old ones', () {
      expect(
          Tuliprox.syncRootOf(
              'https://h.example/admin', '/admin/api/v1/me/sync'),
          'https://h.example/admin/api/v1/me/sync');
      expect(
          Tuliprox.syncRootOf(
              'https://h.example/proxy/admin', '/admin/api/v1/me/sync'),
          'https://h.example/proxy/admin/api/v1/me/sync',
          reason: 'never /api/v1 twice, a proxy prefix kept');
      expect(Tuliprox.syncRootOf('https://h.example/admin', null),
          'https://h.example/admin/api/v1/me/vesper-sync');
    });

    Future<List<TuliproxSyncHome>> homes(String user) => t.syncHomes([
          (server: 'https://tpx.example.com', user: user, pass: 'right'),
        ]);

    test('a renamed server (both names): the new routes', () async {
      syncCaps = () => {
            'vesper_sync': true,
            'vesper_sync_path': '/admin/api/v1/me/vesper-sync',
            'sync': true,
            'sync_path': '/admin/api/v1/me/sync',
          };
      expect((await homes('syncer-renamed')).single.root,
          'https://tpx.example.com/admin/api/v1/me/sync');
    });

    test('a server with only the new names', () async {
      syncCaps = () => {'sync': true, 'sync_path': '/admin/api/v1/me/sync'};
      expect((await homes('syncer-new')).single.root,
          'https://tpx.example.com/admin/api/v1/me/sync');
    });

    test('neither name on: no sync there, no sync route asked', () async {
      syncCaps = () => {'vesper_sync': false, 'sync': false};
      expect(await homes('syncer-off'), isEmpty);
      expect(asked.where((a) => a.contains('sync')), isEmpty);
    });

    test('the sync routes sit beside the capabilities request', () {
      expect(
          Tuliprox.syncRootOf(
              'https://h.example/admin', '/admin/api/v1/me/vesper-sync'),
          'https://h.example/admin/api/v1/me/vesper-sync');
      expect(
          Tuliprox.syncRootOf(
              'https://h.example/proxy/admin', '/admin/api/v1/me/vesper-sync'),
          'https://h.example/proxy/admin/api/v1/me/vesper-sync',
          reason: 'a reverse-proxy prefix Tuliprox does not know is kept');
      expect(Tuliprox.syncRootOf('https://h.example:8901/admin', '/other/sync'),
          'https://h.example:8901/other/sync');
    });

    test('one home per server: the first user it keeps the sync for', () async {
      final homes = await t.syncHomes([
        (server: 'https://tpx.example.com', user: 'viewer', pass: 'right'),
        (server: 'https://tpx.example.com', user: 'syncer', pass: 'right'),
        (server: 'https://tpx.example.com', user: 'syncer2', pass: 'right'),
        (server: 'https://other.example.com', user: 'syncer', pass: 'right'),
      ]);
      expect(homes, hasLength(1));
      expect(homes.single.root,
          'https://tpx.example.com/admin/api/v1/me/vesper-sync');
      expect(homes.single.base, 'https://tpx.example.com/admin');
      expect(homes.single.user, 'syncer');
      expect(asked.where((a) => a.contains('other.example')), isEmpty,
          reason: 'a server not known as Tuliprox is never asked');
    });

    test('the sync signs in as its user; fresh = a new sign-in', () async {
      expect(
          await t.syncAuth('https://tpx.example.com/admin', 'syncer', 'right'),
          {
            'Authorization': 'Bearer tok-syncer',
            TuliproxSession.header: TuliproxSession.id,
          });
      final before = asked.where((a) => a.endsWith('/auth/token')).length;
      await t.syncAuth('https://tpx.example.com/admin', 'syncer', 'right');
      expect(asked.where((a) => a.endsWith('/auth/token')).length, before,
          reason: 'kept for 20 minutes');
      await t.syncAuth('https://tpx.example.com/admin', 'syncer', 'right',
          fresh: true);
      expect(asked.where((a) => a.endsWith('/auth/token')).length, before + 1);
      expect(await t.syncAuth('https://tpx.example.com/admin', 'bad', 'wrong'),
          isEmpty);
    });
  });

  test('a playlist\'s server login: Xtream, or an M3U get.php link', () {
    PlaylistProfile p(String mode,
            {String? server, String? user, String? pass, String? m3u}) =>
        PlaylistProfile(
            id: 'p',
            name: 'p',
            mode: mode,
            xtreamServer: server,
            xtreamUsername: user,
            xtreamPassword: pass,
            m3uUrl: m3u,
            sortOrder: 0,
            createdAt: DateTime(2026));
    expect(
        playlistServerLogin(p('xtream',
            server: 'https://tpx.example.com', user: 'a', pass: 'b')),
        (server: 'https://tpx.example.com', user: 'a', pass: 'b'));
    expect(
        playlistServerLogin(p('m3u',
            m3u: 'https://tpx.example.com:8443/get.php?username=a&password=b'
                '&type=m3u_plus')),
        (server: 'https://tpx.example.com:8443', user: 'a', pass: 'b'));
    expect(playlistServerLogin(p('m3u', m3u: 'https://x.example/list.m3u')),
        isNull);
    expect(playlistServerLogin(p('xtream', server: 'https://x', user: 'a')),
        isNull);
  });
}
