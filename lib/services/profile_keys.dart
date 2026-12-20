// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

/// Which saved settings belong to a viewer profile (profile-first sync,
/// C:/Users/aarse/sync-choice-plan/PROFILE-FIRST.md, step 2). A profile's
/// setting is saved as `base` for Main and `base__vp_<id>` for any other
/// profile (`StorageService._vk`), so Main's settings are bare keys: this list
/// tells them apart from the household's and the device's. Every base that
/// goes through `_vk` / `_vkp` is listed; test/profile_keys_test.dart fails
/// when a new one is missing (add it here, exact or as a prefix).
library;

import '../utils/constants.dart';

/// Profile settings saved under one key.
const Set<String> profileKeyNames = {
  // Profile-first sync step 8: stored with an explicit viewer id
  // (StorageService.getProfilePin / getProfileGuardians), not through _vk.
  AppConstants.keyProfilePin,
  AppConstants.keyProfileGuardians,
  AppConstants.keyFavoriteSeries,
  AppConstants.keyFavorites,
  AppConstants.keyGuideViewMode,
  AppConstants.keyLastChannelId,
  AppConstants.keyMyGroups,
  AppConstants.keyMyVodGroups,
  AppConstants.keyPaletteId,
  AppConstants.keyRecentSearches,
  AppConstants.keyWhatsNewBuiltFor,
  AppConstants.keyWhatsNewSeriesIds,
  AppConstants.keyWhatsNewTmdbLastRefreshed,
  AppConstants.keyWhatsNewVodIds,
  AppConstants.keyAiEditorUndo,
  'vesper_archive_auto_largest',
  'vesper_archive_collections',
  'vesper_archive_detail_rows',
  AppConstants.keyArchiveFavorites,
  AppConstants.keyArchiveHistory,
  'vesper_archive_identities',
  'vesper_archive_playback',
  'vesper_archive_plex_client',
  AppConstants.keyArchiveRecentSearches,
  'vesper_archive_rows',
  'vesper_archive_silo_client',
  AppConstants.keyArchiveSourcePrefs,
  'vesper_archive_whats_new',
  AppConstants.keyAudioTrackChoices,
  AppConstants.keyPreferredAudioLanguage,
  AppConstants.keyCatchupPlaces,
  AppConstants.keyColumnLines,
  AppConstants.keyCompactUi,
  AppConstants.keyEpisodeAlerts,
  AppConstants.keyFavoriteLiveOrder,
  AppConstants.keyFavoriteLiveSort,
  AppConstants.keyFocusStyle,
  AppConstants.keyFrostTheme,
  AppConstants.keyDeepBlue,
  AppConstants.keyDeepBlueBefore,
  AppConstants.keyFrostedTabBar,
  AppConstants.keyGameReminders,
  AppConstants.keyGoalAlertDelay,
  'vesper_goal_phone_checkpoint',
  AppConstants.keyGoalsAlert,
  AppConstants.keyGuideChannelNumbers,
  AppConstants.keyGuideCompact,
  AppConstants.keyGuideExpanded,
  AppConstants.keyGuideFocusPreview,
  AppConstants.keyGuideFullVideo,
  AppConstants.keyGuideLogosOnly,
  AppConstants.keyGuideNameWidth,
  AppConstants.keyGuideRowDetails,
  AppConstants.keyGuideTextColor,
  AppConstants.keyGuideTransparency,
  AppConstants.keyGuideTwoLineNames,
  AppConstants.keyHideArchive,
  AppConstants.keyHideBrowseHistory,
  AppConstants.keyHideHistoryGroup,
  AppConstants.keyHideHome,
  AppConstants.keyHideLiveTv,
  AppConstants.keyHideMovies,
  AppConstants.keyHideMoviesShows,
  AppConstants.keyHideMultiview,
  AppConstants.keyHideMusic,
  AppConstants.keyHideProfiles,
  AppConstants.keyHideRecordings,
  AppConstants.keyHideShows,
  AppConstants.keyHideSportsTrak,
  AppConstants.keyHideWhatsNew,
  AppConstants.keyHomeCategories,
  AppConstants.keyHomeContinueApart,
  AppConstants.keyHomeMiniPlayer,
  AppConstants.keyHomeRows,
  AppConstants.keyHomeWhatsNew,
  AppConstants.keyHubHiddenRows,
  'vesper_hub_iptv_sources',
  AppConstants.keyHubWhatsNew,
  AppConstants.keyKeepLiveOnPages,
  AppConstants.keyLeagueGoalAlerts,
  AppConstants.keyMainTabs,
  AppConstants.keyMatchScoreAlerts,
  AppConstants.keyMinimalist,
  AppConstants.keyMinimalistBefore,
  AppConstants.keyMixGroupPlaylists,
  AppConstants.keyMixedGroupOrder,
  AppConstants.keyMultiviewPresets,
  AppConstants.keyMusicHistory,
  AppConstants.keyMusicLibrary,
  AppConstants.keyMusicLook,
  AppConstants.keyMusicQueue,
  AppConstants.keyMusicSettings,
  AppConstants.keyNewsPrefs,
  AppConstants.keyNextEpisodes,
  AppConstants.keyNowPlayingTagColor,
  AppConstants.keyOledBeforeFrost,
  AppConstants.keyOledBlack,
  AppConstants.keyOnDemandDefault,
  'vesper_phone_game_reminders',
  'vesper_phone_goal_alerts',
  AppConstants.keyPlayedAt,
  AppConstants.keyPlayerArrows,
  AppConstants.keyPlayerBarTransparency,
  AppConstants.keyPlayerMenuTransparency,
  AppConstants.keyPlayerOptionsOrder,
  AppConstants.keyPlayerOptionsTransparency,
  AppConstants.keyPlaylistsOff,
  AppConstants.keyPosterLook,
  AppConstants.keyProgrammeArt,
  AppConstants.keyProgrammeReminders,
  AppConstants.keyProviderChannelNumbers,
  AppConstants.keyRefinedFinish,
  AppConstants.keyRemoteButtons,
  AppConstants.keySavedLineKeys,
  AppConstants.keySavedLiveKeys,
  AppConstants.keySearchSorts,
  AppConstants.keySearchViews,
  AppConstants.keySeriesSubtitles,
  AppConstants.keyShowFavouritesTab,
  AppConstants.keyShowNewsTab,
  // Search in hidden groups (2026-12-17, per viewer).
  'vesper_search_hidden_groups',
  AppConstants.keySportsAddedLeagues,
  AppConstants.keySportsAutoPlay,
  AppConstants.keySportsByLeague,
  AppConstants.keySportsCardSize,
  AppConstants.keySportsChannelLists,
  AppConstants.keySportsChannelPicks,
  AppConstants.keySportsFavoriteLeague,
  AppConstants.keySportsFollowedTeams,
  'vesper_sports_hidden_groups',
  AppConstants.keySportsHideEmptyLeagues,
  AppConstants.keySportsHideRedZone,
  AppConstants.keySportsHideScores,
  AppConstants.keySportsLayout,
  AppConstants.keySportsLeagues,
  AppConstants.keySportsMode,
  AppConstants.keySportsOpenFavourite,
  'vesper_sports_prefer_quality',
  AppConstants.keySportsPreferredCountries,
  AppConstants.keySportsPreferredPlaylist,
  AppConstants.keySportsShowOdds,
  AppConstants.keySportsTeamRows,
  AppConstants.keySubtitleDelays,
  AppConstants.keyPreferredSubtitleLanguage,
  AppConstants.keyTabOrder,
  AppConstants.keyColumnTabOrder,
  AppConstants.keyTitleLinkOpens,
  AppConstants.keyTraktPausedHidden,
  AppConstants.keyUiSize,
  AppConstants.keyWallpaperOnProfiles,
  AppConstants.keyVesperWatchList,
  AppConstants.keyWideCards,
};

