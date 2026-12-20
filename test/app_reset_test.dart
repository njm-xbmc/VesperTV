// Settings > Help > Reset VesperTV (2026-12-18): the erase on temp folders,
// leaving the sync (offline still resets) and who may open the page.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:nox_iptv/screens/settings/reset_app_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/app_reset.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/parental_pin.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/widgets/top_notice_overlay.dart';
import 'package:nox_iptv/widgets/tv_menu_tile.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Sync extends CloudSyncService {
  _Sync(super.storage);
  bool offline = false;
  bool hang = false;
  final removed = <String>[];

  @override
  SyncStatus get status => SyncStatus.on;

  @override
  Future<SyncDeviceSlots> devices() async {
    if (offline) throw const SocketException('offline');
    if (hang) await Future<void>.delayed(const Duration(days: 1));
    return SyncDeviceSlots(4, [
      SyncDeviceSlot(id: 'other', seen: DateTime(2026, 12)),
      SyncDeviceSlot(id: 'mine', seen: DateTime(2026, 12), you: true),
    ]);
  }

  @override
  Future<void> removeDevice(String slot) async => removed.add(slot);
}

class _Viewers extends ViewerProfileService {
  _Viewers(super.storage, super.playlists, super.playback);
  bool kids = false;
  @override
  bool get isActiveRestricted => kids;
}

