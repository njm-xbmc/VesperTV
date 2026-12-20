// Settings > Sync > Profiles (profile-first sync, steps 3-4, 2026-12-17):
// a card per profile, its page (own sync on / off, the update line), its
// Devices and the 8 parts for it on each device.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/settings/sync/profile_sync_screens.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/catalog_database.dart';
import 'package:nox_iptv/services/cloud_sync.dart';
import 'package:nox_iptv/services/cloud_sync_service.dart';
import 'package:nox_iptv/services/cloud_transfer.dart';
import 'package:nox_iptv/services/device_transfer.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/screens/settings/sync_screen.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:nox_iptv/services/parental_pin.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/profile_sync.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/sync_device_choice.dart';
import 'package:nox_iptv/services/sync_parts.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/widgets/tv_menu_tile.dart';
import 'package:nox_iptv/widgets/tv_switch_list_tile.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Sync extends CloudSyncService {
  _Sync(super.storage);
  final own = <String>{};
  List<String> older = const [];
  bool notReady = false;
  bool editable = true;
  bool mother = false;
  final choices = <String, SyncDeviceChoice>{};
  final removed = <(String, String)>[];
  final gives = <String>[];
  final returns = <String>[];

  @override
  SyncStatus get status => SyncStatus.on;
  @override
  String? get ownSlot => 'me';
  @override
  bool get isMothership => mother;
  @override
  bool hasOwnSync(String viewerId) => own.contains(viewerId);
  @override
  DateTime? profileLastSync(String viewerId) => null;
  @override
  Object? profileSyncError(String viewerId) => null;
  @override
  Future<List<String>> devicesWithoutProfileSyncs() async => older;
  @override
  Future<void> giveOwnSync(String viewerId) async {
    if (notReady) throw const ProfileSyncNotReady(['Den TV', '']);
    gives.add(viewerId);
    own.add(viewerId);
    notifyListeners();
  }

  @override
  Future<void> returnToHousehold(String viewerId) async {
    returns.add(viewerId);
    own.remove(viewerId);
    notifyListeners();
  }

  @override
  Future<List<ProfileDevice>> profileDevices(String viewerId) async => [
        if (sharedTv)
          ProfileDevice(
              slot: SyncDeviceSlot(
                  id: 'away',
                  seen: DateTime(2026, 11),
                  label: const SyncDeviceLabel(name: 'Grandma TV')),
              off: const {},
              deviceOff: const {},
              canEdit: false,
              sharedTo: true),
        ProfileDevice(
            slot: SyncDeviceSlot(id: 'me', seen: DateTime(2026, 12), you: true),
            off: const {},
            deviceOff: choiceOf('me').off,
            canEdit: editable),
        ProfileDevice(
            slot: SyncDeviceSlot(
                id: 'box',
                seen: DateTime(2026, 12),
                label: const SyncDeviceLabel(name: 'Living room', kind: 'tv')),
            off: const {},
            deviceOff: choiceOf('box').off,
            canEdit: editable),
      ];

  /// Step 7: another device on the sync, or this one alone.
  bool others = true;

  @override
  Future<SyncDeviceSlots> devices() async => SyncDeviceSlots(4, [
        SyncDeviceSlot(id: 'me', seen: DateTime(2026, 12), you: true),
        if (others) SyncDeviceSlot(id: 'box', seen: DateTime(2026, 12)),
      ]);

  @override
  SyncDeviceChoice choiceOf(String slot) =>
      choices[slot] ?? const SyncDeviceChoice(profilesHidden: {});
  @override
  bool canEditProfileOn(String slot, String viewerId) => editable;
  @override
  bool canEdit(String slot) => mother || slot == 'me';
  @override
  Future<void> setProfilePartsOff(
      String slot, String viewerId, Set<SyncPart> off) async {
    final c = choiceOf(slot);
    choices[slot] =
        c.copyWith(offFor: {...c.offFor, viewerId: off}, by: 'me', at: 1);
    notifyListeners();
  }

  @override
  Future<void> removeProfileFrom(String slot, String viewerId,
      {bool sharedTo = false}) async {
    removed.add((slot, viewerId));
    if (sharedTo) removedShared.add(slot);
    notifyListeners();
  }

  final removedShared = <String>[];
  final sharedHere = <String>{};
  final keys = <String>[];
  final shares = <String>[];
  final removedHere = <String>[];
  bool sharedTv = false;
  ViewerProfile? toAdd;
  String? added;
  bool badCode = false;

  @override
  bool isSharedHere(String viewerId) => sharedHere.contains(viewerId);

  // Step 8.
  late StorageService store;
  bool guardian = false;
  final guardians = <({String id, String name})>[];
  final addedGuardians = <(String, String)>[];
  final removedGuardians = <(String, String)>[];

  @override
  Future<bool> activeIsGuardianOf(String kidId) async => guardian;
  @override
  List<({String id, String name})> guardiansOf(String kidId) => guardians;
  @override
  Future<void> addGuardian(String kidId, String guardianId) async {
    addedGuardians.add((kidId, guardianId));
    guardians.add((id: 'g-$guardianId', name: 'Bella'));
    notifyListeners();
  }

  @override
  Future<void> removeGuardian(String kidId, String guardianSyncId) async {
    removedGuardians.add((kidId, guardianSyncId));
    guardians.removeWhere((g) => g.id == guardianSyncId);
    notifyListeners();
  }

  @override
  Future<CloudTransfer> shareProfile(String viewerId) async {
    if (notReady) throw const ProfileSyncNotReady(['Den TV', '']);
    final kid = store
        .getViewerProfiles()
        .any((p) => p.id == viewerId && p.isRestricted);
    if (kid && store.getProfilePin(viewerId) == null) {
      throw const ProfileSyncNeedsPin();
    }
    shares.add(viewerId);
    own.add(viewerId);
    notifyListeners();
    return CloudTransfer(
        '1234567890123456', DateTime.now().add(const Duration(minutes: 10)));
  }

  @override
  Future<void> changeProfileKey(String viewerId) async => keys.add(viewerId);

  @override
  Future<void> removeSharedProfile(String viewerId) async {
    removedHere.add(viewerId);
    sharedHere.remove(viewerId);
    notifyListeners();
  }

  @override
  Future<ViewerProfile> addSharedProfile(String code) async {
    if (badCode) throw const TransferException(TransferError.notFound);
    added = code;
    return toAdd!;
  }
}

