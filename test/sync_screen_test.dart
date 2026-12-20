import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/settings/sync_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/cloud_sync.dart' show SyncDeviceLimit;
import 'package:nox_iptv/services/cloud_transfer.dart';
import 'package:nox_iptv/services/device_transfer.dart';
import 'package:nox_iptv/services/parental_pin.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/sync_link.dart';
import 'package:nox_iptv/widgets/glass_filter_chip.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_rows.dart';

const limitMessage =
    'This sync already has 6 devices. Stop syncing on one of them, then try again. A device unused for 30 days frees its place on its own.';
const resetWarning =
    'Resetting the sync code removes all your encrypted data from the server. Every other device stops syncing and must be linked again with a new code. Save the new recovery code.';

const recovery = '0123-4567-89AB-CDEF-GHJK-MNPQ-RS';

class FakeSync extends CloudSyncService {
  FakeSync(super.storage);
  SyncStatus state = SyncStatus.off;
  TransferException? error;
  int setups = 0, syncs = 0, resets = 0, stops = 0, reveals = 0;
  String? joined;
  bool typo = false;
  bool deviceLimit = false;
  DateTime? linkExpires;
  Completer<void>? hold;

  @override
  SyncStatus get status => state;
  @override
  TransferException? get lastError => error;
  @override
  DateTime? get lastSync => syncs == 0 ? null : DateTime(2026, 11, 4, 12);
  @override
  Future<void> setUp() async {
    setups++;
    if (hold != null) await hold!.future;
    state = SyncStatus.on;
    notifyListeners();
  }

  @override
  Future<int> syncNow({bool pushLocal = true}) async {
    syncs++;
    notifyListeners();
    return 0;
  }

  @override
  Future<String?> recoveryCode() async {
    reveals++;
    return recovery;
  }

  @override
  Future<CloudTransfer?> createLinkCode() async => CloudTransfer(
      '1234567890123456',
      linkExpires ?? DateTime.now().add(const Duration(minutes: 10)));
  @override
  Future<void> joinWithLinkCode(String code) async {
    joined = code;
    if (deviceLimit) {
      state = SyncStatus.full;
      notifyListeners();
      throw const SyncDeviceLimit(6);
    }
    if (error != null) throw error!;
    state = SyncStatus.on;
    notifyListeners();
  }

  @override
  Future<bool> joinWithRecoveryCode(String code) async {
    joined = code;
    if (deviceLimit) {
      state = SyncStatus.full;
      notifyListeners();
      throw const SyncDeviceLimit(6);
    }
    if (typo) return false;
    state = SyncStatus.on;
    notifyListeners();
    return true;
  }

  @override
  Future<String> resetCode() async {
    resets++;
    return recovery;
  }

  @override
  Future<void> stop() async {
    stops++;
    state = SyncStatus.off;
    notifyListeners();
  }
}

