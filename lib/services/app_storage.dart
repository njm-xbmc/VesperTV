// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../l10n/l10n.dart';
import '../widgets/top_notice_overlay.dart';
import 'box_in_use.dart';
import 'music/music_look.dart';
import 'catalog_database.dart';
import 'db_maintenance.dart';
import 'desktop_timeshift.dart';
import 'epg_service.dart';
import 'playlist_manager.dart';
import 'persistent_image_cache.dart';
import 'poster_cache_care.dart';
import 'startup_jobs.dart';
import 'storage_service.dart';
import '../utils/constants.dart';

/// The parts of VesperTV's storage the Storage page shows.
enum StoragePart {
  catalog,
  guide,
  pictures,
  channelLists,
  livePause,
  recordings,
  other,
}

/// What [AppStorage.measure] found.
class StorageReport {
  StorageReport({
    required this.parts,
    required this.freeStorage,
    required this.catalog,
    required this.guide,
    required this.idleRows,
    required this.idleBytes,
    required this.guidePastBytes,
  });

  final Map<StoragePart, int> parts;

  /// Free bytes on the device's storage; -1 = unknown.
  final int freeStorage;
  final DbFileStats catalog;
  final DbFileStats guide;

  /// Catalog rows (and their estimated bytes) of playlists no profile uses
  /// or that are gone, with their cache files.
  final int idleRows;
  final int idleBytes;

  /// Estimated bytes of the past programmes kept for catch-up channels
  /// (what Shorter TV guide saves).
  final int guidePastBytes;

  int get total => parts.values.fold(0, (a, b) => a + b);
  int of(StoragePart part) => parts[part] ?? 0;
  bool get lowOnSpace =>
      freeStorage >= 0 && freeStorage < AppStorage.lowSpaceNote;
}

/// Settings > Backup & devices > Storage, and the size care that runs by
/// itself. Measured first (test/benchmarks/storage_growth_benchmark.dart,
/// dev-notes/storage.md): nothing in the catalog or guide grows per update
/// by itself; their write-ahead logs did ([DbMaintenance]), poster files the
/// cache forgot did ([PosterCacheCare]), and turned-off playlists keep their
/// whole catalog until the page's button frees it.
class AppStorage {
  AppStorage._();

  /// Free storage under this: the Storage page says the device is low.
  static const lowSpaceNote = 1536 * 1024 * 1024;

  /// Under this: the one-time notice ([checkLowSpace]).
  static const lowSpaceNotice = 1024 * 1024 * 1024;

  /// Idle compaction runs only when it should take at most this long.
  static const idleCompactMax = Duration(seconds: 20);

  /// Its speed guess before this device measured one (bytes per second).
  static int get _defaultSpeed =>
      Platform.isAndroid || Platform.isIOS ? 8 * 1024 * 1024 : 40 * 1024 * 1024;

  static StorageService? _storage;
  static CatalogDatabase? _catalog;
  static EpgService? _guide;
  static PlaylistManager? _playlists;
  static Timer? _timer;

  /// Set once the services exist (main.dart); starts the tidy-ups after the
  /// launch settles.
  static void attach({
    required StorageService storage,
    required CatalogDatabase catalog,
    required EpgService guide,
    required PlaylistManager playlists,
  }) {
    _storage = storage;
    _catalog = catalog;
    _guide = guide;
    _playlists = playlists;
    void start() {
      if (!StartupJobs.settled.value) return;
      StartupJobs.settled.removeListener(start);
      _timer?.cancel();
      // Not with the launch's own work: a minute after it settled.
      _timer = Timer(const Duration(minutes: 1), () {
        unawaited(_tick());
        _timer = Timer.periodic(const Duration(minutes: 20), (_) {
          unawaited(_tick());
        });
      });
    }

    StartupJobs.settled.addListener(start);
    start();
  }

  static bool _ticking = false;
  static bool _tidied = false;

