import 'package:flutter/material.dart';

import '../models/cyberpunk_palette.dart';

/// App-wide constants: display strings, theme seed, and the SharedPreferences
/// keys used by [StorageService]. Centralized here so key names never drift
/// between the services that read and write them.
class AppConstants {
  static const String keyAutoTrailers = 'vesper_auto_trailers';
  static const String keyCardTrailers = 'vesper_card_trailers';

  static const String appName = 'B2B VESPER TV';

  /// The Sports tab's name (owner, 2026-10-17). A brand: not translated.
  static const String sportsTabName = 'Sports Trak';
  static const Color seedColor = Colors.deepPurple;

  /// Screen width above which "auto" layout mode switches to the TV UI.
  /// Real TVs/boxes routinely report >=1200 logical px in landscape;
  /// phones and even large tablets stay below it. Also used to decide
  /// whether the fullscreen player should touch orientation at all — see
  /// PlayerScreen's doc comment on why forcing portrait on a TV-sized
  /// screen is actively harmful, not just pointless.
  static const double tvLayoutWidthThreshold = 1200;

  /// Fresh-install default for [AppPreferences.layoutMode] — a user can
  /// always override it in Settings > Theme regardless. Baked in at build
  /// time (`--dart-define=DEFAULT_LAYOUT_MODE=tv`) rather than a runtime
  /// check, so the universal APK (built for TV boxes/Firesticks, where
  /// "auto" detection isn't reliable on non-certified hardware) can default
  /// straight to the TV layout, while the phone/arm64 build keeps "auto".
  static const String defaultLayoutMode = String.fromEnvironment(
    'DEFAULT_LAYOUT_MODE',
    defaultValue: 'auto',
  );

  /// Fresh-install default for [AppPreferences.guideViewMode] — 'live'
  /// (the original single-channel now/next view) or 'timeline' (the
  /// cable-guide grid). Always overridable in Settings > Theme.
  static const String defaultGuideViewMode = 'timeline';

  // SharedPreferences keys.
  //
  // keyM3uUrl/keyEpgUrl/keyXtreamServer.../keyPlaylistMode/
  // keyPlaylistEnabled/the global keyHiddenGroups/keyFavoritedGroups/
  // keySyncFrequencyDays/keyLastFullSyncAt below are LEGACY —
  // pre-multi-playlist, single global scalars. Nothing writes them
  // anymore; they're read exactly once, by
  // PlaylistManager._migrateLegacySinglePlaylist, to build the one
  // PlaylistProfile an upgrading install starts with. Kept (not deleted)
  // as a cheap fallback during early rollout of that migration.
  static const String keyM3uUrl = 'nox_m3u_url';
  static const String keyEpgUrl = 'nox_epg_url';
  static const String keyRefreshInterval = 'nox_refresh_interval_minutes';
  // Every hour picked since 2026-12-03: a pre-database install's stored 60
  // (the old 15-120 min choices) stays the default without it.
  static const String keyRefreshHourly = 'vesper_refresh_hourly';
  static const String keyTmdbApiKey = 'nox_tmdb_api_key';
  // Media Hub custom poster URL pattern (ArchivePosters), device-only.
  static const String keyArchivePosterPattern = 'vesper_archive_poster_pattern';
  // Media Hub stream badge pack (StreamBadges): its address + last download
  // (ms since epoch), device-only; the pack itself is a file.
  /// Settings > Playlists & sources > Dispatcharr (`DispatcharrLogin`).
  static const String keyDispatcharr = 'vesper_dispatcharr';
  static const String keyDispatcharrSources = 'vesper_dispatcharr_sources';
  static const String keyTuliprox = 'vesper_tuliprox';
  static const String keyTuliproxFound = 'vesper_tuliprox_found';
  static const String keyProviderExpiryNoticeDay =
      'vesper_provider_expiry_notice_day';
  static const String keyStreamBadgesUrl = 'vesper_stream_badges_url';

  /// The viewer's own live styles (`MyLiveStyles`): a JSON list of sources
  /// (`{"url": link or null, "styles": [...]}`). One per household: synced,
  /// transferred and backed up like the group colours that name them.
  static const String keyMyLiveStyles = 'vesper_live_styles_mine';
  static const String keyStreamBadgesFetched = 'vesper_stream_badges_fetched';
  static const String keyStreamBadgesOn = 'vesper_stream_badges_on';
  // Stremio-style subtitle add-ons (AddonService), JSON list.
  static const String keyAddons = 'vesper_addons';
  // Archive tab sources (Stremio-schema catalogs + streams), JSON list.
  static const String keyArchiveSources = 'vesper_archive_sources';
  // Per viewer: this profile's own Enabled / Show under Other for each
  // Media Hub source, by manifest URL (absent = the shared source's value).
  static const String keyArchiveSourcePrefs = 'vesper_archive_source_prefs';
  static const String keyArchiveCinemetaCatalog =
      'vesper_archive_cinemeta_catalog';

  /// Extras: titles played (newest first, JSON) and recent searches per
  /// category (JSON `{movie: [...], series: [...]}`). Sent with "Include
  /// Extras tab data" like the sources.
  static const String keyArchiveHistory = 'vesper_archive_history';

  /// Media Hub favourites (newest first, same `{src, meta}` JSON entries as
  /// the history), both categories together.
  static const String keyArchiveFavorites = 'vesper_archive_favorites';
  static const String keyArchiveRecentSearches =
      'vesper_archive_recent_searches';
  // Online subtitle languages picked before, most recent first.
  static const String keyOnlineSubtitleLangs = 'vesper_online_sub_langs';
  // Subtitle choice per series (SubtitleTracks.rememberForSeries), JSON.
  static const String keySeriesSubtitles = 'vesper_series_subs';
  static const String keyPreferredAudioLanguage = 'vesper_audio_language';
  static const String keyPreferredSubtitleLanguage = 'vesper_subtitle_language';
  static const String keyAudioTrackChoices = 'vesper_audio_choices';
  static const String keyWhatsNewTmdbLastRefreshed =
      'nox_whats_new_tmdb_last_refreshed';

  /// The curated "What's New" selection itself — see
  /// `PlaylistManager.refreshWhatsNewTmdbIfDue`'s doc comment for why
  /// this exists as a separately-persisted, ordered id list rather than
  /// just re-deriving "newest" from the provider catalog on every read:
  /// the actual selection now comes from matching TMDB's own trending/
  /// popular titles against the catalog, which is too expensive (a TMDB
  /// fetch plus a DB search per candidate) to redo on every carousel
  /// render. `Channel.id`s and `XtreamSeries.id`s respectively, in
  /// display order.
  static const String keyWhatsNewVodIds = 'nox_whats_new_vod_ids';
  static const String keyWhatsNewSeriesIds = 'nox_whats_new_series_ids';
  static const String keyWhatsNewBuiltFor = 'nox_whats_new_built_for';
  static const String keyFavorites = 'nox_favorites';
  static const String keyFavoriteSeries = 'nox_favorite_series';
  static const String keyHiddenGroups = 'nox_hidden_groups';

  /// Groups / categories locked with the parental PIN, per playlist
  /// (`vesper_group_locks_<playlistId>`), for every profile (household,
  /// synced): `PlaylistSession.groupLocks`.
  static const String keyGroupLocks = 'vesper_group_locks';

  /// Playlist id -> its DNS (`PlaylistDns`: cloudflare / google; System
  /// isn't stored). This device only: a backup keeps it, sync doesn't.
  static const String keyPlaylistDns = 'vesper_playlist_dns';

  /// WireGuard tunnels imported on this device (`PlaylistWireGuard`: id,
  /// name, the wg-quick file) and playlist id -> tunnel id. Never synced,
  /// transferred or backed up: the files hold private keys (owner,
  /// 2026-12-04: "Import on each device").
  static const String keyWireGuardTunnels = 'vesper_wireguard_tunnels';
  static const String keyWireGuardPlaylists = 'vesper_wireguard_playlists';

  /// V-Musik settings > V-Musik server on this device (`MusicServer`): the
  /// switch, port, server id, each profile's password and the signed-in
  /// devices' tokens. Never synced, transferred or backed up: another
  /// device is another server (dev-notes/vmusik-server.md).
  static const String keyMusicServer = 'vesper_music_server';

  /// A restricted ("kid") viewer's *shown*-groups allowlist — the inverse
  /// of [keyHiddenGroups]'s blocklist. See `ViewerProfile.isRestricted`'s
  /// doc comment for why a restricted viewer needs the opposite default
  /// (a newly-added category should start hidden for them, not visible).
  /// Namespaced per playlist exactly like [keyHiddenGroups].
  static const String keyShownGroups = 'nox_shown_groups';

  /// Per-channel hide, scoped to live TV only — for duplicate feeds a
  /// provider lists within an otherwise-wanted group (e.g. the same
  /// channel in both HD and HEVC), where hiding the whole group isn't
  /// an option. Namespaced per playlist exactly like [keyHiddenGroups].
  static const String keyHiddenChannels = 'nox_hidden_channels';

  /// Playlist editor layer (`PlaylistEdits` JSON): renames, logos, rules,
  /// fallbacks, stream-test results. Per playlist and per viewer.
  static const String keyPlaylistEdits = 'nox_playlist_edits';

  /// Device-only: switch to another copy of a live channel when it fails.
  static const String keyCopyFallback = 'vesper_copy_fallback';

  /// Device-only, off: Settings > Playback > Live TV > Connection check
  /// (`ConnectionCheck`): a full provider account = the channel from
  /// another playlist.
  static const String keyConnectionCheck = 'vesper_connection_check';

  /// Device-only, off: Settings > Playback > Live TV > Free the connection
  /// when you leave (Android): a live channel left with Home lets go of its
  /// provider connection after 2 min (HVACMike). Off by default (owner,
  /// 2026-12-12): coming back then starts a new player instead of
  /// reloading the same one.
  static const String keyFreeConnectionAway = 'vesper_free_connection_away';

