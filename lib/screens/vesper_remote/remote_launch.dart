// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/foundation.dart';

import '../../services/app_preferences.dart';
import '../../services/cloud_sync_service.dart';
import '../../services/play_on_tv/play_on_tv.dart';
import '../../services/storage_service.dart';

/// Vesper Remote's remote-only start (Android, a launch from its shortcut;
/// main.dart `_remoteOnlyLaunch`): the few services the remote page needs
/// and nothing else.
///
/// The owner's rule: the shortcut never changes Settings > Open on. Nothing
/// here writes the start section or its crash guard (StartupRoutes never
/// runs on this launch), so the next normal launch opens on the viewer's
/// own choice (test/vesper_remote_launch_test.dart).
class RemoteLaunch {
  RemoteLaunch._();

  static Future<({AppPreferences prefs, CloudSyncService sync})> prepare(
      StorageService storage) async {
    // The theme and the language.
    final prefs = AppPreferences(storage);
    await prefs.init();
    final sync = CloudSyncService(storage);
    try {
      // This device's sync from disk (no network): a phone on the TV's sync
      // joins without a question.
      await sync.init();
    } catch (e) {
      debugPrint('VesperRemote: sync not read for the remote-only start: $e');
    }
    // Play on TV's identity and allowed TVs: how the remote is trusted.
    PlayOnTv.instance.attach(storage, sync);
    return (prefs: prefs, sync: sync);
  }
}
