// The Sync page in Playlist Manager's look (owner, 2026-12-18): tabs along
// the top, glass cards under them, and How sync works.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:nox_iptv/screens/settings/settings_menu_screen.dart';
import 'package:nox_iptv/screens/settings/sync/profile_sync_screens.dart';
import 'package:nox_iptv/screens/settings/sync/sync_how_it_works.dart';
import 'package:nox_iptv/screens/settings/sync_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/parental_pin.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/profile_sync.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/sync_device_choice.dart';
import 'package:nox_iptv/services/sync_parts.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/widgets/glass_filter_chip.dart';
import 'package:nox_iptv/widgets/mode_button.dart';
import 'package:nox_iptv/widgets/setting_row.dart';
import 'package:nox_iptv/widgets/tv_app_bar_button.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_rows.dart';

class _Sync extends CloudSyncService {
  _Sync(super.storage);
  SyncStatus state = SyncStatus.on;
  final removed = <String>[];

  @override
  SyncStatus get status => state;

  @override
  DateTime? get lastSync => DateTime.now().subtract(const Duration(minutes: 2));

  @override
  Future<SyncDeviceSlots> devices() async => SyncDeviceSlots(4, [
        SyncDeviceSlot(
            id: 'box',
            seen: DateTime(2026, 12, 18, 9),
            label: const SyncDeviceLabel(
                name: 'Den box', kind: 'tv', app: '1.0.70')),
        SyncDeviceSlot(
            id: 'me',
            seen: DateTime(2026, 12, 18, 10),
            you: true,
            label: const SyncDeviceLabel(
                name: 'Living room TV',
                kind: 'tv',
                app: '1.0.78',
                syncFeatures: [kProfileSyncFeature])),
        if (!removed.contains('phone'))
          SyncDeviceSlot(
              id: 'phone',
              seen: DateTime(2026, 12, 18, 8),
              label: const SyncDeviceLabel(
                  name: 'Pixel',
                  kind: 'phone',
                  app: '1.0.78',
                  syncFeatures: [kProfileSyncFeature])),
      ]);

  @override
  Future<void> removeDevice(String slot) async {
    removed.add(slot);
    notifyListeners();
  }
}

/// The owner's real sync at box 1348: this device is the mother ship, the
/// den box keeps Appearance to itself, versions as test builds name them.
class _OwnersSync extends _Sync {
  _OwnersSync(super.storage);

  @override
  String? get ownSlot => 'me';

  @override
  SyncMothership? get mothership => const SyncMothership('me', 1);

  @override
  SyncDeviceChoice choiceOf(String slot) => slot == 'box'
      ? const SyncDeviceChoice(off: {SyncPart.appearance})
      : const SyncDeviceChoice();

  @override
  Future<SyncDeviceSlots> devices() async => SyncDeviceSlots(4, [
        for (final d in (await super.devices()).devices)
          SyncDeviceSlot(
              id: d.id,
              seen: d.seen,
              you: d.you,
              label: SyncDeviceLabel(
                  name: d.label!.name,
                  kind: d.label!.kind,
                  app: '1.0.77-dev.1346',
                  syncFeatures: d.label!.syncFeatures)),
      ]);
}

