import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_hdr/video_player_hdr.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:nox_iptv/screens/settings/settings_menu_screen.dart';
import 'package:nox_iptv/screens/vesper_ai/vesper_host.dart';
import 'package:nox_iptv/screens/vesper_remote/remote_tv_host.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/remote_buttons.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/services/vesper_remote/remote_fields.dart';
import 'package:nox_iptv/services/vesper_remote/remote_protocol.dart';

import 'wide_guide_back_test.dart' show GuidePlaylist, GuideEpg;

class _Player implements RemotePlayerTarget {
  @override
  void noSuchMethod(Invocation invocation) {}
}

class _Controller extends VideoPlayerHdrController {
  _Controller() : super.networkUrl(Uri.parse('https://example.com/live'));
}

/// A kids profile in use: Settings asks the PIN, which isn't given.
class _Locked extends ViewerProfileService {
  _Locked(super.storage, super.playlist, super.playback);
  int asked = 0;
  @override
  Future<bool> requireUnlock(BuildContext context) async {
    asked++;
    return false;
  }
}

/// Vesper Remote on the TV side: the phone's text into the TV's focused
/// field (phase 2), and the phone's tab order merged into the saved one.
void main() {
  Future<({TextEditingController controller, FocusNode node})> field(
    WidgetTester tester, {
    bool obscure = false,
    TextInputType? type,
    TextInputAction action = TextInputAction.search,
    String hint = 'Search',
    List<String>? changes,
    void Function(String)? onSubmitted,
  }) async {
    final controller = TextEditingController();
    final node = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(node.dispose);
    // A TvTextFieldGate's field before OK: read-only, no keyboard.
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: TextField(
          controller: controller,
          focusNode: node,
          readOnly: true,
          obscureText: obscure,
          keyboardType: type,
          textInputAction: action,
          decoration: InputDecoration(hintText: hint),
          onChanged: changes?.add,
          onSubmitted: onSubmitted,
        ),
      ),
    ));
    node.requestFocus();
    await tester.pump();
    return (controller: controller, node: node);
  }

  testWidgets('typing on the phone fills the TV field live, then Search',
      (tester) async {
    final changes = <String>[];
    String? submitted;
    final f = await field(tester,
        changes: changes, onSubmitted: (v) => submitted = v);
    final state = RemoteFields.focused()!;
    expect(state.kind, 'text');
    expect(state.label, 'Search');
    expect(state.action, 'search');
    expect(state.value, '');

    expect(RemoteFields.type(state.id, 'the off'), isTrue);
    await tester.pump();
    // What the phone sees next: the field's text.
    expect(RemoteFields.focused()!.value, 'the off');
    // Text for another field is dropped.
    expect(RemoteFields.type('another', 'x'), isFalse);
    expect(f.controller.text, 'the off');
    expect(RemoteFields.type(state.id, 'the office', submit: true), isTrue);
    await tester.pump();
    expect(f.controller.text, 'the office');
    expect(changes, ['the off', 'the office']);
    expect(submitted, 'the office');
  });

  testWidgets('a password field: dots on the phone, its text never sent',
      (tester) async {
    final f = await field(tester,
        obscure: true, hint: 'Password', action: TextInputAction.done);
    final state = RemoteFields.focused()!;
    expect(state.kind, 'password');
    expect(RemoteFields.type(state.id, 'hunter2'), isTrue);
    await tester.pump();
    expect(f.controller.text, 'hunter2');
    expect(RemoteFields.focused()!.value, '');
    expect(RemoteFields.focused()!.toJson().toString(),
        isNot(contains('hunter2')));
  });

  testWidgets('a number field says so; a one-line field gets no line break',
      (tester) async {
    final f = await field(tester, type: TextInputType.number, hint: 'PIN');
    final state = RemoteFields.focused()!;
    expect(state.kind, 'number');
    RemoteFields.type(state.id, '12\n34');
    await tester.pump();
    expect(f.controller.text, '12 34');
  });

  testWidgets('no field focused: nothing for the phone', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Text('no field')));
    expect(RemoteFields.focused(), isNull);
  });

  group('tab order from the phone', () {
    const saved = [
      'Home',
      'search',
      'multiview', // hidden on this TV: the phone never saw it
      'sports',
      'TV',
      'ondemand',
      'hub',
      'music',
    ];

    test('shown tabs take the phone\'s order, hidden ones keep their place',
        () {
      final order = ['TV', 'Home', 'search', 'sports', 'ondemand', 'hub'];
      expect(AppRemoteTvHost.mergeOrder(saved, order, ['music', 'recordings']),
          ['TV', 'Home', 'multiview', 'search', 'sports', 'ondemand', 'hub']);
    });

    test('a tab moved into More leaves the pill and joins More', () {
      final tabs = ['Home', 'search', 'TV', 'ondemand', 'hub', 'music'];
      final more = ['recordings', 'sports'];
      expect(AppRemoteTvHost.mergeOrder(saved, tabs, more),
          ['Home', 'search', 'multiview', 'TV', 'ondemand', 'hub', 'music']);
      expect(AppRemoteTvHost.mergeOrder(['recordings'], more, tabs),
          ['recordings', 'sports']);
    });
  });

  group('the now-on card and the Settings tile (box 1312)', () {
    late StorageService storage;
    late PlaybackService playback;
    late AppRemoteTvHost host;
    late List<String> ran;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
      final prefs = AppPreferences(storage);
      await prefs.init();
      playback = PlaybackService(storage, GuidePlaylist(storage));
      host = AppRemoteTvHost(
          navigatorKey: GlobalKey<NavigatorState>(),
          playback: playback,
          prefs: prefs,
          epg: GuideEpg(storage),
          profileName: () => 'Main',
          // An Android TV box, whatever computer runs the test.
          mpv: false,
          desktop: false);
      ran = [];
      RemoteButtons.instance.runner = (action) async => ran.add(action);
    });
    tearDown(() => RemoteButtons.instance.runner = null);

    test('the card: full screen on what plays', () async {
      playback.currentChannel = Channel(
          id: 'p::one',
          rawId: 'one',
          playlistId: 'p',
          name: 'TSN 1',
          group: 'Sports',
          url: 'https://example.com/live');
      playback.controller = _Controller();
      await host.action(RemoteActions.fullScreen);
      expect(ran, [RemoteActions.fullScreen]);
    });

    test('the card with nothing playing: nothing happens', () async {
      await host.action(RemoteActions.fullScreen);
      expect(ran, isEmpty);
      // A channel picked but no player yet (still opening): nothing either.
      playback.currentChannel = Channel(
          id: 'p::one',
          rawId: 'one',
          playlistId: 'p',
          name: 'TSN 1',
          group: 'Sports',
          url: 'https://example.com/live');
      await host.action(RemoteActions.fullScreen);
      expect(ran, isEmpty);
    });

    test('the card while the player is already full screen: nothing', () async {
      playback.currentChannel = Channel(
          id: 'p::one',
          rawId: 'one',
          playlistId: 'p',
          name: 'TSN 1',
          group: 'Sports',
          url: 'https://example.com/live');
      playback.controller = _Controller();
      final player = _Player();
      RemoteButtons.instance.registerPlayer(player);
      addTearDown(() => RemoteButtons.instance.unregisterPlayer(player));
      await host.action(RemoteActions.fullScreen);
      expect(ran, isEmpty);
    });

    test('the Settings tile opens Settings through the TV\'s own opener',
        () async {
      await host.action(RemoteActions.settings);
      expect(ran, [RemoteActions.settings]);
    });

    test('both are actions the TV takes from a phone', () {
      expect(RemoteActions.allowed, contains(RemoteActions.fullScreen));
      expect(RemoteActions.allowed, contains(RemoteActions.settings));
    });

    testWidgets(
        'no TV home (Sports Mode): Settings still asks the PIN, '
        'refused = no Settings', (tester) async {
      final viewers = _Locked(storage, GuidePlaylist(storage), playback);
      final key = GlobalKey<NavigatorState>();
      await tester
          .pumpWidget(ChangeNotifierProvider<ViewerProfileService>.value(
        value: viewers,
        child: MaterialApp(navigatorKey: key, home: const SizedBox()),
      ));
      final vesper = AppVesperHost(
          navigatorKey: key,
          playback: playback,
          prefs: AppPreferences(storage));
      expect(await vesper.openSection('settings'), isTrue);
      await tester.pumpAndSettle();
      expect(viewers.asked, 1);
      expect(find.byType(SettingsMenuScreen), findsNothing);
    });
  });

  test('the phone leaves out a TV-only "(press OK ...)" hint, not "(optional)"',
      () {
    expect(RemoteFields.phoneLabel('Search everything... (press OK to type)'),
        'Search everything...');
    expect(RemoteFields.phoneLabel('Tout rechercher… (OK pour écrire)'),
        'Tout rechercher…');
    expect(
        RemoteFields.phoneLabel('Password (optional)'), 'Password (optional)');
    expect(RemoteFields.phoneLabel('Name'), 'Name');
  });
}
