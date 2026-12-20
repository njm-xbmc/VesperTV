// Setup through a phone (dev-notes/phone-setup.md): the page's words, the
// page built with the web remote's core, the setup key's life, and a setup
// session over real sockets driving a real PhoneSetup (a wrong password told
// on the phone, the TV staying on the step).

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nox_iptv/l10n/de.dart';
import 'package:nox_iptv/l10n/el.dart';
import 'package:nox_iptv/l10n/es.dart';
import 'package:nox_iptv/l10n/fr.dart';
import 'package:nox_iptv/l10n/it.dart';
import 'package:nox_iptv/l10n/pl.dart';
import 'package:nox_iptv/l10n/pt.dart';
import 'package:nox_iptv/l10n/uk.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/screens/walkthrough/phone_setup.dart';
import 'package:nox_iptv/screens/walkthrough/walkthrough_step.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/parental_pin.dart';
import 'package:nox_iptv/services/play_on_tv/play_on_tv.dart';
import 'package:nox_iptv/services/play_on_tv/play_on_tv_receiver.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/services/vesper_remote/remote_protocol.dart';
import 'package:nox_iptv/services/vesper_remote/remote_server.dart';
import 'package:nox_iptv/services/vesper_remote/web_remote_page.dart';

import 'wide_guide_back_test.dart' show GuidePlaylist, GuideEpg;

/// A playlist manager whose provider refuses [badPassword].
class _Playlists extends GuidePlaylist {
  _Playlists(super.storage);

  static const badPassword = 'wrong';
  final added = <PlaylistProfile>[];
  final removed = <String>[];
  String? _error;

  @override
  Future<void> addPlaylist(PlaylistProfile profile) async => added.add(profile);
  @override
  Future<void> loadPlaylist(String playlistId) async {
    final p = added.lastWhere((p) => p.id == playlistId);
    _error =
        p.xtreamPassword == badPassword ? 'Wrong username or password.' : null;
  }

  @override
  String? get error => _error;
  @override
  Future<void> removePlaylist(String playlistId) async {
    removed.add(playlistId);
    added.removeWhere((p) => p.id == playlistId);
  }

  @override
  List<PlaylistProfile> get profiles => List.of(added);

  final warmed = <String>[];
  @override
  Future<void> warmAllCategories(String playlistId) async =>
      warmed.add(playlistId);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('the page', () {
    final setup = File('assets/remote/setup.html').readAsStringSync();
    final remote = File('assets/remote/remote.html').readAsStringSync();

    test('every text it shows is listed, and each has its 8 translations', () {
      final script = setup.substring(setup.indexOf('/*VTV_CORE*/'));
      final used = <String>{
        for (final m in RegExp(r"\bt\('((?:[^'\\]|\\.)*)'").allMatches(script))
          m.group(1)!.replaceAll(r"\'", "'"),
      };
      final labels = RegExp(r"STEP_LABELS = \{([^}]*)\}").firstMatch(script)!;
      for (final m in RegExp(r":\s*'([^']*)'").allMatches(labels.group(1)!)) {
        if (m.group(1) != 'Sports Trak') used.add(m.group(1)!);
      }
      expect(used.difference(WebRemotePage.setupStrings.toSet()), isEmpty,
          reason: 'add them to WebRemotePage.setupStrings');
      expect(WebRemotePage.setupStrings.toSet().difference(used), isEmpty,
          reason: 'not on the page any more');
      final maps = {
        'fr': kFr,
        'de': kDe,
        'es': kEs,
        'it': kIt,
        'el': kEl,
        'pl': kPl,
        'pt': kPt,
        'uk': kUk,
      };
      for (final en in WebRemotePage.setupStrings) {
        for (final e in maps.entries) {
          expect(e.value.containsKey(en), isTrue,
              reason: '${e.key} has no "$en"');
        }
      }
      // The TV's own words for the steps.
      for (final label in PhoneSetup.labels.values) {
        if (label == 'Sports Trak') continue;
        for (final e in maps.entries) {
          expect(e.value.containsKey(label), isTrue,
              reason: '${e.key} has no "$label"');
        }
      }
    });

    test('built with the remote\'s core once, the words and the language', () {
      final html = WebRemotePage.setupPageIn(setup, remote,
          (en) => en == 'Language' ? 'Langue</script>' : en, 'fr');
      expect('class Link'.allMatches(html).length, 1);
      expect(html.contains('/*VTV_CORE*/'), isFalse);
      expect(html.contains("const PAGE_LANG = \"fr\";"), isTrue);
      expect(html.contains(r'Langue\u003c/script>'), isTrue,
          reason: 'no text can close the script');
      expect(html.contains('Langue</script>'), isFalse);
    });
  });

