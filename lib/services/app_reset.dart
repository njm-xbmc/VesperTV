// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import '../utils/desktop_platform.dart';
import 'cloud_sync.dart';
import 'cloud_sync_service.dart';

/// Settings > Help > Reset VesperTV (owner, 2026-12-18): this device starts
/// like a fresh install. Backups, network folders, USB / SD files and the
/// other devices on the sync are never touched.
///
/// Android erases through `ActivityManager.clearApplicationUserData()`
/// (AppReset.kt), which ends the process. Everywhere else an open SQLite file
/// can't be deleted (Windows), so [markForNextLaunch] leaves a marker and
/// [wipeIfMarked] erases at the very start of the next launch, before the
/// log, the settings or any database opens.
class AppReset {
  AppReset._();

  /// In the support folder; erased with it.
  static const markerName = 'vesper_reset_pending';

  /// The databases kept in Documents (CatalogDatabase, ArchiveCache).
  /// Documents itself is shared (backups, the user's own files): only these.
  static const documentsDatabases = ['nox_catalog.db', 'vesper_archive.db'];
  static const _dbSuffixes = ['', '-wal', '-shm', '-journal'];

  static const _channel = MethodChannel('com.nox.nox_iptv/device_type');

  /// How the reset ends on this platform.
  static ResetEnd get end {
    if (Platform.isAndroid) return ResetEnd.closes;
    if (Platform.isWindows || Platform.isLinux) return ResetEnd.restarts;
    // macOS: restartApp only quits (no relaunch from the sandbox). iPhone /
    // Apple TV: an app never quits itself (App Store rule): the viewer
    // closes it, and the next launch erases.
    if (Platform.isMacOS) return ResetEnd.closes;
    return ResetEnd.reopen;
  }

  /// Best effort: frees this device's place on the sync (the Devices
  /// route). Offline, refused or slow = false, and the reset goes on.
  static Future<bool> leaveSync(CloudSyncService sync,
      {Duration timeout = const Duration(seconds: 8)}) async {
    if (sync.status != SyncStatus.on) return false;
    try {
      return await () async {
        final slots = await sync.devices();
        SyncDeviceSlot? mine;
        for (final s in slots.devices) {
          if (s.you) mine = s;
        }
        if (mine == null) return false;
        await sync.removeDevice(mine.id);
        debugPrint('AppReset: this device left the sync');
        return true;
      }()
          .timeout(timeout);
    } catch (e) {
      debugPrint('AppReset: could not leave the sync (${e.runtimeType}), '
          'resetting anyway');
      return false;
    }
  }

  /// The erase itself, after the page's confirm: leaves the sync when asked,
  /// then Android erases now (the process ends) and the others mark the next
  /// launch. [platform] replaces that last step in tests.
  static Future<ResetEnd> start({
    CloudSyncService? sync,
    bool leaveTheSync = true,
    Future<void> Function()? platform,
  }) async {
    if (leaveTheSync && sync != null) await leaveSync(sync);
    if (platform != null) {
      await platform();
      return end;
    }
    if (Platform.isAndroid) {
      // Removes the launcher rows, then erases: this process ends here.
      final ok = await _channel.invokeMethod<bool>('resetApp');
      if (ok != true) throw const AppResetFailed();
      return ResetEnd.closes;
    }
    await markForNextLaunch();
    return end;
  }

  /// Leaves the marker for [wipeIfMarked].
  static Future<void> markForNextLaunch({Directory? support}) async {
    final dir = support ?? await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    await File(p.join(dir.path, markerName))
        .writeAsString(DateTime.now().toUtc().toIso8601String(), flush: true);
    debugPrint('AppReset: marked, erasing at the next launch');
  }

  /// Start of every launch (main.dart, before AppLog opens its file): erases
  /// when the marker is there. Never on Android (erased in place). On Apple
  /// TV this runs before AppleTvStorage moves the folders under Caches.
  static Future<ResetReport?> wipeIfMarked(
      {@visibleForTesting ResetPlaces? places}) async {
    if (Platform.isAndroid && places == null) return null;
    try {
      final where = places ?? await _places();
      if (where == null) return null;
      if (!await File(p.join(where.support.path, markerName)).exists()) {
        return null;
      }
      final report = await wipe(where);
      if (places == null && (Platform.isIOS || Platform.isMacOS)) {
        await _clearApplePrefs();
      }
      debugPrint('AppReset: erased ${report.removed} item(s)'
          '${report.failed.isEmpty ? '' : ', left ${report.failed.join(', ')}'}');
      return report;
    } catch (e) {
      debugPrint('AppReset: erase failed (${e.runtimeType})');
      return null;
    }
  }

  /// NSUserDefaults (iPhone, Mac, Apple TV's copy of its settings file).
  static Future<void> _clearApplePrefs() async {
    try {
      await SharedPreferencesStorePlatform.instance.clearWithParameters(
          ClearParameters(filter: PreferencesFilter(prefix: 'flutter.')));
    } catch (e) {
      debugPrint('AppReset: settings store not cleared (${e.runtimeType})');
    }
  }

