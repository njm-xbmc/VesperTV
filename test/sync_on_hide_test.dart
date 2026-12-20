import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/sync_merge.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryStore implements SyncStore {
  SyncState? state;
  @override
  Future<SyncState?> load() async => state;
  @override
  Future<void> save(SyncState? value) async => state = value;
}

class _Counting extends CloudSyncService {
  _Counting(super.storage, {super.store});
  int syncs = 0;

  @override
  Future<int> syncNow({bool pushLocal = true}) async {
    if (pushLocal) syncs++;
    return 0;
  }
}

/// Owner's phone, LOG-3C4VEC: a playlist turned on there waits up to two
/// minutes before it is sent ([CloudSyncService.noteLocalChange]). The app
/// left the screen first, the timer then did nothing, and the change only
/// went up at that phone's next launch.
void main() {
  Future<(_Counting, StorageService)> linked() async {
    SharedPreferences.setMockInitialValues({
      'nox_favorites': ['p1::a'],
    });
    final storage = StorageService();
    await storage.init();
    // What this device and the server agreed on at the last sync.
    final store = _MemoryStore()
      ..state = SyncState(
          secret: newSyncSecret(),
          deviceId: 'dev1',
          version: 1,
          base: SyncSnapshot(storage.exportForSync(), const {}));
    final sync = _Counting(storage, store: store);
    await sync.init();
    expect(sync.status, SyncStatus.on);
    sync.startAutomatic();
    return (sync, storage);
  }

  /// Reading what changed goes through real files (the histories).
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
  }

  Future<void> leave(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
  }

  Future<void> comeBack(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
  }

  /// On screen, as a running app is when the service starts.
  void onScreen(WidgetTester tester) =>
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

  testWidgets('a change still waiting goes up when the app leaves the screen',
      (tester) async {
    onScreen(tester);
    final (sync, storage) = await linked();

    await storage.setFavorites({'p1::a', 'p1::b'});
    sync.noteLocalChange();
    await tester.pump(const Duration(seconds: 2)); // before the timer
    expect(sync.syncs, 0);

    await leave(tester);
    expect(sync.syncs, 1);

    // Once: the timer that was waiting doesn't send it again.
    await tester.pump(const Duration(minutes: 3));
    expect(sync.syncs, 1);
    await comeBack(tester);
    sync.dispose();
  });

  testWidgets('leaving with nothing changed asks the server nothing',
      (tester) async {
    onScreen(tester);
    final (sync, _) = await linked();

    sync.noteLocalChange(); // a notification, nothing really changed
    await leave(tester);
    expect(sync.syncs, 0);
    await comeBack(tester);
    sync.dispose();
  });

  testWidgets('a device that is not linked sends nothing', (tester) async {
    onScreen(tester);
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final sync = _Counting(storage, store: _MemoryStore());
    await sync.init();
    sync.startAutomatic();
    await storage.setFavorites({'p1::b'});
    await leave(tester);
    expect(sync.syncs, 0);
    await comeBack(tester);
    sync.dispose();
  });
}
