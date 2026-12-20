// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../../services/app_purchase.dart';
import '../../utils/desktop_platform.dart';
import '../../widgets/glass_menu.dart';
import '../../widgets/mode_button.dart';
import '../../widgets/settings_scaffold.dart';

/// The VesperTV subscription page (App Store builds only, [AppPurchase]):
/// the yearly subscription with its free trial, Lifetime, Restore
/// Purchases, Manage subscription, the Terms of Use and the privacy policy
/// (App Review 3.1.2). Prices, periods and the trial come from StoreKit.
///
/// Opened by a video the gate refused, Settings > Help > VesperTV
/// subscription and the walkthrough's last page. The remote walks the
/// buttons with Up / Down (Left / Right in the links row); Back closes it.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  /// Pushes the page on [navigator] (the root one from the gate).
  static Future<void> open(NavigatorState navigator) =>
      navigator.push(MaterialPageRoute<void>(
          settings: const RouteSettings(name: 'paywall'),
          builder: (_) => const PaywallScreen()));

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  final _purchase = AppPurchase.instance;
  List<StoreProduct>? _products;
  bool _failed = false;
  bool _busy = false;

  /// Screen Time allows purchases (Apple: buy buttons off when it doesn't).
  bool _canPay = true;
  String? _note;

  /// The buttons in the order the remote walks them.
  final List<FocusNode> _nodes = [];

  @override
  void initState() {
    super.initState();
    // Every way in (the gate, Settings, the walkthrough): the gate never
    // stacks a second one.
    _purchase.paywallShown(true);
    _purchase.addListener(_changed);
    unawaited(_load());
  }

  @override
  void dispose() {
    _purchase.removeListener(_changed);
    _purchase.paywallShown(false);
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    setState(() {
      _failed = false;
      _products = null;
    });
    try {
      final products = await _purchase.products();
      final canPay = await _purchase.canPay();
      if (!mounted) return;
      setState(() {
        _products = products;
        _failed = products.isEmpty;
        _canPay = canPay;
        if (!canPay) {
          _note = tr('Purchases are turned off on this device (Screen Time).');
        }
      });
    } catch (e) {
      debugPrint('Purchase: products failed ($e)');
      if (mounted) setState(() => _failed = true);
    }
  }

  StoreProduct? _product(String id) {
    for (final p in _products ?? const <StoreProduct>[]) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> _buy(StoreProduct product) async {
    if (_busy || !_canPay) return;
    setState(() {
      _busy = true;
      _note = null;
    });
    final outcome = await _purchase.buy(product.id);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = switch (outcome) {
        PurchaseOutcome.done => tr('Thank you! Enjoy VesperTV.'),
        PurchaseOutcome.pending =>
          tr('Waiting for approval. VesperTV opens up once it is approved.'),
        PurchaseOutcome.cancelled => null,
        PurchaseOutcome.failed => tr('Something went wrong. Try again.'),
      };
    });
    if (outcome == PurchaseOutcome.done) _closeSoon();
  }

  Future<void> _restore() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _note = null;
    });
    final result = await _purchase.restore();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = switch (result) {
        RestoreResult.restored => tr('Thank you! Enjoy VesperTV.'),
        RestoreResult.nothing =>
          tr('Nothing to restore on this Apple Account.'),
        RestoreResult.cancelled => null,
        RestoreResult.failed =>
          tr('The App Store didn\'t answer. Check the network and try again.'),
      };
    });
    if (result == RestoreResult.restored) _closeSoon();
  }

  Future<void> _manage() async {
    final shown = await _purchase.manage();
    if (!shown && mounted) {
      setState(() => _note = isAppleTv
          ? tr(
              'On Apple TV: Settings > Users and Accounts > your account > Subscriptions.')
          : tr('Open Settings > your name > Subscriptions.'));
    }
  }

  void _closeSoon() {
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  /// iPhone / iPad open the page; Apple TV has no browser: a code to scan.
  Future<void> _openLink(String title, String url) async {
    if (!isAppleTv) {
      final opened =
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (opened || !mounted) return;
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xF0121212),
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(8),
              child: QrImageView(data: url, size: 180),
            ),
            const SizedBox(height: 12),
            Text(tr('Scan to read it on your phone'),
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 4),
            SelectableText(url,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(tr('Close')),
          ),
        ],
      ),
    );
  }

  FocusNode _node(int index) {
    while (_nodes.length <= index) {
      _nodes.add(FocusNode(debugLabel: 'paywall-${_nodes.length}'));
    }
    return _nodes[index];
  }

  void _step(int by, int count) {
    final focused = _nodes.indexWhere((n) => n.hasPrimaryFocus);
    if (focused < 0) {
      _node(0).requestFocus();
      return;
    }
    final next = (focused + by).clamp(0, count - 1);
    _nodes[next].requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final entitlement = _purchase.entitlement;
    final unlocked = _purchase.unlocked;
    final yearly = _product(AppPurchase.yearlyId);
    final lifetime = _product(AppPurchase.lifetimeId);

    // Buttons in remote order; [links] = how many of the last ones share a
    // row (Left / Right walk them too).
    final buttons = <Widget>[];
    var index = 0;
    Widget button(String label, VoidCallback onTap,
        {IconData? icon, Key? key}) {
      final node = _node(index);
      final first = index == 0;
      index++;
      return ModeButton(
        key: key,
        label: label,
        icon: icon,
        selected: false,
        autofocus: first,
        focusNode: node,
        onTap: _busy ? () {} : onTap,
      );
    }

    final lines = <Widget>[];
    if (unlocked) {
      lines.add(_line(statusText(context, entitlement), strong: true));
    }
    if (_products == null && !_failed) {
      lines.add(_line(tr('Loading prices…')));
    } else if (_failed) {
      lines.add(_line(tr(
          'The App Store didn\'t answer. Check the network and try again.')));
      buttons.add(button(tr('Try again'), _load, icon: Icons.refresh));
    } else if (!unlocked) {
      if (yearly != null) {
        final renewal = renewalText(yearly);
        if (yearly.hasTrial) {
          buttons.add(button(tr('Start the free trial'), () => _buy(yearly),
              icon: Icons.play_arrow, key: const ValueKey('paywall-trial')));
          // App Review 3.1.2: what is billed is the most prominent.
          lines.add(_line(
              tr('{trial}, then {renewal}.',
                  {'trial': trialText(yearly), 'renewal': renewal}),
              price: true));
        } else {
          buttons.add(button(
              tr('Subscribe for {renewal}', {'renewal': renewal}),
              () => _buy(yearly),
              icon: Icons.play_arrow,
              key: const ValueKey('paywall-yearly')));
        }
      }
      if (lifetime != null) {
        buttons.add(button(
            tr('Lifetime for {price}', {'price': lifetime.price}),
            () => _buy(lifetime),
            icon: Icons.all_inclusive,
            key: const ValueKey('paywall-lifetime')));
        lines.add(_line(tr('Lifetime: pay once, no renewals.')));
      }
    }
    buttons.add(button(tr('Restore Purchases'), _restore,
        icon: Icons.restore, key: const ValueKey('paywall-restore')));
    if (!entitlement.lifetime) {
      buttons.add(button(tr('Manage subscription'), _manage,
          icon: Icons.manage_accounts_outlined));
    }
    final terms = button(tr('Terms of Use'),
        () => _openLink(tr('Terms of Use'), AppPurchase.termsUrl));
    final privacy = button(tr('Privacy Policy'),
        () => _openLink(tr('Privacy Policy'), AppPurchase.privacyUrl));
    final count = index;

    return Scaffold(
      backgroundColor: Colors.black,
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
              _step(1, count),
          const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
              _step(-1, count),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () {
            if (_nodes[count - 2].hasPrimaryFocus) _step(1, count);
          },
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
            if (_nodes[count - 1].hasPrimaryFocus) _step(-1, count);
          },
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            const SettingsBackdrop(),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: GlassMenuSurface(
                      radius: 24,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.asset('assets/icon/icon_flat.png',
                                    width: 72,
                                    height: 72,
                                    excludeFromSemantics: true),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Semantics(
                              header: true,
                              child: Text(tr('VesperTV subscription'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(height: 8),
                            Text(
                                tr('Watch your own playlists, guide, Media Hub and Sports Trak on your iPhone, iPad and Apple TV.'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70)),
                            const SizedBox(height: 12),
                            ...lines,
                            const SizedBox(height: 14),
                            for (final b in buttons) ...[
                              b,
                              const SizedBox(height: 10),
                            ],
                            Row(
                              children: [
                                Expanded(child: terms),
                                const SizedBox(width: 10),
                                Expanded(child: privacy),
                              ],
                            ),
                            if (_busy)
                              const Padding(
                                padding: EdgeInsets.only(top: 14),
                                child: Center(
                                    child: SizedBox(
                                        width: 26,
                                        height: 26,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2.5))),
                              ),
                            if (_note != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(_note!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600)),
                              ),
                            const SizedBox(height: 14),
                            Text(tr('Payment is charged to your Apple Account. The subscription renews automatically unless it is cancelled at least 24 hours before the end of the period. Manage or cancel it in your Apple Account settings.'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Colors.white54, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // iPhone / iPad: a way out to tap (Apple TV: Menu).
            if (!isAppleTv)
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Focus(
                    canRequestFocus: false,
                    skipTraversal: true,
                    child: IconButton(
                      key: const ValueKey('paywall-close'),
                      tooltip: tr('Close'),
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _line(String text, {bool strong = false, bool price = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Text(text,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: strong || price ? Colors.white : Colors.white70,
                fontSize: price ? 19 : null,
                fontWeight: price
                    ? FontWeight.bold
                    : strong
                        ? FontWeight.w600
                        : FontWeight.normal)),
      );
}

/// "7-day free trial", from StoreKit's period.
String trialText(StoreProduct p) {
  final n = p.trialValue;
  return switch (p.trialUnit) {
    'week' => tr('{n}-week free trial', {'n': n}),
    'month' => tr('{n}-month free trial', {'n': n}),
    'year' => tr('{n}-year free trial', {'n': n}),
    _ => tr('{n}-day free trial', {'n': n}),
  };
}

/// "$19.99 a year", from StoreKit's price and period.
String renewalText(StoreProduct p) {
  if (p.periodValue != 1) return p.price;
  return switch (p.periodUnit) {
    'year' => tr('{price} a year', {'price': p.price}),
    'month' => tr('{price} a month', {'price': p.price}),
    'week' => tr('{price} a week', {'price': p.price}),
    _ => p.price,
  };
}

/// Settings and the paywall: what this account has.
String statusText(BuildContext context, PurchaseEntitlement e) {
  if (!e.active) return tr('Not subscribed');
  if (e.lifetime) return tr('Lifetime: thank you!');
  final end = e.expires;
  if (end == null) return tr('Subscribed');
  final date =
      MaterialLocalizations.of(context).formatMediumDate(end.toLocal());
  return e.trial
      ? tr('Free trial until {date}', {'date': date})
      : tr('Subscribed until {date}', {'date': date});
}
