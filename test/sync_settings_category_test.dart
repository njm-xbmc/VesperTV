// Settings > Sync (box 1348, owner: "Left being the settings tab and right
// the new layout"): the Sync page itself is the right pane. Highlighting
// Sync shows it, Right goes in (the tabs, or Just me with sync off), Left
// from its left edge goes back to the categories. A phone opens the page at
// once. No rows in between.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/settings/settings_menu_screen.dart';
import 'package:nox_iptv/screens/settings/sync_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/services/parental_pin.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/widgets/glass_filter_chip.dart';
import 'package:nox_iptv/widgets/setting_row.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_rows.dart';

class _Sync extends CloudSyncService {
  _Sync(super.storage);
  SyncStatus state = SyncStatus.off;
  String? slot;
  DateTime? last;
  int syncs = 0;

  @override
  SyncStatus get status => state;
  @override
  String? get ownSlot => slot;
  @override
  DateTime? get lastSync => last;
  @override
  Future<void> stop() async {
    state = SyncStatus.off;
    notifyListeners();
  }

  @override
  Future<SyncDeviceSlots> devices() async => SyncDeviceSlots(4, [
        SyncDeviceSlot(id: slot ?? 'a', seen: DateTime.now(), you: true),
      ]);

  @override
  Future<int> syncNow({bool pushLocal = true}) async {
    syncs++;
    notifyListeners();
    return 0;
  }
}

const _question = 'Who uses VesperTV on this device?';
const _haveCode = 'I have a code from another device';

