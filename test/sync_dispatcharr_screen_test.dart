import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/settings/sync_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/parental_pin.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/widgets/tv_menu_tile.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_rows.dart';

final _disp = SyncServer.dispatcharrAt('https://disp.example.com:9191',
    apiKey: 'key-1', user: 'nox');

/// Settings > Sync with Settings > Dispatcharr signed in.
class _Sync extends CloudSyncService {
  _Sync(super.storage);
  SyncStatus state = SyncStatus.on;
  SyncServer? where;
  SyncServer? home = _disp;
  SyncServerRefused? refusal;
  ({SyncServer from, SyncServerRefused why})? back;
  final moves = <SyncServer?>[];

  /// What the next [moveTo] throws.
  SyncServerRefused? refuseMove;

  @override
  SyncStatus get status => state;
  @override
  SyncServer? get server => where;
  @override
  SyncServerRefused? get serverRefusal => refusal;
  @override
  SyncServerProblem? get serverProblem => refusal?.problem;
  @override
  ({SyncServer from, SyncServerRefused why})? get movedBack => back;
  @override
  SyncServer? dispatcharrHome() => home;
  @override
  Future<List<SyncServer>> tuliproxHomes() async => const [];

  @override
  Future<void> moveTo(SyncServer? target) async {
    final refused = refuseMove;
    if (refused != null) throw refused;
    moves.add(target);
    where = target;
    notifyListeners();
  }

  @override
  Future<int> syncNow({bool pushLocal = true}) async => 0;

  @override
  Future<SyncDeviceSlots> devices() async => SyncDeviceSlots(0, [
        SyncDeviceSlot(id: 'a', seen: DateTime(2026, 12, 2), you: true),
        SyncDeviceSlot(id: 'b', seen: DateTime(2026, 12, 1)),
      ]);
}

void main() {
  Future<_Sync> pump(WidgetTester tester,
      {SyncServer? where, SyncPage page = SyncPage.advanced}) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage)..isTelevision = true;
    await prefs.init();
    final sync = _Sync(storage)..where = where;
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

  const move = 'Move the sync to your Dispatcharr server';

  testWidgets('signed in to Dispatcharr: Move there, after a confirmation',
      (tester) async {
    final sync = await pump(tester);
    await tap(tester, move);
    expect(find.textContaining('128 KB unless its admin raised it'),
        findsOneWidget);
    await tap(tester, move);
    expect(sync.moves, [_disp]);
    expect(
        find.text('Kept on your Dispatcharr server (disp.example.com), no '
            'device limit.'),
        findsOneWidget);
    expect(syncRow(move), findsNothing);
    expect(
        find.widgetWithText(
            TvMenuTile, 'Move the sync back to VesperTV\'s server'),
        findsOneWidget);
  });

  testWidgets('not signed in to Dispatcharr: no Dispatcharr move',
      (tester) async {
    final sync = await pump(tester);
    sync.home = null;
    sync.notifyListeners();
    await tester.pumpAndSettle();
    expect(find.textContaining('Dispatcharr'), findsNothing);
  });

  testWidgets('too big for Dispatcharr: the sizes, and it stays',
      (tester) async {
    final sync = await pump(tester);
    sync.refuseMove = const SyncServerRefused(SyncServerProblem.tooBig,
        size: 300 * 1024, limit: 128 * 1024);
    await tap(tester, move);
    await tap(tester, move);
    expect(
        find.text('Your sync is 300 KB, and your Dispatcharr server '
            '(disp.example.com) keeps up to 128 KB for each app. It stays on '
            'VesperTV\'s server. Dispatcharr\'s admin may be able to raise '
            'the limit.'),
        findsOneWidget);
    expect(sync.moves, isEmpty);
  });

  testWidgets('moved back on its own: said once on the screen', (tester) async {
    final sync = await pump(tester, page: SyncPage.home);
    sync.back = (
      from: _disp,
      why: const SyncServerRefused(SyncServerProblem.tooBig,
          size: 140 * 1024, limit: 128 * 1024)
    );
    sync.notifyListeners();
    await tester.pumpAndSettle();
    expect(
        find.textContaining('grew past what your Dispatcharr server '
            '(disp.example.com) keeps for one app (128 KB)'),
        findsOneWidget);
  });

  testWidgets('on Dispatcharr: a refused key is said in Dispatcharr words',
      (tester) async {
    final sync = await pump(tester, where: _disp, page: SyncPage.home);
    sync.refusal = const SyncServerRefused(SyncServerProblem.signIn);
    sync.notifyListeners();
    await tester.pumpAndSettle();
    expect(find.textContaining('refused the sign-in VesperTV keeps'),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sync-tab-devices')));
    await tester.pumpAndSettle();
    expect(
        find.text('2 devices on this sync. Your Dispatcharr server has no '
            'device limit. Each device shows when it last sent a change.'),
        findsOneWidget);
  });
}
