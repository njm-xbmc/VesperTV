// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import '../models/playlist_profile.dart';
import '../utils/constants.dart';
import 'storage_service.dart';

/// Which playlists this device loads, updates and reads guides for: the
/// ones a profile offered here uses (Settings > Profiles > Profiles on this
/// device). A playlist only a profile hidden here uses stays out (owner,
/// 2026-12-19: "If a profile isn't on my phone I shouldn't have to worry
/// about their playlist unless added"): no load, no Update Content, no
/// closed-app update, no guide. Its settings still sync; Show here brings
/// it back (`PlaylistManager.profilesHereChanged`).
///
/// [PlaylistProfile.enabled] stays the household's "some profile uses it"
/// (the Profiles row, sync).
class PlaylistsHere {
  PlaylistsHere._();

  static bool used(StorageService storage, PlaylistProfile p) {
    if (!p.enabled) return false;
    final hidden = storage.getProfilesHiddenHere();
    if (hidden.isEmpty) return true;
    final active = storage.getActiveViewerId();
    final viewers = [
      AppConstants.mainViewerId,
      for (final v in storage.getViewerProfiles())
        if (v.id != AppConstants.mainViewerId) v.id,
    ];
    for (final v in viewers) {
      if (v != active && hidden.contains(v)) continue;
      if (p.owner != null && p.owner != v) continue;
      if (!storage.getPlaylistsOff(viewerId: v).contains(p.id)) return true;
    }
    return false;
  }
}
