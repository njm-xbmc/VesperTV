import 'package:flutter/material.dart';

import '../screens/settings/check_updates_screen.dart';
import '../utils/app_store.dart';
import '../widgets/update_prompt.dart';
import 'app_update_service.dart';
import 'startup_quiet.dart';
import 'storage_service.dart';

/// The launch update check, shared by the app's roots: the TV home and
/// V-Musik when Music only is on (V-Musik settings > App).
class LaunchUpdate {
  LaunchUpdate._();

  /// Once per app launch (a layout switch or a profile switch rebuilds the
  /// root).
  static bool _checked = false;

  @visibleForTesting
  static void reset() => _checked = false;

  /// Tests: GitHub's answer.
  @visibleForTesting
  static Future<UpdateInfo?> Function()? debugCheck;

  /// The update to offer, quietly null when offline, rate-limited, up to
  /// date, already checked this launch, or the viewer skipped this exact
  /// version. Apple installs App Store updates itself.
  static Future<UpdateInfo?> find(StorageService storage) async {
    if (_checked || appStoreBuild) return null;
    _checked = true;
    final channel = UpdateChannel.parse(storage.getUpdateChannel());
    // After the launch quiet period (StartupQuiet): the remote first.
    if (debugCheck == null) {
      await StartupQuiet.after(const Duration(seconds: 3));
    }
    UpdateInfo? update;
    try {
      update = await (debugCheck?.call() ??
          AppUpdateService().checkForUpdate(channel: channel));
    } catch (_) {
      return null;
    }
    if (update == null) return null;
    if (storage.getSkippedUpdateVersion() == update.version) return null;
    return update;
  }

  /// The prompt: Update opens Check for Updates, Skip remembers the version.
  static Future<void> offer(
      BuildContext context, StorageService storage, UpdateInfo update) async {
    final choice = await UpdatePromptDialog.show(context, update);
    if (!context.mounted) return;
    switch (choice) {
      case UpdatePromptChoice.update:
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => CheckUpdatesScreen(startWith: update)));
      case UpdatePromptChoice.skip:
        await storage.setSkippedUpdateVersion(update.version);
      case UpdatePromptChoice.later:
      case null:
        break;
    }
  }
}
