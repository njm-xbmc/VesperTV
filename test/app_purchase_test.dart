// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/screens/purchase/paywall_screen.dart';
import 'package:nox_iptv/services/app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeStore extends PurchaseBackend {
  PurchaseEntitlement owned = PurchaseEntitlement.none;
  bool offline = false;
  List<StoreProduct> sold = const [
    StoreProduct(
        id: AppPurchase.yearlyId,
        price: r'$19.99',
        subscription: true,
        periodUnit: 'year',
        trialUnit: 'day',
        trialValue: 7),
    StoreProduct(id: AppPurchase.lifetimeId, price: r'$49.99'),
  ];
  final bought = <String>[];
  List<String>? asked;

  /// StoreKit's environment (AppTransaction); null = unknown.
  String? env = 'production';
  bool envFails = false;
  bool productsFail = false;
  int environmentAsks = 0;
  String restoreAnswer = 'done';
  int restores = 0;

  @override
  Future<PurchaseEntitlement> entitlement(List<String> ids) async {
    asked = ids;
    if (offline) throw StateError('offline');
    return owned;
  }

  @override
  Future<List<StoreProduct>> products(List<String> ids) async {
    if (productsFail) throw StateError('StoreKit: no products');
    return sold;
  }

  @override
  Future<String?> environment() async {
    environmentAsks++;
    if (envFails) throw StateError('no app transaction');
    return env;
  }

  @override
  Future<PurchaseOutcome> buy(String productId) async {
    bought.add(productId);
    owned = productId == AppPurchase.lifetimeId
        ? const PurchaseEntitlement(
            active: true, productId: AppPurchase.lifetimeId, lifetime: true)
        : PurchaseEntitlement(
            active: true,
            productId: productId,
            trial: true,
            expires: DateTime.now().add(const Duration(days: 7)));
    return PurchaseOutcome.done;
  }

  @override
  Future<String> restore() async {
    restores++;
    return restoreAnswer;
  }

  @override
  Future<bool> canPay() async => true;

  @override
  Future<bool> manage() async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _FakeStore store;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppPurchase.instance.debugReset();
    AppPurchase.debugRequired = true;
    store = _FakeStore();
    AppPurchase.instance.backend = store;
  });

  tearDown(() {
    AppPurchase.instance.debugReset();
    AppPurchase.debugRequired = null;
  });

  test('builds that never ask: always unlocked, StoreKit never asked',
      () async {
    AppPurchase.debugRequired = false;
    store.offline = true;
    await AppPurchase.instance.start();
    expect(AppPurchase.instance.unlocked, isTrue);
    expect(await AppPurchase.instance.allowsPlayback(), isTrue);
  });

  test('the real gate: only an App Store build on an Apple device', () {
    AppPurchase.debugRequired = null;
    // Tests are not an App Store build (no VESPER_APPSTORE define).
    expect(AppPurchase.required, isFalse);
  });

  test('nothing owned = playback refused, the paywall asked once', () async {
    var shown = 0;
    AppPurchase.instance.showPaywall = () {
      shown++;
      AppPurchase.instance.paywallShown(true);
    };
    await AppPurchase.instance.start();
    expect(await AppPurchase.instance.allowsPlayback(), isFalse);
    AppPurchase.instance.askToSubscribe();
    AppPurchase.instance.askToSubscribe();
    expect(shown, 1);
  });

  test('a trial / subscription / Lifetime opens playback and is kept',
      () async {
    store.owned = PurchaseEntitlement(
        active: true,
        productId: AppPurchase.yearlyId,
        trial: true,
        expires: DateTime.now().add(const Duration(days: 5)));
    await AppPurchase.instance.start();
    expect(await AppPurchase.instance.allowsPlayback(), isTrue);
    final prefs = await SharedPreferences.getInstance();
    final kept = jsonDecode(prefs.getString(AppPurchase.cacheKey)!) as Map;
    expect(kept['active'], isTrue);
    expect(kept['trial'], isTrue);
  });

  test('offline launch keeps the last answer', () async {
    SharedPreferences.setMockInitialValues({
      AppPurchase.cacheKey: jsonEncode(const PurchaseEntitlement(
              active: true, productId: AppPurchase.lifetimeId, lifetime: true)
          .toJson()),
    });
    store.offline = true;
    await AppPurchase.instance.start();
    expect(AppPurchase.instance.answered, isFalse);
    expect(await AppPurchase.instance.allowsPlayback(), isTrue);
  });

  test('StoreKit answering "nothing" replaces a kept subscription', () async {
    SharedPreferences.setMockInitialValues({
      AppPurchase.cacheKey: jsonEncode(PurchaseEntitlement(
              active: true,
              productId: AppPurchase.yearlyId,
              expires: DateTime.now().add(const Duration(days: 30)))
          .toJson()),
    });
    await AppPurchase.instance.start();
    expect(AppPurchase.instance.unlocked, isFalse);
  });

  test('a kept subscription ends after its date + the offline grace', () {
    final now = DateTime(2026, 12, 15);
    final sub = PurchaseEntitlement(
        active: true,
        productId: AppPurchase.yearlyId,
        expires: now.subtract(const Duration(days: 1)));
    expect(sub.activeAt(now), isTrue);
    expect(sub.activeAt(now.add(AppPurchase.offlineGrace)), isFalse);
    const lifetime = PurchaseEntitlement(active: true, lifetime: true);
    expect(lifetime.activeAt(now.add(const Duration(days: 3650))), isTrue);
  });

  test('a change StoreKit reports is read again', () async {
    await AppPurchase.instance.start();
    expect(AppPurchase.instance.unlocked, isFalse);
    store.owned = const PurchaseEntitlement(
        active: true, productId: AppPurchase.lifetimeId, lifetime: true);
    store.onChanged!();
    await Future<void>.delayed(Duration.zero);
    expect(AppPurchase.instance.unlocked, isTrue);
  });

  test('prices and periods come from StoreKit, never the app', () {
    final yearly = store.sold.first;
    expect(renewalText(yearly), r'$19.99 a year');
    expect(trialText(yearly), '7-day free trial');
    const twoYears =
        StoreProduct(id: 'x', price: '€30', periodUnit: 'year', periodValue: 2);
    expect(renewalText(twoYears), '€30');
  });

  Future<void> pumpPaywall(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: PaywallScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets('paywall: StoreKit prices, trial line, the remote walks it',
      (tester) async {
    await AppPurchase.instance.start();
    await pumpPaywall(tester);
    expect(find.text('Start the free trial'), findsOneWidget);
    expect(find.text(r'7-day free trial, then $19.99 a year.'), findsOneWidget);
    expect(find.text(r'Lifetime for $49.99'), findsOneWidget);
    expect(find.text('Restore Purchases'), findsOneWidget);
    expect(find.text('Manage subscription'), findsOneWidget);
    expect(find.text('Terms of Use'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);

    FocusNode? focused() => FocusManager.instance.primaryFocus;
    expect(focused()?.debugLabel, 'paywall-0');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(focused()?.debugLabel, 'paywall-1');
    for (var i = 0; i < 10; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
    }
    // Lands on the last one (Privacy Policy) and stays.
    expect(focused()?.debugLabel, 'paywall-5');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(focused()?.debugLabel, 'paywall-4');
  });

  testWidgets('paywall: the trial button buys the yearly subscription',
      (tester) async {
    await AppPurchase.instance.start();
    await pumpPaywall(tester);
    await tester.tap(find.byKey(const ValueKey('paywall-trial')));
    await tester.pump();
    await tester.pump();
    expect(store.bought, [AppPurchase.yearlyId]);
    expect(AppPurchase.instance.unlocked, isTrue);
    expect(find.text('Thank you! Enjoy VesperTV.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('paywall: Restore asks the App Store', (tester) async {
    await AppPurchase.instance.start();
    await pumpPaywall(tester);
    await tester.tap(find.byKey(const ValueKey('paywall-restore')));
    await tester.pump();
    await tester.pump();
    expect(store.restores, 1);
    expect(
        find.text('Nothing to restore on this Apple Account.'), findsOneWidget);
  });

  test('only VesperTV\'s own products are asked about', () async {
    await AppPurchase.instance.start();
    expect(store.asked, AppPurchase.productIds);
  });

  test('a subscription that ran out by its date: kept for the offline grace',
      () async {
    final ended = DateTime.now().subtract(const Duration(hours: 5));
    SharedPreferences.setMockInitialValues({
      AppPurchase.cacheKey: jsonEncode(PurchaseEntitlement(
              active: true, productId: AppPurchase.yearlyId, expires: ended)
          .toJson()),
    });
    await AppPurchase.instance.start();
    expect(AppPurchase.instance.unlocked, isTrue);
  });

  test('a refunded subscription (before its date) ends at once', () async {
    SharedPreferences.setMockInitialValues({
      AppPurchase.cacheKey: jsonEncode(PurchaseEntitlement(
              active: true,
              productId: AppPurchase.yearlyId,
              expires: DateTime.now().add(const Duration(days: 200)))
          .toJson()),
    });
    await AppPurchase.instance.start();
    expect(AppPurchase.instance.unlocked, isFalse);
  });

  test('restore: the App Store not answering is not "nothing to restore"',
      () async {
    await AppPurchase.instance.start();
    store.restoreAnswer = 'failed';
    expect(await AppPurchase.instance.restore(), RestoreResult.failed);
    store.restoreAnswer = 'cancelled';
    expect(await AppPurchase.instance.restore(), RestoreResult.cancelled);
    store.restoreAnswer = 'done';
    expect(await AppPurchase.instance.restore(), RestoreResult.nothing);
  });

  testWidgets('paywall: a gate request while one is open stacks nothing',
      (tester) async {
    var asked = 0;
    AppPurchase.instance.showPaywall = () => asked++;
    await AppPurchase.instance.start();
    await pumpPaywall(tester);
    AppPurchase.instance.askToSubscribe();
    expect(asked, 0);
  });

  testWidgets('paywall: a close button on iPhone / iPad', (tester) async {
    await AppPurchase.instance.start();
    await pumpPaywall(tester);
    expect(find.byKey(const ValueKey('paywall-close')), findsOneWidget);
  });

  group(
      'TestFlight before App Store Connect sells anything (owner, 2026-12-15)',
      () {
    late List<String> log;
    late DebugPrintCallback oldPrint;

    setUp(() {
      log = [];
      oldPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) => log.add(message ?? '');
    });

    tearDown(() => debugPrint = oldPrint);

    const openLine =
        'Purchase: products unavailable in sandbox: open (TestFlight)';

    test('sandbox + no products: videos play, the log says why', () async {
      store.env = 'sandbox';
      store.sold = const [];
      var shown = 0;
      AppPurchase.instance.showPaywall = () => shown++;
      await AppPurchase.instance.start();
      expect(AppPurchase.instance.sandboxOpen, isTrue);
      expect(await AppPurchase.instance.allowsPlayback(), isTrue);
      expect(shown, 0);
      expect(log, contains(openLine));
    });

    test('sandbox + StoreKit failing to load the products: open', () async {
      store.env = 'sandbox';
      store.productsFail = true;
      await AppPurchase.instance.start();
      expect(await AppPurchase.instance.allowsPlayback(), isTrue);
      expect(log, contains(openLine));
    });

    test('sandbox with the products loading: the normal gate, test purchases',
        () async {
      store.env = 'sandbox';
      await AppPurchase.instance.start();
      expect(AppPurchase.instance.sandboxOpen, isFalse);
      expect(await AppPurchase.instance.allowsPlayback(), isFalse);
      expect(log, isNot(contains(openLine)));
      expect(await AppPurchase.instance.buy(AppPurchase.yearlyId),
          PurchaseOutcome.done);
      expect(await AppPurchase.instance.allowsPlayback(), isTrue);
    });

    test('products that start loading later close the sandbox opening again',
        () async {
      store.env = 'sandbox';
      store.sold = const [];
      await AppPurchase.instance.start();
      expect(AppPurchase.instance.unlocked, isTrue);
      store.sold = const [
        StoreProduct(id: AppPurchase.lifetimeId, price: r'$49.99'),
      ];
      await AppPurchase.instance.refresh();
      expect(AppPurchase.instance.sandboxOpen, isFalse);
      expect(await AppPurchase.instance.allowsPlayback(), isFalse);
    });

    test('production with no products: gated exactly as before', () async {
      store.env = 'production';
      store.sold = const [];
      store.productsFail = true;
      await AppPurchase.instance.start();
      expect(AppPurchase.instance.sandboxOpen, isFalse);
      expect(await AppPurchase.instance.allowsPlayback(), isFalse);
      expect(log, isNot(contains(openLine)));
    });

    test('Xcode\'s StoreKit testing is not the sandbox: gated', () async {
      store.env = 'xcode';
      store.sold = const [];
      await AppPurchase.instance.start();
      expect(await AppPurchase.instance.allowsPlayback(), isFalse);
    });

    test('environment unknown (iOS 15, not verified, no answer): gated',
        () async {
      store.env = null;
      store.sold = const [];
      await AppPurchase.instance.start();
      expect(await AppPurchase.instance.allowsPlayback(), isFalse);
      store.envFails = true;
      await AppPurchase.instance.refresh();
      expect(await AppPurchase.instance.allowsPlayback(), isFalse);
      // Unknown is asked again; a known answer is kept for the run.
      store.envFails = false;
      store.env = 'sandbox';
      await AppPurchase.instance.refresh();
      expect(AppPurchase.instance.sandboxOpen, isTrue);
      final asks = store.environmentAsks;
      await AppPurchase.instance.refresh();
      expect(store.environmentAsks, asks);
    });

    test("'unknown|why' from Swift: gated, the why logged, asked again",
        () async {
      store.env = 'unknown|app transaction failed: x; no receipt URL';
      store.sold = const [];
      await AppPurchase.instance.start();
      expect(await AppPurchase.instance.allowsPlayback(), isFalse);
      expect(
          log.any((l) => l.contains('environment unknown '
              '(app transaction failed: x; no receipt URL)')),
          isTrue);
      // Never kept as an answer: the receipt fallback can still say sandbox.
      store.env = 'sandbox';
      await AppPurchase.instance.refresh();
      expect(AppPurchase.instance.sandboxOpen, isTrue);
    });

    test('something owned: the products are never asked for the opening',
        () async {
      store.env = 'sandbox';
      store.sold = const [];
      store.owned = const PurchaseEntitlement(
          active: true, productId: AppPurchase.lifetimeId, lifetime: true);
      await AppPurchase.instance.start();
      expect(AppPurchase.instance.sandboxOpen, isFalse);
      expect(AppPurchase.instance.unlocked, isTrue);
    });
  });

  group('the Swift channel contract', () {
    const channel = MethodChannel('vespertv/purchase');
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return switch (call.method) {
          'entitlement' => {
              'active': true,
              'product': AppPurchase.yearlyId,
              'lifetime': false,
              'trial': true,
              'expires': 1800000000000,
            },
          'products' => [
              {
                'id': AppPurchase.yearlyId,
                'price': r'$19.99',
                'name': 'Yearly',
                'kind': 'subscription',
                'periodUnit': 'year',
                'periodValue': 1,
                'trialUnit': 'day',
                'trialValue': 7,
              },
              {
                'id': AppPurchase.lifetimeId,
                'price': r'$49.99',
                'name': 'Lifetime',
                'kind': 'lifetime',
              },
            ],
          'buy' => 'pending',
          'restore' => 'cancelled',
          'canPay' => false,
          'manage' => false,
          'environment' => 'sandbox',
          _ => null,
        };
      });
    });

    tearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));

    test('names, arguments and answers match VesperPurchase', () async {
      final backend = MethodChannelPurchaseBackend();
      final e = await backend.entitlement(AppPurchase.productIds);
      expect(calls.last.arguments, AppPurchase.productIds);
      expect(e.active, isTrue);
      expect(e.trial, isTrue);
      expect(e.expires, DateTime.fromMillisecondsSinceEpoch(1800000000000));
      final products = await backend.products(AppPurchase.productIds);
      expect(products.first.subscription, isTrue);
      expect(products.first.hasTrial, isTrue);
      expect(products.last.subscription, isFalse);
      expect(await backend.buy(AppPurchase.yearlyId), PurchaseOutcome.pending);
      expect(calls.last.arguments, AppPurchase.yearlyId);
      expect(await backend.restore(), 'cancelled');
      expect(await backend.canPay(), isFalse);
      expect(await backend.manage(), isFalse);
      expect(await backend.environment(), 'sandbox');
      expect(calls.last.method, 'environment');
    });
  });
}
