// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/playlist_dns.dart';

/// A playlist's DNS (`PlaylistDns`): System / Cloudflare / Google. Playlist
/// Manager and Add Playlist.
class PlaylistDnsField extends StatelessWidget {
  const PlaylistDnsField(
      {super.key,
      required this.value,
      required this.onChanged,
      this.focusNode});

  final PlaylistDnsChoice value;
  final ValueChanged<PlaylistDnsChoice> onChanged;
  final FocusNode? focusNode;

  static String _label(PlaylistDnsChoice c) =>
      c.isSystem ? tr('System') : c.label;

  @override
  Widget build(BuildContext context) =>
      DropdownButtonFormField<PlaylistDnsChoice>(
        initialValue: value,
        focusNode: focusNode,
        decoration: InputDecoration(
          labelText: tr('DNS for this provider'),
          border: const OutlineInputBorder(),
        ),
        isExpanded: true,
        items: [
          for (final c in PlaylistDnsChoice.values)
            DropdownMenuItem(
                value: c,
                child: Text(_label(c), overflow: TextOverflow.ellipsis)),
          // A typed one (from the panel): shown so the menu has its value.
          if (!PlaylistDnsChoice.values.contains(value))
            DropdownMenuItem(
                value: value,
                child: Text(_label(value), overflow: TextOverflow.ellipsis)),
        ],
        onChanged: (c) {
          if (c != null) onChanged(c);
        },
      );
}
