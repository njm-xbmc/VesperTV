// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

// Profiles on this device (sync per device, Part 1; cillfog, Discord).

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/viewer_profile.dart';
import 'package:nox_iptv/screens/settings/profiles_here_screen.dart';
import 'package:nox_iptv/screens/settings/profiles_screen.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/utils/constants.dart';

import 'startup_profile_test.dart' show StartupFixture, card;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
            'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
            (_) async => const StandardMessageCodec().encodeMessage([null]));
  });

  test(
      'hidden here: out of the shown list, the one in use always in; the '
      'key never syncs or transfers', () async {
    final f = StartupFixture();
    await f.init(count: 3, active: 'main');
    addTearDown(f.dispose);
    expect(await f.viewers.setShownHere('p1', false), isTrue);
    expect(f.viewers.shownProfiles.map((p) => p.id), ['main', 'p2']);
    expect(f.viewers.profiles, hasLength(3), reason: 'data work sees all');
    expect(f.storage.getViewerProfilesHere().map((p) => p.id), ['main', 'p2']);
    const key = AppConstants.keyProfilesHiddenHere;
    expect(f.storage.exportForSync().containsKey(key), isFalse);
    expect(f.storage.exportForTransfer().containsKey(key), isFalse);
    expect(await f.viewers.setShownHere('p1', true), isTrue);
    expect(f.viewers.shownProfiles, hasLength(3));
  });

  test('the profile in use and the last shown one can\'t be hidden', () async {
    final f = StartupFixture();
    await f.init(count: 2, active: 'p1');
    addTearDown(f.dispose);
    expect(f.viewers.whyNotHide('p1'), 'active');
    expect(await f.viewers.setShownHere('p1', false), isFalse);
    // Main can be hidden.
    expect(await f.viewers.setShownHere('main', false), isTrue);
    expect(f.viewers.shownProfiles.map((p) => p.id), ['p1']);
  });

  test('one shown profile: Launch with profiles selector has nothing to ask',
      () async {
    final f = StartupFixture();
    await f.init(count: 2, active: 'main');
    addTearDown(f.dispose);
    expect(profileSelectorApplies(true, f.viewers), isTrue);
    await f.viewers.setShownHere('p1', false);
    expect(profileSelectorApplies(true, f.viewers), isFalse);
    expect(profileSelectorApplies(false, f.viewers), isFalse);
  });

  test(
      'a profile synced in from another device shows here by default '
      '(at the next launch)', () async {
    final f = StartupFixture();
    await f.init(count: 2, active: 'main');
    addTearDown(f.dispose);
    await f.viewers.setShownHere('p1', false);
    await f.storage.setViewerProfiles([
      ...f.storage.getViewerProfiles(),
      ViewerProfile(
          id: 'p9',
          name: 'New one',
          colorIndex: 1,
          isRestricted: false,
          createdAt: DateTime(2026)),
    ]);
    final next = ViewerProfileService(f.storage, f.manager, f.playback);
    addTearDown(next.dispose);
    expect(next.shownProfiles.map((p) => p.id), ['main', 'p9']);
  });

  test('the profile in use deleted elsewhere: the first one shown here',
      () async {
    final f = StartupFixture();
    await f.init(count: 3, active: 'p2');
    addTearDown(f.dispose);
    await f.storage.setProfilesHiddenHere({'main'});
    await f.storage.setViewerProfiles(
        f.storage.getViewerProfiles().where((p) => p.id != 'p2').toList());
    final next = ViewerProfileService(f.storage, f.manager, f.playback);
    addTearDown(next.dispose);
    expect(next.active.id, 'p1');
  });

  test('delete still goes to the sync and leaves the hidden list', () async {
    final dir = await Directory.systemTemp.createTemp('profiles_here_');
    addTearDown(() => dir.delete(recursive: true));
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(paths, (_) async => dir.path);
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(paths, null));
    final f = StartupFixture();
    await f.init(count: 3, active: 'main');
    addTearDown(f.dispose);
    await f.viewers.setShownHere('p2', false);
    expect(await f.viewers.deleteProfile('p2'), isTrue);
    final synced = f.storage.exportForSync()[AppConstants.keyViewerProfiles];
    expect(jsonEncode(synced), isNot(contains('"p2"')));
    expect(f.storage.getProfilesHiddenHere(), isEmpty);
  });

  test(
      'a join that gives a hidden profile the synced id: the list follows '
      'it by name', () async {
    final f = StartupFixture();
    await f.init(count: 2, active: 'main');
    addTearDown(f.dispose);
    await f.storage.setProfilesHiddenHere({'p1'});
    final joined = [
      ViewerProfile.main(),
      ViewerProfile(
          id: 'remote-1',
          name: 'Viewer 1',
          colorIndex: 1,
          isRestricted: false,
          createdAt: DateTime(2026)),
    ];
    await f.storage.applySyncChanges({
      AppConstants.keyViewerProfiles: {
        't': 's',
        'v': jsonEncode([for (final p in joined) p.toJson()]),
      },
    }, const {});
    expect(f.storage.getProfilesHiddenHere(), {'remote-1'});
  });

  testWidgets('Who is watching? lists only the profiles shown here',
      (tester) async {
    final f = StartupFixture();
    await f.init(count: 3, active: 'main');
    addTearDown(f.dispose);
    await f.viewers.setShownHere('p1', false);
    await tester.pumpWidget(f.picker());
    await tester.pump();
    expect(card('main'), findsOneWidget);
    expect(card('p2'), findsOneWidget);
    expect(card('p1'), findsNothing);
  });

  testWidgets('Settings > Profiles: Not on this device + Show here',
      (tester) async {
    final f = StartupFixture();
    await f.init(count: 3, active: 'main');
    addTearDown(f.dispose);
    await f.viewers.setShownHere('p1', false);
    await tester.binding.setSurfaceSize(const Size(1280, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(f.wrap(const ProfilesScreen()));
    await tester.pump();
    expect(find.text('Not on this device'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('not-here-p1')));
    await tester.pump();
    expect(f.viewers.isHiddenHere('p1'), isFalse);
    expect(find.text('Not on this device'), findsNothing);
  });

  testWidgets('the page refuses to hide the profile in use', (tester) async {
    final f = StartupFixture();
    await f.init(count: 2, active: 'main');
    addTearDown(f.dispose);
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(f.wrap(const ProfilesHereScreen()));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('here-main')));
    await tester.pump();
    expect(f.viewers.isHiddenHere('main'), isFalse);
    await tester.tap(find.byKey(const ValueKey('here-p1')));
    await tester.pump();
    expect(f.viewers.isHiddenHere('p1'), isTrue);
  });
}