  /// Device-only (a transfer / backup keeps them, sync never), Android TV:
  /// Settings > Playback > Player > PiP window: its corner
  /// (topLeft / topRight / bottomLeft / bottomRight, bottomRight unless
  /// picked), size (small / medium / large, medium) and sound (off unless
  /// turned on: two apps would talk at once). TvPip.
  static const String keyPipCorner = 'vesper_pip_corner';
  static const String keyPipSize = 'vesper_pip_size';
  static const String keyPipSound = 'vesper_pip_sound';

  /// Device-only, TV boxes: Settings > Playback > Player > PiP window style
  /// (TvPipStyle's name: automatic / window / system, automatic unless
  /// picked).
  static const String keyPipStyle = 'vesper_pip_style';

  /// Device-only (never transferred or synced; a backup keeps it), Android:
  /// Settings > Playback > Player > Open in the external player
  /// automatically + Player app (`ExternalPlayer`). The prefix of the three
  /// keys below.
  static const String keyExternalPlayer = 'vesper_external_player';

  /// `off` (default: only the streams the viewer picks), `live`, `vod` or
  /// `all`.
  static const String keyExternalPlayerMode = 'vesper_external_player_mode';

  /// The player app's package name; empty = Ask each time (chosen),
  /// missing = never set (works as Ask each time, no player tile).
  static const String keyExternalPlayerApp = 'vesper_external_player_app';

  /// Device-only (the [keyExternalPlayer] prefix): the play handed to the
  /// other app and not back yet (viewer, title, kind, start, app, when), so
  /// a VesperTV killed while it played still records it on its next start
  /// (`ExternalPlayer.takeColdReturn`).
  static const String keyExternalPlayerAway = 'vesper_external_player_away';

  /// Its name as Android showed it when picked (shown even once it's gone).
  static const String keyExternalPlayerAppLabel =
      'vesper_external_player_app_label';

  /// True once VesperTV said VLC needs its storage access to keep the place
  /// (VLC refused its playback service: `VlcProgressWatch`), shown once.
  static const String keyExternalPlayerVlcTold =
      'vesper_external_player_vlc_told';

  /// Device-only: a failing channel may switch to the same channel in
  /// another playlist (after its own copies). On unless turned off.
  static const String keyCrossPlaylistFallback =
      'vesper_cross_playlist_fallback';

  /// Device-only: "Combine playlists" — a channel already shown by a
  /// higher playlist is hidden in the lower ones (kept as a fallback).
  static const String keyMergePlaylists = 'vesper_merge_playlists';

  /// Device-only: live buffer in ms (0 = off, the 500 ms start). Live
  /// playback starts, and restarts after a stall, once this much is
  /// buffered, so short server dropouts don't show (BlckTV blips,
  /// LOG-5DRCGF: the stream stalled every 2-5 minutes).
  static const String keyLiveBufferMs = 'vesper_live_buffer_ms';

  /// Device-only, on by default: big movie files (40 Mbit/s+ average, 4K
  /// remuxes) download over up to 3 connections when one is slower than the
  /// file (ReadAhead in the vendored player; owner's Homatics, 2026-11-21);
  /// since 2026-11-29 any movie / episode once its download falls behind,
  /// when its source allows 2+ connections (VodStallLog.readAheadPlan).
  ///
  /// Since 1.0.76 only Media Hub titles (Faster downloads: Media Hub); a
  /// playlist's follow [keyReadAheadIptv].
  static const String keyReadAhead = 'vesper_read_ahead';

  /// Device-only like [keyReadAhead], OFF by default: Faster downloads:
  /// IPTV. Off = one connection for a provider's file, whatever the
  /// account's limit says (owner, 2026-12-13: "off by default for IPTV";
  /// most accounts allow one, and the provider cuts it when a second opens).
  static const String keyReadAheadIptv = 'vesper_iptv_read_ahead';

  /// Device-only (a backup keeps it), 30 by default: Live pause & rewind
  /// keeps this many minutes of a live channel on the device, 0 = off
  /// (vendored player's Timeshift, Android).
  static const String keyLiveRewindMinutes = 'vesper_live_rewind_min';

  /// Device-only (a backup keeps it): the lowest frame rate at which this
  /// Apple TV / iPhone dropped most 4K frames; 4K streams at that rate are
  /// drawn at 1080p (`AppleTvRenderSize`).
  static const String keyAppleTvRender1080 = 'vesper_atv_render_1080';

  /// Device-only (a backup keeps it): Settings > Playback > Video player on
  /// iPhone / iPad / Apple TV 18+: `auto` (AetherEngine, mpv when a stream
  /// won't open there), `aether` or `mpv` ([PlayerEngineChoice]).
  static const String keyPlayerEngine = 'vesper_player_engine';

  /// Seconds one tap of the skip buttons / the remote's Rewind and
  /// Fast-forward jumps (5, 10, 15, 30 or 60; 10 by default).
  static const String keySkipSeconds = 'vesper_skip_seconds';

  /// Device-only, off by default: the TV tab's "Recently added" group.
  static const String keyRecentChannelsGroup = 'vesper_recent_channels_group';

  /// Per playlist cache file: live rawId -> first time this device saw it
  /// (ms), for channels without the provider's own "added" date.
  static const String cacheFileLiveFirstSeen = 'live_first_seen';

  /// Manual EPG channel-id assignment (see `Channel.epgIdOverride`) —
  /// `Channel.rawId` -> the EPG feed's own `<channel id>`, JSON-encoded
  /// since a `Map`, unlike the `Set`s above, needs more than
  /// `getStringList`/`setStringList`. Namespaced per playlist exactly
  /// like [keyHiddenChannels].
  static const String keyEpgIdOverrides = 'nox_epg_id_overrides';

  /// Manual cross-playlist "same real-world channel" link (see
  /// `PlaylistManager.channelLinkFor`) — lets a live channel on one
  /// playlist name its equivalent on another, for manual failover when
  /// this playlist's own server (and its own backup servers) are down.
  /// One-to-one only: a channel links to at most one other channel, not
  /// a chain across three+ playlists. `Channel.rawId` -> the target
  /// channel's own (playlistId, rawId) — JSON-encoded for the same reason
  /// as [keyEpgIdOverrides]. Namespaced per playlist like every other key
  /// here.
  static const String keyChannelLinks = 'nox_channel_links';

  /// Which `Channel.rawId`s' current [keyChannelLinks]/[keyEpgIdOverrides]
  /// entry was set by "Auto-Pair Channels" rather than picked by hand —
  /// lets "Unpair Channels" undo exactly what auto-pairing did, and
  /// nothing a manual pick has since confirmed (requested directly:
  /// an opt-out for anyone who finds auto-pairing gets something wrong).
  /// A rawId is removed from here the moment its link/override is set
  /// through the ordinary manual picker, or cleared outright — either
  /// one means it's no longer "just an auto guess". Namespaced per
  /// playlist and per feature (two separate keys, `_links`/`_epg`
  /// suffixed) like everything else here.
  static const String keyAutoPairedChannelLinks = 'nox_auto_paired_links';
  static const String keyAutoPairedEpgOverrides = 'nox_auto_paired_epg';
  static const String keyFavoritedGroups = 'nox_favorited_groups';

  /// Hold OK on a live group > Colour… (owner, 2026-11-25: "a red contour
  /// and red lettering to my Sports group"): JSON `{group title: colour
  /// id}` (`GroupColor.presets`), per playlist and per viewer like the
  /// group star; the viewer's own groups under the scope
  /// `GroupColor.ownScope`. Transferred and synced.
  static const String keyGroupColors = 'vesper_group_colors';

  /// User-chosen group order (long-press a group → Move), per playlist and
  /// per viewer, one list per content type ('tv'/'vod'/'series'): the key
  /// gets a `_<type>` suffix before the usual playlist/viewer suffixes.
  static const String keyGroupOrder = 'nox_group_order';

  /// User-chosen live channel order inside a group (hold OK on a channel →
  /// Move Up / Down), per playlist and per viewer: one JSON map of group
  /// title → ordered `Channel.rawId`s.
  static const String keyChannelOrder = 'nox_channel_order';

  /// Live Favourites order across playlists, per viewer; composite channel ids.
  static const String keyFavoriteLiveOrder = 'vesper_favorite_live_order';
  static const String keyFavoriteLiveSort = 'vesper_favorite_live_sort';

  /// Per viewer: the identity of each saved live channel (Favourites, own
  /// groups), so it is found again when the provider changes its id. See
  /// `SavedLiveChannels`.
  static const String keySavedLiveKeys = 'vesper_saved_live_keys';

  /// Per viewer: the identity of each M3U line id (`ch_<n>`) that a channel
  /// order, a hidden channel or the editor layer names, so it follows its
  /// channel when the provider's lines move (`PlaylistManager
  /// ._checkSavedLive`). Apart from [keySavedLiveKeys], which builds before
  /// it prune to Favourites / own groups. Synced with what it describes.
  static const String keySavedLineKeys = 'vesper_saved_line_keys';

  /// Device-only, per playlist: how many times this device downloaded its
  /// live list. With [keySavedLiveGen] it tells a list this device just
  /// downloaded from a cache restore or a sync's re-check: only the first
  /// may move a saved line id (`PlaylistManager._checkSavedLive`).
  static const String keyLiveListGen = 'vesper_live_list_gen';

  /// Device-only, per playlist and viewer: the [keyLiveListGen] this
  /// viewer's saved channels were last checked on.
  static const String keySavedLiveGen = 'vesper_saved_live_gen';

  /// The viewer's own live groups, across every playlist (see
  /// `UserGroups` for the JSON). Per viewer, not per playlist.
  static const String keyMyGroups = 'nox_my_groups';

  /// The viewer's own Movies / TV Shows groups (`UserVodGroups`: an AI
  /// sorts titles into "Netflix", "Disney+"...). Per viewer, synced.
  static const String keyMyVodGroups = 'nox_my_vod_groups';

