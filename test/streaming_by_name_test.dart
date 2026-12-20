// The streaming sort for titles without a provider TMDB id (owner's box,
// 1352: 1,343 of 1,343 titles had none and almost nothing was placed): found
// on TMDB by name + year, only a sure match, cached 30 days on the device,
// never written into the catalog.
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/streaming_sort_job.dart';
import 'package:nox_iptv/services/watch_providers.dart';

import 'vod_groups_fixture.dart';
import 'vod_groups_tmdb_fake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, Object?> movie(int id, String title, String date,
          {String? original}) =>
      {
        'id': id,
        'title': title,
        if (original != null) 'original_title': original,
        'release_date': date,
      };

  group('pickMatch', () {
    final dune = WatchProviders.titleOf('EN - Dune (2021) [4K]', null);

    test('the title cleaned: provider tag, quality tag and year off', () {
      expect(dune.title, 'Dune');
      expect(dune.year, 2021);
    });

    test('the same title, the year within one', () {
      expect(
          WatchProviders.pickMatch(
              [movie(438631, 'Dune', '2021-09-15')], 'vod', dune),
          438631);
      expect(
          WatchProviders.pickMatch(
              [movie(438631, 'Dune', '2022-01-02')], 'vod', dune),
          438631);
    });

    test('a wrong year or another title is refused', () {
      expect(
          WatchProviders.pickMatch(
              [movie(841, 'Dune', '1984-12-14')], 'vod', dune),
          isNull);
      expect(
          WatchProviders.pickMatch(
              [movie(693134, 'Dune: Part Two', '2024-02-27')], 'vod', dune),
          isNull);
    });

    test('the right one further down the first five', () {
      expect(
          WatchProviders.pickMatch([
            movie(841, 'Dune', '1984-12-14'),
            movie(693134, 'Dune: Part Two', '2024-02-27'),
            movie(438631, 'Dune', '2021-09-15'),
          ], 'vod', dune),
          438631);
    });

    test('two that pass and no year to tell them apart: none', () {
      final noYear = WatchProviders.titleOf('Dune', null);
      expect(
          WatchProviders.pickMatch([
            movie(841, 'Dune', '1984-12-14'),
            movie(438631, 'Dune', '2021-09-15'),
          ], 'vod', noYear),
          isNull);
      // A year that only one has exactly: that one.
      final y = WatchProviders.titleOf('Gladiator', 2000);
      expect(
          WatchProviders.pickMatch([
            movie(98, 'Gladiator', '2000-05-01'),
            movie(99, 'Gladiator', '2001-01-01'),
          ], 'vod', y),
          98);
    });

    test('the original title counts; shows read name / first_air_date', () {
      final t = WatchProviders.titleOf('Amélie (2001)', null);
      expect(
          WatchProviders.pickMatch([
            movie(194, "Amélie", '2001-04-25',
                original: "Le Fabuleux Destin d'Amélie Poulain")
          ], 'vod', t),
          194);
      final show = WatchProviders.titleOf('Dark (2017)', null);
      expect(
          WatchProviders.pickMatch([
            {'id': 70523, 'name': 'Dark', 'first_air_date': '2017-12-01'}
          ], 'series', show),
          70523);
    });
  });

  group('searchMany', () {
    late FakeTmdb tmdb;
    late FakeClock clock;
    late MemoryWatchProviderStore store;
    late WatchProviders providers;

    setUp(() {
      tmdb = FakeTmdb();
      clock = FakeClock();
      store = MemoryWatchProviderStore();
      providers = WatchProviders(
          apiKey: () => 'k',
          store: store,
          client: tmdb.client,
          now: clock.call,
          sleep: clock.sleep);
    });

    test('the cache is read first: a match or a miss is not asked again',
        () async {
      tmdb.search['Dune'] = [movie(438631, 'Dune', '2021-09-15')];
      final dune = WatchProviders.titleOf('Dune (2021)', null);
      final none = WatchProviders.titleOf('No Such Film (2026)', null);
      final first = await providers.searchMany('vod', [dune, none]);
      expect(first.ids, {dune.key: 438631});
      expect(first.notFound, {none.key});
      expect(first.asked, 2);
      expect(tmdb.requests.where((p) => p.contains('/search/')), hasLength(2));
      final again = await providers.searchMany('vod', [dune, none]);
      expect(again.ids, {dune.key: 438631});
      expect(again.notFound, {none.key});
      expect(again.fromCache, 2);
      expect(again.asked, 0);
      expect(tmdb.requests.where((p) => p.contains('/search/')), hasLength(2));
      // 31 days later: asked again.
      clock.now = clock.now.add(const Duration(days: 31));
      await providers.searchMany('vod', [dune]);
      expect(tmdb.requests.where((p) => p.contains('/search/')), hasLength(3));
    });

    test('a refusal (429) waits and asks again, like the provider asks',
        () async {
      tmdb.search['Dune'] = [movie(438631, 'Dune', '2021-09-15')];
      tmdb.refuseFirst = 1;
      final dune = WatchProviders.titleOf('Dune (2021)', null);
      final r = await providers.searchMany('vod', [dune]);
      expect(r.ids, {dune.key: 438631});
      expect(providers.rateLimited, 1);
      expect(clock.sleeps, contains(const Duration(seconds: 3)));
    });

    test('no TMDB key: unknown, not "not found", nothing cached', () async {
      final dune = WatchProviders.titleOf('Dune (2021)', null);
      final noKey = WatchProviders(
          apiKey: () => '',
          store: store,
          client: tmdb.client,
          now: clock.call,
          sleep: clock.sleep);
      final r = await noKey.searchMany('vod', [dune]);
      expect(r.failed, {dune.key});
      expect(r.notFound, isEmpty);
      expect(store.found, isEmpty);
      expect(tmdb.requests, isEmpty);
    });
  });

  group('the sort', () {
    late VodFixture f;
    late FakeTmdb tmdb;
    late FakeClock clock;
    late WatchProviders providers;
    late StreamingSortJob job;

    setUp(() async {
      f = await VodFixture.create();
      tmdb = FakeTmdb();
      clock = FakeClock();
      providers = WatchProviders(
          apiKey: () => 'k',
          store: MemoryWatchProviderStore(),
          client: tmdb.client,
          now: clock.call,
          sleep: clock.sleep);
      job = StreamingSortJob(
          playlist: f.manager,
          storage: f.storage,
          providers: providers,
          now: clock.call,
          sleep: clock.sleep);
    });
    tearDown(() => f.dispose());

    test(
        'a title without a TMDB id is placed by name + year; the catalog '
        'keeps no id', () async {
      // Film 6 (2016): the fixture's title without a provider TMDB id.
      tmdb.search['Film 6'] = [
        movie(555, 'Film 6', '1999-01-01'),
        movie(606, 'Film 6', '2016-03-01'),
      ];
      tmdb.flatrate[606] = [(8, 'Netflix')];
      final plan = await job.plan(SortRequest(
        kind: 'vod',
        categories: [
          for (final g in f.manager.visibleCatalogCategories('vod'))
            (playlistId: g.playlistId, category: g.title)
        ],
        whole: true,
        minTitles: 2,
        country: 'US',
      ));
      await job.start(plan);
      await job.idle;
      final netflix =
          f.manager.vodGroupsOf('vod').firstWhere((g) => g.title == 'Netflix');
      expect(netflix.ids('vod'), contains('p::xt_vod_6'));
      final status = await job.status();
      expect(status['matched_by_name'], 1);
      expect(status['not_found_on_tmdb'], 0);
      expect(status['unknown'], 0);
      // Never stamped into the catalog (Trakt / Simkl / Skip intro trust
      // its tmdb_id as the provider's own).
      final briefs = await f.catalog.categoryBriefs(
          series: false, playlistId: 'p', category: 'Action', limit: 50);
      expect(briefs.firstWhere((b) => b.id == 'p::xt_vod_6').tmdbId, isNull);
    });
  });
}