void main() {
  const question = 'Who uses VesperTV on this device?';
  const haveCode = 'I have a code from another device';

  Future<(FakeSync, ParentalPin)> pump(WidgetTester tester,
      {bool tv = true,
      SyncStatus state = SyncStatus.off,
      bool pin = false,
      SyncPage page = SyncPage.home}) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage)..isTelevision = tv;
    await prefs.init();
    final sync = FakeSync(storage)..state = state;
    final parental = ParentalPin(storage);
    if (pin) await parental.setPin('1234');
    addTearDown(sync.dispose);
    addTearDown(prefs.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<CloudSyncService>.value(value: sync),
        ChangeNotifierProvider.value(value: prefs),
        Provider.value(value: parental),
      ],
      child: MaterialApp(theme: ThemeData.dark(), home: SyncScreen(page: page)),
    ));
    await tester.pumpAndSettle();
    return (sync, parental);
  }

  Future<void> tap(WidgetTester tester, String title) async {
    final target = syncRow(title).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  SyncRowView tile(WidgetTester tester, String title) =>
      syncRowView(tester, title);

  Future<void> key(WidgetTester tester, LogicalKeyboardKey k) async {
    await tester.sendKeyEvent(k);
    await tester.pumpAndSettle();
  }

  bool tabFocused(WidgetTester tester, String name) => tester
      .widget<GlassFilterChip>(find.byKey(ValueKey('sync-tab-$name')))
      .focusNode
      .hasPrimaryFocus;

  // The Sync page (owner, 2026-12-18): tabs + glass cards, Playlist
  // Manager's look. Off = only Overview with the first question.
  for (final tv in [true, false]) {
    for (final state in SyncStatus.values) {
      testWidgets('$state at ${tv ? 'TV' : 'phone'} size has reachable actions',
          (tester) async {
        final size = tv ? const Size(960, 540) : const Size(390, 844);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await pump(tester, tv: tv, state: state);
        final on = state == SyncStatus.on;
        expect(tile(tester, on ? 'Sync now' : 'Just me').focusNode!.hasFocus,
            isTrue);
        if (state == SyncStatus.revoked) {
          expect(
              find.text(
                  'The sync code was reset on another device. Link this device again.'),
              findsOneWidget);
        }
        if (state == SyncStatus.removed) {
          expect(
              find.text(
                  'Another device removed this one from the sync. Link it again to sync.'),
              findsOneWidget);
        }
        if (state == SyncStatus.full) {
          expect(find.text(limitMessage), findsOneWidget);
          expect(find.text('Sync now'), findsNothing);
        }
        if (!on) {
          // No tabs without a sync: only the first question.
          expect(find.byKey(const ValueKey('sync-tab-devices')), findsNothing);
          for (final hidden in ['Add a device', 'Advanced']) {
            expect(syncRow(hidden), findsNothing);
          }
          for (final title in [
            'My household',
            haveCode,
            'New to sync? See how it works'
          ]) {
            await key(tester, LogicalKeyboardKey.arrowDown);
            expect(tile(tester, title).focusNode!.hasFocus, isTrue,
                reason: title);
            expect(tester.getRect(syncRow(title)).overlaps(Offset.zero & size),
                isTrue);
          }
        } else {
          // Your sync's card: beside This device on a TV, under it on a
          // phone.
          await key(
              tester,
              tv
                  ? LogicalKeyboardKey.arrowRight
                  : LogicalKeyboardKey.arrowDown);
          expect(tile(tester, 'Add a device').focusNode!.hasFocus, isTrue);
          if (tv) {
            await key(tester, LogicalKeyboardKey.arrowLeft);
            expect(tile(tester, 'Sync now').focusNode!.hasFocus, isTrue);
          } else {
            await key(tester, LogicalKeyboardKey.arrowUp);
          }
          // Up from the first card = its tab; Right = the next tab.
          await key(tester, LogicalKeyboardKey.arrowUp);
          expect(tabFocused(tester, 'overview'), isTrue);
          await key(tester, LogicalKeyboardKey.arrowRight);
          expect(tabFocused(tester, 'devices'), isTrue);
          expect(syncRow('Add a device'), findsOneWidget);
          await key(tester, LogicalKeyboardKey.arrowRight);
          expect(tabFocused(tester, 'advanced'), isTrue);
          await key(tester, LogicalKeyboardKey.arrowDown);
          expect(find.text("Where it's kept"), findsOneWidget);
          expect(syncRow('Show recovery code'), findsOne);
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('Advanced: where it is kept, recovery, reset, stop',
      (tester) async {
    await pump(tester, state: SyncStatus.on, page: SyncPage.advanced);
    expect(find.text("Kept on VesperTV's server (up to 6 devices)."),
        findsOneWidget);
    expect(tile(tester, 'Show recovery code').focusNode!.hasFocus, isTrue);
    for (final title in ['Reset sync code', 'Stop syncing on this device']) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(tile(tester, title).focusNode!.hasFocus, isTrue);
    }
  });

  for (final who in ['Just me', 'My household']) {
    testWidgets('$who sets up sync, then Add a device with Done focused',
        (tester) async {
      final (sync, _) = await pump(tester);
      // The answers are on the page itself, the first focused.
      expect(find.text(question), findsOneWidget);
      expect(tile(tester, 'Just me').focusNode!.hasFocus, isTrue);
      expect(syncRow('My household'), findsOneWidget);
      expect(syncRow(haveCode), findsOneWidget);
      await tap(tester, who);
      expect(sync.setups, 1);
      expect(sync.reveals, 0); // the recovery code waits in Advanced
      expect(find.text('Add a device'), findsOneWidget);
      expect(find.byType(QrImageView), findsOneWidget);
      expect(
          find.text(
              'Sync is on. Your recovery code is in Settings > Sync > Advanced.'),
          findsOneWidget);
      expect(tile(tester, 'Done').focusNode!.hasFocus, isTrue);
      await tap(tester, 'Done');
      // Back on Sync, now on: the tabs, Sync now focused.
      expect(find.text(question), findsNothing);
      expect(find.byKey(const ValueKey('sync-tab-devices')), findsOneWidget);
      expect(tile(tester, 'Sync now').focusNode!.hasFocus, isTrue);
      await tap(tester, 'Sync now');
      expect(sync.syncs, 1);
      expect(find.textContaining('In sync · '), findsWidgets);
    });
  }

  testWidgets('the question page: I have a code opens Join', (tester) async {
    await pump(tester, page: SyncPage.start);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(tile(tester, haveCode).focusNode!.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(find.text('Join sync'), findsOneWidget);
  });

  testWidgets('recovery requires PIN, Back never reveals it', (tester) async {
    final (sync, _) = await pump(tester,
        state: SyncStatus.on, pin: true, page: SyncPage.advanced);
    await tap(tester, 'Show recovery code');
    expect(find.text('Enter PIN'), findsOneWidget);
    expect(sync.reveals, 0);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tile(tester, 'Show recovery code').focusNode!.hasFocus, isTrue);
    await tap(tester, 'Show recovery code');
    for (final key in [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4
    ]) {
      await tester.sendKeyEvent(key);
    }
    await tester.pumpAndSettle();
    expect(sync.reveals, 1);
    expect(find.text(recovery), findsOneWidget);
  });

  testWidgets('reset and stop both default to Cancel, confirm then act',
      (tester) async {
    final (sync, _) = await pump(tester, state: SyncStatus.on);
    await tester.tap(find.byKey(const ValueKey('sync-tab-advanced')));
    await tester.pumpAndSettle();
    await tap(tester, 'Reset sync code');
    expect(find.text(resetWarning), findsOneWidget);
    expect(sync.resets, 0);
    expect(tile(tester, 'Cancel').focusNode!.hasFocus, isTrue);
    await tap(tester, 'Cancel');
    expect(sync.resets, 0);
    expect(tile(tester, 'Reset sync code').focusNode!.hasFocus, isTrue);
    await tap(tester, 'Reset sync code');
    await tap(tester, 'Reset sync code');
    expect(sync.resets, 1);
    expect(find.text(recovery), findsOneWidget);
    await tap(tester, 'I saved my recovery code');
    await tap(tester, 'Stop syncing on this device');
    await tap(tester, 'Cancel');
    expect(sync.stops, 0);
    await tap(tester, 'Stop syncing on this device');
    await tap(tester, 'Stop syncing on this device');
    expect(sync.stops, 1);
    // No sync: the tabs go, the first question is back with focus.
    expect(find.text('Advanced'), findsNothing);
    expect(tile(tester, 'Just me').focusNode!.hasFocus, isTrue);
  });

  testWidgets('link QR is a phone link with the code after the #',
      (tester) async {
    await pump(tester, state: SyncStatus.on);
    await tap(tester, 'Add a device');
    // The code is in the fragment: browsers never send it to a server.
    final url = syncLinkUrl('1234567890123456');
    expect(url, '$cloudTransferBase/sync#1234567890123456');
    expect(find.byKey(ValueKey('sync-qr:$url')), findsOneWidget);
    expect(find.text('Sync a phone? Scan the QR code'), findsOneWidget);
    expect(
        find.text(
            'On the other device, open Settings > Sync > I have a code from another device.'),
        findsOneWidget);
  });

  testWidgets('a scanned code opens Join filled in; it joins only on OK',
      (tester) async {
    final (sync, _) = await pump(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(openSyncLink(nav, '1234567890123456'));
    await tester.pumpAndSettle();
    expect(
        find.text(
            'Join the sync of the device that showed this code? From then on both keep the same playlists, favourites and settings.'),
        findsOneWidget);
    expect(sync.joined, isNull); // nothing without the user's OK
    expect(tile(tester, 'Join sync').focusNode!.hasFocus, isTrue);
    await tap(tester, 'Join sync');
    expect(sync.joined, '1234567890123456');
    expect(find.text('Join sync'), findsNothing); // back on Sync
  });

  testWidgets('a scanned code on a device that already syncs never joins',
      (tester) async {
    final (sync, _) = await pump(tester, state: SyncStatus.on);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(openSyncLink(nav, '1234567890123456'));
    await tester.pumpAndSettle();
    expect(
        find.text(
            'This device already syncs. To link it with the scanned code, stop syncing here first.'),
        findsOneWidget);
    expect(find.text('Join sync'), findsNothing);
    expect(sync.joined, isNull);
  });

  testWidgets('link QR expires and hides the code; Back restores link focus',
      (tester) async {
    final (sync, _) = await pump(tester, state: SyncStatus.on);
    await tap(tester, 'Add a device');
    const once =
        'This code works for one device, once. Create a new code to add another device.';
    expect(find.text(once), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('1234 5678 9012 3456'), findsOneWidget);
    expect(find.textContaining('Expires in '), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tap(tester, 'Done');
    sync.linkExpires = DateTime.now().subtract(const Duration(seconds: 1));
    await tap(tester, 'Add a device');
    expect(find.text(once), findsOneWidget);
    expect(find.byType(QrImageView), findsNothing);
    expect(find.text('1234 5678 9012 3456'), findsNothing);
    await tap(tester, 'Done');
    expect(tile(tester, 'Add a device').focusNode!.hasFocus, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  for (final tv in [true, false]) {
    testWidgets('join link / recovery and retry typo (${tv ? 'TV' : 'phone'})',
        (tester) async {
      tester.view.physicalSize =
          tv ? const Size(1280, 720) : const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (sync, _) = await pump(tester, tv: tv);
      await tap(tester, haveCode);
      expect(tester.widget<TextField>(find.byType(TextField)).readOnly, tv);
      if (tv) {
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
      }
      await tester.enterText(find.byType(TextField), '1234567890123456');
      sync.error = const TransferException(TransferError.notFound);
      await tap(tester, 'Join sync');
      expect(find.textContaining('Nothing was found for that code.'),
          findsWidgets);
      sync.error = null;
      await tap(tester, 'Use a recovery code');
      if (tv) {
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
      }
      await tester.enterText(find.byType(TextField), recovery);
      sync.typo = true;
      await tap(tester, 'Join sync');
      expect(find.text('That code isn\'t right. Check it on the other device.'),
          findsOneWidget);
      sync.typo = false;
      await tap(tester, 'Join sync');
      expect(sync.joined, recovery);
      expect(tile(tester, 'Sync now').focusNode!.hasFocus, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
      'setup double press is ignored while busy; pop during request is safe',
      (tester) async {
    final (sync, _) = await pump(tester, page: SyncPage.start);
    sync.hold = Completer<void>();
    tile(tester, 'Just me').onTap();
    tile(tester, 'My household').onTap();
    await tester.pump();
    expect(sync.setups, 1);
    await tester.pumpWidget(const SizedBox());
    sync.hold!.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  for (final tv in [true, false]) {
    for (final recoveryMode in [true, false]) {
      testWidgets(
          'device limit on ${recoveryMode ? 'recovery' : 'link'} join (${tv ? 'TV' : 'phone'}) stays actionable',
          (tester) async {
        tester.view.physicalSize =
            tv ? const Size(1280, 720) : const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (sync, _) = await pump(tester, tv: tv);
        sync.deviceLimit = true;
        await tap(tester, haveCode);
        if (recoveryMode) await tap(tester, 'Use a recovery code');
        if (tv) {
          await tester.sendKeyEvent(LogicalKeyboardKey.select);
          await tester.pumpAndSettle();
        }
        await tester.enterText(find.byType(TextField),
            recoveryMode ? recovery : '1234567890123456');
        await tap(tester, 'Join sync');
        expect(find.text(limitMessage), findsOneWidget);
        expect(
            find.text("That code isn't right. Check it on the other device."),
            findsNothing);
        expect(tile(tester, 'Join sync').focusNode!.hasFocus, isTrue);
        expect(tester.takeException(), isNull);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text(limitMessage), findsOneWidget);
        expect(tile(tester, 'Just me').focusNode!.hasFocus, isTrue);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