  /// The streaming-service sort running on this device (`StreamingSortJob`):
  /// where it is, so it carries on after a restart. Device-only.
  static const String keySortJob = 'vesper_sort_job_state';

  /// Playlists whose groups are hidden from one category's groups column
  /// and browse rows (groups column > Playlists > Right > Hide), per viewer;
  /// the key gets a `_<category>` suffix ('tv'/'vod'/'series'). Their
  /// channels stay in Search and Favourites and keep playing.
  static const String keyHiddenPlaylistGroups = 'vesper_hidden_playlist_groups';

  /// Playlists a viewer turned off (Settings > Playlists > Playlist enabled
  /// with 2+ profiles, or the playlist's Profiles row), per viewer: hidden
  /// everywhere for that viewer. `PlaylistProfile.enabled` stays the
  /// household switch (loaded / updated while any profile uses it).
  static const String keyPlaylistsOff = 'vesper_playlists_off';
  static const String keyRecentSearches = 'nox_recent_searches';

  /// Per viewer: global Search's Row / List view per category
  /// (`live`, `movies`, `shows`, `hub_movies`, `hub_shows` -> `row` / `list`).
  static const String keySearchViews = 'vesper_search_views';

  /// The JSON-encoded `List<PlaylistProfile>` — the whole multi-playlist
  /// list lives in one SharedPreferences string, same "small scalar" shape
  /// as everything else in this section (unlike the EPG cache, which is
  /// genuinely large and lives in a disk cache file instead — see
  /// cacheFileEpgPrograms below). Deliberately NOT a cache file: this has
  /// to survive `StorageService.clearCache()`, which wipes the whole
  /// OS-reclaimable cache directory on purpose.
  static const String keyPlaylists = 'nox_playlists';

  /// One-time guard so `PlaylistManager._migrateLegacySinglePlaylist` only
  /// ever runs once per install, even across many future launches.
  static const String keyMigratedToMultiPlaylist =
      'nox_migrated_multi_playlist';
  static const String keyEpgCache = 'nox_epg_cache';
  static const String keyEpgLastUpdated = 'nox_epg_last_updated';

  /// When the stored guide runs out (`GuideRunsOut`), device-only.
  static const String keyEpgRunsOut = 'vesper_epg_runs_out';
  static const String keyLastChannelId = 'nox_last_channel_id';
  static const String keyLastPositionPrefix = 'nox_last_position_';
  static const String keyLastDurationPrefix = 'nox_last_duration_';

  // --- Viewer profiles -----------------------------------------------------
  // See `ViewerProfile`'s doc comment for the feature this supports: several
  // viewers sharing one device/playlist set, each with their own favorites/
  // hidden-groups/watch-history. `mainViewerId`'s data lives under every
  // *existing* unsuffixed key above completely unchanged — an upgrading
  // install with no viewer profiles yet is simply "Main", reading exactly
  // what it already had, with no migration/data-movement step at all. Only
  // a second-or-later viewer's data gets the `__vp_<id>` suffix added by
  // `StorageService`'s viewer-scoping helpers.
  static const String mainViewerId = 'main';
  static const String keyViewerProfiles = 'nox_viewer_profiles';
  static const String keyActiveViewerId = 'nox_active_viewer';

  /// Device-only: the profiles this device doesn't offer (Settings > Profiles
  /// > Profiles on this device, cillfog's per-device sync request). The
  /// hidden ones, not the shown ones, so a profile made on another device
  /// shows here by default. Their data keeps syncing through this device.
  static const String keyProfilesHiddenHere =
      'vesper_sync_profiles_hidden_here';
  static const String keyParentalPin = 'nox_parental_pin';

  /// Minutes away after which a locked profile asks its PIN again (0 =
  /// every time the app is left). Device-only.
  static const String keyProfileRelock = 'vesper_profile_relock';
  static const String keyPinFailCount = 'nox_pin_fail_count';
  static const String keyPinLockedUntil = 'nox_pin_locked_until';

  /// One-time guard — see `PlaylistManager`'s favorites-reconciliation step
  /// in its `init()`, which only ever needs to run once per install.
  static const String keyFavoritesDbReconciled = 'nox_fav_db_reconciled';

  /// Suffix appended to a per-viewer-scoped key for every viewer except
  /// [mainViewerId] — see `StorageService._vk`.
  static const String viewerKeySuffix = '__vp_';

  /// LEGACY global scalar — when the last full catalog sync completed.
  /// Per-playlist now (`'${keyLastFullSyncAt}_$playlistId'`, read/written
  /// via `StorageService.getLastFullSyncAt(playlistId)`/
  /// `setLastFullSyncAt`); this bare key is only read once, during
  /// migration. See PlaylistManager.needsFullSync/runFullCatalogSync.
  static const String keyLastFullSyncAt = 'nox_last_full_sync_at';

  /// `_<playlistId>`: what a scheduled update of an M3U link last got wrong
  /// (`M3uRefusal`), device-only; and the entries of its saved list (the
  /// closed-app update leaves big lists to the launch).
  static const String keyM3uRefusal = 'nox_m3u_refusal';

  /// When an Xtream panel last said the account isn't active (expired,
  /// disabled), per playlist; this device only.
  static const String keyXtreamInactive = 'vesper_xtream_inactive';
  static const String keyM3uEntries = 'nox_m3u_entries';

  /// `_<playlistId>`: when Update Content's one-request list last failed on
  /// that playlist's server (`PlaylistSession._downloadList`). Device-only.
  static const String keyXtreamListFailed = 'vesper_xtream_list_failed';

  /// XtreamSwitch's last look at each M3U playlist's link (no Xtream login
  /// behind it, or the login refused): playlist id -> "<ms>|<link hash>".
  /// This device only; never the link itself (it holds the login).
  static const String keyXtreamSwitchChecked = 'vesper_xtream_switch_checked';

  /// LEGACY global scalar — "how often" for the above. Per-playlist now,
  /// as `PlaylistProfile.syncFrequencyDays`; this bare key is only read
  /// once, during migration. The default remains days for old profiles;
  /// the detail-panel choices below use hours (24 hours = one day).
  static const String keySyncFrequencyDays = 'nox_sync_frequency_days';
  static const int defaultSyncFrequencyDays = 3;
  static const List<int> syncFrequencyHoursOptions = [
    1,
    3,
    6,
    24,
    72,
    168,
    240,
    336,
  ];

  // LEGACY global scalars — one playlist's mode/login, superseded by
  // PlaylistProfile. Only read once, during migration.
  static const String keyPlaylistMode = 'nox_playlist_mode';
  static const String keyXtreamServer = 'nox_xtream_server';
  static const String keyXtreamUsername = 'nox_xtream_username';
  static const String keyXtreamPassword = 'nox_xtream_password';

  static const String keyShowClock = 'nox_show_clock';
  static const String keyPlayerClock = 'vesper_player_clock';
  static const String keyMultiviewHideTips = 'vesper_multiview_hide_tips';
  static const String keyMultiviewFrameSaver = 'vesper_multiview_frame_saver';
  static const String keyMultiviewQuad = 'vesper_multiview_quad';
  static const String keyMultiviewMain = 'vesper_multiview_main';

  /// Multiview's picture in picture layout (remembered like 1 + 3).
  static const String keyMultiviewPip = 'vesper_multiview_pip';

  /// Multiview's 9 screens (3x3) layout (remembered like 1 + 3).
  static const String keyMultiviewNine = 'vesper_multiview_nine';

  /// The 9 screens notice's "Don't show this again".
  static const String keyMultiviewNineTipHidden =
      'vesper_multiview_nine_tip_hidden';

  /// Multiview presets (per viewer, JSON: `MultiviewPresets.encode`).
  static const String keyMultiviewPresets = 'vesper_multiview_presets';
  static const String keyResumeLastChannelAtStartup =
      'vesper_resume_last_channel_at_startup';

  /// Startup alternative to the full-screen resume above: the last channel
  /// plays in the guide's preview box. At most one of the two is on.
  static const String keyResumeLastChannelInGuide =
      'vesper_resume_last_channel_in_guide';
  static const String keyShowResumePill = 'vesper_show_resume_pill';

  /// Where the resume reminder sits: 'middle' (default), 'right', 'left'.
  static const String keyResumePillPlace = 'vesper_resume_pill_place';

  /// Hides the Movies and TV Shows tabs (and their search results) — for
  /// people who get movies/shows elsewhere (debrid etc.).
  static const String keyHideMoviesShows = 'vesper_hide_movies_shows';
  // Split from keyHideMoviesShows (which now only seeds these two).
  static const String keyHideMovies = 'vesper_hide_movies';
  static const String keyHideShows = 'vesper_hide_shows';
  static const String keyHideLiveTv = 'vesper_hide_live_tv';
  static const String keyHideSportsTrak = 'vesper_hide_sports_trak';

  /// Settings > Sports Trak > Sports Trak off: every sports feature off on
  /// this device (tab, Sports Mode, Home games row, launcher live row, goal
  /// alerts, game reminders, the player's This game). Hiding only the tab
  /// ([keyHideSportsTrak]) keeps the rest (owner, 2026-11-24, issue #15).
  static const String keySportsOff = 'vesper_sports_off';
  static const String keyHideWhatsNew = 'vesper_hide_whats_new';
  static const String keyHideArchive = 'vesper_hide_archive';
  static const String keyHideRecordings = 'vesper_hide_recordings';

  /// V-Musik (per viewer): its tab hidden; the library (likes, playlists,
  /// saved albums / artists: synced); what was played and the queue
  /// (device-only, rewritten every song).
  static const String keyHideMusic = 'vesper_hide_music';
  static const String keyMusicLibrary = 'vesper_music_library';
  static const String keyMusicHistory = 'vesper_music_history';
  static const String keyMusicQueue = 'vesper_music_queue';
  static const String keyMusicSettings = 'vesper_music_settings';
  static const String keyMusicLook = 'vesper_music_look';

