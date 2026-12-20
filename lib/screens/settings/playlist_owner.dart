// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../services/playlist_manager.dart';
import '../../services/viewer_profile_service.dart';
import '../../utils/tv_theme.dart';
import '../../widgets/setting_row.dart';
import '../../widgets/settings_scaffold.dart';
import '../../widgets/tv_menu_tile.dart';

// Profile-first sync, step 5 (owner + cillfog, 2026-12-17): a playlist can
// belong to one profile. Only that profile sees it, and when that profile
// has its own sync the playlist goes with it.

/// Everyone in this home (no owner) in [pickPlaylistOwner]'s answers.
const String kPlaylistForEveryone = '';

/// "Who is this playlist for?": one row per answer, [selected] focused.
/// Pops the profile id, [kPlaylistForEveryone], or null for Back.
Future<String?> pickPlaylistOwner(BuildContext context,
        {required List<(String, String)> options, required String selected}) =>
    Navigator.of(context).push<String>(MaterialPageRoute(
        builder: (_) =>
            _PlaylistOwnerPage(options: options, selected: selected)));

/// Add Playlist, after a new playlist is saved (only with 2+ profiles):
/// Everyone in this home (the default, focused) or Just me.
Future<void> askPlaylistOwner(
    BuildContext context, PlaylistManager playlists, String playlistId) async {
  final viewers = context.read<ViewerProfileService?>();
  if (viewers == null || viewers.profiles.length < 2) return;
  final me = viewers.active;
  final picked = await pickPlaylistOwner(context,
      selected: kPlaylistForEveryone,
      options: [
        (kPlaylistForEveryone, tr('Everyone in this home')),
        (me.id, tr('Just me ({name})', {'name': me.displayName})),
      ]);
  if (picked == null || picked == kPlaylistForEveryone) return;
  await playlists.setPlaylistOwner(playlistId, picked);
}

/// Playlist Manager > a playlist: Belongs to (Everyone / a profile). Only
/// with 2+ profiles.
class PlaylistOwnerRow extends StatelessWidget {
  const PlaylistOwnerRow({super.key, required this.playlistId});
  final String playlistId;

  @override
  Widget build(BuildContext context) {
    final viewers = context.watch<ViewerProfileService?>();
    final playlists = context.watch<PlaylistManager>();
    if (viewers == null || viewers.profiles.length < 2) {
      return const SizedBox.shrink();
    }
    final owner = playlists.playlistOwner(playlistId);
    final name =
        viewers.profiles.where((p) => p.id == owner).firstOrNull?.displayName;
    return SettingRow(
      key: const ValueKey('playlist-owner'),
      icon: Icons.person_pin_outlined,
      title: tr('Belongs to'),
      subtitle: name ?? tr('Everyone in this home'),
      trailing: const SettingValue(),
      onTap: () async {
        final picked = await pickPlaylistOwner(context,
            selected: owner ?? kPlaylistForEveryone,
            options: [
              (kPlaylistForEveryone, tr('Everyone in this home')),
              for (final p in viewers.profiles) (p.id, p.displayName),
            ]);
        if (picked == null) return;
        await playlists.setPlaylistOwner(
            playlistId, picked == kPlaylistForEveryone ? null : picked);
      },
    );
  }
}

class _PlaylistOwnerPage extends StatelessWidget {
  const _PlaylistOwnerPage({required this.options, required this.selected});
  final List<(String, String)> options;
  final String selected;

  @override
  Widget build(BuildContext context) => withTvThemeIfNeeded(
        context,
        (context) => SettingsScaffold(
          title: tr('Who is this playlist for?'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                    tr('A playlist for one person shows only on their profile, and goes with them to their other devices.'),
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 16),
                for (final (id, label) in options)
                  TvMenuTile(
                    key: ValueKey('playlist-owner-$id'),
                    autofocus: id == selected,
                    icon: id == kPlaylistForEveryone
                        ? Icons.home_outlined
                        : Icons.person_outline,
                    title: label,
                    trailing:
                        id == selected ? const Icon(Icons.check_circle) : null,
                    onTap: () => Navigator.of(context).pop(id),
                  ),
              ],
            ),
          ),
        ),
      );
}
