import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nox_iptv/models/archive_models.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/models/xtream_series.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/archive_api_service.dart';
import 'package:nox_iptv/services/archive_cache.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/media_server_api.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/vesper_ai/vesper_tools.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// AI apps add sources from pasted credentials (add_source), then keep only
/// some countries' groups (groups hide keep_prefixes). Owner, 2026-12-17:
/// "add this playlist <creds> and remove all non US and CA groups".
class _Host implements VesperHost {
  final questions = <String>[];
  bool answer = true;
  @override
  Future<bool> confirm(String question, Map<String, Object?> args) async {
    var s = question;
    args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
    questions.add(s);
    return answer;
  }

  @override
  Future<void> playChannel(Channel channel) async {}
  @override
  Future<void> openSeries(XtreamSeries series) async {}
  @override
  Future<bool> openSection(String section, {String? query}) async => true;
  @override
  void showMessage(String text) {}
}

class _DirStorage extends StorageService {
  _DirStorage(this.dir);
  final Directory dir;
  @override
  Future<String> rawCachePath(String name, String ext) async =>
      '${dir.path}/$name.$ext';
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

class _MemoryCache extends ArchiveCache {
  @override
  Future<DateTime?> fetchedAt(String sourceKey, ArchiveCatalog catalog) async =>
      null;
  @override
  Future<void> write(String sourceKey, ArchiveCatalog catalog,
      List<ArchiveMeta> items) async {}
}

http.Response _json(Object body, [int code = 200]) =>
    http.Response(jsonEncode(body), code,
        headers: {'content-type': 'application/json'});

/// Plex (plex.tv + its server), Silo, Jellyfin and add-on manifests.
final _servers = MockClient((req) async {
  final u = req.url;
  final p = u.path;
  switch (u.host) {
    case 'plex.tv':
      if (p == '/api/v2/pins') {
        return _json({'id': 7, 'code': 'WXYZ', 'expiresIn': 600});
      }
      if (p == '/api/v2/pins/7') return _json({'authToken': 'acct'});
      return _json([
        {
          'provides': 'server',
          'clientIdentifier': 'm1',
          'name': 'Basement',
          'accessToken': 'srv',
          'connections': [
            {'uri': 'http://plex.test:32400', 'local': true}
          ],
        }
      ]);
    case 'plex.test':
      return _json({
        'MediaContainer': {
          'Directory': [
            {'key': '1', 'type': 'movie', 'title': 'Films'}
          ]
        }
      });
    case 'silo.test':
      if (p == '/api/v2/system/info') return _json({'api_major': 2});
      if (p == '/api/v2/auth/login') {
        final b = jsonDecode(req.body) as Map;
        if (b['password'] != 'pw') return _json({}, 403);
        return _json({
          'access_token': 'a',
          'refresh_token': 'r',
          'user': {'id': 'u1', 'username': 'ann'}
        });
      }
      if (p == '/api/v2/profiles') {
        return _json({
          'items': [
            {'id': 'p1', 'name': 'Ann', 'is_primary': true}
          ]
        });
      }
      if (p == '/api/v2/user/libraries') {
        return _json({
          'items': [
            {'id': 'l1', 'type': 'movies', 'name': 'Films'}
          ]
        });
      }
    case 'nas.test':
      if (p == '/System/Info/Public') {
        return _json({
          'ServerName': 'Attic',
          'Version': '10.10.7',
          'ProductName': 'Jellyfin Server',
          'Id': 'j1'
        });
      }
      if (p == '/Users/AuthenticateByName') {
        final b = jsonDecode(req.body) as Map;
        if (b['Pw'] != 'pw') return http.Response('bad', 401);
        return _json({
          'User': {'Id': 'u1', 'Name': 'ann'},
          'AccessToken': 'tok'
        });
      }
      if (p == '/Users/u1/Views') {
        return _json({
          'Items': [
            {'Id': 'lm', 'Name': 'Films', 'CollectionType': 'movies'}
          ]
        });
      }
    case 'addons.test':
      if (p == '/a/manifest.json' || p == '/b/manifest.json') {
        return _json({
          'id': 'addon${p[1]}',
          'name': 'Addon ${p[1].toUpperCase()}',
          'version': '1.0.0',
          'resources': ['stream'],
          'types': ['movie'],
          'idPrefixes': ['tt'],
          'catalogs': [],
        });
      }
  }
  return http.Response('not found', 404);
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _DirStorage storage;
  late PlaylistManager manager;
  late ArchiveService hub;
  late VesperToolbox box;
  late _Host host;
  late HttpServer xtream;
  late String base;

  setUp(() async {
    HttpOverrides.global = null;
    SharedPreferences.setMockInitialValues({});
    final temp = await Directory.systemTemp.createTemp('vesper_addsource_');
    addTearDown(() => temp.delete(recursive: true));
    storage = _DirStorage(temp);
    await storage.init();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final catalog = CatalogDatabase(databasePath: '${temp.path}/catalog.db');
    addTearDown(catalog.close);
    manager = PlaylistManager(storage, catalog);
    addTearDown(manager.dispose);
    xtream = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => xtream.close(force: true));
    base = 'http://127.0.0.1:${xtream.port}';
    xtream.listen((request) {
      final q = request.uri.queryParameters;
      final user = q['username'];
      Object body;
      if (request.uri.path.endsWith('list.m3u')) {
        request.response.write([
          '#EXTM3U',
          '#EXTINF:-1 tvg-id="a" group-title="US| News",A',
          'http://x/1.ts',
          '#EXTINF:-1 tvg-id="b" group-title="UK| BBC",B',
          'http://x/2.ts',
          '',
        ].join('\n'));
        request.response.close();
        return;
      }
      if (q['password'] != 'pw' || (user != 'ann' && user != 'old')) {
        body = {
          'user_info': {'auth': 0}
        };
      } else if (q['action'] == null) {
        body = {
          'user_info': {
            'auth': 1,
            'status': user == 'old' ? 'Expired' : 'Active',
            'max_connections': '1',
          },
          'server_info': {},
        };
      } else if (q['action'] == 'get_live_categories') {
        body = [
          for (final (i, n) in [
            'US| ESPN',
            '|CA| News',
            'UK| BBC',
            'USA Network',
            'Kids',
          ].indexed)
            {'category_id': '$i', 'category_name': n}
        ];
      } else if (q['action'] == 'get_live_streams') {
        body = [
          for (var i = 0; i < 5; i++)
            {
              'stream_id': 100 + i,
              'name': 'Channel $i',
              'epg_channel_id': 'c$i',
              'category_id': '$i',
              'stream_type': 'live',
            }
        ];
      } else {
        body = <Object>[];
      }
      request.response
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(body))
        ..close();
    });
    hub = ArchiveService(storage,
        cache: _MemoryCache(),
        api: ArchiveApiService(client: _servers),
        servers: MediaServerApi(client: _servers));
    addSourceClient = () => _servers;
    addSourceGroupWait = const Duration(seconds: 5);
    addSourceWarmDelay = const Duration(hours: 1);
    final prefs = AppPreferences(storage);
    await prefs.init();
    host = _Host();
    box = VesperToolbox(
      playlist: manager,
      playback: PlaybackService(storage, manager),
      epg: EpgService(storage),
      storage: storage,
      prefs: prefs,
      host: host,
      archive: hub,
    );
  });

