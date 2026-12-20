import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart'
    show debugPrint, setEquals, visibleForTesting;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../b2b/panel_flags.dart';
import '../models/channel.dart';
import '../models/playlist_profile.dart';
import '../models/viewer_profile.dart';
import '../models/profile_copy.dart';
import 'profile_photos.dart';
import 'local_playlist_files.dart';
import 'm3u_refusal.dart';
import 'playlist_user_agent.dart';
import 'profile_keys.dart' show localProfileKey;
import 'profile_sync.dart' show ProfileSyncLink, profileSyncViewersIn;
import 'sync_device_choice.dart';
import 'sync_profile_match.dart' show syncProfileNameKey;
import '../utils/adult_groups.dart';
import '../utils/app_store.dart';
import '../utils/constants.dart';
import '../utils/group_hides.dart';
import 'auto_start.dart';

/// Wraps [SharedPreferences] for small settings values, and the OS temp
/// directory for larger cached payloads (parsed playlist/catalog JSON) —
/// multi-MB strings don't belong in SharedPreferences' XML-backed store,
/// and living under the temp dir means the OS can reclaim them under
/// storage pressure with no worse outcome than "re-fetch from network".
class StorageService {
  StorageService({ProfilePhotos? photos, LocalPlaylistFiles? localPlaylists})
      : profilePhotos = photos ?? ProfilePhotos(),
        localPlaylists = localPlaylists ?? LocalPlaylistFiles();
  late SharedPreferences _prefs;
  void Function()? onSportsNotificationsChanged;
  Future<void> Function(String viewer, String data)? persistGameReminders;
  Future<void> _sportsChanged(Future<Object?> write) async {
    await write;
    onSportsNotificationsChanged?.call();
  }

  bool getPhoneGameReminders() =>
      _prefs.getBool(_vk('vesper_phone_game_reminders')) ?? true;
  bool getPhoneGoalAlerts() =>
      _prefs.getBool(_vk('vesper_phone_goal_alerts')) ?? true;
  Future<void> setPhoneGameReminders(bool value) =>
      _sportsChanged(_prefs.setBool(_vk('vesper_phone_game_reminders'), value));
  Future<void> setPhoneGoalAlerts(bool value) =>
      _sportsChanged(_prefs.setBool(_vk('vesper_phone_goal_alerts'), value));
  String? getGoalPhoneCheckpoint() =>
      _prefs.getString(_vk(_goalPhoneCheckpoint));
  Future<void> setGoalPhoneCheckpoint(String data) async {
    await _prefs.setString(_vk(_goalPhoneCheckpoint), data);
  }

  String sportsViewerKey(String base, String viewer) =>
      _vk(base, viewerId: viewer);
  Directory? _cacheDir;
  final ProfilePhotos profilePhotos;
  final LocalPlaylistFiles localPlaylists;

  /// Include associated private files alongside the preference payload.
  Future<Map<String, Object>> withProfilePhotos(
    Map<String, Object> values,
  ) async {
    final snapshots = await localPlaylists.export(getPlaylists());
    return {
      ...values,
      'vesper_profile_photos': await profilePhotos.export(
        getViewerProfiles().where((p) => p.photoVersion > 0).map((p) => p.id),
      ),
      if (snapshots.isNotEmpty) 'vesper_imported_playlists': snapshots,
      // Every viewer's Continue Watching / channel history: cache files, not
      // prefs, so a transfer used to arrive with empty History rows (owner,
      // Formuler -> Homatics, 2026-11-12). Cloud sync already carried them.
      _historyFilesKey: await recentlyPlayedFiles(),
      if (await _recordingSettings() case final Map<String, dynamic> r)
        _recordingSettingsKey: r,
    };
  }

  static const _historyFilesKey = 'vesper_history_files';

  /// Settings > Recordings (network folder + its login, download speed and
  /// start time, margins, size cap): saved with the recordings list in
  /// `recordings.json` (RecordingService), which never travels, so the SMB
  /// share was missing after a transfer (owner, 2026-11-12). Only the
  /// settings go; the recordings and their files stay on their device.
  static const _recordingSettingsKey = 'vesper_recording_settings';

  Future<File> _recordingsFile() async =>
      File('${(await getApplicationSupportDirectory()).path}/recordings.json');

  Future<Map<String, dynamic>?> _recordingSettings() async {
    try {
      final f = await _recordingsFile();
      if (!await f.exists()) return null;
      final m = jsonDecode(await f.readAsString());
      final settings = m is Map ? m['settings'] : null;
      if (settings is! Map) return null;
      return Map<String, dynamic>.from(settings);
    } catch (_) {
      return null;
    }
  }

  /// Writes [incoming] into this device's `recordings.json`, keeping its
  /// recordings. A device folder (USB / SD path) means nothing on another
  /// box: this device's own choice is kept unless the folder is the
  /// network share.
  Future<void> _restoreRecordingSettings(Map incoming) async {
    try {
      final f = await _recordingsFile();
      Map<String, dynamic> file = {};
      if (await f.exists()) {
        final m = jsonDecode(await f.readAsString());
        if (m is Map) file = Map<String, dynamic>.from(m);
      }
      final mine = file['settings'] is Map
          ? Map<String, dynamic>.from(file['settings'] as Map)
          : <String, dynamic>{};
      final next = Map<String, dynamic>.from(incoming)..remove('folder');
      final folder = incoming['folder'];
      if (folder is String && folder.startsWith('smb://')) {
        next['folder'] = folder;
      } else if (mine['folder'] is String) {
        next['folder'] = mine['folder'];
      }
      file['settings'] = next;
      file['items'] ??= <Object>[];
      await f.parent.create(recursive: true);
      await f.writeAsString(jsonEncode(file));
    } catch (_) {
      // Recording isn't available here (no support folder): nothing to keep.
    }
  }

  /// Only a newly created viewer is a valid destination. Main is read-only.
  Future<void> copyMainToViewer(
    String id,
    Set<ProfileCopy> options, {
    required bool restricted,
  }) async {
    if (id == AppConstants.mainViewerId ||
        !ProfilePhotos.validId(id) ||
        getViewerProfiles().any((p) => p.id == id)) {
      throw ArgumentError('Invalid destination');
    }
    final selected = {...options};
    if (restricted) selected.remove(ProfileCopy.visibility);
    for (final key
        in _prefs.getKeys().where((k) => copyMainKey(k, selected)).toList()) {
      final target = _vk(key, viewerId: id);
      final value = _prefs.get(key);
      switch (value) {
        case String s:
          await _prefs.setString(target, s);
        case bool b:
          await _prefs.setBool(target, b);
        case int n:
          await _prefs.setInt(target, n);
        case double n:
          await _prefs.setDouble(target, n);
        case List<String> l:
          await _prefs.setStringList(target, [...l]);
      }
    }
    // A playlist some regular profile has turned off stays off for a new
    // profile (one kept for one person stays theirs); Main's choice is in
    // there, so "copy what Main hides" adds nothing to it.
    final off = {
      for (final p in getViewerProfiles())
        if (!p.isRestricted) ...getPlaylistsOff(viewerId: p.id),
    };
    if (off.isNotEmpty) await setPlaylistsOff(off, viewerId: id);
    if (selected.contains(ProfileCopy.history)) {
      final history = await readCacheFile('recently_played');
      if (history != null) {
        await writeCacheFile('recently_played_vp_$id', history);
      }
    }
  }

  /// [allowed]: a kids profile's allowlist, without adult-named groups
  /// (always hidden there, `isAdultGroupName`).
  int viewerGroupCount(
    String playlistId,
    String viewerId, {
    bool allowed = false,
  }) {
    final list = _prefs.getStringList(
          _vk(
            '${allowed ? AppConstants.keyShownGroups : AppConstants.keyHiddenGroups}_$playlistId',
            viewerId: viewerId,
          ),
        ) ??
        [];
    // Hidden groups name their tab (GroupHides): each name once.
    if (!allowed) return GroupHides.count(list.toSet());
    return list.where((g) => !isAdultGroupName(g)).length;
  }

  int viewerHiddenChannelCount(String playlistId, String viewerId) =>
      (_prefs.getStringList(
                _vk(
                  '${AppConstants.keyHiddenChannels}_$playlistId',
                  viewerId: viewerId,
                ),
              ) ??
              [])
          .length;

  /// See the "Viewer-profile scoping" section below for what this drives.
  /// Loaded once at [init] and kept in memory rather than read from
  /// [_prefs] on every single per-viewer getter/setter — `ViewerProfileService
  /// .switchTo` updates this (via [setActiveViewerId]) and the persisted
  /// value together, in that order, before anything else reads a
  /// per-viewer key again, so there's never a window where the two disagree.
  int viewerGeneration = 0;
  String _activeViewerId = AppConstants.mainViewerId;

  Future<void> init({String? viewerId, bool migrate = true}) async {
    _prefs = await SharedPreferences.getInstance();
    _activeViewerId = viewerId ??
        _prefs.getString(AppConstants.keyActiveViewerId) ??
        AppConstants.mainViewerId;
    if (migrate) {
      await _decideNewLookDefaults();
      await _migrateViewerPalettes();
      await _migrateViewerTabs();
      await _migrateViewerWideCards();
    }
  }

  /// Another Flutter engine may have committed episode checkpoints while this
  /// engine was suspended. Never write the cached snapshot back over them.
  Future<void> reloadPreferences() => _prefs.reload();

  String episodeAlertsKey(String viewerId) =>
      _vk(AppConstants.keyEpisodeAlerts, viewerId: viewerId);

  String getLanguage() => _prefs.getString(AppConstants.keyLanguage) ?? 'auto';

  /// [AppConstants.keyNewLookDefaults], decided at the first start of this
  /// build: a new install has no playlist, no theme picked and nothing
  /// watched.
  Future<void> _decideNewLookDefaults() async {
    if (!debugDecideNewLook) return;
    if (_prefs.containsKey(AppConstants.keyNewLookDefaults)) return;
    final fresh = getPlaylists().isEmpty &&
        !_prefs.containsKey(AppConstants.keyPaletteId) &&
        !_prefs.containsKey(AppConstants.keyLastChannelId) &&
        !_prefs.containsKey(AppConstants.keyOledBlack) &&
        !_prefs.containsKey(AppConstants.keyColumnLines);
    await _prefs.setString(
        AppConstants.keyNewLookDefaults, fresh ? 'yes' : 'no');
  }

  /// Tests: off in flutter_test_config (their empty settings would count as
  /// a new install); new_install_look_test turns it on.
  @visibleForTesting
  static bool debugDecideNewLook = true;

  /// A new install's look: OLED black, no column lines, Dark / Gold.
  bool get newLookDefaults =>
      _prefs.getString(AppConstants.keyNewLookDefaults) == 'yes';

  /// Snapshot the old shared colour for existing viewers once. Main's
  /// original key is read only; future profiles start with the default.
  Future<void> _migrateViewerPalettes() async {
    if (_prefs.getBool(AppConstants.keyViewerPalettesMigrated) == true) return;
    final legacy = _prefs.getString(AppConstants.keyPaletteId);
    if (legacy != null) {
      for (final viewer in getViewerProfiles()) {
        if (viewer.id == AppConstants.mainViewerId) continue;
        final key = _vk(AppConstants.keyPaletteId, viewerId: viewer.id);
        if (!_prefs.containsKey(key)) await _prefs.setString(key, legacy);
      }
    }
    await _prefs.setBool(AppConstants.keyViewerPalettesMigrated, true);
  }

  /// The Tabs switches and Minimalist are per viewer since 2026-11-25 (owner:
  /// his wife's profile turned Minimalist on, hid Movies / TV Shows, showed
  /// the Media Hub, and his own profile had it all too). They were one
  /// device-wide setting before: copy it once to every existing viewer so
  /// nobody's tabs change with the update. Main keeps the bare keys; a
  /// profile made later starts with every tab shown.
  static const _viewerTabKeys = [
    AppConstants.keyHideMoviesShows,
    AppConstants.keyHideMovies,
    AppConstants.keyHideShows,
    AppConstants.keyHideLiveTv,
    AppConstants.keyHideSportsTrak,
    AppConstants.keyHideWhatsNew,
    AppConstants.keyHideArchive,
    AppConstants.keyHideRecordings,
    AppConstants.keyHideMultiview,
    AppConstants.keyHideHome,
    AppConstants.keyMinimalist,
    AppConstants.keyMinimalistBefore,
  ];

  Future<void> _migrateViewerTabs() async {
    if (_prefs.getBool(AppConstants.keyViewerTabsMigrated) == true) return;
    for (final viewer in getViewerProfiles()) {
      if (viewer.id == AppConstants.mainViewerId) continue;
      for (final base in _viewerTabKeys) {
        final value = _prefs.get(base);
        final key = _vk(base, viewerId: viewer.id);
        if (value == null || _prefs.containsKey(key)) continue;
        if (value is bool) await _prefs.setBool(key, value);
        if (value is String) await _prefs.setString(key, value);
      }
    }
    await _prefs.setBool(AppConstants.keyViewerTabsMigrated, true);
  }

  /// Wide cards was one device-wide switch until 2026-12-12 (Posters:
  /// Vertical / Wide is per profile now): copy it once to every existing
  /// profile so nobody's cards change with the update. Main keeps the bare
  /// key; a profile made later starts with Vertical.
  Future<void> _migrateViewerWideCards() async {
    if (_prefs.getBool(AppConstants.keyWideCardsMigrated) == true) return;
    final value = _prefs.getBool(AppConstants.keyWideCards);
    if (value != null) {
      for (final viewer in getViewerProfiles()) {
        if (viewer.id == AppConstants.mainViewerId) continue;
        final key = _vk(AppConstants.keyWideCards, viewerId: viewer.id);
        if (!_prefs.containsKey(key)) await _prefs.setBool(key, value);
      }
    }
    await _prefs.setBool(AppConstants.keyWideCardsMigrated, true);
  }

  Future<Directory> _ensureCacheDir() async {
    final existing = _cacheDir;
    if (existing != null) return existing;
    final base = await getTemporaryDirectory();
    final dir = Directory('${base.path}/nox_cache');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _cacheDir = dir;
    unawaited(_dropLeftoverParts(dir));
    return dir;
  }

  /// A write cut off (app killed, box switched off) leaves its `.part`
  /// beside the file ([_writeWhole]): gone at the next start. Only old ones:
  /// a write of this run may be under way.
  static Future<void> _dropLeftoverParts(Directory dir) async {
    try {
      final before = DateTime.now().subtract(const Duration(minutes: 10));
      await for (final f in dir.list()) {
        if (f is! File || !f.path.endsWith('.part')) continue;
        if ((await f.lastModified()).isBefore(before)) await f.delete();
      }
    } catch (_) {
      // Nothing to tidy, or the folder went meanwhile.
    }
  }

  // --- Generic on-disk JSON cache -----------------------------------------

  Future<void> writeCacheFile(String name, String content) async {
    final dir = await _ensureCacheDir();
    try {
      await _writeWhole(dir, name, content);
    } on PathNotFoundException {
      // Android can clear the cache folder while the app runs (MIBOX4,
      // LOG-V5ET8S: every recently_played write failed until restart).
      await dir.create(recursive: true);
      await _writeWhole(dir, name, content);
    }
  }

  static int _cacheWrites = 0;

  /// Whole or not at all: written beside the file and renamed over it, so a
  /// box switched off mid-write, or a read during the write, never meets
  /// half a file.
  Future<void> _writeWhole(Directory dir, String name, String content) async {
    final file = File('${dir.path}/$name.json');
    final part = File('${dir.path}/~${DateTime.now().microsecondsSinceEpoch}'
        '-${_cacheWrites++}.part');
    await part.writeAsString(content, flush: true);
    try {
      await part.rename(file.path);
    } on FileSystemException {
      // Windows refuses while a reader holds the old file open.
      await file.writeAsString(content);
      await part.delete();
    }
  }

  /// Path of a cache file if it exists, for callers that read *and*
  /// decode it on a background isolate. [readCacheFile] reads on the
  /// calling isolate, and `File.readAsString` does its whole UTF-8 decode
  /// there as one uninterrupted task — measured on real hardware as ~43%
  /// of the main thread's time across a cold start, because the big cache
  /// files (live channels, EPG) are tens of MB and channel names full of
  /// non-ASCII (superscript "ᴴᴰ", "ᴿᴬᵂ"...) force the slow two-byte decode
  /// path. With Dart now sharing Android's main thread, a remote key press
  /// that lands during one of those decodes can wait past Android's 5s
  /// input timeout and get the app killed as not responding. Handing the
  /// isolate a path instead also avoids copying the whole decoded string
  /// into it, which `compute(decode, rawString)` did on the main thread too.
  Future<String?> cacheFilePath(String name) async {
    final dir = await _ensureCacheDir();
    final file = File('${dir.path}/$name.json');
    return await file.exists() ? file.path : null;
  }

  /// Where a raw (non-JSON) cache file `<name>.<ext>` lives, next to the
  /// JSON caches, whether it exists yet or not.
  Future<String> rawCachePath(String name, String ext) async =>
      '${(await _ensureCacheDir()).path}/$name.$ext';

  /// Every viewer's Continue Watching history file (`recently_played`,
  /// `recently_played_vp_<id>`, see PlaybackService) by cache name, for
  /// cloud sync.
  Future<Map<String, String>> recentlyPlayedFiles() async {
    final out = <String, String>{};
    try {
      final dir = await _ensureCacheDir();
      await for (final f in dir.list()) {
        final name = f.uri.pathSegments.last;
        if (f is! File || !isRecentlyPlayedFile(name.replaceAll('.json', ''))) {
          continue;
        }
        try {
          out[name.substring(0, name.length - 5)] = await f.readAsString();
        } catch (_) {}
      }
    } catch (_) {
      // No cache folder (cleared meanwhile, or tests): nothing to report;
      // cloud sync reads a missing history as unchanged.
    }
    return out;
  }

  static bool isRecentlyPlayedFile(String name) =>
      RegExp(r'^recently_played(_vp_[A-Za-z0-9_-]+)?$').hasMatch(name);