  /// V-Musik's sound (equalizer, saved presets, output device, audio
  /// quality; MusicSound): this device's, for every profile; never synced or
  /// transferred, kept by a backup (StorageService._transferOnlySkipPrefixes).
  static const String keyMusicSound = 'vesper_music_sound';
  static const String keyHideCatchupGroup = 'vesper_hide_catchup_group';
  // The TV tab's History group (per viewer, like the Tabs switches).
  static const String keyHideHistoryGroup = 'vesper_hide_history_group';
  // Movies and TV Shows' History row (per viewer, shown by default).
  static const String keyHideBrowseHistory = 'vesper_hide_browse_history';
  static const String keyHideMultiview = 'vesper_hide_multiview';
  static const String keyHideHome = 'vesper_hide_home';

  /// Settings > Appearance > Tabs > Favourites: the opt-in tab of favourite
  /// movies and shows (owner, 2026-12-05). Per viewer, off by default.
  static const String keyShowFavouritesTab = 'vesper_show_favourites_tab';
  // News (per viewer): the tab, and the country / region / outlets / topics /
  // Breaking news choices (lib/services/news/news_prefs.dart).
  static const String keyShowNewsTab = 'vesper_show_news_tab';
  static const String keyNewsPrefs = 'vesper_news';
  // News, this device only: the site's feed list and when it was fetched,
  // and the Breaking news stories already shown.
  static const String keyNewsBank = 'vesper_news_bank';
  static const String keyNewsBankAt = 'vesper_news_bank_at';
  static const String keyNewsBreakingSeen = 'vesper_news_breaking_seen';

  /// The On Demand tab's default choice (per viewer): 'movies', 'series'
  /// or 'favourites' (the Favourites tab). OK on On Demand opens it; hold OK
  /// on On Demand picks it (owner, 2026-12-08).
  static const String keyOnDemandDefault = 'vesper_on_demand_default';

  /// Settings > Playback > Movies & TV Shows > Titles opened from other
  /// apps (per viewer): 'ask', 'hub' or 'playlists' (TitleLinkOpens). Where
  /// a vespertv://title link (Vesper Home) opens when both Media Hub and
  /// the playlists have the title.
  static const String keyTitleLinkOpens = 'vesper_title_link_opens';

  /// The main tabs' order and which of them live in More (per viewer;
  /// owner, 2026-12-08: "Hold - move - left right ... so a user can
  /// reorganize the main tab/pill"): JSON `{"tabs": [ids], "more": [ids]}`
  /// (`AppPreferences.tabOrder` / `moreTabs`). Unset = the default order,
  /// Recordings in More.
  static const String keyTabOrder = 'vesper_tab_order';

  /// The left tabs column's own order (Main tabs = column; owner,
  /// 2026-12-10: the column is 1.0.75's, "Keep the reordering"): JSON list
  /// of `AppPreferences.columnTabIds`. Per viewer, apart from the pill's
  /// [keyTabOrder] (the column lists Movies / TV Shows as rows of their
  /// own). Unset = 1.0.75's order.
  static const String keyColumnTabOrder = 'vesper_tab_order_column';

  /// Settings > Appearance > Minimalist, and the settings it changed (as
  /// they were), put back when it's turned off. Per viewer, like the Tabs
  /// switches above (2026-11-25).
  static const String keyMinimalist = 'vesper_minimalist';
  static const String keyMinimalistBefore = 'vesper_minimalist_before';

  /// Favourites (TV, Movies, TV Shows) as one list across playlists,
  /// A-Z, instead of one block per playlist.
  static const String keyMixFavoritePlaylists = 'vesper_mix_favorite_playlists';

  /// Settings > Appearance > Live TV > Mix playlists in groups (per viewer,
  /// off): the TV tab's live groups as one list across playlists, ordered
  /// freely ([keyMixedGroupOrder]) instead of one run per playlist.
  static const String keyMixGroupPlaylists = 'vesper_mix_group_playlists';

  /// That mixed order (per viewer, synced): `<playlistId>::<group title>`
  /// entries; groups not in it follow in their playlist's place.
  static const String keyMixedGroupOrder = 'vesper_mixed_group_order';
  static const String keyShowGroupCounts = 'vesper_show_group_counts';

  /// Settings > Interface > Live TV (device-only, off by default): the TV
  /// tab's groups column stays open beside the channels after a group is
  /// picked; moving through the groups shows each one's channels without
  /// OK (a Windows keyboard user's request, 2026-11-14).
  static const String keyKeepGroupsOpen = 'vesper_keep_groups_open';
  static const String keyGroupsFollowFocus = 'vesper_groups_follow_focus';

  /// HD / FHD / 4K + frame rate pills on the guide's preview (on by default).
  static const String keyPreviewBadges = 'vesper_preview_badges';

  /// Full-screen player's side panel (Left): stays open after a channel is
  /// picked; switches channel as the highlight moves (both off by default).
  static const String keyPanelKeepOpen = 'vesper_panel_keep_open';
  static const String keyPanelZapOnMove = 'vesper_panel_zap_on_move';

  /// Settings > Backup & restore: weekly automatic backup on/off (off by
  /// default) and the last one's time (ms since epoch; never backed up).
  static const String keyAutoBackup = 'vesper_auto_backup';

  /// Days between automatic backups (7 when unset); device-only like the
  /// switch.
  static const String keyAutoBackupDays = 'vesper_auto_backup_days';

  /// iPhone / iPad / Apple TV, Settings > Backup & restore > Also save to
  /// iCloud: each backup also replaces this device's copy in iCloud (off by
  /// default; never synced, like the switch above).
  static const String keyBackupICloud = 'vesper_backup_icloud';

  /// Settings > General > Background video: hide the live picture (not
  /// the stream) while Sports Trak, Settings or Search is open — opt-in
  /// workaround for Fire TV sticks that keep drawing it on top.
  /// Device-only (not transferred). Key name predates Settings/Search.
  static const String keyHideVideoOnSports = 'vesper_hide_video_on_sports';
  static const String keyCompatVideo = 'vesper_compat_video';

  /// Last downloaded automatic per-device defaults list (DeviceDefaults).
  static const String keyDeviceDefaults = 'vesper_device_defaults';

  /// TheSportsDB boxing cards found by round number (SportsService
  /// `_cardRound`): a cache, never transferred or backed up.
  static const String keySportsDbRounds = 'vesper_sportsdb_rounds';

  /// Settings > Playback > Audio: HDMI passthrough on the main player
  /// (device-only; AppPreferences.audioPassthrough).
  static const String keyAudioPassthrough = 'vesper_audio_passthrough';

  /// Settings > Playback > Audio: audio delay / A/V sync in ms, positive =
  /// sound later (device-only; AppPreferences.audioDelayMs).
  static const String keyAudioDelayMs = 'vesper_audio_delay_ms';

  /// The player's Subtitle sync per title, JSON `{title key: ms}` (positive =
  /// subtitles later; `SubtitleDelay`, the last ~300 titles). Per viewer,
  /// device-only like the audio delay (not transferred or synced; a backup
  /// keeps it).
  static const String keySubtitleDelays = 'vesper_subtitle_delays';

  // --- Vesper AI (lib/services/vesper_ai/) --------------------------------

  /// Settings > Vesper AI > Your AI: which provider answers free-form
  /// requests ('anthropic', 'openai', 'gemini'; absent = built-in commands
  /// only), its model, the user's own key and (OpenAI-compatible) base URL.
  /// Part of the setup: transferred and synced like the TMDB key.
  static const String keyAiProvider = 'vesper_ai_provider';
  static const String keyAiModel = 'vesper_ai_model';
  static const String keyAiApiKey = 'vesper_ai_api_key';
  static const String keyAiBaseUrl = 'vesper_ai_base_url';

  /// Prefix of the Vesper AI keys that describe this device (remote voice
  /// button, its learned key, the AI-app link secret): never transferred,
  /// synced or backed up (StorageService._transferSkipPrefixes).
  static const String keyAiDevicePrefix = 'vesper_ai_dev_';
  static const String keyAiVoiceButton = 'vesper_ai_dev_voice_button';
  static const String keyAiLearnedKey = 'vesper_ai_dev_learned_key';
  static const String keyAiSpeakReplies = 'vesper_ai_dev_speak';
  static const String keyAiLinkSecret = 'vesper_ai_dev_link_secret';
  static const String keyAiLinkEnabled = 'vesper_ai_dev_link_on';
  static const String keyAiConfirmRemotePlay = 'vesper_ai_dev_confirm_play';
  static const String keyAiPhoneToken = 'vesper_ai_dev_phone_token';
  static const String keyAiShortcut = 'vesper_ai_dev_shortcut';

  /// Play on TV (services/play_on_tv/): this device's keys, never
  /// transferred, synced or backed up (StorageService._transferSkipPrefixes).
  static const String keyPlayOnTvPrefix = 'play_on_tv_dev_';

  /// The receiver switch (null = the device's default: on for TVs).
  static const String keyPlayOnTvOn = 'play_on_tv_dev_on';

  /// {"id", "seed"}: this device's Play on TV id and X25519 seed.
  static const String keyPlayOnTvIdentity = 'play_on_tv_dev_identity';

  /// The phones the viewer allowed on this TV (PlayOnTvAllowed list).
  static const String keyPlayOnTvAllowed = 'play_on_tv_dev_allowed';

  /// Vesper Remote (a phone): the TV it drove last (its Play on TV id).
  /// Device-only like every `play_on_tv_dev_` key.
  static const String keyRemoteTv = 'play_on_tv_dev_remote_tv';

  /// Setup through a phone: the setup QR's key while a setup runs
  /// (`{kid, key, at}`, 24 h at most; dev-notes/phone-setup.md).
  /// Device-only like every `play_on_tv_dev_` key.
  static const String keyPhoneSetup = 'play_on_tv_dev_setup';