const _waits = 'Sharing and their own sync wait for: Den TV, A device without '
    'a name (they need the newer VesperTV). Update them or remove them in '
    'Devices.';

void main() {
  late _Sync sync;
  late ViewerProfileService viewers;
  late ParentalPin pin;

  String bellaId() => viewers.profiles.firstWhere((p) => p.name == 'Bella').id;

  Future<void> pump(WidgetTester tester,
      {Widget? home,
      bool bellaOwn = false,
      bool bella = true,
      bool others = true}) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage)..isTelevision = true;
    await prefs.init();
    final playlist = PlaylistManager(storage, CatalogDatabase());
    final playback = PlaybackService(storage, playlist);
    viewers = ViewerProfileService(storage, playlist, playback);
    if (bella) {
      await viewers.createProfile(
          name: 'Bella', colorIndex: 2, isRestricted: false);
    }
    pin = ParentalPin(storage);
    sync = _Sync(storage)
      ..store = storage
      ..others = others;
    if (bellaOwn) sync.own.add(bellaId());
    addTearDown(sync.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider.value(value: storage),
        ChangeNotifierProvider.value(value: prefs),
        ChangeNotifierProvider<CloudSyncService>.value(value: sync),
        ChangeNotifierProvider.value(value: viewers),
        Provider.value(value: pin),
      ],
      child: MaterialApp(
          theme: ThemeData.dark(), home: home ?? const SyncProfilesScreen()),
    ));
    await tester.pumpAndSettle();
  }

  Finder tile(String title) => find.widgetWithText(TvMenuTile, title);

  bool focused(WidgetTester tester, String title) =>
      tester.widget<TvMenuTile>(tile(title).last).focusNode!.hasFocus;

  Future<void> tap(WidgetTester tester, String title) async {
    await tester.ensureVisible(tile(title).last);
    await tester.tap(tile(title).last);
    await tester.pumpAndSettle();
  }

  testWidgets('Profiles: a card per profile, how each one syncs',
      (tester) async {
    await pump(tester, bellaOwn: true);
    expect(focused(tester, 'Main'), isTrue);
    expect(find.text('Syncs with the household'), findsOneWidget);
    // Two devices show Bella (the fake's list).
    expect(find.text('Its own sync · on 2 devices'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(focused(tester, 'Bella'), isTrue);
  });

  testWidgets('with one profile the page still shows it', (tester) async {
    await pump(tester, bella: false);
    expect(tile('Main'), findsOneWidget);
    expect(tile('Bella'), findsNothing);
  });

  testWidgets('give own sync asks first (Cancel focused), then back again',
      (tester) async {
    await pump(tester);
    await tap(tester, 'Bella');
    expect(focused(tester, 'Devices'), isTrue);
    await tap(tester, 'Give Bella their own sync');
    expect(
        find.text(
            "Bella's favourites, history and look will sync on their own. Bella's devices join it by themselves."),
        findsOneWidget);
    expect(focused(tester, 'Cancel'), isTrue);
    await tap(tester, 'Cancel');
    expect(sync.gives, isEmpty);
    await tap(tester, 'Give Bella their own sync');
    await tap(tester, 'Give Bella their own sync');
    expect(sync.gives, [bellaId()]);
    expect(find.textContaining('Its own sync'), findsOneWidget);
    expect(focused(tester, 'Sync Bella with the household again'), isTrue);
    await tap(tester, 'Sync Bella with the household again');
    expect(focused(tester, 'Cancel'), isTrue);
    await tap(tester, 'Sync Bella with the household again');
    expect(sync.returns, [bellaId()]);
    expect(find.text('Syncs with the household'), findsOneWidget);
  });

  testWidgets('older devices: the update line instead of the button',
      (tester) async {
    await pump(tester);
    sync.older = const ['Den TV', ''];
    await tap(tester, 'Bella');
    // Says which device and what to do (owner on box 1349: he couldn't
    // tell why Share wasn't there).
    expect(find.text(_waits), findsOneWidget);
    expect(tile('Give Bella their own sync'), findsNothing);
    expect(tile('Share on another TV'), findsNothing);
    expect(tile('Open Sync > Devices'), findsOneWidget);
  });

  testWidgets('ProfileSyncNotReady says the same', (tester) async {
    await pump(tester);
    sync.notReady = true;
    await tap(tester, 'Bella');
    await tap(tester, 'Give Bella their own sync');
    await tap(tester, 'Give Bella their own sync');
    expect(find.text(_waits), findsOneWidget);
    expect(tile('Give Bella their own sync'), findsNothing);
    expect(focused(tester, 'Open Sync > Devices'), isTrue);
  });

  testWidgets('a Kids profile asks for the PIN first', (tester) async {
    await pump(tester);
    await pin.setPin('1234');
    await viewers.createProfile(name: 'Kid', colorIndex: 1, isRestricted: true);
    await tester.pumpAndSettle();
    await tap(tester, 'Kid');
    expect(find.text('Enter PIN'), findsOneWidget);
    expect(find.text('Give Kid their own sync'), findsNothing);
  });

  testWidgets('Devices: this device first; the parts for Bella there',
      (tester) async {
    await pump(tester);
    sync.choices['me'] =
        const SyncDeviceChoice(off: {SyncPart.sports}, profilesHidden: {});
    await tap(tester, 'Bella');
    await tap(tester, 'Devices');
    final rows = find.byType(TvMenuTile);
    expect(tester.widget<TvMenuTile>(rows.first).title, 'This device');
    expect(tile('Living room'), findsOneWidget);
    await tap(tester, 'This device');
    // Off for the whole device: shown off, says why, can't be turned on.
    final sports = find.byKey(const ValueKey('sync-profile-part-sports'));
    expect(tester.widget<TvSwitchListTile>(sports).value, isFalse);
    expect(find.text('Off for everyone on this device'), findsOneWidget);
    await tester.tap(sports);
    await tester.pumpAndSettle();
    expect(sync.choices['me']!.offFor, isEmpty);
    // Off for Bella only, then back on after the warning.
    final history = find.byKey(const ValueKey('sync-profile-part-history'));
    await tester.tap(history);
    await tester.pumpAndSettle();
    expect(sync.choices['me']!.offFor[bellaId()], {SyncPart.history});
    await tester.tap(history);
    await tester.pumpAndSettle();
    expect(
        find.text(
            "Bella's own Watch history on this device will be replaced by the synced one."),
        findsOneWidget);
    expect(focused(tester, 'Cancel'), isTrue);
    await tap(tester, 'Sync Watch history again');
    expect(sync.choices['me']!.offFor[bellaId()], isEmpty);
  });

  testWidgets('read-only when this device may not change it', (tester) async {
    await pump(tester);
    sync.editable = false;
    await tap(tester, 'Bella');
    await tap(tester, 'Devices');
    await tap(tester, 'Living room');
    expect(find.text('Change this on that device, or from the mother ship'),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sync-profile-part-history')));
    await tester.pumpAndSettle();
    expect(sync.choices['box']?.offFor ?? const {}, isEmpty);
  });

  testWidgets('Remove Bella from another device: confirm, Cancel focused',
      (tester) async {
    await pump(tester);
    sync.mother = true;
    await tap(tester, 'Bella');
    await tap(tester, 'Devices');
    await tap(tester, 'Living room');
    await tap(tester, 'Remove Bella from Living room');
    expect(focused(tester, 'Cancel'), isTrue);
    await tap(tester, 'Cancel');
    expect(sync.removed, isEmpty);
    await tap(tester, 'Remove Bella from Living room');
    await tap(tester, 'Remove Bella from Living room');
    expect(sync.removed, [('box', bellaId())]);
    // Back on Bella's devices.
    expect(find.text("Bella's devices"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Share on another TV: the code and its own words, no QR',
      (tester) async {
    await pump(tester);
    await tap(tester, 'Bella');
    await tap(tester, 'Share on another TV');
    expect(sync.shares, [bellaId()]);
    expect(
        find.text(
            'On the other TV: Settings > Sync > Add a profile from another home, then type this code.'),
        findsOneWidget);
    expect(find.text('1234 5678 9012 3456'), findsOneWidget);
    // A TV types it: a QR a phone reads as plain digits only confused.
    expect(find.byType(QrImageView), findsNothing);
    expect(find.text('Sync a phone? Scan the QR code'), findsNothing);
    expect(focused(tester, 'Done'), isTrue);
    await tap(tester, 'Done');
    // Sharing gave Bella her own sync: the key row now shows.
    expect(tile("Change Bella's key"), findsOneWidget);
    expect(focused(tester, 'Share on another TV'), isTrue);
  });

  testWidgets('Share waits for older devices like Give does', (tester) async {
    await pump(tester);
    sync.notReady = true;
    await tap(tester, 'Bella');
    await tap(tester, 'Share on another TV');
    expect(find.text(_waits), findsOneWidget);
    expect(tile('Share on another TV'), findsNothing);
    expect(focused(tester, 'Open Sync > Devices'), isTrue);
  });

  testWidgets("Change Bella's key asks first, Cancel focused", (tester) async {
    await pump(tester, bellaOwn: true);
    await tap(tester, 'Bella');
    await tap(tester, "Change Bella's key");
    expect(
        find.text(
            "Every TV Bella was shared to stops getting Bella's favourites and history. Bella's own devices keep working."),
        findsOneWidget);
    expect(focused(tester, 'Cancel'), isTrue);
    await tap(tester, 'Cancel');
    expect(sync.keys, isEmpty);
    await tap(tester, "Change Bella's key");
    await tap(tester, "Change Bella's key");
    expect(sync.keys, [bellaId()]);
  });

  testWidgets('a profile shared here: only Remove from this TV',
      (tester) async {
    await pump(tester);
    sync.sharedHere.add(bellaId());
    sync.notifyListeners();
    await tester.pumpAndSettle();
    expect(find.text('Shared from another home'), findsOneWidget);
    await tap(tester, 'Bella');
    expect(find.text('Shared from another home'), findsOneWidget);
    expect(tile('Devices'), findsNothing);
    expect(tile('Give Bella their own sync'), findsNothing);
    expect(tile('Share on another TV'), findsNothing);
    expect(focused(tester, 'Remove from this TV'), isTrue);
    await tap(tester, 'Remove from this TV');
    expect(focused(tester, 'Cancel'), isTrue);
    await tap(tester, 'Remove from this TV');
    expect(sync.removedHere, [bellaId()]);
    // Back on Profiles.
    expect(find.text('Profiles'), findsOneWidget);
  });

  testWidgets('Devices: a TV of another home has only Remove from that TV',
      (tester) async {
    await pump(tester, bellaOwn: true);
    sync.sharedTv = true;
    await tap(tester, 'Bella');
    await tap(tester, 'Devices');
    expect(find.text('Shared to another home'), findsOneWidget);
    await tap(tester, 'Grandma TV');
    expect(find.text('Remove Bella from that TV'), findsWidgets);
    expect(focused(tester, 'Cancel'), isTrue);
    await tap(tester, 'Remove Bella from that TV');
    expect(sync.removedShared, ['away']);
    expect(find.text("Bella's devices"), findsOneWidget);
  });

  testWidgets('Add a profile from another home: the code, then switch to it',
      (tester) async {
    await pump(tester, home: syncAddProfilePage());
    sync.toAdd = viewers.profiles.firstWhere((p) => p.name == 'Bella');
    expect(find.text('Add a profile from another home'), findsOneWidget);
    expect(tile('Use a recovery code'), findsNothing);
    // OK opens the gated field on a TV, then type.
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '1234567890123456');
    sync.badCode = true;
    await tap(tester, 'Add the profile');
    expect(
        find.text(
            'That code is wrong or has expired. Ask for a new one on the other TV.'),
        findsOneWidget);
    sync.badCode = false;
    await tap(tester, 'Add the profile');
    expect(sync.added, '1234567890123456');
    expect(find.text('Bella is on this TV now.'), findsOneWidget);
    expect(focused(tester, 'Cancel'), isTrue);
    await tester.tap(tile('Switch to Bella').last);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(viewers.active.name, 'Bella');
    expect(tester.takeException(), isNull);
  });

  Future<void> digits(WidgetTester tester, String pin) async {
    for (final d in pin.split('')) {
      await tester.sendKeyEvent(
          LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + int.parse(d)));
    }
    await tester.pumpAndSettle();
  }

  Future<String> kid(WidgetTester tester) async {
    await pin.setPin('1234');
    final k = await viewers.createProfile(
        name: 'Kid', colorIndex: 1, isRestricted: true);
    await tester.pumpAndSettle();
    return k.id;
  }

  testWidgets("a Kids profile's own PIN: give, change, remove", (tester) async {
    await pump(tester);
    final id = await kid(tester);
    await tap(tester, 'Kid');
    expect(find.text('Enter PIN'), findsOneWidget);
    await digits(tester, '1234');
    expect(
        find.text(
            "Asked when leaving Kid, on every TV. This home's PIN works too."),
        findsOneWidget);
    expect(find.text('None yet'), findsOneWidget);
    await tap(tester, 'Give Kid their own PIN');
    expect(find.text('Set a PIN'), findsOneWidget);
    await digits(tester, '5678');
    await digits(tester, '5678');
    expect(ParentalPin(sync.store, viewerId: id).hasOwnPin, isTrue);
    expect(tile("Change Kid's PIN"), findsOneWidget);
    expect(focused(tester, "Change Kid's PIN"), isTrue);
    await tap(tester, "Remove Kid's PIN");
    expect(focused(tester, 'Cancel'), isTrue);
    await tap(tester, "Remove Kid's PIN");
    expect(ParentalPin(sync.store, viewerId: id).hasOwnPin, isFalse);
    expect(tile('Give Kid their own PIN'), findsOneWidget);
  });

  testWidgets("a guardian opens the Kids profile's page without the PIN",
      (tester) async {
    await pump(tester);
    await kid(tester);
    sync.guardian = true;
    await tap(tester, 'Kid');
    expect(find.text('Enter PIN'), findsNothing);
    expect(tile('Give Kid their own PIN'), findsOneWidget);
  });

  testWidgets('Guardians: add one from this TV (no Kids), remove asks first',
      (tester) async {
    await pump(tester);
    final id = await kid(tester);
    sync.guardian = true;
    await tap(tester, 'Kid');
    await tap(tester, 'Guardians');
    expect(
        find.text(
            "A guardian can change what Kid may see, Kid's PIN and key, on any TV, without the PIN."),
        findsOneWidget);
    expect(focused(tester, 'Add a guardian'), isTrue);
    await tap(tester, 'Add a guardian');
    expect(tile('Main'), findsOneWidget);
    expect(tile('Bella'), findsOneWidget);
    expect(tile('Kid'), findsNothing);
    await tap(tester, 'Bella');
    expect(sync.addedGuardians, [(id, bellaId())]);
    expect(tile('Bella'), findsOneWidget);
    await tap(tester, 'Bella');
    expect(focused(tester, 'Cancel'), isTrue);
    await tap(tester, 'Remove Bella as a guardian');
    expect(sync.removedGuardians, [(id, 'g-${bellaId()}')]);
  });

  testWidgets('sharing a Kids profile without its own PIN: the PIN first',
      (tester) async {
    await pump(tester);
    await kid(tester);
    sync.guardian = true;
    await tap(tester, 'Kid');
    await tap(tester, 'Share on another TV');
    expect(find.text("Give Kid a PIN first: that home doesn't know yours."),
        findsOneWidget);
    expect(focused(tester, 'Give Kid their own PIN'), isTrue);
    await tap(tester, 'Give Kid their own PIN');
    await digits(tester, '5678');
    await digits(tester, '5678');
    // The share goes on by itself.
    expect(
        find.text(
            'On the other TV: Settings > Sync > Add a profile from another home, then type this code.'),
        findsOneWidget);
  });

  // Step 7: a person alone (one profile, no other device) never reads
  // "household".
  testWidgets('alone: no household on the cards or the profile page',
      (tester) async {
    await pump(tester, bella: false, others: false);
    expect(find.textContaining('household'), findsNothing);
    expect(find.text('Syncs with your devices'), findsOneWidget);
    await tap(tester, 'Main');
    expect(find.text('Syncs with your devices'), findsOneWidget);
    await tap(tester, 'Give Main their own sync');
    await tap(tester, 'Give Main their own sync');
    expect(tile('Sync Main with the others again'), findsOneWidget);
    expect(find.text('Their settings go back into the main sync.'),
        findsOneWidget);
    await tap(tester, 'Sync Main with the others again');
    expect(
        find.text(
            "Main's favourites, history and look go back into the main sync. Their own sync ends on every device."),
        findsOneWidget);
    expect(find.textContaining('household'), findsNothing);
  });

  testWidgets('one profile with another device: the household words',
      (tester) async {
    await pump(tester, bella: false);
    expect(find.text('Syncs with the household'), findsOneWidget);
  });
}
