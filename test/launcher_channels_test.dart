import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/archive_library.dart';
import 'package:nox_iptv/models/archive_models.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/models/sports.dart';
import 'package:nox_iptv/models/xtream_series.dart';
import 'package:nox_iptv/services/episode_alerts.dart';
import 'package:nox_iptv/services/launcher_channels.dart';
import 'package:nox_iptv/services/multiview_sports.dart';
import 'package:nox_iptv/services/sports_channel_matcher.dart';

LauncherCard _card(String key, {int? position, int? engaged}) => LauncherCard(
    key: key,
    kind: 'continue',
    type: 'movie',
    title: key,
    positionMs: position,
    engagedMs: engaged);

void main() {
  group('stampEngaged', () {
    test('new cards keep the app order, newest first', () {
      final cards = [_card('a', position: 10), _card('b', position: 20)];
      final state = LauncherChannels.stampEngaged(cards, {}, 1000);
      expect(cards[0].engagedMs, 1000);
      expect(cards[1].engagedMs, 999);
      expect(state, {
        'a': [10, 1000],
        'b': [20, 999],
      });
    });

    test('an unchanged position keeps its time, a moved one is now', () {
      final cards = [_card('a', position: 10), _card('b', position: 25)];
      LauncherChannels.stampEngaged(
          cards,
          {
            'a': [10, 500],
            'b': [20, 400],
          },
          2000);
      expect(cards[0].engagedMs, 500);
      expect(cards[1].engagedMs, 1999);
    });

    test('a card with its own time (Watch list) keeps it', () {
      final cards = [_card('wl:x', engaged: 123)];
      final state = LauncherChannels.stampEngaged(cards, {}, 5000);
      expect(cards.single.engagedMs, 123);
      expect(state['wl:x'], [-1, 123]);
    });

    test('cards no longer sent drop out of the state', () {
      final state = LauncherChannels.stampEngaged([
        _card('a', position: 1)
      ], {
        'gone': [5, 5],
      }, 10);
      expect(state.keys, ['a']);
    });
  });

  group('safeImage', () {
    test('plain public images pass', () {
      const tmdb = 'https://image.tmdb.org/t/p/w780/abc.jpg';
      expect(LauncherChannels.safeImage(tmdb), tmdb);
      expect(LauncherChannels.safeImage('http://logo.example/x.png?w=300'),
          'http://logo.example/x.png?w=300');
    });

    test('images carrying an access key or login are left out', () {
      for (final url in [
        'http://10.0.0.5:8096/Items/1/Images/Primary?api_key=secret',
        'https://plex.example:32400/photo/:/transcode?X-Plex-Token=secret',
        'http://panel.example/img.php?username=a&password=b',
        'http://user:pass@panel.example/logo.png',
      ]) {
        expect(LauncherChannels.safeImage(url), isNull, reason: url);
      }
    });

    test('empty, relative and local files are left out', () {
      expect(LauncherChannels.safeImage(null), isNull);
      expect(LauncherChannels.safeImage(''), isNull);
      expect(LauncherChannels.safeImage('/data/user/0/x.png'), isNull);
      expect(LauncherChannels.safeImage('file:///sdcard/x.png'), isNull);
    });
  });

  group('hubArt', () {
    test('public images first: backdrop, then poster', () {
      expect(
          LauncherChannels.hubArt(
              background: 'https://img.example/b.jpg',
              poster: 'https://img.example/p.jpg',
              imdb: 'tt1234567'),
          (image: 'https://img.example/b.jpg', poster: false));
      expect(
          LauncherChannels.hubArt(
              poster: 'https://img.example/p.jpg', imdb: 'tt1234567'),
          (image: 'https://img.example/p.jpg', poster: true));
    });

    test('a media server title falls back to Cinemeta by IMDb id', () {
      expect(
          LauncherChannels.hubArt(
              background:
                  'http://10.0.0.5:8096/Items/1/Images/Backdrop?api_key=k',
              poster: 'http://10.0.0.5:8096/Items/1/Images/Primary?api_key=k',
              imdb: 'tt1234567'),
          (
            image:
                'https://images.metahub.space/background/medium/tt1234567/img',
            poster: false
          ));
    });

    test('no public image and no IMDb id: no image', () {
      expect(
          LauncherChannels.hubArt(
              background: 'http://srv/x?X-Plex-Token=k', imdb: 'tmdb:55'),
          (image: null, poster: false));
    });
  });

  test('card keys are stable hashes that never hold the address', () {
    const identity =
        'h:https://addon.example/realdebrid=SECRET/manifest.json|tt1|movie';
    final key = LauncherChannels.cardKey('wl', identity);
    expect(key, LauncherChannels.cardKey('wl', identity));
    expect(key, startsWith('wl:'));
    expect(key.length, 'wl:'.length + 16);
    expect(key, isNot(contains('SECRET')));
    expect(LauncherChannels.cardKey('nx', 'a::xt_ep_2'),
        isNot(LauncherChannels.cardKey('nx', 'a::xt_ep_3')));
  });

  test('a card keeps a wide image unless it is a poster', () {
    final wide = _card('a').toMap();
    expect(wide['aspect'], 'wide');
    final poster = LauncherCard(
            key: 'b',
            kind: 'watchlist',
            type: 'series',
            title: 'B',
            poster: true)
        .toMap();
    expect(poster['aspect'], 'poster');
    expect(poster['kind'], 'watchlist');
  });

  group('liveCard (Live now in Sports)', () {
    final channel = Channel(
        id: 'p::tsn1',
        rawId: 'tsn1',
        playlistId: 'p',
        name: 'TSN 1 HD',
        group: 'Sports',
        url: 'http://provider.example/live/user/pass/1.ts',
        logoUrl: 'https://logo.example/tsn.png');
    SportsTeam team(String abbr, String? score) => SportsTeam(
        id: abbr,
        name: abbr,
        shortName: abbr,
        abbreviation: abbr,
        logoUrl: 'https://a.espncdn.com/i/teamlogos/nhl/500/$abbr.png',
        color: 'af1e2d',
        score: score);
    LiveGameChannel game({String? home = '2', String? away = '1'}) => (
          game: SportsGame(
            id: '401',
            league: sportsLeagueById('nhl')!,
            start: DateTime.utc(2026, 11, 21, 0),
            state: GameState.live,
            statusText: '2nd 12:10',
            home: team('MTL', home),
            away: team('TOR', away),
          ),
          matches: [ChannelMatch(channel, MatchReason.name, 90)],
        );

    test('score, clock, league and channel; a picture to draw', () {
      final card = LauncherChannels.liveCard(game(), hideScores: false);
      expect(card.type, 'event');
      expect(card.kind, 'row');
      expect(card.live, isTrue);
      expect(card.key, startsWith('live:'));
      expect(card.title, game().game.title);
      expect(card.description, contains('2nd 12:10'));
      expect(card.description, contains('TSN 1 HD'));
      final teams = card.art!['teams'] as List;
      expect([for (final t in teams) (t as Map)['score']], ['1', '2']);
      expect(card.toMap()['live'], isTrue);
      expect(card.toMap()['v'], card.version);
      // The channel's logo if the picture can't be drawn.
      expect(card.image, 'https://logo.example/tsn.png');
    });

    test('hidden scores never reach the launcher', () {
      final card = LauncherChannels.liveCard(game(), hideScores: true);
      final teams = card.art!['teams'] as List;
      expect([for (final t in teams) (t as Map)['score']], [null, null]);
      expect(card.description, isNot(contains('2 – 1')));
      expect(card.description, isNot(contains('1 – 2')));
    });

    test('the same game keeps its key; a new score changes the picture', () {
      final before = LauncherChannels.liveCard(game(), hideScores: false);
      final after =
          LauncherChannels.liveCard(game(home: '3'), hideScores: false);
      expect(after.key, before.key);
      expect(after.version, isNot(before.version));
      expect(LauncherChannels.liveCard(game(), hideScores: false).version,
          before.version);
    });

    test('nothing of the playlist login goes into the card', () {
      final sent = LauncherChannels.liveCard(game(), hideScores: false)
          .toMap()
          .toString();
      expect(sent, isNot(contains('provider.example')));
      expect(sent, isNot(contains('pass')));
    });

    test('golf: the event and the league logo, no teams', () {
      final golf = (
        game: SportsGame(
          id: 'g1',
          league: sportsLeagueById('golf.pga')!,
          start: DateTime.utc(2026, 11, 20, 12),
          state: GameState.live,
          statusText: 'Round 2',
          home: const SportsTeam(
              id: 'e',
              name: 'RSM Classic',
              shortName: 'RSM Classic',
              abbreviation: ''),
          away: const SportsTeam(
              id: 'e',
              name: 'RSM Classic',
              shortName: 'RSM Classic',
              abbreviation: ''),
        ),
        matches: [ChannelMatch(channel, MatchReason.guide, 80)],
      );
      final card = LauncherChannels.liveCard(golf, hideScores: false);
      expect(card.art!.containsKey('teams'), isFalse);
      expect(card.art!['event'], 'RSM Classic');
    });
  });

  group('title ids on the card link (Vesper Home, KC900/vesper-home#9)', () {
    test('only real ids', () {
      expect(LauncherChannels.realTmdb('603'), '603');
      expect(LauncherChannels.realTmdb(' 1399 '), '1399');
      expect(LauncherChannels.realTmdb(1399), '1399');
      for (final bad in [null, '', '0', '-4', 'abc', '12a', '1.5']) {
        expect(LauncherChannels.realTmdb(bad), isNull, reason: '$bad');
      }
      expect(LauncherChannels.realImdb('tt0133093'), 'tt0133093');
      expect(LauncherChannels.realImdb('TT0133093'), 'tt0133093');
      for (final bad in [null, '', 'tt', 'nm0000206', '0133093', 'tt12x']) {
        expect(LauncherChannels.realImdb(bad), isNull, reason: '$bad');
      }
    });

    test("a Media Hub title's ids: IMDb, and TMDB when it is named by it", () {
      expect(
          LauncherChannels.hubIds(const ArchiveMeta(
              id: 'tt0944947', type: ArchiveType.series, name: 'GoT')),
          (tmdb: null, imdb: 'tt0944947'));
      expect(
          LauncherChannels.hubIds(const ArchiveMeta(
              id: 'tmdb:1399',
              type: ArchiveType.series,
              name: 'GoT',
              imdbId: 'tt0944947')),
          (tmdb: '1399', imdb: 'tt0944947'));
      expect(
          LauncherChannels.hubIds(const ArchiveMeta(
              id: 'jf:abc', type: ArchiveType.movie, name: 'X')),
          (tmdb: null, imdb: null));
    });

    test('a movie: type, tmdb, imdb', () {
      final m = LauncherCard(
          key: 'cw:1',
          kind: 'continue',
          type: 'movie',
          title: 'EN - The Matrix (1999)',
          tmdb: '603',
          imdb: 'tt0133093');
      expect(m.toMap()['link'],
          {'type': 'movie', 'tmdb': '603', 'imdb': 'tt0133093'});
      expect(
          LauncherCard(
                  key: 'cw:2',
                  kind: 'continue',
                  type: 'movie',
                  title: 'X',
                  tmdb: '603')
              .linkIds,
          {'type': 'movie', 'tmdb': '603'});
    });

    test("an episode: the show's ids + season / episode", () {
      // A Media Hub episode: season and episode are the card's own.
      final hub = LauncherCard(
          key: 'hub:1',
          kind: 'continue',
          type: 'episode',
          title: 'Game of Thrones',
          season: 2,
          episode: 4,
          tmdb: '1399',
          imdb: 'tt0944947');
      expect(hub.toMap()['link'], {
        'type': 'series',
        'tmdb': '1399',
        'imdb': 'tt0944947',
        'season': '2',
        'episode': '4'
      });
      // An IPTV episode: read from its name.
      final iptv = LauncherCard(
          key: 'cw:3',
          kind: 'continue',
          type: 'episode',
          title: 'Game of Thrones',
          episodeTitle: 'S3E9 — The Rains of Castamere',
          tmdb: '1399');
      expect(iptv.linkIds,
          {'type': 'series', 'tmdb': '1399', 'season': '3', 'episode': '9'});
      // A name without a code: the show's ids alone.
      expect(
          LauncherCard(
                  key: 'cw:4',
                  kind: 'continue',
                  type: 'episode',
                  title: 'Show',
                  episodeTitle: 'Pilot',
                  tmdb: '12')
              .linkIds,
          {'type': 'series', 'tmdb': '12'});
    });

    test('a show (Watch list): type series, no season', () {
      expect(
          LauncherCard(
                  key: 'wl:1',
                  kind: 'watchlist',
                  type: 'series',
                  title: 'Show',
                  season: 1,
                  imdb: 'tt0944947')
              .linkIds,
          {'type': 'series', 'imdb': 'tt0944947'});
    });

    test('no ids, a live channel or a game: nothing on the link', () {
      expect(_card('a').toMap().containsKey('link'), isFalse);
      expect(
          LauncherCard(
                  key: 'fav:1',
                  kind: 'row',
                  type: 'channel',
                  title: 'TSN',
                  tmdb: '1')
              .toMap()
              .containsKey('link'),
          isFalse);
    });

    test("the catalog fills IPTV cards' missing TMDB ids", () async {
      final movie = Channel(
          id: 'p::xt_vod_5',
          rawId: 'xt_vod_5',
          playlistId: 'p',
          name: 'EN - Something (2022)',
          group: 'Movies',
          url: 'http://provider.example/movie/u/p/5.mkv',
          onDemand: true);
      final series = XtreamSeries(
          seriesId: 7, playlistId: 'p', name: 'Show', categoryId: '');
      final cards = [
        LauncherCard(
            key: 'cw:m',
            kind: 'continue',
            type: 'movie',
            title: movie.name,
            channel: movie),
        LauncherCard(
            key: 'cw:e',
            kind: 'continue',
            type: 'episode',
            title: 'Show',
            episodeTitle: 'S1E2 — Two',
            series: series),
        LauncherCard(
            key: 'ne:f',
            kind: 'new',
            type: 'episode',
            title: 'Other',
            season: 4,
            episode: 1,
            followed: FollowedShow(
                key: 'iptv:p:8', title: 'Other', playlistId: 'p', seriesId: 8)),
        // Has its id: not asked.
        LauncherCard(
            key: 'wl:k',
            kind: 'watchlist',
            type: 'movie',
            title: 'Known',
            channel: movie,
            tmdb: '42'),
        // Media Hub: its ids are its own.
        LauncherCard(
            key: 'hub:h',
            kind: 'continue',
            type: 'movie',
            title: 'Hub',
            hubItem: const ArchiveContinueItem(
                source: ArchiveSource(
                    manifestUrl: 'https://a/manifest.json',
                    name: 'A',
                    catalogs: []),
                meta: ArchiveMeta(
                    id: 'jf:1', type: ArchiveType.movie, name: 'Hub'))),
      ];
      List<String>? askedVod, askedSeries;
      await LauncherChannels.fillCatalogIds(cards, (vod, s) async {
        askedVod = vod;
        askedSeries = s;
        return {
          'p::xt_vod_5': '603',
          'p::series_7': '1399',
          'p::series_8': '0',
        };
      });
      expect(askedVod, ['p::xt_vod_5']);
      expect(askedSeries, unorderedEquals(['p::series_7', 'p::series_8']));
      expect(cards[0].linkIds, {'type': 'movie', 'tmdb': '603'});
      expect(cards[1].linkIds,
          {'type': 'series', 'tmdb': '1399', 'season': '1', 'episode': '2'});
      expect(cards[2].tmdb, isNull, reason: '0 is not a TMDB id');
      expect(cards[3].tmdb, '42');
      expect(cards[4].tmdb, isNull);
    });

    test('a failed catalog lookup leaves the cards as they are', () async {
      final cards = [
        LauncherCard(
            key: 'cw:e',
            kind: 'continue',
            type: 'series',
            title: 'Show',
            series: XtreamSeries(
                seriesId: 7, playlistId: 'p', name: 'Show', categoryId: ''))
      ];
      await LauncherChannels.fillCatalogIds(
          cards, (_, __) async => throw StateError('closed'));
      expect(cards.single.tmdb, isNull);
    });
  });
}