  Future<String?> readCacheFile(String name) async {
    final dir = await _ensureCacheDir();
    final file = File('${dir.path}/$name.json');
    if (!await file.exists()) return null;
    try {
      return await file.readAsString();
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteCacheFile(String name) async {
    final dir = await _ensureCacheDir();
    final file = File('${dir.path}/$name.json');
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// The cache files named after a playlist (`<base>_<playlist id>.json` /
  /// `.m3u`, `PlaylistSession._cacheName`): its live list, category lists
  /// and M3U copies.
  static const _playlistCacheBases = [
    AppConstants.cacheFileLiveFirstSeen,
    AppConstants.cacheFileM3uChannels,
    AppConstants.cacheFileM3uSource,
    AppConstants.cacheFileM3uCatalog,
    AppConstants.cacheFileLiveChannels,
    AppConstants.cacheFileLiveCategories,
    AppConstants.cacheFileVodCategories,
    AppConstants.cacheFileSeriesCategories,
  ];

  static final _playlistCacheName =
      RegExp('^(${_playlistCacheBases.join('|')})_(.+)\\.(json|m3u)\$');

  /// The playlist id a cache file [name] belongs to, or null.
  @visibleForTesting
  static String? playlistOfCacheFile(String name) =>
      _playlistCacheName.firstMatch(name)?.group(2);

  /// Bytes of the cache files per playlist id (Storage page).
  Future<Map<String, int>> playlistCacheBytes() async {
    final out = <String, int>{};
    try {
      final dir = await _ensureCacheDir();
      await for (final f in dir.list()) {
        if (f is! File) continue;
        final id = playlistOfCacheFile(f.uri.pathSegments.last);
        if (id == null) continue;
        try {
          out[id] = (out[id] ?? 0) + await f.length();
        } catch (_) {}
      }
    } catch (_) {}
    return out;
  }

  /// Deletes the cache files of [ids] (a removed or turned-off playlist's
  /// lists: they download again if it comes back). Returns the bytes freed.
  Future<int> deletePlaylistCacheFiles(Set<String> ids) async {
    if (ids.isEmpty) return 0;
    var bytes = 0;
    try {
      final dir = await _ensureCacheDir();
      await for (final f in dir.list()) {
        if (f is! File) continue;
        final id = playlistOfCacheFile(f.uri.pathSegments.last);
        if (id == null || !ids.contains(id)) continue;
        try {
          final size = await f.length();
          await f.delete();
          bytes += size;
        } catch (_) {}
      }
    } catch (_) {}
    return bytes;
  }

  // --- Multi-playlist list --------------------------------------------------

  /// Every read and write of the list also tells [PlaylistUserAgent] each
  /// playlist's User-Agent (its downloads and streams look it up by id).
  List<PlaylistProfile> getPlaylists() {
    final raw = _prefs.getString(AppConstants.keyPlaylists);
    if (raw == null || raw.isEmpty) {
      PlaylistUserAgent.instance.notePlaylists(const []);
      return [];
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    final playlists = decoded
        .map((e) => PlaylistProfile.fromJson(e as Map<String, dynamic>))
        .toList();
    PlaylistUserAgent.instance.notePlaylists(playlists);
    return playlists;
  }

  Future<void> setPlaylists(List<PlaylistProfile> playlists) {
    PlaylistUserAgent.instance.notePlaylists(playlists);
    return _prefs.setString(
      AppConstants.keyPlaylists,
      jsonEncode(playlists.map((p) => p.toJson()).toList()),
    );
  }

  bool getMigratedToMultiPlaylist() =>
      _prefs.getBool(AppConstants.keyMigratedToMultiPlaylist) ?? false;
  Future<void> setMigratedToMultiPlaylist(bool value) =>
      _prefs.setBool(AppConstants.keyMigratedToMultiPlaylist, value);

  // --- Legacy single-playlist scalars — read-only, migration use only ------
  // See AppConstants' doc comment on these keys: nothing writes any of these
  // anymore, they only feed PlaylistManager._migrateLegacySinglePlaylist.

  String? getLegacyM3uUrl() => _prefs.getString(AppConstants.keyM3uUrl);
  String? getLegacyEpgUrl() => _prefs.getString(AppConstants.keyEpgUrl);
  String getLegacyPlaylistMode() =>
      _prefs.getString(AppConstants.keyPlaylistMode) ?? 'm3u';
  String? getLegacyXtreamServer() =>
      _prefs.getString(AppConstants.keyXtreamServer);
  String? getLegacyXtreamUsername() =>
      _prefs.getString(AppConstants.keyXtreamUsername);
  String? getLegacyXtreamPassword() =>
      _prefs.getString(AppConstants.keyXtreamPassword);
  bool getLegacyPlaylistEnabled() =>
      _prefs.getBool(AppConstants.keyPlaylistEnabled) ?? true;
  Set<String> getLegacyHiddenGroups() =>
      (_prefs.getStringList(AppConstants.keyHiddenGroups) ?? []).toSet();
  Set<String> getLegacyFavoritedGroups() =>
      (_prefs.getStringList(AppConstants.keyFavoritedGroups) ?? []).toSet();
  int getLegacySyncFrequencyDays() =>
      _prefs.getInt(AppConstants.keySyncFrequencyDays) ??
      AppConstants.defaultSyncFrequencyDays;
  DateTime? getLegacyLastFullSyncAt() {
    final raw = _prefs.getString(AppConstants.keyLastFullSyncAt);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  int getRefreshInterval() {
    final stored = _prefs.getInt(AppConstants.keyRefreshInterval);
    // A pre-database install stored 15-120 min — not an option any more.
    // 60 is again (Every hour), but only when picked since then: an old
    // install's 60 would otherwise come back as an hourly update.
    if (stored == AppConstants.hourlyRefreshMinutes &&
        _prefs.getBool(AppConstants.keyRefreshHourly) != true) {
      return AppConstants.defaultRefreshIntervalMinutes;
    }
    return AppConstants.refreshIntervalOptions.contains(stored)
        ? stored!
        : AppConstants.defaultRefreshIntervalMinutes;
  }

  Future<void> setRefreshInterval(int minutes) async {
    if (minutes == AppConstants.hourlyRefreshMinutes) {
      await _prefs.setBool(AppConstants.keyRefreshHourly, true);
    } else {
      await _prefs.remove(AppConstants.keyRefreshHourly);
    }
    await _prefs.setInt(AppConstants.keyRefreshInterval, minutes);
  }

  /// Null/empty means "release-date sorting is off" — `TmdbEnrichmentService`
  /// treats a missing key as a no-op rather than erroring, so a user who
  /// never sets one just never sees that sort option do anything, instead
  /// of a hard failure.
  String? getTmdbApiKey() => _prefs.getString(AppConstants.keyTmdbApiKey);
  Future<void> setTmdbApiKey(String key) =>
      _prefs.setString(AppConstants.keyTmdbApiKey, key);

  /// Settings > Media Hub > Custom posters — see `ArchivePosters`.
  String getArchivePosterPattern() =>
      _prefs.getString(AppConstants.keyArchivePosterPattern) ?? '';
  Future<void> setArchivePosterPattern(String pattern) =>
      _prefs.setString(AppConstants.keyArchivePosterPattern, pattern);

  /// Settings > Playlists & sources > Dispatcharr: the server and its API
  /// key as JSON (`DispatcharrLogin`), '' = not connected. Goes with a
  /// transfer, sync and backups; one without it keeps this device's.
  String getDispatcharr() =>
      _prefs.getString(AppConstants.keyDispatcharr) ?? '';
  Future<void> setDispatcharr(String json) => json.isEmpty
      ? _prefs.remove(AppConstants.keyDispatcharr)
      : _prefs.setString(AppConstants.keyDispatcharr, json);

  /// Settings > Dispatcharr > Sources in the player ([DispatcharrSources]
  /// name), '' = the default. Transfers and syncs, like the sign-in.
  String getDispatcharrSources() =>
      _prefs.getString(AppConstants.keyDispatcharrSources) ?? '';
  Future<void> setDispatcharrSources(String name) =>
      _prefs.setString(AppConstants.keyDispatcharrSources, name);

  /// Settings > Playlists & sources > Tuliprox: the Web UI address, user
  /// name and token as JSON (`TuliproxLogin`), '' = not connected. Goes
  /// with a transfer, sync and backups; one without it keeps this
  /// device's. Each
  /// device refreshes the token itself (hourly while used, `Tuliprox
  /// ._fresh`); a synced newer one arrives at that device's next launch.
  String getTuliprox() => _prefs.getString(AppConstants.keyTuliprox) ?? '';
  Future<void> setTuliprox(String json) => json.isEmpty
      ? _prefs.remove(AppConstants.keyTuliprox)
      : _prefs.setString(AppConstants.keyTuliprox, json);

  /// Tuliprox servers whose Player API a playlist's own login reaches,
  /// found in `player_api.php` (`server_info.player_api_path`): JSON
  /// `{host: base URL}`. Holds no login. Device-only.
  String getTuliproxFound() =>
      _prefs.getString(AppConstants.keyTuliproxFound) ?? '';

  /// Cloud sync's note of where the sync lives (`SyncEngine.homeNote`).
  Future<void> setSyncHome(String note) =>
      _prefs.setString(AppConstants.keySyncHome, note);
  Future<void> setTuliproxFound(String json) => json.isEmpty
      ? _prefs.remove(AppConstants.keyTuliproxFound)
      : _prefs.setString(AppConstants.keyTuliproxFound, json);

  /// The day (YYYY-MM-DD) the "subscription ends soon" card last showed
  /// (`ProviderExpiryOverlay`): once a day at most. Device-only.
  String getProviderExpiryNoticeDay() =>
      _prefs.getString(AppConstants.keyProviderExpiryNoticeDay) ?? '';
  Future<void> setProviderExpiryNoticeDay(String day) =>
      _prefs.setString(AppConstants.keyProviderExpiryNoticeDay, day);

  /// Settings > Playback > Stream badges — see `StreamBadges`.
  /// See [AppConstants.keyMyLiveStyles] (`MyLiveStyles`).
  String getMyLiveStyles() =>
      _prefs.getString(AppConstants.keyMyLiveStyles) ?? '';
  Future<void> setMyLiveStyles(String json) => json.isEmpty
      ? _prefs.remove(AppConstants.keyMyLiveStyles)
      : _prefs.setString(AppConstants.keyMyLiveStyles, json);

  String getStreamBadgesUrl() =>
      _prefs.getString(AppConstants.keyStreamBadgesUrl) ?? '';
  Future<void> setStreamBadgesUrl(String url) =>
      _prefs.setString(AppConstants.keyStreamBadgesUrl, url);
  int getStreamBadgesFetched() =>
      _prefs.getInt(AppConstants.keyStreamBadgesFetched) ?? 0;
  Future<void> setStreamBadgesFetched(int ms) =>
      _prefs.setInt(AppConstants.keyStreamBadgesFetched, ms);
  bool getStreamBadgesOn() =>
      _prefs.getBool(AppConstants.keyStreamBadgesOn) ?? true;
  Future<void> setStreamBadgesOn(bool on) =>
      _prefs.setBool(AppConstants.keyStreamBadgesOn, on);

  /// Settings > Media Hub > Debrid accounts — see `DebridApi`.
  String? getRealDebridToken() =>
      _prefs.getString(AppConstants.keyRealDebridToken);
  Future<void> setRealDebridToken(String token) =>
      _prefs.setString(AppConstants.keyRealDebridToken, token);
  String? getTorBoxKey() => _prefs.getString(AppConstants.keyTorBoxKey);
  Future<void> setTorBoxKey(String key) =>
      _prefs.setString(AppConstants.keyTorBoxKey, key);

  /// Subtitle add-ons, see AddonService. Null = never saved (defaults).
  String? getAddonsJson() => _prefs.getString(AppConstants.keyAddons);
  Future<void> setAddonsJson(String json) =>
      _prefs.setString(AppConstants.keyAddons, json);

  /// Archive tab sources (ArchiveService). Null = never saved (none).
  double getDesktopVolume() =>
      _prefs.getDouble(AppConstants.keyDesktopVolume) ?? 100;
  Future<void> setDesktopVolume(double value) =>
      _prefs.setDouble(AppConstants.keyDesktopVolume, value);

  /// A computer: draw video without the GPU path (Settings > Playback >
  /// Software video). Device-only. On by default on Linux, where the GPU
  /// path shows wrong colours (see `desktopSoftwareVideo`).
  bool getDesktopSoftwareVideo() =>
      _prefs.getBool('vesper_desktop_software_video') ?? Platform.isLinux;
  Future<void> setDesktopSoftwareVideo(bool value) =>
      _prefs.setBool('vesper_desktop_software_video', value);

  bool getDesktopMuted() =>
      _prefs.getBool(AppConstants.keyDesktopMuted) ?? false;
  Future<void> setDesktopMuted(bool value) =>
      _prefs.setBool(AppConstants.keyDesktopMuted, value);

  String? getArchiveFavoritesJson() =>
      _prefs.getString(_vk(AppConstants.keyArchiveFavorites));
  Future<void> setArchiveFavoritesJson(String? json) => json == null
      ? _prefs.remove(_vk(AppConstants.keyArchiveFavorites))
      : _prefs.setString(_vk(AppConstants.keyArchiveFavorites), json);

  String? getArchiveHistoryJson() =>
      _prefs.getString(_vk(AppConstants.keyArchiveHistory));
  Future<void> setArchiveHistoryJson(String? json) => json == null
      ? _prefs.remove(_vk(AppConstants.keyArchiveHistory))
      : _prefs.setString(_vk(AppConstants.keyArchiveHistory), json);

  /// Profile-scoped Media Hub presentation and playback preferences.
  String? getArchiveOptionsJson(String section) =>
      _prefs.getString(_vk('vesper_archive_$section'));
  Future<void> setArchiveOptionsJson(String section, String json) =>
      _prefs.setString(_vk('vesper_archive_$section'), json);

  String? getArchiveRecentSearchesJson() =>
      _prefs.getString(_vk(AppConstants.keyArchiveRecentSearches));
  Future<void> setArchiveRecentSearchesJson(String json) =>
      _prefs.setString(_vk(AppConstants.keyArchiveRecentSearches), json);

  String? getArchiveSourcesJson() =>
      _prefs.getString(AppConstants.keyArchiveSources);
  bool getArchiveCinemetaCatalog() =>
      _prefs.getBool(AppConstants.keyArchiveCinemetaCatalog) ?? true;
  Future<void> setArchiveCinemetaCatalog(bool on) =>
      _prefs.setBool(AppConstants.keyArchiveCinemetaCatalog, on);
  Future<void> setArchiveSourcesJson(String json) =>
      _prefs.setString(AppConstants.keyArchiveSources, json);

  /// Per viewer (see [AppConstants.keyArchiveSourcePrefs]); [viewerId] =
  /// another profile's (a source's Profiles picker), else the one in use.
  String? getArchiveSourcePrefsJson({String? viewerId}) => _prefs.getString(
        _vk(AppConstants.keyArchiveSourcePrefs, viewerId: viewerId),
      );
  Future<void> setArchiveSourcePrefsJson(String json, {String? viewerId}) =>
      _prefs.setString(
        _vk(AppConstants.keyArchiveSourcePrefs, viewerId: viewerId),
        json,
      );

  /// Languages picked from online subtitles (add-on codes like "fre"),
  /// most recent first — the player's Subtitles list offers them directly.
  String? getSeriesSubtitlesJson() =>
      _prefs.getString(_vk(AppConstants.keySeriesSubtitles));
  Future<void> setSeriesSubtitlesJson(String json) =>
      _prefs.setString(_vk(AppConstants.keySeriesSubtitles), json);

  /// Subtitle sync per title (`SubtitleDelay`), per viewer: [viewerId] = the
  /// profile a pending save belongs to, else the one in use.
  String? getSubtitleDelaysJson({String? viewerId}) =>
      _prefs.getString(_vk(AppConstants.keySubtitleDelays, viewerId: viewerId));
  Future<void> setSubtitleDelaysJson(String json, {String? viewerId}) => _prefs
      .setString(_vk(AppConstants.keySubtitleDelays, viewerId: viewerId), json);

  String getPreferredAudioLanguage() =>
      _prefs.getString(_vk(AppConstants.keyPreferredAudioLanguage)) ?? '';
  Future<void> setPreferredAudioLanguage(String value) =>
      _prefs.setString(_vk(AppConstants.keyPreferredAudioLanguage), value);
  String getPreferredSubtitleLanguage() =>
      _prefs.getString(_vk(AppConstants.keyPreferredSubtitleLanguage)) ?? 'off';
  Future<void> setPreferredSubtitleLanguage(String value) =>
      _prefs.setString(_vk(AppConstants.keyPreferredSubtitleLanguage), value);
  String? getAudioTrackChoicesJson() =>
      _prefs.getString(_vk(AppConstants.keyAudioTrackChoices));
  Future<void> setAudioTrackChoicesJson(String value) =>
      _prefs.setString(_vk(AppConstants.keyAudioTrackChoices), value);

  List<String> getOnlineSubtitleLangs() =>
      _prefs.getStringList(AppConstants.keyOnlineSubtitleLangs) ?? const [];
  Future<void> addOnlineSubtitleLang(String lang) {
    final list = [lang, ...getOnlineSubtitleLangs().where((l) => l != lang)];
    return _prefs.setStringList(
      AppConstants.keyOnlineSubtitleLangs,
      list.take(3).toList(),
    );
  }

  /// When "What's New" was last TMDB-enriched — see
  /// `PlaylistManager.refreshWhatsNewTmdbIfDue`'s doc comment. Null means
  /// never (a freshly-added key, or TMDB sorting never used at all).
  DateTime? getWhatsNewTmdbLastRefreshed() {
    final raw =
        _prefs.getString(_vk(AppConstants.keyWhatsNewTmdbLastRefreshed)) ??
            _prefs.getString(AppConstants.keyWhatsNewTmdbLastRefreshed);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setWhatsNewTmdbLastRefreshed(DateTime time,
          {String? viewerId}) =>
      _prefs.setString(
        _vk(AppConstants.keyWhatsNewTmdbLastRefreshed, viewerId: viewerId),
        time.toIso8601String(),
      );

  /// See `AppConstants.keyWhatsNewVodIds`'s doc comment. Empty (not null)
  /// when never refreshed yet — callers treat that as "nothing curated
  /// yet". Per profile; one that never made its own list reads Main's.
  List<String> getWhatsNewVodIds() =>
      _prefs.getStringList(_vk(AppConstants.keyWhatsNewVodIds)) ??
      _prefs.getStringList(AppConstants.keyWhatsNewVodIds) ??
      [];
  List<String> getOwnWhatsNewVodIds() =>
      _prefs.getStringList(_vk(AppConstants.keyWhatsNewVodIds)) ?? [];
  Future<void> setWhatsNewVodIds(List<String> ids, {String? viewerId}) =>
      _prefs.setStringList(
          _vk(AppConstants.keyWhatsNewVodIds, viewerId: viewerId), ids);

  List<String> getWhatsNewSeriesIds() =>
      _prefs.getStringList(_vk(AppConstants.keyWhatsNewSeriesIds)) ??
      _prefs.getStringList(AppConstants.keyWhatsNewSeriesIds) ??
      [];
  List<String> getOwnWhatsNewSeriesIds() =>
      _prefs.getStringList(_vk(AppConstants.keyWhatsNewSeriesIds)) ?? [];
  Future<void> setWhatsNewSeriesIds(List<String> ids, {String? viewerId}) =>
      _prefs.setStringList(
          _vk(AppConstants.keyWhatsNewSeriesIds, viewerId: viewerId), ids);

  /// The day and playlists this profile's list was last matched against.
  String? getWhatsNewBuiltFor() =>
      _prefs.getString(_vk(AppConstants.keyWhatsNewBuiltFor));
  Future<void> setWhatsNewBuiltFor(String value, {String? viewerId}) =>
      _prefs.setString(
          _vk(AppConstants.keyWhatsNewBuiltFor, viewerId: viewerId), value);

  bool getTime24h() => _prefs.getBool(AppConstants.keyTime24h) ?? true;
  Future<void> setTime24h(bool value) =>
      _prefs.setBool(AppConstants.keyTime24h, value);

  String? getSkippedUpdateVersion() =>
      _prefs.getString(AppConstants.keySkippedUpdateVersion);
  Future<void> setSkippedUpdateVersion(String version) =>
      _prefs.setString(AppConstants.keySkippedUpdateVersion, version);

  /// Check for Updates' Update channel ([AppConstants.keyUpdateChannel]).
  String? getUpdateChannel() => _prefs.getString(AppConstants.keyUpdateChannel);
  Future<void> setUpdateChannel(String channel) =>
      _prefs.setString(AppConstants.keyUpdateChannel, channel);

  /// Apple TV touch surface ([AppConstants.keyAppleTvTouch]).
  String? getAppleTvTouch() => _prefs.getString(AppConstants.keyAppleTvTouch);
  Future<void> setAppleTvTouch(String level) =>
      _prefs.setString(AppConstants.keyAppleTvTouch, level);

  bool getShowClock() => _prefs.getBool(AppConstants.keyShowClock) ?? true;
  Future<void> setShowClock(bool value) =>
      _prefs.setBool(AppConstants.keyShowClock, value);

  bool getPlayerClock() => _prefs.getBool(AppConstants.keyPlayerClock) ?? false;
  Future<void> setPlayerClock(bool value) =>
      _prefs.setBool(AppConstants.keyPlayerClock, value);

  /// "Don't show this again" on the Multiview connections tip.
  bool getMultiviewHideTips() =>
      _prefs.getBool(AppConstants.keyMultiviewHideTips) ?? false;
  Future<void> setMultiviewHideTips(bool value) =>
      _prefs.setBool(AppConstants.keyMultiviewHideTips, value);

  /// Multiview's frame saver (device-only): 'auto' = only when the box can't
  /// decode every screen, 'always', 'off'.
  String getMultiviewFrameSaver() =>
      _prefs.getString(AppConstants.keyMultiviewFrameSaver) ?? 'auto';
  Future<void> setMultiviewFrameSaver(String value) =>
      _prefs.setString(AppConstants.keyMultiviewFrameSaver, value);

  /// Settings > General: open the last live channel fullscreen right after
  /// the splash (Android; Windows always does). Off = the "Hold > to resume"
  /// pill only.
  bool getResumeLastChannelAtStartup() =>
      _prefs.getBool(AppConstants.keyResumeLastChannelAtStartup) ?? true;
  Future<void> setResumeLastChannelAtStartup(bool value) =>
      _prefs.setBool(AppConstants.keyResumeLastChannelAtStartup, value);
  bool getResumeLastChannelInGuide() =>
      _prefs.getBool(AppConstants.keyResumeLastChannelInGuide) ?? false;
  Future<void> setResumeLastChannelInGuide(bool value) =>
      _prefs.setBool(AppConstants.keyResumeLastChannelInGuide, value);
  bool getHideMoviesShows() =>
      _prefs.getBool(_vk(AppConstants.keyHideMoviesShows)) ?? false;
  Future<void> setHideMoviesShows(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideMoviesShows), value);

  /// Navigation switches (per viewer since 2026-11-25), visible by default.
  bool getHideLiveTv() =>
      _prefs.getBool(_vk(AppConstants.keyHideLiveTv)) ?? false;
  Future<void> setHideLiveTv(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideLiveTv), value);
  bool getHideSportsTrak() =>
      _prefs.getBool(_vk(AppConstants.keyHideSportsTrak)) ?? false;
  Future<void> setHideSportsTrak(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideSportsTrak), value);
  bool getSportsOff() => _prefs.getBool(AppConstants.keySportsOff) ?? false;
  Future<void> setSportsOff(bool value) async {
    await _prefs.setBool(AppConstants.keySportsOff, value);
    onSportsNotificationsChanged?.call();
  }

  bool getHideWhatsNew() =>
      _prefs.getBool(_vk(AppConstants.keyHideWhatsNew)) ?? false;
  Future<void> setHideWhatsNew(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideWhatsNew), value);

  /// Separate Movies / TV Shows switches; unset = the old combined one.
  bool getHideMovies() =>
      B2BPanelFlags.hideOnDemand ||
      (_prefs.getBool(_vk(AppConstants.keyHideMovies)) ?? getHideMoviesShows());
  Future<void> setHideMovies(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideMovies), value);
  bool getHideShows() =>
      B2BPanelFlags.hideOnDemand ||
      (_prefs.getBool(_vk(AppConstants.keyHideShows)) ?? getHideMoviesShows());
  Future<void> setHideShows(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideShows), value);
  bool getVideoFill() => _prefs.getBool(AppConstants.keyVideoFill) ?? false;
  Future<void> setVideoFill(bool value) =>
      _prefs.setBool(AppConstants.keyVideoFill, value);

  /// The player's picture mode (`VideoFit.name`); before it existed, the
  /// Fill switch above (on = crop).
  String getVideoFit() =>
      _prefs.getString(AppConstants.keyVideoFit) ??
      (getVideoFill() ? 'crop' : 'fit');
  Future<void> setVideoFit(String value) async {
    await _prefs.setString(AppConstants.keyVideoFit, value);
    // Older builds (a downgrade) still read the switch.
    await setVideoFill(value != 'fit');
  }

  /// Null = never set by the user (AppPreferences uses the device default).
  bool? getHideVideoOnSports() =>
      _prefs.getBool(AppConstants.keyHideVideoOnSports);
  Future<void> setHideVideoOnSports(bool value) =>
      _prefs.setBool(AppConstants.keyHideVideoOnSports, value);

  Set<String> getReal4kChannels() =>
      (_prefs.getStringList(AppConstants.keyReal4kChannels) ?? const [])
          .toSet();
  Future<void> setReal4kChannels(Set<String> ids) =>
      _prefs.setStringList(AppConstants.keyReal4kChannels, ids.toList());

  Set<String> getHdrChannels() =>
      (_prefs.getStringList(AppConstants.keyHdrChannels) ?? const []).toSet();
  Future<void> setHdrChannels(Set<String> ids) =>
      _prefs.setStringList(AppConstants.keyHdrChannels, ids.toList());

  Set<String> getAtmosTitles() =>
      (_prefs.getStringList(AppConstants.keyAtmosTitles) ?? const []).toSet();
  Future<void> setAtmosTitles(Set<String> ids) =>
      _prefs.setStringList(AppConstants.keyAtmosTitles, ids.toList());

  Set<String> getMpvTlsHosts() =>
      (_prefs.getStringList(AppConstants.keyMpvTlsHosts) ?? const []).toSet();
  Future<void> setMpvTlsHosts(Set<String> hosts) =>
      _prefs.setStringList(AppConstants.keyMpvTlsHosts, hosts.toList());

  /// Expand catalog's last sort for [category] ('vod'/'series'), by name.
  String? getCatalogSort(String category) =>
      _prefs.getString('${AppConstants.keyCatalogSortPrefix}$category');
  Future<void> setCatalogSort(String category, String sort) =>
      _prefs.setString('${AppConstants.keyCatalogSortPrefix}$category', sort);

  String? getArchiveReadyWatch() =>
      _prefs.getString(AppConstants.keyArchiveReadyWatch);
  Future<void> setArchiveReadyWatch(String json) =>
      _prefs.setString(AppConstants.keyArchiveReadyWatch, json);

  bool getLaunchWithProfiles() =>
      _prefs.getBool(AppConstants.keyLaunchWithProfiles) ?? false;
  Future<void> setLaunchWithProfiles(bool value) =>
      _prefs.setBool(AppConstants.keyLaunchWithProfiles, value);

  /// Minutes away before a locked profile asks its PIN again (0 = every
  /// time the app is left), 5 until chosen.
  int getProfileRelockMinutes() =>
      _prefs.getInt(AppConstants.keyProfileRelock) ?? 5;
  Future<void> setProfileRelockMinutes(int minutes) =>
      _prefs.setInt(AppConstants.keyProfileRelock, minutes);

  bool getFastStartup() => _prefs.getBool(AppConstants.keyFastStartup) ?? true;

  /// VesperTV's own on-screen keyboard: see [AppConstants.keyTvKeyboard].
  bool getTvKeyboard() => _prefs.getBool(AppConstants.keyTvKeyboard) ?? false;

  Future<void> setTvKeyboard(bool value) =>
      _prefs.setBool(AppConstants.keyTvKeyboard, value);

  /// See [AppConstants.keyTvKeyboardAsked].
  bool getTvKeyboardAsked() =>
      _prefs.getBool(AppConstants.keyTvKeyboardAsked) ?? false;

  Future<void> setTvKeyboardAsked() =>
      _prefs.setBool(AppConstants.keyTvKeyboardAsked, true);

  /// The first-setup walkthrough's progress, JSON ([AppConstants
  /// .keyWalkthrough]); null removes it.
  String? getWalkthroughProgress() =>
      _prefs.getString(AppConstants.keyWalkthrough);
  Future<void> setWalkthroughProgress(String? json) => json == null
      ? _prefs.remove(AppConstants.keyWalkthrough)
      : _prefs.setString(AppConstants.keyWalkthrough, json);

  bool getAskBeforeExit() =>
      _prefs.getBool(AppConstants.keyAskBeforeExit) ?? false;

  bool getLauncherRows() =>
      _prefs.getBool(AppConstants.keyLauncherRows) ?? true;
  Future<void> setLauncherRows(bool value) =>
      _prefs.setBool(AppConstants.keyLauncherRows, value);
  bool getLauncherLive() =>
      _prefs.getBool(AppConstants.keyLauncherLive) ?? true;
  bool getLauncherSearch() =>
      _prefs.getBool(AppConstants.keyLauncherSearch) ?? true;
  Future<void> setLauncherSearch(bool value) =>
      _prefs.setBool(AppConstants.keyLauncherSearch, value);
  Future<void> setLauncherLive(bool value) =>
      _prefs.setBool(AppConstants.keyLauncherLive, value);
  String? getLauncherState() => _prefs.getString(AppConstants.keyLauncherState);
  Future<void> setLauncherState(String json) =>
      _prefs.setString(AppConstants.keyLauncherState, json);

  /// Show key (`playlistId:seriesId`) -> {after: episode id, next: the
  /// following episode's channel JSON}. See [AppConstants.keyNextEpisodes].
  Map<String, dynamic> getNextEpisodes() {
    final raw = _prefs.getString(_vk(AppConstants.keyNextEpisodes));
    if (raw == null) return {};
    try {
      final map = jsonDecode(raw);
      return map is Map<String, dynamic> ? map : {};
    } catch (_) {
      return {};
    }
  }

  Future<void> setNextEpisodes(Map<String, dynamic> map) =>
      _prefs.setString(_vk(AppConstants.keyNextEpisodes), jsonEncode(map));

  /// Catch-up places (`CatchupResume`): `liveChannelId|programmeStart` ->
  /// [playhead, programme end, noted] in epoch seconds. Null removes them.
  String? getCatchupPlaces() =>
      _prefs.getString(_vk(AppConstants.keyCatchupPlaces));
  Future<void> setCatchupPlaces(String? json) => json == null
      ? _prefs.remove(_vk(AppConstants.keyCatchupPlaces))
      : _prefs.setString(_vk(AppConstants.keyCatchupPlaces), json);

  /// The key the viewer in use keeps them under (`CatchupResume` reads
  /// again after a profile switch).
  String catchupPlacesKey() => _vk(AppConstants.keyCatchupPlaces);

