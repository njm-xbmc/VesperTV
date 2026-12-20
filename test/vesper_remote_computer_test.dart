// Vesper Remote on a computer (a mini PC on a projector, used from the
// couch): the phone's keys become Flutter key events (Back = Esc, a held OK
// repeats), the window comes to the front and the screen stays on.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nox_iptv/screens/vesper_remote/remote_tv_host.dart';
import 'package:nox_iptv/screens/vesper_remote/web_remote_qr_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/desktop_back_key.dart';
import 'package:nox_iptv/services/play_on_tv/play_on_tv.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/vesper_remote/remote_key_injector.dart';
import 'package:nox_iptv/services/vesper_remote/remote_protocol.dart';
import 'package:nox_iptv/widgets/hold_to_activate.dart';

import 'wide_guide_back_test.dart' show GuidePlaylist, GuideEpg;

RemoteKeyInjector _computerKeys() =>
    RemoteKeyInjector(backIsEscape: true, repeatOk: true);

void main() {
  test('a computer takes a remote', () {
    expect(PlayOnTv.remoteHere, isTrue);
    expect(WebRemoteQrScreen.available, isTrue);
  },
      skip: Platform.isWindows || Platform.isLinux || Platform.isMacOS
          ? false
          : 'runs on a computer');

  testWidgets('Back is the Esc key: DesktopBackKey closes the page',
      (tester) async {
    final nav = GlobalKey<NavigatorState>();
    DesktopBackKey.install(nav);
    addTearDown(DesktopBackKey.reset);
    await tester.pumpWidget(
        MaterialApp(navigatorKey: nav, home: const Text('home')));
    nav.currentState!.push(MaterialPageRoute<void>(
        builder: (_) => const Focus(autofocus: true, child: Text('page'))));
    await tester.pumpAndSettle();
    final keys = _computerKeys();
    keys.down(RemoteKeys.back);
    await tester.pump(const Duration(seconds: 1));
    keys.up(RemoteKeys.back);
    await tester.pumpAndSettle();
    expect(find.text('page'), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(HardwareKeyboard.instance.physicalKeysPressed, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets("a screen's own Esc comes first", (tester) async {
    final nav = GlobalKey<NavigatorState>();
    DesktopBackKey.install(nav);
    addTearDown(DesktopBackKey.reset);
    var own = 0;
    await tester.pumpWidget(
        MaterialApp(navigatorKey: nav, home: const Text('home')));
    nav.currentState!.push(MaterialPageRoute<void>(
        builder: (_) => Focus(
            autofocus: true,
            onKeyEvent: (_, e) {
              if (e.logicalKey != LogicalKeyboardKey.escape) {
                return KeyEventResult.ignored;
              }
              if (e is KeyDownEvent) own++;
              return KeyEventResult.handled;
            },
            child: const Text('page'))));
    await tester.pumpAndSettle();
    _computerKeys().press(RemoteKeys.back);
    await tester.pumpAndSettle();
    expect(own, 1);
    expect(find.text('page'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('a tapped OK presses, a held OK is a hold', (tester) async {
    var taps = 0;
    var holds = 0;
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(MaterialApp(
        home: Material(
            child: HoldToActivate(
                onTap: () => taps++,
                onHold: () => holds++,
                child: InkWell(
                    focusNode: node,
                    onTap: () {},
                    child: const Text('channel'))))));
    node.requestFocus();
    await tester.pump();
    final keys = _computerKeys();
    keys.press(RemoteKeys.ok);
    await tester.pump(const Duration(seconds: 1));
    expect((taps, holds), (1, 0));
    keys.down(RemoteKeys.ok);
    await tester.pump(const Duration(milliseconds: 700));
    keys.up(RemoteKeys.ok);
    await tester.pump(const Duration(seconds: 1));
    expect((taps, holds), (1, 1));
    expect(keys.holding, 0);
    expect(HardwareKeyboard.instance.physicalKeysPressed, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  group('the computer as the TV', () {
    late AppRemoteTvHost host;
    late List<String> did;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      final prefs = AppPreferences(storage);
      await prefs.init();
      did = [];
      host = AppRemoteTvHost(
          navigatorKey: GlobalKey<NavigatorState>(),
          playback: PlaybackService(storage, GuidePlaylist(storage)),
          prefs: prefs,
          epg: GuideEpg(storage),
          profileName: () => 'Main',
          mpv: true,
          desktop: true,
          toFront: () async => did.add('front'),
          keepScreen: (on) async => did.add('screen $on'),
          keys: RemoteKeyInjector(
              backIsEscape: true,
              repeatOk: true,
              keyboard: HardwareKeyboard(),
              dispatch: (m) {
                final e = m.events.single;
                did.add('${e is KeyDownEvent ? 'down' : 'up'} '
                    '${e.logicalKey.keyLabel}');
                return true;
              }));
    });

    testWidgets('the first press brings the window up, once per connection',
        (tester) async {
      host.sessionsChanged(1);
      await host.key(RemoteKeys.down, RemoteKeyAction.press);
      await host.key(RemoteKeys.back, RemoteKeyAction.press);
      host.sessionsChanged(2);
      await host.key(RemoteKeys.ok, RemoteKeyAction.press);
      expect(did, [
        'screen true',
        'front',
        'down Arrow Down',
        'up Arrow Down',
        'down Escape',
        'up Escape',
        'down Enter',
        'up Enter',
      ]);
      did.clear();
      host.sessionsChanged(0);
      host.sessionsChanged(1);
      await host.key(RemoteKeys.up, RemoteKeyAction.down);
      await host.key(RemoteKeys.up, RemoteKeyAction.up);
      expect(did, [
        'screen false',
        'screen true',
        'front',
        'down Arrow Up',
        'up Arrow Up',
      ]);
      host.sessionsChanged(0);
    });
  });

  test('the QR code gets the home network, not a virtual adapter', () {
    const found = [
      ('vEthernet (WSL (Hyper-V firewall))', '172.20.0.1'),
      ('VirtualBox Host-Only Network', '192.168.56.1'),
      ('Ethernet', '192.168.1.20'),
    ];
    expect(PlayOnTv.pickLocalAddress(found, computer: true), '192.168.1.20');
    // A TV: as before, the first one.
    expect(PlayOnTv.pickLocalAddress(found, computer: false), '172.20.0.1');
    // Only virtual ones: still better than nothing.
    expect(PlayOnTv.pickLocalAddress([found.first], computer: true),
        '172.20.0.1');
    expect(PlayOnTv.pickLocalAddress(const [], computer: true), isNull);
  });

  testWidgets("a computer's QR screen speaks of the computer", (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: WebRemoteQrScreen(
            computer: true,
            link: () async => 'http://192.168.1.20:47632/remote#a.b.c')));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining("this computer's remote"), findsOneWidget);
    expect(find.textContaining('private networks'),
        Platform.isWindows ? findsOneWidget : findsNothing);
  });
}