  static Future<void> _tick() async {
    final storage = _storage;
    if (storage == null || _ticking) return;
    _ticking = true;
    try {
      final free = await freeBytes();
      if (!_tidied) {
        _tidied = true;
        await _tidyOnce(storage);
      }
      await PosterCacheCare.sweep(
          small: storage.getStorageSmallPictures(), freeStorage: free);
      await checkLowSpace(free);
      if (storage.getStorageAutoCompact()) await _compactWhenIdle(free);
    } catch (e) {
      debugPrint('Storage: tidy-up skipped: $e');
    } finally {
      _ticking = false;
    }
  }

  /// Once a run: update lists an ended run left in the temporary folder,
  /// and cache files of playlists that were removed.
  static Future<void> _tidyOnce(StorageService storage) async {
    var bytes = 0;
    try {
      final temp = await getTemporaryDirectory();
      final hourAgo = DateTime.now().subtract(const Duration(hours: 1));
      await for (final f in temp.list(followLinks: false)) {
        if (f is! File) continue;
        final name = f.uri.pathSegments.last;
        if (!name.startsWith('vesper_list_')) continue;
        final stat = await f.stat();
        if (stat.modified.isAfter(hourAgo)) continue;
        await f.delete();
        bytes += stat.size;
      }
    } catch (_) {}
    try {
      final known = {for (final p in storage.getPlaylists()) p.id};
      final cached = await storage.playlistCacheBytes();
      final gone = {
        for (final id in cached.keys)
          if (!known.contains(id)) id
      };
      bytes += await storage.deletePlaylistCacheFiles(gone);
    } catch (_) {}
    if (bytes > 0) debugPrint('Storage: ${_mb(bytes)} MB of leftovers deleted');
  }

  // ---- free storage -------------------------------------------------------

  static const _updateChannel = MethodChannel('com.nox.nox_iptv/app_update');

  /// Free bytes on the storage VesperTV's files are on; -1 = unknown.
  static Future<int> freeBytes() async {
    try {
      if (Platform.isAndroid) {
        return await _updateChannel
                .invokeMethod<int>('getAvailableStorageBytes') ??
            -1;
      }
      final dir = await getApplicationSupportDirectory();
      return DesktopTimeshift.freeBytes(dir.path);
    } catch (_) {
      return -1;
    }
  }

  // ---- the one-time low-space notice --------------------------------------

  /// The first time free storage is under [lowSpaceNotice] on this device:
  /// a short top notice naming the Storage page, never over a full-screen
  /// player or Multiview (a later check shows it then). Remove this method's
  /// call in [_tick] to drop the notice.
  static Future<void> checkLowSpace(int free) async {
    final storage = _storage;
    if (storage == null || free < 0 || free >= lowSpaceNotice) return;
    if (storage.getStorageLowNoticeShown()) return;
    if (BoxInUse.playerScreens > 0 || BoxInUse.multiviewOpen > 0) return;
    await storage.setStorageLowNoticeShown();
    debugPrint('Storage: low on space (${_mb(free)} MB free), notice shown');
    final path =
        '${tr('Settings')} > ${tr('Backup & devices')} > ${tr('Storage')}';
    TopNotice.show(
        tr('This device is low on space. {path} can help.', {'path': path}),
        duration: const Duration(seconds: 10));
  }

  // ---- compaction ---------------------------------------------------------

  /// SQLite's VACUUM copy goes to memory on Android (and maybe Apple's
  /// devices): only small files there ([DbMaintenance.memoryCompactMaxBytes]).
  static bool get _copyInMemory => Platform.isAndroid || Platform.isIOS;

  static bool _compacting = false;
  static bool get compacting => _compacting;

  /// Both files, now (Storage page's Compact now; [force] = any free page).
  /// Returns the bytes saved, or null when nothing was compacted.
  static Future<(int, List<CompactOutcome>)> compactNow(
      {bool force = true}) async {
    final catalog = _catalog;
    final guide = _guide;
    if (_compacting) return (0, const <CompactOutcome>[]);
    _compacting = true;
    var saved = 0;
    final outcomes = <CompactOutcome>[];
    try {
      for (final run in [
        if (catalog != null) catalog.compact,
        if (guide != null) guide.database.compact,
      ]) {
        final w = Stopwatch()..start();
        final (outcome, before, after) = await run(
            freeStorage: await freeBytes(),
            force: force,
            copyInMemory: _copyInMemory);
        outcomes.add(outcome);
        if (outcome == CompactOutcome.done) {
          saved += before.onDisk - after.onDisk;
          final secs = w.elapsedMilliseconds / 1000;
          if (secs > 0.5) {
            await _storage
                ?.setStorageCompactSpeed((before.usedBytes / secs).round());
          }
        }
      }
    } finally {
      _compacting = false;
    }
    return (saved, outcomes);
  }

