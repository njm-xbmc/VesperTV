// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nox_iptv/models/archive_models.dart';
import 'package:nox_iptv/screens/title_link_open.dart';
import 'package:nox_iptv/services/title_link.dart';

TitleLink? _parse(String link) => TitleLink.parse(Uri.parse(link));

void main() {
  group('TitleLink.parse (Vesper Home, KC900/vesper-home#9)', () {
    test('the three documented shapes', () {
      final a = _parse('vespertv://title?type=movie&imdb=tt1234567')!;
      expect(a.type, ArchiveType.movie);
      expect(a.imdb, 'tt1234567');
      expect(a.tmdb, isNull);
      final b = _parse('vespertv://title?type=movie&tmdb=12345')!;
      expect(b.tmdb, '12345');
      expect(b.imdb, isNull);
      final c = _parse(
          'vespertv://title?type=series&imdb=tt1234567&tmdb=1399&season=2&episode=4')!;
      expect(c.type, ArchiveType.series);
      expect(
          (c.imdb, c.tmdb, c.season, c.episode), ('tt1234567', '1399', 2, 4));
      expect(c.describe(), 'series imdb tmdb S2E4');
    });

    test('type spellings, case and spaces', () {
      expect(
          _parse('vespertv://title?type=TV&tmdb=1')!.type, ArchiveType.series);
      expect(_parse('vespertv://title?type=show&tmdb=1')!.type,
          ArchiveType.series);
      expect(_parse('vespertv://title?type=Movie&imdb=TT0111161')!.imdb,
          'tt0111161');
    });

    test('nothing usable = null', () {
      expect(_parse('vespertv://title?type=movie'), isNull);
      expect(_parse('vespertv://title?imdb=tt1234567'), isNull);
      expect(_parse('vespertv://title?type=book&imdb=tt1234567'), isNull);
      expect(_parse('vespertv://title?type=movie&imdb=12345&tmdb=0'), isNull);
      expect(_parse('vespertv://play?type=movie&imdb=tt1234567'), isNull);
    });

    test('a movie never carries season / episode; bad numbers dropped', () {
      final m = _parse('vespertv://title?type=movie&imdb=tt1234567&season=2')!;
      expect(m.season, isNull);
      final s = _parse(
          'vespertv://title?type=series&imdb=tt1234567&season=x&episode=-1')!;
      expect((s.season, s.episode), (null, null));
    });
  });

  group('hubSourceFor', () {
    const stream = ArchiveSource(
        manifestUrl: 'https://a/manifest.json',
        name: 'Streams',
        catalogProviderUrl: 'https://cinemeta',
        catalogs: [
          ArchiveCatalog(id: 'top', type: ArchiveType.movie, name: 'Top')
        ]);
    const own = ArchiveSource(
        manifestUrl: 'https://b/manifest.json',
        name: 'Own',
        catalogs: [
          ArchiveCatalog(id: 'x', type: ArchiveType.movie, name: 'X')
        ]);

    test('a stream-only add-on is the page', () {
      expect(hubSourceFor(const [own, stream], ArchiveType.movie), stream);
    });

    test('a show link prefers the add-on that plays shows', () {
      const shows = ArchiveSource(
          manifestUrl: 'https://c/manifest.json',
          name: 'Shows',
          catalogProviderUrl: 'https://cinemeta',
          catalogs: [
            ArchiveCatalog(id: 'top', type: ArchiveType.series, name: 'Top')
          ]);
      expect(hubSourceFor(const [stream, shows], ArchiveType.series), shows);
      expect(hubSourceFor(const [stream, shows], ArchiveType.movie), stream);
    });

    test('nothing plays IMDb titles = no Media Hub path', () {
      expect(hubSourceFor(const [own], ArchiveType.movie), isNull);
      expect(hubSourceFor(const [], ArchiveType.series), isNull);
    });

    test('a source under Other is never used', () {
      const hidden = ArchiveSource(
          manifestUrl: 'https://a/manifest.json',
          name: 'Streams',
          catalogProviderUrl: 'https://cinemeta',
          otherChoice: true,
          catalogs: [
            ArchiveCatalog(id: 'top', type: ArchiveType.movie, name: 'Top')
          ]);
      expect(hubSourceFor(const [hidden], ArchiveType.movie), isNull);
    });
  });

  group('imdbOfTmdb', () {
    test("TMDB's external_ids", () async {
      Uri? asked;
      final client = MockClient((r) async {
        asked = r.url;
        return http.Response('{"imdb_id":"tt0944947","tvdb_id":121361}', 200);
      });
      final id = await imdbOfTmdb(
          _parse('vespertv://title?type=series&tmdb=1399')!, 'k',
          client: client);
      expect(id, 'tt0944947');
      expect(asked!.path, '/3/tv/1399/external_ids');
    });

    test('a refusal or no IMDb id = null', () async {
      final link = _parse('vespertv://title?type=movie&tmdb=1')!;
      expect(
          await imdbOfTmdb(link, 'k',
              client: MockClient((_) async => http.Response('{}', 401))),
          isNull);
      expect(
          await imdbOfTmdb(link, 'k',
              client: MockClient(
                  (_) async => http.Response('{"imdb_id":null}', 200))),
          isNull);
    });
  });

  group('Titles opened from other apps (TitleLinkOpens)', () {
    test('saved values; anything else asks', () {
      expect(TitleLinkOpens.of('hub'), TitleLinkOpens.hub);
      expect(TitleLinkOpens.of('playlists'), TitleLinkOpens.playlists);
      expect(TitleLinkOpens.of('ask'), TitleLinkOpens.ask);
      expect(TitleLinkOpens.of(null), TitleLinkOpens.ask);
      expect(TitleLinkOpens.of('Media Hub'), TitleLinkOpens.ask);
    });

    test('only one side has it: that one, whatever the setting', () {
      for (final opens in TitleLinkOpens.values) {
        expect(titleLinkPage(hub: true, playlists: false, opens: opens),
            TitleLinkPage.hub);
        expect(titleLinkPage(hub: false, playlists: true, opens: opens),
            TitleLinkPage.playlists);
        expect(titleLinkPage(hub: false, playlists: false, opens: opens),
            TitleLinkPage.none);
      }
    });

    test('both have it: the setting decides', () {
      expect(
          titleLinkPage(hub: true, playlists: true, opens: TitleLinkOpens.ask),
          TitleLinkPage.ask);
      expect(
          titleLinkPage(hub: true, playlists: true, opens: TitleLinkOpens.hub),
          TitleLinkPage.hub);
      expect(
          titleLinkPage(
              hub: true, playlists: true, opens: TitleLinkOpens.playlists),
          TitleLinkPage.playlists);
    });
  });

  group('askTitleLinkSide (both have it, Ask each time)', () {
    Future<Future<TitleLinkPage?>> open(WidgetTester tester,
        {String playlist = 'Dom'}) async {
      late BuildContext ctx;
      await tester.pumpWidget(MaterialApp(home: Builder(builder: (c) {
        ctx = c;
        return const Scaffold(body: Text('Guide'));
      })));
      final answer =
          askTitleLinkSide(ctx, title: 'The Matrix', playlistName: playlist);
      await tester.pumpAndSettle();
      return answer;
    }

    testWidgets('Media Hub first and focused; the playlist by its name',
        (tester) async {
      final answer = await open(tester);
      expect(find.text('The Matrix'), findsOneWidget);
      expect(find.text('Media Hub'), findsOneWidget);
      expect(find.text('Dom'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(await answer, TitleLinkPage.hub);
    });

    testWidgets('Down + OK = the playlist', (tester) async {
      final answer = await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(await answer, TitleLinkPage.playlists);
    });

    testWidgets('Back = nothing opens, the page stays', (tester) async {
      final answer = await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(await answer, isNull);
      expect(find.text('Guide'), findsOneWidget);
      expect(find.text('Media Hub'), findsNothing);
    });

    testWidgets('a playlist with no name: "Your playlists"', (tester) async {
      final answer = await open(tester, playlist: ' ');
      expect(find.text('Your playlists'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(await answer, isNull);
    });
  });
}
