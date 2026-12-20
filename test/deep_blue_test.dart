// Settings > Appearance > Look > Deep blue (owner, 2026-12-18): the original
// look on a night-sky blue with golden stars, never with Frost or OLED black,
// and shooting stars that schedule nothing between them.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/app_preferences.dart';
import 'package:nox_iptv/services/profile_keys.dart';
import 'package:nox_iptv/services/storage_service.dart';
import 'package:nox_iptv/services/sync_parts.dart';
import 'package:nox_iptv/utils/constants.dart';
import 'package:nox_iptv/utils/deep_blue.dart';
import 'package:nox_iptv/utils/refined_finish.dart';
import 'package:nox_iptv/widgets/deep_blue_backdrop.dart';
import 'package:nox_iptv/widgets/phone_pill_bar.dart';
import 'package:nox_iptv/widgets/settings_scaffold.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<(AppPreferences, StorageService)> prefsOf() async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final prefs = AppPreferences(storage);
    await prefs.init();
    return (prefs, storage);
  }

  group('never with Frost or OLED black', () {
    test('on turns Frost off; off puts it back', () async {
      final (prefs, storage) = await prefsOf();
      prefs.setFrostTheme(true);
      prefs.setDeepBlue(true);
      expect(prefs.frostTheme, isFalse);
      expect(prefs.deepBlueOn, isTrue);
      expect(storage.getFrostTheme(), isFalse);
      prefs.setDeepBlue(false);
      expect(prefs.frostTheme, isTrue);
      expect(prefs.deepBlueOn, isFalse);
      expect(storage.getDeepBlueBefore(), '');
    });

    test('on turns OLED black off; off puts it back', () async {
      final (prefs, _) = await prefsOf();
      prefs.setOledBlack(true);
      prefs.setDeepBlue(true);
      expect(prefs.oledBlack, isFalse);
      expect(prefs.deepBlueOn, isTrue);
      prefs.setDeepBlue(false);
      expect(prefs.oledBlack, isTrue);
    });

    test('off with nothing turned off leaves Frost and OLED black off',
        () async {
      final (prefs, _) = await prefsOf();
      prefs.setDeepBlue(true);
      prefs.setDeepBlue(false);
      expect(prefs.frostTheme, isFalse);
      expect(prefs.oledBlack, isFalse);
    });

    test('Frost or OLED black on turns Deep blue off', () async {
      final (prefs, storage) = await prefsOf();
      prefs.setDeepBlue(true);
      prefs.setFrostTheme(true);
      expect(prefs.deepBlue, isFalse);
      expect(storage.getDeepBlue(), isFalse);
      // Frost off afterwards doesn't bring Deep blue back.
      prefs.setFrostTheme(false);
      expect(prefs.deepBlue, isFalse);
      prefs.setDeepBlue(true);
      prefs.setOledBlack(true);
      expect(prefs.deepBlue, isFalse);
      expect(prefs.deepBlueOn, isFalse);
    });

    test('saved per viewer, read back on load', () async {
      final (prefs, storage) = await prefsOf();
      prefs.setDeepBlue(true);
      final again = AppPreferences(storage);
      await again.init();
      expect(again.deepBlue, isTrue);
      expect(again.deepBlueOn, isTrue);
    });
  });

  test('a profile setting in the Look (appearance) part', () {
    expect(profileKeyNames, contains(AppConstants.keyDeepBlue));
    expect(profileKeyNames, contains(AppConstants.keyDeepBlueBefore));
    expect(syncPartOf(AppConstants.keyDeepBlue), SyncPart.appearance);
  });

  testWidgets('the night sky is painted once, the stars stay still',
      (tester) async {
    tester.view.physicalSize = const Size(960, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
        home: DeepBlue(
            on: true, child: DeepBlueBackdrop(shootingStars: false))));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('deep-blue-sky')), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump(const Duration(seconds: 30));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('Settings pages: the night sky without a scope, from the setting',
      (tester) async {
    final (prefs, _) = await prefsOf();
    prefs.setDeepBlue(true);
    await tester.pumpWidget(ChangeNotifierProvider.value(
        value: prefs,
        child: const MaterialApp(home: SettingsGradientBackground())));
    expect(find.byKey(const ValueKey('deep-blue-sky')), findsOneWidget);
    prefs.setDeepBlue(false);
    await tester.pump();
    expect(find.byKey(const ValueKey('deep-blue-sky')), findsNothing);
  });

  group('shooting stars', () {
    Finder streak() => find.byKey(const ValueKey('deep-blue-shooting-star'));

    testWidgets('one at a time, nothing scheduled between them',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ShootingStars()));
      await tester.pumpAndSettle();
      expect(streak(), findsNothing);
      expect(tester.binding.hasScheduledFrame, isFalse);
      // Before the first can come: no frames at all.
      for (var i = 0; i < 9; i++) {
        await tester.pump(const Duration(seconds: 1));
        expect(tester.binding.hasScheduledFrame, isFalse, reason: 'second $i');
      }
      // By 20 s one has started: frames while it runs, ~0.8 s.
      var seen = false;
      for (var i = 0; i < 12 && !seen; i++) {
        await tester.pump(const Duration(seconds: 1));
        seen = streak().evaluate().isNotEmpty;
      }
      expect(seen, isTrue);
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pump();
      expect(streak(), findsNothing);
      // Then quiet again until the next.
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pump(const Duration(seconds: 5));
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('covered (TickerMode off): none', (tester) async {
      await tester.pumpWidget(const MaterialApp(
          home: TickerMode(enabled: false, child: ShootingStars())));
      for (var i = 0; i < 45; i++) {
        await tester.pump(const Duration(seconds: 1));
        expect(streak(), findsNothing);
        expect(tester.binding.hasScheduledFrame, isFalse);
      }
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('another page on top: none', (tester) async {
      await tester.pumpWidget(MaterialApp(
          home: Builder(
              builder: (context) => Stack(children: [
                    const ShootingStars(),
                    TextButton(
                        onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                                builder: (_) => const Scaffold())),
                        child: const Text('open')),
                  ]))));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 45; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.byKey(const ValueKey('deep-blue-shooting-star'),
              skipOffstage: false),
          findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  // Round 2 (owner's 1354 photo): no grey-black boxes on the blue.
  group('read from the scope', () {
    Future<BuildContext> pump(WidgetTester tester,
        {required bool blue, bool refined = true}) async {
      late BuildContext ctx;
      await tester.pumpWidget(MaterialApp(
          theme: ThemeData(extensions: [RefinedFinish(enabled: refined)]),
          home: DeepBlue(
              on: blue,
              child: Builder(builder: (c) {
                ctx = c;
                return const SizedBox();
              }))));
      return ctx;
    }

    testWidgets('Refined finish glass: a see-through navy, not grey-black',
        (tester) async {
      final wash = Colors.white.withValues(alpha: 0.04);
      var ctx = await pump(tester, blue: true);
      final blue = RefinedFinish.surface(ctx, wash);
      expect(blue.a, closeTo(DeepBlue.panelAlpha, 0.01));
      expect(blue.b, greaterThan(blue.r));
      ctx = await pump(tester, blue: false);
      final off = RefinedFinish.surface(ctx, wash);
      expect(off.a, greaterThanOrEqualTo(0.78));
    });

    testWidgets('a box the remote is not on comes back as it was (no glass, '
        'no shadow), like OLED black', (tester) async {
      final box = BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(8));
      var ctx = await pump(tester, blue: true);
      expect(RefinedFinish.decorate(ctx, box), same(box));
      final focused = RefinedFinish.decorate(ctx, box, focused: true);
      expect(focused.boxShadow, isNotEmpty, reason: 'focus keeps its look');
      ctx = await pump(tester, blue: false);
      expect(RefinedFinish.decorate(ctx, box), isNot(same(box)));
    });

    testWidgets('the top pill: navy with its light edge, not grey glass',
        (tester) async {
      Future<Color?> pillColor(bool blue) async {
        await tester.pumpWidget(MaterialApp(
            home: DeepBlue(
                on: blue,
                child: const Center(
                    child: PhonePillShell(child: SizedBox(width: 200, height: 40))))));
        final box = tester
            .widgetList<Container>(find.descendant(
                of: find.byType(PhonePillShell),
                matching: find.byType(Container)))
            .map((c) => c.decoration)
            .whereType<BoxDecoration>()
            .first;
        return box.gradient == null ? box.color : null;
      }

      expect(await pillColor(true), DeepBlue.panelFill);
      expect(await pillColor(false), isNull, reason: 'the grey glass gradient');
    });
  });
}
