// Setup through a phone, the TV's side (phone_setup_screen.dart): the QR and
// the steps, the step the phone is on lit, "Use the remote instead" landing
// the walkthrough on that step, Finish ending on the walkthrough's last
// page, and nothing typed on the phone shown on the TV.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nox_iptv/screens/walkthrough/phone_setup.dart';
import 'package:nox_iptv/screens/walkthrough/phone_setup_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/epg_service.dart';
import 'package:nox_iptv/services/parental_pin.dart';
import 'package:nox_iptv/services/play_on_tv/play_on_tv.dart';
import 'package:nox_iptv/services/playback_service.dart';
import 'package:nox_iptv/services/playlist_manager.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/viewer_profile_service.dart';
import 'package:nox_iptv/services/vesper_remote/remote_protocol.dart';

import 'walkthrough_fake_host.dart';
import 'wide_guide_back_test.dart' show GuidePlaylist, GuideEpg;

void main() {
  late StorageService storage;
  late AppPreferences prefs;
  late GuidePlaylist playlists;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
    prefs = AppPreferences(storage);
    await prefs.init();
    playlists = GuidePlaylist(storage);
  });

  /// The walkthrough's page with a button that opens the setup screen.
  Future<FakeWalkthroughHost> pumpOpener(WidgetTester tester) async {
    tester.view.physicalSize = walkthroughTvSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final host = FakeWalkthroughHost();
    final playback = PlaybackService(storage, playlists);
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        ChangeNotifierProvider<AppPreferences>.value(value: prefs),
        ChangeNotifierProvider<PlaylistManager>.value(value: playlists),
        ChangeNotifierProvider<EpgService>.value(value: GuideEpg(storage)),
        ChangeNotifierProvider<PlaybackService>.value(value: playback),
        ChangeNotifierProvider<ViewerProfileService>.value(
            value: ViewerProfileService(storage, playlists, playback)),
        Provider<ParentalPin>.value(value: ParentalPin(storage)),
      ],
      child: MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(
                        builder: (_) => PhoneSetupScreen(
                            answers: host.answers,
                            link: () async =>
                                'http://10.0.0.64:47632/setup#tv.kid.key')))
                    .then((r) {
                  if (r is PhoneSetupResult) {
                    host.jumpTo(PhoneSetup.walkthroughPage[
                        r.finished ? PhoneSetup.finish : r.step]!);
                  }
                }),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return host;
  }

  testWidgets(
      'the QR, the steps, the phone\'s step lit; the remote takes over '
      'on it', (tester) async {
    final host = await pumpOpener(tester);
    expect(find.byKey(const ValueKey('phone-setup-qr')), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    for (final step in [
      PhoneSetup.language,
      PhoneSetup.mode,
      PhoneSetup.playlist,
      PhoneSetup.look,
      PhoneSetup.finish,
    ]) {
      expect(find.byKey(ValueKey('phone-setup-step-$step')), findsOneWidget);
    }
    // The phone goes to the playlist step: lit on the TV.
    final setup = PlayOnTv.instance.setupHost as PhoneSetup;
    await setup.ask(const RemoteSetupAsk(1, PhoneSetup.playlist, {}, go: true));
    await tester.pumpAndSettle();
    expect(setup.current, PhoneSetup.playlist);
    await tester.tap(find.text('Use the remote instead'));
    await tester.pumpAndSettle();
    expect(host.calls, ['jumpTo playlist']);
    expect(PlayOnTv.instance.setupHost, isNull,
        reason: 'a page that joins now is refused');
  });

  testWidgets(
      'Next on the language already picked: its check mark on the TV '
      '(owner, box 1315)', (tester) async {
    await pumpOpener(tester);
    final setup = PlayOnTv.instance.setupHost as PhoneSetup;
    Finder mark(String step) => find.descendant(
        of: find.byKey(ValueKey('phone-setup-step-$step')),
        matching: find.byIcon(Icons.check_circle));
    expect(mark(PhoneSetup.language), findsNothing);
    await setup
        .ask(const RemoteSetupAsk(1, PhoneSetup.language, {'next': true}));
    await setup.ask(const RemoteSetupAsk(2, PhoneSetup.mode, {}, go: true));
    await tester.pumpAndSettle();
    expect(mark(PhoneSetup.language), findsOneWidget);
    expect(mark(PhoneSetup.mode), findsNothing);
    await tester.tap(find.text('Use the remote instead'));
    await tester.pumpAndSettle();
  });

  testWidgets('a password typed on the phone never shows on the TV',
      (tester) async {
    await pumpOpener(tester);
    final setup = PlayOnTv.instance.setupHost as PhoneSetup;
    // The provider refuses (GuidePlaylist has no network): told on the phone.
    final answer = await tester
        .runAsync(() => setup.ask(const RemoteSetupAsk(2, PhoneSetup.playlist, {
              'kind': 'xtream',
              'name': 'Home',
              'server': 'http://provider.example',
              'user': 'me',
              'pass': 's3cret-pass',
            })));
    await tester.pumpAndSettle();
    expect(answer, isNotNull);
    expect(find.textContaining('s3cret-pass'), findsNothing);
    expect(find.textContaining('provider.example'), findsNothing);
    await tester.tap(find.text('Use the remote instead'));
    await tester.pumpAndSettle();
  });

  testWidgets('Finish on the phone: the walkthrough\'s last page',
      (tester) async {
    final host = await pumpOpener(tester);
    final setup = PlayOnTv.instance.setupHost as PhoneSetup;
    await setup.ask(const RemoteSetupAsk(3, PhoneSetup.finish, {}));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(host.calls, ['jumpTo finish']);
    expect(find.byKey(const ValueKey('phone-setup-qr')), findsNothing);
  });

  testWidgets('Back on the TV = the remote takes over', (tester) async {
    final host = await pumpOpener(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    await nav.maybePop();
    await tester.pumpAndSettle();
    expect(host.calls, ['jumpTo welcome']);
  });
}