  /// Storage > Compact automatically when idle: only while nobody uses the
  /// box ([BoxInUse]: no remote for 30 min, nothing playing or recording),
  /// no update running, and only a file this device compacts within
  /// [idleCompactMax] (a VACUUM can't be stopped half-way: a longer one is
  /// left to Compact now).
  static Future<void> _compactWhenIdle(int free) async {
    final catalog = _catalog;
    final guide = _guide;
    if (_compacting) return;
    final speed = _storage?.getStorageCompactSpeed() ?? _defaultSpeed;
    for (final (label, stats, run) in [
      if (catalog != null) ('catalog', catalog.fileStats, catalog.compact),
      if (guide != null)
        ('guide', guide.database.fileStats, guide.database.compact),
    ]) {
      final why = BoxInUse.current();
      if (why != null ||
          (catalog?.bulkWriting ?? false) ||
          (guide?.isLoading ?? false)) {
        return;
      }
      final now = await stats();
      if (!DbMaintenance.worthCompacting(now)) continue;
      final seconds = now.usedBytes / speed;
      if (seconds > idleCompactMax.inSeconds) {
        debugPrint('Storage: $label would take ~${seconds.round()} s to '
            'compact: left to Compact now');
        continue;
      }
      _compacting = true;
      try {
        final w = Stopwatch()..start();
        final (outcome, before, _) =
            await run(freeStorage: free, copyInMemory: _copyInMemory);
        if (outcome == CompactOutcome.done && w.elapsedMilliseconds > 500) {
          await _storage?.setStorageCompactSpeed(
              (before.usedBytes / (w.elapsedMilliseconds / 1000)).round());
        }
      } finally {
        _compacting = false;
      }
    }
  }

  // ---- the page's actions -------------------------------------------------

  /// Storage > Clear posters & pictures: every poster and V-Musik cover on
  /// disk (they download again as they show).
  static Future<void> clearPictures() async {
    await PosterCacheFiles.clear();
    try {
      await MusicCovers.clear();
    } catch (_) {}
    debugPrint('Storage: posters and pictures cleared');
  }

  /// Storage > Free space from turned-off playlists. Then compacts where the
  /// file keeps its free pages (computers; Android gives them back itself).
  static Future<void> freeTurnedOffPlaylists() async {
    final playlists = _playlists;
    if (playlists == null) return;
    await playlists.freeTurnedOffPlaylists();
    await compactNow(force: false);
  }

  /// Storage > Small picture cache / Shorter TV guide turned on or off.
  static Future<void> smallPicturesChanged() async {
    final storage = _storage;
    if (storage == null) return;
    await PosterCacheCare.sweep(
        small: storage.getStorageSmallPictures(),
        freeStorage: await freeBytes());
  }

  static Future<void> shortGuideChanged() async => _guide?.shortGuideChanged();

  // ---- measuring ----------------------------------------------------------

