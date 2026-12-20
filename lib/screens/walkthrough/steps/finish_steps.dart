// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../services/app_preferences.dart';
import '../../../services/app_purchase.dart';
import '../../../utils/app_store.dart';
import '../../purchase/paywall_screen.dart';
import '../../settings/remote_tips_screen.dart';
import '../walkthrough_card.dart';
import '../walkthrough_step.dart';

/// "You're all set": where things are, then Done = the app on Startup >
/// Open on (the host's finish; main.dart opens it).
class FinishStep extends WalkthroughStep {
  const FinishStep();

  @override
  String get id => 'finish';

  @override
  String get section => 'finish';

  @override
  Widget build(BuildContext context, WalkthroughHost host) {
    final prefs = context.watch<AppPreferences?>();
    final lines = <(IconData, String)>[
      if (AppPurchase.required && !AppPurchase.instance.unlocked)
        (
          Icons.workspace_premium_outlined,
          tr('Videos play with the VesperTV subscription. Start the free trial with Subscription below, or later from Settings > Help.')
        ),
      (
        Icons.settings_outlined,
        tr('Everything you set here is in Settings, to change any time.')
      ),
      if (!appStoreBuild && (prefs?.isTelevision ?? false))
        (
          Icons.settings_remote_outlined,
          tr('Every hold menu and remote shortcut: Settings > Help > Remote tips (a code to open on your phone).')
        ),
      if (prefs?.vesperShortcut ?? false)
        (
          Icons.auto_awesome,
          tr('Ask Vesper: say or type what you want, like "play the hockey game" or "make the text bigger". Vesper AI is with the tabs.')
        ),
      (
        Icons.replay,
        tr('Run this again: Settings > Help > Setup walkthrough.')
      ),
    ];
    return WalkthroughCard(
      celebrate: true,
      picture: Icon(Icons.check_circle_outline,
          size: 64, color: Theme.of(context).colorScheme.primary),
      title: tr("You're all set"),
      body: tr('Enjoy VesperTV.'),
      actions: [
        WalkthroughAction(tr('Done'), host.finish, primary: true),
        if (AppPurchase.required && !AppPurchase.instance.unlocked)
          WalkthroughAction(
              tr('Subscription'),
              () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const PaywallScreen()))),
        if (!appStoreBuild && (prefs?.isTelevision ?? false))
          WalkthroughAction(
              tr('Remote tips'),
              () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const RemoteTipsScreen()))),
        WalkthroughAction(tr('Back'), host.back),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (icon, text) in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon,
                      size: 20, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(text,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 14, height: 1.3)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