void main() {
  Future<_Sync> pump(WidgetTester tester,
      {SyncStatus state = SyncStatus.off,
      String? slot,
      bool profiles = false,
      Size size = const Size(1920, 1080)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    final sync = _Sync(storage)
      ..state = state
      ..slot = slot
      ..last = DateTime.now().subtract(const Duration(minutes: 2));
    addTearDown(sync.dispose);
    final playlist = PlaylistManager(storage, CatalogDatabase());
    final viewers = ViewerProfileService(
        storage, playlist, PlaybackService(storage, playlist));
    await tester.pumpWidget(MultiProvider(
      providers: [
        if (profiles) ChangeNotifierProvider.value(value: viewers),
        Provider.value(value: storage),
        ChangeNotifierProvider.value(value: prefs),
        ChangeNotifierProvider<CloudSyncService>.value(value: sync),
        Provider.value(value: ParentalPin(storage)),
      ],
      child: MaterialApp(
          theme: ThemeData.dark(), home: const SettingsMenuScreen()),
    ));
    await tester.pumpAndSettle();
    return sync;
  }

  Finder row(String title) => find.widgetWithText(SettingRow, title);

  /// A Settings row of the old Sync list: a row outside the Sync page.
  int oldRows(String title) =>
      row(title).evaluate().length -
      find
          .descendant(of: find.byType(SyncScreen), matching: row(title))
          .evaluate()
          .length;
  Finder tile(String title) => syncRow(title);

  Future<void> key(WidgetTester tester, LogicalKeyboardKey k) async {
    await tester.sendKeyEvent(k);
    await tester.pumpAndSettle();
  }

  FocusNode railNode(WidgetTester tester, String title) =>
      tester.widget<SettingRow>(row(title).first).focusNode!;

  /// The remote resting on Sync in the categories: its pane shows.
  Future<void> highlightSync(WidgetTester tester) async {
    railNode(tester, 'Sync').requestFocus();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
  }

  bool tabFocused(WidgetTester tester, String name) => tester
      .widget<GlassFilterChip>(find.byKey(ValueKey('sync-tab-$name')))
      .focusNode
      .hasPrimaryFocus;

  testWidgets('off: highlighting Sync shows the page, Right = Just me',
      (tester) async {
    await pump(tester);
    await highlightSync(tester);
    // The page itself: the question and its answers, no tabs, no old rows.
    expect(find.byType(SyncScreen), findsOneWidget);
    expect(find.text(_question), findsOneWidget);
    expect(tile('Just me'), findsOneWidget);
    expect(tile(_haveCode), findsOneWidget);
    expect(find.byType(GlassFilterChip), findsNothing);
    expect(oldRows(_question), 0);
    expect(oldRows(_haveCode), 0);
    // Still on the categories: the page didn't take the remote.
    expect(railNode(tester, 'Sync').hasFocus, isTrue);
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(syncRowNode(tester, 'Just me').hasFocus, isTrue);
    // Left from the page's left edge: back to Sync in the categories.
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect(railNode(tester, 'Sync').hasFocus, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('on: the tabs in the pane; Right = Overview, Left = back',
      (tester) async {
    final sync = await pump(tester, state: SyncStatus.on, slot: 'a');
    await highlightSync(tester);
    expect(find.text('In sync · 2 min ago'), findsWidgets);
    for (final t in ['overview', 'devices', 'advanced']) {
      expect(find.byKey(ValueKey('sync-tab-$t')), findsOneWidget, reason: t);
    }
    // No Profiles tab without profiles; no old rows.
    expect(find.byKey(const ValueKey('sync-tab-profiles')), findsNothing);
    for (final old in ['In sync · 2 min ago', 'Add a device', 'Devices']) {
      expect(oldRows(old), 0, reason: old);
    }
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(tabFocused(tester, 'overview'), isTrue);
    // Right walks the tabs, Left back to Overview, Left again = categories.
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(tabFocused(tester, 'devices'), isTrue);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect(tabFocused(tester, 'overview'), isTrue);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect(railNode(tester, 'Sync').hasFocus, isTrue);
    // Into a card: Sync now; Left there = the categories too.
    await key(tester, LogicalKeyboardKey.arrowRight);
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(syncRowNode(tester, 'Sync now').hasFocus, isTrue);
    await key(tester, LogicalKeyboardKey.enter);
    expect(sync.syncs, 1);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect(railNode(tester, 'Sync').hasFocus, isTrue);
    expect(tester.takeException(), isNull);
  });

  // CLAUDE.md §10: what replaces the focused control leaves a focus target.
  testWidgets('Advanced > Stop syncing: the pane shows the first question',
      (tester) async {
    await pump(tester, state: SyncStatus.on, slot: 'a');
    await highlightSync(tester);
    await key(tester, LogicalKeyboardKey.arrowRight);
    await key(tester, LogicalKeyboardKey.arrowRight);
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(tabFocused(tester, 'advanced'), isTrue);
    final stop = tile('Stop syncing on this device');
    await tester.tap(stop);
    await tester.pumpAndSettle();
    expect(syncRowNode(tester, 'Cancel').hasFocus, isTrue);
    await tester.tap(stop.last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sync-tab-advanced')), findsNothing);
    expect(find.text(_question), findsOneWidget);
    expect(syncRowNode(tester, 'Just me').hasFocus, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('on, with profiles: a Profiles tab', (tester) async {
    await pump(tester, state: SyncStatus.on, slot: 'a', profiles: true);
    await highlightSync(tester);
    expect(find.byKey(const ValueKey('sync-tab-profiles')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a phone: Settings > Sync opens the page at once',
      (tester) async {
    await pump(tester,
        state: SyncStatus.on, slot: 'a', size: const Size(390, 844));
    await tester.tap(row('Sync').first);
    await tester.pumpAndSettle();
    expect(find.byType(SyncScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('sync-tab-overview')), findsOneWidget);
    expect(find.byType(SettingsCategoryScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Backup & devices no longer has a Sync row', (tester) async {
    await pump(tester);
    await tester.tap(row('Backup & devices'));
    await tester.pumpAndSettle();
    expect(row('Transfer to another device'), findsOneWidget);
    expect(
        find.text('Keep your setup and watch progress together across devices'),
        findsNothing);
  });

  testWidgets('Settings search still finds sync', (tester) async {
    await pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'sync');
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('search-sync')), findsOneWidget);
    expect(find.byKey(const ValueKey('search-sync_join')), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  // A sync search result opens the page on its own tab.
  testWidgets('search: Devices lands on the Devices tab', (tester) async {
    await pump(tester, state: SyncStatus.on, slot: 'a');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byType(TextField), 'Remove one you no longer use');
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    final result = find.byKey(const ValueKey('search-sync_devices'));
    expect(result, findsOneWidget);
    await tester.ensureVisible(result);
    await tester.tap(result);
    await tester.pumpAndSettle();
    final chip = tester.widget<GlassFilterChip>(
        find.byKey(const ValueKey('sync-tab-devices')).last);
    expect(chip.selected, isTrue);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
