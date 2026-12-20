import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/models/xtream_series.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/streaming_sort_job.dart';
import 'package:nox_iptv/services/vesper_ai/vesper_tools.dart';
import 'package:nox_iptv/services/watch_providers.dart';

import 'vod_groups_fixture.dart';
import 'vod_groups_tmdb_fake.dart';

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

/// my_groups with tab movies / series (owner, 2026-12-18): an AI lists the
/// catalog, asks where titles stream and fills the viewer's own groups.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late VodFixture f;
  late VesperToolbox box;
  late _Host host;
  late FakeTmdb tmdb;
  late FakeClock clock;
  String? key;

  setUp(() async {
    f = await VodFixture.create();
    final prefs = AppPreferences(f.storage);
    await prefs.init();
    host = _Host();
    tmdb = FakeTmdb();
    clock = FakeClock();
    key = 'k';
    final providers = WatchProviders(
        apiKey: () => key,
        store: MemoryWatchProviderStore(),
        client: tmdb.client,
        now: clock.call,
        sleep: clock.sleep);
    box = VesperToolbox(
      playlist: f.manager,
      playback: PlaybackService(f.storage, f.manager),
      epg: EpgService(f.storage),
      storage: f.storage,
      prefs: prefs,
      host: host,
      watchProviders: providers,
      sortJob: StreamingSortJob(
          playlist: f.manager,
          storage: f.storage,
          providers: providers,
          now: clock.call,
          sleep: clock.sleep),
    );
  });
  tearDown(() => f.dispose());

  Future<Map<String, Object?>> call(Map<String, Object?> args,
          {VesperCaller caller = VesperCaller.viewer}) =>
      box.call('my_groups', {'tab': 'movies', ...args}, caller: caller);

  test('categories and titles a page at a time', () async {
    final cats = await call({'action': 'categories'});
    expect(cats['titles'], 9);
    expect(cats['with_tmdb_id'], 8);
    expect([for (final c in cats['categories'] as List) (c as Map)['name']],
        ['Action', 'Kids', 'XXX Night']);

    final first =
        await call({'action': 'titles', 'category': 'action', 'per_page': 4});
    expect(first['error'], isNull, reason: '$first');
    expect(first['total'], 6);
    expect(first['next_page'], 2);
    final rows = first['titles'] as List;
    expect(rows, hasLength(4));
    expect((rows.first as Map)['title'], 'Film 1');
    expect((rows.first as Map)['year'], 2011);
    expect((rows.first as Map)['tmdb'], 101);
    expect((rows.first as Map)['ref'], startsWith('v'));
    final second = await call(
        {'action': 'titles', 'category': 'Action', 'per_page': 4, 'page': 2});
    expect(second['titles'], hasLength(2));
    expect(second.containsKey('next_page'), isFalse);
    expect(
        ((second['titles'] as List).last as Map).containsKey('tmdb'), isFalse,
        reason: 'Film 6 has no TMDB id');

    // The whole section: every category, each title naming its category.
    final all = await call({'action': 'titles', 'per_page': 500});
    expect(all['total'], 9);
    expect(((all['titles'] as List).last as Map)['category'], 'XXX Night');
  });

  test('create, add (one TV question), remove, rename, order, move, delete',
      () async {
    final page = await call({'action': 'titles', 'per_page': 500});
    final refs = [for (final r in page['titles'] as List) (r as Map)['ref']];
    final added = await call({
      'action': 'add',
      'group': 'Netflix',
      'refs': [...refs.take(5), 'nope'],
    }, caller: VesperCaller.remoteApp);
    expect(added['error'], isNull, reason: '$added');
    expect(added['added'], 5);
    expect(added['unknown_refs'], ['nope']);
    expect(host.questions,
        ['An AI app wants to add 5 titles to your group Netflix.'],
        reason: 'one question for the whole add');

    await call({'action': 'create', 'group': 'Disney+'});
    final list = await call({'action': 'list'});
    expect(list['groups'], [
      {'name': 'Netflix', 'titles': 5},
      {'name': 'Disney+', 'titles': 0},
    ]);
    final inGroup = await call({'action': 'list', 'group': 'netflix'});
    expect(inGroup['titles_in_group'], 5);
    expect((inGroup['titles'] as List), hasLength(5));

    final removed = await call({
      'action': 'remove',
      'group': 'Netflix',
      'refs': [refs[0]]
    });
    expect(removed['removed'], 1);
    expect(f.manager.vodGroupNamed('vod', 'Netflix')!.count, 4);

    final ordered = await call({
      'action': 'order',
      'group': 'Netflix',
      'refs': [refs[2]]
    });
    expect((ordered['first'] as List).first, '1. Film 3');

    final renamed = await call(
        {'action': 'rename', 'group': 'Netflix', 'name': 'Netflix US'});
    expect(renamed['to'], 'Netflix US');
    final moved =
        await call({'action': 'move', 'group': 'Disney+', 'to': 'top'});
    expect(moved['position'], 1);
    expect(f.manager.vodGroupTitles('vod'), ['Disney+', 'Netflix US']);

    final deleted = await call({'action': 'delete', 'group': 'Netflix US'});
    expect(deleted['deleted'], 'Netflix US');
    expect(f.manager.vodGroupTitles('vod'), ['Disney+']);
  });

  test('tab series: shows, refs of their own kind only', () async {
    final page =
        await box.call('my_groups', {'tab': 'series', 'action': 'titles'});
    final refs = [for (final r in page['titles'] as List) (r as Map)['ref']];
    expect(refs.first, startsWith('w'));
    final added = await box.call('my_groups',
        {'tab': 'series', 'action': 'add', 'group': 'Max', 'refs': refs});
    expect(added['added'], 3);
    final wrong = await call({'action': 'add', 'group': 'X', 'refs': refs});
    expect(wrong['error'], contains('None of these refs'));
  });

  test('a kids profile cannot change groups', () async {
    await f.storage.setViewerProfiles([
      ViewerProfile.main(),
      ViewerProfile(
          id: 'kid',
          name: 'Kid',
          colorIndex: 1,
          isRestricted: true,
          createdAt: DateTime(2026)),
    ]);
    await f.storage.setActiveViewerId('kid');
    f.manager.applyActiveViewer();
    final r = await call({'action': 'create', 'group': 'X'});
    expect(r['error'], contains('cannot change groups'));
  });

  group('streaming', () {
    Future<Map<String, Object?>> ask(List<int> films,
        {List<String> offers = const []}) async {
      final page = await call({'action': 'titles', 'per_page': 500});
      final byTitle = {
        for (final r in page['titles'] as List) (r as Map)['title']: r['ref'],
      };
      return call({
        'action': 'streaming',
        'country': 'US',
        'offers': offers,
        'refs': [for (final n in films) byTitle['Film $n']],
      });
    }

    test('subscription services as brands, rent when asked, no TMDB id said',
        () async {
      final r = await ask([1, 2, 6], offers: ['rent']);
      expect(r['error'], isNull, reason: '$r');
      final rows = r['titles'] as List;
      expect((rows[0] as Map)['subscription'], ['Netflix', 'Prime Video']);
      expect((rows[0] as Map)['rent'], ['Apple TV']);
      expect((rows[1] as Map)['subscription'], ['Netflix']);
      // Film 6 has no TMDB id: searched by name, nothing sure found.
      expect((rows[2] as Map)['no_tmdb_id'], isTrue);
      expect((rows[2] as Map)['not_found_on_tmdb'], isTrue);
      expect(tmdb.requests, hasLength(3));
      expect(tmdb.requests.where((p) => p.contains('/search/')), hasLength(1));
      expect(r['source'], contains('JustWatch'));
    });

    test('a second ask comes from the cache', () async {
      await ask([1, 3]);
      final before = tmdb.requests.length;
      final again = await ask([1, 3]);
      expect(tmdb.requests.length, before);
      expect(
          ((again['titles'] as List)[1] as Map)['subscription'], ['Disney+']);
    });

    test('no TMDB key: says so, the AI judges', () async {
      key = null;
      final r = await ask([1]);
      expect(r['no_tmdb_key'], isTrue);
      expect(r['note'], contains('own knowledge'));
      expect(tmdb.requests, isEmpty);
    });

    test('429: waits for Retry-After, then answers', () async {
      tmdb.refuseFirst = 1;
      final r = await ask([3]);
      expect(
          ((r['titles'] as List).single as Map)['subscription'], ['Disney+']);
      expect(clock.sleeps, contains(const Duration(seconds: 3)));
      expect(tmdb.requests, hasLength(2));
    });
  });
}
