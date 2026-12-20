import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/services/sync_merge.dart';
import 'package:nox_iptv/services/user_vod_groups.dart';
import 'package:nox_iptv/utils/constants.dart';

import 'vod_groups_fixture.dart';

/// Own Movies / TV Shows groups (owner, 2026-12-18: an AI sorts the catalog
/// into Netflix, Disney+... groups): compact storage, sync, and what each
/// profile may see.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('UserVodGroups', () {
    test('numbers saved as base-36 gaps, other ids whole, back the same', () {
      final g = UserVodGroups();
      final netflix = g.movies.create('Netflix');
      expect(
          netflix.addAll('vod', [
            'p::xt_vod_900',
            'p::xt_vod_12',
            'q::xt_vod_5',
            'p::xt_vod_12', // twice: once
            'p::ch_7', // an M3U movie: kept whole
          ]),
          4);
      netflix.setOrder('vod', ['q::xt_vod_5']);
      g.movies.hidden = {VodGroupList.categoryRef('p', 'Action')};
      g.shows
          .create('Max', auto: 's', service: 'Max')
          .addAll('series', ['p::series_3']);
      final json = g.encode();
      expect(json, contains('"m":{"p":"c,oo"'),
          reason: '12 then 900 = a gap of 888 (base 36 "oo")');
      final back = UserVodGroups.decode(json);
      final n = back.movies.named('netflix')!;
      expect(n.title, 'Netflix');
      expect(n.count, 4);
      expect(n.ids('vod').toList(),
          ['q::xt_vod_5', 'p::xt_vod_900', 'p::xt_vod_12', 'p::ch_7'],
          reason: 'the order first, then newest first');
      expect(n.contains('vod', 'p::xt_vod_12'), isTrue);
      expect(back.movies.hidesCategory('p', 'Action'), isTrue);
      expect(back.movies.hidesCategory('p', 'Kids'), isFalse);
      final max = back.shows.groups.single;
      expect((max.auto, max.service, max.count), ('s', 'Max', 1));
    });

    test('add / remove many at once keep the numbers sorted', () {
      final g = VodGroup('X');
      g.addAll('vod', [for (var i = 0; i < 5000; i += 2) 'p::xt_vod_$i']);
      g.addAll('vod', [for (var i = 1; i < 5000; i += 2) 'p::xt_vod_$i']);
      expect(g.count, 5000);
      expect(
          g.removeAll(
              'vod', [for (var i = 0; i < 5000; i += 3) 'p::xt_vod_$i']),
          1667);
      final numbers = g.nums['p']!;
      for (var i = 1; i < numbers.length; i++) {
        expect(numbers[i] > numbers[i - 1], isTrue);
      }
      expect(g.contains('vod', 'p::xt_vod_3'), isFalse);
      expect(g.contains('vod', 'p::xt_vod_4'), isTrue);
      final back = UserVodGroups()..movies.groups = [g];
      expect(
          UserVodGroups.decode(back.encode()).movies.groups.single.count, 3333);
    });

    test('a big one is read and written off the UI isolate the same', () async {
      final g = UserVodGroups();
      g.movies.create('Big').addAll(
          'vod', [for (var i = 0; i < 30000; i++) 'p::xt_vod_${i * 7}']);
      final json = await g.encodeAsync();
      expect(json, g.encode());
      final back = await UserVodGroups.decodeAsync(json);
      expect(back.movies.groups.single.count, 30000);
    });

    test('names stay free per tab: "Netflix 2", rename refuses a taken one',
        () {
      final list = VodGroupList();
      list.create('Netflix');
      expect(list.create('netflix').title, 'netflix 2');
      expect(list.rename('netflix 2', 'NETFLIX'), isNull);
      expect(list.rename('netflix 2', 'Prime Video'), 'Prime Video');
      expect(list.move('Prime Video', -5), 0);
      expect(
          [for (final g in list.groups) g.title], ['Prime Video', 'Netflix']);
      expect(list.delete('Netflix'), isTrue);
    });
  });

  test('sync: a joining device takes the other playlist id everywhere', () {
    final g = UserVodGroups();
    g.movies.create('Netflix').addAll('vod', ['mine::xt_vod_5', 'mine::ch_2']);
    g.movies.groups.single.setOrder('vod', ['mine::ch_2']);
    g.movies.hidden = {VodGroupList.categoryRef('mine', 'Action')};
    final local = <String, Object?>{
      AppConstants.keyPlaylists: {
        't': 's',
        'v': '[{"id":"mine","mode":"m3u","m3uUrl":"http://p/list.m3u"}]'
      },
      AppConstants.keyMyVodGroups: {'t': 's', 'v': g.encode()},
    };
    final remote = <String, Object?>{
      AppConstants.keyPlaylists: {
        't': 's',
        'v': '[{"id":"theirs","mode":"m3u","m3uUrl":"http://p/list.m3u"}]'
      },
    };
    final out = matchSyncPlaylists(local, remote);
    final back = UserVodGroups.decode(
        (out[AppConstants.keyMyVodGroups] as Map)['v'] as String);
    final netflix = back.movies.groups.single;
    expect(netflix.ids('vod').toList(), ['theirs::ch_2', 'theirs::xt_vod_5']);
    expect(back.movies.hidesCategory('theirs', 'Action'), isTrue);
  });

  group('PlaylistManager', () {
    late VodFixture f;
    setUp(() async => f = await VodFixture.create());
    tearDown(() => f.dispose());

    Future<List<String>> shown(String title) async {
      await f.manager.ensureVodGroupRows('vod');
      return [
        for (final o in f.manager.vodGroupItems('vod', title))
          (o as Channel).name
      ];
    }

    test('a title is copied in, saved per viewer, a gone one skipped',
        () async {
      final m = f.manager;
      final done = await m.addToVodGroup(
          'vod', 'Netflix', ['p::xt_vod_1', 'p::xt_vod_7', 'p::xt_vod_999']);
      expect((done.title, done.added), ('Netflix', 3));
      expect(m.vodGroupNamed('vod', 'Netflix')!.count, 3,
          reason: 'the gone title stays saved');
      expect(await shown('Netflix'), ['Film 7 (2017)', 'Film 1 (2011)'],
          reason: 'newest first; the one the provider dropped is left out');
      // Still in its category.
      expect(m.visibleCatalogCategories('vod').map((g) => g.title),
          containsAll(['Action', 'Kids']));
      // Saved for this viewer: read back after a reload.
      m.applyActiveViewer();
      await m.ensureVodGroupsRead();
      expect(m.vodGroupTitles('vod'), ['Netflix']);
      // In several groups at once.
      await m.addToVodGroup('vod', 'Family', ['p::xt_vod_7']);
      expect(await shown('Family'), ['Film 7 (2017)']);
      expect(await shown('Netflix'), hasLength(2));
    });

    test('a hidden or locked category keeps its titles out of the rows',
        () async {
      final m = f.manager;
      await m.addToVodGroup(
          'vod', 'Netflix', ['p::xt_vod_1', 'p::xt_vod_7', 'p::xt_vod_9']);
      expect(await shown('Netflix'), hasLength(3));
      await m.setGroupHidden('p', 'Kids', true, type: 'vod');
      expect(await shown('Netflix'), ['Film 9 (2019)', 'Film 1 (2011)']);
    });

    test('a kids profile sees only its allowlist, never adult categories',
        () async {
      final m = f.manager;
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
      await f.storage.setShownGroups('p', {'Kids', 'XXX Night'});
      m.applyActiveViewer();
      await m.addToVodGroup(
          'vod', 'Mine', ['p::xt_vod_1', 'p::xt_vod_7', 'p::xt_vod_9']);
      expect(await shown('Mine'), ['Film 7 (2017)'],
          reason: 'Action is not allowed; an adult category never is');
      expect(m.visibleCatalogCategories('vod').map((g) => g.title), ['Kids']);
      // Main's groups are their own.
      await f.storage.setActiveViewerId(AppConstants.mainViewerId);
      m.applyActiveViewer();
      await m.ensureVodGroupsRead();
      expect(m.vodGroupTitles('vod'), isEmpty);
    });

    test('hide the provider\'s categories: one flag, one action back',
        () async {
      final m = f.manager;
      await m.setVodCategoriesHidden('vod', true);
      expect(m.vodCategoryHiddenByGroups('vod', 'p', 'Action'), isTrue);
      expect(m.vodCategoryHiddenByGroups('series', 'p', 'Drama'), isFalse);
      // The categories' own hidden state is untouched.
      expect(m.visibleCatalogCategories('vod'), hasLength(3));
      await m.setVodCategoriesHidden('vod', null);
      expect(m.vodCategoriesHidden('vod'), isFalse);
    });

    test('shows: their own groups', () async {
      final m = f.manager;
      await m.addToVodGroup('series', 'Max', ['p::series_2']);
      await m.ensureVodGroupRows('series');
      expect(m.vodGroupItems('series', 'Max').map((s) => '$s'), hasLength(1));
      expect(m.vodGroupTitles('vod'), isEmpty);
    });
  });
}