  group('the setup key', () {
    final now = DateTime(2026, 12, 15, 20);
    String saved(DateTime at) => jsonEncode({
          'kid': 'k1',
          'key': base64Url.encode(List.filled(32, 3)).replaceAll('=', ''),
          'at': at.millisecondsSinceEpoch,
        });

    test('lasts 24 h, then is gone', () {
      expect(PlayOnTv.setupKeyFrom(saved(now), now)?.kid, 'k1');
      expect(
          PlayOnTv.setupKeyFrom(
              saved(now.subtract(const Duration(hours: 23))), now),
          isNotNull);
      expect(
          PlayOnTv.setupKeyFrom(
              saved(now.subtract(const Duration(hours: 25))), now),
          isNull);
      expect(PlayOnTv.setupKeyFrom(null, now), isNull);
      expect(PlayOnTv.setupKeyFrom('{"kid":"k1","key":"short","at":1}', now),
          isNull);
    });
  });

  group('a setup session (real sockets)', () {
    late PlayOnTvReceiver tv;
    late StorageService storage;
    late AppPreferences prefs;
    late _Playlists playlists;
    late PhoneSetup setup;
    late WebRemoteKey key;
    RemoteSetupHost? open;
    final identity = PlayOnTvIdentity.fromSeed('tv-id-1', List.filled(32, 7));

    setUp(() async {
      HttpOverrides.global = null;
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
      prefs = AppPreferences(storage);
      await prefs.init();
      playlists = _Playlists(storage);
      setup = PhoneSetup(
        prefs: prefs,
        storage: storage,
        playlists: playlists,
        epg: _Epg(storage),
        viewers: ViewerProfileService(
            storage, playlists, PlaybackService(storage, playlists)),
        pin: ParentalPin(storage),
        answers: WalkthroughAnswers(),
        tvName: () => 'Living room',
      );
      open = setup;
      key = WebRemoteKey.create('tv-id-1');
      final udp = await RawDatagramSocket.bind(InternetAddress.loopbackIPv4, 0);
      final udpPort = udp.port;
      udp.close();
      tv = PlayOnTvReceiver(
        identity: () => identity,
        name: () => 'Living room',
        trust: _NoTrust(),
        syncAccess: () async => null,
        handler: (m, {required via}) async =>
            const PlayOnTvAnswer(PlayOnTvResult.playing),
        askAllow: (phone) async => true,
        appHeaders: const {},
        discoveryPort: udpPort,
        httpPort: 0,
        bindAddress: InternetAddress.loopbackIPv4,
        log: (_) {},
      );
      tv.remote = VesperRemoteServer(
        identity: () => identity,
        name: () => 'Living room',
        syncAccess: () async => null,
        allow: tv.allowRemote,
        setupKey: (kid) async => kid == key.keyId ? key.key : null,
        setup: () => open,
        host: () => throw StateError('a setup page never reaches the remote'),
        log: (_) {},
      );
      await tv.start();
    });

    tearDown(() => tv.stop());

    test('joins with the setup key, gets the steps; no allowed phone kept',
        () async {
      final page = await _webJoin(tv.port!, key);
      addTearDown(page.close);
      expect(page.result, 'ok');
      final state = await page.next();
      expect(state?['y'], 'ss');
      expect(state?['tv'], 'Living room');
      final steps = [for (final s in state!['steps'] as List) (s as Map)['i']];
      expect(steps.first, PhoneSetup.language);
      expect(steps.last, PhoneSetup.finish);
      expect(tv.remote!.setupSessions, 1);
      expect(tv.remote!.sessions, 0, reason: 'not a remote');
    });

    test('a wrong password is told on the phone; the TV stays on the step',
        () async {
      final page = await _webJoin(tv.port!, key);
      addTearDown(page.close);
      await page.next(); // the first state
      await page
          .send(const RemoteSetupAsk(1, PhoneSetup.playlist, {}, go: true));
      expect((await page.answer())?['ok'], isTrue);
      expect(setup.current, PhoneSetup.playlist);
      await page.send(const RemoteSetupAsk(2, PhoneSetup.playlist, {
        'kind': 'xtream',
        'name': 'Home',
        'server': 'http://provider.example',
        'user': 'me',
        'pass': _Playlists.badPassword,
      }));
      final refused = await page.answer();
      expect(refused?['q'], 2);
      expect(refused?['ok'], isFalse);
      expect(refused?['e'], 'Wrong username or password.');
      expect(setup.statusOf(PhoneSetup.playlist), isNull);
      expect(setup.current, PhoneSetup.playlist);
      expect(playlists.removed, hasLength(1), reason: 'nothing kept');
      expect(playlists.added, isEmpty);
      // The right one: added, the step done, the groups step next.
      await page.send(const RemoteSetupAsk(3, PhoneSetup.playlist, {
        'kind': 'xtream',
        'name': 'Home',
        'server': 'http://provider.example',
        'user': 'me',
        'pass': 'right',
      }));
      expect((await page.answer())?['ok'], isTrue);
      expect(setup.statusOf(PhoneSetup.playlist), 'done');
      expect(playlists.added.single.xtreamPassword, 'right');
    });

    test('the language: on the TV at once, the page told', () async {
      final page = await _webJoin(tv.port!, key);
      addTearDown(page.close);
      await page.next();
      await page
          .send(const RemoteSetupAsk(1, PhoneSetup.language, {'lang': 'fr'}));
      expect((await page.answer())?['ok'], isTrue);
      expect(prefs.language, 'fr');
      expect(setup.statusOf(PhoneSetup.language), 'done');
      expect(setup.state()['lang'], 'fr');
      await prefs.setLanguage('en');
    });

    test('no setup open on the TV, or an unknown key: refused', () async {
      open = null;
      final closed = await _webJoin(tv.port!, key);
      expect(closed.result, 'refused');
      await closed.close();
      open = setup;
      final stranger = await _webJoin(tv.port!, WebRemoteKey.create('x'));
      expect(stranger.result, 'refused');
      await stranger.close();
    });

    test('a kids profile: its PIN typed on the phone is the TV\'s PIN',
        () async {
      final page = await _webJoin(tv.port!, key);
      addTearDown(page.close);
      await page.next();
      await page.send(const RemoteSetupAsk(1, PhoneSetup.profile, {
        'name': 'Alex',
        'kids': {'name': 'Sam', 'pin': '12'},
      }));
      expect((await page.answer())?['ok'], isFalse, reason: '4 digits');
      await page.send(const RemoteSetupAsk(2, PhoneSetup.profile, {
        'name': 'Alex',
        'kids': {'name': 'Sam', 'pin': '4321'},
      }));
      expect((await page.answer())?['ok'], isTrue);
      expect(await ParentalPin(storage).verify('4321'), isTrue);
      expect(setup.viewers.active.name, 'Alex');
      expect(setup.viewers.profiles.where((p) => p.isRestricted).single.name,
          'Sam');
    });

    test('Finish ends the setup on the TV', () async {
      final page = await _webJoin(tv.port!, key);
      addTearDown(page.close);
      await page.next();
      var finished = false;
      unawaited(setup.done.then((_) => finished = true));
      await page.send(const RemoteSetupAsk(1, PhoneSetup.finish, {}));
      expect((await page.answer())?['ok'], isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(finished, isTrue);
    });
  });

  group('Next on the phone (owner, box 1315)', () {
    late StorageService storage;
    late AppPreferences prefs;
    late _Playlists playlists;
    late PhoneSetup setup;
    var q = 0;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
      prefs = AppPreferences(storage);
      await prefs.init();
      playlists = _Playlists(storage);
      setup = PhoneSetup(
        prefs: prefs,
        storage: storage,
        playlists: playlists,
        epg: _Epg(storage),
        viewers: ViewerProfileService(
            storage, playlists, PlaybackService(storage, playlists)),
        pin: ParentalPin(storage),
        answers: WalkthroughAnswers(),
        tvName: () => 'TV',
        // Next on the groups never opens the groups page.
        editorServer: () => throw StateError('the groups page was opened'),
      );
    });
    tearDown(() => setup.dispose());

    Future<RemoteSetupAnswer> next(String step) =>
        setup.ask(RemoteSetupAsk(++q, step, const {'next': true}));

    test(
        'a box already set up: every step gets its check mark, nothing '
        'changed', () async {
      await prefs.setLanguage('en');
      playlists.added.add(PlaylistProfile(
          id: 'p1',
          name: 'Home',
          mode: 'xtream',
          sortOrder: 0,
          createdAt: DateTime(2026)));
      final before = (
        prefs.language,
        prefs.minimalist,
        prefs.mainTabs,
        prefs.startSection,
        storage.getSportsLeagues()
      );
      final steps = setup.steps;
      expect(steps, containsAll([PhoneSetup.groups, PhoneSetup.sports]));
      for (final step in steps) {
        if (step == PhoneSetup.finish) continue;
        expect(setup.statusOf(step), isNull, reason: step);
        final answer = await next(step);
        expect(answer.ok, isTrue, reason: step);
        expect(setup.statusOf(step), 'done', reason: step);
        // The page's pills read the same state.
        final listed = (setup.state()['steps'] as List)
            .cast<Map<String, Object?>>()
            .firstWhere((s) => s['i'] == step);
        expect(listed['st'], 'done', reason: step);
      }
      expect((
        prefs.language,
        prefs.minimalist,
        prefs.mainTabs,
        prefs.startSection,
        storage.getSportsLeagues()
      ), before);
      expect(playlists.warmed, isEmpty,
          reason: 'no playlist added here: no catalog to download');
      // Next never finishes the setup: Finish is its own button.
      await next(PhoneSetup.finish);
      expect(setup.statusOf(PhoneSetup.finish), isNull);
    });

    test('a fresh install: the same, but no playlist = only Skip leaves it',
        () async {
      for (final step in [
        PhoneSetup.language,
        PhoneSetup.mode,
        PhoneSetup.look,
        PhoneSetup.profile,
        PhoneSetup.start,
        PhoneSetup.sports,
      ]) {
        await next(step);
        expect(setup.statusOf(step), 'done', reason: step);
      }
      await next(PhoneSetup.playlist);
      expect(setup.statusOf(PhoneSetup.playlist), isNull);
      await setup.ask(RemoteSetupAsk(++q, PhoneSetup.playlist, const {
        'skip': true,
      }));
      expect(setup.statusOf(PhoneSetup.playlist), 'skip');
      // A skipped step passed with Next later: done.
      await setup.ask(RemoteSetupAsk(++q, PhoneSetup.mode, const {
        'skip': true,
      }));
      await next(PhoneSetup.mode);
      expect(setup.statusOf(PhoneSetup.mode), 'done');
    });

    test('Next on the groups = Done with groups: the Xtream catalog downloads',
        () async {
      await setup.ask(RemoteSetupAsk(++q, PhoneSetup.playlist, const {
        'kind': 'xtream',
        'name': 'Home',
        'server': 'http://provider.example',
        'user': 'me',
        'pass': 'right',
      }));
      final id = playlists.added.single.id;
      expect(setup.steps, contains(PhoneSetup.groups));
      await next(PhoneSetup.groups);
      expect(setup.statusOf(PhoneSetup.groups), 'done');
      expect(playlists.warmed, [id]);
      expect(setup.answers['groupsChosen'], isTrue);
    });
  });

  test('Basic leaves out profile, Open on and Sports Trak', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    final playlists = _Playlists(storage);
    final setup = PhoneSetup(
      prefs: prefs,
      storage: storage,
      playlists: playlists,
      epg: _Epg(storage),
      viewers: ViewerProfileService(
          storage, playlists, PlaybackService(storage, playlists)),
      pin: ParentalPin(storage),
      answers: WalkthroughAnswers(),
      tvName: () => 'TV',
    );
    expect(setup.steps, contains(PhoneSetup.profile));
    await setup.ask(const RemoteSetupAsk(1, PhoneSetup.mode, {'basic': true}));
    expect(setup.steps, isNot(contains(PhoneSetup.profile)));
    expect(setup.steps, isNot(contains(PhoneSetup.start)));
    expect(setup.steps, isNot(contains(PhoneSetup.sports)));
    await prefs.setMinimalist(false);
    setup.dispose();
  });
}

