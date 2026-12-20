// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../screens/settings/remote_buttons_screen.dart'
    show addonInstallMessage;
import '../services/sports_helper.dart';
import '../widgets/top_notice_overlay.dart';

/// Owner, 2026-12-19: "make it more obvious for users to install [the
/// helper] when the connection gets refused: check if the helper is on and
/// if not say to install it". What a refusal behind a VPN needs.
enum VpnHelperNeed {
  /// Not a VPN block we can help with (no VPN on, not Android): the old
  /// message.
  none,

  /// The helper isn't installed: add it.
  install,

  /// An older helper (version 1, scores only) and V-Musik needs version 2.
  update,

  /// Installed, still refused: it's inside the VPN.
  leaveOut,
}

/// Which service refused: Sports Trak's scores or V-Musik's lookups.
enum VpnHelperFor { scores, music }

class VpnHelper {
  VpnHelper._();

  /// After [SportsHelper.refresh] and [SportsHelper.vpnOn].
  static VpnHelperNeed needFor(VpnHelperFor what, {required bool vpnOn}) {
    if (!SportsHelper.supported) return VpnHelperNeed.none;
    if (!SportsHelper.installed) {
      return vpnOn ? VpnHelperNeed.install : VpnHelperNeed.none;
    }
    if (what == VpnHelperFor.music && !SportsHelper.installedForMusic) {
      return VpnHelperNeed.update;
    }
    final through = what == VpnHelperFor.music
        ? SportsHelper.lastMusicViaHelper
        : SportsHelper.lastViaHelper;
    // Installed and the request still went through it: the helper is in the
    // VPN. Installed but not used (it failed, asked directly) with a VPN on:
    // the same advice.
    return through || vpnOn ? VpnHelperNeed.leaveOut : VpnHelperNeed.none;
  }

  /// Checks again (Android's installer returned, the VPN app changed).
  static Future<VpnHelperNeed> check(VpnHelperFor what) async {
    await SportsHelper.refresh();
    final vpn = await SportsHelper.vpnOn();
    return needFor(what, vpnOn: vpn);
  }

  static String message(VpnHelperFor what, VpnHelperNeed need) {
    final scores = what == VpnHelperFor.scores;
    return switch (need) {
      VpnHelperNeed.install => scores
          ? tr("Your VPN's address is blocked by the scores service. Add the free VesperTV VPN helper: it asks for the scores on your own connection, while VesperTV and your channels stay in the VPN. Then leave it out of the VPN in your VPN app.")
          : tr("Your VPN's address is blocked by the music service. Add the free VesperTV VPN helper: it looks songs up on your own connection, while VesperTV and your music stay in the VPN. Then leave it out of the VPN in your VPN app."),
      VpnHelperNeed.update => tr(
          'Your VPN helper only does scores. Update it so V-Musik can look songs up through it too.'),
      VpnHelperNeed.leaveOut => tr(
          "The VPN helper is installed but still inside the VPN. In your VPN app, leave VesperTV VPN helper out of the VPN: look for split tunneling, apps to bypass or exclude apps."),
      VpnHelperNeed.none => '',
    };
  }

  static String action(VpnHelperNeed need) => switch (need) {
        VpnHelperNeed.install => tr('Add the VPN helper'),
        VpnHelperNeed.update => tr('Update the VPN helper'),
        VpnHelperNeed.leaveOut => tr('Open VPN settings'),
        VpnHelperNeed.none => '',
      };

  /// The button: download + Android's installer, or the VPN settings.
  static Future<void> run(VpnHelperNeed need) async {
    switch (need) {
      case VpnHelperNeed.install || VpnHelperNeed.update:
        final message = addonInstallMessage(await SportsHelper.install());
        if (message != null) TopNotice.show(message);
      case VpnHelperNeed.leaveOut:
        if (!await SportsHelper.openVpnSettings()) {
          TopNotice.show(tr(
              'Open your VPN app and look for split tunneling (apps to bypass).'));
        }
      case VpnHelperNeed.none:
        break;
    }
  }
}

/// The V-Musik side: a dialog when the music service's bot check refused a
/// song with a VPN on. True when it was shown (the caller skips its notice).
Future<bool> showMusicVpnHelperPrompt(BuildContext context) async {
  final need = await VpnHelper.check(VpnHelperFor.music);
  if (need == VpnHelperNeed.none || !context.mounted) return false;
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(tr('Music refused on this VPN')),
      content: Text(VpnHelper.message(VpnHelperFor.music, need)),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tr('Not now'))),
        FilledButton(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(VpnHelper.action(need))),
      ],
    ),
  );
  if (go == true) unawaited(VpnHelper.run(need));
  return true;
}
