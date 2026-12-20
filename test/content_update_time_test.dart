import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/playlist_profile.dart';
import 'package:nox_iptv/services/content_update_time.dart';
import 'package:nox_iptv/services/content_updates.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/time_format.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Playlist Manager > Update content at a set time: one household time
/// (synced), each device its own minutes after it, a run that updates
/// everything due or not, and the box in use waits like the hourly job.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StorageService storage;

  PlaylistProfile playlist(String id,
          {String mode = 'xtream', String? m3uUrl, String? epg}) =>
      PlaylistProfile(
          id: id,
          name: id,
          mode: mode,
          m3uUrl: m3uUrl,
          epgUrl: epg,
          sortOrder: 0,
          syncFrequencyHours: 72,
          createdAt: DateTime(2026));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
  });

  group('normalize', () {
    test('times in the ways people say them', () {
      expect(ContentUpdateTime.normalize('04:30'), '04:30');
      expect(ContentUpdateTime.normalize('4:30'), '04:30');
      expect(ContentUpdateTime.normalize('4:30 am'), '04:30');
      expect(ContentUpdateTime.normalize('4:30 PM'), '16:30');
      expect(ContentUpdateTime.normalize('12:15 am'), '00:15');
      expect(ContentUpdateTime.normalize('16h30'), '16:30');
      expect(ContentUpdateTime.normalize('430'), '04:30');
      expect(ContentUpdateTime.normalize('5'), '05:00');
    });

    test('off, and what is not a time', () {
      expect(ContentUpdateTime.normalize('off'), isNull);
      expect(ContentUpdateTime.normalize(''), isNull);
      expect(ContentUpdateTime.normalize(null), isNull);
      expect(() => ContentUpdateTime.normalize('25:00'), throwsFormatException);
      expect(
          () => ContentUpdateTime.normalize('13:00 pm'), throwsFormatException);
      expect(() => ContentUpdateTime.normalize('soon'), throwsFormatException);
    });
  });

  group('nextRun', () {
    test('today while it is still ahead, else tomorrow', () {
      expect(ContentUpdateTime.nextRun('04:30', 0, DateTime(2026, 12, 17, 1)),
          DateTime(2026, 12, 17, 4, 30));
      expect(
          ContentUpdateTime.nextRun('04:30', 0, DateTime(2026, 12, 17, 4, 30)),
          DateTime(2026, 12, 18, 4, 30));
    });

    test('this device\'s minutes are added', () {
      expect(
          ContentUpdateTime.nextRun('04:30', 7, DateTime(2026, 12, 17, 4, 32)),
          DateTime(2026, 12, 17, 4, 37));
    });

    test('an offset past midnight is today\'s run', () {
      expect(
          ContentUpdateTime.nextRun('23:58', 10, DateTime(2026, 12, 17, 0, 2)),
          DateTime(2026, 12, 17, 0, 8));
    });

    test('a DST change keeps the wall time', () {
      // North America: 2027-03-14 springs forward, 2026-11-01 falls back.
      for (final now in [
        DateTime(2027, 3, 13, 12),
        DateTime(2026, 10, 31, 12)
      ]) {
        final next = ContentUpdateTime.nextRun('04:30', 0, now);
        final tomorrow = DateTime(now.year, now.month, now.day + 1);
        expect((next.month, next.day, next.hour, next.minute),
            (tomorrow.month, tomorrow.day, 4, 30));
      }
    });
  });

  test('the offset is picked once, kept, 0 to 10', () async {
    final first = await ContentUpdateTime.offsetOf(storage, random: Random(3));
    expect(first, inInclusiveRange(0, ContentUpdateTime.maxOffset));
    for (var i = 0; i < 5; i++) {
      expect(
          await ContentUpdateTime.offsetOf(storage, random: Random(i)), first);
    }
  });

  test('the time is synced, the device\'s minutes are not', () async {
    await storage.setContentUpdateTime('04:30');
    await ContentUpdateTime.offsetOf(storage);
    final sync = storage.exportForSync();
    expect(sync.keys, contains(AppConstants.keyContentUpdateTime));
    expect(sync.keys, isNot(contains(AppConstants.keyContentTimeOffset)));
    expect(storage.exportForBackup().keys,
        isNot(contains(AppConstants.keyContentTimeOffset)));
    expect(
        StorageService.isLiveSyncKey(AppConstants.keyContentUpdateTime), isTrue,
        reason: 'a pulled time re-arms the alarm without a restart');
  });

  test('labels follow the clock setting; the picker keeps a custom time', () {
    final was = TimeFormat.use24h;
    addTearDown(() => TimeFormat.use24h = was);
    TimeFormat.use24h = true;
    expect(ContentUpdateTime.label('16:30'), '16:30');
    TimeFormat.use24h = false;
    expect(ContentUpdateTime.label('16:30'), '4:30 PM');
    expect(ContentUpdateTime.choices().length, 96);
    expect(ContentUpdateTime.choices(current: '04:37'), contains('04:37'));
  });

  group('a set-time run', () {
    Future<void> twoPlaylists() async {
      await storage.setPlaylists([
        playlist('x', epg: 'http://x/epg.xml'),
        playlist('m', mode: 'm3u', m3uUrl: 'http://x/list.m3u'),
      ]);
      await storage.setM3uEntries('m', 100);
      final now = DateTime.now();
      // Everything fresh: the hourly job has nothing to do.
      await storage.setLastFullSyncAt('x', now);
      await storage.setLastFullSyncAt('m', now);
      await storage.setEpgLastUpdated(now);
    }

    test('updates everything, due or not', () async {
      await twoPlaylists();
      var guide = 0, normal = 0, all = 0;
      final hourly = await ContentUpdates.runInApp(
        storage: storage,
        refreshGuide: () async => ++guide > 0,
        syncPlaylists: (_) async => (++normal, 0),
        syncAllPlaylists: (_) async => (++all, 0),
      );
      expect(hourly.result, 'nothing_due');
      final set = await ContentUpdates.runInApp(
        storage: storage,
        refreshGuide: () async => ++guide > 0,
        syncPlaylists: (_) async => (++normal, 0),
        syncAllPlaylists: (_) async {
          all++;
          return (2, 2);
        },
        setTime: true,
      );
      expect(set.result, 'ok');
      expect(set.guide, 'updated');
      expect((set.synced, set.due), (2, 2));
      expect((guide, normal, all), (1, 0, 1));
    });

    test('the box in use: nothing runs, the native side tries again', () async {
      await twoPlaylists();
      var ran = false;
      final out = await ContentUpdates.runInApp(
        storage: storage,
        refreshGuide: () async => ran = true,
        syncPlaylists: (_) async => (0, 0),
        syncAllPlaylists: (_) async {
          ran = true;
          return (0, 0);
        },
        onScreen: true,
        setTime: true,
        inUse: () => 'player',
      );
      expect(out.result, 'busy(in_use)');
      expect(ran, isFalse);
    });

    test('a file playlist is never part of it', () async {
      await storage.setPlaylists([
        playlist('f', mode: 'm3u', m3uUrl: 'file:///x/list.m3u'),
      ]);
      final out = await ContentUpdates.runInApp(
        storage: storage,
        refreshGuide: () async => true,
        syncPlaylists: (_) async => (0, 0),
        syncAllPlaylists: (_) async => (0, 0),
        setTime: true,
      );
      expect(out.result, 'nothing_due');
    });

    test('two runs arriving together go one after the other', () async {
      await twoPlaylists();
      final order = <String>[];
      Future<(int, int)> slow(String name) async {
        order.add('$name start');
        await Future<void>.delayed(const Duration(milliseconds: 30));
        order.add('$name end');
        return (2, 2);
      }

      await Future.wait([
        ContentUpdates.runInApp(
            storage: storage,
            refreshGuide: () async => true,
            syncPlaylists: (_) async => (0, 0),
            syncAllPlaylists: (_) => slow('a'),
            setTime: true),
        ContentUpdates.runInApp(
            storage: storage,
            refreshGuide: () async => true,
            syncPlaylists: (_) async => (0, 0),
            syncAllPlaylists: (_) => slow('b'),
            setTime: true),
      ]);
      expect(order, ['a start', 'a end', 'b start', 'b end']);
    });
  });
}
