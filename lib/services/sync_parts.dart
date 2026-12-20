// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import '../utils/app_store.dart';
import '../utils/constants.dart';
import 'profile_keys.dart';

/// The parts a device can leave out of sync ("What this device syncs").
/// A part that is off on a device = that device keeps its own copy: it never
/// uploads those keys, never writes other devices' changes to them, and
/// never makes another device delete them (SyncEngine.skipKey).
///
/// The ids are saved (the device entries sync): never rename them.
enum SyncPart {
  playlists('playlists'),
  favourites('favourites'),
  history('history'),
  appearance('appearance'),
  playback('playback'),
  mediaHub('media_hub'),
  sports('sports'),
  music('music');

  const SyncPart(this.id);
  final String id;

  static SyncPart? byId(String id) {
    for (final p in values) {
      if (p.id == id) return p;
    }
    return null;
  }
}

/// Keys that always sync, whatever a device turns off: the household's
/// profiles, the parental PIN, sync's own keys and the device choices
/// themselves (prefixes: per-viewer forms included).
const List<String> _alwaysSynced = [
  AppConstants.keyViewerProfiles,
  AppConstants.keyParentalPin,
  AppConstants.keyPinFailCount,
  AppConstants.keyPinLockedUntil,
  AppConstants.keySyncHome,
  AppConstants.keySyncDevicePrefix,
  AppConstants.keySyncMothership,
  // Which profiles have their own sync (profile_sync.dart).
  AppConstants.keySyncProfileSyncs,
];

