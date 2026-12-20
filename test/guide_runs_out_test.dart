// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/services/content_updates.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/guide_runs_out.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Owner's Homatics (2026-12-11, "Back to this again"): the provider's guide
/// held ~10 h of programmes, the interval was 12 h, and from ~08:00 a
/// thousand channels said "No program data available". A guide that runs
/// out before the next scheduled update now updates before it does, in the
/// app, at launch and with the app closed.
void main() {
  sqfliteFfiInit();

  const hour = Duration(hours: 1);

  group('GuideRunsOut.measure', () {
    final now = DateTime(2026, 12, 10, 21, 30);
    int at(Duration d) => now.add(d).millisecondsSinceEpoch;

    test('the guide whose channels run out first, by a quarter of them', () {
      final m = GuideRunsOut.measure([
        for (var i = 0; i < 8; i++)
          (source: 'http://short.example/x.php', stop: at(hour * (10 + i))),
        for (var i = 0; i < 4; i++)
          (source: 'https://long.example/g.xml', stop: at(hour * (150 + i))),
      ], now)!;
      expect(m.host, 'short.example');
      expect(m.channels, 8);
      // 8 channels ending at 10..17 h: the 3rd (index 2) = 12 h.
      expect(m.endsAt, now.add(hour * 12));
    });

    test('channels already empty at the update are left out', () {
      final m = GuideRunsOut.measure([
        (source: 'http://a.example/x', stop: at(const Duration(minutes: 10))),
        (source: 'http://a.example/x', stop: at(-hour)),
        (source: 'http://a.example/x', stop: at(hour * 20)),
      ], now)!;
      expect(m.channels, 1);
      expect(m.endsAt, now.add(hour * 20));
      expect(
          GuideRunsOut.measure(
              [(source: 'http://a.example/x', stop: at(-hour))], now),
          isNull);
    });

    test('at a launch, measured from the update: a run-out guide counts', () {
      final m = GuideRunsOut.measure([
        for (var i = 0; i < 4; i++)
          (source: 'http://a.example/x', stop: at(-hour * (i + 1))),
      ], now, since: now.subtract(hour * 12))!;
      expect(m.endsAt.isBefore(now), isTrue);
    });

    test('early only before the scheduled update, an hour apart at most', () {
      final m = GuideRunsOut(
          endsAt: now.add(hour * 10), host: 'a', channels: 10, measuredAt: now);
      expect(m.earlyDue(scheduled: now.add(hour * 24), lastStart: now),
          now.add(hour * 9));
      expect(m.earlyDue(scheduled: now.add(hour * 8), lastStart: now), isNull);
      final soon = GuideRunsOut(
          endsAt: now.add(const Duration(minutes: 20)),
          host: 'a',
          channels: 10,
          measuredAt: now);
      expect(soon.earlyDue(scheduled: now.add(hour * 24), lastStart: now),
          now.add(hour));
      // An early update for this end was made: not again.
      expect(m.tried().earlyDue(scheduled: now.add(hour * 24)), isNull);
    });

    test('survives a save', () {
      final m = GuideRunsOut(
              endsAt: now.add(hour * 10),
              host: 'a.example',
              channels: 1027,
              measuredAt: now)
          .tried();
      final back = GuideRunsOut.fromJson(m.toJson())!;
      expect(back.endsAt, m.endsAt);
      expect(back.host, 'a.example');
      expect(back.channels, 1027);
      expect(back.triedEnd, m.endsAt);
      expect(GuideRunsOut.fromJson('nope'), isNull);
    });
  });

  group('EpgService', () {
    late Database db;
    late EpgDatabase epgDb;
    const url = 'http://provider.example/xmltv.php?username=u&password=p';
    final sources = <EpgSource>[(url: url, knownChannelIds: const {})];

    setUp(() async {
      db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      await EpgDatabase.createSchema(db);
      epgDb = EpgDatabase(database: db);
    });

    tearDown(() => db.close());

    Future<StorageService> storage(
        [Map<String, Object> prefs = const {}]) async {
      SharedPreferences.setMockInitialValues(prefs);
      final s = StorageService();
      await s.init();
      return s;
    }

    String t(DateTime d) {
      d = d.toUtc();
      String two(int v) => v.toString().padLeft(2, '0');
      return '${d.year}${two(d.month)}${two(d.day)}'
          '${two(d.hour)}${two(d.minute)}${two(d.second)} +0000';
    }

    /// [channels] channels, hourly programmes from an hour ago to
    /// [horizon] ahead.
    String feed(Duration horizon, {int channels = 4}) {
      final now = DateTime.now();
      final top = DateTime(now.year, now.month, now.day, now.hour);
      final b = StringBuffer('<?xml version="1.0"?><tv>');
      for (var c = 0; c < channels; c++) {
        for (var s = top.subtract(hour);
            s.isBefore(now.add(horizon));
            s = s.add(hour)) {
          b.write('<programme start="${t(s)}" stop="${t(s.add(hour))}" '
              'channel="ch$c"><title>p</title></programme>');
        }
      }
      b.write('</tv>');
      return b.toString();
    }

    test('a 10 h guide with a 24 h interval updates before it runs out',
        () async {
      final s = await storage();
      final service = EpgService(s, database: epgDb)
        ..startAutoRefresh(24 * 60, () => sources)
        ..stopAutoRefresh();
      var requests = 0;
      await http.runWithClient(() async {
        await service.refreshAll();
        expect(requests, 1);
        final ends = service.runsOut!;
        expect(ends.host, 'provider.example');
        expect(ends.endsAt.difference(DateTime.now()).inHours,
            inInclusiveRange(9, 10));
        // Saved for the closed-app job too.
        expect(GuideRunsOut.fromJson(s.getEpgRunsOut())!.endsAt, ends.endsAt);
        final due = service.runsOutDue()!;
        expect(due, ends.endsAt.subtract(GuideRunsOut.lead));
        expect(due.isBefore(service.lastUpdated!.add(hour * 24)), isTrue);
        // Not yet.
        expect(await service.runsOutTick(), isFalse);
        expect(requests, 1);
        // An hour before it runs out: updated early.
        expect(await service.runsOutTick(now: due), isTrue);
        expect(requests, 2);
        // The provider still sends 10 h (the same end): no update every
        // hour after that, the interval takes over.
        expect(service.runsOutDue(), isNull);
        // The interval's own tick right after says so too.
        expect(
            await service.autoRefreshTick(
                now: DateTime.now().add(const Duration(minutes: 70))),
            isFalse);
        expect(requests, 2);
      },
          () => MockClient((r) async {
                requests++;
                return http.Response(feed(const Duration(hours: 10)), 200);
              }));
    });

    test(
        'the auto tick right after an update still updates a guide '
        'running out', () async {
      final s = await storage();
      final service = EpgService(s, database: epgDb)
        ..startAutoRefresh(12 * 60, () => sources)
        ..stopAutoRefresh();
      var requests = 0;
      await http.runWithClient(() async {
        await service.refreshAll();
        final due = service.runsOutDue()!;
        // Normally skipped (the guide updated < 9 h ago).
        expect(await service.autoRefreshTick(now: due), isTrue);
        expect(requests, 2);
      },
          () => MockClient((r) async {
                requests++;
                return http.Response(feed(const Duration(hours: 4)), 200);
              }));
    });

    test('launch: a guide that ran out since the last update updates now',
        () async {
      final now = DateTime.now();
      final updated = now.subtract(hour * 11);
      final s = await storage({
        AppConstants.keyEpgLastUpdated: updated.toIso8601String(),
      });
      await s.setRefreshInterval(24 * 60);
      // Stored 11 h ago: ~10 h of programmes, now all ended.
      await epgDb.insertBatch([
        for (var c = 0; c < 4; c++)
          for (var h = 0; h < 10 - c % 2; h++)
            (
              channelId: 'ch$c',
              startMs: updated.add(hour * h).millisecondsSinceEpoch,
              stopMs: updated.add(hour * (h + 1)).millisecondsSinceEpoch,
              title: 'p',
              image: null, description: null,
            ),
      ], url, 1);
      final service = EpgService(s, database: epgDb);
      await service.init();
      service
        ..startAutoRefresh(24 * 60, () => sources)
        ..stopAutoRefresh();
      // Interval alone: 13 h to go.
      expect(service.runsOutDue(), isNull);
      await service.debugMeasureRunsOut(since: service.lastUpdated);
      expect(service.runsOut!.endsAt.isBefore(now), isTrue);
      final due = service.runsOutDue()!;
      expect(due.isAfter(DateTime.now()), isFalse);
      var requests = 0;
      await http.runWithClient(() async {
        expect(await service.runsOutTick(), isTrue);
      },
          () => MockClient((r) async {
                requests++;
                return http.Response(feed(const Duration(hours: 10)), 200);
              }));
      expect(requests, 1);
    });

    test('launch with a measure saved: due at once', () async {
      final now = DateTime.now();
      final s = await storage({
        AppConstants.keyEpgLastUpdated:
            now.subtract(hour * 11).toIso8601String(),
        AppConstants.keyEpgRunsOut: GuideRunsOut(
                endsAt: now.subtract(hour),
                host: 'provider.example',
                channels: 1027,
                measuredAt: now.subtract(hour * 11))
            .toJson(),
      });
      final service = EpgService(s, database: epgDb);
      await service.init();
      service
        ..startAutoRefresh(24 * 60, () => sources)
        ..stopAutoRefresh();
      expect(service.runsOutDue()!.isAfter(now), isFalse);
    });
  });

  group('closed app (ContentDue)', () {
    final now = DateTime(2026, 12, 10, 21, 34);

    Future<StorageService> withGuide(int intervalMinutes) async {
      SharedPreferences.setMockInitialValues({});
      final s = StorageService();
      await s.init();
      await s.setPlaylists([
        PlaylistProfile(
            id: 'a',
            name: 'a',
            mode: 'm3u',
            epgUrl: 'http://x/epg.xml',
            sortOrder: 0,
            createdAt: DateTime(2026)),
      ]);
      await s.setRefreshInterval(intervalMinutes);
      await s.setEpgLastUpdated(now);
      return s;
    }

    test('the guide gets the early window (a quarter, 3 h at least apart)',
        () async {
      final s = await withGuide(12 * 60);
      // 12 h less 3 h early.
      expect(ContentDue.guide(s), now.add(hour * 9));
      final every3 = await withGuide(180);
      expect(ContentDue.guide(every3), now.add(hour * 3));
    });

    test('a guide running out before that is due before it runs out', () async {
      final s = await withGuide(12 * 60);
      await s.setEpgRunsOut(GuideRunsOut(
              endsAt: now.add(hour * 8),
              host: 'provider.example',
              channels: 1027,
              measuredAt: now)
          .toJson());
      expect(ContentDue.guide(s), now.add(hour * 7));
      expect(ContentDue.guideDue(s, now.add(hour * 7)), isTrue);
      // Never sooner than 3 h after the last update.
      await s.setEpgRunsOut(GuideRunsOut(
              endsAt: now.add(hour),
              host: 'provider.example',
              channels: 1027,
              measuredAt: now)
          .toJson());
      expect(ContentDue.guide(s), now.add(hour * 3));
    });
  });
}