/// Profile settings saved as a family: the base, then an id (a playlist,
/// a title, a section).
const Set<String> profileKeyPrefixes = {
  '${AppConstants.keyChannelOrder}_',
  '${AppConstants.keyFavoritedGroups}_',
  '${AppConstants.keyGroupOrder}_',
  '${AppConstants.keyHiddenChannels}_',
  '${AppConstants.keyHiddenGroups}_',
  AppConstants.keyLastDurationPrefix,
  AppConstants.keyLastPositionPrefix,
  '${AppConstants.keyPlaylistEdits}_',
  '${AppConstants.keyShownGroups}_',
  'vesper_archive_resume_source_',
  '${AppConstants.keyGroupColors}_',
  '${AppConstants.keyHiddenPlaylistGroups}_',
  '${AppConstants.keySavedLiveGen}_',
  '${AppConstants.keyTabSearchGrid}_',
};

/// The profile [key] belongs to: the id after the viewer suffix, Main for a
/// bare key on the lists, or null (the household's or the device's).
String? profileKeyOwner(String key) {
  final at = key.lastIndexOf(AppConstants.viewerKeySuffix);
  if (at >= 0) {
    final base = key.substring(0, at);
    final id = key.substring(at + AppConstants.viewerKeySuffix.length);
    return id.isNotEmpty && isProfileKeyBase(base) ? id : null;
  }
  return isProfileKeyBase(key) ? AppConstants.mainViewerId : null;
}

/// Whether [base] (a key without its viewer suffix) is a profile setting.
bool isProfileKeyBase(String base) =>
    profileKeyNames.contains(base) || profileKeyPrefixes.any(base.startsWith);

/// [key] as every profile shares it: without the viewer suffix (Main's form).
String canonicalProfileKey(String key) {
  final at = key.lastIndexOf(AppConstants.viewerKeySuffix);
  return at < 0 ? key : key.substring(0, at);
}

/// [canonical] saved for [viewerId] on this device (`StorageService._vk`).
String localProfileKey(String canonical, String viewerId) =>
    viewerId == AppConstants.mainViewerId
        ? canonical
        : '$canonical${AppConstants.viewerKeySuffix}$viewerId';