void main() {
  late _Sync sync;
  late ViewerProfileService viewers;

  Future<void> pump(WidgetTester tester,
      {Size size = const Size(960, 540),
      SyncTab tab = SyncTab.overview,
      SyncStatus state = SyncStatus.on}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    L10n.code = 'en';
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage)..isTelevision = size.width > 700;
    await prefs.init();
    final playlists = PlaylistManager(storage, CatalogDatabase());
    viewers = ViewerProfileService(
        storage, playlists, PlaybackService(storage, playlists));
    await viewers.createProfile(
        name: 'Bella', colorIndex: 2, isRestricted: false);
    sync = _Sync(storage)..state = state;
    addTearDown(sync.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider.value(value: storage),
        ChangeNotifierProvider.value(value: prefs),
        ChangeNotifierProvider<CloudSyncService>.value(value: sync),
        ChangeNotifierProvider.value(value: viewers),
        Provider.value(value: ParentalPin(storage)),
      ],
      // Opened over another page, as from Settings: Back is there.
      child: MaterialApp(theme: ThemeData.dark(), home: const Scaffold()),
    ));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    // ignore: unawaited_futures
    nav.push(MaterialPageRoute<void>(builder: (_) => SyncScreen(tab: tab)));
    await tester.pumpAndSettle();
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey k) async {
    await tester.sendKeyEvent(k);
    await tester.pumpAndSettle();
  }

  FocusNode tabNode(WidgetTester tester, String name) => tester
      .widget<GlassFilterChip>(find.byKey(ValueKey('sync-tab-$name')))
      .focusNode;

  Finder tile(String title) => syncRow(title);

  bool focusIn(Finder f) {
    final ctx = FocusManager.instance.primaryFocus?.context;
    if (ctx == null) return false;
    final el = f.evaluate().single;
    var found = false;
    ctx.visitAncestorElements((a) {
      if (identical(a, el)) found = true;
      return !found;
    });
    return found || identical(ctx, el);
  }

  bool focused(WidgetTester tester, String title) =>
      syncRowNode(tester, title, first: true).hasFocus;

  for (final phone in [false, true]) {
    final size = phone ? const Size(390, 844) : const Size(960, 540);
    final where = phone ? 'phone' : '960x540';

    testWidgets('Devices tab ($where): this device first, then each card',
        (tester) async {
      await pump(tester, size: size, tab: SyncTab.devices);
      expect(tabNode(tester, 'devices').hasFocus, isTrue);
      // This device leads.
      final mine =
          tester.getTopLeft(find.byKey(const ValueKey('sync-device-card-me')));
      final box =
          tester.getTopLeft(find.byKey(const ValueKey('sync-device-card-box')));
      expect(mine.dy < box.dy || mine.dx < box.dx, isTrue);
      // One line each: kind · version (· when it last synced).
      expect(find.text('TV · 1.0.78'), findsOneWidget);
      expect(find.textContaining('TV · 1.0.70 · '), findsOneWidget);
      expect(find.textContaining('Phone · 1.0.78 · '), findsOneWidget);
      expect(find.text('Den box'), findsOneWidget);
      // The box without profile syncs says so; the phone doesn't.
      expect(find.text('Needs the newer VesperTV for profile syncs'),
          findsOneWidget);
      expect(
          find.text('3 of 4 places used. A device unused for 30 days frees '
              'its place on its own.'),
          findsOneWidget);
      // Small icon actions, not list rows: This device has no Remove.
      expect(find.byKey(const ValueKey('sync-dev-me-remove')), findsNothing);
      expect(find.byKey(const ValueKey('sync-dev-phone-remove')), findsOne);
      // Down into the cards (the first card's action), Up back to the tab.
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(focusIn(find.byKey(const ValueKey('sync-dev-me'))), isTrue);
      await key(tester, LogicalKeyboardKey.arrowUp);
      expect(tabNode(tester, 'devices').hasPrimaryFocus, isTrue);
      // Remove asks first, then frees the place.
      final remove = find.descendant(
          of: find.byKey(const ValueKey('sync-dev-phone-remove')),
          matching: find.byType(TvAppBarButton));
      await tester.ensureVisible(remove);
      await tester.pumpAndSettle();
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(find.text('Remove Pixel'), findsWidgets);
      await tester.tap(tile('Remove Pixel').last);
      await tester.pumpAndSettle();
      expect(sync.removed, ['phone']);
      expect(
          find.byKey(const ValueKey('sync-device-card-phone')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Profiles tab ($where): a card per profile', (tester) async {
      await pump(tester, size: size, tab: SyncTab.profiles);
      expect(find.text('Main'), findsOneWidget);
      expect(find.text('Bella'), findsOneWidget);
      expect(find.text('With the household'), findsNWidgets(2));
      // The den box has an older VesperTV: one line says what waits.
      expect(
          find.text('Sharing and their own sync wait for: Den box (needs the '
              'newer VesperTV). Update it or remove it in Devices.'),
          findsOneWidget);
      expect(find.text('On this device, Den box, Pixel'), findsNWidgets(2));
      expect(tile('Add a profile from another home'), findsOneWidget);
      await tester.tap(find.byTooltip('Change how Bella syncs'));
      await tester.pumpAndSettle();
      expect(find.byType(SyncProfileScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Overview + Advanced ($where)', (tester) async {
      await pump(tester, size: size);
      expect(find.text('In sync · 2 min ago'), findsWidgets);
      expect(find.text('3 devices · 2 profiles'), findsOneWidget);
      expect(focused(tester, 'Sync now'), isTrue);
      await key(tester, LogicalKeyboardKey.arrowUp);
      expect(tabNode(tester, 'overview').hasPrimaryFocus, isTrue);
      // Up from the tabs = Back; Down from Back = the tab again.
      await key(tester, LogicalKeyboardKey.arrowUp);
      expect(tabNode(tester, 'overview').hasFocus, isFalse);
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(tabNode(tester, 'overview').hasPrimaryFocus, isTrue);
      // Left on the first tab stays; Right walks the tabs.
      await key(tester, LogicalKeyboardKey.arrowLeft);
      expect(tabNode(tester, 'overview').hasPrimaryFocus, isTrue);
      for (final t in ['devices', 'profiles', 'advanced']) {
        await key(tester, LogicalKeyboardKey.arrowRight);
        expect(tabNode(tester, t).hasPrimaryFocus, isTrue, reason: t);
      }
      expect(find.text("Where it's kept"), findsOneWidget);
      expect(find.text('Recovery'), findsOneWidget);
      expect(tile('Stop syncing on this device'), findsOneWidget);
      await tester.ensureVisible(tile('How sync works'));
      await tester.tap(tile('How sync works'));
      await tester.pumpAndSettle();
      expect(find.byType(SyncHowItWorksScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Sync off ($where): only the first question', (tester) async {
      await pump(tester, size: size, state: SyncStatus.off);
      expect(find.byType(GlassFilterChip), findsNothing);
      expect(find.text('Who uses VesperTV on this device?'), findsOneWidget);
      expect(focused(tester, 'Just me'), isTrue);
      expect(tile('I have a code from another device'), findsOneWidget);
      await tester.ensureVisible(tile('New to sync? See how it works'));
      await tester.tap(tile('New to sync? See how it works'));
      await tester.pumpAndSettle();
      expect(find.byType(SyncHowItWorksScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('How sync works ($where): Left / Right, OK, Done, Back',
        (tester) async {
      await pump(tester, size: size);
      final ctx = tester.element(find.byType(SyncScreen));
      // ignore: unawaited_futures
      openSyncHowItWorks(ctx);
      await tester.pumpAndSettle();
      final next = find.byKey(const ValueKey('sync-how-next'));
      Finder slide(int i) => find.byKey(ValueKey('sync-how-slide-$i'));
      expect(slide(0), findsOneWidget);
      expect(find.text('One setup on every device'), findsOneWidget);
      expect(tester.widget<ModeButton>(next).label, 'Next');
      // Right / Left move; Left on the first stays.
      await key(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('One setup on every device'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Adding a device'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('One setup on every device'), findsOneWidget);
      if (phone) {
        // A swipe.
        await tester.fling(slide(0), const Offset(-300, 0), 1000);
        await tester.pumpAndSettle();
        expect(find.text('Adding a device'), findsOneWidget);
        await key(tester, LogicalKeyboardKey.arrowLeft);
      }
      // OK = Next, four times to the last; it says Done.
      for (var i = 0; i < 4; i++) {
        await key(tester, LogicalKeyboardKey.select);
      }
      expect(find.text('Private'), findsOneWidget);
      expect(tester.widget<ModeButton>(next).label, 'Done');
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Private'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.select);
      expect(find.byType(SyncHowItWorksScreen), findsNothing);
      // Back closes it too.
      // ignore: unawaited_futures
      openSyncHowItWorks(ctx);
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SyncHowItWorksScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  // Box 1348 (owner: "the content is way too big"): in Settings' right pane
  // at 960x540 each tab fits whole with his real counts, 3 devices and 4
  // profiles.
  testWidgets('Settings pane 960x540: every tab fits without scrolling',
      (tester) async {
    tester.view.physicalSize = const Size(960, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    L10n.code = 'en';
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage)..isTelevision = true;
    await prefs.init();
    final playlists = PlaylistManager(storage, CatalogDatabase());
    final viewers = ViewerProfileService(
        storage, playlists, PlaybackService(storage, playlists));
    for (final name in ['Bella', 'Sam', 'Kids room']) {
      // Ids are the clock's microseconds: Windows' clock can repeat one.
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 3)));
      await viewers.createProfile(
          name: name, colorIndex: 2, isRestricted: false);
    }
    expect(viewers.profiles.length, 4);
    final sync = _OwnersSync(storage);
    addTearDown(sync.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider.value(value: storage),
        ChangeNotifierProvider.value(value: prefs),
        ChangeNotifierProvider<CloudSyncService>.value(value: sync),
        ChangeNotifierProvider.value(value: viewers),
        Provider.value(value: ParentalPin(storage)),
      ],
      child: MaterialApp(
          theme: ThemeData.dark(), home: const SettingsMenuScreen()),
    ));
    await tester.pumpAndSettle();
    tester
        .widget<SettingRow>(find.widgetWithText(SettingRow, 'Sync').first)
        .focusNode!
        .requestFocus();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.byType(SyncScreen), findsOneWidget);
    await key(tester, LogicalKeyboardKey.arrowRight);
    final extents = <String, double>{};
    for (final t in SyncTab.values) {
      if (t != SyncTab.overview) {
        await key(tester, LogicalKeyboardKey.arrowRight);
      }
      expect(tabNode(tester, t.name).hasPrimaryFocus, isTrue, reason: t.name);
      final scroll = tester.state<ScrollableState>(find.descendant(
          of: find.byKey(ValueKey('sync-tab-body-${t.name}')),
          matching: find.byType(Scrollable)));
      extents[t.name] = scroll.position.maxScrollExtent;
      if (t == SyncTab.devices) {
        expect(find.text('Mother ship'), findsOneWidget);
        expect(find.text('Keeps its own: Appearance'), findsOneWidget);
      }
    }
    expect(extents, {for (final t in SyncTab.values) t.name: 0.0});
    expect(find.byKey(const ValueKey('sync-device-card-box')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
