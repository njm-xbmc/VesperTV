// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'persistent_image_cache.dart';

/// One poster entry as the budget needs it.
typedef PosterEntry = ({String key, int bytes, DateTime touched});

/// The posters' files on disk (`noxplayer_posters`): never anything in
/// memory, never the decode sizes, never how a picture is looked up.
///
/// - Orphans: files the cache's index no longer names. The owner's Windows
///   folder had 259 of them, 44 MB of its 177 (2026-12-18): written by a
///   download whose index entry never came, or left by a replaced entry.
///   They grew for ever; [sweep] deletes those an hour old.
/// - A byte budget, only on a device low on space or with Storage > Smaller
///   picture cache on: the least recently shown files go first, never one
///   shown in the last [keepRecent]. Otherwise the cache keeps its 1500
///   files as before (owner: posters must not get slower).
class PosterCacheCare {
  PosterCacheCare._();

  /// Storage > Smaller picture cache.
  static const smallBudget = 60 * 1024 * 1024;

  /// A device under [lowSpace] free.
  static const lowSpaceBudget = 120 * 1024 * 1024;

  /// Free storage under this = low on space.
  static const lowSpace = 1536 * 1024 * 1024;

  /// A file the index doesn't name yet may be a download in progress.
  static const orphanAge = Duration(hours: 1);

  /// Pictures shown this recently are never evicted (a row on screen).
  static const keepRecent = Duration(minutes: 10);

  /// The byte budget, or null = none (1500 files, as before).
  static int? budgetFor({required bool small, required int freeStorage}) {
    if (small) return smallBudget;
    if (freeStorage >= 0 && freeStorage < lowSpace) return lowSpaceBudget;
    return null;
  }

  /// The files of [files] (name -> last modified) the index doesn't name
  /// ([indexed]) and old enough not to be a download in progress.
  @visibleForTesting
  static List<String> orphans(
      Set<String> indexed, Map<String, DateTime> files, DateTime now) {
    final before = now.subtract(orphanAge);
    return [
      for (final MapEntry(key: name, value: modified) in files.entries)
        if (!indexed.contains(name) && modified.isBefore(before)) name
    ];
  }

  /// The keys to take out so [entries] fit [budget]: least recently shown
  /// first, never one shown in the last [keepRecent].
  @visibleForTesting
  static List<String> toEvict(
      List<PosterEntry> entries, int budget, DateTime now) {
    var total = entries.fold<int>(0, (n, e) => n + e.bytes);
    if (total <= budget) return const [];
    final recent = now.subtract(keepRecent);
    final oldest = [...entries]..sort((a, b) => a.touched.compareTo(b.touched));
    final out = <String>[];
    for (final e in oldest) {
      if (total <= budget) break;
      if (!e.touched.isBefore(recent)) break;
      out.add(e.key);
      total -= e.bytes;
    }
    return out;
  }

  static Future<(int, int)>? _running;

  /// Deletes the orphans, then keeps the files under the budget when there
  /// is one. File work only (async I/O); once at a time. Returns the bytes
  /// of orphans deleted and of files evicted.
  static Future<(int, int)> sweep(
      {required bool small, required int freeStorage}) {
    final running = _running;
    if (running != null) return running;
    final run = _sweep(small, freeStorage);
    _running = run;
    run.whenComplete(() => _running = null).ignore();
    return run;
  }

  static Future<(int, int)> _sweep(bool small, int freeStorage) async {
    var orphanBytes = 0, evictedBytes = 0;
    try {
      final entries = await PosterCacheFiles.entries();
      final folder = Directory((await PosterCacheFiles.folder()).path);
      if (!await folder.exists()) return (0, 0);
      final files = <String, DateTime>{};
      final sizes = <String, int>{};
      await for (final f in folder.list(followLinks: false)) {
        if (f is! File) continue;
        try {
          final stat = await f.stat();
          final name = f.uri.pathSegments.last;
          files[name] = stat.modified;
          sizes[name] = stat.size;
        } catch (_) {}
      }
      final indexed = {for (final e in entries) e.relativePath};
      final now = DateTime.now();
      final gone = orphans(indexed, files, now);
      for (final name in gone) {
        try {
          await File('${folder.path}${Platform.pathSeparator}$name').delete();
          orphanBytes += sizes[name] ?? 0;
        } catch (_) {}
      }
      final budget = budgetFor(small: small, freeStorage: freeStorage);
      var evicted = 0;
      if (budget != null) {
        final keys = toEvict([
          for (final e in entries)
            if (sizes.containsKey(e.relativePath))
              (
                key: e.key,
                bytes: e.length ?? sizes[e.relativePath] ?? 0,
                touched: e.touched ?? DateTime.fromMillisecondsSinceEpoch(0),
              )
        ], budget, now);
        final byKey = {for (final e in entries) e.key: e};
        for (final key in keys) {
          try {
            await PosterCacheFiles.remove(key);
            final e = byKey[key];
            evictedBytes += e?.length ?? sizes[e?.relativePath] ?? 0;
            evicted++;
          } catch (_) {}
        }
      }
      if (gone.isNotEmpty || evicted > 0) {
        debugPrint('PosterCache: ${gone.length} orphan file(s) '
            '${_mb(orphanBytes)} MB deleted'
            '${budget == null ? '' : ', budget ${_mb(budget)} MB: $evicted '
                'file(s) ${_mb(evictedBytes)} MB out'}');
      }
    } catch (e) {
      debugPrint('PosterCache: not tidied: $e');
    }
    return (orphanBytes, evictedBytes);
  }

  static String _mb(int bytes) => (bytes / 1048576).toStringAsFixed(1);
}
