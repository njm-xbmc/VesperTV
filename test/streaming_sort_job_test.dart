import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/xtream_series.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/streaming_sort_job.dart';
import 'package:nox_iptv/services/user_vod_groups.dart';
import 'package:nox_iptv/services/vesper_ai/vesper_tools.dart';
import 'package:nox_iptv/services/watch_providers.dart';

import 'vod_groups_fixture.dart';
import 'vod_groups_tmdb_fake.dart';

class _Host implements VesperHost {
  final questions = <String>[];
  @override
  Future<bool> confirm(String question, Map<String, Object?> args) async {
    var s = question;
    args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
    questions.add(s);
    return true;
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

/// The streaming-service sort (owner, 2026-12-18: "clean up the vod and
/// series list into known services"): an AI starts it after an estimate,
/// the app sorts in the background, in batches, and carries on after a
/// restart.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StreamingBrands', () {
    test('one brand per service', () {
      expect(StreamingBrands.brand('Netflix Standard with Ads'), 'Netflix');
      expect(StreamingBrands.brand('Netflix basic with Ads'), 'Netflix');
      expect(StreamingBrands.brand('Amazon Prime Video'), 'Prime Video');
      expect(
          StreamingBrands.brand('Amazon Prime Video with Ads'), 'Prime Video');
      expect(StreamingBrands.brand('Disney Plus'), 'Disney+');
      expect(StreamingBrands.brand('HBO Max'), 'Max');
      expect(StreamingBrands.brand('Max'), 'Max');
      expect(StreamingBrands.brand('Paramount+ Amazon Channel'), 'Paramount+');
      expect(StreamingBrands.brand('Paramount Plus Apple TV Channel'),
          'Paramount+');
      expect(StreamingBrands.brand('Starz Apple TV Channel'), 'Starz');
      expect(
          StreamingBrands.brand('Crunchyroll Amazon Channel'), 'Crunchyroll');
      // An unknown one passes through, cleaned.
      expect(StreamingBrands.brand('Hayu Amazon Channel'), 'Hayu');
      expect(StreamingBrands.brand('  Some Service  '), 'Some Service');
    });
  });

  late VodFixture f;
  late FakeTmdb tmdb;
  late FakeClock clock;
  late MemoryWatchProviderStore store;
  late WatchProviders providers;
  late StreamingSortJob job;

  StreamingSortJob newJob({int pageSize = 200, Duration? flushEvery}) =>
      StreamingSortJob(
          playlist: f.manager,
          storage: f.storage,
          providers: providers,
          now: clock.call,
          sleep: clock.sleep,
          pageSize: pageSize,
          flushEvery: flushEvery ?? const Duration(seconds: 60));

  setUp(() async {
    f = await VodFixture.create();
    tmdb = FakeTmdb();
    clock = FakeClock();
    store = MemoryWatchProviderStore();
    providers = WatchProviders(
        apiKey: () => 'k',
        store: store,
        client: tmdb.client,
        now: clock.call,
        sleep: clock.sleep);
    job = newJob();
  });
  tearDown(() => f.dispose());

  SortRequest movies(
          {int min = 2,
          bool hide = false,
          bool? leftovers,
          Map<String, String>? services}) =>
      SortRequest(
        kind: 'vod',
        categories: [
          for (final g in f.manager.visibleCatalogCategories('vod'))
            (playlistId: g.playlistId, category: g.title)
        ],
        whole: true,
        minTitles: min,
        hideCategories: hide,
        leftovers: leftovers,
        services: services,
        country: 'US',
      );

  Map<String, List<int>> groups() => {
        for (final g in f.manager.vodGroupsOf('vod'))
          g.title: [
            for (final id in g.ids('vod')) int.parse(id.split('_').last)
          ]..sort()
      };

  Future<void> run(SortRequest r) async {
    await job.start(await job.plan(r));
    await job.idle;
  }

  test(
      'every service: one group each, small ones into Other services, '
      'the rest last, largest first', () async {
    await run(movies());
    expect(groups(), {
      'Disney+': [3, 7],
      'Netflix': [1, 2],
      'Other services': [1, 4, 8],
      'Not on a streaming service': [5, 6, 9],
    });
    expect(f.manager.vodGroupTitles('vod'),
        ['Disney+', 'Netflix', 'Other services', 'Not on a streaming service']);
    final status = await job.status();
    expect(status['state'], 'done');
    expect(status['done'], 9);
    expect(status['skipped_no_tmdb'], 1);
    expect(f.storage.getSortJob(), contains('"state":"done"'));
  });

  // Owner, 2026-12-19: an AI filled Netflix / Disney+... by hand, then ran
  // the sort; it took the groups over, dropped every title TMDB didn't
  // confirm and deleted the groups left small. A group made by hand only
  // ever gains titles.
  test('groups made by hand keep their titles and stay, the sort only adds',
      () async {
    await f.manager
        .addToVodGroup('vod', 'Netflix', ['p::xt_vod_5', 'p::xt_vod_6']);
    await f.manager.addToVodGroup('vod', 'Hulu', ['p::xt_vod_9']);
    await run(movies(min: 10));
    final g = groups();
    expect(g['Netflix'], [1, 2, 5, 6],
        reason: "the sort's finds added, the hand ones kept");
    expect(g['Hulu'], [9], reason: 'a hand group the sort never named');
    expect(f.manager.vodGroupTitles('vod').take(2), ['Netflix', 'Hulu'],
        reason: 'hand groups first, never merged into Other services');
    // Sorted again: still there, still whole.
    await run(movies(min: 10));
    expect(groups()['Netflix'], [1, 2, 5, 6]);
  });

  test('a list of services: only those, under the names asked', () async {
    await run(movies(services: {'Netflix': 'Netflix', 'Disney Plus': 'D+'}));
    expect(groups(), {
      'Netflix': [1, 2],
      'D+': [3, 7],
    });
  });

  test('the estimate first (nothing starts), confirm starts it', () async {
    final prefs = AppPreferences(f.storage);
    await prefs.init();
    final host = _Host();
    final box = VesperToolbox(
      playlist: f.manager,
      playback: PlaybackService(f.storage, f.manager),
      epg: EpgService(f.storage),
      storage: f.storage,
      prefs: prefs,
      host: host,
      watchProviders: providers,
      sortJob: job,
    );
    final preview = await box.call(
        'my_groups', {'tab': 'movies', 'action': 'sort_by_service'},
        caller: VesperCaller.remoteApp);
    expect(preview['error'], isNull, reason: '$preview');
    expect(preview['preview'], isTrue);
    expect(preview['titles'], 9);
    expect(preview['with_tmdb_id'], 8);
    // 8 provider asks + Film 6 (no TMDB id): a search, then its providers.
    expect(preview['tmdb_lookups'], 10);
    expect(preview['estimate'], 'about 1 min');
    expect(
        preview['say_first'],
        contains('This may take several minutes or hours depending on your '
            'list size'));
    expect(host.questions, isEmpty);
    expect(job.running, isFalse);
    expect(f.manager.vodGroupTitles('vod'), isEmpty);
    expect(tmdb.requests, isEmpty);

    final started = await box.call(
        'my_groups',
        {
          'tab': 'movies',
          'action': 'sort_by_service',
          'confirm': true,
          'min_titles': 2,
          'country': 'US',
          'hide_categories': true,
        },
        caller: VesperCaller.remoteApp);
    expect(started['started'], isTrue, reason: '$started');
    expect(host.questions,
        ['An AI app wants to sort 9 titles into groups by streaming service.']);
    await job.idle;
    final status =
        await box.call('my_groups', {'tab': 'movies', 'action': 'job_status'});
    expect(status['state'], 'done');
    expect((status['found'] as List).first,
        {'group': 'Not on a streaming service', 'titles': 3});
    // Hide the provider's categories: one flag; show_categories undoes it.
    expect(f.manager.vodCategoryHiddenByGroups('vod', 'p', 'Action'), isTrue);
    await box.call('my_groups', {'tab': 'movies', 'action': 'show_categories'});
    expect(f.manager.vodCategoriesHidden('vod'), isFalse);
    // One at a time: the next one waits for this one (done now: fine).
    final again = await box.call('my_groups', {
      'tab': 'movies',
      'action': 'sort_by_service',
      'category': 'Kids',
    });
    expect(again['preview'], isTrue);
    expect(again['tmdb_lookups'], 0, reason: 'answered in the last 30 days');
  });

  test('progress for the pill while it runs, none after', () async {
    final seen = <SortJobProgress?>[];
    void note() => seen.add(StreamingSortJob.progress.value);
    StreamingSortJob.progress.addListener(note);
    addTearDown(() => StreamingSortJob.progress.removeListener(note));
    job = newJob(pageSize: 2);
    await run(movies());
    expect(seen.whereType<SortJobProgress>(), isNotEmpty);
    expect(seen.whereType<SortJobProgress>().last.total, 9);
    expect(StreamingSortJob.progress.value, isNull);
  });

  test('groups fill in batches, not one save per title', () async {
    job = newJob(pageSize: 1);
    await run(movies());
    expect(f.storage.vodGroupSaves, lessThanOrEqualTo(2),
        reason: '9 pages, one flush at the end and the finishing touch');
    expect(groups()['Netflix'], [1, 2]);
  });

  test('stop: the groups keep what was added', () async {
    job = newJob(pageSize: 2, flushEvery: Duration.zero);
    final asked = Completer<void>();
    var count = 0;
    tmdb.onRequest = (_) {
      // Hold the 4th request: the first two pages are saved by then.
      if (++count == 4 && !asked.isCompleted) {
        tmdb.gate = Completer<void>();
        asked.complete();
      }
    };
    await job.start(await job.plan(movies(min: 1)));
    await asked.future;
    final stopping = job.stop();
    tmdb.gate!.complete();
    expect(await stopping, isTrue);
    final status = await job.status();
    expect(status['state'], 'stopped');
    expect(groups()['Netflix'], [1, 2], reason: 'the first page stays');
    expect(job.running, isFalse);
    expect(await job.stop(), isFalse);
  });

  test('a restart carries on where it stopped; cached titles are not asked',
      () async {
    // A sort saved after the first three Action films, as a restart left it.
    final first = await f.catalog.categoryBriefs(
        series: false, playlistId: 'p', category: 'Action', limit: 3);
    await f.storage.setSortJob(jsonEncode({
      'v': 1,
      'viewer': f.storage.getActiveViewerId(),
      'kind': 'vod',
      'scope': [
        ['p', 'Action'],
        ['p', 'Kids'],
      ],
      'whole': false,
      'min': 1,
      'leftovers': true,
      'hide': false,
      'free': false,
      'country': 'US',
      'at': 0,
      'after': first.last.key,
      'total': 8,
      'planned': 8,
      'done': 3,
      'noTmdb': 0,
      'noAnswer': 0,
      'found': {},
      'started': clock.now.millisecondsSinceEpoch,
      'state': 'running',
    }));
    // 107 was answered before the restart.
    await store.write(
        'vod',
        'US',
        {
          107: const WatchOffers(flatrate: [337])
        },
        clock.now.millisecondsSinceEpoch);
    await providers.lookupMany('vod', const [], 'US'); // names cache
    await job.resumeSaved();
    await job.idle;
    expect(
        tmdb.requests
            .where((p) => p.contains('/watch/providers'))
            .map((p) => p.split('/')[3])
            .toSet(),
        {'104', '105', '108'},
        reason: 'only the titles after the saved place, 107 from the cache');
    final status = await job.status();
    expect((status['state'], status['done']), ('done', 8));
    expect(groups()['Starz'], [8]);
  });

  test('429: every request waits for Retry-After, nothing lost', () async {
    tmdb.refuseFirst = 2;
    await run(movies());
    expect(clock.sleeps, contains(const Duration(seconds: 3)));
    expect(providers.rateLimited, 2);
    expect(groups()['Netflix'], [1, 2]);
    final status = await job.status();
    expect(status.containsKey('no_answer'), isFalse);
  });

  test('TMDB down: the same page again after a wait, then on', () async {
    tmdb.errors[103] = 1; // one 500: no answer this round
    job = newJob(pageSize: 9);
    await run(movies());
    expect(tmdb.requests.where((p) => p.contains('/103/')), hasLength(2));
    expect(clock.sleeps.where((d) => d == const Duration(seconds: 1)).length,
        greaterThanOrEqualTo(15),
        reason: 'a 15 s rest before the page is asked again');
    expect(groups()['Netflix'], [1, 2]);
  });

  test(
      'again on the same section: a title that left a service leaves its '
      'group', () async {
    await run(movies(min: 1));
    expect(groups()['Netflix'], [1, 2]);
    tmdb.flatrate[101] = [(9, 'Amazon Prime Video')];
    clock.now = clock.now.add(const Duration(days: 31)); // past the cache
    job = newJob();
    await run(movies(min: 1));
    expect(groups()['Netflix'], [2]);
    expect(groups()['Prime Video'], [1]);
    // Nothing left the catalog.
    final page = await f.catalog.categoryBriefs(
        series: false, playlistId: 'p', category: 'Action', limit: 10);
    expect(page, hasLength(6));
  });

  test('the groups of the profile that started it, whoever watches now',
      () async {
    final viewer = f.storage.getActiveViewerId();
    job = newJob(pageSize: 1);
    final plan = await job.plan(movies());
    await job.start(plan);
    await f.storage.setActiveViewerId('other');
    f.manager.applyActiveViewer();
    await job.idle;
    expect(f.manager.vodGroupTitles('vod'), isEmpty);
    final saved =
        UserVodGroups.decode(f.storage.getMyVodGroups(viewerId: viewer));
    expect(saved.movies.named('Netflix')?.count, 2);
  });
}
