import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Storage > Shorter TV guide (off by default): catch-up channels keep only
/// the usual 2 hours of past, like every other channel (dev-notes/storage.md).
void main() {
  sqfliteFfiInit();

  final now = DateTime.now().toUtc();
  String t(DateTime d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}${two(d.month)}${two(d.day)}'
        '${two(d.hour)}${two(d.minute)}${two(d.second)} +0000';
  }

  String prog(String ch, Duration startAgo, Duration length, String title) {
    final start = now.subtract(startAgo);
    return '<programme start="${t(start)}" stop="${t(start.add(length))}" '
        'channel="$ch"><title>$title</title></programme>';
  }

  String feed() {
    final b = StringBuffer('<?xml version="1.0"?><tv>');
    for (final ch in ['CU.us', 'plain.us']) {
      b
        ..write(prog(
            ch, const Duration(days: 9), const Duration(hours: 1), '$ch 9d'))
        ..write(prog(
            ch, const Duration(days: 2), const Duration(hours: 1), '$ch 2d'))
        ..write(prog(
            ch, const Duration(hours: 10), const Duration(hours: 1), '$ch 10h'))
        ..write(prog(ch, const Duration(minutes: 90), const Duration(hours: 1),
            '$ch 90m'))
        ..write(prog(ch, const Duration(minutes: 10), const Duration(hours: 1),
            '$ch now'));
    }
    b.write('</tv>');
    return b.toString();
  }

  late Database db;
  late EpgDatabase epgDb;

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await EpgDatabase.createSchema(db);
    epgDb = EpgDatabase(database: db);
  });

  tearDown(() => db.close());

  late StorageService storage;

  Future<EpgService> refreshed({bool short = false}) async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
    if (short) await storage.setStorageShortGuide(true);
    final service = EpgService(storage, database: epgDb)
      ..catchupDaysProvider = () => {'cu.us': 3};
    await http.runWithClient(
        () => service.refresh('http://epg/x.xml', knownChannelIds: const {}),
        () => MockClient((_) async => http.Response(feed(), 200)));
    return service;
  }

  Future<List<String>> stored(String id) async => [
        for (final r in (await epgDb.programmesFor([id], 0))[id] ?? const [])
          r.title
      ];

  test('off by default: a catch-up channel keeps its past', () async {
    final s = await refreshed();
    expect(storage.getStorageShortGuide(), isFalse);
    expect(await stored('cu.us'),
        ['CU.us 2d', 'CU.us 10h', 'CU.us 90m', 'CU.us now']);
    s.dispose();
  });

  test('turned on: the catch-up past goes at once', () async {
    final s = await refreshed();
    await storage.setStorageShortGuide(true);
    await s.shortGuideChanged();
    expect(await stored('cu.us'), ['CU.us 90m', 'CU.us now']);
    expect(await stored('plain.us'), ['plain.us 90m', 'plain.us now']);
    s.dispose();
  });

  test('on: a guide update keeps no catch-up past', () async {
    final s = await refreshed(short: true);
    expect(await stored('cu.us'), ['CU.us 90m', 'CU.us now']);
    s.dispose();
  });
}
