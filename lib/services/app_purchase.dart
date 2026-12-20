// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_store.dart';
import '../utils/desktop_platform.dart';

/// The archive uploaded to TestFlight / the App Store (ios-build.yml,
/// tvos-build.yml with testflight ticked: `--dart-define=VESPER_PAYWALL=true`).
const bool kPaywallBuild = bool.fromEnvironment('VESPER_PAYWALL');

/// The VesperTV subscription on the App Store builds (owner, 2026-12-15:
/// "free trials and subscriptions"). iPhone, iPad and Apple TV only, and only
/// in a build made for the App Store ([kAppStoreBinary]): Android, Windows,
/// Linux and Mac never ask for anything.
///
/// Two products, one universal purchase (the three share the bundle id):
/// [yearlyId], an auto-renewable subscription whose 7-day free trial is an
/// introductory offer set in App Store Connect, and [lifetimeId], a
/// non-consumable. Setup stays open (welcome, add a playlist, browse); a
/// video opening needs the trial, the subscription or Lifetime
/// ([allowsPlayback], called by `openDesktopStream`).
///
/// V-Musik fed by a V-Musik server (its own audio player, never through
/// `openDesktopStream`) stays open ON PURPOSE (owner, 2026-12-15: "it's okay
/// for VMusik ... I'm fine with people using this for free"). Don't gate it.
///
/// StoreKit 2 on the device decides (Swift `VesperPurchase` in both runners,
/// channel `vespertv/purchase`); no server. The last answer is kept on the
/// device ([cacheKey], never transferred or synced) so a launch with no
/// network keeps working, and asked again at each start, return to the app and
/// StoreKit change. Details: dev-notes/apple-purchase.md.
class AppPurchase extends ChangeNotifier {
  AppPurchase._();

  static final AppPurchase instance = AppPurchase._();

  static const yearlyId = 'app.vespertv.player.yearly';
  static const lifetimeId = 'app.vespertv.player.lifetime';
  static const productIds = [yearlyId, lifetimeId];

  /// The last entitlement StoreKit gave (JSON, device-only).
  static const cacheKey = 'vesper_purchase_state';

  /// Apple's standard licence agreement, the Terms of Use.
  static const termsUrl =
      'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/';
  static const privacyUrl = 'https://vespertv.app/privacy.html';

  /// A subscription whose renewal this device couldn't confirm (no network)
  /// stays on this long after its end date.
  static const offlineGrace = Duration(days: 3);

  /// Tests: act as an App Store build on an Apple device, or not.
  @visibleForTesting
  static bool? debugRequired;

  /// This build asks for the subscription: the TestFlight / App Store
  /// archive ([kPaywallBuild]) on an iPhone, iPad or Apple TV. The sideloaded
  /// .ipa (Game Room) is an App Store build too but never asks.
  static bool get required =>
      debugRequired ??
      (kAppStoreBinary && kPaywallBuild && (isAppleTv || isIosTarget));

  PurchaseBackend _backend = MethodChannelPurchaseBackend();

  @visibleForTesting
  set backend(PurchaseBackend value) => _backend = value;

  PurchaseEntitlement _entitlement = PurchaseEntitlement.none;
  bool _answered = false;
  bool _sandboxOpen = false;
  String? _environment;
  Future<String?>? _askingEnvironment;
  bool _started = false;
  Future<void>? _refreshing;
  AppLifecycleListener? _lifecycle;

  /// Shows the paywall (main.dart sets it: the root navigator).
  void Function()? showPaywall;
  bool _paywallOpen = false;

  PurchaseEntitlement get entitlement => _entitlement;

  /// StoreKit has answered at least once this run.
  bool get answered => _answered;

  /// Videos play: nothing is asked here, the trial / subscription /
  /// Lifetime is on, or [sandboxOpen].
  bool get unlocked =>
      !required || _entitlement.activeAt(DateTime.now()) || _sandboxOpen;

  /// TestFlight before App Store Connect sells anything (owner, 2026-12-15:
  /// the Paid Apps agreement waits for tax numbers, so StoreKit has no
  /// products and nobody could even start the trial): StoreKit's environment
  /// is the sandbox (AppTransaction, verified) AND the products can't be
  /// loaded (none, or an error) = the gate is open. Production never opens
  /// this way, and once the products load in the sandbox the normal gate and
  /// the sandbox's no-charge purchases apply again.
  bool get sandboxOpen => _sandboxOpen;