  /// Every part's size (files walked on a background isolate), free
  /// storage, both databases' pages, and what the page's actions free.
  static Future<StorageReport> measure() async {
    final dirs = await _dirs();
    final parts = await Isolate.run(() => _walk(dirs));
    final free = await freeBytes();
    final catalog =
        await _catalog?.fileStats().catchError((_) => DbFileStats.empty) ??
            DbFileStats.empty;
    final guide = await _guide?.database
            .fileStats()
            .catchError((_) => DbFileStats.empty) ??
        DbFileStats.empty;
    var idleRows = 0, idleBytes = 0;
    try {
      final playlists = _playlists;
      final cat = _catalog;
      if (playlists != null && cat != null) {
        final idle = await playlists.idleCatalogPlaylists();
        final ids = {...idle.off, ...idle.gone};
        final rows = await cat.rowsPerPlaylist();
        final allRows = rows.values.fold<int>(0, (a, b) => a + b);
        idleRows =
            [for (final id in ids) rows[id] ?? 0].fold<int>(0, (a, b) => a + b);
        if (allRows > 0) {
          idleBytes = (catalog.usedBytes * idleRows / allRows).round();
        }
        final cached = await _storage?.playlistCacheBytes() ?? const {};
        for (final id in ids) {
          idleBytes += cached[id] ?? 0;
        }
      }
    } catch (_) {}
    var pastBytes = 0;
    try {
      final g = _guide;
      if (g != null && !(_storage?.getStorageShortGuide() ?? false)) {
        final cut = DateTime.now()
            .subtract(AppConstants.epgPastRetention)
            .millisecondsSinceEpoch;
        final (all, past) = await g.database.programmeCounts(cut);
        if (all > 0) pastBytes = (guide.usedBytes * past / all).round();
      }
    } catch (_) {}
    return StorageReport(
      parts: parts,
      freeStorage: free,
      catalog: catalog,
      guide: guide,
      idleRows: idleRows,
      idleBytes: idleBytes,
      guidePastBytes: pastBytes,
    );
  }

  /// What a smaller picture cache would save now.
  static int smallPicturesSaves(StorageReport r) =>
      (r.of(StoragePart.pictures) - PosterCacheCare.smallBudget)
          .clamp(0, 1 << 50);

  static Future<_Dirs> _dirs() async {
    String? path(Directory? d) => d?.path;
    Future<Directory?> safe(Future<Directory> Function() f) async {
      try {
        return await f();
      } catch (_) {
        return null;
      }
    }

    final support = path(await safe(getApplicationSupportDirectory));
    final docs = path(await safe(getApplicationDocumentsDirectory));
    final temp = path(await safe(getTemporaryDirectory));
    // Android: the app's whole data folder (files, app_flutter, cache,
    // databases, web views...) is its own; elsewhere only what's named.
    final root = Platform.isAndroid && support != null
        ? Directory(support).parent.path
        : null;
    return _Dirs(
        root: root,
        support: support,
        docs: docs,
        temp: temp,
        walkAll: Platform.isAndroid || Platform.isIOS);
  }

  /// [StoragePart] of the file at [path].
  @visibleForTesting
  static StoragePart partOf(String path, String name) {
    final p = path.replaceAll('\\', '/');
    final lower = name.toLowerCase();
    if (lower.startsWith('nox_catalog.db')) return StoragePart.catalog;
    if (lower.startsWith('vesper_epg.db')) return StoragePart.guide;
    if (p.contains('/noxplayer_posters') ||
        p.contains('/vmusik_covers') ||
        p.contains('/libCachedImageData') ||
        p.contains('/launcher_logos') ||
        p.contains('/vmusik_car_art')) {
      return StoragePart.pictures;
    }
    if (p.contains('/timeshift/') || p.contains('/vesper_timeshift/')) {
      return StoragePart.livePause;
    }
    if (p.contains('/nox_cache/')) {
      return lower.startsWith('recently_played')
          ? StoragePart.other
          : StoragePart.channelLists;
    }
    if (lower.startsWith('vesper_list_')) return StoragePart.channelLists;
    const video = ['.ts', '.mkv', '.mp4', '.m4v', '.avi', '.mov', '.webm'];
    if (video.any(lower.endsWith)) return StoragePart.recordings;
    return StoragePart.other;
  }