  /// Guide link -> minutes its programmes are moved (Settings > TV guide
  /// (EPG) > Guide times; [AppConstants.keyGuideShifts]).
  Map<String, int> getGuideShifts() {
    final raw = _prefs.getString(AppConstants.keyGuideShifts);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return const {};
      return {
        for (final e in map.entries)
          if (e.key is String && e.value is num && (e.value as num) != 0)
            e.key as String: (e.value as num).toInt(),
      };
    } catch (_) {
      return const {};
    }
  }

  /// 0 = the guide's own times again.
  Future<void> setGuideShift(String url, int minutes) {
    final all = {...getGuideShifts()};
    if (minutes == 0) {
      all.remove(url);
    } else {
      all[url] = minutes;
    }
    return all.isEmpty
        ? _prefs.remove(AppConstants.keyGuideShifts)
        : _prefs.setString(AppConstants.keyGuideShifts, jsonEncode(all));
  }

  /// The guide links the free guides by country made (`FreeGuideFill`).
  String? getFreeGuideLinks() =>
      _prefs.getString(AppConstants.keyFreeGuideLinks);
  Future<void> setFreeGuideLinks(String json) =>
      _prefs.setString(AppConstants.keyFreeGuideLinks, json);
  Future<void> setFastStartup(bool value) =>
      _prefs.setBool(AppConstants.keyFastStartup, value);
  Future<void> setAskBeforeExit(bool value) =>
      _prefs.setBool(AppConstants.keyAskBeforeExit, value);

  bool getBackgroundSync() =>
      _prefs.getBool(AppConstants.keyBackgroundSync) ?? false;
  Future<void> setBackgroundSync(bool value) =>
      _prefs.setBool(AppConstants.keyBackgroundSync, value);

  /// See [AppConstants.keyContentUpdates].
  bool getContentUpdates() =>
      _prefs.getBool(AppConstants.keyContentUpdates) ?? false;
  Future<void> setContentUpdates(bool value) =>
      _prefs.setBool(AppConstants.keyContentUpdates, value);

  /// See [AppConstants.keyContentUpdateTime]: "HH:mm" or null (off).
  String? getContentUpdateTime() =>
      _prefs.getString(AppConstants.keyContentUpdateTime);
  Future<void> setContentUpdateTime(String? hhmm) => hhmm == null
      ? _prefs.remove(AppConstants.keyContentUpdateTime)
      : _prefs.setString(AppConstants.keyContentUpdateTime, hhmm);

  /// See [AppConstants.keyContentTimeOffset]; null = not picked yet.
  int? getContentTimeOffset() =>
      _prefs.getInt(AppConstants.keyContentTimeOffset);
  Future<void> setContentTimeOffset(int minutes) =>
      _prefs.setInt(AppConstants.keyContentTimeOffset, minutes);

  /// See [AppConstants.keyAutoStart].
  String getAutoStart() =>
      AutoStart.normalize(_prefs.getString(AppConstants.keyAutoStart));
  Future<void> setAutoStart(String value) =>
      _prefs.setString(AppConstants.keyAutoStart, AutoStart.normalize(value));

  /// Settings > Backup & devices > Storage's switches (device-only, off).
  bool getStorageSmallPictures() =>
      _prefs.getBool(AppConstants.keyStorageSmallPictures) ?? false;
  Future<void> setStorageSmallPictures(bool on) =>
      _prefs.setBool(AppConstants.keyStorageSmallPictures, on);
  bool getStorageAutoCompact() =>
      _prefs.getBool(AppConstants.keyStorageAutoCompact) ?? false;
  Future<void> setStorageAutoCompact(bool on) =>
      _prefs.setBool(AppConstants.keyStorageAutoCompact, on);
  bool getStorageShortGuide() =>
      _prefs.getBool(AppConstants.keyStorageShortGuide) ?? false;
  Future<void> setStorageShortGuide(bool on) =>
      _prefs.setBool(AppConstants.keyStorageShortGuide, on);
  bool getStorageLowNoticeShown() =>
      _prefs.getBool(AppConstants.keyStorageLowNotice) ?? false;
  Future<void> setStorageLowNoticeShown() =>
      _prefs.setBool(AppConstants.keyStorageLowNotice, true);

  /// Bytes per second this device compacted at last time; null = never.
  int? getStorageCompactSpeed() =>
      _prefs.getInt(AppConstants.keyStorageCompactSpeed);
  Future<void> setStorageCompactSpeed(int bytesPerSecond) =>
      _prefs.setInt(AppConstants.keyStorageCompactSpeed, bytesPerSecond);

  /// See [AppConstants.keyContentUpdatesNextDue]. 0 = check at the next run.
  Future<void> setContentUpdatesNextDue(DateTime? at) => _prefs.setInt(
        AppConstants.keyContentUpdatesNextDue,
        at?.millisecondsSinceEpoch ?? 0,
      );

  String? getLiveGroupSort() => _prefs.getString(AppConstants.keyLiveGroupSort);
  Future<void> setLiveGroupSort(String value) =>
      _prefs.setString(AppConstants.keyLiveGroupSort, value);

  String? getStartSection() => _prefs.getString(AppConstants.keyStartSection);
  bool getStartSectionPending() =>
      _prefs.getBool(AppConstants.keyStartSectionPending) ?? false;
  Future<void> setStartSectionPending(bool value) =>
      _prefs.setBool(AppConstants.keyStartSectionPending, value);
  Future<void> setStartSection(String value) =>
      _prefs.setString(AppConstants.keyStartSection, value);

  /// V-Musik settings > V-Musik server > Keep running when VesperTV is
  /// closed (Windows; DesktopTray).
  bool getMusicServerBackground() =>
      _prefs.getBool(AppConstants.keyMusicServerBackground) ?? false;
  Future<void> setMusicServerBackground(bool value) =>
      _prefs.setBool(AppConstants.keyMusicServerBackground, value);

  /// V-Musik settings > App > Music only (AppPreferences.musicOnly).
  bool getMusicOnly() => _prefs.getBool(AppConstants.keyMusicOnly) ?? false;
  Future<void> setMusicOnly(bool value) =>
      _prefs.setBool(AppConstants.keyMusicOnly, value);

  double getSubtitleScale() =>
      _prefs.getDouble(AppConstants.keySubtitleScale) ?? 1.0;
  Future<void> setSubtitleScale(double value) =>
      _prefs.setDouble(AppConstants.keySubtitleScale, value);

  String getSubtitleBackground() =>
      _prefs.getString(AppConstants.keySubtitleBackground) ?? 'box';
  Future<void> setSubtitleBackground(String value) =>
      _prefs.setString(AppConstants.keySubtitleBackground, value);
  String getSubtitleColour() =>
      _prefs.getString(AppConstants.keySubtitleColour) ?? 'white';
  Future<void> setSubtitleColour(String value) =>
      _prefs.setString(AppConstants.keySubtitleColour, value);
  String getSubtitleFont() =>
      _prefs.getString(AppConstants.keySubtitleFont) ?? '';
  Future<void> setSubtitleFont(String value) =>
      _prefs.setString(AppConstants.keySubtitleFont, value);

  bool getAudioPassthrough() =>
      _prefs.getBool(AppConstants.keyAudioPassthrough) ?? false;
  Future<void> setAudioPassthrough(bool value) =>
      _prefs.setBool(AppConstants.keyAudioPassthrough, value);

  int getAudioDelayMs() => _prefs.getInt(AppConstants.keyAudioDelayMs) ?? 0;
  Future<void> setAudioDelayMs(int value) =>
      _prefs.setInt(AppConstants.keyAudioDelayMs, value);

  // --- Vesper AI ----------------------------------------------------------

  String? getAiProvider() => _prefs.getString(AppConstants.keyAiProvider);
  String? getAiModel() => _prefs.getString(AppConstants.keyAiModel);
  String? getAiApiKey() => _prefs.getString(AppConstants.keyAiApiKey);
  String? getAiBaseUrl() => _prefs.getString(AppConstants.keyAiBaseUrl);

  /// Saves the Your AI form at once; an empty value removes that key.
  Future<void> setAiConfig({
    required String? provider,
    required String model,
    required String apiKey,
    required String baseUrl,
  }) async {
    Future<void> put(String key, String? v) => v == null || v.trim().isEmpty
        ? _prefs.remove(key)
        : _prefs.setString(key, v.trim());
    await put(AppConstants.keyAiProvider, provider);
    await put(AppConstants.keyAiModel, model);
    await put(AppConstants.keyAiApiKey, apiKey);
    await put(AppConstants.keyAiBaseUrl, baseUrl);
  }

  bool getAiVoiceButton() =>
      _prefs.getBool(AppConstants.keyAiVoiceButton) ?? false;
  Future<void> setAiVoiceButton(bool value) =>
      _prefs.setBool(AppConstants.keyAiVoiceButton, value);

  /// The remote key the user taught Settings > Vesper AI (a Flutter
  /// LogicalKeyboardKey id), or null.
  int? getAiLearnedKey() => _prefs.getInt(AppConstants.keyAiLearnedKey);
  Future<void> setAiLearnedKey(int? keyId) => keyId == null
      ? _prefs.remove(AppConstants.keyAiLearnedKey)
      : _prefs.setInt(AppConstants.keyAiLearnedKey, keyId);

  bool getAiSpeakReplies() =>
      _prefs.getBool(AppConstants.keyAiSpeakReplies) ?? false;
  Future<void> setAiSpeakReplies(bool value) =>
      _prefs.setBool(AppConstants.keyAiSpeakReplies, value);

  String? getAiLinkSecret() => _prefs.getString(AppConstants.keyAiLinkSecret);
  Future<void> setAiLinkSecret(String? secret) => secret == null
      ? _prefs.remove(AppConstants.keyAiLinkSecret)
      : _prefs.setString(AppConstants.keyAiLinkSecret, secret);

  bool getAiLinkEnabled() =>
      _prefs.getBool(AppConstants.keyAiLinkEnabled) ?? false;
  Future<void> setAiLinkEnabled(bool value) =>
      _prefs.setBool(AppConstants.keyAiLinkEnabled, value);

  /// Play on TV's receiver switch; null = never set (the device's default).
  bool? getPlayOnTvOn() => _prefs.getBool(AppConstants.keyPlayOnTvOn);
  Future<void> setPlayOnTvOn(bool value) =>
      _prefs.setBool(AppConstants.keyPlayOnTvOn, value);

  String? getPlayOnTvIdentity() =>
      _prefs.getString(AppConstants.keyPlayOnTvIdentity);
  Future<void> setPlayOnTvIdentity(String json) =>
      _prefs.setString(AppConstants.keyPlayOnTvIdentity, json);

  String? getPlayOnTvAllowed() =>
      _prefs.getString(AppConstants.keyPlayOnTvAllowed);
  Future<void> setPlayOnTvAllowed(String? json) => json == null
      ? _prefs.remove(AppConstants.keyPlayOnTvAllowed)
      : _prefs.setString(AppConstants.keyPlayOnTvAllowed, json);

  String? getPhoneSetup() => _prefs.getString(AppConstants.keyPhoneSetup);
  Future<void> setPhoneSetup(String? value) => value == null
      ? _prefs.remove(AppConstants.keyPhoneSetup)
      : _prefs.setString(AppConstants.keyPhoneSetup, value);

  String? getRemoteTv() => _prefs.getString(AppConstants.keyRemoteTv);
  Future<void> setRemoteTv(String id) =>
      _prefs.setString(AppConstants.keyRemoteTv, id);

  /// See [AppConstants.keyAiEditorUndo].
  String? getAiEditorUndo() =>
      _prefs.getString(_vk(AppConstants.keyAiEditorUndo));
  Future<void> setAiEditorUndo(String json) =>
      _prefs.setString(_vk(AppConstants.keyAiEditorUndo), json);

  /// See [AppConstants.keyAiGuideUndo].
  String? getAiGuideUndo() => _prefs.getString(AppConstants.keyAiGuideUndo);
  Future<void> setAiGuideUndo(String json) =>
      _prefs.setString(AppConstants.keyAiGuideUndo, json);

  bool getAiConfirmRemotePlay() =>
      _prefs.getBool(AppConstants.keyAiConfirmRemotePlay) ?? true;
  Future<void> setAiConfirmRemotePlay(bool value) =>
      _prefs.setBool(AppConstants.keyAiConfirmRemotePlay, value);

  /// The ✨ Vesper 🎙️ row in the TV menu (and the phone header mic).
  bool getAiShortcut() => _prefs.getBool(AppConstants.keyAiShortcut) ?? true;
  Future<void> setAiShortcut(bool value) =>
      _prefs.setBool(AppConstants.keyAiShortcut, value);

  String? getVesperWatchList() =>
      _prefs.getString(_vk(AppConstants.keyVesperWatchList));
  Future<void> setVesperWatchList(String json) =>
      _prefs.setString(_vk(AppConstants.keyVesperWatchList), json);

  String? getAiPhoneToken() => _prefs.getString(AppConstants.keyAiPhoneToken);
  Future<void> setAiPhoneToken(String token) =>
      _prefs.setString(AppConstants.keyAiPhoneToken, token);

  bool getVideoMediaOverlay() =>
      _prefs.getBool(AppConstants.keyVideoMediaOverlay) ?? false;
  Future<void> setVideoMediaOverlay(bool value) =>
      _prefs.setBool(AppConstants.keyVideoMediaOverlay, value);

  /// The switch, or [onByDefault] when it was never touched (MainActivity
  /// uses the same default: on for a TV box, off for a phone or tablet).
  bool getNativeVideoSurface({bool onByDefault = true}) =>
      _prefs.getBool(AppConstants.keyNativeVideoSurface) ?? onByDefault;
  Future<void> setNativeVideoSurface(bool value) =>
      _prefs.setBool(AppConstants.keyNativeVideoSurface, value);

  bool getUiTexture() => _prefs.getBool(AppConstants.keyUiTexture) ?? true;
  Future<void> setUiTexture(bool value) =>
      _prefs.setBool(AppConstants.keyUiTexture, value);

  /// Off by default everywhere. Apple TV was on by default (TestFlight 968):
  /// with the Apple TV's own Match Frame Rate on, every movie closed the app
  /// (GitHub #20; off = they play), cause not found yet: off until a test box
  /// shows the switch works (dev-notes/apple-tv.md, "Match frame rate").
  /// Settings > Playback > Video player (Apple, 18+): `auto` by default.
  String getPlayerEngine() =>
      _prefs.getString(AppConstants.keyPlayerEngine) ?? 'auto';
  Future<void> setPlayerEngine(String value) =>
      _prefs.setString(AppConstants.keyPlayerEngine, value);

  bool getMatchFrameRate() =>
      _prefs.getBool(AppConstants.keyMatchFrameRate) ?? false;
  Future<void> setMatchFrameRate(bool value) =>
      _prefs.setBool(AppConstants.keyMatchFrameRate, value);
  bool getMatch5060Only() =>
      _prefs.getBool(AppConstants.keyMatch5060Only) ?? false;
  Future<void> setMatch5060Only(bool value) =>
      _prefs.setBool(AppConstants.keyMatch5060Only, value);
  bool getMatchResolution() =>
      _prefs.getBool(AppConstants.keyMatchResolution) ?? false;
  Future<void> setMatchResolution(bool value) =>
      _prefs.setBool(AppConstants.keyMatchResolution, value);

  /// Null = never chosen (auto, see AppPreferences.compatVideo).
  bool? getCompatVideo() => _prefs.getBool(AppConstants.keyCompatVideo);

  String? getDeviceDefaults() =>
      _prefs.getString(AppConstants.keyDeviceDefaults);
  Future<void> setDeviceDefaults(String json) =>
      _prefs.setString(AppConstants.keyDeviceDefaults, json);
  Future<void> setCompatVideo(bool value) =>
      _prefs.setBool(AppConstants.keyCompatVideo, value);

  /// Settings > General > Data pool display (off by default).
  /// On by default since 2026-11-05 (owner); on TV it only opens from the
  /// player's options row (Stream info), never on OK.
  bool getDataPool() => _prefs.getBool(AppConstants.keyDataPool) ?? true;
  Future<void> setDataPool(bool value) =>
      _prefs.setBool(AppConstants.keyDataPool, value);

  /// Settings > Advanced > Data pool overlay (off by default): the ticked
  /// lines (`DataOverlayOptions`) stay in a corner while a stream plays.
  bool getDataOverlay() => _prefs.getBool(AppConstants.keyDataOverlay) ?? false;
  Future<void> setDataOverlay(bool value) =>
      _prefs.setBool(AppConstants.keyDataOverlay, value);
  String? getDataOverlayItems() =>
      _prefs.getString(AppConstants.keyDataOverlayItems);
  Future<void> setDataOverlayItems(String value) =>
      _prefs.setString(AppConstants.keyDataOverlayItems, value);
  String? getDataOverlayCorner() =>
      _prefs.getString(AppConstants.keyDataOverlayCorner);
  Future<void> setDataOverlayCorner(String value) =>
      _prefs.setString(AppConstants.keyDataOverlayCorner, value);
  int? getDataOverlayTransparency() =>
      _prefs.getInt(AppConstants.keyDataOverlayTransparency);
  Future<void> setDataOverlayTransparency(int value) =>
      _prefs.setInt(AppConstants.keyDataOverlayTransparency, value);
  int? getDataOverlaySize() => _prefs.getInt(AppConstants.keyDataOverlaySize);
  Future<void> setDataOverlaySize(int value) =>
      _prefs.setInt(AppConstants.keyDataOverlaySize, value);
  bool getDataOverlayShown() =>
      _prefs.getBool(AppConstants.keyDataOverlayShown) ?? true;
  Future<void> setDataOverlayShown(bool value) =>
      _prefs.setBool(AppConstants.keyDataOverlayShown, value);

  /// Multiview's Stream info: the overlay's lines on every screen.
  bool getDataOverlayMultiview() =>
      _prefs.getBool(AppConstants.keyDataOverlayMultiview) ?? false;
  Future<void> setDataOverlayMultiview(bool value) =>
      _prefs.setBool(AppConstants.keyDataOverlayMultiview, value);

  /// Settings > Playback > Catch-up: keep playing past the programme it was
  /// started on (off by default: it stops at the programme's end).
  bool getCatchupKeepPlaying() =>
      _prefs.getBool(AppConstants.keyCatchupKeepPlaying) ?? false;
  Future<void> setCatchupKeepPlaying(bool value) =>
      _prefs.setBool(AppConstants.keyCatchupKeepPlaying, value);

  /// Playlist ids whose Xtream catch-up asks the `.ts` link
  /// (services/catchup_format.dart).
  Set<String> getCatchupTsPlaylists() =>
      (_prefs.getStringList(AppConstants.keyCatchupTsPlaylists) ?? const [])
          .toSet();
  Future<void> setCatchupTsPlaylists(Set<String> ids) => _prefs.setStringList(
        AppConstants.keyCatchupTsPlaylists,
        ids.toList()..sort(),
      );

  bool getSkipSegments() =>
      _prefs.getBool(AppConstants.keySkipSegments) ?? true;
  Future<void> setSkipSegments(bool value) =>
      _prefs.setBool(AppConstants.keySkipSegments, value);

  /// Settings > Playback > Up Next: when the next episode starts by itself.
  /// `early` = 30 s before the end (default, the original behaviour),
  /// `end` = when the episode ends, `off` = never (no countdown either).
  String getUpNextMode() {
    final v = _prefs.getString(AppConstants.keyUpNextMode);
    return v == 'end' || v == 'off' ? v! : 'early';
  }

  Future<void> setUpNextMode(String mode) =>
      _prefs.setString(AppConstants.keyUpNextMode, mode);

  bool getMixFavoritePlaylists() =>
      _prefs.getBool(AppConstants.keyMixFavoritePlaylists) ?? false;
  Future<void> setMixFavoritePlaylists(bool value) =>
      _prefs.setBool(AppConstants.keyMixFavoritePlaylists, value);

  /// See [AppConstants.keyMixGroupPlaylists] (per viewer).
  bool getMixGroupPlaylists() =>
      _prefs.getBool(_vk(AppConstants.keyMixGroupPlaylists)) ?? false;
  Future<void> setMixGroupPlaylists(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyMixGroupPlaylists), value);

  /// See [AppConstants.keyMixedGroupOrder] (per viewer).
  List<String> getMixedGroupOrder({String? viewerId}) =>
      _prefs.getStringList(
          _vk(AppConstants.keyMixedGroupOrder, viewerId: viewerId)) ??
      const [];
  Future<void> setMixedGroupOrder(List<String> keys, {String? viewerId}) =>
      _prefs.setStringList(
          _vk(AppConstants.keyMixedGroupOrder, viewerId: viewerId), keys);

  /// Live group [from] of [playlistId], now [to]: its place in the mixed
  /// order follows (into a title already there = that one's place).
  Future<void> renameMixedGroup(
      String playlistId, String from, String to) async {
    final order = getMixedGroupOrder();
    final old = '$playlistId::$from', next = '$playlistId::$to';
    final at = order.indexOf(old);
    if (at < 0 || from == to) return;
    final list = [...order];
    if (list.contains(next)) {
      list.removeAt(at);
    } else {
      list[at] = next;
    }
    await setMixedGroupOrder(list);
  }

  bool getShowGroupCounts() =>
      _prefs.getBool(AppConstants.keyShowGroupCounts) ?? false;
  Future<void> setShowGroupCounts(bool value) =>
      _prefs.setBool(AppConstants.keyShowGroupCounts, value);

  bool getKeepGroupsOpen() =>
      _prefs.getBool(AppConstants.keyKeepGroupsOpen) ?? false;
  Future<void> setKeepGroupsOpen(bool value) =>
      _prefs.setBool(AppConstants.keyKeepGroupsOpen, value);
  bool getGroupsFollowFocus() =>
      _prefs.getBool(AppConstants.keyGroupsFollowFocus) ?? false;
  Future<void> setGroupsFollowFocus(bool value) =>
      _prefs.setBool(AppConstants.keyGroupsFollowFocus, value);
  bool getPreviewBadges() =>
      _prefs.getBool(AppConstants.keyPreviewBadges) ?? true;
  Future<void> setPreviewBadges(bool value) =>
      _prefs.setBool(AppConstants.keyPreviewBadges, value);
  bool getPanelKeepOpen() =>
      _prefs.getBool(AppConstants.keyPanelKeepOpen) ?? false;
  Future<void> setPanelKeepOpen(bool value) =>
      _prefs.setBool(AppConstants.keyPanelKeepOpen, value);
  bool getPanelZapOnMove() =>
      _prefs.getBool(AppConstants.keyPanelZapOnMove) ?? false;
  Future<void> setPanelZapOnMove(bool value) =>
      _prefs.setBool(AppConstants.keyPanelZapOnMove, value);
  // V-Musik (per viewer). A Kids profile starts without it (YouTube Music's
  // explicit songs); a parent turns it on in its Tabs settings.
  bool getHideMusic() =>
      _prefs.getBool(_vk(AppConstants.keyHideMusic)) ??
      getViewerProfiles().any((p) => p.id == _activeViewerId && p.isRestricted);
  Future<void> setHideMusic(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideMusic), value);
  String? getMusicLibrary() =>
      _prefs.getString(_vk(AppConstants.keyMusicLibrary));
  Future<void> setMusicLibrary(String json) =>
      _prefs.setString(_vk(AppConstants.keyMusicLibrary), json);
  String? getMusicHistory() =>
      _prefs.getString(_vk(AppConstants.keyMusicHistory));
  Future<void> setMusicHistory(String? json) => json == null
      ? _prefs.remove(_vk(AppConstants.keyMusicHistory))
      : _prefs.setString(_vk(AppConstants.keyMusicHistory), json);
  String? getMusicQueue() => _prefs.getString(_vk(AppConstants.keyMusicQueue));
  Future<void> setMusicQueue(String? json) => json == null
      ? _prefs.remove(_vk(AppConstants.keyMusicQueue))
      : _prefs.setString(_vk(AppConstants.keyMusicQueue), json);
  String? getMusicSettings() =>
      _prefs.getString(_vk(AppConstants.keyMusicSettings));
  Future<void> setMusicSettings(String json) =>
      _prefs.setString(_vk(AppConstants.keyMusicSettings), json);
  // V-Musik's look (glass of the phone's bars, Now playing's background):
  // per profile, synced like the app's other look settings.
  String? getMusicLook() => _prefs.getString(_vk(AppConstants.keyMusicLook));
  Future<void> setMusicLook(String json) =>
      _prefs.setString(_vk(AppConstants.keyMusicLook), json);
  // V-Musik's sound (MusicSound): this device's speakers and headphones, so
  // one for every profile, and never synced or transferred.
  String? getMusicSound() => _prefs.getString(AppConstants.keyMusicSound);
  Future<void> setMusicSound(String json) =>
      _prefs.setString(AppConstants.keyMusicSound, json);

  bool getHideArchive() =>
      _prefs.getBool(_vk(AppConstants.keyHideArchive)) ?? false;
  Future<void> setHideArchive(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideArchive), value);
  bool getHideRecordings() =>
      _prefs.getBool(_vk(AppConstants.keyHideRecordings)) ?? false;
  Future<void> setHideRecordings(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideRecordings), value);
  bool getHideCatchupGroup() =>
      _prefs.getBool(AppConstants.keyHideCatchupGroup) ?? false;
  Future<void> setHideCatchupGroup(bool value) =>
      _prefs.setBool(AppConstants.keyHideCatchupGroup, value);
  bool getHideHistoryGroup() =>
      _prefs.getBool(_vk(AppConstants.keyHideHistoryGroup)) ?? false;
  Future<void> setHideHistoryGroup(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideHistoryGroup), value);
  bool getHideBrowseHistory() =>
      _prefs.getBool(_vk(AppConstants.keyHideBrowseHistory)) ?? false;
  Future<void> setHideBrowseHistory(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideBrowseHistory), value);
  bool getHideMultiview() =>
      _prefs.getBool(_vk(AppConstants.keyHideMultiview)) ?? false;
  Future<void> setHideMultiview(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideMultiview), value);
  bool getHideHome() => _prefs.getBool(_vk(AppConstants.keyHideHome)) ?? false;
  Future<void> setHideHome(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideHome), value);
  bool getShowNewsTab() =>
      _prefs.getBool(_vk(AppConstants.keyShowNewsTab)) ?? false;
  Future<void> setShowNewsTab(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyShowNewsTab), value);
  String? getNewsPrefs() => _prefs.getString(_vk(AppConstants.keyNewsPrefs));
  Future<void> setNewsPrefs(String value) =>
      _prefs.setString(_vk(AppConstants.keyNewsPrefs), value);
  String? getNewsBank() => _prefs.getString(AppConstants.keyNewsBank);
  int getNewsBankAt() => _prefs.getInt(AppConstants.keyNewsBankAt) ?? 0;
  Future<void> setNewsBank(String json, int at) async {
    await _prefs.setString(AppConstants.keyNewsBank, json);
    await _prefs.setInt(AppConstants.keyNewsBankAt, at);
  }

  List<String> getNewsBreakingSeen() =>
      _prefs.getStringList(AppConstants.keyNewsBreakingSeen) ?? const [];
  Future<void> setNewsBreakingSeen(List<String> value) =>
      _prefs.setStringList(AppConstants.keyNewsBreakingSeen, value);

  /// The profile in use is a Kids profile.
  bool get activeViewerRestricted =>
      getViewerProfiles().any((p) => p.id == _activeViewerId && p.isRestricted);

  bool getShowFavouritesTab() =>
      _prefs.getBool(_vk(AppConstants.keyShowFavouritesTab)) ?? false;
  Future<void> setShowFavouritesTab(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyShowFavouritesTab), value);

  /// See [AppConstants.keyColumnTabOrder]; null = 1.0.75's order.
  String? getColumnTabOrder() =>
      _prefs.getString(_vk(AppConstants.keyColumnTabOrder));
  Future<void> setColumnTabOrder(String? json) => json == null
      ? _prefs.remove(_vk(AppConstants.keyColumnTabOrder))
      : _prefs.setString(_vk(AppConstants.keyColumnTabOrder), json);

  /// See [AppConstants.keyTabOrder]; null = the default layout.
  String? getTabOrder() => _prefs.getString(_vk(AppConstants.keyTabOrder));
  Future<void> setTabOrder(String? json) => json == null
      ? _prefs.remove(_vk(AppConstants.keyTabOrder))
      : _prefs.setString(_vk(AppConstants.keyTabOrder), json);

  /// See [AppConstants.keyOnDemandDefault]; 'movies' unless set.
  String getOnDemandDefault() =>
      _prefs.getString(_vk(AppConstants.keyOnDemandDefault)) ?? 'movies';
  Future<void> setOnDemandDefault(String id) =>
      _prefs.setString(_vk(AppConstants.keyOnDemandDefault), id);

  /// See [AppConstants.keyTitleLinkOpens]; 'ask' unless set
  /// ([TitleLinkOpens]).
  String getTitleLinkOpens() =>
      _prefs.getString(_vk(AppConstants.keyTitleLinkOpens)) ?? 'ask';
  Future<void> setTitleLinkOpens(String id) =>
      _prefs.setString(_vk(AppConstants.keyTitleLinkOpens), id);
  bool getMinimalist() =>
      _prefs.getBool(_vk(AppConstants.keyMinimalist)) ?? false;
  Future<void> setMinimalist(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyMinimalist), value);
  String? getMinimalistBefore() =>
      _prefs.getString(_vk(AppConstants.keyMinimalistBefore));
  Future<void> setMinimalistBefore(String? json) => json == null
      ? _prefs.remove(_vk(AppConstants.keyMinimalistBefore))
      : _prefs.setString(_vk(AppConstants.keyMinimalistBefore), json);
  Future<void> clearStartSection() =>
      _prefs.remove(AppConstants.keyStartSection);

  /// Settings > General: the "Hold > to resume" reminder pill (Android and
  /// Windows). Off hides only the pill; hold-Right still resumes.
  bool getShowResumePill() =>
      _prefs.getBool(AppConstants.keyShowResumePill) ?? false;
  Future<void> setShowResumePill(bool value) =>
      _prefs.setBool(AppConstants.keyShowResumePill, value);

  /// Where the resume reminder sits ([LiveResumeHint.pillPlace]): 'middle'
  /// (bottom middle, the default), 'right' or 'left'.
  String getResumePillPlace() {
    final v = _prefs.getString(AppConstants.keyResumePillPlace);
    return v == 'right' || v == 'left' ? v! : 'middle';
  }

  Future<void> setResumePillPlace(String value) =>
      _prefs.setString(AppConstants.keyResumePillPlace, value);

  /// Hide only the active viewer's Home profiles strip.
  bool getHideProfiles() =>
      _prefs.getBool(_vk(AppConstants.keyHideProfiles)) ?? false;
  Future<void> setHideProfiles(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHideProfiles), value);

  bool getWallpaperOnProfiles({String? viewerId}) =>
      _prefs.getBool(
        _vk(AppConstants.keyWallpaperOnProfiles, viewerId: viewerId),
      ) ??
      false;
  Future<void> setWallpaperOnProfiles(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyWallpaperOnProfiles), value);

  /// Remote buttons ([RemoteButtons]): raw JSON, per viewer, device only.
  String? getRemoteButtons() =>
      _prefs.getString(_vk(AppConstants.keyRemoteButtons));
  Future<void> setRemoteButtons(String? json) => json == null
      ? _prefs.remove(_vk(AppConstants.keyRemoteButtons))
      : _prefs.setString(_vk(AppConstants.keyRemoteButtons), json);
  String? getPlayerArrows() =>
      _prefs.getString(_vk(AppConstants.keyPlayerArrows));
  Future<void> setPlayerArrows(String? json) => json == null
      ? _prefs.remove(_vk(AppConstants.keyPlayerArrows))
      : _prefs.setString(_vk(AppConstants.keyPlayerArrows), json);

  bool getHomeMiniPlayer() =>
      _prefs.getBool(_vk(AppConstants.keyHomeMiniPlayer)) ?? true;
  Future<void> setHomeMiniPlayer(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHomeMiniPlayer), value);

  /// Settings > Playback > Live TV (per viewer, on by default).
  bool getKeepLiveOnPages() =>
      _prefs.getBool(_vk(AppConstants.keyKeepLiveOnPages)) ?? true;
  Future<void> setKeepLiveOnPages(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyKeepLiveOnPages), value);

  /// Home's What's New spotlight (Media Hub's, `HubSpotlight`): per viewer,
  /// off by default.
  bool getHomeWhatsNew() =>
      _prefs.getBool(_vk(AppConstants.keyHomeWhatsNew)) ?? false;
  Future<void> setHomeWhatsNew(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHomeWhatsNew), value);

  /// Home's Continue Watching: one row (false, the look before 2026-12-06
  /// and the owner's pick) or the playlists' and Media Hub's apart. Per
  /// viewer.
  bool getHomeContinueApart() =>
      _prefs.getBool(_vk(AppConstants.keyHomeContinueApart)) ?? false;
  Future<void> setHomeContinueApart(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHomeContinueApart), value);

  /// When each title last started here (ms), at most [_playedAtMax].
  /// Decoded once per saved value (the Movies tab reads it while building).
  Map<String, int> getPlayedAt() {
    final raw = _prefs.getString(_vk(AppConstants.keyPlayedAt));
    if (raw != _playedAtRaw) {
      _playedAtRaw = raw;
      _playedAt = Map.unmodifiable(_intMap(AppConstants.keyPlayedAt));
    }
    return _playedAt;
  }

  String? _playedAtRaw;
  Map<String, int> _playedAt = const {};
  Future<void> setPlayedAt(String channelId, int ms) {
    final map = {...getPlayedAt()}..remove(channelId);
    map[channelId] = ms;
    while (map.length > _playedAtMax) {
      map.remove(map.keys.first);
    }
    return _prefs.setString(_vk(AppConstants.keyPlayedAt), jsonEncode(map));
  }

  static const _playedAtMax = 300;

  /// Trakt-paused movies taken off Continue Watching: id -> the paused_at
  /// (ms) they were taken off at (a newer pause brings one back).
  Map<String, int> getTraktPausedHidden() =>
      _intMap(AppConstants.keyTraktPausedHidden);
  Future<void> setTraktPausedHidden(Map<String, int> map) =>
      _prefs.setString(_vk(AppConstants.keyTraktPausedHidden), jsonEncode(map));

  Map<String, int> _intMap(String key) {
    try {
      final raw = _prefs.getString(_vk(key));
      if (raw == null) return {};
      return {
        for (final e in (jsonDecode(raw) as Map).entries)
          if (e.value is int) '${e.key}': e.value as int
      };
    } catch (_) {
      return {};
    }
  }

  /// Search's Sort chip per category (view id -> `SearchSort.id`).
  Map<String, String> getSearchSorts() {
    try {
      final raw = _prefs.getString(_vk(AppConstants.keySearchSorts));
      if (raw == null) return {};
      return Map<String, String>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  Future<void> setSearchSort(String view, String sort) {
    final map = getSearchSorts()..[view] = sort;
    return _prefs.setString(_vk(AppConstants.keySearchSorts), jsonEncode(map));
  }

  /// Movies' ([movies]) or TV Shows' own search: its results as a grid
  /// instead of rows.
  bool getTabSearchGrid({required bool movies}) =>
      _prefs.getBool(_tabSearchGridKey(movies)) ?? false;
  Future<void> setTabSearchGrid(bool value, {required bool movies}) =>
      _prefs.setBool(_tabSearchGridKey(movies), value);
  String _tabSearchGridKey(bool movies) =>
      _vk('${AppConstants.keyTabSearchGrid}_${movies ? 'movies' : 'shows'}');

  /// Media Hub's What's New slideshow (`HubSpotlight` at the top of Movies /
  /// TV Shows): per viewer, on by default.
  bool getHubWhatsNew() =>
      _prefs.getBool(_vk(AppConstants.keyHubWhatsNew)) ?? true;
  Future<void> setHubWhatsNew(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyHubWhatsNew), value);

  /// Home page rows for the active viewer (see `HomeRows`).
  List<String>? getHomeRows() =>
      _prefs.getStringList(_vk(AppConstants.keyHomeRows));
  Future<void> setHomeRows(List<String> ids) =>
      _prefs.setStringList(_vk(AppConstants.keyHomeRows), ids);

  /// See [AppConstants.keyHomeCategories].
  List<String> getHomeCategories() =>
      _prefs.getStringList(_vk(AppConstants.keyHomeCategories)) ??
      const <String>[];
  Future<void> setHomeCategories(List<String> values) {
    final key = _vk(AppConstants.keyHomeCategories);
    return values.isEmpty
        ? _prefs.remove(key)
        : _prefs.setStringList(key, values);
  }

  /// Settings > Playback > Player bar / Options row transparency, percent;
  /// 15 = the player's menus as they were before the settings.
  int _playerMenuPercent(String key) => (_prefs.getInt(_vk(key)) ??
          _prefs.getInt(_vk(AppConstants.keyPlayerMenuTransparency)) ??
          15)
      .clamp(0, 100);
  int getPlayerBarTransparency() =>
      _playerMenuPercent(AppConstants.keyPlayerBarTransparency);
  Future<void> setPlayerBarTransparency(int value) => _prefs.setInt(
        _vk(AppConstants.keyPlayerBarTransparency),
        value.clamp(0, 100).toInt(),
      );
  int getPlayerOptionsTransparency() =>
      _playerMenuPercent(AppConstants.keyPlayerOptionsTransparency);
  Future<void> setPlayerOptionsTransparency(int value) => _prefs.setInt(
        _vk(AppConstants.keyPlayerOptionsTransparency),
        value.clamp(0, 100).toInt(),
      );

  /// The TV player's options row order (tile ids, see
  /// `ReorderableOptionTiles`); empty = the default order.
  List<String> getPlayerOptionsOrder() =>
      _prefs.getStringList(_vk(AppConstants.keyPlayerOptionsOrder)) ?? const [];
  Future<void> setPlayerOptionsOrder(List<String> ids) =>
      _prefs.setStringList(_vk(AppConstants.keyPlayerOptionsOrder), ids);

  /// Sports tab league ids in display order; null = never chosen (the
  /// screen falls back to its own default set).
  List<String>? getSportsLeagues() =>
      _prefs.getStringList(_vk(AppConstants.keySportsLeagues));
  Future<void> setSportsLeagues(List<String> ids) =>
      _prefs.setStringList(_vk(AppConstants.keySportsLeagues), ids);

  /// Leagues the user added from the bank (League manager), in the order
  /// added. Removing one sends it back to the bank.
  List<String> getSportsAddedLeagues() =>
      _prefs.getStringList(_vk(AppConstants.keySportsAddedLeagues)) ?? const [];
  Future<void> setSportsAddedLeagues(List<String> ids) =>
      _prefs.setStringList(_vk(AppConstants.keySportsAddedLeagues), ids);

  /// The favourite league id (null = none). See
  /// [AppConstants.keySportsFavoriteLeague].
  String? getSportsFavoriteLeague() =>
      _prefs.getString(_vk(AppConstants.keySportsFavoriteLeague));
  Future<void> setSportsFavoriteLeague(String? id) => id == null
      ? _prefs.remove(_vk(AppConstants.keySportsFavoriteLeague))
      : _prefs.setString(_vk(AppConstants.keySportsFavoriteLeague), id);

  bool getSportsPreferQuality() =>
      _prefs.getBool(_vk('vesper_sports_prefer_quality')) ?? true;
  Future<void> setSportsPreferQuality(bool value) =>
      _prefs.setBool(_vk('vesper_sports_prefer_quality'), value);

  /// Settings > Sports Trak > Find games in hidden groups (owner,
  /// 2026-11-25): game matching also looks at the live groups the viewer
  /// hid (`PlaylistManager.sportsChannels`; never on a kids profile). Per
  /// viewer, off.
  bool getSportsSearchHiddenGroups() =>
      _prefs.getBool(_vk('vesper_sports_hidden_groups')) ?? false;
  Future<void> setSportsSearchHiddenGroups(bool value) =>
      _prefs.setBool(_vk('vesper_sports_hidden_groups'), value);

  /// Settings > Appearance > Live TV > Search in hidden groups (owner,
  /// 2026-12-17): Search also finds the channels, movies and shows of the
  /// groups the viewer hid (`PlaylistManager.searchesHiddenGroups`; never on
  /// a kids profile, never a PIN-locked group). Per viewer, off.
  bool getSearchHiddenGroups() =>
      _prefs.getBool(_vk('vesper_search_hidden_groups')) ?? false;
  Future<void> setSearchHiddenGroups(bool value) =>
      _prefs.setBool(_vk('vesper_search_hidden_groups'), value);

  /// Empty preserves the existing ranking. Per viewer; Backup/Transfer included.
  List<String> getSportsPreferredCountries() =>
      _prefs.getStringList(_vk(AppConstants.keySportsPreferredCountries)) ??
      const [];
  Future<void> setSportsPreferredCountries(List<String> countries) => _prefs
      .setStringList(_vk(AppConstants.keySportsPreferredCountries), countries);
  String? getSportsPreferredPlaylist() =>
      _prefs.getString(_vk(AppConstants.keySportsPreferredPlaylist));
  bool getSportsHideEmptyLeagues() =>
      _prefs.getBool(_vk(AppConstants.keySportsHideEmptyLeagues)) ?? false;
  Future<void> setSportsHideEmptyLeagues(bool value) =>
      _prefs.setBool(_vk(AppConstants.keySportsHideEmptyLeagues), value);

  /// Sports Trak opens on the favourite league (League manager, hold OK) when
  /// on, on All leagues when off. Per viewer; on = how it always was.
  bool getSportsOpenFavourite() =>
      _prefs.getBool(_vk(AppConstants.keySportsOpenFavourite)) ?? true;
  Future<void> setSportsOpenFavourite(bool value) =>
      _prefs.setBool(_vk(AppConstants.keySportsOpenFavourite), value);

  /// Settings > Sports Trak > Game card size: 'large' (default, the
  /// original cards), 'medium' or 'small', per viewer.
  String getSportsCardSize() {
    final v = _prefs.getString(_vk(AppConstants.keySportsCardSize));
    return v == 'medium' || v == 'small' ? v! : 'large';
  }

  Future<void> setSportsCardSize(String value) =>
      _prefs.setString(_vk(AppConstants.keySportsCardSize), value);

  /// Settings > Sports Trak > Games layout: 'cards' (default) or 'guide'
  /// (opt-in TV guide-style list), per viewer.
  String getSportsLayout() =>
      _prefs.getString(_vk(AppConstants.keySportsLayout)) == 'guide'
          ? 'guide'
          : 'cards';

  Future<void> setSportsLayout(String value) =>
      _prefs.setString(_vk(AppConstants.keySportsLayout), value);

  /// Betting odds on Sports Trak game cards and stats (off by default, per
  /// viewer).
  bool getSportsShowOdds() =>
      !appStoreBuild &&
      (_prefs.getBool(_vk(AppConstants.keySportsShowOdds)) ?? false);
  Future<void> setSportsShowOdds(bool value) =>
      _prefs.setBool(_vk(AppConstants.keySportsShowOdds), value);
  bool getSportsHideRedZone() =>
      _prefs.getBool(_vk(AppConstants.keySportsHideRedZone)) ?? false;
  Future<void> setSportsHideRedZone(bool value) =>
      _prefs.setBool(_vk(AppConstants.keySportsHideRedZone), value);

  /// Sports Trak sections the viewer shows one row per league (By league
  /// chip): section kinds `live`, `pre`, `day`, `post`.
  Set<String> getSportsByLeague() => {
        for (final k
            in (_prefs.getString(_vk(AppConstants.keySportsByLeague)) ?? '')
                .split(','))
          if (k.isNotEmpty) k
      };
  Future<void> setSportsByLeague(Set<String> kinds) =>
      _prefs.setString(_vk(AppConstants.keySportsByLeague), kinds.join(','));

  /// Play a reminded game on its channel when it starts (per viewer, off).
  bool getSportsAutoPlay() =>
      _prefs.getBool(_vk(AppConstants.keySportsAutoPlay)) ?? false;
  Future<void> setSportsAutoPlay(bool value) =>
      _prefs.setBool(_vk(AppConstants.keySportsAutoPlay), value);
  Future<void> setSportsPreferredPlaylist(String? playlistId) async {
    final key = _vk(AppConstants.keySportsPreferredPlaylist);
    if (playlistId == null) {
      await _prefs.remove(key);
    } else {
      await _prefs.setString(key, playlistId);
    }
  }

  bool getArchiveAutoLargest() =>
      _prefs.getBool(_vk('vesper_archive_auto_largest')) ?? false;
  Future<void> setArchiveAutoLargest(bool value) =>
      _prefs.setBool(_vk('vesper_archive_auto_largest'), value);

  /// Settings > Player > Movies & TV Shows > IPTV copies in Sources: Media
  /// Hub's Sources list also offers the same movie / episode from the
  /// viewer's IPTV playlists (`HubIptvSources`; off by default, per viewer).
  bool getHubIptvSources() =>
      _prefs.getBool(_vk('vesper_hub_iptv_sources')) ?? false;
  Future<void> setHubIptvSources(bool value) =>
      _prefs.setBool(_vk('vesper_hub_iptv_sources'), value);

  /// Settings > Appearance > Movies & TV Shows > What's New: the Media Hub's
  /// What's New row + slideshow (per viewer, on). Its own switch since
  /// 2026-12-02: it was tied to Show Cinemeta catalog, so viewers who hid
  /// Cinemeta's rows (AIOMetadata / AIOStreams catalogs) lost it too.
  bool getHubWhatsNewRow() =>
      _prefs.getBool(_vk('vesper_archive_whats_new')) ?? true;
  Future<void> setHubWhatsNewRow(bool value) =>
      _prefs.setBool(_vk('vesper_archive_whats_new'), value);

  /// Sports Trak's league rail shows the names (device-only).
  bool getSportsRailExpanded() =>
      _prefs.getBool('vesper_sports_rail_expanded') ?? false;
  Future<void> setSportsRailExpanded(bool value) =>
      _prefs.setBool('vesper_sports_rail_expanded', value);

  bool getSportsHideScores() =>
      _prefs.getBool(_vk(AppConstants.keySportsHideScores)) ?? false;
  bool getSportsMode() =>
      _prefs.getBool(_vk(AppConstants.keySportsMode)) ?? false;
  Future<void> setSportsMode(bool value) =>
      _prefs.setBool(_vk(AppConstants.keySportsMode), value);
  Future<void> setSportsHideScores(bool value) => _sportsChanged(
        _prefs.setBool(_vk(AppConstants.keySportsHideScores), value),
      );

  /// Raw JSON of the user's game/team -> channel picks; parsed by
  /// `SportsChannelPicks` (null = none yet).
  String? getSportsChannelPicks() =>
      _prefs.getString(_vk(AppConstants.keySportsChannelPicks));
  Future<void> setSportsChannelPicks(String json) =>
      _prefs.setString(_vk(AppConstants.keySportsChannelPicks), json);

  /// Opt-in, per viewer; never persisted with transient score snapshots.
  bool getGoalsAlert() =>
      _prefs.getBool(_vk(AppConstants.keyGoalsAlert)) ?? false;
  Future<void> setGoalsAlert(bool value) =>
      _sportsChanged(_prefs.setBool(_vk(AppConstants.keyGoalsAlert), value));

  /// Seconds the in-app goal popup waits after the score feed reports the
  /// goal (0 = none): an HLS stream runs 20-30 s behind, so the popup
  /// spoiled the goal before it was seen (user report, 2026-11-12). Per viewer.
  int getGoalAlertDelay() =>
      _prefs.getInt(_vk(AppConstants.keyGoalAlertDelay)) ?? 0;
  Future<void> setGoalAlertDelay(int seconds) =>
      _prefs.setInt(_vk(AppConstants.keyGoalAlertDelay), seconds);

  /// Reminder and goal-alert popups without their fill (outline only).
  bool getTransparentPopups() =>
      _prefs.getBool(AppConstants.keyTransparentPopups) ?? false;
  Future<void> setTransparentPopups(bool value) =>
      _prefs.setBool(AppConstants.keyTransparentPopups, value);

  /// My Teams, in follow order, as `leagueId|teamId`.
  List<String> getSportsFollowedTeams() =>
      _prefs.getStringList(_vk(AppConstants.keySportsFollowedTeams)) ??
      const [];
  Future<void> setSportsFollowedTeams(List<String> teams) => _sportsChanged(
        _prefs.setStringList(_vk(AppConstants.keySportsFollowedTeams), teams),
      );

  /// My Teams with a row of their own in Sports Trak, as `leagueId|teamId`.
  List<String> getSportsTeamRows() =>
      _prefs.getStringList(_vk(AppConstants.keySportsTeamRows)) ?? const [];
  Future<void> setSportsTeamRows(List<String> teams) =>
      _prefs.setStringList(_vk(AppConstants.keySportsTeamRows), teams);

  /// Last Multiview layout: true = 4 screens (2x2), false = 2 stacked.
  bool getMultiviewQuad() =>
      _prefs.getBool(AppConstants.keyMultiviewQuad) ?? false;
  Future<void> setMultiviewQuad(bool value) =>
      _prefs.setBool(AppConstants.keyMultiviewQuad, value);

  /// Multiview's "1 + 3" layout (one big screen, three small); wins over
  /// [getMultiviewQuad] when on.
  bool getMultiviewMain() =>
      _prefs.getBool(AppConstants.keyMultiviewMain) ?? false;
  Future<void> setMultiviewMain(bool value) =>
      _prefs.setBool(AppConstants.keyMultiviewMain, value);

  /// Picture in picture (one full screen, small ones over it on the right).
  bool getMultiviewPip() =>
      _prefs.getBool(AppConstants.keyMultiviewPip) ?? false;
  Future<void> setMultiviewPip(bool value) =>
      _prefs.setBool(AppConstants.keyMultiviewPip, value);

  /// The 9 screens (3x3) layout.
  bool getMultiviewNine() =>
      _prefs.getBool(AppConstants.keyMultiviewNine) ?? false;
  Future<void> setMultiviewNine(bool value) =>
      _prefs.setBool(AppConstants.keyMultiviewNine, value);

  /// The 9 screens notice was turned off ("Don't show this again").
  bool getMultiviewNineTipHidden() =>
      _prefs.getBool(AppConstants.keyMultiviewNineTipHidden) ?? false;
  Future<void> setMultiviewNineTipHidden(bool value) =>
      _prefs.setBool(AppConstants.keyMultiviewNineTipHidden, value);

  /// Multiview presets (per viewer): `MultiviewPresets.encode`'s JSON.
  String? getMultiviewPresets() =>
      _prefs.getString(_vk(AppConstants.keyMultiviewPresets));
  Future<void> setMultiviewPresets(String value) =>
      _prefs.setString(_vk(AppConstants.keyMultiviewPresets), value);

  /// Falls back to the first entry (Minimalist) when unset or when the
  /// stored id doesn't match a known palette — no migration attempted from
  /// the old single-seed-color storage, a fresh sensible default is simpler
  /// than trying to map an arbitrary old color onto the closest palette.
  bool getRefinedFinish() =>
      _prefs.getBool(_vk(AppConstants.keyRefinedFinish)) ?? false;
  Future<void> setRefinedFinish(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyRefinedFinish), value);

  /// See [AppConstants.keyFocusStyle]; Standard unless set.
  bool getQuietFocus() =>
      _prefs.getString(_vk(AppConstants.keyFocusStyle)) == 'quiet';
  Future<void> setQuietFocus(bool quiet) => _prefs.setString(
      _vk(AppConstants.keyFocusStyle), quiet ? 'quiet' : 'standard');

  String getPaletteId() =>
      _prefs.getString(_vk(AppConstants.keyPaletteId)) ??
      (newLookDefaults
          ? 'dark_gold'
          : AppConstants.cyberpunkPalettes.first.id);
  Future<void> setPaletteId(String id) =>
      _prefs.setString(_vk(AppConstants.keyPaletteId), id);

  /// 'auto' or 'tv'. A saved 'phone' (the old phone-only home screen,
  /// removed) reads as 'auto'.
  String getLayoutMode() {
    final mode = _prefs.getString(AppConstants.keyLayoutMode) ??
        AppConstants.defaultLayoutMode;
    return mode == 'phone' ? 'auto' : mode;
  }

  Future<void> setLayoutMode(String mode) =>
      _prefs.setString(AppConstants.keyLayoutMode, mode);

  /// 'auto' or a language code ('en', 'fr', 'es', 'it', 'el'). main.dart reads the key directly before `runApp`
  /// (the splash text is already translated), this only writes it.
  Future<void> setLanguage(String value) =>
      _prefs.setString(AppConstants.keyLanguage, value);

  // Guide layout is per viewer (owner, 1.0.57: one profile on the
  // see-through full-screen guide, another on the solid one with the mini
  // player). A viewer that never changed it reads the shared value saved
  // before, so nothing moves until someone flips a setting.
  String? _guideString(String key) =>
      _prefs.getString(_vk(key)) ?? _prefs.getString(key);
  bool? _guideBool(String key) =>
      _prefs.getBool(_vk(key)) ?? _prefs.getBool(key);

  /// 'live' or 'timeline'.
  String getGuideViewMode() =>
      _guideString(AppConstants.keyGuideViewMode) ??
      AppConstants.defaultGuideViewMode;
  Future<void> setGuideViewMode(String mode) =>
      _prefs.setString(_vk(AppConstants.keyGuideViewMode), mode);

  bool getGuideFullVideo() =>
      _guideBool(AppConstants.keyGuideFullVideo) ?? false;
  Future<void> setGuideFullVideo(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyGuideFullVideo), value);

  /// Percentage: 45 preserves the original 55% dark background.
  int getGuideTransparency() =>
      (_prefs.getInt(_vk(AppConstants.keyGuideTransparency)) ??
              _prefs.getInt(AppConstants.keyGuideTransparency) ??
              45)
          .clamp(0, 100)
          .toInt();
  Future<void> setGuideTransparency(int value) => _prefs.setInt(
        _vk(AppConstants.keyGuideTransparency),
        value.clamp(0, 100).toInt(),
      );

  bool getAutoTrailers() =>
      _prefs.getBool(AppConstants.keyAutoTrailers) ?? false;
  Future<void> setAutoTrailers(bool value) =>
      _prefs.setBool(AppConstants.keyAutoTrailers, value);

  /// Media Hub's focused card plays its trailer (device, off by default).
  bool getCardTrailers() =>
      _prefs.getBool(AppConstants.keyCardTrailers) ?? false;
  Future<void> setCardTrailers(bool value) =>
      _prefs.setBool(AppConstants.keyCardTrailers, value);

  bool getGuideExpanded() => _guideBool(AppConstants.keyGuideExpanded) ?? false;
  bool getGuideRowDetails() =>
      _guideBool(AppConstants.keyGuideRowDetails) ?? true;
  Future<void> setGuideRowDetails(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyGuideRowDetails), value);
  bool getGuideChannelNumbers() =>
      _guideBool(AppConstants.keyGuideChannelNumbers) ?? true;
  Future<void> setGuideChannelNumbers(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyGuideChannelNumbers), value);
  bool getProviderChannelNumbers() =>
      _prefs.getBool(_vk(AppConstants.keyProviderChannelNumbers)) ?? false;
  Future<void> setProviderChannelNumbers(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyProviderChannelNumbers), value);
  bool getGuideTwoLineNames() =>
      _guideBool(AppConstants.keyGuideTwoLineNames) ?? false;
  Future<void> setGuideTwoLineNames(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyGuideTwoLineNames), value);
  bool getGuideLogosOnly() =>
      _guideBool(AppConstants.keyGuideLogosOnly) ?? false;
  Future<void> setGuideLogosOnly(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyGuideLogosOnly), value);

  /// Programme pictures from TMDB (on by default; only with a TMDB key).
  bool getProgrammeArt() =>
      _prefs.getBool(_vk(AppConstants.keyProgrammeArt)) ?? true;
  Future<void> setProgrammeArt(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyProgrammeArt), value);

  /// ProgrammeArt's saved matches (JSON).
  String? getProgrammeArtCache() =>
      _prefs.getString(AppConstants.keyProgrammeArtCache);
  Future<void> setProgrammeArtCache(String value) =>
      _prefs.setString(AppConstants.keyProgrammeArtCache, value);

  /// 'normal', 'wide' or 'wider'.
  String getGuideNameWidth() =>
      _guideString(AppConstants.keyGuideNameWidth) ?? 'normal';
  Future<void> setGuideNameWidth(String value) =>
      _prefs.setString(_vk(AppConstants.keyGuideNameWidth), value);
  Future<void> setGuideExpanded(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyGuideExpanded), value);
  bool getExpandedBrowse() =>
      _prefs.getBool(AppConstants.keyExpandedBrowse) ?? false;
  Future<void> setExpandedBrowse(bool value) =>
      _prefs.setBool(AppConstants.keyExpandedBrowse, value);

  /// Posters: Vertical / Wide (per viewer since 2026-12-12; Main keeps the
  /// old device key, see [_migrateViewerWideCards]).
  bool getWideCards() =>
      _prefs.getBool(_vk(AppConstants.keyWideCards)) ?? false;
  Future<void> setWideCards(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyWideCards), value);

  /// Posters > Make it your own (per viewer); null = today's look.
  String? getPosterLook() => _prefs.getString(_vk(AppConstants.keyPosterLook));
  Future<void> setPosterLook(String? json) => json == null
      ? _prefs.remove(_vk(AppConstants.keyPosterLook))
      : _prefs.setString(_vk(AppConstants.keyPosterLook), json);
  bool getGuideCompact() => _guideBool(AppConstants.keyGuideCompact) ?? false;
  Future<void> setGuideCompact(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyGuideCompact), value);
  // New with profiles in place: each viewer's own value only (no fallback
  // to Main's, unlike the guide settings that were shared before).
  bool getCompactUi() =>
      _prefs.getBool(_vk(AppConstants.keyCompactUi)) ?? false;
  Future<void> setCompactUi(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyCompactUi), value);

  /// 'compact', 'normal' or 'large'. Before it existed Compact UI was a
  /// switch: a viewer who turned it on reads 'compact'.
  String getUiSize() {
    final v = _prefs.getString(_vk(AppConstants.keyUiSize));
    if (v == 'compact' || v == 'normal' || v == 'large') return v!;
    return getCompactUi() ? 'compact' : 'normal';
  }

  Future<void> setUiSize(String value) => Future.wait([
        _prefs.setString(_vk(AppConstants.keyUiSize), value),
        // Kept in step so an older build still reads Compact.
        setCompactUi(value == 'compact'),
      ]);

  /// See [AppConstants.keyMainTabs].
  String getMainTabs() {
    final v = _prefs.getString(_vk(AppConstants.keyMainTabs));
    return v == 'pill' || v == 'pill_auto' ? v! : 'column';
  }

  Future<void> setMainTabs(String value) =>
      _prefs.setString(_vk(AppConstants.keyMainTabs), value);

  /// See [AppConstants.keyColumnLines]; '' = the theme's lines.
  String getColumnLines() =>
      _prefs.getString(_vk(AppConstants.keyColumnLines)) ??
      (newLookDefaults ? 'none' : '');
  Future<void> setColumnLines(String value) =>
      _prefs.setString(_vk(AppConstants.keyColumnLines), value);

  /// See [AppConstants.keyGuideTextColor]; '' = white.
  String getGuideTextColor() =>
      _prefs.getString(_vk(AppConstants.keyGuideTextColor)) ?? '';
  Future<void> setGuideTextColor(String value) =>
      _prefs.setString(_vk(AppConstants.keyGuideTextColor), value);

  /// See [AppConstants.keyNowPlayingTagColor]; '' = the theme's colour.
  String getNowPlayingTagColor() =>
      _prefs.getString(_vk(AppConstants.keyNowPlayingTagColor)) ?? '';
  Future<void> setNowPlayingTagColor(String value) =>
      _prefs.setString(_vk(AppConstants.keyNowPlayingTagColor), value);

  /// See [AppConstants.keyFrostedTabBar]; off unless set.
  /// See [AppConstants.keyOledBlack].
  bool getOledBlack() =>
      _prefs.getBool(_vk(AppConstants.keyOledBlack)) ?? newLookDefaults;
  Future<void> setOledBlack(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyOledBlack), value);

  /// See [AppConstants.keyFrostTheme].
  bool getFrostTheme() =>
      _prefs.getBool(_vk(AppConstants.keyFrostTheme)) ?? false;
  Future<void> setFrostTheme(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyFrostTheme), value);

  /// See [AppConstants.keyDeepBlue].
  bool getDeepBlue() => _prefs.getBool(_vk(AppConstants.keyDeepBlue)) ?? false;
  Future<void> setDeepBlue(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyDeepBlue), value);

  /// See [AppConstants.keyDeepBlueBefore]: '' = nothing to put back.
  String getDeepBlueBefore() =>
      _prefs.getString(_vk(AppConstants.keyDeepBlueBefore)) ?? '';
  Future<void> setDeepBlueBefore(String value) => value.isEmpty
      ? _prefs.remove(_vk(AppConstants.keyDeepBlueBefore))
      : _prefs.setString(_vk(AppConstants.keyDeepBlueBefore), value);

  /// See [AppConstants.keyOledBeforeFrost].
  bool getOledBeforeFrost() =>
      _prefs.getBool(_vk(AppConstants.keyOledBeforeFrost)) ?? false;
  Future<void> setOledBeforeFrost(bool value) => value
      ? _prefs.setBool(_vk(AppConstants.keyOledBeforeFrost), true)
      : _prefs.remove(_vk(AppConstants.keyOledBeforeFrost));

  bool getFrostedTabBar() =>
      _prefs.getBool(_vk(AppConstants.keyFrostedTabBar)) ?? false;
  Future<void> setFrostedTabBar(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyFrostedTabBar), value);

  /// Media Hub rows hidden with their eye (row keys), per viewer.
  Set<String> getHubHiddenRows() =>
      (_prefs.getStringList(_vk(AppConstants.keyHubHiddenRows)) ?? const [])
          .toSet();
  Future<void> setHubHiddenRows(Set<String> keys) =>
      _prefs.setStringList(_vk(AppConstants.keyHubHiddenRows), keys.toList());

  bool getGuideFocusPreview() =>
      _guideBool(AppConstants.keyGuideFocusPreview) ?? false;
  Future<void> setGuideFocusPreview(bool value) =>
      _prefs.setBool(_vk(AppConstants.keyGuideFocusPreview), value);

  // --- Favorites (per viewer, shared across every playlist) -----------------
  // Favorites aren't namespaced by playlist (a favorited channel is just a
  // composite playlistId::rawId already, so there's no collision risk the
  // way group *names* have) but ARE namespaced per viewer — see
  // "Viewer-profile scoping" below.

  Set<String> getFavorites() =>
      (_prefs.getStringList(_vk(AppConstants.keyFavorites)) ?? []).toSet();
  Future<void> setFavorites(Set<String> ids) =>
      _prefs.setStringList(_vk(AppConstants.keyFavorites), ids.toList());

  Set<String> getFavoriteSeries() =>
      (_prefs.getStringList(_vk(AppConstants.keyFavoriteSeries)) ?? []).toSet();
  Future<void> setFavoriteSeries(Set<String> ids) =>
      _prefs.setStringList(_vk(AppConstants.keyFavoriteSeries), ids.toList());

  // --- Hidden / favorited groups (per playlist, per viewer) -----------------
  // Group identity is (playlistId, title), not just title — two different
  // providers can easily have a same-named category. Each playlist gets its
  // own namespaced key rather than one shared Set, so there's no collision;
  // each viewer gets its own copy of that on top, so a restricted viewer's
  // hidden groups are independent of what any other viewer hides.

  Set<String> getHiddenGroups(String playlistId) =>
      (_prefs.getStringList(_vkp(AppConstants.keyHiddenGroups, playlistId)) ??
              [])
          .toSet();
  Future<void> setHiddenGroups(String playlistId, Set<String> groups) =>
      _prefs.setStringList(
        _vkp(AppConstants.keyHiddenGroups, playlistId),
        groups.toList(),
      );

  /// Groups / categories of [playlistId] locked with the parental PIN
  /// (`PlaylistSession.groupLocks`): the same for every profile. An empty
  /// list is kept, never removed, so taking the last lock off syncs (sync
  /// keeps a list a device left out: `keepSyncListWhenMissing`).
  Set<String> getGroupLocks(String playlistId) =>
      (_prefs.getStringList('${AppConstants.keyGroupLocks}_$playlistId') ??
              const [])
          .toSet();
  Future<void> setGroupLocks(String playlistId, Set<String> titles) =>
      _prefs.setStringList(
          '${AppConstants.keyGroupLocks}_$playlistId', titles.toList());

  /// `PlaylistDns`: playlist id -> cloudflare / google.
  Map<String, String> getPlaylistDns() {
    final raw = _prefs.getString(AppConstants.keyPlaylistDns);
    if (raw == null) return const {};
    try {
      final json = jsonDecode(raw);
      return json is Map
          ? {
              for (final e in json.entries)
                if (e.value is String) e.key.toString(): e.value as String
            }
          : const {};
    } catch (_) {
      return const {};
    }
  }

  Future<void> setPlaylistDns(Map<String, String> choices) =>
      _prefs.setString(AppConstants.keyPlaylistDns, jsonEncode(choices));

  /// WireGuard files hold private keys, so on Android they live in
  /// `no_backup/wireguard.json` once [loadWireGuard] ran, never in [_prefs]:
  /// Android's own backup (Auto Backup to the Google account, the copy to a
  /// new phone) takes the prefs file, and `no_backup` is the one app folder
  /// it always leaves out (owner, 2026-12-05: "Keep keys out of backups").
  /// A new device imports the tunnel again. Transfer, sync and backup files
  /// skip them too ([_transferSkipPrefixes]). Elsewhere (no engine there,
  /// tests) they stay in the prefs.
  File? _wireGuardFile;
  Map<String, Object?> _wireGuard = const {};
  Future<void> _wireGuardWrites = Future.value();

  /// Tests: the folder Android's `getNoBackupFilesDir()` stands for.
  @visibleForTesting
  static Directory? debugNoBackupDir;

  static const _wireGuardFileName = 'wireguard.json';

  /// Reads the WireGuard file (Android; before `PlaylistWireGuard.attach`).
  /// [migrate]: builds before 2026-12-05 kept the tunnels in the prefs; they
  /// move to the file and leave the prefs. Without it (the closed-app
  /// update's engine) old prefs are only read, so its loads still know which
  /// playlists have a tunnel.
  Future<void> loadWireGuard({bool migrate = true}) async {
    final dir = await _noBackupDir();
    if (dir == null) return;
    final file = File('${dir.path}/$_wireGuardFileName');
    Map<String, Object?>? saved;
    try {
      if (await file.exists()) {
        final json = jsonDecode(await file.readAsString());
        if (json is Map) saved = json.cast<String, Object?>();
      }
    } catch (e) {
      debugPrint('WireGuard: the saved tunnels could not be read ($e)');
    }
    final oldTunnels = _prefs.getString(AppConstants.keyWireGuardTunnels);
    final oldPlaylists = _prefs.getString(AppConstants.keyWireGuardPlaylists);
    final inPrefs = oldTunnels != null || oldPlaylists != null;
    _wireGuardFile = file;
    if (saved == null && inPrefs) {
      _wireGuard = {
        'tunnels': _jsonOrNull(oldTunnels),
        'playlists': _jsonOrNull(oldPlaylists),
      };
      if (!migrate) return;
      if (!await _writeWireGuard()) return; // Kept in the prefs: try again.
    } else {
      _wireGuard = saved ?? const {};
    }
    if (migrate && inPrefs) {
      await _prefs.remove(AppConstants.keyWireGuardTunnels);
      await _prefs.remove(AppConstants.keyWireGuardPlaylists);
      debugPrint('WireGuard: tunnels moved out of the backed-up settings');
    }
  }

  /// Android's `Context.getNoBackupFilesDir()`: `no_backup` beside
  /// `getFilesDir()` (path_provider's support folder) in the app's data
  /// folder.
  Future<Directory?> _noBackupDir() async {
    if (debugNoBackupDir case final dir?) return dir;
    if (!Platform.isAndroid) return null;
    try {
      final files = await getApplicationSupportDirectory();
      final dir = Directory('${files.parent.path}/no_backup');
      await dir.create(recursive: true);
      return dir;
    } catch (e) {
      debugPrint('WireGuard: no no_backup folder ($e), tunnels stay in the '
          'settings');
      return null;
    }
  }

  static Object? _jsonOrNull(String? raw) {
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  Object? _wireGuardValue(String name, String prefsKey) =>
      _wireGuardFile != null
          ? _wireGuard[name]
          : _jsonOrNull(_prefs.getString(prefsKey));

  Future<void> _setWireGuardValue(
      String name, String prefsKey, Object value) async {
    if (_wireGuardFile == null) {
      await _prefs.setString(prefsKey, jsonEncode(value));
      return;
    }
    _wireGuard = {..._wireGuard, name: value};
    await _writeWireGuard();
  }

  /// One write at a time, each with what is current when it starts: a temp
  /// file renamed over the old one, so a cut never leaves half a file.
  Future<bool> _writeWireGuard() {
    final file = _wireGuardFile!;
    final done = _wireGuardWrites.then((_) async {
      try {
        final temp = File('${file.path}.tmp');
        await temp.writeAsString(jsonEncode(_wireGuard), flush: true);
        await temp.rename(file.path);
        return true;
      } catch (e) {
        debugPrint('WireGuard: the tunnels could not be saved ($e)');
        return false;
      }
    });
    _wireGuardWrites = done;
    return done;
  }

  /// `MusicServer`'s settings (switch, port, id, passwords, tokens).
  Map<String, Object?> getMusicServer() {
    try {
      final json =
          jsonDecode(_prefs.getString(AppConstants.keyMusicServer) ?? '');
      return json is Map ? json.cast<String, Object?>() : const {};
    } catch (_) {
      return const {};
    }
  }

  Future<void> setMusicServer(Map<String, Object?> value) =>
      _prefs.setString(AppConstants.keyMusicServer, jsonEncode(value));

  /// `PlaylistWireGuard`'s tunnels (id, name, wg-quick text).
  List<Map<String, Object?>> getWireGuardTunnels() {
    final json = _wireGuardValue('tunnels', AppConstants.keyWireGuardTunnels);
    return json is List
        ? [
            for (final t in json)
              if (t is Map) t.cast<String, Object?>()
          ]
        : const [];
  }

  Future<void> setWireGuardTunnels(List<Map<String, Object?>> tunnels) =>
      _setWireGuardValue('tunnels', AppConstants.keyWireGuardTunnels, tunnels);

  /// `PlaylistWireGuard`: playlist id -> tunnel id.
  Map<String, String> getWireGuardPlaylists() {
    final json =
        _wireGuardValue('playlists', AppConstants.keyWireGuardPlaylists);
    return json is Map
        ? {
            for (final e in json.entries)
              if (e.value is String) e.key.toString(): e.value as String
          }
        : const {};
  }

  Future<void> setWireGuardPlaylists(Map<String, String> playlists) =>
      _setWireGuardValue(
          'playlists', AppConstants.keyWireGuardPlaylists, playlists);

  /// Keyed by `Channel.rawId` (not the composite `id`) — this is already
  /// namespaced per playlist and per viewer via the key suffixes, same as
  /// [getHiddenGroups].
  Set<String> getHiddenChannels(String playlistId) =>
      (_prefs.getStringList(_vkp(AppConstants.keyHiddenChannels, playlistId)) ??
              [])
          .toSet();
  Future<void> setHiddenChannels(String playlistId, Set<String> rawIds) =>
      _prefs.setStringList(
        _vkp(AppConstants.keyHiddenChannels, playlistId),
        rawIds.toList(),
      );

  /// See [AppConstants.keyPlaylistEdits].
  String? getPlaylistEditsJson(String playlistId) =>
      _prefs.getString(_vkp(AppConstants.keyPlaylistEdits, playlistId));
  Future<void> setPlaylistEditsJson(String playlistId, String json) =>
      _prefs.setString(_vkp(AppConstants.keyPlaylistEdits, playlistId), json);

  /// See [AppConstants.keyConnectionCheck]. Off unless turned on.
  bool getConnectionCheck() =>
      _prefs.getBool(AppConstants.keyConnectionCheck) ?? false;
  Future<void> setConnectionCheck(bool value) =>
      _prefs.setBool(AppConstants.keyConnectionCheck, value);

  /// See [AppConstants.keyFreeConnectionAway]. Off unless turned on.
  bool getFreeConnectionAway() =>
      _prefs.getBool(AppConstants.keyFreeConnectionAway) ?? false;
  Future<void> setFreeConnectionAway(bool value) =>
      _prefs.setBool(AppConstants.keyFreeConnectionAway, value);

  /// See [AppConstants.keyPipCorner] (TvPipCorner's name, null = default).
  String? getPipCorner() => _prefs.getString(AppConstants.keyPipCorner);
  Future<void> setPipCorner(String value) =>
      _prefs.setString(AppConstants.keyPipCorner, value);

  /// See [AppConstants.keyPipSize] (TvPipSize's name, null = default).
  String? getPipSize() => _prefs.getString(AppConstants.keyPipSize);
  Future<void> setPipSize(String value) =>
      _prefs.setString(AppConstants.keyPipSize, value);

  /// See [AppConstants.keyPipStyle] (TvPipStyle's name, null = automatic).
  String? getPipStyle() => _prefs.getString(AppConstants.keyPipStyle);
  Future<void> setPipStyle(String value) =>
      _prefs.setString(AppConstants.keyPipStyle, value);

  /// See [AppConstants.keyPipSound]. Off unless turned on.
  bool getPipSound() => _prefs.getBool(AppConstants.keyPipSound) ?? false;
  Future<void> setPipSound(bool value) =>
      _prefs.setBool(AppConstants.keyPipSound, value);

  /// See [AppConstants.keyExternalPlayerAway]: the open hand-off's note.
  String? getExternalPlayerAway() =>
      _prefs.getString(AppConstants.keyExternalPlayerAway);
  Future<void> setExternalPlayerAway(String? note) => note == null
      ? _prefs.remove(AppConstants.keyExternalPlayerAway)
      : _prefs.setString(AppConstants.keyExternalPlayerAway, note);

  /// See [AppConstants.keyExternalPlayerMode]: `off`, `live`, `vod` or
  /// `all`. Off unless picked.
  String getExternalPlayerMode() =>
      _prefs.getString(AppConstants.keyExternalPlayerMode) ?? 'off';
  Future<void> setExternalPlayerMode(String mode) =>
      _prefs.setString(AppConstants.keyExternalPlayerMode, mode);

  /// See [AppConstants.keyExternalPlayerApp]: null = Ask each time (chosen
  /// or never set).
  String? getExternalPlayerApp() {
    final app = _prefs.getString(AppConstants.keyExternalPlayerApp);
    return app == null || app.isEmpty ? null : app;
  }

  /// A Player app was chosen in Settings (an app, or Ask each time saved as
  /// an empty name); false = never set (ExternalPlayer.inUse).
  bool externalPlayerAppChosen() =>
      _prefs.containsKey(AppConstants.keyExternalPlayerApp);

  String? getExternalPlayerAppLabel() =>
      _prefs.getString(AppConstants.keyExternalPlayerAppLabel);

  /// See [AppConstants.keyExternalPlayerVlcTold].
  bool getExternalPlayerVlcTold() =>
      _prefs.getBool(AppConstants.keyExternalPlayerVlcTold) ?? false;
  Future<void> setExternalPlayerVlcTold() =>
      _prefs.setBool(AppConstants.keyExternalPlayerVlcTold, true);

  /// [package] empty = Ask each time (chosen), null = back to never set.
  Future<void> setExternalPlayerApp(String? package, {String? label}) async {
    if (package == null || package.isEmpty) {
      if (package == null) {
        await _prefs.remove(AppConstants.keyExternalPlayerApp);
      } else {
        await _prefs.setString(AppConstants.keyExternalPlayerApp, '');
      }
      await _prefs.remove(AppConstants.keyExternalPlayerAppLabel);
      return;
    }
    await _prefs.setString(AppConstants.keyExternalPlayerApp, package);
    await _prefs.setString(
        AppConstants.keyExternalPlayerAppLabel, label ?? package);
  }

  /// See [AppConstants.keyCopyFallback]. On unless turned off.
  bool getCopyFallback() =>
      _prefs.getBool(AppConstants.keyCopyFallback) ?? true;
  Future<void> setCopyFallback(bool value) =>
      _prefs.setBool(AppConstants.keyCopyFallback, value);

  bool getCrossPlaylistFallback() =>
      _prefs.getBool(AppConstants.keyCrossPlaylistFallback) ?? true;
  Future<void> setCrossPlaylistFallback(bool value) =>
      _prefs.setBool(AppConstants.keyCrossPlaylistFallback, value);

  bool getRecentChannelsGroup() =>
      _prefs.getBool(AppConstants.keyRecentChannelsGroup) ?? false;
  Future<void> setRecentChannelsGroup(bool value) =>
      _prefs.setBool(AppConstants.keyRecentChannelsGroup, value);

  int getLiveBufferMs() => _prefs.getInt(AppConstants.keyLiveBufferMs) ?? 0;
  Future<void> setLiveBufferMs(int ms) =>
      _prefs.setInt(AppConstants.keyLiveBufferMs, ms);

  bool getReadAhead() => _prefs.getBool(AppConstants.keyReadAhead) ?? true;
  Future<void> setReadAhead(bool on) =>
      _prefs.setBool(AppConstants.keyReadAhead, on);

  /// See [AppConstants.keyReadAheadIptv]. Off unless turned on.
  bool getReadAheadIptv() =>
      _prefs.getBool(AppConstants.keyReadAheadIptv) ?? false;
  Future<void> setReadAheadIptv(bool on) =>
      _prefs.setBool(AppConstants.keyReadAheadIptv, on);

  int getLiveRewindMinutes() =>
      _prefs.getInt(AppConstants.keyLiveRewindMinutes) ?? 30;
  Future<void> setLiveRewindMinutes(int minutes) =>
      _prefs.setInt(AppConstants.keyLiveRewindMinutes, minutes);

  int getSkipSeconds() => _prefs.getInt(AppConstants.keySkipSeconds) ?? 10;
  Future<void> setSkipSeconds(int seconds) =>
      _prefs.setInt(AppConstants.keySkipSeconds, seconds);

  bool getMergePlaylists() =>
      _prefs.getBool(AppConstants.keyMergePlaylists) ?? false;
  Future<void> setMergePlaylists(bool value) =>
      _prefs.setBool(AppConstants.keyMergePlaylists, value);

  /// Keyed by `Channel.rawId` -> the assigned EPG feed's own channel id —
  /// see [AppConstants.keyEpgIdOverrides]'s doc comment. A malformed/
  /// pre-Map value (there isn't one pre-existing, but a corrupt prefs
  /// entry isn't unheard of elsewhere in this file) reads back as empty
  /// rather than throwing.
  Map<String, String> getEpgIdOverrides(String playlistId) {
    final raw = _prefs.getString(
      '${AppConstants.keyEpgIdOverrides}_$playlistId',
    );
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, v as String),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> setEpgIdOverrides(
    String playlistId,
    Map<String, String> overrides,
  ) =>
      _prefs.setString(
        '${AppConstants.keyEpgIdOverrides}_$playlistId',
        jsonEncode(overrides),
      );

  /// Keyed by `Channel.rawId` -> the linked channel's own (playlistId,
  /// rawId) — see [AppConstants.keyChannelLinks]'s doc comment. Same
  /// "corrupt/missing reads back empty" tolerance as [getEpgIdOverrides].
  Map<String, ChannelLink> getChannelLinks(String playlistId) {
    final raw = _prefs.getString('${AppConstants.keyChannelLinks}_$playlistId');
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) {
        final m = v as Map<String, dynamic>;
        return MapEntry(k, (
          playlistId: m['playlistId'] as String,
          rawId: m['rawId'] as String,
        ));
      });
    } catch (_) {
      return {};
    }
  }

  Future<void> setChannelLinks(
    String playlistId,
    Map<String, ChannelLink> links,
  ) =>
      _prefs.setString(
        '${AppConstants.keyChannelLinks}_$playlistId',
        jsonEncode(
          links.map(
            (k, v) =>
                MapEntry(k, {'playlistId': v.playlistId, 'rawId': v.rawId}),
          ),
        ),
      );

  /// See [AppConstants.keyAutoPairedChannelLinks]'s doc comment.
  Set<String> getAutoPairedChannelLinks(String playlistId) =>
      (_prefs.getStringList(
                '${AppConstants.keyAutoPairedChannelLinks}_$playlistId',
              ) ??
              [])
          .toSet();
  Future<void> setAutoPairedChannelLinks(
    String playlistId,
    Set<String> rawIds,
  ) =>
      _prefs.setStringList(
        '${AppConstants.keyAutoPairedChannelLinks}_$playlistId',
        rawIds.toList(),
      );

  /// See [AppConstants.keyAutoPairedEpgOverrides]'s doc comment.
  Set<String> getAutoPairedEpgOverrides(String playlistId) =>
      (_prefs.getStringList(
                '${AppConstants.keyAutoPairedEpgOverrides}_$playlistId',
              ) ??
              [])
          .toSet();
  Future<void> setAutoPairedEpgOverrides(
    String playlistId,
    Set<String> rawIds,
  ) =>
      _prefs.setStringList(
        '${AppConstants.keyAutoPairedEpgOverrides}_$playlistId',
        rawIds.toList(),
      );

  Set<String> getFavoritedGroups(String playlistId) => (_prefs.getStringList(
            _vkp(AppConstants.keyFavoritedGroups, playlistId),
          ) ??
          [])
      .toSet();
  Future<void> setFavoritedGroups(String playlistId, Set<String> groups) =>
      _prefs.setStringList(
        _vkp(AppConstants.keyFavoritedGroups, playlistId),
        groups.toList(),
      );

  /// See [AppConstants.keyGroupColors]: group title -> colour id, for a
  /// playlist's groups ([scope] = its id) or the viewer's own groups
  /// (`GroupColor.ownScope`).
  Map<String, String> getGroupColors(String scope) {
    final raw = _prefs.getString(_vkp(AppConstants.keyGroupColors, scope));
    if (raw == null || raw.isEmpty) return {};
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return {};
      return {
        for (final e in map.entries)
          if (e.value is String) '${e.key}': e.value as String,
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> setGroupColors(String scope, Map<String, String> colors) {
    final key = _vkp(AppConstants.keyGroupColors, scope);
    return colors.isEmpty
        ? _prefs.remove(key)
        : _prefs.setString(key, jsonEncode(colors));
  }

  /// [type] is 'tv'/'vod'/'series' — see [AppConstants.keyGroupOrder].
  /// Empty = provider order (nothing moved yet).
  List<String> getGroupOrder(String playlistId, String type) =>
      _prefs.getStringList(
        _vkp('${AppConstants.keyGroupOrder}_$type', playlistId),
      ) ??
      [];
  Future<void> setGroupOrder(
    String playlistId,
    String type,
    List<String> titles,
  ) =>
      _prefs.setStringList(
        _vkp('${AppConstants.keyGroupOrder}_$type', playlistId),
        titles,
      );

  /// See [AppConstants.keyHiddenPlaylistGroups]; [category] is
  /// 'tv'/'vod'/'series'.
  Set<String> getHiddenPlaylistGroups(String category) => (_prefs.getStringList(
            _vk('${AppConstants.keyHiddenPlaylistGroups}_$category'),
          ) ??
          const <String>[])
      .toSet();
  Future<void> setHiddenPlaylistGroups(String category, Set<String> ids) =>
      _prefs.setStringList(
        _vk('${AppConstants.keyHiddenPlaylistGroups}_$category'),
        ids.toList(),
      );

  /// See [AppConstants.keyPlaylistsOff]; [viewerId] null = the viewer in
  /// use.
  Set<String> getPlaylistsOff({String? viewerId}) => (_prefs.getStringList(
              _vk(AppConstants.keyPlaylistsOff, viewerId: viewerId)) ??
          const <String>[])
      .toSet();
  Future<void> setPlaylistsOff(Set<String> ids, {String? viewerId}) {
    final key = _vk(AppConstants.keyPlaylistsOff, viewerId: viewerId);
    return ids.isEmpty
        ? _prefs.remove(key)
        : _prefs.setStringList(key, ids.toList()..sort());
  }

  /// Group title → ordered live channel rawIds — see
  /// [AppConstants.keyChannelOrder]. Empty = provider order everywhere.
  Map<String, List<String>> getChannelOrder(String playlistId) {
    final raw = _prefs.getString(
      _vkp(AppConstants.keyChannelOrder, playlistId),
    );
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final e in decoded.entries)
          e.key: (e.value as List).map((v) => v as String).toList(),
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> setChannelOrder(
    String playlistId,
    Map<String, List<String>> order,
  ) =>
      _prefs.setString(
        _vkp(AppConstants.keyChannelOrder, playlistId),
        jsonEncode(order),
      );

  /// [AppConstants.keyMyGroups]'s raw JSON (parsed by `UserGroups`).
  String? getMyGroups() => _prefs.getString(_vk(AppConstants.keyMyGroups));

  /// [AppConstants.keyMyVodGroups]'s raw JSON (parsed by `UserVodGroups`);
  /// [viewerId]: another profile's (the streaming-service sort fills the
  /// groups of the profile that started it).
  String? getMyVodGroups({String? viewerId}) => _prefs
      .getString(_vk(AppConstants.keyMyVodGroups, viewerId: viewerId));
  Future<void> setMyVodGroups(String json, {String? viewerId}) =>
      _prefs.setString(
          _vk(AppConstants.keyMyVodGroups, viewerId: viewerId), json);

  /// [AppConstants.keySortJob] (device-only).
  String? getSortJob() => _prefs.getString(AppConstants.keySortJob);
  Future<void> setSortJob(String? json) => json == null
      ? _prefs.remove(AppConstants.keySortJob)
      : _prefs.setString(AppConstants.keySortJob, json);

  /// Pending game reminders stay on this device and belong to one viewer.
  String? getGameReminders({String? viewerId}) =>
      _prefs.getString(_vk(AppConstants.keyGameReminders, viewerId: viewerId));
  Future<void> setGameReminders(String json, {String? viewerId}) async {
    final viewer = viewerId ?? getActiveViewerId();
    if (persistGameReminders case final save?) {
      await save(viewer, json);
    } else {
      await _prefs.setString(
        _vk(AppConstants.keyGameReminders, viewerId: viewer),
        json,
      );
    }
    onSportsNotificationsChanged?.call();
  }

  /// Programme reminders belong to this viewer and stay on this device.
  String? getProgrammeReminders({String? viewerId}) => _prefs.getString(
        _vk(AppConstants.keyProgrammeReminders, viewerId: viewerId),
      );
  Future<void> setProgrammeReminders(String json, {String? viewerId}) =>
      _prefs.setString(
        _vk(AppConstants.keyProgrammeReminders, viewerId: viewerId),
        json,
      );

  String? getEpisodeAlerts({String? viewerId}) =>
      _prefs.getString(_vk(AppConstants.keyEpisodeAlerts, viewerId: viewerId));
  Future<void> setEpisodeAlerts(String json, {String? viewerId}) => _prefs
      .setString(_vk(AppConstants.keyEpisodeAlerts, viewerId: viewerId), json);

  /// Match score subscriptions belong to this viewer and device, like reminders.
  String? getMatchScoreAlerts({String? viewerId}) => _prefs.getString(
        _vk(AppConstants.keyMatchScoreAlerts, viewerId: viewerId),
      );
  Future<void> setMatchScoreAlerts(String json, {String? viewerId}) =>
      _sportsChanged(
        _prefs.setString(
          _vk(AppConstants.keyMatchScoreAlerts, viewerId: viewerId),
          json,
        ),
      );

  /// Leagues whose every goal alerts this viewer (league ids).
  List<String> getLeagueGoalAlerts({String? viewerId}) =>
      _prefs.getStringList(
        _vk(AppConstants.keyLeagueGoalAlerts, viewerId: viewerId),
      ) ??
      const [];
  Future<void> setLeagueGoalAlerts(List<String> ids, {String? viewerId}) =>
      _sportsChanged(
        _prefs.setStringList(
          _vk(AppConstants.keyLeagueGoalAlerts, viewerId: viewerId),
          ids,
        ),
      );

  String? getSportsChannelLists({String? viewerId}) => _prefs.getString(
        _vk(AppConstants.keySportsChannelLists, viewerId: viewerId),
      );
  Future<void> setSportsChannelLists(String json, {String? viewerId}) =>
      _prefs.setString(
        _vk(AppConstants.keySportsChannelLists, viewerId: viewerId),
        json,
      );
  Future<void> setMyGroups(String json) =>
      _prefs.setString(_vk(AppConstants.keyMyGroups), json);

  /// See [AppConstants.keySavedLiveKeys] (per viewer).
  String? getSavedLiveKeys(String viewerId) =>
      _prefs.getString(_vk(AppConstants.keySavedLiveKeys, viewerId: viewerId));
  Future<void> setSavedLiveKeys(String json, String viewerId) => _prefs
      .setString(_vk(AppConstants.keySavedLiveKeys, viewerId: viewerId), json);

  /// See [AppConstants.keyLiveListGen].
  int getLiveListGen(String playlistId) =>
      _prefs.getInt('${AppConstants.keyLiveListGen}_$playlistId') ?? 0;
  Future<void> bumpLiveListGen(String playlistId) => _prefs.setInt(
      '${AppConstants.keyLiveListGen}_$playlistId',
      getLiveListGen(playlistId) + 1);

  /// See [AppConstants.keySavedLiveGen]; null = never checked here.
  int? getSavedLiveGen(String viewerId, String playlistId) => _prefs.getInt(
      _vk('${AppConstants.keySavedLiveGen}_$playlistId', viewerId: viewerId));
  Future<void> setSavedLiveGen(String viewerId, String playlistId, int gen) =>
      _prefs.setInt(
          _vk('${AppConstants.keySavedLiveGen}_$playlistId',
              viewerId: viewerId),
          gen);

  /// See [AppConstants.keySavedLineKeys] (per viewer).
  String? getSavedLineKeys(String viewerId) =>
      _prefs.getString(_vk(AppConstants.keySavedLineKeys, viewerId: viewerId));
  Future<void> setSavedLineKeys(String json, String viewerId) => _prefs
      .setString(_vk(AppConstants.keySavedLineKeys, viewerId: viewerId), json);

  /// Live Favourites order across playlists (per viewer).
  List<String> getFavoriteLiveOrder() =>
      _prefs.getStringList(_vk(AppConstants.keyFavoriteLiveOrder)) ?? [];
  Future<void> setFavoriteLiveOrder(
    List<String> ids, {
    String? viewerId,
  }) async =>
      _prefs.setStringList(
        _vk(AppConstants.keyFavoriteLiveOrder, viewerId: viewerId),
        ids,
      );

  String? getFavoriteLiveSort() =>
      _prefs.getString(_vk(AppConstants.keyFavoriteLiveSort));
  Future<void> setFavoriteLiveSort(String value, {String? viewerId}) async =>
      _prefs.setString(
        _vk(AppConstants.keyFavoriteLiveSort, viewerId: viewerId),
        value,
      );

  // --- Search history (per viewer) ------------------------------------------

  static const _maxRecentSearches = 10;

  /// Most-recent-first. Shared across Live TV/Movies/TV Shows scopes rather
  /// than kept separate per scope — simpler, and a remembered search is
  /// useful regardless of which scope tab happens to be selected right now.
  List<String> getRecentSearches() =>
      _prefs.getStringList(_vk(AppConstants.keyRecentSearches)) ?? [];

  /// Global Search's Row / List view per category
  /// ([AppConstants.keySearchViews]); empty = the defaults.
  Map<String, String> getSearchViews() {
    final raw = _prefs.getString(_vk(AppConstants.keySearchViews));
    if (raw == null || raw.isEmpty) return {};
    final out = <String, String>{};
    for (final part in raw.split(',')) {
      final i = part.indexOf(':');
      if (i > 0) out[part.substring(0, i)] = part.substring(i + 1);
    }
    return out;
  }

  Future<void> setSearchViews(Map<String, String> views) => _prefs.setString(
      _vk(AppConstants.keySearchViews),
      [for (final e in views.entries) '${e.key}:${e.value}'].join(','));

  Future<void> addRecentSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return Future.value();
    final list = getRecentSearches()
        .where((s) => s.toLowerCase() != trimmed.toLowerCase())
        .toList();
    list.insert(0, trimmed);
    if (list.length > _maxRecentSearches)
      list.removeRange(_maxRecentSearches, list.length);
    return _prefs.setStringList(_vk(AppConstants.keyRecentSearches), list);
  }

  Future<void> clearRecentSearches() =>
      _prefs.remove(_vk(AppConstants.keyRecentSearches));

  // --- EPG cache -------------------------------------------------------------
  // The programme data itself lives in `EpgDatabase`. Only the last-updated
  // timestamp stays here.

  DateTime? getEpgLastUpdated() {
    final raw = _prefs.getString(AppConstants.keyEpgLastUpdated);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setEpgLastUpdated(DateTime time) =>
      _prefs.setString(AppConstants.keyEpgLastUpdated, time.toIso8601String());

  /// When the stored guide runs out (`GuideRunsOut.toJson`), null when
  /// never measured.
  String? getEpgRunsOut() => _prefs.getString(AppConstants.keyEpgRunsOut);

  Future<void> setEpgRunsOut(String? json) => json == null
      ? _prefs.remove(AppConstants.keyEpgRunsOut)
      : _prefs.setString(AppConstants.keyEpgRunsOut, json);

  // --- Full catalog sync (per playlist) -----------------------------------
  // Sync frequency itself lives directly on PlaylistProfile.syncFrequencyDays
  // now (see StorageService.setPlaylists) — only the "when did it last
  // actually run" timestamp needs its own namespaced key here.

  DateTime? getLastFullSyncAt(String playlistId) {
    final raw = _prefs.getString(
      '${AppConstants.keyLastFullSyncAt}_$playlistId',
    );
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setLastFullSyncAt(String playlistId, DateTime time) =>
      _prefs.setString(
        '${AppConstants.keyLastFullSyncAt}_$playlistId',
        time.toIso8601String(),
      );

  /// An M3U link's schedule starts the first time it is looked at: a link
  /// with no saved update time (every one made before links had a schedule)
  /// is not due at the launch after the update, its interval starts now.
  /// Xtream keeps "no time = due".
  DateTime m3uScheduleStart(String playlistId) {
    final last = getLastFullSyncAt(playlistId);
    if (last != null) return last;
    final now = DateTime.now();
    unawaited(setLastFullSyncAt(playlistId, now));
    return now;
  }

  /// What the last scheduled update of an M3U link got wrong (device-only).
  /// When the panel last said [playlistId]'s account isn't active.
  DateTime? getXtreamInactiveAt(String playlistId) {
    final ms = _prefs.getInt('${AppConstants.keyXtreamInactive}_$playlistId');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> setXtreamInactiveAt(String playlistId, DateTime? at) async {
    final key = '${AppConstants.keyXtreamInactive}_$playlistId';
    if (at == null) {
      if (_prefs.containsKey(key)) await _prefs.remove(key);
    } else {
      await _prefs.setInt(key, at.millisecondsSinceEpoch);
    }
  }

  M3uRefusal? getM3uRefusal(String playlistId) => M3uRefusal.fromJsonString(
      _prefs.getString('${AppConstants.keyM3uRefusal}_$playlistId'));

  Future<void> setM3uRefusal(String playlistId, M3uRefusal? refusal) async {
    final key = '${AppConstants.keyM3uRefusal}_$playlistId';
    if (refusal == null) {
      if (_prefs.containsKey(key)) await _prefs.remove(key);
    } else {
      await _prefs.setString(key, jsonEncode(refusal.toJson()));
    }
  }

  /// Entries in an M3U link's saved list; null = not known yet.
  int? getM3uEntries(String playlistId) =>
      _prefs.getInt('${AppConstants.keyM3uEntries}_$playlistId');

  Future<void> setM3uEntries(String playlistId, int entries) async {
    if (getM3uEntries(playlistId) == entries) return;
    await _prefs.setInt('${AppConstants.keyM3uEntries}_$playlistId', entries);
  }

  /// When Update Content's one-request list last failed on this playlist's
  /// server: one request per category for a week after (no wasted wait at
  /// every update). Null = never, or it worked since.
  /// What a change of [playlistId]'s channel ids would leave behind (an M3U
  /// playlist read through its Xtream login, XtreamSwitch: M3U ids are the
  /// tvg-id or `ch_N`, Xtream's the EPG id or `xt_live_N`). Every profile's
  /// per-playlist channel stores (hidden channels, editor edits, channel
  /// order, guide links), then any other key or value naming one of its
  /// channels as `<playlistId>::...` (favourites, own groups, Recall,
  /// reminders, catch-up and watch positions, sports picks...). Caches that
  /// only list titles are left out. Empty = nothing would be lost.
  List<String> channelDataFor(String playlistId) {
    final found = <String>{};
    final named = '$playlistId::';
    const perPlaylist = {
      AppConstants.keyHiddenChannels: 'hidden channels',
      AppConstants.keyPlaylistEdits: 'editor edits',
      AppConstants.keyChannelOrder: 'channel order',
      AppConstants.keyEpgIdOverrides: 'guide links',
      AppConstants.keyChannelLinks: 'channel links',
    };
    const caches = [
      AppConstants.keyWhatsNewVodIds,
      AppConstants.keyWhatsNewSeriesIds,
    ];
    bool ofPlaylist(String key, String base) {
      final own = '${base}_$playlistId';
      return key == own ||
          key.startsWith('$own${AppConstants.viewerKeySuffix}');
    }

    for (final key in _prefs.getKeys()) {
      final value = _prefs.get(key);
      if (!_holdsSomething(value)) continue;
      final store = perPlaylist.entries
          .where((e) => ofPlaylist(key, e.key))
          .map((e) => e.value)
          .firstOrNull;
      if (store != null) {
        found.add(store);
      } else if (!caches.any(key.startsWith) &&
          (key.contains(named) || _names(value, named))) {
        final i = key.indexOf(AppConstants.viewerKeySuffix);
        final base = i < 0 ? key : key.substring(0, i);
        final cut = base.indexOf(named);
        found.add(cut < 0 ? base : base.substring(0, cut));
      }
    }
    return found.toList()..sort();
  }

  static bool _holdsSomething(Object? value) => switch (value) {
        null => false,
        String s => !const {'', '{}', '[]', 'null'}.contains(s.trim()),
        List l => l.isNotEmpty,
        num n => n != 0,
        _ => true,
      };

  static bool _names(Object? value, String named) => switch (value) {
        String s => s.contains(named),
        List l => l.any((e) => '$e'.contains(named)),
        _ => false,
      };

  /// [AppConstants.keyXtreamSwitchChecked] for [playlistId]: when it was
  /// last found to have no usable Xtream login, and a hash of the link then.
  ({DateTime at, String link})? getXtreamSwitchChecked(String playlistId) {
    final raw = _xtreamSwitchChecked()[playlistId];
    final parts = raw?.split('|');
    final ms = int.tryParse(parts?.first ?? '');
    if (parts == null || parts.length != 2 || ms == null) return null;
    return (at: DateTime.fromMillisecondsSinceEpoch(ms), link: parts[1]);
  }

  Future<void> setXtreamSwitchChecked(String playlistId, String linkHash,
      {DateTime? at}) {
    final all = _xtreamSwitchChecked()
      ..[playlistId] =
          '${(at ?? DateTime.now()).millisecondsSinceEpoch}|$linkHash';
    return _prefs.setString(
        AppConstants.keyXtreamSwitchChecked, jsonEncode(all));
  }

  Map<String, String> _xtreamSwitchChecked() {
    try {
      final json = jsonDecode(
          _prefs.getString(AppConstants.keyXtreamSwitchChecked) ?? '{}');
      return json is Map
          ? {
              for (final e in json.entries)
                if (e.value is String) '${e.key}': e.value as String
            }
          : {};
    } catch (_) {
      return {};
    }
  }

  DateTime? getXtreamListFailedAt(String playlistId) {
    final raw = _prefs.getString(
      '${AppConstants.keyXtreamListFailed}_$playlistId',
    );
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setXtreamListFailedAt(String playlistId, DateTime? time) {
    final key = '${AppConstants.keyXtreamListFailed}_$playlistId';
    return time == null
        ? _prefs.remove(key)
        : _prefs.setString(key, time.toIso8601String());
  }

  // --- Resume playback (per viewer) ---------------------------------------

  String? getLastChannelId() =>
      _prefs.getString(_vk(AppConstants.keyLastChannelId));
  Future<void> setLastChannelId(String id) =>
      _prefs.setString(_vk(AppConstants.keyLastChannelId), id);

  /// The viewer suffix goes at the *end*, after [channelId] — not
  /// immediately after the prefix — so every viewer's position/duration key
  /// still starts with [AppConstants.keyLastPositionPrefix]/
  /// [keyLastDurationPrefix] and [clearCache]'s existing `startsWith` sweep
  /// below keeps catching all of them, not just Main's.
  final Map<String, Map<String, String>> _archiveAliases = {};

  /// Bumped whenever an identity alias is added, so callers can cache
  /// mapped identities (Media Hub favourites) until it changes.
  int archiveIdentityRevision = 0;
  Map<String, String> _aliasesFor(String viewer) =>
      _archiveAliases.putIfAbsent(viewer, () {
        try {
          return Map<String, String>.from(
            jsonDecode(
              _prefs.getString(
                    _vk('vesper_archive_identities', viewerId: viewer),
                  ) ??
                  '{}',
            ) as Map,
          );
        } catch (_) {
          return <String, String>{};
        }
      });
  String _progressId(String id, {String? viewer}) {
    if (!id.startsWith('archive::')) return id;
    final aliases = _aliasesFor(viewer ?? _activeViewerId);
    final seen = <String>{};
    var current = id;
    while (
        aliases.containsKey(current) && seen.add(current) && seen.length < 8) {
      current = aliases[current]!;
    }
    return current;
  }

  String archiveMappedIdentity(String id) => _progressId(id);

  /// Install the alias synchronously so the next build reads the migrated value.
  /// Existing canonical progress wins; every asynchronous write keeps its viewer.
  Future<void> registerArchiveIdentity(String legacy, String canonical) =>
      registerArchiveIdentities({legacy: canonical});

  Future<void> registerArchiveIdentities(Map<String, String> identities) async {
    final viewer = _activeViewerId;
    final aliases = _aliasesFor(viewer);
    final writes = <Future<bool>>[];
    var changed = false;
    String key(String prefix, String id) => _vk('$prefix$id', viewerId: viewer);
    for (final entry in identities.entries) {
      final legacy = entry.key, canonical = entry.value;
      if (aliases[legacy] == canonical || legacy == canonical) continue;
      final previous = _progressId(legacy, viewer: viewer);
      final position = _prefs.getInt(
        key(AppConstants.keyLastPositionPrefix, previous),
      );
      final duration = _prefs.getInt(
        key(AppConstants.keyLastDurationPrefix, previous),
      );
      final fraction = _prefs.getBool(
        key(AppConstants.keyLastPositionPrefix, 'frac:$previous'),
      );
      aliases[legacy] = canonical;
      archiveIdentityRevision++;
      changed = true;
      if (position != null &&
          !_prefs.containsKey(
            key(AppConstants.keyLastPositionPrefix, canonical),
          )) {
        writes.add(
          _prefs.setInt(
            key(AppConstants.keyLastPositionPrefix, canonical),
            position,
          ),
        );
        if (duration != null) {
          writes.add(
            _prefs.setInt(
              key(AppConstants.keyLastDurationPrefix, canonical),
              duration,
            ),
          );
        }
        if (fraction == true) {
          writes.add(
            _prefs.setBool(
              key(AppConstants.keyLastPositionPrefix, 'frac:$canonical'),
              true,
            ),
          );
        }
      }
      final resumeKey = _vk(
        'vesper_archive_resume_source_$canonical',
        viewerId: viewer,
      );
      final choice = _prefs.getString(
        _vk('vesper_archive_resume_source_$previous', viewerId: viewer),
      );
      if (choice != null && !_prefs.containsKey(resumeKey)) {
        writes.add(_prefs.setString(resumeKey, choice));
      }
    }
    if (changed) {
      writes.add(
        _prefs.setString(
          _vk('vesper_archive_identities', viewerId: viewer),
          jsonEncode(aliases),
        ),
      );
    }
    await Future.wait(writes);
  }

  String _positionKey(String channelId) =>
      _vk('${AppConstants.keyLastPositionPrefix}${_progressId(channelId)}');
  String _durationKey(String channelId) =>
      _vk('${AppConstants.keyLastDurationPrefix}${_progressId(channelId)}');

  /// Fingerprints only: never persist expiring add-on/CDN links here.
  String? getArchiveResumeSource(
    String channelId, {
    String? viewerId,
  }) =>
      _prefs.getString(
        _vk(
          'vesper_archive_resume_source_${_progressId(channelId, viewer: viewerId)}',
          viewerId: viewerId,
        ),
      );
  Future<void> setArchiveResumeSource(
    String channelId,
    String json, {
    String? viewerId,
  }) =>
      _prefs.setString(
        _vk(
          'vesper_archive_resume_source_${_progressId(channelId, viewer: viewerId)}',
          viewerId: viewerId,
        ),
        json,
      );

  int getLastPosition(String channelId) =>
      _prefs.getInt(_positionKey(channelId)) ?? 0;
  Future<void> setLastPosition(String channelId, int milliseconds) =>
      _prefs.setInt(_positionKey(channelId), milliseconds);

  int getLastDuration(String channelId) =>
      _prefs.getInt(_durationKey(channelId)) ?? 0;

  /// A resume point known only as a fraction (Trakt/Simkl paused at 42 %,
  /// the title never played here so its length is unknown): saved as
  /// position/duration on a 1,000,000 scale, so progress bars and "resume"
  /// read it as is, plus a flag so the player converts it to a real time
  /// once the duration is known ([PlaybackService.play]). Its key starts
  /// with the position prefix, so clearing history sweeps it too.
  static const resumeFractionScale = 1000000;
  String _fractionKey(String channelId) => _vk(
        '${AppConstants.keyLastPositionPrefix}frac:${_progressId(channelId)}',
      );

  Future<void> setResumeFraction(String channelId, double fraction) async {
    await _prefs.setBool(_fractionKey(channelId), true);
    await setLastDuration(channelId, resumeFractionScale);
    await setLastPosition(
      channelId,
      (fraction.clamp(0.0, 1.0) * resumeFractionScale).round(),
    );
  }

  bool isResumeFraction(String channelId) =>
      _prefs.getBool(_fractionKey(channelId)) ?? false;

  Future<void> clearResumeFraction(String channelId) =>
      _prefs.remove(_fractionKey(channelId));
  Future<void> setLastDuration(String channelId, int milliseconds) =>
      _prefs.setInt(_durationKey(channelId), milliseconds);

  /// Fraction watched (0.0-1.0), or null when there's nothing to compute
  /// one from — no saved position, or duration was never recorded (e.g.
  /// playback never got far enough to report one).
  double? getWatchedFraction(String channelId) {
    final duration = getLastDuration(channelId);
    final position = getLastPosition(channelId);
    if (duration <= 0 || position <= 0) return null;
    return (position / duration).clamp(0.0, 1.0);
  }

  /// True once far enough into playback to call it done — not exactly 100%,
  /// since end credits/a few trailing seconds are routinely never watched.
  bool isFullyWatched(String channelId) {
    final fraction = getWatchedFraction(channelId);
    return fraction != null && fraction >= 0.95;
  }

  /// The active viewer's saved positions/durations — the movie/episode
  /// progress bars and Continue Watching resume points (Settings > General
  /// "Clear Movies & TV Shows history"). Other viewers' keys are untouched:
  /// Main's are the bare keys (no viewer suffix), everyone else's end with
  /// their own suffix (see [_vk]).
  Future<void> clearPlaybackPositions() async {
    final ownSuffix = '${AppConstants.viewerKeySuffix}$_activeViewerId';
    final isMain = _activeViewerId == AppConstants.mainViewerId;
    final keys = _prefs
        .getKeys()
        .where(
          (k) =>
              (k.startsWith(AppConstants.keyLastPositionPrefix) ||
                  k.startsWith(AppConstants.keyLastDurationPrefix)) &&
              (isMain
                  ? !k.contains(AppConstants.viewerKeySuffix)
                  : k.endsWith(ownSuffix)),
        )
        .toList();
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  /// Clears EPG cache, the entire on-disk playlist/catalog cache (including
  /// the per-category files — there's one per VOD/series category, named
  /// dynamically by category id, so wiping the whole directory is simpler
  /// and more thorough than trying to enumerate them), and saved playback
  /// positions. Playlist/EPG source settings, favorites, and hidden-group
  /// choices are left untouched.
  // --- Device transfer (Settings > Transfer to another device) -----------

  /// The pending internet transfer's raw JSON (`AppConstants.keyCloudTransfer`).
  String? getCloudTransfer() => _prefs.getString(AppConstants.keyCloudTransfer);
  Future<void> setCloudTransfer(String? json) => json == null
      ? _prefs.remove(AppConstants.keyCloudTransfer)
      : _prefs.setString(AppConstants.keyCloudTransfer, json);

  /// Keys that describe *this device* or a cache, never the user's setup:
  /// left out of a transfer and kept as-is on the receiving device.
  static const _transferSkipExact = {
    AppConstants.keyEpgCache,
    AppConstants.keyEpgLastUpdated,
    AppConstants.keyEpgRunsOut,
    AppConstants.keyLayoutMode,
    AppConstants.keyWindowsWindowed,
    AppConstants.keyWindowsBounds,
    AppConstants.keyMusicServerBackground,
    AppConstants.keyDesktopVolume,
    AppConstants.keyDesktopMuted,
    AppConstants.keyHideVideoOnSports,
    AppConstants.keyCompatVideo,
    AppConstants.keyDeviceDefaults,
    AppConstants.keyAudioPassthrough,
    AppConstants.keyAudioDelayMs,
    AppConstants.keyVideoMediaOverlay,
    AppConstants.keyNativeVideoSurface,
    AppConstants.keyUiTexture,
    AppConstants.keyMatchFrameRate,
    AppConstants.keyMatch5060Only,
    AppConstants.keyMatchResolution,
    AppConstants.keyStartSectionPending,
    AppConstants.keyFastStartup,
    AppConstants.keyLauncherState,
    AppConstants.keyPlaylistEnabled,
    AppConstants.keyPinFailCount,
    AppConstants.keyPinLockedUntil,
    AppConstants.keyFavoritesDbReconciled,
    AppConstants.keyCloudTransfer,
    AppConstants.keySplashGreeting,
    AppConstants.keySkippedUpdateVersion,
    AppConstants.keyUpdateChannel,
    AppConstants.keyAppleTvTouch,
    AppConstants.keyArchiveReadyWatch,
    AppConstants.keyContentUpdates,
    AppConstants.keyContentUpdatesNextDue,
    // This box's own start (Open by itself).
    AppConstants.keyAutoStart,
    // Which links the free guides made here (their own device's record).
    AppConstants.keyFreeGuideLinks,
    // Not the Dispatcharr / Tuliprox sign-ins: Transfer and sync carry them,
    // encrypted like the playlists' passwords (owner, 2026-11-20).
  };

  /// Prefix-matched skips: the per-playlist full-sync timestamps (a copied
  /// one would tell the new, empty device its catalog is fresh), and transient
  /// device-local game reminders (restoring them could replay old alerts),
  /// and the goal-alert service's own checkpoint: rewritten every few
  /// minutes during games, it made every 5-minute cloud sync upload the
  /// whole 325 KB snapshot, and each upload froze the remote ~1 s (owner's
  /// Formuler, LOG-9CQQJ4).
  static const _transferSkipPrefixes = [
    // B2B VESPER TV: this device's panel sign-in and id.
    'b2b_',
    // Profiles on this device: each device picks its own.
    AppConstants.keyProfilesHiddenHere,
    // Profiles shared to this TV from another home: their keys are theirs.
    AppConstants.keyGuestProfiles,
    // News: the site's feed list (a cache) and the Breaking news already
    // shown on this device.
    AppConstants.keyNewsBank,
    AppConstants.keyNewsBankAt,
    AppConstants.keyNewsBreakingSeen,
    // The App Store subscription StoreKit last confirmed: this device's
    // Apple Account (AppPurchase).
    'vesper_purchase_state',
    // What's New's matches: each device and profile makes its own.
    AppConstants.keyWhatsNewTmdbLastRefreshed,
    AppConstants.keyWhatsNewVodIds,
    AppConstants.keyWhatsNewSeriesIds,
    AppConstants.keyWhatsNewBuiltFor,
    // Continue Watching's play times and the Trakt-paused movies taken off
    // it: this device's.
    AppConstants.keyPlayedAt,
    AppConstants.keyTraktPausedHidden,
    AppConstants.keyLastFullSyncAt,
    AppConstants.keyM3uRefusal,
    AppConstants.keyXtreamInactive,
    AppConstants.keyNewLookDefaults,
    AppConstants.keyM3uEntries,
    // TMDB programme pictures found on this device: a cache.
    AppConstants.keyProgrammeArtCache,
    AppConstants.keyXtreamListFailed,
    AppConstants.keyGameReminders,
    AppConstants.keyProgrammeReminders,
    AppConstants.keyMatchScoreAlerts,
    _goalPhoneCheckpoint,
    AppConstants.keyAiDevicePrefix,
    // Play on TV's keys and allowed phones: this device's own.
    AppConstants.keyPlayOnTvPrefix,
    AppConstants.keySportsDbRounds,
    AppConstants.keyNextEpisodes,
    // Rewritten every 15 s while catch-up plays (CatchupResume).
    AppConstants.keyCatchupPlaces,
    // Every viewer's copy: the wallpaper file itself never transfers.
    AppConstants.keyWallpaperOnProfiles,
    // Synced only ([_syncable]): which server THIS sync lives on.
    AppConstants.keySyncHome,
    // Synced only too: what each device of THIS sync uses, its mother
    // ship; and this device's own place on it (device-only).
    AppConstants.keySyncDevicePrefix,
    AppConstants.keySyncMothership,
    AppConstants.keySyncOwnSlot,
    // Which profiles have their own sync, with its secret: THIS household's.
    AppConstants.keySyncProfileSyncs,
    // WireGuard files hold private keys: imported on each device, never
    // carried anywhere (not even in a backup file).
    AppConstants.keyWireGuardTunnels,
    AppConstants.keyWireGuardPlaylists,
    // The V-Musik server's passwords and signed-in devices: this device's.
    AppConstants.keyMusicServer,
    // Which of this device's own downloads saved channels were checked on:
    // another device's counts mean nothing here.
    AppConstants.keyLiveListGen,
    AppConstants.keySavedLiveGen,
    // Which keyboard takes this box's remote: this device's own.
    AppConstants.keyTvKeyboard,
    AppConstants.keyTvKeyboardAsked,
    // Where this device is in the first-setup walkthrough.
    AppConstants.keyWalkthrough,
    // This device's minutes after the household's Update content time.
    AppConstants.keyContentTimeOffset,

    // Storage page: this device's room and switches.
    AppConstants.keyStoragePrefix,
    // Where this device's streaming-service sort is (rewritten every
    // minute while it runs; the groups it fills sync on their own).
    AppConstants.keySortJob,
  ];

  static const _goalPhoneCheckpoint = 'vesper_goal_phone_checkpoint';

  /// Device-only but kept by a backup (it goes back onto the same device):
  /// the remote's buttons differ from one device to the next, and so does
  /// the network the faster downloads were tried on.
  static const _transferOnlySkipPrefixes = [
    AppConstants.keyRemoteButtons,
    AppConstants.keyRemoteTouchPad,
    AppConstants.keyPlayerArrows,
    AppConstants.keyReadAhead,
    AppConstants.keyReadAheadIptv,
    // The room for the copy differs from one device to the next.
    AppConstants.keyLiveRewindMinutes,
    // What this box's graphics can draw.
    AppConstants.keyAppleTvRender1080,
    // External player: which player apps a device has is its own.
    AppConstants.keyExternalPlayer,
    // Which engines this device has (iOS / tvOS 18+ only).
    AppConstants.keyPlayerEngine,
    // Which channels decoded HDR here (the Automatic engine's memory).
    AppConstants.keyHdrChannels,
    AppConstants.keyAtmosTitles,
    AppConstants.keyMpvTlsHosts,
    // V-Musik's plays and queue: rewritten with every song (a sync upload
    // each time), and the quick picks are this device's own listening.
    AppConstants.keyMusicHistory,
    AppConstants.keyMusicQueue,
    // A playlist's DNS is about this device's internet provider.
    AppConstants.keyPlaylistDns,
    // Whether this device found an Xtream login behind an M3U link.
    AppConstants.keyXtreamSwitchChecked,
    // Subtitle sync per title, every profile's copy (like the audio delay:
    // this device's own).
    AppConstants.keySubtitleDelays,
    // V-Musik's equalizer and output: tuned to this device's speakers and
    // headphones (another device's output names mean nothing here).
    AppConstants.keyMusicSound,
  ];

  static bool _transferable(String key) =>
      !_transferSkipExact.contains(key) &&
      !_transferSkipPrefixes.any(key.startsWith) &&
      !_transferOnlySkipPrefixes.any(key.startsWith);

  /// A backup goes back onto the same device, so unlike a transfer it keeps
  /// the device settings (layout, picture fit, enabled playlists, window
  /// size) — only caches and lock/sync state stay out.
  static const _backupSkipExact = {
    AppConstants.keyEpgCache,
    AppConstants.keyEpgLastUpdated,
    AppConstants.keyEpgRunsOut,
    AppConstants.keyPinFailCount,
    AppConstants.keyPinLockedUntil,
    AppConstants.keyCloudTransfer,
    AppConstants.keyLastAutoBackup,
    AppConstants.keyContentUpdatesNextDue,
    // Not the Dispatcharr / Tuliprox sign-ins (owner, 2026-11-20: backups
    // already hold the playlists' passwords).
  };

  static bool _backupable(String key) =>
      !_backupSkipExact.contains(key) &&
      !_transferSkipPrefixes.any(key.startsWith);

  /// Server sign-ins a backup or transfer without one leaves as they are:
  /// backups made before 2026-11-20 and transfers from older versions
  /// never carried them, and restoring one shouldn't sign this device out.
  static const _signInKeys = {
    AppConstants.keyDispatcharr,
    AppConstants.keyTuliprox,
  };

  static bool Function(String key) _keepSignInsUnless(
    Map<String, Object?> values,
  ) =>
      (key) => _signInKeys.contains(key) && !values.containsKey(key);

  /// Everything [_backupable] in the same type-tagged form as
  /// [exportForTransfer] — see `BackupService`.
  ///
  /// Profiles shared here from another home stay out (theirs to back up).
  Map<String, Object> exportForBackup() =>
      _exportWhere(_backupable, skip: _isGuestKey)..let(_dropGuestPlaylists);

  /// Replaces the setup with a backup from [exportForBackup] (or an older
  /// one); the app must restart afterwards, as after a transfer. Profiles
  /// shared here from another home are kept as they are.
  Future<void> importForBackup(Map<String, Object?> values) {
    final keepSignIns = _keepSignInsUnless(values);
    return _keepGuestPlaylists(() => _importWhere(values, _backupable,
        keep: (key) => keepSignIns(key) || _isGuestKey(key)));
  }

  Map<String, Object> _exportWhere(
    bool Function(String key) include, {
    bool Function(String key)? skip,
  }) {
    final out = <String, Object>{};
    for (final key in _prefs.getKeys()) {
      if (!include(key) || (skip?.call(key) ?? false)) continue;
      final v = _prefs.get(key);
      final tagged = switch (v) {
        String s => {'t': 's', 'v': s},
        bool b => {'t': 'b', 'v': b},
        int i => {'t': 'i', 'v': i},
        double x => {'t': 'd', 'v': x},
        // macOS / iOS / Windows / Linux hand a stored list back as
        // List<Object?> after a restart (only Android casts it): a
        // `List<String>` match dropped every list from sync, Transfer
        // and backups, and the Mac then synced "no favourites" to
        // every device (LOG-SHHSZH + LOG-2AJK8E, 2026-11-24).
        List l => {
            't': 'l',
            'v': [for (final x in l) '$x'],
          },
        _ => null,
      };
      if (tagged != null) out[key] = tagged;
    }
    return out;
  }

  /// Removes every [include] key not [keep]-protected, then writes
  /// [values]' [include] keys back with their tagged types.
  Future<void> _importWhere(
    Map<String, Object?> values,
    bool Function(String key) include, {
    bool Function(String key)? keep,
  }) async {
    final previous = getViewerProfiles();
    for (final key in _prefs.getKeys().toList()) {
      if (keep?.call(key) ?? false) continue;
      if (include(key)) await _prefs.remove(key);
    }
    for (final entry in values.entries) {
      if (entry.key == 'vesper_profile_photos' ||
          entry.key == 'vesper_imported_playlists' ||
          entry.key == _historyFilesKey ||
          entry.key == _recordingSettingsKey) {
        continue;
      }
      if (!include(entry.key)) continue;
      if (entry.key == _transferArchiveExcluded) continue;
      if (keep?.call(entry.key) ?? false) continue;
      final tagged = entry.value;
      if (tagged is! Map) continue;
      final v = tagged['v'];
      switch (tagged['t']) {
        case 's' when v is String:
          await _prefs.setString(entry.key, v);
        case 'b' when v is bool:
          await _prefs.setBool(entry.key, v);
        case 'i' when v is int:
          await _prefs.setInt(entry.key, v);
        case 'd' when v is num:
          await _prefs.setDouble(entry.key, v.toDouble());
        case 'l' when v is List:
          await _prefs.setStringList(entry.key, [
            for (final s in v)
              if (s is String) s,
          ]);
      }
    }
    final history = values[_historyFilesKey];
    if (history is Map) {
      for (final e in history.entries) {
        final name = e.key, text = e.value;
        if (name is String && text is String && isRecentlyPlayedFile(name)) {
          await writeCacheFile(name, text);
        }
      }
    }
    if (values[_recordingSettingsKey] case final Map r) {
      await _restoreRecordingSettings(r);
    }
    final snapshots = values['vesper_imported_playlists'];
    if (snapshots is Map && snapshots.isNotEmpty) {
      await setPlaylists(
        await localPlaylists.restore(getPlaylists(), snapshots),
      );
    }
    final photoIds = {
      ...previous.where((p) => p.photoVersion > 0).map((p) => p.id),
      ...getViewerProfiles().where((p) => p.photoVersion > 0).map((p) => p.id),
    };
    if (photoIds.isNotEmpty) {
      final photos = values['vesper_profile_photos'];
      await profilePhotos.restore(
        photos is Map ? photos : {},
        photoIds.where(ProfilePhotos.validId),
      );
    }
  }

  /// Settings > Backup & restore: automatic backup (off by default), how
  /// many days apart (weekly unless changed) and when the last one ran
  /// (device-only, never in a backup).
  bool getAutoBackup() => _prefs.getBool(AppConstants.keyAutoBackup) ?? false;
  Future<void> setAutoBackup(bool value) =>
      _prefs.setBool(AppConstants.keyAutoBackup, value);
  int getAutoBackupDays() {
    final d = _prefs.getInt(AppConstants.keyAutoBackupDays);
    return d == null || d < 1 || d > 90 ? 7 : d;
  }

  Future<void> setAutoBackupDays(int days) =>
      _prefs.setInt(AppConstants.keyAutoBackupDays, days);

  /// Also save to iCloud (Apple devices; off by default, never synced).
  bool getBackupToICloud() =>
      _prefs.getBool(AppConstants.keyBackupICloud) ?? false;
  Future<void> setBackupToICloud(bool value) =>
      _prefs.setBool(AppConstants.keyBackupICloud, value);
  DateTime? getLastAutoBackup() {
    final ms = _prefs.getInt(AppConstants.keyLastAutoBackup);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> setLastAutoBackup(DateTime when) => _prefs.setInt(
        AppConstants.keyLastAutoBackup,
        when.millisecondsSinceEpoch,
      );

  /// The Archive tab's data: its sources, plus the watch progress of its
  /// titles (position/duration keys of `archive::arc_…` channel ids — see
  /// `ArchiveService.channelId`). Its catalog cache is a separate database
  /// and never transfers.
  static bool _isArchiveKey(String key) =>
      key == AppConstants.keyArchiveSources ||
      key.startsWith('vesper_archive_') ||
      key.startsWith(AppConstants.keyArchiveHistory) ||
      key.startsWith(AppConstants.keyArchiveFavorites) ||
      key.startsWith(AppConstants.keyArchiveRecentSearches) ||
      key.contains('archive::arc_');

  /// Present in a payload sent without the Archive tab's data: the
  /// receiving device then keeps its own instead of losing it.
  static const _transferArchiveExcluded = 'vesper_transfer_archive_excluded';

  /// Everything the user set up — playlists, every viewer's favorites,
  /// hidden groups, progress, history, Sports, settings — as a
  /// type-tagged map (`{"t": "s"|"b"|"i"|"d"|"l", "v": ...}` per key) that
  /// [importForTransfer] restores exactly. Catalog/EPG caches aren't in
  /// here: the receiving device downloads them from the provider.
  ///
  /// [includeArchive] false (Transfer > "Include Archive tab data" off)
  /// leaves out [_isArchiveKey] keys and marks the payload so the receiver
  /// keeps its own Archive data.
  /// Profiles shared here from another home stay out (they belong to that
  /// home, which shares them TV by TV).
  Map<String, Object> exportForTransfer({bool includeArchive = true}) => {
        if (!includeArchive) _transferArchiveExcluded: {'t': 'b', 'v': true},
        ..._exportWhere(_transferable,
            skip: (key) =>
                _isGuestKey(key) || (!includeArchive && _isArchiveKey(key))),
      }..let(_dropGuestPlaylists);

  /// Replaces this device's setup with [values] from [exportForTransfer].
  /// Device-only keys ([_transferable] = false) are kept; everything else
  /// is removed first so nothing from the old setup lingers. The app must
  /// restart afterwards — services hold the old state in memory.
  Future<void> importForTransfer(Map<String, Object?> values) {
    final keepSignIns = _keepSignInsUnless(values);
    final archive = values.containsKey(_transferArchiveExcluded);
    return _keepGuestPlaylists(() => _importWhere(
          values,
          _transferable,
          keep: (key) =>
              keepSignIns(key) ||
              _isGuestKey(key) ||
              (archive && _isArchiveKey(key)),
        ));
  }

  /// Kept per device even when syncing, on top of what Transfer leaves
  /// out: each box has its own current viewer and its own backup timer.
  /// The viewer's own choices below go with a transfer / backup (a new box
  /// should start like the old one: owner, 2026-11-12, Open on Home and
  /// Who's watching were missing) but never sync, so two boxes in sync
  /// don't keep changing each other's start page or picture.
  static const _syncSkipExact = {
    AppConstants.keyActiveViewerId,
    AppConstants.keyAutoBackup,
    AppConstants.keyAutoBackupDays,
    AppConstants.keyLastAutoBackup,
    AppConstants.keyBackupICloud,
    AppConstants.keyVideoFill,
    AppConstants.keyVideoFit,
    AppConstants.keyAutoTrailers,
    AppConstants.keyCardTrailers,
    AppConstants.keySubtitleScale,
    AppConstants.keySubtitleBackground,
    AppConstants.keySubtitleColour,
    AppConstants.keySubtitleFont,
    AppConstants.keyLiveGroupSort,
    AppConstants.keyStartSection,
    AppConstants.keyMusicOnly,
    AppConstants.keyLauncherRows,
    AppConstants.keyLauncherLive,
    AppConstants.keyLauncherSearch,
    AppConstants.keyBackgroundSync,
    AppConstants.keyLaunchWithProfiles,
    AppConstants.keyProfileRelock,
    // Each box's own diagnosis: two boxes in sync keep their own overlay.
    AppConstants.keyDataOverlay,
    AppConstants.keyDataOverlayItems,
    AppConstants.keyDataOverlayCorner,
    AppConstants.keyDataOverlayTransparency,
    AppConstants.keyDataOverlaySize,
    AppConstants.keyDataOverlayShown,
    AppConstants.keyDataOverlayMultiview,
    // Each box decides whether it asks its provider before a channel opens.
    AppConstants.keyConnectionCheck,
    // And whether it lets go of a live connection while it's left.
    AppConstants.keyFreeConnectionAway,
    // Where its PiP window sits over the box's other apps.
    AppConstants.keyPipCorner,
    AppConstants.keyPipSize,
    AppConstants.keyPipSound,
    AppConstants.keyPipStyle,
  };

  static bool _syncable(String key) =>
      key == AppConstants.keySyncHome ||
      key == AppConstants.keySyncMothership ||
      key.startsWith(AppConstants.keySyncProfileSyncs) ||
      key.startsWith(AppConstants.keySyncDevicePrefix) ||
      (_transferable(key) && !_syncSkipExact.contains(key));

  /// Keys cloud sync may write while the app runs: the ones
  /// `PlaylistManager.applyActiveViewer` / `PlaybackService.reloadForViewer`
  /// / `AppPreferences.reloadPaletteForViewer` re-read (plus watch
  /// positions, read when a title starts). Everything else (playlists,
  /// Media Hub, settings) lives in services that keep their own copy and
  /// would save it back over a pulled change, so it waits for the sync
  /// before the services load (`SyncState.deferred`). Prefixes also match
  /// the per-viewer/per-playlist suffixed forms.
  static bool isLiveSyncKey(String key) =>
      _liveSyncPrefixes.any(key.startsWith);

  static const _liveSyncPrefixes = [
    // Read from storage each time the alarm is armed (ContentUpdateTime);
    // main.dart arms it again when a sync brings a new time.
    AppConstants.keyContentUpdateTime,
    AppConstants.keyFavorites,
    AppConstants.keyFavoriteSeries,
    AppConstants.keyFavoritedGroups,
    AppConstants.keyGroupColors,
    AppConstants.keyFavoriteLiveOrder,
    AppConstants.keyFavoriteLiveSort,
    // Read from storage on every use (PlaylistManager.mixedTvGroups).
    AppConstants.keyMixedGroupOrder,
    AppConstants.keyMyGroups,
    // Saved channels' identities arrive with the ids they describe
    // (favourites, own groups, hides are written live too); read from
    // storage on every check.
    AppConstants.keySavedLiveKeys,
    AppConstants.keySavedLineKeys,
    AppConstants.keyHiddenGroups,
    AppConstants.keyShownGroups,
    AppConstants.keyHiddenChannels,
    AppConstants.keyHiddenPlaylistGroups,
    // Re-read by PlaylistManager.applyActiveViewer (PlaylistSession
    // ._loadViewerScopedState).
    AppConstants.keyGroupLocks,
    AppConstants.keyPlaylistsOff,
    AppConstants.keyLastPositionPrefix,
    AppConstants.keyLastDurationPrefix,
    AppConstants.keyPaletteId,
    // Read from storage on every use (ArchiveService._historyEntries).
    AppConstants.keyArchiveHistory,
    // Read when Multiview's Presets menu opens.
    AppConstants.keyMultiviewPresets,
    // Read by Home at every load.
    AppConstants.keyHomeCategories,
    // Read by the sync engine itself (SyncEngine.movedElsewhere).
    AppConstants.keySyncHome,
    // Read by CloudSyncService before every sync (What this device syncs).
    AppConstants.keySyncDevicePrefix,
    AppConstants.keySyncMothership,
    // Read by CloudSyncService before every sync (profile syncs).
    AppConstants.keySyncProfileSyncs,
  ];

  /// Cloud sync's view of the setup (`SyncData`, cloud_sync.dart): the
  /// [exportForTransfer] form, minus [_syncSkipExact], and without the
  /// playlists read from a file on this device
  /// ([LocalPlaylistFiles.isDeviceOnlyEntry]: Add Playlist > File, Import
  /// from storage). Their copy never leaves this device, so on another one
  /// they were a broken entry (owner, 2026-12-05: "will not work with
  /// Sync"); [applySyncChanges] keeps them here. Their per-playlist keys
  /// (favourites...) still sync, unused elsewhere.
  Map<String, Object?> exportForSync() {
    final out = _exportWhere(_syncable);
    final playlists = out[AppConstants.keyPlaylists];
    if (playlists is Map && playlists['v'] is String) {
      try {
        final list = jsonDecode(playlists['v'] as String);
        final own = profilesOutOfHousehold();
        bool leftOut(Object? e) =>
            LocalPlaylistFiles.isDeviceOnlyEntry(e) || _ownedBy(e, own);
        if (list is List && list.any(leftOut)) {
          out[AppConstants.keyPlaylists] = {
            't': 's',
            'v': jsonEncode([
              for (final e in list)
                if (!leftOut(e)) e,
            ]),
          };
        }
      } on FormatException {
        // Unreadable: sent as it is, like before.
      }
    }
    return out;
  }

  /// A playlist list entry that belongs to one of [viewers] (profiles with
  /// their own sync: it travels in theirs, profile_sync.dart).
  static bool _ownedBy(Object? entry, Set<String> viewers) =>
      viewers.isNotEmpty &&
      entry is Map &&
      entry['owner'] is String &&
      viewers.contains(entry['owner']);

  /// The playlists that belong to [viewerId], for that profile's own sync:
  /// the list entries without their owner (another device may know the
  /// profile by another id). Device-only file playlists never go. Null when
  /// there are none.
  String? profilePlaylistsFor(String viewerId) {
    final saved = _prefs.getString(AppConstants.keyPlaylists);
    if (saved == null) return null;
    try {
      final list = jsonDecode(saved);
      if (list is! List) return null;
      final mine = [
        for (final e in list)
          if (e is Map &&
              e['owner'] == viewerId &&
              !LocalPlaylistFiles.isDeviceOnlyEntry(e))
            {...e}..remove('owner'),
      ];
      return mine.isEmpty ? null : jsonEncode(mine);
    } on FormatException {
      return null;
    }
  }

  /// [viewerId]'s playlists as its own sync holds them ([json] null = none):
  /// replaces this device's entries that belong to it (its file playlists
  /// stay), an entry with the same id becomes the profile's.
  Future<void> setProfilePlaylists(String viewerId, String? json) async {
    List<Object?> incoming = const [];
    if (json != null) {
      try {
        final list = jsonDecode(json);
        if (list is List) incoming = list;
      } on FormatException {
        return;
      }
    }
    final ids = {
      for (final e in incoming)
        if (e is Map) e['id'],
    };
    List<Object?> saved = const [];
    try {
      final list =
          jsonDecode(_prefs.getString(AppConstants.keyPlaylists) ?? '[]');
      if (list is List) saved = list;
    } on FormatException {
      return;
    }
    final next = [
      for (final e in saved)
        if (!(e is Map &&
            (ids.contains(e['id']) ||
                (e['owner'] == viewerId &&
                    !LocalPlaylistFiles.isDeviceOnlyEntry(e)))))
          e,
      for (final e in incoming)
        if (e is Map && e['id'] is String) {...e, 'owner': viewerId},
    ];
    if (jsonEncode(next) == jsonEncode(saved)) return;
    await _prefs.setString(AppConstants.keyPlaylists, jsonEncode(next));
  }

  /// [changed] / [removed] with this device's file playlists put back into
  /// a playlist list another device sent: [exportForSync] never sends them,
  /// so the merged list doesn't have them, and writing it as it is deleted
  /// them here (a live sync's change, or one held for the next launch).
  (Map<String, Object?>, Set<String>) _keepDeviceOnlyPlaylists(
    Map<String, Object?> changed,
    Set<String> removed,
  ) {
    const key = AppConstants.keyPlaylists;
    if (!changed.containsKey(key) && !removed.contains(key)) {
      return (changed, removed);
    }
    // The profiles with their own sync: this device's note and one coming
    // in with these changes (their playlists are in their own syncs).
    final own = {
      ...profilesOutOfHousehold(),
      ...profileSyncViewersIn(changed),
    };
    final mine = <Map>[];
    try {
      final saved = jsonDecode(_prefs.getString(key) ?? '[]');
      if (saved is List) {
        mine.addAll(saved.whereType<Map>().where((e) =>
            LocalPlaylistFiles.isDeviceOnlyEntry(e) || _ownedBy(e, own)));
      }
    } on FormatException {
      return (changed, removed);
    }
    if (mine.isEmpty) return (changed, removed);
    var incoming = const <Object?>[];
    final tagged = changed[key];
    if (tagged is Map && tagged['t'] == 's' && tagged['v'] is String) {
      try {
        final list = jsonDecode(tagged['v'] as String);
        if (list is! List) return (changed, removed);
        incoming = list;
      } on FormatException {
        return (changed, removed);
      }
    } else if (!removed.contains(key)) {
      return (changed, removed);
    }
    // This device's own file playlist wins over a copy of it still on the
    // server (synced by an older build). A playlist of a profile with its
    // own sync is kept only while the household's list hasn't got it: one
    // given back to everyone comes in as the household's (keeping the
    // profile's copy, its profile's sync then removed it here, and the next
    // household round sent that removal to every device).
    final incomingIds = {
      for (final e in incoming)
        if (e is Map) e['id'],
    };
    final fileIds = {
      for (final e in mine)
        if (LocalPlaylistFiles.isDeviceOnlyEntry(e)) e['id'],
    };
    final merged = [
      for (final e in incoming)
        if (!(e is Map && fileIds.contains(e['id']))) e,
      for (final e in mine)
        if (fileIds.contains(e['id']) || !incomingIds.contains(e['id'])) e,
    ];
    return (
      {
        ...changed,
        key: {'t': 's', 'v': jsonEncode(merged)},
      },
      {...removed}..remove(key),
    );
  }

  /// Writes values merged in from other devices ([exportForSync] form) and
  /// removes [removed] keys; device-only keys are never touched, nor the
  /// playlists [exportForSync] leaves out.
  Future<void> applySyncChanges(
    Map<String, Object?> changed,
    Set<String> removed,
  ) async {
    (changed, removed) = _keepDeviceOnlyPlaylists(changed, removed);
    final before = getViewerProfiles();
    // All at once: each write updates the in-memory copy at once and Android
    // saves the queued ones together. One at a time, each waited for its
    // own save of the whole settings file: 213 settings after a join took
    // 2 s of the phone's launch (Xiaomi 17 Pro Max, 2026-11-20).
    final writes = <Future<bool>>[
      for (final key in removed)
        if (_syncable(key)) _prefs.remove(key),
    ];
    for (final entry in changed.entries) {
      if (!_syncable(entry.key)) continue;
      final tagged = entry.value;
      if (tagged is! Map) continue;
      final v = tagged['v'];
      final write = switch (tagged['t']) {
        's' when v is String => _prefs.setString(entry.key, v),
        'b' when v is bool => _prefs.setBool(entry.key, v),
        'i' when v is int => _prefs.setInt(entry.key, v),
        'd' when v is num => _prefs.setDouble(entry.key, v.toDouble()),
        'l' when v is List => _prefs.setStringList(entry.key, [
            for (final s in v)
              if (s is String) s,
          ]),
        _ => null,
      };
      if (write != null) writes.add(write);
    }
    await Future.wait(writes);
    await _followActiveViewer(before);
    // The mother ship changed this device's profiles: the fallback key
    // follows.
    final own = getSyncOwnSlot();
    if (own != null &&
        (changed.containsKey('${AppConstants.keySyncDevicePrefix}$own') ||
            removed.contains('${AppConstants.keySyncDevicePrefix}$own'))) {
      await _keepProfilesHiddenKey(getProfilesHiddenHere());
    }
    await _followHiddenHere(before);
  }

  /// The profiles this device doesn't offer ([AppConstants
  /// .keyProfilesHiddenHere]); ids of profiles that no longer exist are
  /// left in (harmless, and a join's rename follows them).
  /// While this device syncs, its entry on the sync ([getSyncDeviceChoice])
  /// holds them (the mother ship may change them); the device-only key is
  /// kept in step as the fallback (sync off, an entry not written yet).
  Set<String> getProfilesHiddenHere() {
    final own = getSyncOwnSlot();
    final entry = own == null ? null : getSyncDeviceChoice(own);
    return entry?.profilesHidden ??
        (_prefs.getStringList(AppConstants.keyProfilesHiddenHere) ?? const [])
            .toSet();
  }

  Future<void> setProfilesHiddenHere(Set<String> ids) async {
    final own = getSyncOwnSlot();
    final entry = own == null ? null : getSyncDeviceChoice(own);
    if (own != null && entry != null && !setEquals(entry.profilesHidden, ids)) {
      await setSyncDeviceChoice(
          own,
          entry.copyWith(
              profilesHidden: ids,
              by: own,
              at: DateTime.now().millisecondsSinceEpoch));
    }
    await _keepProfilesHiddenKey(ids);
  }

  Future<void> _keepProfilesHiddenKey(Set<String> ids) async {
    if (ids.isEmpty) {
      await _prefs.remove(AppConstants.keyProfilesHiddenHere);
    } else {
      await _prefs.setStringList(
          AppConstants.keyProfilesHiddenHere, ids.toList()..sort());
    }
    // A hidden profile's game reminders / goal alerts stop here, a shown
    // one's start again (planned from now on: none replayed).
    onSportsNotificationsChanged?.call();
  }

  // ------------------------------------------- What each device uses (sync)

  /// This device's place on the sync it is on (`syncDeviceSlot`), null when
  /// it doesn't sync. Device-only.
  String? getSyncOwnSlot() => _prefs.getString(AppConstants.keySyncOwnSlot);

  Future<void> setSyncOwnSlot(String? slot) => slot == null
      ? _prefs.remove(AppConstants.keySyncOwnSlot)
      : _prefs.setString(AppConstants.keySyncOwnSlot, slot);

  SyncDeviceChoice? getSyncDeviceChoice(String slot) => SyncDeviceChoice.decode(
      _prefs.getString('${AppConstants.keySyncDevicePrefix}$slot'));

  /// Every device's entry, by slot.
  Map<String, SyncDeviceChoice> getSyncDeviceChoices() => {
        for (final key in _prefs.getKeys())
          if (key.startsWith(AppConstants.keySyncDevicePrefix))
            if (SyncDeviceChoice.decode(_prefs.getString(key)) case final c?)
              key.substring(AppConstants.keySyncDevicePrefix.length): c,
      };

  Future<void> setSyncDeviceChoice(String slot, SyncDeviceChoice? choice) {
    final key = '${AppConstants.keySyncDevicePrefix}$slot';
    return choice == null
        ? _prefs.remove(key)
        : _prefs.setString(key, choice.encode());
  }

  /// The mother ship locked this device's choices (and this device isn't
  /// the mother ship): its parts and Profiles on this device can't change
  /// here.
  bool syncChoiceLockedHere() {
    final own = getSyncOwnSlot();
    if (own == null) return false;
    return (getSyncDeviceChoice(own)?.locked ?? false) &&
        getSyncMothership()?.slot != own;
  }

  /// Profiles with their own sync ([AppConstants.keySyncProfileSyncs]).
  Map<String, ProfileSyncLink> getProfileSyncs() {
    const prefix = AppConstants.keySyncProfileSyncs;
    return {
      for (final key in _prefs.getKeys())
        if (key.startsWith(prefix))
          if (ProfileSyncLink.decode(_prefs.getString(key)) case final link?)
            key.substring(prefix.length): link,
    };
  }

  Future<void> setProfileSyncs(Map<String, ProfileSyncLink> links) async {
    const prefix = AppConstants.keySyncProfileSyncs;
    for (final key in _prefs.getKeys().toList()) {
      if (key.startsWith(prefix) &&
          !links.containsKey(key.substring(prefix.length))) {
        await _prefs.remove(key);
      }
    }
    for (final e in links.entries) {
      final text = e.value.encode();
      if (_prefs.getString('$prefix${e.key}') != text) {
        await _prefs.setString('$prefix${e.key}', text);
      }
    }
  }

  SyncMothership? getSyncMothership() =>
      SyncMothership.decode(_prefs.getString(AppConstants.keySyncMothership));

  Future<void> setSyncMothership(SyncMothership? ship) => ship == null
      ? _prefs.remove(AppConstants.keySyncMothership)
      : _prefs.setString(AppConstants.keySyncMothership, ship.encode());

  /// Sync stopped on this device: the entries belong to that sync.
  Future<void> clearSyncDeviceChoices() async {
    for (final key in _prefs.getKeys().toList()) {
      if (key.startsWith(AppConstants.keySyncDevicePrefix) ||
          key == AppConstants.keySyncMothership) {
        await _prefs.remove(key);
      }
    }
    await setSyncOwnSlot(null);
  }

  /// The profiles this device offers: every profile but the hidden ones, the
  /// one in use always. Background alerts (Notify me, goals, game reminders)
  /// run for these only.
  List<ViewerProfile> getViewerProfilesHere() {
    final hidden = getProfilesHiddenHere();
    final all = getViewerProfiles();
    final here = [
      for (final p in all)
        if (!hidden.contains(p.id) || p.id == _activeViewerId) p,
    ];
    return here.isEmpty ? all : here;
  }

  /// A join gave a hidden profile the synced id: the hidden list follows it
  /// to the one new profile with its name (as [_followActiveViewer]).
  Future<void> _followHiddenHere(List<ViewerProfile> before) async {
    final hidden = getProfilesHiddenHere();
    if (hidden.isEmpty) return;
    final now = getViewerProfiles();
    final nowIds = {for (final p in now) p.id};
    final known = {for (final p in before) p.id};
    var changed = false;
    final next = <String>{};
    for (final id in hidden) {
      if (nowIds.contains(id)) {
        next.add(id);
        continue;
      }
      final old = before.where((p) => p.id == id).firstOrNull;
      if (old == null) {
        next.add(id);
        continue;
      }
      final name = syncProfileNameKey(old.name);
      final target = now
          .where((p) =>
              !known.contains(p.id) && syncProfileNameKey(p.name) == name)
          .toList();
      if (target.length == 1) {
        next.add(target.single.id);
        changed = true;
      } else {
        next.add(id);
      }
    }
    if (changed) await setProfilesHiddenHere(next);
  }

  /// The current viewer is device-only, so a join that gave its profile the
  /// synced id would leave it pointing at nothing (= Main at the next launch,
  /// even on a kids' box). Follow it to the one new profile with its name.
  Future<void> _followActiveViewer(List<ViewerProfile> before) async {
    final now = getViewerProfiles();
    if (now.any((p) => p.id == _activeViewerId)) return;
    final old = before.where((p) => p.id == _activeViewerId).firstOrNull;
    if (old == null) return;
    final known = {for (final p in before) p.id};
    final name = syncProfileNameKey(old.name);
    final target = now
        .where(
          (p) => !known.contains(p.id) && syncProfileNameKey(p.name) == name,
        )
        .toList();
    if (target.length == 1) await setActiveViewerId(target.single.id);
  }

  Future<void> clearCache() async {
    await _prefs.remove(AppConstants.keyEpgCache);
    await _prefs.remove(AppConstants.keyEpgLastUpdated);
    await _prefs.remove(AppConstants.keyEpgRunsOut);
    await _prefs.remove(AppConstants.keyLastFullSyncAt);
    final positionKeys = _prefs
        .getKeys()
        .where(
          (k) =>
              k.startsWith(AppConstants.keyLastPositionPrefix) ||
              k.startsWith(AppConstants.keyLastDurationPrefix) ||
              k.startsWith('${AppConstants.keyLastFullSyncAt}_'),
        )
        .toList();
    for (final key in positionKeys) {
      await _prefs.remove(key);
    }

    final dir = await _ensureCacheDir();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
    await dir.create(recursive: true);
  }

  // --- Viewer-profile scoping ----------------------------------------------
  // See `AppConstants`' "Viewer profiles" section and `ViewerProfile`'s doc
  // comment for the feature. Every getter/setter above this point that's
  // marked "(per viewer)" below resolves its key through `_vk`/`_vkp`
  // instead of the bare constant — a no-op for `mainViewerId`, so an
  // upgrading install with no other viewer keeps reading/writing exactly
  // the key it always has.

  /// Appends the active viewer's suffix to [base] — a no-op for
  /// [AppConstants.mainViewerId]. Every per-viewer getter/setter is built
  /// from this (or [_vkp] for a key that's also namespaced per playlist).
  String _vk(String base, {String? viewerId}) {
    final id = viewerId ?? _activeViewerId;
    return id == AppConstants.mainViewerId
        ? base
        : '$base${AppConstants.viewerKeySuffix}$id';
  }

  /// Same as [_vk], for a key namespaced per playlist *and* per viewer —
  /// the playlist suffix always comes first, viewer suffix last, so
  /// `deleteViewerData`'s single "ends with the viewer suffix" sweep still
  /// finds it regardless of which playlist it belongs to.
  String _vkp(String base, String playlistId) => _vk('${base}_$playlistId');

  String getActiveViewerId() => _activeViewerId;

  Future<void> setActiveViewerId(String id) async {
    viewerGeneration++;
    _activeViewerId = id;
    await _prefs.setString(AppConstants.keyActiveViewerId, id);
  }

  /// Always at least one entry (Main) — an install that's never configured
  /// any other viewer simply hasn't written this key yet.
  /// The household's profiles, then the ones shared to this TV from
  /// another home ([getGuestProfileIds]).
  List<ViewerProfile> getViewerProfiles() => [
        ..._householdProfiles(),
        for (final g in _guests()) g.profile,
      ];

  List<ViewerProfile> _householdProfiles() {
    final raw = _prefs.getString(AppConstants.keyViewerProfiles);
    if (raw == null || raw.isEmpty) return [ViewerProfile.main()];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final profiles = decoded
          .map((e) => ViewerProfile.fromJson(e as Map<String, dynamic>))
          .toList();
      return profiles.isEmpty ? [ViewerProfile.main()] : profiles;
    } catch (_) {
      return [ViewerProfile.main()];
    }
  }

  /// Shared profiles go to their own device-only list (a rename stays on
  /// this TV; one left out is no longer here), the rest to the household's.
  Future<void> setViewerProfiles(List<ViewerProfile> profiles) async {
    final guests = _guests();
    if (guests.isNotEmpty) {
      final byId = {for (final p in profiles) p.id: p};
      // A shared profile deleted here: its playlists and settings go first
      // (once it's off the list they'd belong to nobody, and a sync in
      // between would send them up into this household).
      for (final g in guests) {
        if (byId.containsKey(g.id)) continue;
        await setProfilePlaylists(g.id, null);
        await deleteViewerData(g.id);
      }
      await _setGuests([
        for (final g in guests)
          if (byId[g.id] case final p?) (id: g.id, profile: p, link: g.link),
      ]);
    }
    final ids = {for (final g in guests) g.id};
    await _prefs.setString(
      AppConstants.keyViewerProfiles,
      jsonEncode([
        for (final p in profiles)
          if (!ids.contains(p.id)) p.toJson(),
      ]),
    );
  }

  // --------------------------------------------- profiles from another home

  List<({String id, ViewerProfile profile, ProfileSyncLink link})> _guests() {
    final raw = _prefs.getString(AppConstants.keyGuestProfiles);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return [
        for (final e in list)
          if (e is Map &&
              e['profile'] is Map &&
              ProfileSyncLink.fromJson(e['link']) != null)
            () {
              final p = ViewerProfile.fromJson(
                  (e['profile'] as Map).cast<String, dynamic>());
              return (
                id: p.id,
                profile: p,
                link: ProfileSyncLink.fromJson(e['link'])!
              );
            }(),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _setGuests(
          List<({String id, ViewerProfile profile, ProfileSyncLink link})>
              guests) =>
      guests.isEmpty
          ? _prefs.remove(AppConstants.keyGuestProfiles)
          : _prefs.setString(
              AppConstants.keyGuestProfiles,
              jsonEncode([
                for (final g in guests)
                  {'profile': g.profile.toJson(), 'link': g.link.toJson()},
              ]));

  /// The profiles shared to this TV from another home: viewer id -> its
  /// sync (profile_sync.dart).
  Map<String, ProfileSyncLink> getGuestProfileLinks() =>
      {for (final g in _guests()) g.id: g.link};

  Set<String> getGuestProfileIds() => {for (final g in _guests()) g.id};

  bool isGuestProfile(String viewerId) =>
      _guests().any((g) => g.id == viewerId);

  /// Adds (or replaces) a profile shared from another home.
  Future<void> addGuestProfile(ViewerProfile profile, ProfileSyncLink link) =>
      _setGuests([
        for (final g in _guests())
          if (g.id != profile.id) g,
        (id: profile.id, profile: profile, link: link),
      ]);

  /// The shared profile's details as its own sync sends them (name, colour,
  /// kids or not, locked or not): the TV it is shared to shows them.
  Future<void> setGuestProfileRecord(
      String viewerId, Map<String, Object?> record) async {
    final guests = _guests();
    final g = guests.where((g) => g.id == viewerId).firstOrNull;
    if (g == null) return;
    final next = ViewerProfile.fromJson({
      ...g.profile.toJson(),
      if (record['name'] is String && (record['name'] as String).isNotEmpty)
        'name': record['name'],
      if (record['colorIndex'] is int) 'colorIndex': record['colorIndex'],
      if (record['isRestricted'] is bool)
        'isRestricted': record['isRestricted'],
      if (record['isLocked'] is bool) 'isLocked': record['isLocked'],
    });
    if (jsonEncode(next.toJson()) == jsonEncode(g.profile.toJson())) return;
    await _setGuests([
      for (final o in guests)
        o.id == viewerId ? (id: o.id, profile: next, link: o.link) : o,
    ]);
  }

  /// A shared profile leaves this TV: its entry, its settings and its
  /// playlists.
  Future<void> removeGuestProfile(String viewerId) async {
    final guests = _guests();
    if (!guests.any((g) => g.id == viewerId)) return;
    // Its data first: see [setViewerProfiles].
    await setProfilePlaylists(viewerId, null);
    await deleteViewerData(viewerId);
    await _setGuests([
      for (final g in guests)
        if (g.id != viewerId) g,
    ]);
  }

  /// The ids of this device's playlists that belong to no profile shared
  /// here (a shared-in profile's settings for them stay on this TV).
  Set<String> householdPlaylistIds() {
    final guests = getGuestProfileIds();
    return {
      for (final p in getPlaylists())
        if (p.owner == null || !guests.contains(p.owner)) p.id,
    };
  }

  /// A shared-in profile's setting ([getGuestProfileIds]): never in a
  /// Transfer or a backup, and a restore keeps it.
  bool _isGuestKey(String key) {
    final at = key.lastIndexOf(AppConstants.viewerKeySuffix);
    if (at < 0) return false;
    final id = key.substring(at + AppConstants.viewerKeySuffix.length);
    return id.isNotEmpty && getGuestProfileIds().contains(id);
  }

  /// [out]'s playlist list without the shared-in profiles' playlists.
  void _dropGuestPlaylists(Map<String, Object> out) {
    final guests = getGuestProfileIds();
    final tagged = out[AppConstants.keyPlaylists];
    if (guests.isEmpty || tagged is! Map || tagged['v'] is! String) return;
    try {
      final list = jsonDecode(tagged['v'] as String);
      if (list is! List || !list.any((e) => _ownedBy(e, guests))) return;
      out[AppConstants.keyPlaylists] = {
        't': 's',
        'v': jsonEncode([
          for (final e in list)
            if (!_ownedBy(e, guests)) e,
        ]),
      };
    } on FormatException {
      return;
    }
  }

  /// The shared-in profiles' playlists, put back after a restore replaced
  /// the playlist list (left out, their own sync would read them as removed
  /// and delete them in their home).
  Future<void> _keepGuestPlaylists(Future<void> Function() restore) async {
    final guests = getGuestProfileIds();
    if (guests.isEmpty) return restore();
    final kept = <Object?>[];
    try {
      final list =
          jsonDecode(_prefs.getString(AppConstants.keyPlaylists) ?? '[]');
      if (list is List) {
        kept.addAll(list.where((e) => _ownedBy(e, guests)));
      }
    } on FormatException {
      // Unreadable: nothing to keep.
    }
    await restore();
    if (kept.isEmpty) return;
    List<Object?> now = const [];
    try {
      final list =
          jsonDecode(_prefs.getString(AppConstants.keyPlaylists) ?? '[]');
      if (list is List) now = list;
    } on FormatException {
      now = const [];
    }
    final ids = {
      for (final e in kept)
        if (e is Map) e['id'],
    };
    await _prefs.setString(
        AppConstants.keyPlaylists,
        jsonEncode([
          for (final e in now)
            if (!(e is Map && ids.contains(e['id']))) e,
          ...kept,
        ]));
  }

  /// The profiles whose settings and playlists stay out of this device's
  /// household sync: the ones with their own sync, and the ones shared here
  /// from another home.
  Set<String> profilesOutOfHousehold() =>
      {...getProfileSyncs().keys, ...getGuestProfileIds()};

  /// [viewerId]'s own PIN (a Kids profile's, AppConstants.keyProfilePin);
  /// null = none (the household's PIN applies).
  Map<String, dynamic>? getProfilePin(String viewerId) {
    final raw =
        _prefs.getString(localProfileKey(AppConstants.keyProfilePin, viewerId));
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> setProfilePin(String viewerId, Map<String, dynamic>? record) {
    final key = localProfileKey(AppConstants.keyProfilePin, viewerId);
    return record == null
        ? _prefs.remove(key)
        : _prefs.setString(key, jsonEncode(record));
  }

  /// [viewerId]'s guardians (AppConstants.keyProfileGuardians): each a
  /// profile's own sync id with the name it had.
  List<({String id, String name})> getProfileGuardians(String viewerId) {
    final raw = _prefs
        .getString(localProfileKey(AppConstants.keyProfileGuardians, viewerId));
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return [
        for (final e in list)
          if (e is Map && e['id'] is String)
            (
              id: e['id'] as String,
              name: e['name'] is String ? e['name'] as String : ''
            ),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> setProfileGuardians(
      String viewerId, List<({String id, String name})> guardians) {
    final key = localProfileKey(AppConstants.keyProfileGuardians, viewerId);
    return guardians.isEmpty
        ? _prefs.remove(key)
        : _prefs.setString(
            key,
            jsonEncode([
              for (final g in guardians) {'id': g.id, 'name': g.name},
            ]));
  }

  /// `{v, salt, hash}` — see `ParentalPin` for how this is produced/checked.
  /// Null means no PIN has ever been set (no restricted profile exists yet).
  Map<String, dynamic>? getParentalPin() {
    final raw = _prefs.getString(AppConstants.keyParentalPin);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> setParentalPin(Map<String, dynamic> record) =>
      _prefs.setString(AppConstants.keyParentalPin, jsonEncode(record));

  Future<void> clearParentalPin() => _prefs.remove(AppConstants.keyParentalPin);

  /// Consecutive wrong-PIN attempts — persisted (not just in memory) so
  /// restarting the app doesn't reset a lockout a kid could otherwise use
  /// to get unlimited guesses.
  int getPinFailCount() => _prefs.getInt(AppConstants.keyPinFailCount) ?? 0;
  Future<void> setPinFailCount(int count) =>
      _prefs.setInt(AppConstants.keyPinFailCount, count);

  DateTime? getPinLockedUntil() {
    final raw = _prefs.getString(AppConstants.keyPinLockedUntil);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setPinLockedUntil(DateTime? time) => time == null
      ? _prefs.remove(AppConstants.keyPinLockedUntil)
      : _prefs.setString(
          AppConstants.keyPinLockedUntil,
          time.toIso8601String(),
        );

  bool getFavoritesDbReconciled() =>
      _prefs.getBool(AppConstants.keyFavoritesDbReconciled) ?? false;
  Future<void> setFavoritesDbReconciled(bool value) =>
      _prefs.setBool(AppConstants.keyFavoritesDbReconciled, value);

  /// A restricted viewer's shown-groups allowlist — see
  /// [AppConstants.keyShownGroups]'s doc comment. (Per playlist, per viewer.)
  Set<String> getShownGroups(String playlistId) =>
      (_prefs.getStringList(_vkp(AppConstants.keyShownGroups, playlistId)) ??
              [])
          .toSet();
  Future<void> setShownGroups(String playlistId, Set<String> groups) =>
      _prefs.setStringList(
        _vkp(AppConstants.keyShownGroups, playlistId),
        groups.toList(),
      );

  /// [getShownGroups] of any viewer, active or not (Vesper AI edits a kids
  /// profile from a parent's).
  Set<String> getShownGroupsFor(String viewerId, String playlistId) =>
      (_prefs.getStringList(
                _vk(
                  '${AppConstants.keyShownGroups}_$playlistId',
                  viewerId: viewerId,
                ),
              ) ??
              [])
          .toSet();
  Future<void> setShownGroupsFor(
    String viewerId,
    String playlistId,
    Set<String> groups,
  ) =>
      _prefs.setStringList(
        _vk('${AppConstants.keyShownGroups}_$playlistId', viewerId: viewerId),
        groups.toList(),
      );

  /// Removes every one of [viewerId]'s own keys — favorites, hidden/shown/
  /// favorited groups and hidden channels for every playlist, positions/
  /// durations, recent searches, and its last-channel id — in one sweep,
  /// since every per-viewer key (see [_vk]/[_vkp]) ends with the same
  /// `__vp_<id>` suffix regardless of which feature or playlist it belongs
  /// to. Refuses [AppConstants.mainViewerId] outright: that id's data lives
  /// under the bare, unsuffixed keys every pre-profiles install already
  /// depends on, which this must never touch. The per-viewer
  /// recently-played cache *file* is a separate concern, deleted by
  /// whoever owns that file (`PlaybackService`), not here.
  Future<void> deleteViewerData(String viewerId) async {
    if (viewerId == AppConstants.mainViewerId) return;
    final suffix = '${AppConstants.viewerKeySuffix}$viewerId';
    final keys = _prefs.getKeys().where((k) => k.endsWith(suffix)).toList();
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }
}

extension _Let<T> on T {
  /// Runs [f] on this (a cascade: `map..let(f)`).
  void let(void Function(T) f) => f(this);
}