  /// Reads the kept answer, asks StoreKit, and listens for changes. Once.
  Future<void> start() async {
    if (!required || _started) return;
    _started = true;
    await _readCache();
    _backend.onChanged = () => unawaited(refresh());
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(refresh()));
    // Asked beside the entitlement, not after it (the gate waits for both).
    unawaited(_storeEnvironment());
    await refresh();
  }

  @visibleForTesting
  void debugReset() {
    _entitlement = PurchaseEntitlement.none;
    _answered = false;
    _sandboxOpen = false;
    _environment = null;
    _askingEnvironment = null;
    _started = false;
    _refreshing = null;
    _paywallOpen = false;
    _lifecycle?.dispose();
    _lifecycle = null;
    _backend = MethodChannelPurchaseBackend();
    showPaywall = null;
  }

  /// Asks StoreKit what this Apple account owns. With no answer (no network,
  /// StoreKit busy) the kept one stays.
  Future<void> refresh() => _refreshing ??= _refresh().whenComplete(() {
        _refreshing = null;
      });

  Future<void> _refresh() async {
    await _readEntitlement();
    await _checkSandbox();
  }

  Future<void> _readEntitlement() async {
    try {
      final fresh = await _backend.entitlement(productIds);
      _answered = true;
      final now = DateTime.now();
      if (!fresh.active && _entitlement.lapsedWithinGrace(now)) {
        // StoreKit answers from the device's own copy: a renewal made while
        // this device was offline isn't on it yet. A subscription that ran
        // out by its date (not a refund: those end before the date) stays on
        // for the grace.
        debugPrint('Purchase: StoreKit says nothing owned, the subscription '
            'ended ${_entitlement.expires!.toIso8601String()}: kept for the '
            'offline grace');
        return;
      }
      _set(fresh.withCheck(now));
      await _writeCache();
      debugPrint('Purchase: ${_entitlement.describe()}');
    } catch (e) {
      debugPrint('Purchase: StoreKit gave no answer ($e), '
          'keeping ${_entitlement.describe()}');
    }
  }

  /// [sandboxOpen]: only when nothing is owned, StoreKit says sandbox and
  /// the products don't load.
  Future<void> _checkSandbox() async {
    if (_entitlement.activeAt(DateTime.now()) ||
        await _storeEnvironment() != 'sandbox') {
      _setSandboxOpen(false);
      return;
    }
    var loaded = false;
    try {
      final sold = await _backend
          .products(productIds)
          .timeout(const Duration(seconds: 5));
      loaded = sold.isNotEmpty;
    } catch (_) {}
    _setSandboxOpen(!loaded);
  }

  void _setSandboxOpen(bool open) {
    if (open == _sandboxOpen) return;
    _sandboxOpen = open;
    debugPrint(open
        ? 'Purchase: products unavailable in sandbox: open (TestFlight)'
        : 'Purchase: products available in the sandbox: the gate is on');
    notifyListeners();
  }

  /// production / sandbox / xcode, null = unknown (asked again next time).
  /// One question at a time; a known answer is kept for the run.
  Future<String?> _storeEnvironment() async {
    final known = _environment;
    if (known != null) return known;
    final asking = _askingEnvironment ??= _askEnvironment();
    final env = await asking;
    if (identical(_askingEnvironment, asking)) _askingEnvironment = null;
    return _environment ??= env;
  }

  Future<String?> _askEnvironment() async {
    try {
      final answer =
          await _backend.environment().timeout(const Duration(seconds: 5));
      // "unknown|<why>": the Swift side found neither an AppTransaction nor
      // a receipt name it knows; the why goes in the Send log.
      if (answer != null && answer.startsWith('unknown|')) {
        debugPrint('Purchase: StoreKit environment unknown '
            '(${answer.substring(8)})');
        return null;
      }
      debugPrint('Purchase: StoreKit environment ${answer ?? 'unknown'}');
      return answer;
    } catch (e) {
      debugPrint('Purchase: StoreKit environment unknown ($e)');
      return null;
    }
  }

  /// `openDesktopStream`'s gate. Waits for StoreKit's first answer (up to
  /// 6 s) when nothing is known yet.
  Future<bool> allowsPlayback() async {
    if (unlocked) return true;
    if (!_answered) {
      try {
        await refresh().timeout(const Duration(seconds: 6));
      } catch (_) {}
    }
    return unlocked;
  }

  /// A video was refused: the paywall, once at a time.
  void askToSubscribe() {
    if (_paywallOpen) return;
    final show = showPaywall;
    if (show == null) return;
    show();
  }

  /// The paywall tells when it opens and closes ([askToSubscribe] doesn't
  /// stack a second one).
  void paywallShown(bool open) => _paywallOpen = open;

  Future<List<StoreProduct>> products() => _backend.products(productIds);

  Future<PurchaseOutcome> buy(String productId) async {
    final outcome = await _backend.buy(productId);
    debugPrint('Purchase: buy $productId = ${outcome.name}');
    if (outcome == PurchaseOutcome.done) await refresh();
    return outcome;
  }

  /// Restore Purchases: StoreKit asks the App Store again (may ask the
  /// viewer to sign in), then the entitlement is read. [RestoreResult.failed]
  /// = the App Store didn't answer (offline, sign-in cancelled).
  Future<RestoreResult> restore() async {
    var answer = 'failed';
    try {
      answer = await _backend.restore();
    } catch (e) {
      debugPrint('Purchase: restore failed ($e)');
    }
    await refresh();
    if (unlocked) return RestoreResult.restored;
    return switch (answer) {
      'done' => RestoreResult.nothing,
      // The viewer closed Apple's sign-in: nothing to say.
      'cancelled' => RestoreResult.cancelled,
      _ => RestoreResult.failed,
    };
  }

  /// False when purchases are turned off on this device (Screen Time).
  Future<bool> canPay() async {
    try {
      return await _backend.canPay();
    } catch (_) {
      return true;
    }
  }

  /// Apple's own Manage subscription sheet (iPhone / iPad). False where the
  /// system has none (Apple TV: Settings > Users and Accounts).
  Future<bool> manage() async {
    try {
      return await _backend.manage();
    } catch (_) {
      return false;
    }
  }

  @visibleForTesting
  void debugSetEntitlement(PurchaseEntitlement value) => _set(value);

  void _set(PurchaseEntitlement value) {
    if (value == _entitlement) return;
    _entitlement = value;
    notifyListeners();
  }

  Future<void> _readCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(cacheKey);
      if (raw == null) return;
      _set(PurchaseEntitlement.fromJson(
          jsonDecode(raw) as Map<String, dynamic>));
    } catch (_) {}
  }

  Future<void> _writeCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(cacheKey, jsonEncode(_entitlement.toJson()));
    } catch (_) {}
  }
}