  static Map<StoragePart, int> _walk(_Dirs d) {
    final out = <StoragePart, int>{};
    final seen = <String>{};
    void add(String path, int size) {
      if (!seen.add(path)) return;
      final name = path.split(RegExp(r'[\\/]')).last;
      final part = partOf(path, name);
      out[part] = (out[part] ?? 0) + size;
    }

    void walk(String dir) {
      final List<FileSystemEntity> entries;
      try {
        entries = Directory(dir).listSync(followLinks: false);
      } catch (_) {
        return;
      }
      for (final e in entries) {
        try {
          if (e is File) {
            add(e.path, e.lengthSync());
          } else if (e is Directory) {
            walk(e.path);
          }
        } catch (_) {}
      }
    }

    void named(String? dir, bool Function(String name) take,
        {bool folders = false}) {
      if (dir == null) return;
      try {
        for (final e in Directory(dir).listSync(followLinks: false)) {
          final name = e.path.split(RegExp(r'[\\/]')).last;
          if (!take(name)) continue;
          if (e is File) {
            add(e.path, e.lengthSync());
          } else if (folders && e is Directory) {
            walk(e.path);
          }
        }
      } catch (_) {}
    }

    if (d.root != null) {
      walk(d.root!);
    } else if (d.walkAll) {
      for (final dir in [d.support, d.docs, d.temp]) {
        if (dir != null) walk(dir);
      }
    } else {
      if (d.support != null) walk(d.support!);
      // A computer's Documents and temporary folders are the user's: only
      // VesperTV's own files there.
      named(d.docs, (n) => n.startsWith('nox_catalog.db'));
      named(
          d.temp,
          (n) =>
              n == 'nox_cache' ||
              n == 'libCachedImageData' ||
              n == 'vesper_timeshift' ||
              n.startsWith('vesper_list_'),
          folders: true);
    }
    return out;
  }

  // ---- Send log -----------------------------------------------------------

  /// Send log's `== Storage`: each part in MB, free storage, both databases'
  /// logs and free pages. No names or folders.
  static Future<String> diagnostics() async {
    final out = StringBuffer()..writeln('== Storage');
    try {
      final r = await measure();
      out.writeln('Free storage: '
          '${r.freeStorage < 0 ? 'unknown' : '${_mb(r.freeStorage)} MB'}');
      for (final part in StoragePart.values) {
        out.writeln('${part.name}: ${_mb(r.of(part))} MB');
      }
      out.writeln('total: ${_mb(r.total)} MB');
      String db(DbFileStats s) => 'file ${_mb(s.fileBytes)} MB, log '
          '${_mb(s.walBytes)} MB, free pages ${s.freePages} of ${s.pages} '
          '(${(100 * s.freeShare).toStringAsFixed(1)} %), '
          'auto_vacuum ${s.autoVacuum}';
      out.writeln('catalog db: ${db(r.catalog)}');
      out.writeln('guide db: ${db(r.guide)}');
      out.writeln('turned-off playlists: ${r.idleRows} rows, about '
          '${_mb(r.idleBytes)} MB');
      out.writeln('guide past (catch-up): about ${_mb(r.guidePastBytes)} MB');
      final s = _storage;
      if (s != null) {
        out.writeln('switches: small pictures '
            '${s.getStorageSmallPictures() ? 'on' : 'off'}, auto compact '
            '${s.getStorageAutoCompact() ? 'on' : 'off'}, short guide '
            '${s.getStorageShortGuide() ? 'on' : 'off'}');
      }
    } catch (e) {
      out.writeln('not measured: ${e.runtimeType}');
    }
    return out.toString();
  }

  static String _mb(int bytes) => (bytes / 1048576).toStringAsFixed(1);

  @visibleForTesting
  static void debugReset() {
    _timer?.cancel();
    _timer = null;
    _storage = null;
    _catalog = null;
    _guide = null;
    _playlists = null;
    _tidied = false;
    _ticking = false;
    _compacting = false;
  }

  @visibleForTesting
  static void debugAttach(
      {StorageService? storage,
      CatalogDatabase? catalog,
      EpgService? guide,
      PlaylistManager? playlists}) {
    _storage = storage;
    _catalog = catalog;
    _guide = guide;
    _playlists = playlists;
  }

  /// Tests: [_compactWhenIdle] on its own.
  @visibleForTesting
  static Future<void> debugCompactWhenIdle(int free) => _compactWhenIdle(free);
}

class _Dirs {
  const _Dirs(
      {required this.root,
      required this.support,
      required this.docs,
      required this.temp,
      required this.walkAll});
  final String? root, support, docs, temp;
  final bool walkAll;
}
