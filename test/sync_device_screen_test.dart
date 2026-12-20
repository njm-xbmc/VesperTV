// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// Settings > Sync > What this device syncs / Devices on this sync > a device.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/settings/sync_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/parental_pin.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/sync_device_choice.dart';
import 'package:nox_iptv/services/sync_parts.dart';
import 'package:nox_iptv/widgets/top_notice_overlay.dart';
import 'package:nox_iptv/widgets/tv_menu_tile.dart';
import 'package:nox_iptv/widgets/tv_switch_list_tile.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSync extends CloudSyncService {
  _FakeSync(super.storage);
  final choices = <String, SyncDeviceChoice>{};
  String? ship;
  bool locked = false;
  int shipTaken = 0;

  @override
  String? get ownSlot => 'me';
  @override
  SyncDeviceChoice choiceOf(String slot) =>
      choices[slot] ?? const SyncDeviceChoice();
  @override
  SyncMothership? get mothership =>
      ship == null ? null : SyncMothership(ship!, 1);
  @override
  bool get isMothership => ship == 'me';
  @override
  bool canEdit(String slot) =>
      isMothership || (slot == 'me' && !choiceOf(slot).locked);
  @override
  Future<void> setPartsOff(String slot, Set<SyncPart> off) async {
    choices[slot] = choiceOf(slot).copyWith(off: off, by: 'me', at: 1);
    notifyListeners();
  }

  @override
  Future<void> setLocked(String slot, bool on) async {
    choices[slot] = choiceOf(slot).copyWith(locked: on, by: 'me', at: 1);
    notifyListeners();
  }

  @override
  Future<void> makeMothership() async {
    shipTaken++;
    ship = 'me';
    notifyListeners();
  }
}

void main() {
  Future<_FakeSync> pump(WidgetTester tester, Widget page) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage)..isTelevision = true;
    await prefs.init();
    final sync = _FakeSync(storage);
    addTearDown(sync.dispose);
    addTearDown(prefs.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<CloudSyncService>.value(value: sync),
        ChangeNotifierProvider.value(value: prefs),
        Provider.value(value: ParentalPin(storage)),
      ],
      child: MaterialApp(theme: ThemeData.dark(), home: page),
    ));
    await tester.pumpAndSettle();
    return sync;
  }

  Future<void> flip(WidgetTester tester, String title) async {
    final target = find.widgetWithText(TvSwitchListTile, title).first;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('this device: a part off at once, back on after the warning',
      (tester) async {
    final sync = await pump(
        tester, const SyncDeviceScreen(slot: 'me', name: 'This device'));
    expect(find.text('What this device syncs'), findsOneWidget);
    for (final p in SyncPart.values) {
      expect(find.widgetWithText(TvSwitchListTile, syncPartText(p).$1),
          findsOneWidget);
    }
    await flip(tester, 'Watch history');
    expect(sync.choiceOf('me').off, {SyncPart.history});

    await flip(tester, 'Watch history');
    expect(
        find.text(
            'This device\'s own Watch history will be replaced by the synced one.'),
        findsOneWidget);
    final turnOn = find.widgetWithText(TvMenuTile, 'Sync Watch history again');
    await tester.tap(turnOn.last);
    await tester.pumpAndSettle();
    expect(sync.choiceOf('me').off, isEmpty);
  });

  testWidgets('Playlists off says what then matches', (tester) async {
    await pump(tester, const SyncDeviceScreen(slot: 'me', name: 'This device'));
    await flip(tester, 'Playlists & guide');
    expect(
        find.textContaining(
            'only match playlists added the same way on each device'),
        findsOneWidget);
  });

  testWidgets('locked by the mother ship: nothing changes, it says why',
      (tester) async {
    final sync = await pump(
        tester, const SyncDeviceScreen(slot: 'me', name: 'This device'));
    sync.ship = 'box';
    sync.choices['me'] = const SyncDeviceChoice(locked: true);
    sync.choices['box'] = const SyncDeviceChoice(name: 'Living room');
    sync.notifyListeners();
    await tester.pumpAndSettle();
    expect(
        find.text('Locked by the mother ship (Living room).'), findsOneWidget);
    await flip(tester, 'Watch history');
    expect(sync.choiceOf('me').off, isEmpty);
    expect(TopNotice.current.value?.text,
        'Locked by the mother ship (Living room).');
  });

  testWidgets('another device: read-only unless this is the mother ship',
      (tester) async {
    final sync =
        await pump(tester, const SyncDeviceScreen(slot: 'box', name: 'Box'));
    expect(find.text('What Box syncs'), findsOneWidget);
    expect(find.text('Only the mother ship can change another device.'),
        findsOneWidget);
    await flip(tester, 'V-Musik');
    expect(sync.choiceOf('box').off, isEmpty);
    expect(find.widgetWithText(TvSwitchListTile, 'Lock this device\'s choices'),
        findsNothing);

    sync.ship = 'me';
    sync.notifyListeners();
    await tester.pumpAndSettle();
    await flip(tester, 'V-Musik');
    expect(sync.choiceOf('box').off, {SyncPart.music});
    await flip(tester, 'Lock this device\'s choices');
    expect(sync.choiceOf('box').locked, isTrue);
  });

  testWidgets('make this the mother ship: a confirm without a PIN',
      (tester) async {
    final sync = await pump(
        tester, const SyncDeviceScreen(slot: 'me', name: 'This device'));
    final make = find.widgetWithText(TvMenuTile, 'Make this the mother ship');
    await tester.ensureVisible(make);
    await tester.tap(make);
    await tester.pumpAndSettle();
    expect(find.textContaining('The mother ship can change what every device'),
        findsOneWidget);
    await tester
        .tap(find.widgetWithText(TvMenuTile, 'Make this the mother ship').last);
    await tester.pumpAndSettle();
    expect(sync.shipTaken, 1);
    expect(find.text('This device is the mother ship'), findsOneWidget);
  });
}
