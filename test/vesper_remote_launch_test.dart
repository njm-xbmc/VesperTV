import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nox_iptv/screens/vesper_remote/remote_launch.dart';
import 'package:nox_iptv/screens/vesper_remote/remote_shortcut.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/vesper_remote/remote_protocol.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/startup_routes.dart';
import 'package:nox_iptv/widgets/vesper_remote_parts.dart';

/// Vesper Remote's shortcut start and the page's parts. The owner's rule:
/// a shortcut never changes Settings > Open on.
void main() {
  group('the shortcut never changes Open on', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({
        AppConstants.keyStartSection: 'movies',
        AppConstants.keyShowClock: false,
      });
    });

    test('a remote-only start leaves the start section and its guard alone',
        () async {
      final storage = StorageService();
      await storage.init();
      final prefs = await SharedPreferences.getInstance();
      final before = prefs.getString(AppConstants.keyStartSection);
      final guard = prefs.getBool(AppConstants.keyStartSectionPending);

      final up = await RemoteLaunch.prepare(storage);

      expect(prefs.getString(AppConstants.keyStartSection), before);
      expect(prefs.getBool(AppConstants.keyStartSectionPending), guard);
      expect(prefs.getString(AppConstants.keyRemoteTv), isNull);
      up.prefs.dispose();
    });

    test('the next normal launch opens on the saved section', () async {
      final storage = StorageService();
      await storage.init();
      final up = await RemoteLaunch.prepare(storage);
      up.prefs.dispose();
      // A normal launch afterwards: a fresh start, as main.dart does it.
      final prefs = AppPreferences(storage);
      await prefs.init();
      final startup = StartupRoutes();
      startup.generate(
        preferences: prefs,
        storage: storage,
        rootBuilder: (_) => const SizedBox(),
        destinations: const {},
      );
      expect(startup.section, 'movies');
      expect(startup.takeRootSection(), 'movies');
      startup.dispose();
      prefs.dispose();
    });

    test('a shortcut launch is read once; nothing asked on a TV or computer',
        () async {
      var asked = 0;
      RemoteShortcut.debugTakeLaunch = () async {
        asked++;
        return asked == 1;
      };
      addTearDown(() => RemoteShortcut.debugTakeLaunch = null);
      expect(await RemoteShortcut.takeLaunch(), isTrue);
      expect(await RemoteShortcut.takeLaunch(), isFalse);
    });

    test('the shortcut tapped while the app runs: one handler, the open runs',
        () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final opened = <int>[];
      RemoteShortcut.listen(() => opened.add(1));
      // On the test host (a computer) the shortcuts don't exist: nothing
      // is listened to.
      if (!RemoteShortcut.here) {
        expect(opened, isEmpty);
        return;
      }
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
              'vespertv/remote_shortcut',
              const StandardMethodCodec()
                  .encodeMethodCall(const MethodCall('open')),
              (_) {});
      expect(opened, [1]);
    });
  });

  group('the pad', () {
    test('where a finger lands: four quarters and OK in the middle', () {
      const s = 200.0;
      expect(RemoteDpad.zoneAt(const Offset(100, 100), s), RemotePadZone.ok);
      expect(RemoteDpad.zoneAt(const Offset(100, 15), s), RemotePadZone.up);
      expect(RemoteDpad.zoneAt(const Offset(100, 185), s), RemotePadZone.down);
      expect(RemoteDpad.zoneAt(const Offset(15, 100), s), RemotePadZone.left);
      expect(RemoteDpad.zoneAt(const Offset(185, 100), s), RemotePadZone.right);
      // Off the ring: nothing.
      expect(RemoteDpad.zoneAt(const Offset(2, 2), s), isNull);
    });

    testWidgets('down when the finger lands, up when it lifts (a hold)',
        (tester) async {
      final events = <String>[];
      await tester.pumpWidget(MaterialApp(
        home: Center(
          child: RemoteDpad(
            size: 240,
            onDown: (z) => events.add('${z.name} down'),
            onUp: (z) => events.add('${z.name} up'),
          ),
        ),
      ));
      final pad = tester.getTopLeft(find.byType(RemoteDpad));
      final g = await tester.startGesture(pad + const Offset(120, 20));
      expect(events, ['up down']);
      await tester.pump(const Duration(milliseconds: 600));
      expect(events, ['up down']); // still held: the TV repeats
      await g.up();
      expect(events, ['up down', 'up up']);
      await tester.tap(find.text('OK'));
      expect(events.skip(2), ['ok down', 'ok up']);
      await tester.pumpAndSettle();
    });
  });

  group('the page parts', () {
    testWidgets('the now-on card crossfades to what the TV plays',
        (tester) async {
      Widget card(RemoteNow? now) => MaterialApp(
            home: Scaffold(
              body: RemoteNowCard(
                  now: now,
                  age: Stopwatch(),
                  tvName: 'Living room',
                  status: null),
            ),
          );
      await tester.pumpWidget(card(null));
      expect(find.text('Living room'), findsOneWidget);
      expect(find.text('Nothing is playing on the TV'), findsOneWidget);
      final now = DateTime.now().millisecondsSinceEpoch;
      await tester.pumpWidget(card(RemoteNow(
          kind: 'live',
          title: 'TSN 1',
          subtitle: 'NHL Hockey',
          startMs: now - 600000,
          endMs: now + 600000)));
      await tester.pump(const Duration(milliseconds: 100));
      // Both while it crossfades, then only the new one.
      expect(find.text('TSN 1'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.text('Nothing is playing on the TV'), findsNothing);
      expect(find.text('NHL Hockey'), findsOneWidget);
      expect(find.text('LIVE'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
        'a tap on the now-on card: full screen for a channel or a movie, '
        'never for nothing or V-Musik', (tester) async {
      var taps = 0;
      Widget card(RemoteNow? now) => MaterialApp(
            home: Scaffold(
              body: RemoteNowCard(
                  now: now,
                  age: Stopwatch(),
                  tvName: 'Living room',
                  status: null,
                  onTap: () => taps++),
            ),
          );
      for (final kind in ['live', 'catchup', 'movie']) {
        await tester.pumpWidget(card(RemoteNow(kind: kind, title: 'On $kind')));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.fullscreen), findsOneWidget, reason: kind);
        await tester.tap(find.text('On $kind'));
      }
      expect(taps, 3);
      await tester.pumpWidget(card(
          const RemoteNow(kind: 'music', title: 'A song', subtitle: 'Artist')));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.fullscreen), findsNothing);
      await tester.tap(find.text('A song'));
      await tester.pumpWidget(card(null));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Living room'));
      expect(taps, 3);
      expect(RemoteNowCard.canFullScreen(null), isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    test('the section tiles end with Settings, always, once', () {
      const tv = RemoteTab('TV', 'TV');
      const hub = RemoteTab('hub', 'Media Hub');
      expect(RemoteSectionTile.tilesFor([tv, hub]).map((t) => t.id),
          ['TV', 'hub', RemoteActions.settings]);
      // A TV that shows no tab at all: Settings is still there.
      expect(RemoteSectionTile.tilesFor(const []).map((t) => t.id),
          [RemoteActions.settings]);
      expect(
          RemoteSectionTile.tilesFor([tv, RemoteSectionTile.settings])
              .map((t) => t.id),
          ['TV', RemoteActions.settings]);
    });

    testWidgets('the Settings tile: its icon and name, a tap sends it',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(MaterialApp(
        home: Center(
          child: SizedBox(
            width: 90,
            child: RemoteSectionTile(
                tab: RemoteSectionTile.settings,
                lit: false,
                onTap: () => taps++),
          ),
        ),
      ));
      expect(find.text('Settings'), findsOneWidget);
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('the text box: every change goes out, the action key submits',
        (tester) async {
      final changed = <String>[];
      final submitted = <String>[];
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: RemoteTextBox(
            field: const RemoteField(
                id: 'f1', label: 'Search', action: 'search', value: 'the'),
            onChanged: changed.add,
            onSubmit: submitted.add,
            onClose: () {},
          ),
        ),
      ));
      await tester.pump();
      // The TV's text is there to carry on from.
      expect(find.text('the'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'the office');
      expect(changed, ['the office']);
      await tester.tap(find.widgetWithText(FilledButton, 'Search'));
      expect(submitted, ['the office']);
    });

    testWidgets('a password field shows dots, with an eye to show it',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: RemoteTextBox(
            field: const RemoteField(id: 'p', kind: 'password'),
            onChanged: (_) {},
            onSubmit: (_) {},
            onClose: () {},
          ),
        ),
      ));
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.obscureText, isTrue);
      expect(field.enableSuggestions, isFalse);
      await tester.tap(find.byIcon(Icons.visibility));
      await tester.pump();
      expect(tester.widget<TextField>(find.byType(TextField)).obscureText,
          isFalse);
    });
  });
}