  /// What AI apps / Vesper changed in the playlist editor, for undo
  /// (`AiEditLog`, per viewer). Device-only: the edits themselves sync.
  static const String keyAiEditorUndo = 'vesper_ai_dev_editor_undo';

  /// What AI apps changed in the TV guide links (EPG matching tool), for
  /// undo (`GuideLinkLog`). Device-wide like the links themselves.
  static const String keyAiGuideUndo = 'vesper_ai_dev_guide_undo';

  /// The viewer's watch list (per profile; Vesper / AI apps fill it).
  static const String keyVesperWatchList = 'vesper_watchlist';

  /// Settings > Playback > Background video: Shield green-flicker fix
  /// (device-only; AppPreferences.videoMediaOverlay).
  static const String keyVideoMediaOverlay = 'vesper_video_media_overlay';

  /// Advanced > Device fixes: Native video surface (beta, device-only;
  /// AppPreferences.nativeVideoSurface). MainActivity reads it as
  /// `flutter.vesper_native_video_surface` — keep the two in step, default
  /// included (unset = on for a TV box, off for a phone or tablet).
  static const String keyNativeVideoSurface = 'vesper_native_video_surface';

  /// Advanced > Device fixes > Draw the menus inside the app window: with the
  /// native video surface, Flutter draws into a TextureView (inside the app
  /// window) instead of its own SurfaceView layer. Read by MainActivity as
  /// `flutter.vesper_ui_texture`: keep the two in step. On by default since
  /// +789 (every box ran it until +745; the SurfaceView layer tore on the
  /// Homatics at 4K HDR).
  static const String keyUiTexture = 'vesper_ui_texture';

  /// Settings > Playback > Frame rate & resolution (device-only; DisplayMatch).
  static const String keyMatchFrameRate = 'vesper_match_frame_rate';
  static const String keyMatch5060Only = 'vesper_match_5060_only';
  static const String keyMatchResolution = 'vesper_match_resolution';

  /// Subtitle size picked in the player's Subtitles menu (device-only;
  /// AppPreferences.subtitleScale).
  static const String keyLiveGroupSort = 'vesper_live_group_sort';

  static const String keySubtitleScale = 'vesper_subtitle_scale';

  /// Subtitle background / colour / font (device-only like the size;
  /// `SubtitleStyle`): 'box' / 'faded' / 'outline' / 'shadow', 'white' /
  /// 'yellow' / 'aqua' / 'green', '' / 'serif' / 'mono'.
  static const String keySubtitleBackground = 'vesper_subtitle_background';
  static const String keySubtitleColour = 'vesper_subtitle_colour';
  static const String keySubtitleFont = 'vesper_subtitle_font';

  /// Settings > General > Startup > Open on (device-only;
  /// AppPreferences.startSection).
  static const String keyStartSection = 'vesper_start_section';

  /// V-Musik settings > App > Music only (device-only, never synced; a
  /// Transfer or backup takes it like Open on): VesperTV opens as V-Musik
  /// alone and skips its live TV / catalog / guide work (AppPreferences
  /// .musicOnly).
  static const String keyMusicOnly = 'vesper_music_only';

  /// V-Musik settings > V-Musik server > Keep running when VesperTV is
  /// closed (Windows, this PC only: never transferred or synced;
  /// DesktopTray).
  static const String keyMusicServerBackground =
      'vesper_music_server_background';

  /// Set while the start section opens, cleared 15 s later: still set at
  /// the next launch = it crashed there, so that launch opens on TV.
  static const String keyStartSectionPending = 'vesper_start_section_pending';

  /// Settings > General > Startup: Fast startup (opt-in, owner
  /// 2026-10-21) — the UI opens without waiting for Movies/TV Shows to
  /// pre-load. Device-only: the slow splash protects weak boxes (§10).
  static const String keyFastStartup = 'vesper_fast_startup';

  /// Settings > Profiles & startup > Ask before exiting: Back at the root
  /// asks "Exit VesperTV?" on Android too (Discord request, 2026-11-13: older
  /// viewers pressed Back once too often). Off by default.
  static const String keyAskBeforeExit = 'vesper_ask_before_exit';

  /// TV boxes (Android): VesperTV's own on-screen keyboard instead of the
  /// TV's (a Hisense Google TV's Gboard never got the remote, r/VesperTV
  /// 2026-12-10). This device only: never transferred, synced or backed up.
  static const String keyTvKeyboard = 'vesper_tv_keyboard';

  /// The offer of VesperTV's keyboard ([TvTextFieldGate]) was answered
  /// (Use, Keep, Back or no answer), or a keyboard was picked by hand in
  /// Settings: never offered again on this device. Device-only.
  static const String keyTvKeyboardAsked = 'vesper_tv_keyboard_asked';

  /// The first-setup walkthrough's progress (step, Back history, answers):
  /// a restart resumes there. Device-only, cleared when it ends.
  static const String keyWalkthrough = 'vesper_walkthrough';

  /// Settings > Interface > TV home screen (Android TV, on by default):
  /// Continue watching / Watch list in the launcher's Watch Next row and a
  /// Favourite channels row (LauncherChannels). Device-only.
  static const String keyLauncherRows = 'vesper_launcher_rows';

  /// The TV launcher's "Live now in Sports" row (on by default, device-only;
  /// needs [keyLauncherRows]).
  static const String keyLauncherLive = 'vesper_launcher_live';

  /// The TV launcher's search finds VesperTV's titles (LauncherSearch; on by
  /// default, device-only).
  static const String keyLauncherSearch = 'vesper_launcher_search';

  /// LauncherChannels' note of each card it sent: its position and when it
  /// was last watched (Watch Next's order). Device-only.
  static const String keyLauncherState = 'vesper_launcher_state';

  /// Per viewer, device-only: the episode after the one last left in each
  /// IPTV show (PlaybackService), for the launcher's next episode card.
  static const String keyNextEpisodes = 'vesper_next_episodes';

  /// Per viewer, device-only: where catch-up programmes were left
  /// (`CatchupResume`), so picking one again in the guide carries on there.
  static const String keyCatchupPlaces = 'vesper_catchup_places';

  /// Device-only: the guide links the free guides by country made, per
  /// playlist and guide (`FreeGuideFill.remove` takes them back).
  static const String keyFreeGuideLinks = 'vesper_free_guide_links';

  /// Settings > TV guide (EPG) > Guide times: minutes added to every
  /// programme of a guide link ({url: minutes}), for a provider whose
  /// guide is off by an hour or more. For the household (the link is the
  /// key, two playlists sharing a guide share it), synced and transferred.
  static const String keyGuideShifts = 'vesper_guide_shifts';

  /// Settings > General > Startup: Update in the background (opt-in,
  /// device-only). A due full catalog sync runs behind the app instead of
  /// behind the blocking "Updating Content" screen.
  static const String keyBackgroundSync = 'vesper_background_sync';

  /// Settings > Profiles & startup > Startup: Update while VesperTV is
  /// closed (Android, opt-in, device-only). An hourly WorkManager job
  /// (ContentUpdateWorker.kt) refreshes the guide and the playlists due for
  /// a full sync with the app closed — see `services/content_updates.dart`.
  static const String keyContentUpdates = 'vesper_content_updates';

  /// Settings > Profiles & startup > Startup > Open by itself (Android TV
  /// boxes, `services/auto_start.dart`): 'off', 'boot' (after a restart) or
  /// 'wake' (after a restart or waking from sleep, with the remote buttons
  /// add-on). Read natively (AutoStart.kt) and handed to the add-on.
  /// Device-only: never transferred or synced, kept by a backup.
  static const String keyAutoStart = 'vesper_auto_start';

  /// Settings > Backup & devices > Storage (`services/app_storage.dart`):
  /// every key starts with this. Device-only: never transferred, synced or
  /// backed up (each device has its own room).
  static const String keyStoragePrefix = 'vesper_storage_';

  /// Storage > Smaller picture cache (off): the posters' files on disk kept
  /// to about 60 MB, least recently shown first out.
  static const String keyStorageSmallPictures = 'vesper_storage_small_pictures';

  /// Storage > Compact automatically when idle (off).
  static const String keyStorageAutoCompact = 'vesper_storage_auto_compact';

  /// Storage > Shorter TV guide (off): no past days kept for catch-up
  /// channels (2 hours of past, like every other channel).
  static const String keyStorageShortGuide = 'vesper_storage_short_guide';

  /// The low-space notice was shown once on this device.
  static const String keyStorageLowNotice = 'vesper_storage_low_notice';

  /// How fast this device compacted last time (bytes per second): the idle
  /// compaction's estimate.
  static const String keyStorageCompactSpeed = 'vesper_storage_compact_speed';

  /// When that job next has something due (ms since epoch). Read natively,
  /// so a run with nothing due doesn't start a Flutter engine.
  static const String keyContentUpdatesNextDue = 'vesper_content_next_due';

  /// Playlist Manager > Update content at a set time (Android, off by
  /// default): "HH:mm", absent = off. One household setting: synced, so
  /// every device of the sync updates then (`ContentTimeAlarm.kt`, read
  /// natively). Older builds ignore it.
  static const String keyContentUpdateTime = 'vesper_content_update_time';

  /// This device's 0-10 minutes after [keyContentUpdateTime], picked once:
  /// four devices of one sync don't ask the provider at the same minute.
  /// Device-only (never transferred, synced or backed up), read natively.
  static const String keyContentTimeOffset = 'vesper_content_time_offset';