/// Key prefixes of every part but [SyncPart.appearance]: a key none of them
/// matches is Appearance, so a new key is never silently left out of sync.
/// The longest matching prefix wins (`vesper_archive_history` is Watch
/// history, the rest of `vesper_archive_` Media Hub). Prefixes match the
/// per-viewer (`__vp_<id>`) and per-playlist (`_<playlistId>`) forms too.
const Map<String, SyncPart> _partPrefixes = {
  // ---- Playlists & guide
  AppConstants.keyPlaylists: SyncPart.playlists,
  AppConstants.keyPlaylistEnabled: SyncPart.playlists,
  AppConstants.keyPlaylistsOff: SyncPart.playlists,
  AppConstants.keyPlaylistEdits: SyncPart.playlists,
  AppConstants.keyMigratedToMultiPlaylist: SyncPart.playlists,
  AppConstants.keyM3uUrl: SyncPart.playlists,
  AppConstants.keyEpgUrl: SyncPart.playlists,
  AppConstants.keyEpgCache: SyncPart.playlists,
  AppConstants.keyEpgLastUpdated: SyncPart.playlists,
  AppConstants.keyEpgRunsOut: SyncPart.playlists,
  AppConstants.keyEpgIdOverrides: SyncPart.playlists,
  AppConstants.keyChannelLinks: SyncPart.playlists,
  AppConstants.keyAutoPairedChannelLinks: SyncPart.playlists,
  AppConstants.keyAutoPairedEpgOverrides: SyncPart.playlists,
  AppConstants.keyFreeGuideLinks: SyncPart.playlists,
  AppConstants.keyGuideShifts: SyncPart.playlists,
  AppConstants.keyRefreshInterval: SyncPart.playlists,
  AppConstants.keyRefreshHourly: SyncPart.playlists,
  AppConstants.keySyncFrequencyDays: SyncPart.playlists,
  AppConstants.keyContentUpdates: SyncPart.playlists,
  AppConstants.keyContentUpdatesNextDue: SyncPart.playlists,
  AppConstants.keyContentUpdateTime: SyncPart.playlists,
  AppConstants.keyPlaylistMode: SyncPart.playlists,
  AppConstants.keyXtreamServer: SyncPart.playlists,
  AppConstants.keyXtreamUsername: SyncPart.playlists,
  AppConstants.keyXtreamPassword: SyncPart.playlists,
  AppConstants.keyDispatcharr: SyncPart.playlists,
  AppConstants.keyDispatcharrSources: SyncPart.playlists,
  AppConstants.keyTuliprox: SyncPart.playlists,
  AppConstants.keyTuliproxFound: SyncPart.playlists,
  AppConstants.keyProviderExpiryNoticeDay: SyncPart.playlists,
  AppConstants.keyMergePlaylists: SyncPart.playlists,
  AppConstants.keyCatchupTsPlaylists: SyncPart.playlists,
  AppConstants.keyFavoritesDbReconciled: SyncPart.playlists,
  // ---- Favourites & groups
  AppConstants.keyFavorites: SyncPart.favourites,
  AppConstants.keyFavoriteSeries: SyncPart.favourites,
  AppConstants.keyFavoritedGroups: SyncPart.favourites,
  AppConstants.keyFavoriteLiveOrder: SyncPart.favourites,
  AppConstants.keyFavoriteLiveSort: SyncPart.favourites,
  AppConstants.keyMixFavoritePlaylists: SyncPart.favourites,
  AppConstants.keyMixGroupPlaylists: SyncPart.favourites,
  AppConstants.keyMixedGroupOrder: SyncPart.favourites,
  AppConstants.keyHiddenGroups: SyncPart.favourites,
  AppConstants.keyShownGroups: SyncPart.favourites,
  AppConstants.keyHiddenChannels: SyncPart.favourites,
  AppConstants.keyHiddenPlaylistGroups: SyncPart.favourites,
  AppConstants.keyGroupLocks: SyncPart.favourites,
  AppConstants.keyGroupColors: SyncPart.favourites,
  AppConstants.keyGroupOrder: SyncPart.favourites,
  AppConstants.keyChannelOrder: SyncPart.favourites,
  AppConstants.keyMyGroups: SyncPart.favourites,
  AppConstants.keyMyVodGroups: SyncPart.favourites,
  // The identities of the saved channel ids above: they travel with them.
  AppConstants.keySavedLiveKeys: SyncPart.favourites,
  AppConstants.keySavedLineKeys: SyncPart.favourites,
  // ---- Watch history
  AppConstants.keyLastChannelId: SyncPart.history,
  AppConstants.keyLastPositionPrefix: SyncPart.history,
  AppConstants.keyLastDurationPrefix: SyncPart.history,
  kSyncFilePrefix: SyncPart.history,
  AppConstants.keyArchiveHistory: SyncPart.history,
  AppConstants.keyVesperWatchList: SyncPart.history,
  AppConstants.keyRecentSearches: SyncPart.history,
  AppConstants.keyArchiveRecentSearches: SyncPart.history,
  AppConstants.keyEpisodeAlerts: SyncPart.history,
  // ---- Playback
  AppConstants.keyPreferredAudioLanguage: SyncPart.playback,
  AppConstants.keyPreferredSubtitleLanguage: SyncPart.playback,
  AppConstants.keyAudioTrackChoices: SyncPart.playback,
  AppConstants.keySeriesSubtitles: SyncPart.playback,
  AppConstants.keyOnlineSubtitleLangs: SyncPart.playback,
  AppConstants.keyAudioPassthrough: SyncPart.playback,
  AppConstants.keyTitleLinkOpens: SyncPart.playback,
  AppConstants.keyAudioDelayMs: SyncPart.playback,
  AppConstants.keyLiveBufferMs: SyncPart.playback,
  AppConstants.keySkipSeconds: SyncPart.playback,
  AppConstants.keySkipSegments: SyncPart.playback,
  AppConstants.keyUpNextMode: SyncPart.playback,
  AppConstants.keyCatchupKeepPlaying: SyncPart.playback,
  AppConstants.keyCopyFallback: SyncPart.playback,
  AppConstants.keyCrossPlaylistFallback: SyncPart.playback,
  AppConstants.keyExternalPlayerMode: SyncPart.playback,
  AppConstants.keyExternalPlayerApp: SyncPart.playback,
  AppConstants.keyExternalPlayerAway: SyncPart.playback,
  AppConstants.keyExternalPlayerAppLabel: SyncPart.playback,
  AppConstants.keyExternalPlayerVlcTold: SyncPart.playback,
  AppConstants.keyMultiviewHideTips: SyncPart.playback,
  AppConstants.keyMultiviewFrameSaver: SyncPart.playback,
  AppConstants.keyMultiviewQuad: SyncPart.playback,
  AppConstants.keyMultiviewMain: SyncPart.playback,
  AppConstants.keyMultiviewPip: SyncPart.playback,
  AppConstants.keyMultiviewNine: SyncPart.playback,
  AppConstants.keyMultiviewNineTipHidden: SyncPart.playback,
  AppConstants.keyMultiviewPresets: SyncPart.playback,
  AppConstants.keyResumeLastChannelAtStartup: SyncPart.playback,
  AppConstants.keyResumeLastChannelInGuide: SyncPart.playback,
  AppConstants.keyShowResumePill: SyncPart.playback,
  AppConstants.keyHideVideoOnSports: SyncPart.playback,
  AppConstants.keyKeepLiveOnPages: SyncPart.playback,
  AppConstants.keyCompatVideo: SyncPart.playback,
  AppConstants.keyVideoMediaOverlay: SyncPart.playback,
  AppConstants.keyNativeVideoSurface: SyncPart.playback,
  AppConstants.keyUiTexture: SyncPart.playback,
  AppConstants.keyMatchFrameRate: SyncPart.playback,
  AppConstants.keyMatch5060Only: SyncPart.playback,
  AppConstants.keyMatchResolution: SyncPart.playback,
  AppConstants.keyDataPool: SyncPart.playback,
  AppConstants.keyReal4kChannels: SyncPart.playback,
  AppConstants.keyDesktopVolume: SyncPart.playback,
  AppConstants.keyDesktopMuted: SyncPart.playback,
  AppConstants.keyFastStartup: SyncPart.playback,
  AppConstants.keyAskBeforeExit: SyncPart.playback,
  AppConstants.keyAutoStart: SyncPart.playback,
  // ---- Media Hub
  'vesper_archive_': SyncPart.mediaHub,
  'vesper_hub_': SyncPart.mediaHub,
  AppConstants.keyAddons: SyncPart.mediaHub,
  AppConstants.keyTmdbApiKey: SyncPart.mediaHub,
  // App Store builds hold no debrid words (tools/appstore/check_binary.py):
  // a false collection-if leaves these entries out of the constant.
  if (!kAppStoreBinary) AppConstants.keyRealDebridToken: SyncPart.mediaHub,
  if (!kAppStoreBinary) AppConstants.keyTorBoxKey: SyncPart.mediaHub,
  AppConstants.keyStreamBadgesUrl: SyncPart.mediaHub,
  AppConstants.keyStreamBadgesFetched: SyncPart.mediaHub,
  AppConstants.keyStreamBadgesOn: SyncPart.mediaHub,
  // ---- Sports Trak
  'vesper_sports_': SyncPart.sports,
  AppConstants.keyGoalsAlert: SyncPart.sports,
  AppConstants.keyGoalAlertDelay: SyncPart.sports,
  AppConstants.keyLeagueGoalAlerts: SyncPart.sports,
  // ---- V-Musik
  'vesper_music_': SyncPart.music,
};

