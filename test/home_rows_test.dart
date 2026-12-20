import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/home_rows.dart';

void main() {
  test('a new viewer gets every row in the default order', () {
    final rows = HomeRows.parse(null);
    // Media Hub collections go under Continue Watching and its rows.
    expect(rows.visible, [
      HomeRowKind.games,
      HomeRowKind.continueWatching,
      HomeRowKind.hubContinue,
      HomeRowKind.watchList,
      HomeRowKind.collections,
      HomeRowKind.hubRows,
      HomeRowKind.iptvRows,
      HomeRowKind.recentChannels,
      HomeRowKind.favourites,
      HomeRowKind.newMovies,
      HomeRowKind.newShows,
    ]);
    // Recent recordings is off by default (2026-12-12).
    expect(rows.hidden, {HomeRowKind.recordings});
  });

  test('saved order and hidden rows round-trip; unknown ids are dropped', () {
    final rows = HomeRows.parse(['favourites', '-games', 'bogus', 'recent']);
    expect(rows.order.take(3), [
      HomeRowKind.favourites,
      HomeRowKind.games,
      HomeRowKind.recentChannels
    ]);
    expect(rows.hidden, {HomeRowKind.games, HomeRowKind.recordings});
    // Rows added in a later version are appended, shown; the Watch list and
    // Collections go under Continue Watching.
    expect(rows.visible, contains(HomeRowKind.newShows));
    final continueAt = rows.order.indexOf(HomeRowKind.continueWatching);
    // Media Hub's Continue Watching (its own row since 2026-12-06).
    expect(rows.order[continueAt + 1], HomeRowKind.hubContinue);
    expect(rows.order[continueAt + 2], HomeRowKind.watchList);
    expect(rows.order[continueAt + 3], HomeRowKind.collections);
    // Media Hub rows chosen for Home: under the collections (2026-11-30).
    expect(rows.order[continueAt + 4], HomeRowKind.hubRows);
    expect(HomeRows.parse(rows.encoded).encoded, rows.encoded);
  });

  test('moving skips hidden rows and stops at the ends', () {
    final rows = HomeRows.parse([
      'games',
      '-continue',
      '-new_episodes',
      '-watchlist',
      '-collections',
      '-hub_rows',
      '-iptv_rows',
      'recent',
      'favourites',
      'new_movies',
      'new_shows'
    ]);
    rows.move(HomeRowKind.recentChannels, -1); // over hidden Continue
    expect(rows.visible.first, HomeRowKind.recentChannels);
    rows.move(HomeRowKind.recentChannels, -1); // already first
    expect(rows.visible.first, HomeRowKind.recentChannels);
    rows.move(HomeRowKind.newShows, 1); // already last
    expect(rows.visible.last, HomeRowKind.newShows);
    expect(rows.hidden, {
      HomeRowKind.continueWatching,
      // Came in hidden: Continue Watching (which showed it) was.
      HomeRowKind.hubContinue,
      HomeRowKind.watchList,
      HomeRowKind.collections,
      HomeRowKind.hubRows,
      HomeRowKind.iptvRows,
      HomeRowKind.recordings
    });
  });

  test('the old New episodes row is dropped (a NEW tag on Continue Watching)',
      () {
    final rows = HomeRows.parse(
        ['games', 'continue', 'new_episodes', '-watchlist', 'recent']);
    expect(rows.encoded, isNot(contains('new_episodes')));
    expect(rows.order.take(4), [
      HomeRowKind.games,
      HomeRowKind.continueWatching,
      HomeRowKind.hubContinue,
      HomeRowKind.watchList,
    ]);
    expect(rows.order, contains(HomeRowKind.recentChannels));
    expect(rows.hidden, {HomeRowKind.watchList, HomeRowKind.recordings});
  });

  group('Media Hub Continue Watching (its own row, 2026-12-06)', () {
    test('comes in right under Continue Watching, wherever it was moved', () {
      final rows = HomeRows.parse([
        'games',
        'recent',
        'favourites',
        'continue',
        'watchlist',
        'collections',
        'hub_rows',
        'new_movies',
        'new_shows',
      ]);
      final at = rows.order.indexOf(HomeRowKind.continueWatching);
      expect(rows.order[at + 1], HomeRowKind.hubContinue);
      expect(rows.order[at + 2], HomeRowKind.watchList);
      expect(rows.hidden, {HomeRowKind.recordings});
      // Saved like any row: moved / hidden on its own from now on.
      rows.setHidden(HomeRowKind.hubContinue, true);
      final back = HomeRows.parse(rows.encoded);
      expect(back.hidden, {HomeRowKind.hubContinue, HomeRowKind.recordings});
      expect(back.visible, contains(HomeRowKind.continueWatching));
      expect(back.encoded, rows.encoded);
    });

    test('hidden when Continue Watching was hidden (it showed these too)', () {
      final rows = HomeRows.parse(['-continue', 'watchlist', 'recent']);
      expect(rows.order.take(3), [
        HomeRowKind.continueWatching,
        HomeRowKind.hubContinue,
        HomeRowKind.watchList,
      ]);
      expect(rows.hidden,
          containsAll([HomeRowKind.continueWatching, HomeRowKind.hubContinue]));
      // Showing it again doesn't bring the other back.
      rows.setHidden(HomeRowKind.hubContinue, false);
      final back = HomeRows.parse(rows.encoded);
      expect(back.visible, contains(HomeRowKind.hubContinue));
      expect(back.hidden, contains(HomeRowKind.continueWatching));
    });

    test('a saved list already holding it keeps its place', () {
      final rows = HomeRows.parse(
          ['hub_continue', 'games', 'continue', 'watchlist', '-recent']);
      expect(rows.order.first, HomeRowKind.hubContinue);
      expect(rows.order.indexOf(HomeRowKind.continueWatching), 2);
      expect(rows.hidden, {HomeRowKind.recentChannels, HomeRowKind.recordings});
    });
  });

  group('Recent recordings (off by default, 2026-12-12)', () {
    tearDown(() => HomeRows.debugRecordingsHere = null);

    test('a new viewer has it hidden, after Recent channels', () {
      HomeRows.debugRecordingsHere = true;
      final rows = HomeRows.parse(null);
      expect(rows.hidden, {HomeRowKind.recordings});
      expect(rows.visible, isNot(contains(HomeRowKind.recordings)));
      final rc = rows.order.indexOf(HomeRowKind.recentChannels);
      expect(rows.order[rc + 1], HomeRowKind.recordings);
    });

    test('a saved list without it gets it hidden; other rows unchanged', () {
      HomeRows.debugRecordingsHere = true;
      // A real saved list from before (every id of 2026-12-11, one hidden).
      const saved = [
        'games',
        'continue',
        'hub_continue',
        'watchlist',
        'collections',
        'hub_rows',
        '-recent',
        'favourites',
        'new_movies',
        'new_shows',
      ];
      final rows = HomeRows.parse(saved);
      expect(rows.hidden, {HomeRowKind.recentChannels, HomeRowKind.recordings});
      expect(rows.encoded, [
        'games',
        'continue',
        'hub_continue',
        'watchlist',
        'collections',
        'hub_rows',
        'iptv_rows',
        '-recent',
        '-recordings',
        'favourites',
        'new_movies',
        'new_shows',
      ]);
      // Saved again, read again: the same.
      expect(HomeRows.parse(rows.encoded).encoded, rows.encoded);
    });

    test('a saved choice is kept, shown or hidden, wherever it was moved', () {
      HomeRows.debugRecordingsHere = true;
      final shown = HomeRows.parse(['recordings', 'games', 'recent']);
      expect(shown.visible.first, HomeRowKind.recordings);
      expect(shown.hidden, isNot(contains(HomeRowKind.recordings)));
      expect(HomeRows.parse(shown.encoded).encoded, shown.encoded);

      final hidden = HomeRows.parse(['games', '-recordings', 'recent']);
      expect(hidden.hidden, contains(HomeRowKind.recordings));
      expect(hidden.order.indexOf(HomeRowKind.recordings), 1);
      // Switched on (Settings > Appearance > Home), saved, read back.
      hidden.setHidden(HomeRowKind.recordings, false);
      final back = HomeRows.parse(hidden.encoded);
      expect(back.visible, contains(HomeRowKind.recordings));
    });

    test('where VesperTV does not record it is never offered nor shown', () {
      HomeRows.debugRecordingsHere = false;
      final rows = HomeRows.parse(['recordings', 'games']);
      expect(rows.offered, isNot(contains(HomeRowKind.recordings)));
      expect(rows.visible.first, HomeRowKind.games);
      // Its saved choice stays for a device that records (sync, backups).
      expect(rows.encoded.first, 'recordings');
      rows.move(HomeRowKind.games, -1);
      expect(rows.encoded.first, 'recordings');
    });
  });
}