  /// Device-wide opt-in: choose a viewer after the splash, before startup routes
  /// or automatic playback. Backups retain it; transfers keep the target choice.
  static const String keyLaunchWithProfiles = 'vesper_launch_with_profiles';
  static const String keyDataPool = 'vesper_data_pool';
  // Settings > Advanced > Data pool overlay: lines kept on screen while a
  // stream plays (device-only: kept by transfers / backups, never synced).
  static const String keyDataOverlay = 'vesper_data_overlay';
  static const String keyDataOverlayItems = 'vesper_data_overlay_items';
  static const String keyDataOverlayCorner = 'vesper_data_overlay_corner';
  static const String keyDataOverlayTransparency =
      'vesper_data_overlay_transparency';
  static const String keyDataOverlaySize = 'vesper_data_overlay_size';
  // The player's Show / Hide overlay button (false = hidden there).
  static const String keyDataOverlayShown = 'vesper_data_overlay_shown';
  // The same lines on every Multiview screen (Multiview's Stream info
  // button, Settings > Advanced > Data pool overlay).
  static const String keyDataOverlayMultiview = 'vesper_data_overlay_multiview';
  // Settings > Playback > Catch-up: carry on past the programme (off =
  // stop at its end).
  static const String keyCatchupKeepPlaying = 'vesper_catchup_keep_playing';
  // Playlists whose Xtream catch-up asks `.ts` instead of `.m3u8`
  // (services/catchup_format.dart).
  static const String keyCatchupTsPlaylists = 'vesper_catchup_ts_playlists';
  // Settings > Playback > Skip intro: the IntroDB skip button on episodes
  // (on by default; services/skip_segments.dart).
  static const String keySkipSegments = 'vesper_skip_segments';
  static const String keyUpNextMode = 'vesper_up_next_mode';
  // Live channel ids seen playing at real 4K (Real4kChannels), list.
  static const String keyReal4kChannels = 'vesper_real_4k_channels';
  // Channels / titles seen decoding DV or HDR (HdrChannels: the Automatic
  // engine opens them on AetherEngine at once), list. Device-only.
  static const String keyHdrChannels = 'vesper_hdr_channels';
  // Titles seen carrying Dolby Atmos / TrueHD (AtmosTitles), list.
  // Device-only.
  static const String keyAtmosTitles = 'vesper_atmos_titles';
  // Servers mpv's own TLS can't reach (MpvTlsFallback: their streams open
  // through the app's relay), host names. Device-only.
  static const String keyMpvTlsHosts = 'vesper_mpv_tls_hosts';
  // Media Hub placeholder clips re-asked + titles tagged Ready
  // (ArchiveReadyWatch), JSON. Device-only.
  static const String keyArchiveReadyWatch = 'vesper_hub_ready_watch';
  // Expand catalog: the last sort picked, per category (+ 'vod'/'series').
  static const String keyCatalogSortPrefix = 'vesper_catalog_sort_';
  // Settings > Media Hub > Debrid accounts (DebridApi): the user's own
  // Real-Debrid API token / TorBox API key.
  static const String keyRealDebridToken = 'vesper_real_debrid_token';
  static const String keyTorBoxKey = 'vesper_torbox_key';
  static const String keyLastAutoBackup = 'vesper_last_auto_backup';

  /// Sports tab, per viewer: leagues shown (ordered ids), spoiler mode, and
  /// the user's own game -> channel picks (JSON, see `SportsChannelPicks`).
  static const String keySportsLeagues = 'vesper_sports_leagues';
  static const String keySportsChannelLists = 'vesper_sports_channel_lists';
  static const String keySportsPreferredCountries =
      'vesper_sports_preferred_countries';
  static const String keySportsPreferredPlaylist =
      'vesper_sports_preferred_playlist';
  static const String keySportsHideEmptyLeagues =
      'vesper_sports_hide_empty_leagues';

  /// Settings > Sports Trak: open on the favourite league (default on) or on
  /// All leagues (per viewer).
  static const String keySportsOpenFavourite = 'vesper_sports_open_favourite';
  static const String keySportsShowOdds = 'vesper_sports_show_odds';

  /// Settings > Sports Trak: hide the NFL RedZone button (per viewer).
  static const String keySportsHideRedZone = 'vesper_sports_hide_redzone';

  /// Sports Trak game sections shown one row per league (By league chip):
  /// a comma list of section kinds (live, pre, day, post). Per viewer.
  static const String keySportsByLeague = 'vesper_sports_by_league';
  static const String keySportsCardSize = 'vesper_sports_card_size';
  static const String keySportsLayout = 'vesper_sports_layout';
  static const String keySportsAutoPlay = 'vesper_sports_auto_play';

  /// Home page rows, per viewer: ordered row ids, a hidden row as `-id`
  /// (`HomeRows`). Null = never edited (the default order).
  static const String keyHomeRows = 'vesper_home_rows';

  /// Movies / TV Shows categories shown on Home, one row each
  /// (`HomeCategory.encoded`, in the order added). Per viewer, synced.
  static const String keyHomeCategories = 'vesper_home_categories';
  static const String keyHideProfiles = 'vesper_hide_profiles';

  /// Home's mini player (top right), per viewer; null = on.
  static const String keyHomeMiniPlayer = 'vesper_home_mini_player';
  static const String keyKeepLiveOnPages = 'vesper_keep_live_on_pages';
  // Settings > Appearance > Home > What's New on Home (per viewer, off).
  static const String keyHomeWhatsNew = 'vesper_home_whats_new';
  static const String keyHomeContinueApart = 'vesper_home_continue_apart';
  // Search's Sort chip per category (view id -> SearchSort id); per viewer.
  static const String keySearchSorts = 'vesper_search_sorts';
  // Movies' / TV Shows' own search: its results as a grid (+ '_movies' /
  // '_shows'); per viewer.
  static const String keyTabSearchGrid = 'vesper_tab_search_grid';
  // When each movie / episode last started on this device (Continue
  // Watching orders Trakt's paused movies among them); per viewer.
  static const String keyPlayedAt = 'vesper_played_at';
  // Trakt-paused movies taken off Continue Watching (id -> paused_at).
  static const String keyTraktPausedHidden = 'vesper_trakt_paused_hidden';

  /// Media Hub's What's New slideshow at the top of Movies / TV Shows
  /// (per viewer, on; owner 2026-12-01: "a toggle to turn it on or off").
  static const String keyHubWhatsNew = 'vesper_hub_whats_new';

  /// Per viewer, null = off: Who's watching shows this viewer's Home
  /// wallpaper while their card is highlighted. Not transferred (the
  /// wallpaper file never is).
  static const String keyWallpaperOnProfiles = 'vesper_wallpaper_on_profiles';

  /// Per viewer, device only (remotes differ per device): Settings > Backup
  /// & devices > Remote buttons, JSON {keyId: {s: action, h: action}}
  /// ([RemoteButtons]).
  static const String keyRemoteButtons = 'vesper_remote_buttons';

  /// Vesper Remote on this phone: the touch pad instead of the D-pad.
  static const String keyRemoteTouchPad = 'vesper_remote_touchpad';

  /// Per viewer, device only: the full-screen player's arrows on a live
  /// channel, JSON {left|right|up|down: action}; missing = today's default.
  static const String keyPlayerArrows = 'vesper_player_arrows';
  static const String keySportsAddedLeagues = 'vesper_sports_added_leagues';
  static const String keySportsHideScores = 'vesper_sports_hide_scores';
  static const String keySportsMode = 'vesper_sports_mode';
  static const String keySportsChannelPicks = 'vesper_sports_channel_picks';
  static const String keyGoalsAlert = 'vesper_goals_alert';
  static const String keyGoalAlertDelay = 'vesper_goal_alert_delay';
  static const String keyTransparentPopups = 'vesper_transparent_popups';
  static const String keyMatchScoreAlerts = 'vesper_match_score_alerts';
  static const String keyLeagueGoalAlerts = 'vesper_league_goal_alerts';
  static const String keySportsFollowedTeams = 'vesper_sports_followed_teams';

  /// My Teams shown on a row of their own in Sports Trak (`leagueId|teamId`).
  static const String keySportsTeamRows = 'vesper_sports_team_rows';
  static const String keyGameReminders = 'vesper_game_reminders';
  static const String keyProgrammeReminders = 'vesper_programme_reminders';

  /// Per viewer: TV shows followed with "Notify me" and their unread
  /// new-episode notices (`EpisodeAlerts`). Travels with Transfer/Backup.
  static const String keyEpisodeAlerts = 'vesper_episode_alerts';

  /// Per viewer: the favourite league (League manager, hold OK): Sports Trak
  /// opens on it and its games lead the player side panel's Live now.
  static const String keySportsFavoriteLeague = 'vesper_sports_favorite_league';

  /// Per viewer; Main retains its original unsuffixed key.
  static const String keyPaletteId = 'nox_palette_id';
  static const String keyRefinedFinish = 'vesper_refined_finish';

  /// Settings > Appearance > Look > Focus style (per viewer): 'standard' or
  /// 'quiet' (`FocusLook`).
  static const String keyFocusStyle = 'vesper_focus_style';
  static const String keyViewerPalettesMigrated =
      'vesper_viewer_palettes_migrated';

  /// The Tabs switches + Minimalist were copied to every viewer once
  /// (`StorageService._migrateViewerTabs`).
  static const String keyViewerTabsMigrated = 'vesper_viewer_tabs_migrated';

  /// UI layout: 'auto' picks phone vs TV by screen size, 'phone'/'tv' force
  /// one regardless — needed because plenty of real Android boxes (this
  /// one included) aren't officially certified Android TV devices, so
  /// there's no fully reliable automatic signal for "this is a TV".
  static const String keyLayoutMode = 'nox_layout_mode';

  /// This device's pending internet transfer (`cloud_transfer.dart`), JSON
  /// `{"code": "...", "expires": <ms>}` — so Send can show it again and
  /// delete it. Device-only: never part of a transfer.
  static const String keyCloudTransfer = 'vesper_cloud_transfer';

  /// Where this cloud sync lives (`SyncEngine.homeNote`): the device that
  /// moved it to a Tuliprox (or back) writes it, the others follow. Synced,
  /// never transferred or backed up.
  static const String keySyncHome = 'vesper_sync_home';

