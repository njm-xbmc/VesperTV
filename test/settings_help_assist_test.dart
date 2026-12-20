import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/remote_assist/assist_helper_screen.dart';
import 'package:nox_iptv/screens/settings/settings_menu_screen.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/remote_assist/assist_host.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/utils/typing_pause.dart';
import 'package:nox_iptv/widgets/setting_row.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings > Help (owner, 1260: "the build version and number is now hidden
/// in the help page ... they should be one setting with a drop down"): the
/// version sits under the page's header where it is always in view, and
/// Remote assistance is one row: Get help / Help someone in a drop-down
/// (Android), or Help someone alone, opened straight away.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pump(WidgetTester tester,
      {Size size = const Size(960, 540),
      bool? canBeHelped,
      bool openHelp = true}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    AssistHost.debugSupported = canBeHelped;
    addTearDown(() => AssistHost.debugSupported = null);
    PackageInfo.setMockInitialValues(
        appName: 'VesperTV',
        packageName: 'com.nox.nox_iptv',
        version: '1.0.76',
        buildNumber: '1260',
        buildSignature: '');
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider.value(value: storage),
        ChangeNotifierProvider.value(value: prefs),
      ],
      child: const MaterialApp(home: SettingsMenuScreen()),
    ));
    await tester.pumpAndSettle();
    if (!openHelp) return;
    await tester.ensureVisible(find.widgetWithText(SettingRow, 'Help'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SettingRow, 'Help'));
    await tester.pumpAndSettle();
  }

  Rect rectOf(WidgetTester tester, Finder f) => tester.getRect(f);

  testWidgets('the version is in view without scrolling', (tester) async {
    await pump(tester, canBeHelped: true);
    final version = find.text('Version 1.0.76 (1260)');
    expect(version, findsOneWidget, reason: 'once: not again in the footer');
    expect(rectOf(tester, version).bottom, lessThan(540));
    // The footer keeps the bug address and credits.
    expect(find.text('Report any bugs or glitches to noxqcx@gmail.com'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reaching the last row brings the credits into view',
      (tester) async {
    await pump(tester, canBeHelped: true);
    // Right into the pane, then Down to the last row.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    // 14: the rows plus Reset VesperTV (extra presses stay on the last).
    for (var i = 0; i < 14; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    // The credits are the last text on the page: whole on screen.
    final credits = find.textContaining('Movie and TV artwork and data');
    expect(credits, findsOneWidget);
    expect(rectOf(tester, credits).bottom, lessThanOrEqualTo(540));
    expect(rectOf(tester, credits).top, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('one Remote assistance row: its drop-down has both entries',
      (tester) async {
    await pump(tester, canBeHelped: true);
    expect(find.text('Remote assistance'), findsOneWidget);
    expect(find.text('Help someone'), findsNothing, reason: 'not its own row');
    await tester.tap(find.widgetWithText(SettingRow, 'Remote assistance'));
    await tester.pumpAndSettle();
    expect(find.text('Get help'), findsOneWidget);
    expect(find.text('Help someone'), findsOneWidget);
    await tester.tap(find.text('Help someone'));
    await tester.pumpAndSettle();
    expect(find.byType(AssistHelperScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('where this device cannot be helped the row opens Help someone',
      (tester) async {
    await pump(tester, canBeHelped: false);
    expect(find.text('Remote assistance'), findsOneWidget);
    await tester.tap(find.widgetWithText(SettingRow, 'Remote assistance'));
    await tester.pumpAndSettle();
    expect(find.byType(AssistHelperScreen), findsOneWidget,
        reason: 'no menu of one');
    expect(find.text('Get help'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final canBeHelped in [true, false]) {
    testWidgets(
        'search finds it by "Help someone" (can be helped: $canBeHelped)',
        (tester) async {
      await pump(tester, canBeHelped: canBeHelped, openHelp: false);
      await tester.tap(find.widgetWithText(SettingRow, 'Search settings'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'help someone');
      // Results follow the text after a pause in typing (TypingWait).
      await tester.pump(TypingWait.defaultTextWait);
      await tester.pumpAndSettle();
      expect(
          find.widgetWithText(SettingRow, 'Remote assistance'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'remote');
      // Results follow the text after a pause in typing (TypingWait).
      await tester.pump(TypingWait.defaultTextWait);
      await tester.pumpAndSettle();
      expect(
          find.widgetWithText(SettingRow, 'Remote assistance'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
