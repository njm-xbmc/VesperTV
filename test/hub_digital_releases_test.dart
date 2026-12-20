import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nox_iptv/models/archive_models.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/services/archive_cache.dart';
import 'package:nox_iptv/services/archive_service.dart';
import 'package:nox_iptv/services/hub_digital_releases.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/tracker_api.dart';
import 'package:nox_iptv/utils/app_store.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Cache extends ArchiveCache {
  @override
  Future<DateTime?> fetchedAt(String sourceKey, ArchiveCatalog catalog) async =>
      null;

  @override
  Future<List<ArchiveMeta>> read(
          String sourceKey, ArchiveCatalog catalog) async =>
      const [];

  @override
  Future<void> write(String sourceKey, ArchiveCatalog catalog,
      List<ArchiveMeta> items) async {}
}

/// Owner, 2026-11-29: "a what's new to media hub but we'd need to target the
/// digital releases not what's in theater", then "can't this be used instead
/// of having a user adding a TMDB API key?": Trakt's streaming calendar,
/// keyless for the viewer. Fixtures follow what the calendar answered on
/// 2026-11-29 (extended=full).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final today = DateTime(2026, 11, 29);

  Map<String, dynamic> entry(String title, int year, String digital,
          {int votes = 100, String? imdb, String? theatres}) =>
      {
        'released': digital,
        'movie': {
          'title': title,
          'year': year,
          'ids': {'trakt': votes, 'imdb': imdb ?? 'tt${10000 + votes}'},
          'overview': 'About $title',
          'released': theatres ?? '$year-06-19',
          'runtime': 104,
          'genres': ['animation', 'science-fiction'],
          'votes': votes,
          'rating': 7.5,
        },
      };

  HubDigitalReleases service(List<Map<String, dynamic>> calendar,
      {required List<http.Request> asked,
      Map<String, List<Map<String, String>>> releases = const {},
      List<Map<String, dynamic>> dvd = const []}) {
    final client = MockClient((req) async {
      asked.add(req);
      final path = req.url.path;
      if (path.contains('/releases')) {
        final id = req.url.pathSegments[1];
        final film = calendar
            .followedBy(dvd)
            .firstWhere((e) => '${(e['movie'] as Map)['ids']['trakt']}' == id);
        final title = (film['movie'] as Map)['title'] as String;
        return http.Response(
            jsonEncode(releases[title] ??
                [
                  {
                    'country': 'us',
                    'release_type': 'digital',
                    'release_date': film['released'],
                  }
                ]),
            200);
      }
      if (path.contains('/calendars/all/dvd/')) {
        return http.Response(jsonEncode(dvd), 200);
      }
      return http.Response(jsonEncode(calendar), 200);
    });
    return HubDigitalReleases(client: client);
  }

  test("asks Trakt's streaming calendar for the last 30 days, app id only",
      () async {
    final asked = <http.Request>[];
    final digital =
        service([entry('Toy Story 5', 2026, '2026-10-30')], asked: asked);
    final items =
        await digital.fetch(ArchiveType.movie, now: today, country: 'CA');
    final req = asked.first;
    expect(req.url.toString(),
        'https://api.trakt.tv/calendars/all/streaming/2026-10-30/31?extended=full');
    expect(asked.map((r) => r.url.path), [
      '/calendars/all/streaming/2026-10-30/31',
      '/calendars/all/dvd/2026-10-30/31',
      '/movies/100/releases',
    ]);
    expect(req.headers['trakt-api-key'], kTraktClientId);
    expect(req.headers['trakt-api-version'], '2');
    expect(req.headers.containsKey('Authorization'), isFalse,
        reason: 'no viewer sign-in');
    final m = items.single;
    expect(m.id, 'tt10100', reason: 'IMDb ids: stream add-ons need them');
    expect(m.imdb, 'tt10100');
    expect(m.type, ArchiveType.movie);
    expect(m.name, 'Toy Story 5');
    expect(m.released, '2026-10-30', reason: 'the digital date: NEW tag');
    expect(m.year, '2026');
    expect(m.genres, ['Animation', 'Science Fiction']);
    expect(m.runtime, '104 min');
    expect(
        m.posterUrl, 'https://images.metahub.space/poster/medium/tt10100/img');
  });

  test('new films only, most watched first, IMDb id needed, 40 at most', () {
    final items = HubDigitalReleases.pick([
      entry('The Hobbit: An Unexpected Journey', 2012, '2026-11-02',
          votes: 90000),
      entry('Obsession', 2026, '2026-10-30', votes: 43043),
      entry('The Housemaid', 2025, '2026-11-05', votes: 27895),
      entry('Spider-Man: Brand New Day', 2026, '2026-11-13', votes: 44347),
      entry('No IMDb', 2026, '2026-11-13', votes: 50000, imdb: ''),
      // The same film twice in the window (two services) = once.
      entry('Obsession', 2026, '2026-11-20', votes: 43043),
      for (var i = 0; i < 50; i++)
        entry('Small $i', 2026, '2026-11-10', votes: i + 1),
    ], today);
    expect(items.take(3).map((m) => m.name),
        ['Spider-Man: Brand New Day', 'Obsession', 'The Housemaid']);
    expect(items.map((m) => m.name), isNot(contains('No IMDb')));
    expect(items.map((m) => m.name),
        isNot(contains('The Hobbit: An Unexpected Journey')),
        reason: 'a service adding an old film is not a new release');
    expect(items, hasLength(HubDigitalReleases.maxTitles));
  });

  test('shows: new seasons and new series, one card per show', () {
    Map<String, dynamic> premiere(String title, int season, String aired,
            {int votes = 100, String network = 'Netflix'}) =>
        {
          'first_aired': '${aired}T01:00:00.000Z',
          'episode': {'season': season, 'number': 1},
          'show': {
            'title': title,
            'year': 2026,
            'ids': {'imdb': 'tt${20000 + votes}'},
            'overview': 'About $title',
            'network': network,
            'genres': ['drama'],
            'votes': votes,
          },
        };
    final items = HubDigitalReleases.pickShows([
      premiere('The Body', 1, '2026-11-11', votes: 1817),
      premiere('The Rings of Power', 3, '2026-11-11',
          votes: 16884, network: 'Prime Video'),
      // Its second premiere in the window (another country) = one card.
      premiere('The Rings of Power', 3, '2026-11-12',
          votes: 16884, network: 'Prime Video'),
    ]);
    expect(items.map((m) => m.name), ['The Rings of Power', 'The Body']);
    expect(items.first.type, ArchiveType.series);
    expect(items.first.released, '2026-11-11');
    expect(items.first.logoUrl,
        'https://images.metahub.space/logo/medium/tt36884/img');
    final note = HubDigitalReleases.noteOf(items.first.id)!;
    expect(note.season, 3);
    expect(note.network, 'Prime Video');
    expect(HubDigitalReleases.noteOf(items.last.id)!.season, 1);
  });

  test('once a day', () async {
    final asked = <http.Request>[];
    final digital =
        service([entry('Runner', 2026, '2026-11-27')], asked: asked);
    await digital.fetch(ArchiveType.movie, now: today, country: 'CA');
    final first = asked.length;
    await digital.fetch(ArchiveType.movie,
        now: today.add(const Duration(hours: 5)), country: 'CA');
    expect(asked, hasLength(first));
    await digital.fetch(ArchiveType.movie,
        now: today.add(const Duration(days: 1)), country: 'CA');
    expect(asked.length, greaterThan(first));
  });

  // Owner, 2026-11-30: "spiderman brand new day is many months old. The
  // Odyssey too". Trakt's own release dates, read that day.
  test('only films whose FIRST digital release is new; best known first',
      () async {
    final asked = <http.Request>[];
    final digital = service([
      entry('Spider-Man: Brand New Day', 2026, '2026-11-13', votes: 44526),
      entry('The Odyssey', 2026, '2026-11-17', votes: 38869),
      entry('The Housemaid', 2025, '2026-11-05', votes: 27926),
      entry('Runner', 2026, '2026-11-17', votes: 4677),
    ], dvd: [
      entry('Coyote vs. Acme', 2026, '2026-11-09', votes: 8359),
    ], releases: {
      'Spider-Man: Brand New Day': [
        {
          'country': 'us',
          'release_type': 'theatrical',
          'release_date': '2026-07-31'
        },
        {
          'country': 'us',
          'release_type': 'digital',
          'release_date': '2026-10-06'
        },
      ],
      'The Odyssey': [
        {
          'country': 'us',
          'release_type': 'digital',
          'release_date': '2026-11-17'
        },
      ],
      'The Housemaid': [
        {
          'country': 'us',
          'release_type': 'digital',
          'release_date': '2026-02-03'
        },
        // A later digital entry (another service) changes nothing.
        {
          'country': 'us',
          'release_type': 'digital',
          'release_date': '2026-04-09'
        },
      ],
      'Runner': [
        // Canada's own date wins over the US one.
        {
          'country': 'us',
          'release_type': 'digital',
          'release_date': '2026-11-17'
        },
        {
          'country': 'ca',
          'release_type': 'digital',
          'release_date': '2026-11-24'
        },
      ],
    }, asked: asked);
    final items =
        await digital.fetch(ArchiveType.movie, now: today, country: 'CA');
    expect(
        items.map((m) => m.name), ['The Odyssey', 'Coyote vs. Acme', 'Runner'],
        reason: 'most watched first (owner: newest first showed "titles '
            'nobody knows"); Spider-Man and The Housemaid came out on '
            'digital long before');
    expect(items.last.released, '2026-11-24', reason: "Canada's own date");
    expect(HubDigitalReleases.noteOf(items.first.id)!.date, '2026-11-17');
    // In theatres in 2025: not even asked about.
    expect(asked.where((r) => r.url.path == '/movies/27926/releases'), isEmpty);
  });

  test('release dates unavailable: the calendar as it was', () async {
    final client = MockClient((req) async {
      if (req.url.path.contains('/releases')) return http.Response('', 503);
      if (req.url.path.contains('/dvd/')) return http.Response('[]', 200);
      return http.Response(
          jsonEncode([entry('Toy Story 5', 2026, '2026-10-30')]), 200);
    });
    final items = await HubDigitalReleases(client: client)
        .fetch(ArchiveType.movie, now: today, country: 'CA');
    expect(items.single.name, 'Toy Story 5');
  });

  test('a TMDB key: films from TMDB, first digital in the region', () async {
    final asked = <Uri>[];
    final client = MockClient((req) async {
      asked.add(req.url);
      if (req.url.path == '/3/discover/movie') {
        return http.Response(
            jsonEncode({
              'total_pages': 1,
              'results': [
                {'id': 1},
                {'id': 2},
                {'id': 3},
              ]
            }),
            200);
      }
      final id = req.url.pathSegments.last;
      Map<String, dynamic> film(
              String title, String imdb, List<Map<String, dynamic>> dates) =>
          {
            'id': int.parse(id),
            'title': title,
            'release_date': '2026-07-17',
            'overview': 'About $title',
            'runtime': 172,
            'genres': [
              {'id': 18, 'name': 'Drama'}
            ],
            'vote_count': 900,
            'external_ids': {'imdb_id': imdb},
            'release_dates': {'results': dates},
          };
      final body = switch (id) {
        '1' => film('The Odyssey', 'tt33764258', [
            {
              'iso_3166_1': 'CA',
              'release_dates': [
                {'type': 3, 'release_date': '2026-07-17T00:00:00.000Z'},
                {'type': 4, 'release_date': '2026-11-17T00:00:00.000Z'},
              ]
            }
          ]),
        // Digital in Canada since October: not new.
        '2' => film('Old one', 'tt100', [
            {
              'iso_3166_1': 'CA',
              'release_dates': [
                {'type': 4, 'release_date': '2026-10-06T00:00:00.000Z'},
                {'type': 4, 'release_date': '2026-11-13T00:00:00.000Z'},
              ]
            }
          ]),
        _ => film('No IMDb', '', []),
      };
      return http.Response(jsonEncode(body), 200);
    });
    final items = await HubDigitalReleases(client: client)
        .fetch(ArchiveType.movie, now: today, country: 'CA', tmdbKey: 'key');
    expect(items.map((m) => m.name), ['The Odyssey']);
    expect(items.single.id, 'tt33764258');
    expect(items.single.released, '2026-11-17');
    expect(items.single.genres, ['Drama']);
    final discover = asked.first;
    expect(discover.queryParameters['region'], 'CA');
    expect(discover.queryParameters['with_release_type'], '4');
    expect(discover.queryParameters['vote_count.gte'], '20');
    expect(discover.queryParameters['sort_by'], 'popularity.desc');
    expect(discover.queryParameters['release_date.gte'], '2026-10-30');
    expect(asked.any((u) => u.host == 'api.trakt.tv'), isFalse);
  });

  test('TMDB refusing the key: Trakt instead', () async {
    final client = MockClient((req) async {
      if (req.url.host == 'api.themoviedb.org') {
        return http.Response('{"status_code":7}', 401);
      }
      if (req.url.path.contains('/releases')) {
        return http.Response(
            jsonEncode([
              {
                'country': 'us',
                'release_type': 'digital',
                'release_date': '2026-11-20'
              }
            ]),
            200);
      }
      if (req.url.path.contains('/dvd/')) return http.Response('[]', 200);
      return http.Response(
          jsonEncode([entry('Runner', 2026, '2026-11-20')]), 200);
    });
    final items = await HubDigitalReleases(client: client)
        .fetch(ArchiveType.movie, now: today, country: 'CA', tmdbKey: 'bad');
    expect(items.single.name, 'Runner');
  });

  group('the Media Hub row', () {
    const streams = ArchiveSource(
        manifestUrl: 'https://streams.example/manifest.json',
        name: 'Streams',
        catalogProviderUrl: ArchiveCatalogProvider.baseUrl);
    const jellyfin = ArchiveSource(
      manifestUrl: 'https://jellyfin.example#fixture-user',
      name: 'My Jellyfin',
      server: MediaServerLogin(
          kind: MediaServerKind.jellyfin,
          userId: 'fixture-user',
          token: 'fixture-token',
          deviceId: 'fixture-device'),
      catalogs: [
        ArchiveCatalog(type: ArchiveType.movie, id: '1', name: 'Movies'),
      ],
    );

    late StorageService storage;
    late ArchiveService archive;

    Future<void> start(
        {bool streamSource = true,
        bool server = false,
        bool cinemeta = true,
        bool whatsNew = true}) async {
      SharedPreferences.setMockInitialValues({
        AppConstants.keyArchiveSources: jsonEncode([
          if (streamSource) streams.toJson(),
          if (server) jellyfin.toJson(),
        ]),
        AppConstants.keyArchiveCinemetaCatalog: cinemeta,
        if (!whatsNew) 'vesper_archive_whats_new': false,
      });
      storage = StorageService();
      await storage.init();
      await storage.setViewerProfiles([
        ViewerProfile.main(),
        ViewerProfile(
            id: 'kid',
            name: 'Kid',
            colorIndex: 1,
            isRestricted: true,
            createdAt: DateTime(2026)),
      ]);
      // The service asks with the real date here: digital in the last 30
      // days, in theatres at most 180 days before.
      String daysAgo(int days) => DateTime.now()
          .subtract(Duration(days: days))
          .toIso8601String()
          .substring(0, 10);
      archive = ArchiveService(storage,
          cache: _Cache(),
          digital: service([
            for (var i = 1; i <= 10; i++)
              entry('Film $i', DateTime.now().year, daysAgo(10),
                  votes: i, theatres: daysAgo(70))
          ], asked: []));
      addTearDown(archive.dispose);
    }

    test('no key needed: the first Movies row with a stream add-on', () async {
      await start();
      expect(archive.enabledSources.first.manifestUrl, HubDigitalReleases.url);
      await archive.refresh();
      final rows = archive.rows(ArchiveType.movie);
      expect(rows.first.title, "What's New");
      expect(rows.first.items, hasLength(10));
      expect(rows.first.items.first.name, 'Film 10',
          reason: 'same day: the most watched first');
      expect(rows.first.source.listOnly, isTrue,
          reason: 'Cinemeta pages, every stream add-on asked');
      expect(archive.rows(ArchiveType.series), isEmpty);
      expect(archive.sources.map((s) => s.manifestUrl),
          isNot(contains(HubDigitalReleases.url)),
          reason: 'never in the sources list, never saved');
    });

    test('no stream add-on, a kids profile or its switch off: no row',
        () async {
      await start(streamSource: false);
      expect(archive.enabledSources, isEmpty);
      await start(whatsNew: false);
      expect(archive.enabledSources.map((s) => s.manifestUrl),
          isNot(contains(HubDigitalReleases.url)));
      await start();
      await storage.setActiveViewerId('kid');
      expect(archive.enabledSources, isEmpty);
    });

    // di5cord20 (2026-12-02): AIOStreams + its own catalogs, Show Cinemeta
    // catalog off to avoid duplicate rows: What's New was gone with it.
    test('Cinemeta catalog off: What\'s New stays', () async {
      await start(cinemeta: false);
      expect(archive.enabledSources.first.manifestUrl, HubDigitalReleases.url);
      expect(archive.whatsNewSource?.manifestUrl, HubDigitalReleases.url);
    });

    test('its switch hides it and brings it back', () async {
      await start();
      expect(archive.whatsNewOn, isTrue);
      await archive.setWhatsNewOn(false);
      expect(archive.whatsNewSource, isNull);
      expect(storage.getHubWhatsNewRow(), isFalse);
      await archive.setWhatsNewOn(true);
      expect(archive.whatsNewSource?.manifestUrl, HubDigitalReleases.url);
    });

    // Owner, 2026-12-01: Apple TV / iPhone (App Store build: no add-ons)
    // show What's New when the viewer's own media server can play it.
    group('Apple TV / iPhone', () {
      setUp(() => debugAppStoreBuild = true);
      tearDown(() => debugAppStoreBuild = null);

      test('the own media server turns it on', () async {
        await start(streamSource: false, server: true);
        expect(archive.whatsNewSource?.manifestUrl, HubDigitalReleases.url);
        expect(archive.enabledSources.map((s) => s.manifestUrl),
            [HubDigitalReleases.url, jellyfin.manifestUrl]);
      });

      test('a stream add-on alone does not (hidden on Apple)', () async {
        await start();
        expect(archive.whatsNewSource, isNull);
        expect(archive.enabledSources, isEmpty);
      });

      test('a kids profile or its switch off: still no row', () async {
        await start(streamSource: false, server: true, whatsNew: false);
        expect(archive.whatsNewSource, isNull);
        await start(streamSource: false, server: true);
        await storage.setActiveViewerId('kid');
        expect(archive.whatsNewSource, isNull);
      });
    });

    test('hidden with Customize Media Hub like any row', () async {
      await start();
      await archive.refresh();
      final row = archive.rows(ArchiveType.movie).first;
      await archive.setRowFlag(row.key, 'hidden', true);
      expect(archive.rows(ArchiveType.movie).map((r) => r.title),
          isNot(contains("What's New")));
    });
  });

  // Owner, 2026-12-16: the slideshow showed the same titles for two weeks.
  group('the slideshow\'s pick', () {
    // [0] is the best known; the days of the 30 in a mixed order, so best
    // known and newest aren't the same titles.
    List<ArchiveMeta> row(int count) => [
          for (var i = 0; i < count; i++)
            ArchiveMeta(
              id: 'tt90${i.toString().padLeft(5, '0')}',
              type: ArchiveType.movie,
              name: 'Film $i',
              released:
                  '2026-11-${(1 + (i * 7) % 29).toString().padLeft(2, '0')}',
            ),
        ];
    List<String> slides(List<ArchiveMeta> items, DateTime day) => [
          for (final m in HubDigitalReleases.slidesOf(items, ArchiveType.movie,
              now: day))
            m.name
        ];
    final today = DateTime(2026, 12, 1, 9);

    test('the 10 newest of the 20 best known, never one outside them', () {
      final items = row(25);
      final top = items.take(20).toList()
        ..sort((a, b) => b.released!.compareTo(a.released!));
      final expected = [for (final m in top.take(10)) m.name];
      expect(slides(items, today), unorderedEquals(expected));
      // Not simply the 10 best known, the old pick.
      expect(expected,
          isNot(unorderedEquals([for (final m in items.take(10)) m.name])));
      for (var d = 0; d < 30; d++) {
        final picked = slides(items, today.add(Duration(days: d)));
        for (final name in picked) {
          expect(int.parse(name.split(' ').last), lessThan(20));
        }
      }
    });

    test('the same order all day, another the next', () {
      final items = row(25);
      final first = slides(items, today);
      expect(slides(items, DateTime(2026, 12, 1, 23, 59)), first);
      // The votes moving during the day don't reorder the slides.
      expect(
          slides(
              [...items.take(20).toList().reversed, ...items.skip(20)], today),
          first);
      final next = slides(items, today.add(const Duration(days: 1)));
      expect(next, isNot(first));
      expect(next, unorderedEquals(first));
      // Films and shows shuffle apart.
      expect([
        for (final m in HubDigitalReleases.slidesOf(items, ArchiveType.series,
            now: today))
          m.name
      ], isNot(first));
    });

    test('fewer than 10: all of them', () {
      final items = row(6);
      expect(slides(items, today),
          unorderedEquals([for (final m in items) m.name]));
      expect(slides(const [], today), isEmpty);
    });
  });
}