  /// What each device of the sync uses: `<prefix><deviceId>` = JSON {name,
  /// off: [part ids], profilesHidden: [profile ids], locked, by, at}
  /// (SyncDeviceChoice). Synced (any device may show / edit another's).
  static const String keySyncDevicePrefix = 'vesper_sync_device_';

  /// Which device is the mother ship: JSON {id: deviceId, at: ms}. Synced.
  static const String keySyncMothership = 'vesper_sync_mothership';

  /// Profiles with their own sync (profile-first sync, step 3,
  /// lib/services/profile_sync.dart): `<prefix><viewer id>` = JSON {s:
  /// secret, server, by, at} (ProfileSyncLink), one key per profile so two
  /// devices giving two profiles their own sync at once don't overwrite each
  /// other. Synced with the household only; the household leaves those
  /// profiles' settings out.
  static const String keySyncProfileSyncs = 'vesper_sync_profile_sync_';

  /// Only inside a profile's own sync (profile_sync.dart), never saved under
  /// this name: the playlists that belong to the profile (its entries of
  /// [keyPlaylists] without their owner), and the profile itself (name,
  /// colour, kids or not), for a TV it is shared to.
  static const String keyProfilePlaylists = 'vesper_profile_playlists';

  /// Profiles shared to this TV from another home (profile-first sync step
  /// 6, Share on another TV): JSON [{profile: ViewerProfile JSON, link:
  /// ProfileSyncLink JSON}]. Device-only: never synced with this TV's own
  /// household, never transferred or backed up (the link is a key to
  /// someone else's profile).
  static const String keyGuestProfiles = 'vesper_guest_profiles';

  /// A Kids profile's own PIN (profile-first sync step 8): {v, salt, hash}
  /// like [keyParentalPin], under the profile's settings (`__vp_<id>`), so
  /// it travels with the profile to every TV (a TV of another home doesn't
  /// know this home's PIN). Leaving that profile asks it instead of the
  /// household's.
  static const String keyProfilePin = 'vesper_profile_pin';

  /// A Kids profile's guardians: JSON [{id: the guardian profile's own sync
  /// id, name}]. On any TV, a guardian in use manages the kid (what it may
  /// see, its PIN, its key) without the PIN.
  static const String keyProfileGuardians = 'vesper_profile_guardians';
  static const String keyProfileRecord = 'vesper_profile_record';

  /// This device's place on the sync it is on (the slot Devices on this sync
  /// shows): which [keySyncDevicePrefix] entry is its own. Device-only.
  static const String keySyncOwnSlot = 'vesper_sync_own_slot';

  /// UI language for the whole device (not per viewer): 'auto' follows the
  /// system language, or a language code ('en', 'fr', 'es', 'it'). See lib/l10n/l10n.dart.
  static const String keyLanguage = 'vesper_language';

  /// Windows: windowed instead of full screen, and the window's last
  /// bounds ("x,y,w,h") — see DesktopWindow. This PC only.
  static const String keyWindowsWindowed = 'vesper_windows_windowed';
  static const String keyWindowsBounds = 'vesper_windows_bounds';
  // Windows player volume 0-100 and mute (device-only, like the bounds).
  static const String keyDesktopVolume = 'vesper_desktop_volume';
  static const String keyDesktopMuted = 'vesper_desktop_muted';

  /// Fullscreen player: zoom the picture to fill the screen (crops the
  /// edges) instead of fitting it with black bars — the player's ⛶ button.
  /// This device only (a phone and a TV want different things).
  static const String keyVideoFill = 'vesper_video_fill';
  static const String keyVideoFit = 'vesper_video_fit';

  /// 24-hour (default) vs 12-hour times everywhere — `utils/time_format.dart`.
  static const String keyTime24h = 'vesper_time_24h';

  /// Release tag the launch update popup was told to skip
  /// (`widgets/update_prompt.dart`); a newer tag is offered again.
  static const String keySkippedUpdateVersion = 'vesper_skipped_update';

  /// Check for Updates' Update channel: 'stable' (default, the weekly
  /// release) or 'test' (GitHub pre-releases too). This device only.
  static const String keyUpdateChannel = 'vesper_update_channel';

  /// Apple TV: how eagerly the Siri Remote's touch surface moves the
  /// selection ('low' / 'normal' / 'high', AppleTvRemote). This device only.
  static const String keyAppleTvTouch = 'vesper_tvos_touch';

  /// Next splash greeting to show (index into SplashGreeting.bank).
  static const String keySplashGreeting = 'vesper_splash_greeting';

  /// Live TV presentation: 'live' (single-channel now/next) or 'timeline'
  /// (cable-guide grid, all visible channels at once).
  static const String keyGuideViewMode = 'nox_guide_view_mode';

  /// Timeline guide only: the live video fills the whole screen behind a
  /// translucent guide (and a 3-row grid) instead of the small corner box.
  static const String keyGuideFullVideo = 'vesper_guide_full_video';
  static const String keyGuideTransparency = 'vesper_guide_transparency';

  /// Settings > Playback > Player bar / Options row transparency (percent),
  /// per viewer. The single Player menu transparency of test +948 seeds both.
  static const String keyPlayerMenuTransparency =
      'vesper_player_menu_transparency';
  static const String keyPlayerBarTransparency =
      'vesper_player_bar_transparency';
  static const String keyPlayerOptionsTransparency =
      'vesper_player_options_transparency';

  /// The TV player's options row order (tile ids), per viewer.
  static const String keyPlayerOptionsOrder = 'vesper_player_options_order';

  static const String keyGuideExpanded = 'vesper_guide_expanded';
  static const String keyGuideCompact = 'vesper_guide_compact';

  /// Full-video Timeline: resting on a programme opens its details under
  /// the row (per viewer, on by default).
  static const String keyGuideRowDetails = 'vesper_guide_row_details';
  static const String keyGuideChannelNumbers = 'vesper_guide_channel_numbers';

  /// Settings > Appearance > Live TV > Your provider's channel numbers (per
  /// viewer, off): the provider's numbers in the guide + the number keys.
  static const String keyProviderChannelNumbers =
      'vesper_provider_channel_numbers';

  /// Settings > Interface > Guide > Long channel names on two lines (per
  /// viewer, off): the Timeline's channel names wrap like before the
  /// one-line column (+886).
  static const String keyGuideTwoLineNames = 'vesper_guide_two_line_names';

  /// Settings > Appearance > Live TV > Logos only (per viewer, off): the
  /// guide shows channel logos without their names, the Timeline's channel
  /// column narrowed to them (owner, 2026-12-04).
  static const String keyGuideLogosOnly = 'vesper_guide_logos_only';

  /// Programme pictures from TMDB (per viewer, on; needs a TMDB key).
  static const String keyProgrammeArt = 'vesper_programme_art';

  /// ProgrammeArt's saved matches (this device only, never transferred).
  static const String keyProgrammeArtCache = 'vesper_programme_art_cache';

  /// Settings > Appearance > Live TV > Channel name width (per viewer,
  /// 'normal' / 'wide' / 'wider'): the Timeline's channel column 1x / 1.3x /
  /// 1.6x so long names fit (Discord suggestion, owner's photo 2026-12-04).
  static const String keyGuideNameWidth = 'vesper_guide_name_width';

  /// Settings > Interface > Tabs > Compact UI: smaller tabs, groups and
  /// channel rows in the TV home (per viewer, like the guide layout).
  static const String keyCompactUi = 'vesper_compact_ui';

  /// Settings > Appearance > Interface size: compact / normal / large (per
  /// viewer). Supersedes [keyCompactUi], which still seeds it when unset.
  static const String keyUiSize = 'vesper_ui_size';

  /// Settings > Appearance > Look > Main tabs (per viewer): 'column' (the
  /// left column), 'pill' (a pill along the top) or 'pill_auto' (the pill
  /// slides away while the remote is below it).
  static const String keyMainTabs = 'vesper_main_tabs';

  /// Settings > Appearance > Column lines (per viewer; owner, 2026-11-25:
  /// users want the lines between the TV home's columns in a colour, not
  /// background colours): '' = the theme's, 'accent' = the palette colour,
  /// 'white', or a `GroupColor` id.
  static const String keyColumnLines = 'vesper_column_lines';

  /// Settings > Appearance > Look > OLED black (per viewer, off; owner,
  /// 2026-12-09, a photo of the TV home's rows on dark-blue boxes): the TV
  /// home on pure black, rows without a box until the remote is on them.
  static const String keyOledBlack = 'vesper_oled_black';

  /// 'yes' on an install that started with this build (no playlist, no look
  /// picked): OLED black, no column lines and Dark / Gold until the viewer
  /// picks otherwise. 'no' for an install that already had its look
  /// (owner, 2026-12-19: new users only). Decided once; this device only.
  static const String keyNewLookDefaults = 'vesper_new_look_defaults';

  /// Settings > Appearance > Look > Frost theme (utils/frost_look.dart):
  /// frosted glass panels over a soft glow or the Home wallpaper. Per
  /// viewer, off.
  static const String keyFrostTheme = 'vesper_frost_theme';

  /// OLED black was on when Frost turned it off (per viewer): Frost off puts
  /// it back (owner, 2026-12-15).
  static const String keyOledBeforeFrost = 'vesper_oled_before_frost';

  /// Settings > Appearance > Look > Deep blue (per viewer, off; owner,
  /// 2026-12-18: "use the original non frost theme and create a deep blue
  /// toggle for it which takes the black and make it deep sky blue. Add some
  /// shooting stars or golden stars"). Never with Frost or OLED black
  /// (`DeepBlue`, utils/deep_blue.dart).
  static const String keyDeepBlue = 'vesper_deep_blue';

  /// What Deep blue turned off (per viewer): 'frost' or 'oled'; Deep blue off
  /// puts it back.
  static const String keyDeepBlueBefore = 'vesper_deep_blue_before';

