// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/playlist_manager.dart';
import 'glass_menu.dart';
import 'move_to_group_dialog.dart';
import 'tv_dialog_option.dart';

/// Hold OK on a movie / show > "Add to group…" (owner, 2026-12-19: own
/// Movies / TV Shows groups made and filled by hand, not only by an AI): the
/// viewer's own groups of [kind] ('vod' / 'series'), a check on those [id]
/// is in already, and "New group…". The title is COPIED in: it stays in its
/// category, and can be in several groups. A group made here has no `auto`
/// (the streaming sort's hand-made rule keeps it as the viewer made it).
Future<void> addTitleToVodGroup(BuildContext context,
    {required String kind, required String id, required String name}) async {
  final playlist = context.read<PlaylistManager>();
  await playlist.ensureVodGroupsRead();
  if (!context.mounted) return;
  final groups = playlist.vodGroupsOf(kind);
  final choice = await showGlassMenu<String>(
    context: context,
    builder: (context) => GlassMenuDialog(
      title: Text(tr('Add {name} to', {'name': name}),
          maxLines: 2, overflow: TextOverflow.ellipsis),
      children: [
        for (final (i, g) in groups.indexed)
          TvDialogOption(
            autofocus: i == 0,
            onPressed: () => Navigator.of(context).pop('g:${g.title}'),
            child: Row(children: [
              Expanded(child: Text(g.title)),
              if (g.contains(kind, id))
                Icon(Icons.check,
                    size: 18, color: Theme.of(context).colorScheme.primary),
            ]),
          ),
        TvDialogOption(
          autofocus: groups.isEmpty,
          onPressed: () => Navigator.of(context).pop('new'),
          child: Row(children: [
            const Icon(Icons.add, size: 18),
            const SizedBox(width: 8),
            Text(tr('New group…')),
          ]),
        ),
        TvDialogOption(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(tr('Cancel')),
        ),
      ],
    ),
  );
  if (choice == null || !context.mounted) return;
  final String title;
  if (choice.startsWith('g:')) {
    title = choice.substring(2);
  } else {
    final entered = await askGroupName(context);
    if (entered == null || !context.mounted) return;
    title = await playlist.createVodGroup(kind, entered);
  }
  final result = await playlist.addToVodGroup(kind, title, [id]);
  if (!context.mounted) return;
  final text = result.added > 0
      ? tr('Added to {group}', {'group': result.title})
      : result.full > 0
          ? tr('Your own groups are full: remove some titles first.')
          : tr('Already in {group}', {'group': result.title});
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)));
}