/// Recently played files' sync keys (`file:<cache name>`, cloud_sync_service).
const kSyncFilePrefix = 'file:';

/// Prefixes sorted longest first, built once.
final List<MapEntry<String, SyncPart>> _byLength = _partPrefixes.entries
    .toList()
  ..sort((a, b) => b.key.length.compareTo(a.key.length));

/// The part [key] belongs to; null = always synced ([_alwaysSynced]).
SyncPart? syncPartOf(String key) {
  for (final p in _alwaysSynced) {
    if (key.startsWith(p)) return null;
  }
  for (final e in _byLength) {
    if (key.startsWith(e.key)) return e.value;
  }
  return SyncPart.appearance;
}

/// [syncSkipFor] with the parts kept for one profile's settings too
/// ([offFor], a profile's Devices page): a profile setting
/// ([profileKeyOwner]) is skipped when its part is off for the whole device
/// or for its profile. [viewer]: a profile's own sync, whose keys all belong
/// to it (named as Main's). Null when nothing is off.
bool Function(String key)? syncSkipForDevice(
    Set<SyncPart> off, Map<String, Set<SyncPart>> offFor,
    {String? viewer}) {
  final per = {
    for (final e in offFor.entries)
      if (e.value.isNotEmpty) e.key: Set<SyncPart>.of(e.value)
  };
  if (viewer != null) {
    return syncSkipFor({...off, ...?per[viewer]});
  }
  if (per.isEmpty) return syncSkipFor(off);
  final parts = Set<SyncPart>.of(off);
  return (key) {
    final part = syncPartOf(key);
    if (part == null) return false;
    if (parts.contains(part)) return true;
    final owner = profileKeyOwner(key);
    return owner != null && (per[owner]?.contains(part) ?? false);
  };
}

/// The keys a device with [off] parts passes through (SyncEngine.skipKey);
/// null when nothing is off.
bool Function(String key)? syncSkipFor(Set<SyncPart> off) {
  if (off.isEmpty) return null;
  final parts = Set<SyncPart>.of(off);
  return (key) {
    final part = syncPartOf(key);
    return part != null && parts.contains(part);
  };
}
