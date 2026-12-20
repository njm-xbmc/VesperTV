// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../services/app_preferences.dart';
import '../../../widgets/glass_filter_chip.dart';
import '../../../widgets/glass_menu.dart';
import '../../../widgets/hold_to_activate.dart';
import '../../../widgets/mode_button.dart';
import '../../../widgets/tv_dialog_option.dart';
import '../../settings/settings_catalog.dart';
import '../phone_setup_screen.dart';
import '../walkthrough_card.dart';
import '../walkthrough_step.dart';

/// The first page: what the walkthrough does, and the app's language
/// (Settings > Appearance > Language, the same list and setter).
class WelcomeStep extends WalkthroughStep {
  const WelcomeStep();

  @override
  String get id => 'welcome';

  @override
  String get section => 'start';

  @override
  Widget build(BuildContext context, WalkthroughHost host) {
    final prefs = context.watch<AppPreferences?>();
    return WalkthroughCard(
      hero: true,
      picture: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset('assets/icon/icon_flat.png',
            width: 72, height: 72, excludeFromSemantics: true),
      ),
      title: tr('Welcome to VesperTV'),
      body: tr(
          "I'll walk you through adding your playlist, setting it up and setting up the app. Any part can be skipped, and Back goes to the page before."),
      actions: [
        WalkthroughAction(tr("Let's start"), host.next, primary: true),
        // One QR: the whole walkthrough on the phone, each step here at
        // once (TV boxes, Apple TV, computers).
        if (PhoneSetupScreen.offered)
          WalkthroughAction(tr('Set up through my phone'),
              () => PhoneSetupScreen.open(context, host)),
        WalkthroughAction(tr('Not now'), host.back),
      ],
      child: prefs == null
          ? null
          : Center(
              child: SizedBox(
                width: 320,
                child: ModeButton(
                  key: const ValueKey('walkthrough-language'),
                  icon: Icons.translate,
                  label: '${tr('Language')}: '
                      '${SettingsCatalog.languageLabel(prefs.language)}',
                  selected: false,
                  onTap: () => pickWalkthroughLanguage(context, prefs),
                ),
              ),
            ),
    );
  }
}

/// The language list of Settings, applied at once: the walkthrough's pages
/// are drawn again in it (the page stays where it is).
Future<void> pickWalkthroughLanguage(
    BuildContext context, AppPreferences prefs) async {
  final picked = await showGlassMenu<String>(
    context: context,
    builder: (dialogContext) => SwallowHeldActivate(
      child: GlassMenuDialog(
        title: Text(tr('Language')),
        maxWidth: 420,
        children: [
          for (final (code, _) in SettingsCatalog.languages)
            TvDialogOption(
              autofocus: code == prefs.language,
              onPressed: () => Navigator.of(dialogContext).pop(code),
              child: GlassMenuChoice(
                  label: SettingsCatalog.languageLabel(code),
                  on: code == prefs.language),
            ),
        ],
      ),
    ),
  );
  if (picked == null || picked == prefs.language) return;
  await prefs.setLanguage(picked);
}