/// What this Apple account owns, as StoreKit said it.
@immutable
class PurchaseEntitlement {
  const PurchaseEntitlement({
    required this.active,
    this.productId,
    this.lifetime = false,
    this.trial = false,
    this.expires,
    this.checked,
  });

  static const none = PurchaseEntitlement(active: false);

  final bool active;
  final String? productId;
  final bool lifetime;

  /// The subscription is in its free trial.
  final bool trial;

  /// The subscription's current period ends (renews or stops) then.
  final DateTime? expires;

  /// When StoreKit last answered.
  final DateTime? checked;

  /// Still on at [now]: Lifetime always; a subscription until its end date,
  /// plus [AppPurchase.offlineGrace] (a renewal this device hasn't heard of
  /// yet, with no network).
  bool activeAt(DateTime now) {
    if (!active) return false;
    if (lifetime) return true;
    final end = expires;
    if (end == null) return true;
    return now.isBefore(end.add(AppPurchase.offlineGrace));
  }

  /// A subscription (not Lifetime) that ran out by its date less than
  /// [AppPurchase.offlineGrace] ago.
  bool lapsedWithinGrace(DateTime now) {
    final end = expires;
    return active &&
        !lifetime &&
        end != null &&
        end.isBefore(now) &&
        now.isBefore(end.add(AppPurchase.offlineGrace));
  }

  PurchaseEntitlement withCheck(DateTime at) => PurchaseEntitlement(
      active: active,
      productId: productId,
      lifetime: lifetime,
      trial: trial,
      expires: expires,
      checked: at);

  factory PurchaseEntitlement.fromMap(Map<Object?, Object?> map) {
    final expires = map['expires'];
    return PurchaseEntitlement(
      active: map['active'] == true,
      productId: map['product'] as String?,
      lifetime: map['lifetime'] == true,
      trial: map['trial'] == true,
      expires: expires is num
          ? DateTime.fromMillisecondsSinceEpoch(expires.toInt())
          : null,
    );
  }

  factory PurchaseEntitlement.fromJson(Map<String, dynamic> json) {
    final checked = json['checked'];
    final base = PurchaseEntitlement.fromMap(json);
    return checked is num
        ? base.withCheck(DateTime.fromMillisecondsSinceEpoch(checked.toInt()))
        : base;
  }

  Map<String, dynamic> toJson() => {
        'active': active,
        if (productId != null) 'product': productId,
        if (lifetime) 'lifetime': true,
        if (trial) 'trial': true,
        if (expires != null) 'expires': expires!.millisecondsSinceEpoch,
        if (checked != null) 'checked': checked!.millisecondsSinceEpoch,
      };

