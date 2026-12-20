import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/perf_diagnostics.dart';
import 'package:nox_iptv/services/user_activity.dart';
import 'package:nox_iptv/services/programme_search.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/title_search.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Search's programmes (Discord suggestion "Program search": "The ability to
/// search for programs when doing a search like on Tivimate"): the guide's
/// titles folded and matched like channel names, then those titles' airings
/// on now or to come.
/// A guide whose title reads wait for [gate], as behind a big update.
class _SlowGuide extends EpgDatabase {
  _SlowGuide(Database db) : super(database: db);

  Completer<void>? gate;
  int asked = 0;

  @override
  Future<List<String>> titlesMatching(
      List<String> patterns, int fromMs, int toMs,
      {int limit = 1000}) async {
    asked++;
    await gate?.future;
    return super.titlesMatching(patterns, fromMs, toMs, limit: limit);
  }

  @override
  Future<List<String>> titlesFromList(
      List<String> terms, String compact, int fromMs,
      {int limit = 1000}) async {
    asked++;
    await gate?.future;
    return super.titlesFromList(terms, compact, fromMs, limit: limit);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('matching the guide\'s titles', () {
    final titles = prepareProgrammeTitles([
      'Hockey Tonight',
      'NHL Hockey Night',
      'Hockey Night in Canada',
      'Télématin',
      'НОВИНИ',
      'Le Journal',
    ]);

    test('every word, best first: starting with them, together, apart', () {
      expect(rankProgrammeTitles(TitleSearch('hockey night'), titles), [
        'Hockey Night in Canada',
        'NHL Hockey Night',
        // Both words are in it ("to-night"), as in channel search.
        'Hockey Tonight',
      ]);
      expect(rankProgrammeTitles(TitleSearch('hockey night'), titles, max: 1),
          ['Hockey Night in Canada']);
      expect(rankProgrammeTitles(TitleSearch('cricket'), titles), isEmpty);
    });

    test('case and accents folded, any script', () {
      expect(
          rankProgrammeTitles(TitleSearch('TELEMATIN'), titles), ['Télématin']);
      expect(rankProgrammeTitles(TitleSearch('новини'), titles), ['НОВИНИ']);
    });

    // 2026-12-08: asked as the viewer types, a LIKE sieve in the database.
    test('LIKE patterns: the longest word, accents loose, 3 letters on', () {
      List<String> of(String q) => programmeSievePatterns(TitleSearch(q));
      expect(of('ho'), isEmpty);
      expect(of('   '), isEmpty);
      expect(of('hockey night'), ['%h__k__%']);
      expect(of('TELEMATIN'), ['%t_l_m_t__%']);
      // Too few plain letters for LIKE: each letter's forms (GLOB).
      expect(of('ete').single, startsWith('*[e'));
      expect(of('eau').single, contains('É'));
      // Not ASCII: LIKE only ignores ASCII case, so the cases come too.
      expect(of('новини'), ['%новини%', '%НОВИНИ%', '%Новини%']);
    });

    test('on now: from its start to its end', () {
      final now = DateTime(2026, 12, 6, 21);
      EpgProgram at(int startMin, int stopMin) => EpgProgram(
          channelId: 'c',
          title: 't',
          start: now.add(Duration(minutes: startMin)),
          stop: now.add(Duration(minutes: stopMin)));
      expect(programmeOnNow(at(-30, 30), now), isTrue);
      expect(programmeOnNow(at(0, 30), now), isTrue);
      expect(programmeOnNow(at(-30, 0), now), isFalse, reason: 'just ended');
      expect(programmeOnNow(at(1, 30), now), isFalse, reason: 'to come');
    });
  });

  group('on a real guide', () {
    late Database db;
    late EpgService epg;
    late EpgDatabase titleList;

    setUp(() async {
      sqfliteFfiInit();
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      await EpgDatabase.createSchema(db);
      final guide = EpgDatabase(database: db);
      final now = DateTime.now();
      int at(Duration d) => now.add(d).millisecondsSinceEpoch;
      EpgRow row(String ch, Duration start, Duration length, String title) => (
            channelId: ch,
            startMs: at(start),
            stopMs: at(start + length),
            title: title,
            image: null, description: null,
          );
      const hour = Duration(hours: 1), day = Duration(days: 1);
      final run = guide.startSync('g');
      await guide.syncBatch(run, [
        // Over: never listed.
        row('tsn.ca', -hour * 3, hour * 2, 'Hockey Night in Canada'),
        // On now.
        row('tsn.ca', -const Duration(minutes: 30), hour * 2,
            'Hockey Night in Canada'),
        // Tomorrow.
        row('cbc.ca', day, hour * 2, 'Hockey Night in Canada'),
        // Past the week searched.
        row('cbc.ca', day * 9, hour * 2, 'Hockey Night in Canada'),
        // In 3 days: past the 48 h searched by default (LOG-XDMFCK).
        row('tsn.ca', day * 3, hour * 2, 'Coupe Grey'),
        row('tv5.fr', hour * 2, hour, 'Télématin'),
        row('tsn.ca', hour * 3, hour, 'SportsCentre'),
      ]);
      await guide.finishSync(run);
      // What the end of a guide update does.
      await guide.rebuildTitleList();
      titleList = guide;
      epg = EpgService(storage, database: guide);
    });

    tearDown(() => db.close());

    test('the airings on now and this week, soonest first', () async {
      final found = await epg.searchProgrammes('hockey night');
      expect([for (final p in found) '${p.channelId} ${p.title}'],
          ['tsn.ca Hockey Night in Canada', 'cbc.ca Hockey Night in Canada']);
      expect(programmeOnNow(found.first, DateTime.now()), isTrue);

      final tele = await epg.searchProgrammes('TELEMATIN');
      expect(tele.single.channelId, 'tv5.fr');
      expect(await epg.searchProgrammes('cricket'), isEmpty);
      expect(await epg.searchProgrammes('   '), isEmpty);
    });

    // The owner's guide is Quebec French; typed without accents on a TV.
    test('accents, ligatures and a word written apart are found', () async {
      final t = DateTime.now().millisecondsSinceEpoch + 3600000;
      var i = 0;
      for (final title in [
        'École en fête',
        "L'été indien",
        'Génies en herbe',
        'Idée géniale',
        'Mon cœur',
        'Spider-Man',
      ]) {
        await db.insert('programme', {
          'channel_id': 'accents',
          'start': t + i,
          'stop': t + 60000 + i++,
          'title': title,
          'source_url': 'u',
          'gen': 0,
        });
      }
      // An update remakes the title list at its end.
      await titleList.rebuildTitleList();
      Future<List<String>> of(String q) async =>
          [for (final p in await epg.searchProgrammes(q)) p.title];
      expect(await of('ecole'), ['École en fête']);
      expect(await of('ÉTÉ'), contains("L'été indien"));
      expect(await of('genies'), ['Génies en herbe']);
      expect(await of('idee'), ['Idée géniale']);
      expect(await of('coeur'), ['Mon cœur']);
      expect(await of('cœur'), ['Mon cœur']);
      expect(await of('spiderman'), ['Spider-Man']);
      expect(await of('spider man'), ['Spider-Man']);
    });

    // LOG-XDMFCK: a first search 40 s after a launch built it (9.6 s) on top
    // of the launch's work. The search answers without it; the timer builds.
    test('a guide from before: searched without the index, built by the timer',
        () async {
      await db.execute('DROP INDEX idx_programme_stop_start_title');
      await db.execute(
          'CREATE INDEX idx_programme_stop_start ON programme(stop, start)');
      final fresh =
          EpgService(StorageService(), database: EpgDatabase(database: db));
      final found = await fresh.searchProgrammes('hockey night');
      expect(found, hasLength(2));
      Future<List<Object?>> indexes() async => [
            for (final r in await db.rawQuery(
                "SELECT name FROM sqlite_master WHERE type = 'index'"))
              r['name']
          ];
      expect(await indexes(), isNot(contains('idx_programme_stop_start_title')),
          reason: 'a search builds nothing');
      await EpgDatabase(database: db).buildSearchIndex();
      final names = [
        for (final r in await db
            .rawQuery("SELECT name FROM sqlite_master WHERE type = 'index'"))
          r['name']
      ];
      expect(names, contains('idx_programme_stop_start_title'));
      expect(names, isNot(contains('idx_programme_stop_start')));
    });

    test('the timed build waits while the launch work runs', () async {
      await db.execute('DROP INDEX idx_programme_stop_start_title');
      final fresh =
          EpgService(StorageService(), database: EpgDatabase(database: db));
      Future<bool> built() async =>
          (await db.rawQuery("SELECT 1 FROM sqlite_master WHERE name = "
                  "'idx_programme_stop_start_title'"))
              .isNotEmpty;
      final launch = Completer<void>();
      final job = PerfDiagnostics.task('preload', () => launch.future);
      fresh.buildSearchIndexWhenIdle();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(await built(), isFalse, reason: 'a launch job runs');
      launch.complete();
      await job;
      fresh.buildSearchIndexWhenIdle();
      for (var i = 0; i < 20 && !await built(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(await built(), isTrue);
    });

    // LOG-EV8DPH: built while the owner used Search, the title index held
    // guide reads 10.8 s.
    test('the one-time build waits for the remote to rest', () async {
      await db.execute('DROP INDEX idx_programme_stop_start_title');
      final fresh =
          EpgService(StorageService(), database: EpgDatabase(database: db));
      Future<bool> built() async =>
          (await db.rawQuery("SELECT 1 FROM sqlite_master WHERE name = "
                  "'idx_programme_stop_start_title'"))
              .isNotEmpty;
      UserActivity.debugNote(DateTime.now());
      fresh.buildSearchIndexWhenIdle();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(await built(), isFalse, reason: 'a key a moment ago');
      UserActivity.debugNote(DateTime.now().subtract(UserActivity.buildQuiet));
      fresh.buildSearchIndexWhenIdle();
      for (var i = 0; i < 20 && !await built(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(await built(), isTrue);
      UserActivity.debugNote(null);
    });

    test('a remote that never rests holds the build half an hour at most', () {
      UserActivity.note();
      expect(UserActivity.holdBuild(0), isTrue);
      expect(UserActivity.holdBuild(UserActivity.maxBuildWaits), isFalse);
      UserActivity.debugNote(null);
      expect(UserActivity.holdBuild(0), isFalse);
    });

    // LOG-EV8DPH: before its title list, each search sieved 6-7.6 s.
    test('Android without the title list yet: nothing, at once', () async {
      await db.delete('title_list');
      final fresh =
          EpgService(StorageService(), database: EpgDatabase(database: db));
      EpgService.sieveWithoutTitleList = false;
      addTearDown(() => EpgService.sieveWithoutTitleList = true);
      expect(await fresh.searchProgrammes('hockey night'), isEmpty);
    });

    test('while a guide update writes, nothing is asked: the last answer',
        () async {
      final before = await epg.searchProgrammes('hockey night');
      expect(before, hasLength(2));
      epg.isLoading = true;
      expect(await epg.searchProgrammes('hockey night'), hasLength(2),
          reason: 'the same words: the last answer');
      expect(await epg.searchProgrammes('sportscentre'), isEmpty,
          reason: 'other words: none, no wait');
      epg.isLoading = false;
      expect(await epg.searchProgrammes('sportscentre'), hasLength(1));
    });

    test('during an update, a separate read connection still answers',
        () async {
      final slow = _SlowGuide(db)..debugReadsApart = true;
      final beside = EpgService(StorageService(), database: slow)
        ..updateSearchWait = const Duration(milliseconds: 200)
        ..isLoading = true;
      expect(await beside.searchProgrammes('hockey night'), hasLength(2));

      // Too slow: the last answer for those words, or none.
      final gate = slow.gate = Completer<void>();
      expect(await beside.searchProgrammes('hockey night'), hasLength(2));
      expect(await beside.searchProgrammes('sportscentre'), isEmpty);
      final asked = slow.asked;
      expect(await beside.searchProgrammes('sportscentre'), isEmpty);
      expect(slow.asked, asked, reason: 'one at a time');

      gate.complete();
      slow.gate = null;
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(await beside.searchProgrammes('sportscentre'), hasLength(1));
    });

    // LOG-63BD76 (owner's work Fire Stick): one keystroke's sieve over the
    // window's programmes took 26 s. The title list is all a keystroke reads.
    test('title list: the week ahead, accents', () async {
      expect(titleList.titleListReady, isTrue);
      expect(await epg.searchProgrammes('coupe grey'), hasLength(1));
      expect(
          (await epg.searchProgrammes('TELEMATIN')).single.channelId, 'tv5.fr');
      // Over: never listed.
      expect(
          await titleList.titlesFromList(
              ['hockey'], 'hockey', DateTime.now().millisecondsSinceEpoch),
          ['Hockey Night in Canada']);
    });

    test('no title list yet: the sieve, 48 hours at most', () async {
      await db.delete('title_list');
      final fresh =
          EpgService(StorageService(), database: EpgDatabase(database: db));
      expect(await fresh.searchProgrammes('hockey night'), hasLength(2));
      expect(
          await fresh.searchProgrammes('coupe grey',
              ahead: const Duration(days: 7)),
          isEmpty,
          reason: 'in 3 days: past the 48 hours of the sieve');
    });

    test('a later update: new titles in, gone ones out, stops read again',
        () async {
      final t = DateTime.now().millisecondsSinceEpoch;
      await db
          .delete('programme', where: 'title = ?', whereArgs: ['Télématin']);
      await db.insert('programme', {
        'channel_id': 'new.ca',
        'start': t + 3600000,
        'stop': t + 7200000,
        'title': 'Brand New Show',
        'source_url': 'u',
        'gen': 0,
      });
      final later = t + 30 * Duration.millisecondsPerDay;
      await db.insert('programme', {
        'channel_id': 'tsn.ca',
        'start': later - 3600000,
        'stop': later,
        'title': 'SportsCentre',
        'source_url': 'u',
        'gen': 0,
      });
      await titleList.rebuildTitleList();
      final list = {
        for (final r in await db
            .rawQuery('SELECT title, joined, last_stop FROM title_list'))
          r['title']: r
      };
      expect(list.keys, contains('Brand New Show'));
      expect(list['Brand New Show']!['joined'], 'brandnewshow');
      expect(list.keys, isNot(contains('Télématin')));
      expect(list['SportsCentre']!['last_stop'], later);
      expect(
          (await epg.searchProgrammes('brand new')).single.channelId, 'new.ca');
    });

    test('the title list keeps a title until its last airing ends', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final rows = await db.rawQuery(
          "SELECT last_stop FROM title_list WHERE title = 'Télématin'");
      expect(rows.single['last_stop'] as int, greaterThan(now));
      expect(
          await titleList.titlesFromList(['telematin'], 'telematin',
              now + 10 * Duration.millisecondsPerHour),
          isEmpty,
          reason: 'its only airing ended by then');
    });

    test('limit: the soonest airings first', () async {
      final found =
          await epg.searchProgrammes('hockey night', limit: 1, maxTitles: 5);
      expect(found.single.channelId, 'tsn.ca');
    });
  });
}