/// The guide a new playlist asks for: noted, not downloaded.
class _Epg extends GuideEpg {
  _Epg(super.storage);

  final asked = <String>[];

  @override
  Future<void> refresh(String url,
          {required Set<String> knownChannelIds}) async =>
      asked.add(url);
}

class _NoTrust implements PlayOnTvTrust {
  @override
  List<PlayOnTvAllowed> load() => [];
  @override
  Future<void> save(List<PlayOnTvAllowed> list) async =>
      fail('a setup page is never an allowed phone');
}

/// The page's web join, in Dart (the node test checks the page does it).
Future<
    ({
      String result,
      Future<Map<String, Object?>?> Function() next,
      Future<Map<String, Object?>?> Function() answer,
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
  Future<Map<String, Object?>?> next() async {
    if (!await frames.moveNext()) return null;
    final data = frames.current;
    return data is List<int> ? (await cipher.open(data))?.json : null;
  }

  return (
    result: result,
    next: next,
    // The next answer ('sa'), past states pushed meanwhile.
    answer: () async {
      while (true) {
        final m = await next().timeout(const Duration(seconds: 5));
        if (m == null || m['y'] == 'sa') return m;
      }
    },
    send: (RemoteMessage m) async =>
        ws.add((await cipher.seal(m.toJson())).frame),
    close: () async {
      await ws.close();
      await frames.cancel();
    },
  );
}