  Future<Map<String, Object?>> call(Map<String, Object?> args,
          {VesperCaller caller = VesperCaller.remoteApp}) =>
      box.call('add_source', args, caller: caller);

  test('an Xtream login: tested, asked on the TV, its live groups answered',
      () async {
    final r = await call({
      'action': 'add',
      'kind': 'xtream',
      'server': base,
      'username': 'ann',
      'password': 'pw',
      'name': 'Home',
    });
    expect(r['added'], isTrue, reason: '$r');
    expect(r['groups'], containsAll(['US| ESPN', 'UK| BBC']));
    expect(host.questions.single,
        'An AI app wants to add the playlist Home (127.0.0.1:${xtream.port}).');
    expect(jsonEncode(r), isNot(contains('pw')));
    // The same login again: already added.
    final again = await call({
      'action': 'add',
      'kind': 'xtream',
      'url': '$base/get.php?username=ann&password=pw&type=m3u_plus',
    });
    expect(again['already_added'], 'Home');
    final list = await call({'action': 'list'});
    expect(jsonEncode(list), isNot(contains('"pw"')));
    expect(((list['playlists'] as List).single as Map)['has_password'], isTrue);
  });

  test('a player_api.php link is read as the login', () async {
    final r = await call({
      'action': 'add',
      'kind': 'xtream',
      'url': '$base/player_api.php?username=ann&password=pw',
    });
    expect(r['added'], isTrue, reason: '$r');
    expect(manager.profiles.single.xtreamUsername, 'ann');
  });

  test('a refused or expired login saves nothing, in plain words', () async {
    final wrong = await call({
      'action': 'add',
      'kind': 'xtream',
      'server': base,
      'username': 'ann',
      'password': 'nope',
    });
    expect(wrong['reason'], 'wrong_login');
    expect('${wrong['error']}', isNot(contains('nope')));
    final expired = await call({
      'action': 'add',
      'kind': 'xtream',
      'server': base,
      'username': 'old',
      'password': 'pw',
    });
    expect(expired['reason'], 'expired');
    final gone = await call({
      'action': 'add',
      'kind': 'xtream',
      'server': 'http://127.0.0.1:1',
      'username': 'ann',
      'password': 'pw',
    });
    expect(gone['reason'], 'not_reachable');
    expect(manager.profiles, isEmpty);
  });

