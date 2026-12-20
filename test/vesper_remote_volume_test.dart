// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nox_iptv/screens/vesper_remote/remote_tv_host.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/vesper_remote/remote_protocol.dart';

import 'wide_guide_back_test.dart' show GuidePlaylist, GuideEpg;

/// Vesper Remote's Volume - / + / Mute (owner, 2026-12-16).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('protocol', () {
    test('a TV offering volume says whose, its level and mute', () {
      const s =
          RemoteState(volume: 'system', volumeLevel: 40, volumeMuted: true);
      final back = RemoteState.fromJson(s.toJson());
      expect((back.volume, back.volumeLevel, back.volumeMuted),
          ('system', 40, true));
    });

    test('an older TV (no vo) shows no volume keys', () {
      final old = RemoteState.fromJson({'tabs': []});
      expect(old.volume, '');
      expect(const RemoteState().toJson().containsKey('vo'), isFalse);
      // Junk is ignored, a level is kept to 0-100.
      final odd = RemoteState.fromJson({'vo': 'loud', 'vl': 250});
      expect((odd.volume, odd.volumeLevel), ('', 100));
    });

    test('the actions are allowed', () {
      expect(
          RemoteActions.allowed,
          containsAll([
            RemoteActions.volumeUp,
            RemoteActions.volumeDown,
            RemoteActions.volumeMute,
          ]));
    });
  });

  group('the TV side', () {
    late StorageService storage;
    late AppPreferences prefs;
    final calls = <MethodCall>[];
    const channel = MethodChannel('vespertv/assist-test');

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
      prefs = AppPreferences(storage);
      await prefs.init();
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return {'level': 55, 'muted': false};
      });
    });

    AppRemoteTvHost host(
            {required bool mpv, required bool system, List<double>? saved}) =>
        AppRemoteTvHost(
          navigatorKey: GlobalKey<NavigatorState>(),
          playback: PlaybackService(storage, GuidePlaylist(storage)),
          prefs: prefs,
          epg: GuideEpg(storage),
          profileName: () => 'Main',
          channel: channel,
          mpv: mpv,
          desktop: false,
          systemVolume: system,
          restoreVolume: () => saved?.lastOrNull ?? 50,
          saveVolume: (v) => saved?.add(v),
        );

    testWidgets("Android TV box: the box's own volume", (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      final h = host(mpv: false, system: true);
      expect(h.state().volume, 'system');
      await h.action(RemoteActions.volumeUp);
      await h.action(RemoteActions.volumeDown);
      await h.action(RemoteActions.volumeMute);
      expect([for (final c in calls) (c.method, (c.arguments as Map)['dir'])],
          [('volume', 'up'), ('volume', 'down'), ('volume', 'mute')]);
      expect(h.state().volumeLevel, 55);
    });

    testWidgets("Apple TV / a computer: the player's volume, kept",
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      final saved = <double>[];
      final h = host(mpv: true, system: false, saved: saved);
      expect(h.state().volume, 'player');
      await h.action(RemoteActions.volumeUp);
      await h.action(RemoteActions.volumeUp);
      await h.action(RemoteActions.volumeDown);
      expect(saved, [55, 60, 55]);
      expect(h.state().volumeLevel, 55);
      // Never the box's volume.
      expect(calls, isEmpty);
      // Mute = VesperTV's sound.
      await h.action(RemoteActions.volumeMute);
      expect(h.state().volumeMuted, isTrue);
      expect(h.state().volumeLevel, 0);
      // Up from mute: the sound comes back one step louder.
      await h.action(RemoteActions.volumeUp);
      expect(h.state().volumeMuted, isFalse);
      expect(saved.last, 60);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('elsewhere: no volume offered', (tester) async {
      final h = host(mpv: false, system: false);
      expect(h.state().volume, '');
      await h.action(RemoteActions.volumeUp);
      expect(calls, isEmpty);
    });
  });
}
