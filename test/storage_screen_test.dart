import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/settings/storage_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/app_storage.dart';
import 'package:nox_iptv/services/db_maintenance.dart';
import 'package:nox_iptv/services/device_memory_service.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings > Backup & devices > Storage on a 1080p TV box (960 x 540): the
/// remote reaches every button and switch with Down, each shows whole, the
/// buttons do their job (Free space asks first), the switches start off.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const mb = 1024 * 1024;
  StorageReport report({int free = 20000 * mb, int idle = 47 * mb}) =>
      StorageReport(
        parts: {
          StoragePart.catalog: 512 * mb,
          StoragePart.guide: 146 * mb,
          StoragePart.pictures: 180 * mb,
          StoragePart.channelLists: 65 * mb,
          StoragePart.other: 120 * mb,
        },
        freeStorage: free,
        catalog: const DbFileStats(
            fileBytes: 512 * mb,
            walBytes: 0,
            pages: 131072,
            freePages: 0,
            pageSize: 4096,
            autoVacuum: 1),
        guide: const DbFileStats(
            fileBytes: 146 * mb,
            walBytes: 0,
            pages: 37376,
            freePages: 0,
            pageSize: 4096,
            autoVacuum: 1),
        idleRows: idle == 0 ? 0 : 99171,
        idleBytes: idle,
        guidePastBytes: 30 * mb,
      );

  late StorageService storage;
  final calls = <String>[];

  Future<void> pump(WidgetTester tester, {StorageReport? r}) async {
    DeviceTypeService.television = true;
    addTearDown(() => DeviceTypeService.television = false);
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
    calls.clear();
    final prefs = AppPreferences(storage);
    await prefs.init();
    prefs.isTelevision = true;
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        ChangeNotifierProvider<AppPreferences>.value(value: prefs),
      ],
      child: MaterialApp(
        theme: ThemeData.dark(),
        home: StorageScreen(
          measure: () async => r ?? report(),
          clearPictures: () async => calls.add('clear'),
          freePlaylists: () async => calls.add('free'),
          compact: ({bool force = true}) async {
            calls.add('compact');
            return (12 * mb, [CompactOutcome.done, CompactOutcome.done]);
          },
          smallPicturesChanged: () async => calls.add('small'),
          shortGuideChanged: () async => calls.add('short'),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  const titles = [
    'Clear posters & pictures',
    'Free space from turned-off playlists',
    'Compact the databases now',
    'Smaller picture cache (about 60 MB)',
    'Compact automatically when idle',
    'Shorter TV guide',
  ];

  /// The row whose control has the remote.
  String focusedText(WidgetTester tester) =>
      titles.firstWhere((t) => Focus.of(tester.element(find.text(t))).hasFocus,
          orElse: () => 'nothing');

  testWidgets('the remote reaches every row with Down, each shown whole',
      (tester) async {
    await pump(tester);
    expect(find.text('VesperTV uses 1.0 GB. Free on this device: 19.5 GB.'),
        findsOneWidget);
    expect(find.text('Movies & shows catalog: 512 MB'), findsOneWidget);
    final screen = tester.getRect(find.byType(Scaffold).first);
    final seen = <String>[focusedText(tester)];
    for (var i = 0; i < 5; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      seen.add(focusedText(tester));
      final focused = FocusManager.instance.primaryFocus!.rect;
      expect(focused.top >= screen.top - 0.5, isTrue, reason: seen.last);
      expect(focused.bottom <= screen.bottom + 0.5, isTrue, reason: seen.last);
    }
    expect(seen, titles);
    // No low-space line with plenty of room.
    expect(
        find.text('This device is low on space. The options below can help.'),
        findsNothing);
  });

  testWidgets('the buttons: clear, free (asked first), compact',
      (tester) async {
    await pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(calls, ['clear']);
    expect(find.text('Posters & pictures cleared.'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Free space from turned-off playlists?'), findsOneWidget);
    expect(calls, ['clear'], reason: 'nothing deleted before the answer');
    await tester.tap(find.text('Free space'));
    await tester.pumpAndSettle();
    expect(calls, ['clear', 'free']);

    await tester.ensureVisible(find.text('Compact the databases now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compact the databases now'));
    await tester.pumpAndSettle();
    expect(calls, ['clear', 'free', 'compact']);
    expect(find.text('12 MB saved.'), findsOneWidget);
  });

  testWidgets('the switches start off and save on this device', (tester) async {
    await pump(tester);
    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switches.map((s) => s.value), [false, false, false]);
    await tester
        .ensureVisible(find.text('Smaller picture cache (about 60 MB)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Smaller picture cache (about 60 MB)'));
    await tester.pumpAndSettle();
    expect(storage.getStorageSmallPictures(), isTrue);
    expect(calls, contains('small'));
    await tester.ensureVisible(find.text('Compact automatically when idle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compact automatically when idle'));
    await tester.pumpAndSettle();
    expect(storage.getStorageAutoCompact(), isTrue);
    await tester.ensureVisible(find.text('Shorter TV guide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shorter TV guide'));
    await tester.pumpAndSettle();
    expect(storage.getStorageShortGuide(), isTrue);
    expect(calls, contains('short'));
  });

  testWidgets('low on space: the page says so; no catalog to free',
      (tester) async {
    await pump(tester, r: report(free: 900 * mb, idle: 0));
    expect(
        find.text('This device is low on space. The options below can help.'),
        findsOneWidget);
    expect(find.text('No turned-off playlist keeps a catalog here.'),
        findsOneWidget);
    await tester.tap(find.text('Free space from turned-off playlists'));
    await tester.pumpAndSettle();
    expect(find.text('Free space from turned-off playlists?'), findsNothing);
    expect(calls, isEmpty);
  });
}