  test('an M3U link', () async {
    final r = await call(
        {'action': 'add', 'kind': 'm3u', 'url': '$base/list.m3u', 'name': 'L'});
    expect(r['added'], isTrue, reason: '$r');
    expect(r['groups'], containsAll(['US| News', 'UK| BBC']));
  });

  test('Jellyfin, Silo and add-ons go to the Media Hub', () async {
    final j = await call({
      'action': 'add',
      'kind': 'jellyfin',
      'address': 'nas.test',
      'username': 'ann',
      'password': 'pw',
    });
    expect(j['added'], isTrue, reason: '$j');
    expect(
        (await call({
          'action': 'add',
          'kind': 'jellyfin',
          'address': 'nas.test',
          'username': 'ann',
          'password': 'pw',
        }))['already_added'],
        isNotNull);
    final bad = await call({
      'action': 'add',
      'kind': 'silo',
      'address': 'silo.test',
      'username': 'ann',
      'password': 'no',
    });
    expect(bad['reason'], 'wrong_login');
    final s = await call({
      'action': 'add',
      'kind': 'silo',
      'address': 'silo.test',
      'username': 'ann',
      'password': 'pw',
    });
    expect(s['added'], isTrue, reason: '$s');
    final a = await call({
      'action': 'add',
      'kind': 'addons',
      'links': [
        'http://addons.test/a/manifest.json http://addons.test/b/manifest.json'
      ],
    });
    expect(a['added'], ['Addon A', 'Addon B'], reason: '$a');
    expect(hub.sources.length, 4);
    final list = await call({'action': 'list'});
    expect(jsonEncode(list), isNot(contains('tok')));
  });

  test('Plex: a code for plex.tv/link, then status adds the server', () async {
    final start = await call({'action': 'add', 'kind': 'plex'});
    expect(start['code'], 'WXYZ');
    final done = await call({'action': 'status'});
    expect(done['added'], isTrue, reason: '$done');
    expect(done['media_hub'], 'Basement');
  });

  test('a kids profile cannot add; No on the TV saves nothing', () async {
    host.answer = false;
    final no = await call({
      'action': 'add',
      'kind': 'xtream',
      'server': base,
      'username': 'ann',
      'password': 'pw',
    });
    expect('${no['error']}', contains('said no'));
    expect(manager.profiles, isEmpty);
    await storage.setViewerProfiles([
      ViewerProfile(
          id: 'kid',
          name: 'Kid',
          colorIndex: 1,
          isRestricted: true,
          createdAt: DateTime(2026)),
    ]);
    await storage.setActiveViewerId('kid');
    manager.applyActiveViewer();
    final kid = await call({'action': 'add', 'kind': 'plex'});
    expect('${kid['error']}', contains('cannot add'));
  });

  group('groups hide keep_prefixes', () {
    setUp(() async {
      await call({
        'action': 'add',
        'kind': 'xtream',
        'server': base,
        'username': 'ann',
        'password': 'pw',
        'name': 'Home',
      }, caller: VesperCaller.viewer);
    });

    Future<Map<String, Object?>> hide(Map<String, Object?> extra) => box.call(
        'groups',
        {
          'action': 'hide',
          'tab': 'tv',
          'keep_prefixes': ['US', 'CA'],
          ...extra,
        },
        caller: VesperCaller.remoteApp);

    test('dry run counts, untagged groups kept by default', () async {
      final r = await hide({'dry_run': true});
      expect(r['dry_run'], isTrue);
      expect(r['examples'], ['UK| BBC']);
      expect(r['kept_tagged'], 2);
      expect(r['kept_untagged'], 2, reason: '"USA Network" is not "US"');
      expect(host.questions, isEmpty);
      expect(
          manager.isGroupSavedHidden(
              manager.profiles.single.id, 'tv', 'UK| BBC'),
          isFalse);
    });

    test('hides with one question; no_tag hide takes the untagged too',
        () async {
      final r = await hide({'no_tag': 'hide', 'playlist': 'home'});
      expect(r['hide_count'], 3, reason: '$r');
      expect(
          host.questions.single, 'An AI app wants to hide 3 groups of Home.');
      final id = manager.profiles.single.id;
      for (final g in ['UK| BBC', 'USA Network', 'Kids']) {
        expect(manager.isGroupSavedHidden(id, 'tv', g), isTrue, reason: g);
      }
      expect(manager.isGroupSavedHidden(id, 'tv', 'US| ESPN'), isFalse);
      expect('${r['note']}', contains('show'));
    });
  });

  test('country tags', () {
    expect(groupCountryTag('US| ESPN'), 'US');
    expect(groupCountryTag('|CA| News'), 'CA');
    expect(groupCountryTag('[FR] Canal'), 'FR');
    expect(groupCountryTag('DE - Kino'), 'DE');
    expect(groupCountryTag('USA Network'), isNull);
    expect(groupCountryTag('NBA League Pass'), isNull);
    expect(groupCountryTag('Kids'), isNull);
  });
}