  static Future<ResetPlaces?> _places() async {
    final paths = PathProviderPlatform.instance;
    if (isAppleTv) {
      // Before AppleTvStorage: Documents and Support are folders in Caches.
      final caches = await paths.getApplicationCachePath();
      if (caches == null) return null;
      return ResetPlaces(
        support: Directory(p.join(caches, 'Support')),
        documents: Directory(p.join(caches, 'Documents')),
        // Everything else in Caches is ours too (image caches, the copy
        // of the settings), but never Documents (backups).
        trees: [Directory(caches)],
      );
    }
    final support = await getApplicationSupportDirectory();
    final documents = await getApplicationDocumentsDirectory();
    Directory? caches;
    try {
      caches = await getApplicationCacheDirectory();
    } catch (_) {}
    return ResetPlaces(
      support: support,
      documents: documents,
      trees: [
        support,
        // App-specific everywhere (Windows LocalAppData\com.nox\nox_iptv,
        // ~/.cache/<id>, Library/Caches). Never the shared temp folder on a
        // computer.
        if (caches != null) caches,
        // The iPhone's tmp is the app's own.
        if (Platform.isIOS) await getTemporaryDirectory(),
      ],
    );
  }

  /// Erases [where.trees] (all but [ResetPlaces.keep]) and the Documents
  /// databases. A file that can't go (held open, OneDrive) is tried again
  /// [attempts] times, then left: what could go went, the marker always goes.
  /// The report names what was left relative to its folder, never a path
  /// that names the user.
  @visibleForTesting
  static Future<ResetReport> wipe(ResetPlaces where,
      {int attempts = 5,
      Duration retryWait = const Duration(milliseconds: 300)}) async {
    final keep = {
      p.normalize(where.documents.absolute.path),
      for (final k in where.keep) p.normalize(k.absolute.path),
    };
    var removed = 0;
    // Pending deletions: the entity and its name for the report.
    var pending = <(FileSystemEntity, String)>[];

    Future<void> sweep(Directory dir, String label) async {
      if (!await dir.exists()) return;
      final List<FileSystemEntity> children;
      try {
        children = await dir.list(followLinks: false).toList();
      } catch (_) {
        pending.add((dir, label));
        return;
      }
      for (final child in children) {
        final path = p.normalize(child.absolute.path);
        final name = '$label/${p.basename(path)}';
        if (keep.contains(path)) continue;
        if (keep.any((k) => p.isWithin(path, k))) {
          if (child is Directory) await sweep(child, name);
          continue;
        }
        pending.add((child, name));
      }
    }

    for (final tree in where.trees) {
      final root = p.normalize(tree.absolute.path);
      // Never a kept folder itself, nor one holding Documents unless swept
      // around it (Apple TV's Caches).
      if (keep.contains(root)) continue;
      await sweep(tree, p.basename(root));
    }
    for (final name in documentsDatabases) {
      for (final suffix in _dbSuffixes) {
        final f = File(p.join(where.documents.path, '$name$suffix'));
        if (await f.exists()) pending.add((f, 'Documents/$name$suffix'));
      }
    }

    for (var round = 0; round < attempts && pending.isNotEmpty; round++) {
      if (round > 0) await Future<void>.delayed(retryWait);
      final left = <(FileSystemEntity, String)>[];
      for (final (entity, name) in pending) {
        try {
          if (await entity.exists()) {
            await entity.delete(recursive: true);
          }
          removed++;
        } catch (_) {
          // A folder with one locked file: take what can go inside it.
          if (entity is Directory && round == attempts - 1) {
            final inner = <(FileSystemEntity, String)>[];
            try {
              await for (final c in entity.list(followLinks: false)) {
                inner.add((c, '$name/${p.basename(c.path)}'));
              }
            } catch (_) {}
            for (final (c, n) in inner) {
              try {
                await c.delete(recursive: true);
                removed++;
              } catch (_) {
                left.add((c, n));
              }
            }
            if (inner.isEmpty) left.add((entity, name));
          } else {
            left.add((entity, name));
          }
        }
      }
      pending = left;
    }

    // The marker goes whatever happened, or every launch would erase again.
    final marker = File(p.join(where.support.path, markerName));
    try {
      if (await marker.exists()) await marker.delete();
    } catch (_) {
      try {
        await marker.writeAsString('');
        await marker.delete();
      } catch (_) {}
    }
    return ResetReport(
        removed: removed, failed: [for (final (_, n) in pending) n]);
  }
}

enum ResetEnd {
  /// Windows / Linux: VesperTV opens again by itself.
  restarts,

  /// Android, Mac: VesperTV closes; the viewer opens it again.
  closes,

  /// iPhone / Apple TV: the viewer closes VesperTV and opens it again.
  reopen,
}

class AppResetFailed implements Exception {
  const AppResetFailed();
}

/// The folders one reset erases.
class ResetPlaces {
  const ResetPlaces({
    required this.support,
    required this.documents,
    required this.trees,
    this.keep = const [],
  });

  /// Holds the marker; usually one of [trees].
  final Directory support;

  /// Only [AppReset.documentsDatabases] go from here; never swept.
  final Directory documents;

  /// Erased whole, except [keep] and [documents].
  final List<Directory> trees;
  final List<FileSystemEntity> keep;
}

class ResetReport {
  const ResetReport({required this.removed, required this.failed});
  final int removed;

  /// What was left, as `folder/name` (no user's path).
  final List<String> failed;
}