void main() {
  late Directory root;
  late Directory support, documents, caches;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('vesper_reset_');
    support = await Directory(p.join(root.path, 'Support')).create();
    documents = await Directory(p.join(root.path, 'Documents')).create();
    caches = await Directory(p.join(root.path, 'Cache')).create();
    for (final f in [
      'shared_preferences.json',
      'vesper_epg.db',
      'vesper_epg.db-wal',
      'cloud_sync.json',
      'vespertv_log.txt',
    ]) {
      await File(p.join(support.path, f)).writeAsString('x');
    }
    await Directory(p.join(support.path, 'profiles')).create();
    await File(p.join(support.path, 'profiles', 'main.jpg')).writeAsString('x');
    await File(p.join(caches.path, 'poster.jpg')).writeAsString('x');
    for (final f in [
      'nox_catalog.db',
      'nox_catalog.db-wal',
      'nox_catalog.db-shm',
      'vesper_archive.db',
      'my letter.docx',
    ]) {
      await File(p.join(documents.path, f)).writeAsString('x');
    }
    await Directory(p.join(documents.path, 'VesperTV')).create();
    await File(p.join(documents.path, 'VesperTV', 'backup.json'))
        .writeAsString('{}');
  });

  tearDown(() async {
    try {
      await root.delete(recursive: true);
    } catch (_) {}
  });

  ResetPlaces places() => ResetPlaces(
      support: support, documents: documents, trees: [support, caches]);

  Future<bool> exists(String rel) async =>
      await FileSystemEntity.type(p.join(root.path, rel)) !=
      FileSystemEntityType.notFound;

  group('erase at launch', () {
    test('no marker: nothing goes', () async {
      expect(await AppReset.wipeIfMarked(places: places()), isNull);
      expect(await exists('Support/shared_preferences.json'), isTrue);
      expect(await exists('Documents/nox_catalog.db'), isTrue);
    });

    test('marker: the app data goes, backups and other files stay', () async {
      await AppReset.markForNextLaunch(support: support);
      final report = await AppReset.wipeIfMarked(places: places());
      expect(report, isNotNull);
      expect(report!.failed, isEmpty);
      for (final gone in [
        'Support/shared_preferences.json',
        'Support/vesper_epg.db',
        'Support/vesper_epg.db-wal',
        'Support/profiles',
        'Support/${AppReset.markerName}',
        'Cache/poster.jpg',
        'Documents/nox_catalog.db',
        'Documents/nox_catalog.db-wal',
        'Documents/nox_catalog.db-shm',
        'Documents/vesper_archive.db',
      ]) {
        expect(await exists(gone), isFalse, reason: gone);
      }
      expect(await exists('Documents/VesperTV/backup.json'), isTrue);
      expect(await exists('Documents/my letter.docx'), isTrue);
      // The next launch erases nothing more.
      expect(await AppReset.wipeIfMarked(places: places()), isNull);
    });

    test('missing folders and files are fine', () async {
      await documents.delete(recursive: true);
      await caches.delete(recursive: true);
      await AppReset.markForNextLaunch(support: support);
      final report = await AppReset.wipeIfMarked(places: places());
      expect(report!.failed, isEmpty);
      expect(await exists('Support/shared_preferences.json'), isFalse);
    });

    test('a file held open stays, the rest goes, the marker goes, no full path',
        () async {
      await AppReset.markForNextLaunch(support: support);
      final held = await File(p.join(support.path, 'vesper_epg.db'))
          .open(mode: FileMode.append);
      addTearDown(held.close);
      final report = await AppReset.wipe(places(),
          attempts: 2, retryWait: const Duration(milliseconds: 10));
      expect(await exists('Support/shared_preferences.json'), isFalse);
      expect(await exists('Support/${AppReset.markerName}'), isFalse);
      expect(await exists('Documents/nox_catalog.db'), isFalse);
      if (Platform.isWindows) {
        // Only Windows refuses to delete an open file.
        expect(report.failed, ['Support/vesper_epg.db']);
        expect(report.failed.join(), isNot(contains(root.path)));
      } else {
        expect(report.failed, isEmpty);
      }
    }, skip: !Platform.isWindows && !Platform.isLinux && !Platform.isMacOS);

    test('Apple TV: Caches swept around Documents (backups stay)', () async {
      // Support and Documents live inside Caches there.
      final tvCaches = await Directory(p.join(root.path, 'TvCaches')).create();
      final tvSupport =
          await Directory(p.join(tvCaches.path, 'Support')).create();
      final tvDocs =
          await Directory(p.join(tvCaches.path, 'Documents')).create();
      await File(p.join(tvSupport.path, 'vesper_prefs.json'))
          .writeAsString('x');
      await File(p.join(tvCaches.path, 'images.db')).writeAsString('x');
      await File(p.join(tvDocs.path, 'nox_catalog.db')).writeAsString('x');
      await Directory(p.join(tvDocs.path, 'VesperTV')).create();
      await File(p.join(tvDocs.path, 'VesperTV', 'b.json')).writeAsString('x');
      await AppReset.markForNextLaunch(support: tvSupport);
      await AppReset.wipeIfMarked(
          places: ResetPlaces(
              support: tvSupport, documents: tvDocs, trees: [tvCaches]));
      expect(await exists('TvCaches/Support'), isFalse);
      expect(await exists('TvCaches/images.db'), isFalse);
      expect(await exists('TvCaches/Documents/nox_catalog.db'), isFalse);
      expect(await exists('TvCaches/Documents/VesperTV/b.json'), isTrue);
    });
  });

  group('leaving the sync', () {
    late StorageService storage;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
    });

    test('removes this device\'s own place', () async {
      final sync = _Sync(storage);
      expect(await AppReset.leaveSync(sync), isTrue);
      expect(sync.removed, ['mine']);
    });

    test('offline: the reset still goes on', () async {
      final sync = _Sync(storage)..offline = true;
      var erased = false;
      await AppReset.start(sync: sync, platform: () async => erased = true);
      expect(erased, isTrue);
      expect(sync.removed, isEmpty);
    });

    test('a relay that never answers is given up on', () async {
      final sync = _Sync(storage)..hang = true;
      expect(
          await AppReset.leaveSync(sync,
              timeout: const Duration(milliseconds: 50)),
          isFalse);
    });

    test('switch off: the sync is left alone', () async {
      final sync = _Sync(storage);
      var erased = false;
      await AppReset.start(
          sync: sync, leaveTheSync: false, platform: () async => erased = true);
      expect(erased, isTrue);
      expect(sync.removed, isEmpty);
    });
  });

  group('who may open it', () {
    test('rules', () {
      expect(resetBlock(kids: true, assisting: false), ResetBlock.kids);
      expect(resetBlock(kids: false, assisting: true), ResetBlock.assisting);
      expect(resetBlock(kids: false, assisting: false), isNull);
    });

    late StorageService storage;
    late _Viewers viewers;
    late ParentalPin pin;

    Future<void> pump(WidgetTester tester, {bool assisting = false}) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      L10n.code = 'en';
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
      final prefs = AppPreferences(storage)..isTelevision = true;
      await prefs.init();
      final playlists = PlaylistManager(storage, CatalogDatabase());
      viewers =
          _Viewers(storage, playlists, PlaybackService(storage, playlists));
      pin = ParentalPin(storage);
      TopNotice.current.value = null;
      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider.value(value: storage),
          ChangeNotifierProvider.value(value: prefs),
          ChangeNotifierProvider<ViewerProfileService>.value(value: viewers),
          Provider<ParentalPin>.value(value: pin),
        ],
        child: MaterialApp(
          theme: ThemeData.dark(),
          home: Builder(
              builder: (context) => Scaffold(
                  body: TextButton(
                      onPressed: () =>
                          openAppReset(context, assisting: assisting),
                      child: const Text('open')))),
        ),
      ));
      await tester.pumpAndSettle();
    }

    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('a kids profile: refused', (tester) async {
      await pump(tester);
      viewers.kids = true;
      await open(tester);
      expect(find.byType(ResetAppScreen), findsNothing);
      expect(TopNotice.current.value?.text,
          "Reset VesperTV isn't available on a Kids profile.");
    });

    testWidgets('Remote assistance hosting: refused', (tester) async {
      await pump(tester, assisting: true);
      await open(tester);
      expect(find.byType(ResetAppScreen), findsNothing);
      expect(TopNotice.current.value?.text,
          'Reset VesperTV is off while someone helps you through Remote assistance.');
    });

    testWidgets('a household PIN: asked first', (tester) async {
      await pump(tester);
      await pin.setPin('1234');
      await open(tester);
      expect(find.text('Enter PIN'), findsOneWidget);
      expect(find.byType(ResetAppScreen), findsNothing);
      for (final d in [1, 2, 3, 4]) {
        await tester.sendKeyEvent(
            LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + d));
      }
      await tester.pumpAndSettle();
      expect(find.byType(ResetAppScreen), findsOneWidget);
      expect(find.text('What goes'), findsOneWidget);
      expect(find.text('What stays'), findsOneWidget);
    });

    testWidgets('no PIN: the page, with the backup first', (tester) async {
      await pump(tester);
      await open(tester);
      expect(find.byType(ResetAppScreen), findsOneWidget);
      expect(find.widgetWithText(TvMenuTile, 'Make a backup first'),
          findsOneWidget);
      expect(find.widgetWithText(TvMenuTile, 'Erase and start fresh'),
          findsOneWidget);
    });

    testWidgets('confirm: Cancel focused, Erase deaf for 1.2 s',
        (tester) async {
      await pump(tester);
      bool? answer;
      final ctx = tester.element(find.text('open'));
      // ignore: unawaited_futures
      confirmErase(ctx).then((v) => answer = v);
      await tester.pumpAndSettle();
      final cancel = find.byKey(const ValueKey('reset-cancel'));
      expect(Focus.of(tester.element(cancel)).hasFocus, isTrue);
      await tester.tap(find.byKey(const ValueKey('reset-confirm')));
      await tester.pump();
      expect(answer, isNull);
      expect(find.text('Erase everything on this device?'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.tap(find.byKey(const ValueKey('reset-confirm')));
      await tester.pumpAndSettle();
      expect(answer, isTrue);
    });

    testWidgets('confirm: Cancel says no', (tester) async {
      await pump(tester);
      bool? answer;
      // ignore: unawaited_futures
      confirmErase(tester.element(find.text('open'))).then((v) => answer = v);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('reset-cancel')));
      await tester.pumpAndSettle();
      expect(answer, isFalse);
    });
  });
}
