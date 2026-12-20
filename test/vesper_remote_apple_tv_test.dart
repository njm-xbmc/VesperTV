// Vesper Remote on Apple TV: the phone's keys become Flutter key events in
// the app (RemoteKeyInjector), and the TV side reads mpv's player
// (AppRemoteTvHost(mpv: true)).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/screens/vesper_remote/remote_tv_host.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/desktop_mini_player.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/remote_buttons.dart' show RemoteButtons;
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/vesper_remote/remote_key_injector.dart';
import 'package:nox_iptv/services/vesper_remote/remote_protocol.dart';

import 'wide_guide_back_test.dart' show GuidePlaylist, GuideEpg;

/// A focused box that keeps every key event it gets.
Widget _catcher(List<KeyEvent> got, {FocusNode? node}) => MaterialApp(
      home: Focus(
        focusNode: node,
        autofocus: true,
        onKeyEvent: (_, e) {
          got.add(e);
          return KeyEventResult.handled;
        },
        child: const SizedBox.expand(),
      ),
    );

String _kinds(List<KeyEvent> got) => got
    .map((e) => switch (e) {
          KeyDownEvent() => 'd',
          KeyUpEvent() => 'u',
          KeyRepeatEvent() => 'r',
          _ => '?',
        })
    .join();

void main() {
  group('RemoteKeyInjector', () {
    testWidgets('a press reaches the focused widget as a key down then up',
        (tester) async {
      final got = <KeyEvent>[];
      await tester.pumpWidget(_catcher(got));
      await tester.pump();
      final keys = RemoteKeyInjector();
      keys.press(RemoteKeys.down);
      expect(_kinds(got), 'du');
      expect(got.first.logicalKey, LogicalKeyboardKey.arrowDown);
      expect(HardwareKeyboard.instance.physicalKeysPressed, isEmpty);
      expect(keys.holding, 0);
    });

    testWidgets('a held arrow repeats like a remote until its key-up',
        (tester) async {
      final got = <KeyEvent>[];
      await tester.pumpWidget(_catcher(got));
      await tester.pump();
      final keys = RemoteKeyInjector();
      keys.down(RemoteKeys.right);
      expect(HardwareKeyboard.instance.logicalKeysPressed,
          contains(LogicalKeyboardKey.arrowRight));
      await tester.pump(const Duration(milliseconds: 399));
      expect(_kinds(got), 'd');
      await tester.pump(const Duration(milliseconds: 1));
      expect(_kinds(got), 'dr');
      await tester.pump(const Duration(milliseconds: 100));
      expect(_kinds(got), 'drrr');
      keys.up(RemoteKeys.right);
      await tester.pump(const Duration(milliseconds: 200));
      expect(_kinds(got), 'drrru');
      expect(HardwareKeyboard.instance.physicalKeysPressed, isEmpty);
    });

    testWidgets('OK makes no repeats of its own (HeldOkRepeat does those)',
        (tester) async {
      final got = <KeyEvent>[];
      await tester.pumpWidget(_catcher(got));
      await tester.pump();
      final keys = RemoteKeyInjector();
      keys.down(RemoteKeys.ok);
      await tester.pump(const Duration(seconds: 1));
      keys.up(RemoteKeys.ok);
      expect(_kinds(got), 'du');
      expect(got.first.logicalKey, LogicalKeyboardKey.enter);
    });

    testWidgets('a stale OK left pressed no longer swallows OK (LOG-W4Z7VH)',
        (tester) async {
      final got = <KeyEvent>[];
      await tester.pumpWidget(_catcher(got));
      await tester.pump();
      // An Enter down whose key-up never came (the Siri Remote's own Select,
      // which reaches the app as Enter, or one the engine lost).
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter,
          physicalKey: PhysicalKeyboardKey.enter);
      got.clear();
      final keys = RemoteKeyInjector();
      for (var i = 0; i < 3; i++) {
        keys.press(RemoteKeys.ok);
      }
      // First press: the stale one let go, then down / up; then plain presses.
      expect(_kinds(got), 'udududu');
      expect(got.whereType<KeyDownEvent>(), hasLength(3));
      expect(HardwareKeyboard.instance.physicalKeysPressed, isEmpty);
      expect(keys.notes(), 'OK 3, dropped 0, stale cleared 1');
    });

    testWidgets('a stale key held under another logical key is let go with it',
        (tester) async {
      final got = <KeyEvent>[];
      await tester.pumpWidget(_catcher(got));
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.select,
          physicalKey: PhysicalKeyboardKey.enter);
      got.clear();
      final keys = RemoteKeyInjector();
      keys.press(RemoteKeys.ok);
      expect(_kinds(got), 'udu');
      expect(got.first.logicalKey, LogicalKeyboardKey.select);
      expect(got[1].logicalKey, LogicalKeyboardKey.enter);
      expect(HardwareKeyboard.instance.physicalKeysPressed, isEmpty);
    });

    testWidgets(
        "OK presses an ordinary button under Apple's default shortcuts "
        '(owner, 1321: Media Hub, More, half of Settings)', (tester) async {
      var pressed = 0;
      final node = FocusNode();
      await tester.pumpWidget(MaterialApp(
          home: Center(
              child: ElevatedButton(
                  focusNode: node,
                  onPressed: () => pressed++,
                  child: const Text('More')))));
      node.requestFocus();
      await tester.pump();
      final keys = RemoteKeyInjector();
      keys.press(RemoteKeys.ok);
      await tester.pump();
      expect(pressed, 1);
      node.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('a lost key-up: the next down lets ours go and presses again',
        (tester) async {
      final got = <KeyEvent>[];
      await tester.pumpWidget(_catcher(got));
      await tester.pump();
      final keys = RemoteKeyInjector();
      keys.down(RemoteKeys.ok);
      // Its up never arrived; the next tap.
      keys.down(RemoteKeys.ok);
      keys.up(RemoteKeys.ok);
      expect(_kinds(got), 'dudu');
      expect(keys.holding, 0);
      expect(HardwareKeyboard.instance.physicalKeysPressed, isEmpty);
      expect(keys.notes(), 'OK 2, dropped 0, stale cleared 1');
    });

    testWidgets('releaseAll lets every held key go', (tester) async {
      final got = <KeyEvent>[];
      await tester.pumpWidget(_catcher(got));
      await tester.pump();
      final keys = RemoteKeyInjector();
      keys.down(RemoteKeys.up);
      keys.down(RemoteKeys.fastForward);
      expect(keys.holding, 2);
      keys.releaseAll();
      expect(keys.holding, 0);
      expect(_kinds(got), 'dduu');
      expect(HardwareKeyboard.instance.physicalKeysPressed, isEmpty);
      await tester.pump(const Duration(seconds: 1));
      expect(_kinds(got), 'dduu');
    });

    testWidgets('a key-up with no key down sends nothing', (tester) async {
      final got = <KeyEvent>[];
      await tester.pumpWidget(_catcher(got));
      await tester.pump();
      RemoteKeyInjector().up(RemoteKeys.down);
      expect(got, isEmpty);
    });

    testWidgets('Back is a popRoute, as Menu sends it: the top page closes',
        (tester) async {
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(MaterialApp(
          navigatorKey: nav, home: const Text('home', key: Key('home'))));
      nav.currentState!.push(MaterialPageRoute<void>(
          builder: (_) => const Text('page', key: Key('page'))));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('page')), findsOneWidget);
      final keys = RemoteKeyInjector();
      // The navigation channel's listener runs outside the test's fake
      // clock, as the engine's messages do.
      await tester.runAsync(() async {
        keys.down(RemoteKeys.back);
        keys.up(RemoteKeys.back);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('page')), findsNothing);
      expect(find.byKey(const Key('home')), findsOneWidget);
      expect(HardwareKeyboard.instance.physicalKeysPressed, isEmpty);
    });

    test('key codes: the phone\'s keys map, the rest is dropped', () {
      expect(RemoteKeyInjector.keyOf(RemoteKeys.playPause)?.logical,
          LogicalKeyboardKey.mediaPlayPause);
      expect(RemoteKeyInjector.keyOf(RemoteKeys.channelUp)?.logical,
          LogicalKeyboardKey.channelUp);
      expect(RemoteKeyInjector.keyOf(RemoteKeys.rewind)?.logical,
          LogicalKeyboardKey.mediaRewind);
      expect(RemoteKeyInjector.keyOf(7)?.logical, LogicalKeyboardKey.digit0);
      expect(RemoteKeyInjector.keyOf(7)?.physical, PhysicalKeyboardKey.digit0);
      expect(RemoteKeyInjector.keyOf(8)?.physical, PhysicalKeyboardKey.digit1);
      expect(RemoteKeyInjector.keyOf(16)?.logical, LogicalKeyboardKey.digit9);
      expect(RemoteKeyInjector.keyOf(16)?.physical, PhysicalKeyboardKey.digit9);
      // Home / power / volume never reach the TV (RemoteKeys.allowed).
      expect(RemoteKeyInjector.keyOf(3), isNull);
      expect(RemoteKeyInjector.keyOf(26), isNull);
      expect(RemoteKeyInjector.keyOf(24), isNull);
    });
  });

  group('the TV side on Apple TV (mpv)', () {
    late AppRemoteTvHost host;
    late List<String> sent;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      final prefs = AppPreferences(storage);
      await prefs.init();
      sent = [];
      host = AppRemoteTvHost(
          navigatorKey: GlobalKey<NavigatorState>(),
          playback: PlaybackService(storage, GuidePlaylist(storage)),
          prefs: prefs,
          epg: GuideEpg(storage),
          profileName: () => 'Main',
          mpv: true,
          desktop: false,
          keys: RemoteKeyInjector(
              keyboard: _RecordingKeyboard(sent),
              dispatch: (_) => true,
              back: () async => sent.add('back')));
    });
    tearDown(() => DesktopMiniPlayer.instance.channel.value = null);

    test('keys go to the injector, never the Android channel', () async {
      await host.key(RemoteKeys.down, RemoteKeyAction.down);
      await host.key(RemoteKeys.down, RemoteKeyAction.up);
      await host.key(RemoteKeys.back, RemoteKeyAction.press);
      expect(sent, ['down arrowDown', 'up arrowDown', 'back']);
    });

    test('nothing playing: no now-on card, the card does nothing', () async {
      expect(host.state().now, isNull);
      await host.action(RemoteActions.fullScreen);
    });

    test('the preview\'s channel is the now-on card', () {
      DesktopMiniPlayer.instance.channel.value = Channel(
          id: 'p::one',
          rawId: 'one',
          playlistId: 'p',
          name: 'TSN 1',
          group: 'Sports',
          url: 'https://example.com/live');
      final now = host.state().now;
      expect(now?.kind, 'live');
      expect(now?.title, 'TSN 1');
      expect(host.state().section, isNot('player'));
      expect(RemoteButtons.instance.player, isNull);
    });
  });
}

/// HardwareKeyboard that only notes what it's given (the host test checks
/// the routing, not Flutter's dispatch).
class _RecordingKeyboard extends HardwareKeyboard {
  _RecordingKeyboard(this.sent);
  final List<String> sent;
  final _down = <PhysicalKeyboardKey, LogicalKeyboardKey>{};

  @override
  Set<PhysicalKeyboardKey> get physicalKeysPressed => _down.keys.toSet();

  @override
  LogicalKeyboardKey? lookUpLayout(PhysicalKeyboardKey physicalKey) =>
      _down[physicalKey];

  @override
  bool handleKeyEvent(KeyEvent event) {
    final name = event.logicalKey.debugName ?? '';
    final key = name.isEmpty
        ? ''
        : name[0].toLowerCase() + name.substring(1).replaceAll(' ', '');
    if (event is KeyDownEvent) {
      _down[event.physicalKey] = event.logicalKey;
      sent.add('down $key');
    } else if (event is KeyUpEvent) {
      _down.remove(event.physicalKey);
      sent.add('up $key');
    }
    return false;
  }
}
