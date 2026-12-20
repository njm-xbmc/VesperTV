// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../services/viewer_profile_service.dart';
import '../../utils/tv_theme.dart';
import '../../widgets/settings_scaffold.dart';
import '../../widgets/top_notice_overlay.dart';
import '../../widgets/tv_switch_list_tile.dart';

/// Settings > Profiles (and Settings > Sync) > Profiles on this device
/// (cillfog, Discord: "a user profile can be synced between multiple devices
/// without every part of each device being synced"): which profiles this
/// device offers. Device-only; the hidden profiles' data keeps syncing
/// through this device. The profile in use and the last shown one stay.
class ProfilesHereScreen extends StatelessWidget {
  const ProfilesHereScreen({super.key});

  /// Two or more profiles: the page has something to choose.
  static bool offered(ViewerProfileService viewers) =>
      viewers.profiles.length > 1;

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ProfilesHereScreen()));

  /// Shows / hides [id] here, with the short reason when it can't hide.
  static Future<void> toggle(
      BuildContext context, String id, bool shown) async {
    final viewers = context.read<ViewerProfileService>();
    if (await viewers.setShownHere(id, shown)) return;
    final why = viewers.whyNotHide(id);
    TopNotice.show(why == 'locked'
        ? tr('Locked by the mother ship.')
        : why == 'active'
            ? tr(
                'The profile in use stays on this device. Switch to another one first.')
            : tr('At least one profile stays on this device.'));
  }

  @override
  Widget build(BuildContext context) {
    final viewers = context.watch<ViewerProfileService>();
    return withTvThemeIfNeeded(
      context,
      (context) => SettingsScaffold(
        title: tr('Profiles on this device'),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                  tr('Choose the profiles this device offers in "Who is watching?" and on Home. The others stay in the sync: their favourites and watch history keep syncing, and they can be shown here again at any time. A profile made on another device shows here from the next start.'),
                  style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              for (final p in viewers.profiles)
                TvSwitchListTile(
                  key: ValueKey('here-${p.id}'),
                  title: Text(p.displayName),
                  subtitle:
                      p.id == viewers.active.id ? Text(tr('In use now')) : null,
                  value: !viewers.isHiddenHere(p.id),
                  onChanged: (on) => toggle(context, p.id, on),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