  String describe() {
    if (!active) return 'nothing owned';
    if (lifetime) return 'Lifetime';
    return '${trial ? 'free trial' : 'subscription'}'
        '${expires == null ? '' : ' until ${expires!.toIso8601String()}'}';
  }

  @override
  bool operator ==(Object other) =>
      other is PurchaseEntitlement &&
      other.active == active &&
      other.productId == productId &&
      other.lifetime == lifetime &&
      other.trial == trial &&
      other.expires == expires;

  @override
  int get hashCode => Object.hash(active, productId, lifetime, trial, expires);
}

/// A product as StoreKit sells it in the viewer's store: price text and
/// period are Apple's, never written in the app.
@immutable
class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.price,
    this.name = '',
    this.subscription = false,
    this.periodUnit,
    this.periodValue = 1,
    this.trialUnit,
    this.trialValue = 0,
  });

  final String id;

  /// StoreKit's displayPrice ("$19.99", "19,99 €").
  final String price;
  final String name;
  final bool subscription;

  /// day / week / month / year.
  final String? periodUnit;
  final int periodValue;

  /// The free trial this account can still have (null = none).
  final String? trialUnit;
  final int trialValue;

  bool get hasTrial => trialUnit != null && trialValue > 0;

  factory StoreProduct.fromMap(Map<Object?, Object?> map) => StoreProduct(
        id: map['id'] as String? ?? '',
        price: map['price'] as String? ?? '',
        name: map['name'] as String? ?? '',
        subscription: map['kind'] == 'subscription',
        periodUnit: map['periodUnit'] as String?,
        periodValue: (map['periodValue'] as num?)?.toInt() ?? 1,
        trialUnit: map['trialUnit'] as String?,
        trialValue: (map['trialValue'] as num?)?.toInt() ?? 0,
      );
}

enum PurchaseOutcome { done, pending, cancelled, failed }

enum RestoreResult { restored, nothing, cancelled, failed }

/// StoreKit, or a fake in tests.
abstract class PurchaseBackend {
  /// StoreKit saw a transaction change (a renewal, a refund, a purchase
  /// made on another device of the account).
  VoidCallback? onChanged;

  /// Only [ids] count.
  Future<PurchaseEntitlement> entitlement(List<String> ids);
  Future<List<StoreProduct>> products(List<String> ids);
  Future<PurchaseOutcome> buy(String productId);

  /// 'done', 'cancelled' (Apple's sign-in closed) or 'failed' (the App
  /// Store didn't answer).
  Future<String> restore();
  Future<bool> manage();
  Future<bool> canPay();

  /// StoreKit's environment from the verified AppTransaction (else the
  /// receipt's file name): 'production', 'sandbox' (TestFlight, a sandbox
  /// account) or 'xcode'; null or 'unknown|<why>' = unknown.
  Future<String?> environment();
}

class MethodChannelPurchaseBackend extends PurchaseBackend {
  MethodChannelPurchaseBackend() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') onChanged?.call();
      return null;
    });
  }

  static const _channel = MethodChannel('vespertv/purchase');

  @override
  Future<PurchaseEntitlement> entitlement(List<String> ids) async {
    final map =
        await _channel.invokeMapMethod<Object?, Object?>('entitlement', ids);
    if (map == null) throw StateError('no answer');
    return PurchaseEntitlement.fromMap(map);
  }

  @override
  Future<List<StoreProduct>> products(List<String> ids) async {
    final list = await _channel.invokeListMethod<Object?>('products', ids);
    return [
      for (final item in list ?? const <Object?>[])
        if (item is Map) StoreProduct.fromMap(item),
    ];
  }

  @override
  Future<PurchaseOutcome> buy(String productId) async {
    final answer = await _channel.invokeMethod<String>('buy', productId);
    return switch (answer) {
      'done' => PurchaseOutcome.done,
      'pending' => PurchaseOutcome.pending,
      'cancelled' => PurchaseOutcome.cancelled,
      _ => PurchaseOutcome.failed,
    };
  }

  @override
  Future<String> restore() async =>
      await _channel.invokeMethod<String>('restore') ?? 'failed';

  @override
  Future<bool> canPay() async =>
      await _channel.invokeMethod<bool>('canPay') ?? true;

  @override
  Future<bool> manage() async =>
      await _channel.invokeMethod<bool>('manage') ?? false;

  @override
  Future<String?> environment() => _channel.invokeMethod<String>('environment');
}