  /// Settings > Appearance > Guide text (per viewer): the Timeline guide's
  /// programme titles and channel names. '' = white, 'accent' = the
  /// palette colour, or a `GroupColor` id (`guideTextColorOf`).
  static const String keyGuideTextColor = 'vesper_guide_text_color';

  /// Settings > Appearance > Now playing tag (per viewer): the Timeline
  /// guide's NOW PLAYING tag. '' = the theme's colour, 'white', or a
  /// `GroupColor` id (`nowPlayingTagColorOf`).
  static const String keyNowPlayingTagColor = 'vesper_now_playing_tag_color';

  /// Settings > Appearance > Look > Frosted tab bar (per viewer, off;
  /// phones only: `FrostedTabBar`): the bottom tab pills are see-through
  /// frosted glass and the page scrolls on under them.
  static const String keyFrostedTabBar = 'vesper_frosted_tab_bar';

  /// Media Hub rows folded away with their eye (Continue watching,
  /// Recently watched), per viewer.
  static const String keyHubHiddenRows = 'vesper_hub_hidden_rows';

  /// Opt-in: the live channel the remote stops on plays in the preview.
  static const String keyGuideFocusPreview = 'vesper_guide_focus_preview';
  static const String keyExpandedBrowse = 'vesper_expanded_browse';

  /// Movies / TV Shows rows as 16:9 cards (backdrops), device-only look.
  static const String keyWideCards = 'vesper_wide_cards';

  /// Settings > Appearance > Look > Posters > Make it your own (per viewer,
  /// JSON: `PosterLook.encode`).
  static const String keyPosterLook = 'vesper_poster_look';

  /// Wide cards became per viewer on 2026-12-12: the device value was copied
  /// once to every existing profile.
  static const String keyWideCardsMigrated = 'vesper_wide_cards_migrated';

  /// LEGACY global scalar — "enable/disable playlist" (freeing a
  /// provider's connection slot for another device without touching
  /// cached catalog/credentials). Per-playlist now, as
  /// `PlaylistProfile.enabled`; this bare key is only read once, during
  /// migration.
  static const String keyPlaylistEnabled = 'nox_playlist_enabled';

  /// Duo-tone accent palettes offered in Settings > Theme — replaced the
  /// old flat single-color presets, which couldn't represent a deliberate
  /// two-hue "cyberpunk" accent (Material's `ColorScheme.fromSeed` only
  /// derives one hue's tonal ramp). "Dark/Gold" is deliberately the most
  /// restrained of the four — muted rather than neon — so there's a safe
  /// option for a shared device an older user might also use.
  static const List<CyberpunkPalette> cyberpunkPalettes = [
    // First entry is the fresh-install default — see
    // StorageService.getPaletteId's fallback and AppPreferences._paletteById's
    // orElse, both of which fall back to cyberpunkPalettes.first.
    //
    // primary/secondary here are VesperTV's brand gold/amber (this used to
    // be the Neon Purple pair, from before the rename) — not shown as a
    // colored gradient/fill anywhere (see CyberpunkPalette.isMinimal), just
    // kept as the wordmark's own accent (and the small section-header
    // accent bars) so the default theme reads as the brand rather than
    // plain white.
    CyberpunkPalette(
      id: 'minimal',
      label: 'Platinum',
      primary: Color(0xFFF0C75E),
      secondary: Color(0xFFC9781A),
      isMinimal: true,
    ),
    CyberpunkPalette(
      id: 'red_blue',
      label: 'Rosé',
      primary: Color(0xFFE5393F),
      secondary: Color(0xFF2979FF),
    ),
    CyberpunkPalette(
      id: 'purple_magenta',
      label: 'Neon Purple',
      primary: Color(0xFF7C3AED),
      secondary: Color(0xFFE91E8C),
    ),
    // B2B VESPER TV: Haven, from the B2B FORGE TV build (lib/b2b/haven_look.dart
    // draws its glow, tiles and violet-to-pink focus).
    CyberpunkPalette(
      id: 'haven',
      label: 'Haven',
      primary: Color(0xFFA78BFA),
      secondary: Color(0xFFEC4899),
    ),
    // Owner, 2026-10-17: "same as the others, just green". `vivid` keeps the
    // neon (seeding it gave a pale mint). New id, not the retired
    // 'green_orange' (that one maps to Blue).
    CyberpunkPalette(
      id: 'neon_green',
      label: 'Neon Green',
      // Toned down from 39FF14 (owner: "nice but can be too much").
      primary: Color(0xFF2FD414),
      secondary: Color(0xFF00B86B),
      vivid: true,
    ),
    CyberpunkPalette(
      id: 'aqua',
      label: 'Aqua',
      primary: Color(0xFF22D3EE),
      secondary: Color(0xFF14B8A6),
      vivid: true,
    ),
    // Owner, 2026-10-28: standalone Red and Blue, using the same vivid
    // treatment as Aqua. Legacy Habs/Green-Orange choices resolve to Blue.
    CyberpunkPalette(
      id: 'red',
      label: 'Red',
      primary: Color(0xFFF45145),
      secondary: Color(0xFFC52C42),
      vivid: true,
    ),
    CyberpunkPalette(
      id: 'blue',
      label: 'Blue',
      primary: Color(0xFF4C8DFF),
      secondary: Color(0xFF2563EB),
      vivid: true,
    ),
    // "Antique Shine" — a hand-built scheme (see CyberpunkPalette.trueBlack),
    // not a seeded one: D4AF37 run through ColorScheme.fromSeed in dark mode
    // muted toward olive/brown, reported directly as looking "yellow-brown"
    // against a background that was a heavy gold-to-black wash rather than
    // true OLED black. `highlight` stays out of the interactive ColorScheme
    // entirely (see CyberpunkPalette.highlight's doc comment):
    // a pale champagne tint painted as a wide solid fill read as a washed
    // "Game Boy" look on real hardware, not gold. It's purely the
    // wordmark's gradient shine; `primary` (the base gold) drives every
    // focus/selected/badge surface.
    // Owner, 2026-12-08 ("less flashy"): charcoal and soft grey surfaces, a
    // muted dusty-blue accent that stays readable on dark. Hand-built like
    // Dark / Gold (`surface`), so no seeded hue creeps in.
    CyberpunkPalette(
      id: 'graphite',
      label: 'Graphite',
      primary: Color(0xFF9BB0CC),
      secondary: Color(0xFF66778F),
      surface: Color(0xFF1D2024),
    ),
    CyberpunkPalette(
      id: 'dark_gold',
      label: 'Dark / Gold',
      primary: Color(0xFFC9A355),
      secondary: Color(0xFF7A5A22),
      highlight: Color(0xFFF6E2A8),
      trueBlack: true,
    ),
  ];

  // On-disk cache file names (under the OS temp/cache directory — safe to
  // lose; the app just re-fetches from the network if they're missing).
  static const String cacheFileM3uChannels = 'm3u_channels';

  /// The playlist's own M3U text, saved while it downloads and re-parsed
  /// on start (replaced the `m3u_channels` JSON, which needed several
  /// in-memory copies of a big list to write).
  static const String cacheFileM3uSource = 'm3u_source';

  /// An M3U playlist's live channels and movie / show group lists
  /// (`M3uImport`); its movies and episodes are in the catalog database.
  static const String cacheFileM3uCatalog = 'm3u_catalog';
  static const String cacheFileLiveChannels = 'xtream_live_channels';
  static const String cacheFileLiveCategories = 'xtream_live_categories';
  static const String cacheFileVodCategories = 'xtream_vod_categories';
  static const String cacheFileSeriesCategories = 'xtream_series_categories';
  // Per-category VOD/series *items* (not just the category list above) live
  // in CatalogDatabase (a real local database) now, not a JSON file per
  // category — see that class's doc comment for why.

  /// EPG programme cache. Was a SharedPreferences string (`keyEpgCache`,
  /// kept below only so `clearCache` can sweep away any leftover value
  /// from before this changed) — SharedPreferences backs onto a single XML
  /// file the OS loads whole, which is a bad fit for a full-catalog EPG
  /// blob that can be many MB; moved to the same disk-file cache the
  /// playlist/catalog data already uses.
  /// Superseded by `EpgDatabase` — kept only so `EpgService.init` can
  /// delete the leftover file on upgrading installs.
  static const String cacheFileEpgPrograms = 'epg_programs';

  /// Rolling window `EpgDatabase` keeps. Past: the Timeline guide shows 1 h
  /// back, so 2 h covers it; channels with catch-up keep their own longer
  /// past ([catchupEpgMaxDays], `EpgService.catchupDaysProvider`). Future: anything *starting* within 36 h — with the
  /// 12 h default refresh that leaves ~24 h of guide if refreshes fail or
  /// the box stays off.
  static const Duration epgPastRetention = Duration(hours: 2);
  static const Duration epgFutureWindow = Duration(hours: 36);

  /// Most days of past programmes kept for a catch-up channel, whatever
  /// the provider's archive length (DB size; providers' guides rarely
  /// reach back more than a day anyway — Blcktv's reaches 12 h).
  static const int catchupEpgMaxDays = 7;

  /// EPG auto-refresh. Was 15-120 min — each refresh is ~45 s of heavy
  /// work on a Formuler (measured), so every 30 min cost a quarter of the
  /// box's time. A stored legacy value falls back to the default (see
  /// `StorageService.getRefreshInterval`). Every hour is back as a choice
  /// (users, 2026-12-03; guides are read on a background isolate since
  /// 2026-11-30), with a note that it uses more of the box; 12 h stays the
  /// default, and a tick right after another update is skipped
  /// (`EpgService.autoRefreshTick`).
  static const int defaultRefreshIntervalMinutes = 720;
  static const int hourlyRefreshMinutes = 60;
  static const List<int> refreshIntervalOptions = [
    hourlyRefreshMinutes,
    180,
    360,
    720,
    1440,
  ];
}
