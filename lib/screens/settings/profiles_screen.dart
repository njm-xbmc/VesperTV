import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/l10n.dart';
import '../../services/app_preferences.dart';
import '../../services/viewer_profile_service.dart';
import '../../utils/tv_theme.dart';
import '../../widgets/settings_scaffold.dart';
import '../../widgets/tv_menu_tile.dart';
import '../../widgets/tv_switch_list_tile.dart';
import '../../widgets/profile_card.dart';
import 'profile_editor_screen.dart';
import 'profiles_here_screen.dart';

class ProfilesScreen extends StatelessWidget {
  const ProfilesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final viewers = context.watch<ViewerProfileService>();
    final prefs = context.watch<AppPreferences>();
    final hidden = [
      for (final p in viewers.profiles)
        if (viewers.isHiddenHere(p.id)) p,
    ];
    return withTvThemeIfNeeded(
        context,
        (context) => SettingsScaffold(
            title: tr('Profiles'),
            body: SingleChildScrollView(
                child: Column(children: [
              for (final (index, profile) in viewers.shownProfiles.indexed)
                TvMenuTile(
                    autofocus: index == 0,
                    leading: ProfilePortrait(
                        profile: profile, width: 44, height: 58),
                    title: profile.displayName,
                    subtitle: profile.isRestricted ? tr('Kids profile') : null,
                    trailing: profile.id == viewers.active.id
                        ? const Icon(Icons.check_circle)
                        : null,
                    onTap: () => openProfileEditor(context, profile.id)),
              // Profiles on this device: hidden here, still in the sync.
              if (hidden.isNotEmpty) ...[
                Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Text(tr('Not on this device'),
                        style: const TextStyle(color: Colors.white70))),
                for (final profile in hidden)
                  TvMenuTile(
                      key: ValueKey('not-here-${profile.id}'),
                      leading: ProfilePortrait(
                          profile: profile, width: 44, height: 58),
                      title: profile.displayName,
                      subtitle: tr('Show here'),
                      onTap: () =>
                          ProfilesHereScreen.toggle(context, profile.id, true)),
              ],
              if (ProfilesHereScreen.offered(viewers))
                TvMenuTile(
                    icon: Icons.devices,
                    title: tr('Profiles on this device'),
                    onTap: () => ProfilesHereScreen.open(context)),
              TvMenuTile(
                  icon: Icons.add,
                  title: tr('Add Profile'),
                  onTap: () async {
                    if (!await viewers.requireUnlock(context) ||
                        !context.mounted) {
                      return;
                    }
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AddProfileScreen()));
                  }),
              // Was in Settings > General > Startup (owner, 2026-11-09:
              // it belongs with the profiles). Device-only.
              TvSwitchListTile(
                title: Text(tr('Launch with profiles selector')),
                subtitle: Text(tr(
                    'Choose a profile after the splash, before the app opens. Applies from the next start.')),
                value: prefs.launchWithProfiles,
                onChanged: prefs.setLaunchWithProfiles,
              ),
            ]))));
  }
}
