// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// Profile-first sync, step 8: a Kids profile's own PIN.

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/services/parental_pin.dart';
import 'package:nox_iptv/services/profile_keys.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
    await storage.setViewerProfiles([
      ViewerProfile.main(),
      ViewerProfile(
          id: 'kid',
          name: 'Kid',
          colorIndex: 1,
          isRestricted: true,
          createdAt: DateTime(2026)),
      ViewerProfile(
          id: 'wife',
          name: 'Wife',
          colorIndex: 2,
          isRestricted: false,
          createdAt: DateTime(2026)),
    ]);
    await ParentalPin(storage).setPin('1111');
  });

  test("the Kids profile in use asks its own PIN once it has one", () async {
    await storage.setActiveViewerId('kid');
    expect(await ParentalPin(storage).verify('1111'), isTrue,
        reason: 'no PIN of its own yet: the household PIN');
    final own = ParentalPin(storage, viewerId: 'kid');
    expect(own.hasOwnPin, isFalse);
    await own.setPin('2222');
    expect(own.hasOwnPin, isTrue);
    expect(storage.getParentalPin(), isNotNull, reason: 'household PIN kept');
    expect(await ParentalPin(storage).verify('2222'), isTrue);
    expect(await ParentalPin(storage).verify('1111'), isTrue,
        reason: "this home's PIN still opens it (a profile shared here "
            "must not lock this home out of its own TV)");
    expect(await ParentalPin(storage).verify('9999'), isFalse);

    // Another profile in use: the household's.
    await storage.setActiveViewerId('wife');
    expect(await ParentalPin(storage).verify('1111'), isTrue);
    expect(await ParentalPin(storage).verify('2222'), isFalse);

    // A guardian resets it: the household PIN again.
    await own.clearPin();
    await storage.setActiveViewerId('kid');
    expect(await ParentalPin(storage).verify('1111'), isTrue);
  });

  test("it is one of the profile's settings (it travels with the profile)",
      () async {
    await ParentalPin(storage, viewerId: 'kid').setPin('2222');
    await storage.setProfileGuardians('kid', [(id: 'abc', name: 'Dad')]);
    final keys = storage.exportForSync().keys;
    final pin =
        keys.firstWhere((k) => k.startsWith(AppConstants.keyProfilePin));
    expect(profileKeyOwner(pin), 'kid');
    final guardians =
        keys.firstWhere((k) => k.startsWith(AppConstants.keyProfileGuardians));
    expect(profileKeyOwner(guardians), 'kid');
    expect(storage.getProfileGuardians('kid').single.name, 'Dad');
  });
}
