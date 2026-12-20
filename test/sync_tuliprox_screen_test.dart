import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/settings/sync_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/cloud_transfer.dart';
import 'package:nox_iptv/services/parental_pin.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/widgets/tv_menu_tile.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_rows.dart';

const _home = SyncServer('https://tv.example.com/admin/api/v1/me/vesper-sync',
    tuliprox: true,
    base: 'https://tv.example.com/admin',
    user: 'viewer1',
    pass: 'x');

/// Settings > Sync with a Tuliprox that keeps the sync (3.3.215+).
class _Sync extends CloudSyncService {
  _Sync(super.storage);
  SyncStatus state = SyncStatus.off;
  SyncServer? where;
  SyncServerProblem? problem;
  List<SyncServer> homes = const [_home];
  final moves = <SyncServer?>[];
  int setups = 0;
  int max = 0;

  @override
  SyncStatus get status => state;
  @override
  SyncServer? get server => where;
  @override
  SyncServerProblem? get serverProblem => problem;
  @override
  SyncServerRefused? get serverRefusal =>
      problem == null ? null : SyncServerRefused(problem!);
  @override
  Future<List<SyncServer>> tuliproxHomes() async => homes;
  @override
  Future<void> setUp() async {
    setups++;
    state = SyncStatus.on;
    notifyListeners();
  }

  @override
  Future<void> moveTo(SyncServer? target) async {
    moves.add(target);
    where = target;
    notifyListeners();
  }

  @override
  Future<String?> recoveryCode() async => '0123-4567-89AB-CDEF-GHJK-MNPQ-RS';

  @override
  Future<CloudTransfer?> createLinkCode() async => CloudTransfer(
      '1234567890123456', DateTime.now().add(const Duration(minutes: 10)));

  @override
  Future<int> syncNow({bool pushLocal = true}) async => 0;

  @override
  Future<SyncDeviceSlots> devices() async => SyncDeviceSlots(max, [
        SyncDeviceSlot(id: 'a', seen: DateTime(2026, 12, 1), you: true),
        for (var n = 0; n < 5; n++)
          SyncDeviceSlot(id: 'd$n', seen: DateTime(2026, 11, 30)),
      ]);
}

void main() {
  Future<_Sync> pump(WidgetTester tester,
      {SyncStatus state = SyncStatus.off,
      SyncServer? where,
      List<SyncServer> homes = const [_home],
      SyncPage page = SyncPage.home}) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage)..isTelevision = true;
    await prefs.init();
    final sync = _Sync(storage)
      ..state = state
      ..where = where
      ..homes = homes;
    addTearDown(sync.dispose);
    addTearDown(prefs.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<CloudSyncService>.value(value: sync),
        ChangeNotifierProvider.value(value: prefs),
        Provider.value(value: ParentalPin(storage)),
      ],
      child: MaterialApp(theme: ThemeData.dark(), home: SyncScreen(page: page)),
    ));
    await tester.pumpAndSettle();
    return sync;
  }

  Future<void> tap(WidgetTester tester, String title) async {
    final target = syncRow(title).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('Set up sync asks where; the Tuliprox moves it there',
      (tester) async {
    final sync = await pump(tester);
    await tap(tester, 'Just me');
    expect(find.text('Where should the sync live?'), findsOneWidget);
    expect(find.textContaining('tv.example.com · no device limit'),
        findsOneWidget);
    await tap(tester, 'Your Tuliprox server');
    expect(sync.setups, 1);
    expect(sync.moves, [_home]);
  });

  testWidgets('Set up sync on VesperTV\'s server stays there', (tester) async {
    final sync = await pump(tester);
    await tap(tester, 'My household');
    await tap(tester, 'VesperTV\'s server');
    expect(sync.setups, 1);
    expect(sync.moves, isEmpty);
  });

  testWidgets('without a Tuliprox: no question, no move', (tester) async {
    final sync = await pump(tester, homes: const []);
    await tap(tester, 'Just me');
    expect(find.text('Where should the sync live?'), findsNothing);
    expect(sync.setups, 1);
    await tap(tester, 'Done');
    expect(find.text("Kept on VesperTV's server (up to 6 devices)."),
        findsWidgets);
    expect(find.textContaining('Move the sync'), findsNothing);
  });

  testWidgets('on our relay: Move to the Tuliprox, after a confirmation',
      (tester) async {
    final sync =
        await pump(tester, state: SyncStatus.on, page: SyncPage.advanced);
    expect(find.text('Kept on VesperTV\'s server (up to 6 devices).'),
        findsOneWidget);
    await tap(tester, 'Move the sync to your Tuliprox server');
    expect(
        find.textContaining('every playlist, Tuliprox or not'), findsOneWidget);
    await tap(tester, 'Move the sync to your Tuliprox server');
    expect(sync.moves, [_home]);
    expect(
        find.text('Kept on your Tuliprox server (tv.example.com), no device '
            'limit.'),
        findsOneWidget);
    expect(
        find.widgetWithText(
            TvMenuTile,
            'Move the sync back to VesperTV\'s '
            'server'),
        findsOneWidget);
  });

  testWidgets('the Tuliprox turned sync off: said, and the way back',
      (tester) async {
    final sync = await pump(tester,
        state: SyncStatus.on, where: _home, page: SyncPage.advanced);
    sync.problem = SyncServerProblem.off;
    sync.notifyListeners();
    await tester.pumpAndSettle();
    expect(find.textContaining('turned Vesper sync off for this playlist user'),
        findsOneWidget);
    await tap(tester, 'Move the sync back to VesperTV\'s server');
    await tap(tester, 'Move the sync back to VesperTV\'s server');
    expect(sync.moves, [null]);
  });

  testWidgets('Devices on a Tuliprox: no limit, no "of 0 places"',
      (tester) async {
    final sync = await pump(tester, state: SyncStatus.on, where: _home);
    sync.max = 0;
    await tester.tap(find.byKey(const ValueKey('sync-tab-devices')));
    await tester.pumpAndSettle();
    expect(
        find.text('6 devices on this sync. Your Tuliprox server has no device '
            'limit. A device unused for 30 days drops off on its own.'),
        findsOneWidget);
    expect(find.textContaining('of 0 places'), findsNothing);
  });
}
