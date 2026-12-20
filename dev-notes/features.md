# Features worth knowing (behaviour that is easy to break)

Read before changing guide/Multiview/profiles/palettes/backup-server logic.

## 12. Features worth knowing
- **Group Management search (2026-10-21):** TV/Movies/TV Shows have independent, session-only
  prefix searches (`group_management_screen.dart`). Case-insensitive, narrows on each character;
  whitespace around the query and leading whitespace in group titles are ignored. Keeps provider
  order and includes hidden groups. Search resets list scroll to the top; Clear restores all groups.
  While filtered, Show results / Hide results applies only to matching titles; unfiltered buttons
  retain Show All / Hide All. Search fields use TvTextFieldGate; submit focuses Show results or
  Clear search for no matches. Number-key tab shortcuts are inactive while search has focus, so
  numeric group prefixes can be entered. Existing deferred initial-download behavior is preserved.
- **Add Playlist > File (2026-12-05, `claude/local-file`, Discord "upload local playlist files from
  phone or cloud"; owner: "will not work with Sync"):** a playlist from an M3U file instead of a link.
  The file is copied into the app at pick time (`imported_playlists/<micros>-<name as picked>`,
  `LocalPlaylistFiles.newCopy` / `pickedNameOf`) and saved as mode `m3u` with `m3uUrl` = the copy and
  `PlaylistProfile.localFile` true (JSON `localFile`, written only when true). Update Content = a
  normal M3U load of the copy; picking again (Playlist Manager > Choose the file again = Edit login on
  File) replaces it and deletes the old copy (`_fileSaved`). Pickers (`services/playlist_file_import
  .dart`): Android = `LocalImportStore.pickFile` (ACTION_OPEN_DOCUMENT `*/*`, request 4715; 4714 is the
  external player) + streamed `copyImportFile` with `maxBytes` (`TOO_LARGE`), `NO_PICKER` on boxes
  without one; iPhone / Mac / Windows / Linux = file_selector `openFile` (groups: Playlists + All files,
  so Apple never filters; Flatpak through the portal); Apple TV = none (`canPick`). TV boxes and Apple TV
  (and any Android device that said NO_PICKER) also get the phone upload: `PlaylistUploadPanel` +
  `PlaylistUploadServer` (own same-Wi-Fi server, not the pairing one: `GET/POST /u/<token>`, raw body
  streamed to disk, `X-File-Name`, 200 MB cap, 30 s idle timeout, 413/422/409/404/410 answers,
  `assets/pair/upload.html` with a progress bar; never through the relay, so on a VPN (`deviceOnVpn`)
  the panel says to turn it off while sending). Every file gets the light
  check `PlaylistFileImport.problemOf` (an `#EXTINF` in the first 4 MB before any `#EXT-X-`; HLS /
  web page / empty refused) instead of Import from storage's full parse on the UI isolate. Sync: see
  dev-notes/cloud-sync.md (left out of the export, merged back on every write). Copies no playlist uses,
  older than a day, are pruned when a new file comes in (`pruneUnused`). A missing copy (Apple TV may
  empty Caches) loads with "The playlist file is no longer on this device…" (`M3uParser.friendlyError`).
  Tests: playlist_file_test, playlist_upload_server_test, sync_local_playlists_test,
  add_playlist_file_test.
- **Search: one result per movie / show + "Choose a source" (2026-11-28, `claude/search-sources`,
  Discord request):** a provider's copies of one title ("4K: X (2026)", "4KDV: X (2026)", "X (2026)")
  are one result in Search's Movies / TV Shows rows (`SearchScreen._buildTitleRow` / `_buildSeriesRow`).
  `services/search_title_groups.dart`: `groupSearchTitles` groups by `searchTitleKey` (`searchTitleParts`
  = `cleanDisplayTitle` + a " - 2026" year, folded by `TitleSearch.key`: case / accents / punctuation)
  and year ("(2026)" / "[2026]" / " - 2026", else the catalog's release year); different years stay
  apart, and so does a copy without a year when the others have different years. Language-tagged
  copies ("EN - X", "FR - X") group too (the row shows the full name). `titleQualityOf` = the tag:
  4K DV > 4K HDR > 4K > HDR > FHD > HD > SD > none (DV / DoVi / Dolby Vision, 4K / UHD / 2160p,
  HDR / HDR10(+), FHD / 1080p / Full HD, HD / 720p, SD / 480p / 576p; HD / SD / DV in capitals only).
  `cleanDisplayTitle` also drops "HD:", "SD:", "1080p:", "H265:", "DOLBY VISION:" prefixes and a
  trailing "Dolby Vision" now (title pages show the same clean title). Card with 2+ copies: clean title
  + year, "N sources", best tag; OK / tap = `showSearchSourceMenu` (`widgets/search_source_menu.dart`,
  `showGlassMenu` + `TvDialogOption`, first row focused): gold tag, playlist name (only when the
  copies span playlists, else "IPTV"), the provider's full name; the copy in `PlaybackService
  .recentlyPlayed` (episodes by `seriesId`) first, then best picture. One copy = the card and OK as
  before. Grouping runs only on the shown results (DB search max 200 per row), cached per result
  list (`_grouped`); Live TV and Media Hub results are never grouped. Tests: search_title_groups_test,
  search_source_menu_test.
- **Timeline guide** (Settings > Theme > Live TV guide = `guideViewMode` 'live'|'timeline'):
  `_TimelineGuide*` in tv_home_screen.dart. Left/Right step 30-minute slots (`moveHorizontal`),
  Up/Down keep the time column (live "now" for a currently-airing block), entering from groups and
  returning from fullscreen restore focus at the current time, long blocks keep a sticky label, rows
  with no EPG show a placeholder, hold-Select opens a favourite/hide menu. "Live" = compact
  now/next list with details below.
- **Select = preview, Select again = fullscreen (1.0.9+246):** on the Timeline guide and the plain
  Live list (remote, touch, mouse alike) `TvHomeScreen._previewOrOpenChannel` plays the channel
  in the corner preview box; pressing the *now-playing* channel again goes fullscreen. Owner's
  request (changing channel meant fullscreen + back). Deliberately **not** a timed double-press
  (would delay every press ~300 ms, remotes misread timing); a quick double press still works
  as two presses. `_previewChannelId/_previewFuture` make a fast second press await the first
  `play()` (black-screen race). The plain list hands the playing row `_currentChannelFocusNode`,
  so focus is re-requested after the swap. Windows: `DesktopMiniPlayer.play()` starts the stream
  in the holder (reuses its `Player`, own completed→reopen), fullscreen = `take()` + push
  `DesktopPlayerScreen(existingPlayer:)` — no restart. History dialog / Continue Watching still
  go straight to fullscreen (`_selectChannel`).
- **Full-screen video behind the guide (1.0.10, Android only):** Settings > Theme, shown when
  the guide is Timeline (`guideFullVideo`, key `vesper_guide_full_video`, off by default).
  `TvHomeScreen._fullVideo` (TV tab, landscape, not Windows — playing or not): the video is one
  `Positioned.fill` layer behind the whole screen and the corner box is left **empty** (never two
  views of the same controller — the filter bar skips its box too). Guide = 3 rows at the bottom
  (SafeArea bottom 4), `_fullVideoScrim` (same wrapper always, only the colour changes, so columns
  never remount), lighter "now" blocks (`translucent`), tabs/groups columns hidden completely at
  depth > their own (`_collapsible` width 0, child laid out at >= 56 px and clipped), description =
  small card pinned top-right (`_buildFullVideoNowCard`, pending-resume channel when idle).
- **Fullscreen side panel (1.0.10, Android):** Left in `PlayerScreen` (live, no bar focused) opens
  `PlayerSidePanel` — Last channels / My Teams (today's games of followed teams) / Live now (live
  games of active leagues). Left no longer exits: **Back only** (PopScope closes the panel first).
  Explicit key dispatch from one Focus (Left/Right tabs, Up/Down rows, OK plays the channel or the
  game's best match). `savedSportsLeagues()` is shared with the Sports tab; one static
  `SportsChannelMatcher` per session.
- **Sports Trak: Game stats in the player and the game menu (2026-12-05, `claude/game-stats`; Kal-el23, Discord: "a
  Game Stats option to the bottom menu while watching a game ... and the game options menu in Sports Trak ...
  possibly have them displayed in full screen"):** `services/playing_game.dart` (`PlayingGame`): the game Sports Trak
  finds on a live channel + that game's sources, each channel's last lookup kept (found or not, 16 channels);
  `changes` ticks only when a channel's game appears, changes or goes. The side panel's This game records into it
  (it was the panel's private `_lastPlaying`) and opens on it. `PlayingGame.find` = the panel's matching for the
  nearby games only (`PlayingGame.nearby`: live, or starting within 30 min); no matcher when none is near, nothing
  with Sports Trak off. The players look the channel up 3 s after it starts (a zap moves it on) and again when the
  bar / options row opens (a phone or computer: the controls appear) if the last lookup is a minute old: no timer of
  their own. **Game stats** (id `game_stats`, after Sources, reorderable; `opt:game_stats` in Remote arrows): Android
  TV's options row (`PlayerScreen` leading options), the phone pill's More (`PlayerControls.onGameStats`), Apple TV's
  options row, the iPhone pill's More and the computers' bar (`DesktopPlayerScreen`); live only (not catch-up),
  Sports Trak on, a game known. It opens `showFullScreenGameStats` (sports_live_list_screen.dart):
  `SportsGameDetailsDialog(fullScreen: true, overStream: true)` = see-through, 3 % / 4 % margins (computers: centred,
  at most 1280 wide), a narrow phone keeps its layout, the side panel's layouts unchanged; full screen also takes the
  game again from the scores feed on each 30 s load (score line, clock; a pre-game too). Watch on = that channel
  (`_zapTo` / `_switchTo`), another source becomes the game's pick, as in the panel; Hide scores = Sports Trak's
  setting. Sports Trak's hold menu on a game (`_GameDialog`: cards, guide rows, See all, live list, My Teams,
  Standings): **Game stats** right above Play here (the list opens scrolled to its focused row, so a row at the top
  was out of sight on a 960x540 TV), centred stats, Watch on = the menu's watch. Tests: test/game_stats_test.dart.
- **Movies/TV Shows tab stops a background live channel (1.0.10, Android):**
  `_parkLiveChannel` stops it and makes it the pending-resume channel, so the pill + hold-Right
  restart it. Windows not done (its pill only resumes a running session).
- **Player controls:** a primary row plus a secondary row revealed by pressing Down again (a chevron
  hints it exists); every icon button has a text label; top row shows quality (HD/FHD/4K), FPS and
  audio-channel (e.g. 5.1) badges. "Multiview" button opens Multiview with this channel preloaded.
- **Multiview:** 2 stacked screens or 4 (2x2), toggled by the "2 screens / 4 screens" button in
  the top bar (Up from the top row; remembered in `vesper_multiview_quad`). On entry a popup
  explains one-connection-per-screen, with "Don't show this again" (`vesper_multiview_hide_tips`).
  Select = move audio (volume only), hold Select = Full screen / Reload / Change channel / Remove.
  Keeps the screen awake. Channel picker: group list + search + the current programme under each
  channel; Right from a group lands on the first channel (not the search field — Fire OS keyboard).
  **Presets (2026-11-28, owner: "save preset for multiview on all platform - up to 5 presets"):**
  header **Presets** (Android `MultiviewScreen`, computers / iPhone / Apple TV `DesktopMultiviewScreen`,
  same menu: `widgets/multiview_presets_menu.dart` `showMultiviewPresets`). A preset
  (`services/multiview_presets.dart`, `MultiviewPreset`) = channel ids + names (live only), equal screens
  (closed up) or 1 + 3 (the four places, null = empty), the screen with the sound. OK opens one: channels
  already playing keep their player (moved, no reconnect), the others close before the new ones open one at
  a time; ids missing = found by name, else left out ("N of this preset's channels weren't found"). Hold
  (`HoldToActivate`: remote repeats, mouse hold, touch long-press) = Rename… / Replace with these screens /
  Delete. 5 max: Save asks which one to replace. Opening Multiview empty (no channel, no handover) with
  presets shows the menu first. Stored per viewer in `vesper_multiview_presets` (JSON object
  `{"presets": [...]}`), live-sync key, ids remapped by sync (`_SyncPlaylistRemap._json`). Portrait phone:
  first 2 channels, equal screens. Log `MultiviewPresets:`. test/multiview_presets_test.dart.
  **Picture-in-picture (2026-11-30, .r.o.m.a.n. on Discord: "a PiP mode with up to 3 PiP's on the right overlaying
  a full screen"):** third layout after Equal / 1 + 3 (header button cycles them; computers: the Layout menu),
  remembered in `vesper_multiview_pip` (device key, like `vesper_multiview_main`), saved in presets (`pip`, left out
  of the JSON when false so older apps read equal / 1 + 3). Geometry `multiviewSlotRects(pip: [...])` (shared):
  cell 0 = the whole area, the listed small cells (1-3, those with a channel or being picked) on the right edge,
  ~24 % wide, 16:9, bottom first; no empty boxes over the picture, so **Add screen** (header / screen menu,
  `_addPipScreen`) shows the place only while the picker is open. Same 4 places as 1 + 3 (`_bigLayout`): Swap mode,
  Move to the big screen, hold OK = swap / full screen; removing the big one moves the first small one up. The
  D-pad finds small screens by no direction (they sit inside the big one's rect): `_pipKey` (both screens) =
  Right / Down from the big one -> the bottom small one, Up / Down among them, Left -> the big one, Up past the
  top -> header. Paint order: cell 0 first. Android native tiles: SurfaceViews have no order among themselves,
  so a small screen's hole reports `overlay` and `MultiviewTiles.restack` puts its SurfaceView in the media
  overlay layer (`setZOrderMediaOverlay`; the surface is made again: INVISIBLE 32 ms -> VISIBLE, ExoPlayer
  re-attaches on surfaceCreated). A swap restacks the two players that changed role (a short blink). Logs
  `Multiview: layout ...`, `DesktopMultiview: layout ...`, native `tile N over the other tiles`. Tests:
  multiview_layout_test, multiview_presets_test, desktop_multiview_test, desktop_multiview_remote_test.
  **Full-screen bar (2026-11-29):** a screen in full screen, Down = its bar (Pause / Play, skip by the Skip step,
  Audio track, Subtitles, Stream sources, Reload, Exit full screen; `widgets/multiview_bar_button.dart`). Android
  `MultiviewScreen` also arms Live pause & rewind on a live screen (`LiveTimeshift.arm(tile: true)`); computers /
  iPhone / Apple TV (`DesktopMultiviewScreen`) skip files only (mpv has no live copy). Computers / iPhone get full
  screen from the screen's hover bar (button next to Reload): mouse move / tap = the bar, double-click / Esc = back.
- **Settings > General** (`general_settings_screen.dart`): Android-only "Resume last channel at
  startup" (default on, `vesper_resume_last_channel_at_startup`) and "Show the Multiview tip"; on
  every platform a **History** section: "Clear search & channel history" (recent searches + live
  channels in History) and "Clear Movies & TV Shows history" (VOD/episode entries in the recently-
  played file + the active viewer's saved positions/durations). Active viewer only. Home
  for future small switches (candidates: start-on tab, picture fit, audio language, 12/24 h, confirm
  on exit). Channel up/down in the player is deliberately not done yet — owner wants a better
  scheme adapted to this app first.
- **Welcome prompt:** brand-new users (no playlists) get "Hey beautiful Human, Welcome to
  VesperTV" with Add Playlist / Skip for now.
- **Hide individual live channels** (per playlist, `hiddenChannels`), unhide in
  Settings > Playlist Manager > Hidden Channels. Group hiding is separate. Hold Select on a movie/
  TV group offers **Expand catalog** (full-screen poster grid), Favourite, Hide.
- **Movies/TV Shows:** hero + poster rows; hero description fetched after a 400 ms dwell and cached
  in `PlaylistManager` (shared with the detail screens).
- **Backup servers:** connect tries last-working → main → backups (one pass); live stream *open*
  failures retry other servers. Mid-stream drops do not fail over. Sticks to last-working server.
- **Palettes:** duo-tone `primary`/`secondary`; optional `highlight` is wordmark/swatch decoration
  only. `isMinimal` (Platinum) = flat black with translucent-white glass focus;
  `trueBlack` (Dark / Gold) = hand-built scheme; `vivid` (Neon Green, Aqua, Red, Blue)
  keeps the raw accent as `primary` with black text on solid accent fills rather
  than seeding it into a pastel. Red uses vermilion F45145 / crimson C52C42;
  Blue uses royal blue 4C8DFF / cobalt 2563EB. Blue replaces Habs; old `habs`
  and `green_orange` ids resolve to `blue` when read, leaving viewer storage and
  imported backups untouched. Red is separate from the existing Rosé palette.
- **Viewer profiles** (`ViewerProfile`, `ViewerProfileService`): several viewers sharing one
- **Profile cards/photos and copying Main:** see `dev-notes/profile-cards-photos.md` for
  the new create/edit flow, LAN-only avatar upload, storage/backup and copy-key table.
  device's playlists, each with their own favorites/hidden-groups/watch-history. Main's data lives
  under every *existing* unsuffixed storage key, completely unchanged — never add a step that
  rewrites Main's keys on upgrade; a second-or-later viewer's keys get `__vp_<id>` appended by
  `StorageService._vk`/`_vkp` instead (position/duration keys keep the suffix at the very end, not
  after the prefix, so `clearCache()`'s `startsWith` sweep still catches every viewer's). A
  restricted ("kid") viewer uses a *shown-groups allowlist* (`keyShownGroups`), not the blocklist
  every other viewer uses — see `PlaylistSession._loadViewerScopedState`'s doc comment for why a
  new category must default to hidden for them, not visible. Since 2026-11-23 that set is
  `_KidsHiddenGroups` (playlist_session.dart): hidden = not on the allowlist, *whether or not the
  playlist lists the group*. The old "listed groups minus allowed" let a kid's global search find
  movies left in the catalog under a renamed / dropped category, Uncategorized channels, editor
  renames and every group before the list loaded (Discord report; `test/kids_search_test.dart`).
  Allowed = an allowlist title or its editor name; own groups / NUL move titles pass (the manager
  only gives them for a channel from an allowed group). **Adult-named groups (2026-11-24, LOG-GT8TZG):**
  `utils/adult_groups.dart` `isAdultGroupName` (XXX, ADULT, PORN, 18+, +18, any case; the same words
  What's New skips in SQL) = always hidden on a kids profile, even on its allowlist (Show All, an
  allowlist from before, Vesper AI `allow_groups`, the editor name of such a group). A parent had
  pressed Show All and hidden only the TV tab's adult group; the adult movies sat in their own Movies /
  TV Shows groups. Showing one never saves it (`_applyGroupHiddenChange`), the allowed count leaves
  them out, the Groups page shows a padlock + "Always hidden on a Kids profile" (tap = why). Regular
  profiles are unchanged. Media Hub on a kids profile: every source
  is off until turned on for that profile (`ArchiveService.isKidsProfile`: no saved per-profile
  Enabled = off; a source added while it is in use is turned on for it), and the Media Hub's own
  Sources / Servers buttons ask the PIN (`ArchiveScreen._openWithPin`).
  **Which profiles get a Media Hub source (owner, 2026-11-24, `claude/source-profiles`):** people sharing
  a box want their own add-ons / Stremio account. The sources list stays shared (`vesper_archive_sources`);
  each profile's Enabled lives in its `vesper_archive_source_prefs` (per viewer). `widgets/source_profiles.dart`:
  a **Profiles** row (only with 2+ profiles) on Add a source (link field) and Import from Stremio (the
  "For" choice, default = every regular profile + the kids profile in use) and in a source's options (its
  current profiles, `ArchiveService.profilesWith`). The picker: Only this profile / Every profile / one tick per
  profile; ticking a kids profile asks the PIN unless a kids profile is in use. `setSourceProfiles` /
  `_forProfiles` write EVERY profile's Enabled (`StorageService.get/setArchiveSourcePrefsJson(viewerId:)`)
  and set the shared `enabled` to "every regular profile has it", so a profile made later gets only those.
  Prefs are written before a new source is saved (no profile sees it come and go); the kids "added here = on
  here" rule no longer overrides an explicit choice (`putIfAbsent`). An add-on already added by another
  profile is turned on for the chosen profiles (or the one in use) instead of "Already added"
  (`addSourceProfiles`, `AddonImportResult.nowOn`; Stremio's list ticks the ones off for this profile:
  `hasSourceOn`). Media servers / Trakt / Simkl: options > Profiles after connecting. Remove is still for
  everyone. Tests: source_profiles_test, source_profiles_picker_test.
  **Playlists per profile (owner, 2026-12-01, `claude/playlist-profiles`):** "I enabled two playlist on my main
  profile and they got enabled on my wife's profile": Settings > Playlists > Playlist enabled was the household
  `PlaylistProfile.enabled`. Now each viewer has an OFF list (`vesper_playlists_off` + `_vk`,
  `StorageService.get/setPlaylistsOff(viewerId:)`, synced, ids remapped in `matchSyncPlaylists`, applied live via
  `applyActiveViewer`). Shown for a viewer = `enabled` AND not on their list (`PlaylistManager._shown`,
  `isPlaylistEnabled`, `shownProfiles`); `enabled` stays "some profile uses it" = loaded, updated, guides read /
  paired, Update Content (`_loadedSessionsSorted`, `isPlaylistLoaded`). The switch = `setPlaylistShown` (the profile
  in use; on for a playlist off for everyone = on for this profile only, the others get it on their list; off on the
  last profile = `enabled` false and every list cleared, as the one switch did) + a **Profiles** row under it
  (`SourceProfilesRow`, 2+ profiles: `playlistViewers` / `setPlaylistProfiles`). Hidden for the viewer: TV tab +
  guide (in `liveViewSignature`), Movies / TV Shows, Search, Favourites, catch-up, name events, Media Hub IPTV
  copies, cast panel, expiry notice, Sports Trak preferred playlist, Vesper tools; playing one of its channels is
  refused (`PlaybackService.play`, "This playlist is off for this profile ..."; mpv: `openDesktopStream` refuses a
  playlist on the viewer's own list via `desktopPlaylistOff` = `isPlaylistOffForViewer`, set in main.dart: Top Shelf,
  Recall, anything holding a Channel). Recall leaves them out (`PlaybackService.recentLiveChannels`; mpv's run list
  `_DesktopLiveHistory` starts again on a profile switch: it was one list for the whole run). A new profile's list = every regular profile's list together
  (`copyMainToViewer`: a playlist kept for one person stays theirs). Kids allowlist unchanged on top. Household:
  Playlist Priority, channel linking, playlist editor, EPG settings. Tests: playlist_profiles_test (9).
  **Tabs + Minimalist per profile (owner, 2026-11-25, `claude/profile-tabs`):** his wife's profile turned
  Minimalist on, hid Movies / TV Shows and showed the Media Hub, and his profile had it all too: Settings >
  Interface > Tabs (Home, Live TV, Movies, TV Shows, What's New, Sports Trak, Media Hub, Recordings, Multiview)
  and Minimalist (+ its "before" snapshot) were bare device keys. Now `_vk` like the palette;
  `reloadPaletteForViewer` reloads them on a switch. `_migrateViewerTabs` copies the old device value once to
  every existing profile (marker `vesper_viewer_tabs_migrated`), so nobody's tabs change with the update; a
  profile made later starts with every tab. With 2+ profiles Minimalist leaves the device's own settings alone
  (Launch with profiles selector, Open on, Keep groups open): its hidden tabs already send that viewer's start to
  TV (`effectiveStartSection`). Still device-wide: Sports Trak off, Hide the catch-up group.
  test/profile_tabs_test.dart. `CatalogDatabase`'s own `is_favorite`
  column stopped being the favorite source of truth — `PlaylistManager` injects a live callback
  (`isVodFavorite`/`isSeriesFavorite`) instead; only write that column while Main is active.
  `ViewerProfileService.requireUnlock` is the single PIN choke point for *opening Settings at all*
  from a restricted profile; any direct, non-Settings control that can un-hide something (the TV
  live-channel long-press menu's "Unhide") needs its own `requireUnlock` check. A profile switch
  (`switchTo`) stops playback *before* flipping the active viewer id, then calls
  `PlaylistManager.applyActiveViewer`/`PlaybackService.reloadForViewer`; it only shows because
  `main.dart` wraps the home screen in `Consumer<ViewerProfileService>` keyed by the active viewer's
  id, which remounts the home screen from scratch.

- **Add Playlist > "From phone"** (test build +216, uncommitted): the TV shows a QR code; the phone
  fills `assets/pair/pair.html` and the details land in the M3U/Xtream fields (nothing is saved
  until the user presses Add Playlist). `PhonePairingSession` (`lib/services/phone_pairing_service.dart`),
  UI `widgets/phone_pair_panel.dart`. **Wi-Fi path (default):** a one-session `HttpServer` on the
  TV's private IPv4, random port, 8-char token URL `http://<ip>:<port>/p/<token>`; deliver the
  result only *after* the HTTP response is closed (closing the server force-drops the connection —
  the phone showed a failure for a send that worked). **Relay path** (button "Phone not on this
  Wi-Fi?"): QR = `kPairRelayBase/p#<sessionId>.<key>`; the phone AES-GCM-encrypts in WebCrypto
  (needs HTTPS), PUTs ciphertext; the TV polls every 2 s only while that code is shown and decrypts
  with `cryptography`. Relay server = `tools/pair_relay/` (stdlib Python, memory-only, no logs), live at
  `https://pair.vespertv.app` since 2026-10-13 (own nginx block + cert; see that folder's README).
  An HTTPS page can't call the TV's plain-HTTP LAN address (mixed content), so the two paths need
  two codes — no automatic fallback. The panel hides the Status pane and the resume pill.
- **Resume pill switch:** Settings > General > "Show the 'Hold > to resume' reminder"
  (`vesper_show_resume_pill`, device-wide, default on) → `LiveResumeHint.pillEnabled`; screens hide
  it temporarily with `LiveResumeHint.hideWhileMounted()` (Sports, the phone-pairing panel). Both
  pills check `LiveResumeHint.pillAllowed`. Hold-Right still resumes when hidden.
- **Languages (English + French 1.0.4+227; Spanish + Italian added 2026-10-14, +236, unreleased):** es.dart/it.dart mirror fr.dart's 588 keys (check with a key/placeholder diff); `{s}` plural strings are rephrased in es/it (canal/canales, giorno/giorni don't take an 's'); `trSports` has per-language words/ordinals (`_sportsLanguages`); `trPlural` treats 0 as singular only in French. `lib/l10n/l10n.dart` — English text in
  the code is the key: `tr('Settings')`, placeholders `tr('Season {season}', {'season': n})`,
  `trPlural(n, one, other)` (French treats 0 as singular), `trSports()` pattern-translates ESPN's
  English statuses/standing lines ("Final/OT" → "Fin/Prol.", "Top 5th" → "Haut 5e").
  `lib/l10n/fr.dart` (`kFr`) holds the French; a missing key falls back to English. Not gen-l10n
  on purpose: many strings live in services/dialogs without a BuildContext. Setting: Settings >
  General > Language (Automatic / English / Français), device-wide key `vesper_language`, applied in
  `main()` before `runApp` (splash is translated too). Changing it pops to home, and main.dart keys
  home on `viewerId|L10n.code` so the whole UI remounts. `Intl.defaultLocale` follows it (dates via
  `DateFormat.MMMEd()`/`jm()` are locale-aware; French gets 24 h). `flutter_localizations` (needed
  `intl` ^0.20) translates Flutter's own widgets. **Rules:** wrap every new user-visible string in
  `tr()` and add its French to `fr.dart` (same placeholders); never `tr()` a string that is also an
  id in logic (tab ids 'TV'/'Movies'/…, group 'All'/'Favorites', standings column labels, palette
  labels) — translate those at the display site (`Text(tr(tab))`). Québec French, short forms on
  narrow TV labels (MAJ, PJ/V/D/DP, NIP). Data from providers/ESPN (channel, team, league names)
  stays as-is.
- **European Portuguese (2026-11-26):** `lib/l10n/pt.dart` (`kPt`) by Ricardo Simões (GitHub PR #19, Portugal; 
  informal "tu", Portugal's terms: ecrã, ligação, fornecedor, comando, Fontes, Diferido), started from es.dart on 11-24; the 76
  strings added after that were filled in by Claude in his style (marked block at the end of the file, for his review).
  Wired like Ukrainian: `l10n.dart` (import, `Locale('pt')`, `_dictionaries`, `_ptOrdinal` `2.º`, Sports words), Settings +
  Vesper AI language pickers (`Português (Portugal)`), `VoiceInput.language` `pt-PT`. A Brazilian device (`pt`) gets it too.
  test/l10n_portuguese_test.dart (coverage vs French, placeholders, UI + scores).
- **Polish (2026-11-12, unreleased):** `lib/l10n/pl.dart` (`kPl`, machine-authored, not native-reviewed) mirrors the 2,466 keys of the other
  dictionaries; `test/l10n_polish_test.dart` checks key coverage, placeholders and plurals. Wired in `l10n.dart` (locale, `_dictionaries`,
  `_plOrdinal`, `_sportsLanguages['pl']`), the General-settings picker (`settings_catalog.dart` `languages`), the Vesper AI `language` setting
  and `VoiceInput.language` (`pl-PL`). **Plurals:** Polish has three forms (1 / 2-4 / 5+), so `trPlural` looks up `"$other#few"` in `kPl` for
  2-4 (22-24 ... but not 12-14); the plain `other` key is the 5+ form. Most count strings are written as `"Groups: {n}"` to dodge declension, and
  the English `{s}` plural marker is dropped (the Polish test ignores `{s}` after a letter). **Not Polish:** the built-in voice commands
  (`vesper_commands.dart` understands EN/FR/ES/IT/DE/EL only, so the example commands stay English in the texts) and the Media Hub stream-language
  list (`stream_languages.dart`, `archive_playback_settings.dart`). README / site still say six languages: update them when it ships.
- **Phone mode (1.0.6+232, 2026-10-14):** one APK for everything — no separate phone build
  (same `applicationId`, one updater asset, one Downloader code). `TvHomeScreen` adapts:
  portrait + width < 600 (`_compact`) shows one column at a time via an `IndexedStack`
  (`_phonePage` 0 tabs / 1 groups / 2 content, keeps scroll positions), a "← title" header, Back
  walks 2→1→0 then asks to exit; tab tap → groups, group tap → content; starts (and lands after
  rotating to portrait) on the content page. Live region in portrait = 16:9 video on top, list or
  Timeline below. Landscape phone = the TV layout; on touch/mouse (`!isTelevision`) picking a group
  moves focus into the content so the tabs/groups collapse, and tapping a collapsed strip expands
  it (`_collapsible`, wrappers always present so the column never remounts). Layout "auto" now
  always uses `TvHomeScreen`; only Layout = "Phone" still shows the old `HomeScreen` (to delete).
  Add Playlist stacks its 3 panes in one scroll page when width < 600; My Teams stacks list over
  details; Standings keeps every column and scrolls sideways on touch (TV still drops columns —
  a remote can't scroll sideways). Tested on the owner's Xiaomi (`2509FPN0BC`, 1200x2608 @480dpi,
  adb serial `4ec647bc`). Ideas not done: narrower Timeline channel column in portrait, hide the
  resume pill when the preview already plays that channel, other Sports screens in portrait,
  delete `HomeScreen`.
- **Transfer to another device (1.0.8+240, 2026-10-14):** Settings (last row) > Transfer to another
  device > Send / Receive. No account, no VPS: the sender runs a one-time HTTP server
  (`TransferSendSession`, ports 47821-47825, 10 min, one use) on its LAN IPv4. Code = 9 digits:
  last octet of the sender's IPv4 (3) + a 6-digit secret; the receiver assumes its own first three
  octets. **Two-router homes** (owner: PC on TP-Link 192.168.1.x, Formuler on Helix 10.0.0.x) break
  that assumption → after "Couldn't find the other device" the receiver offers "Type the address
  instead" (keypad gets a dot key; the sender shows "This device: <ip>"). Crypto: receiver sends an
  X25519 public key + HMAC(code); sender checks it (5 wrong → session ends), replies with its key +
  HMAC + AES-GCM payload keyed by HKDF(X25519 shared secret, code). Payload =
  `StorageService.exportForTransfer()` (every SharedPreferences key, type-tagged) minus device-only
  keys (`_transferSkipExact`/`_transferSkipPrefixes`: layout mode, legacy enabled flag, PIN lockout,
  EPG/What's New caches, full-sync timestamps). Receiving: clearCache + EPG + catalog DB wiped,
  `importForTransfer` replaces every transferable key, then `exit(0)` (services hold old state;
  a fresh start is the clean reload). Real-world size: ~0.8 MB for the owner's setup (channel links
  + hidden groups across several playlists). Tested: unit tests (round trip, wrong code, lockout) +
  Formuler → PC send. The **receive UI on a real box and the replace step on a real device are not
  yet tested** — watch for reports.
- **Transfer over the internet (1.0.14+271, 2026-10-16; relay deployed to the VPS 2026-10-16, backup in
  `/root/backup-pair-20261016-084326`, live round trip passed):** Transfer > Send
  is now the internet path (the Wi-Fi one is a "Both devices on the same Wi-Fi?" tile at the
  bottom of that screen — kept so transfers work without our relay) → pick 1 h / 24 h / 7 days → the setup (same export) is gzipped,
  AES-GCM-encrypted and PUT to the relay's **vault** (`tools/pair_relay/relay.py`, `/api/v/<id>`,
  on disk in `/var/lib/pair-relay`, ≤7 days, 8 MB/blob, 2 GB total, pruned every 5 min). Code =
  16 digits → PBKDF2 (60k) → HKDF → blob id + write token (relay keeps its SHA-256) + AES key, so
  the relay can't read it or find its code. Receive takes 9 (Wi-Fi) or 16 (internet) digits and
  picks the path by length; the download works any number of times until expiry. The sender keeps
  `{code, expires}` in `vesper_cloud_transfer` (device-only, excluded from transfers) to show it
  again with Done / Upload again (deletes the old one) / Delete now. `lib/services/cloud_transfer.dart`,
  test `test/cloud_transfer_test.dart` (runs relay.py locally). **Cloud sync later** reuses the
  vault as is: linked devices share a random master secret (`VaultKeys.fromMaster`), re-upload on
  change with a refreshed long TTL (raise `VAULT_MAX_TTL`), envelope `kind` = 'sync'.
- **1.0.15 (+284, 2026-10-16) — favourites per tab, playlist labels, phone touches:**
  - **No Favorites tab any more** (`_tabs` = TV / Movies / TV Shows). Movies/TV Shows group column:
    What's New, **Favourites**, All, groups. Favourites (`_showFavorites`, same lifecycle as
    `_showWhatsNew`) shows starred titles (one row per playlist, "Favourites · name", pseudo-group
    title `__favorites__` so it reuses the row key / first-poster node machinery) then only the
    favourited groups (" · playlist" suffix when mixed). TV's Favourites entry =
    `PlaylistManager.favoriteLiveChannelsWithGroups` (starred + every channel of a favourited live
    group, per playlist). Owner rejected "pin favourited groups to the top of the list" — keep
    favourites behind the one entry.
  - **Playlist labels** with 2+ playlists: Search result cards (`PosterCard.sourceLabel`), TV
    Favourites live list (`_PlaylistDividerRow` inside the first row's item, so row indexes stay),
    Timeline guide (gold tag inside the channel cell, `_playlistTagFor`, never an extra row).
  - **12/24 h clock** (Settings > General, `TimeFormat` in `lib/utils/time_format.dart`, device-wide,
    default 24 h); every time display goes through `TimeFormat.hm/dateTime/dayTime`.
  - **Splash greeting bank** (`lib/utils/splash_greeting.dart`): 15 compliments (owner: positive
    reinforcement, not jokes), cycled one per cold start, index in `vesper_splash_greeting`
    (device-only). Add one = one line + fr/es/it.
  - **Phone:** search icon in the phone header bar; tapping the video in `PlayerScreen` toggles both
    bars on any touch device (`_touch` = `!isTelevision` — `_isTvLayout` is true for a phone held
    sideways, that hid the top bar); hidden top bar ignores taps; **rotate** button in the top bar
    (`_toggleRotation`, forces landscape/portrait without the system lock, released on leaving). Owner
    wants it in the top bar, not floating. Browse posters on Android touch: tap = preview in the hero,
    tap again / double tap = open (`PosterCard.tapToPreview`, Windows already did this).

- **Subtitles & add-ons (1.0.18+309, 2026-10-18; Windows since +336 — `widgets/desktop_subtitles.dart`:
  media_kit tracks + add-on files loaded as data, `Video` draws them, same per-series memory via
  `SubtitleTracks.seriesChoiceFor`):**
  - **Embedded tracks:** the vendored plugin's `SubtitleBridge.java` (see CLAUDE.md §9) lists text
    tracks (PGS/VobSub/DVB image subs skipped) and selects one; cues arrive on an EventChannel and
    `widgets/subtitle_overlay.dart` draws them over `PlayerScreen` (bottom 48, tags stripped). Text
    tracks start **disabled** on every player (Multiview, live). Dart side: `services/subtitle_tracks.dart`
    (`SubtitleTracks`, `languageName`). The player id is the controller's `textureId`
    (`SubtitleTracks.playerIdOf`, the one place with the visible-for-testing ignore).
  - **Online (add-ons):** `services/addon_service.dart` — Stremio protocol, **subtitles resource only**
    (stream add-ons, debrid ones included, go in Media Hub sources instead). Settings > Add-ons (`screens/settings/addons_screen.dart`,
    hidden on Windows) lists the official OpenSubtitles v3 add-on **off** by default; users can add any
    subtitle add-on by manifest link (hold OK = remove). Title → IMDb id via Cinemeta search
    (keyless; Xtream movies `xt_vod_` + episodes `xt_ep_` only; episode = `tt:season:episode` from the
    `S{n}E{n}` name prefix, series name/year from `channel.group`). Downloaded SRT/VTT goes through
    `controller.setClosedCaptionFile` (`SubtitleTracks.useExternal`); the overlay then draws
    `value.caption`. Results sorted app language, English, rest.
  - **Memory:** last 3 online languages (`addOnlineSubtitleLang`) shown in the Subtitles list as
    one-press "Online" entries. A choice made during an episode is saved per series
    (`SubtitleTracks.rememberForSeries`, key `playlistId::group`) and reapplied on every later episode
    by the overlay (`applyForSeries`: same language + label for embedded, first add-on match for
    online); Off forgets it. Movies never auto-apply (owner).
  - **Subtitle sync (2026-12-05, Discord suggestion, `claude/sub-sync`):** the player's Subtitle sync tile
    (id `subtitle_sync`, after Audio sync; phones: the pill's Audio & subtitles page; computers: Subtitles >
    Subtitle sync, also on every platform's Subtitles menu) opens `widgets/subtitle_delay_adjuster.dart` (Audio
    sync's dialog: Left/Right 0.1 s, a hold 0.2 then 0.5 s, +/- and Reset for touch, ±10 s). Positive =
    subtitles later. **Kept per title** (owner): `services/subtitle_delay.dart` `SubtitleDelay.keyOf` = the
    series key (`SubtitleTracks.seriesKeyOf`) for episodes, `title:<id>` for a movie, `live:<id>` for a live
    channel (its `cu_` catch-up maps to it); anything else starts at 0, 0 forgets the title. JSON
    `vesper_subtitle_delays` per viewer, last 300 titles, in memory once per profile (the bar asks on every
    rebuild), saved 600 ms after the last change or when the dialog closes; device-only like the audio delay
    (`_transferOnlySkipPrefixes`: not transferred or synced, a backup keeps it). The tile shows while picked
    subtitles are on (`SubtitleTracks.trackOn` from `select`, or `externalFor`) or the title has a delay;
    `opt:subtitle_sync` for the remote's arrows. **Android:** `PlaybackService` checks on every notify whether
    the title or controller changed and sends the title's delay to the vendored `SubtitleDelay.java` (a
    `ForwardingRenderer` around the stock `TextRenderer`, which is final: every position it gets is the
    playback position minus the delay; one static value for every player, like `AudioDelay`; CLAUDE.md §9) and
    to the controller for a downloaded file (`SubtitleDelay.applyToCaptions`: video_player_hdr looks the
    caption up at position + offset, so the offset is the negative delay, its doc comment says the opposite;
    set twice because `setCaptionOffset` looks up with the old offset). The audio delay shifts the clock both
    follow, so they add up. A change while playing: earlier = the renderer catches up at once (cues inside
    the jump are skipped); later = a cue on screen that now starts after the position is taken off and shown
    again when the position gets there (cues already over are not shown again); CEA-608 captions keep their
    text. Live: earlier only as far as the stream is buffered. Multiview tiles: 0 (no button there).
    **mpv (Apple TV, iPhone, computers):** `openDesktopStream` sets `sub-delay` to the title's delay on every
    open (mpv keeps the option between files), `desktopSubtitleDelayChanged` (a `SubtitleDelay` listener,
    main.dart) reaches every tracked player showing that title. AetherEngine has no subtitle delay yet (tile
    and menu item hidden there): the apple session's.
  - Audio: no "audio add-ons" exist (the protocol has catalog/meta/stream/subtitles only); other-language
    audio has to be in the provider's file — the Audio track picker shows it (verified on a
    French/English MobLand file).
- **Player bar (1.0.18):** one row — title left, buttons centred (capped at 60 % width, scale down,
  `VisualDensity.compact`), badges + time right; VOD seek bar above it is 24 px. The old
  chevron-revealed second row is gone (`showMore`/`onToggleMore` now only mean "fullscreen caller").
  Down opens the bar **with Play/Pause focused** (`PlayerScreen._focusBottomBar`, `playFocusNode`).
  Picker sheets (audio, subtitles, online results, Recall) use `TvMenuTile` (ListTile showed a pastel
  focus fill on TV). OK with no bar focused on a live channel toggles the CH+/- info card (4 s,
  45 % black).


## Next episode air date (Codex, unreleased)

The shared series detail header (IPTV and Media Hub, narrow and wide) shows the earliest known
upcoming episode as `Next episode: SxxEyy · date`, or a date alone when numbering is missing.
`NextEpisodeAirDate` is non-focusable; queue order, Play/Resume, watched marks and season controls
are unchanged. A future airing is schedule information, not a promise of a playable stream.

`EpisodeAirDateService` prefers the episode air dates already in `SeriesDetails`. Without a usable
future date, a known TMDB series id can use the user-configured TMDB key and `/tv/{id}`
`next_episode_to_air`; a known IMDb id can use the existing Cinemeta `/meta/series/{id}.json` videos.
No name search, guessing, embedded key, provider URL/credential forwarding or watch-state request.
Missing identities, dates or metadata failures hide the line without blocking playback.

Calendar-only dates include today because their airing time is unknown; ISO timestamps compare
instants and display their local calendar date. Invalid dates/placeholders are dropped. The cache
is bounded to 128 identities, six hours positive / ten minutes empty, reselects the next episode
as time passes, and shares in-flight requests. Late responses cannot replace another show.
EN/FR/ES/IT/EL text; dates follow the selected UI language.

Reference schemas: https://developer.themoviedb.org/reference/tv-series-details and
https://github.com/Stremio/stremio-addon-sdk/blob/master/docs/api/responses/meta.md
Fixtures and widget checks: `test/episode_air_date_test.dart`. Real-device check pending;
IPTV without future metadata needs a known TMDB id plus the existing user TMDB key.


## Media Hub movie resume source (Codex, 2026-10-23; unreleased)

- `archive_playback.dart` records the selected movie stream through
  `ArchiveResumeSource`. Resume with an unfinished saved position reuses that
  choice from the freshly fetched stream list instead of reopening the picker.
- Match the same add-on and exact URL fingerprint first, then a unique full
  name/title fingerprint (allows refreshed signed Debrid/TorBox links). Never
  guess from quality alone or choose a different file silently.
- Resume probes the fresh selection with a one-byte range GET, following redirects
  once and passing the resulting URL to either platform's player. Missing,
  ambiguous or unreachable selection falls back to available choices; an HTTP
  failure is excluded. A sole alternative plays, multiple alternatives use the
  existing picker, none uses the existing no-playable-stream message.
- Store hashes only, never signed URLs, source manifest credentials or file labels.
  Keys contain the same channel id as progress and use the viewer suffix, so Media
  Hub transfer exclusion and viewer deletion also cover them.
- Original selections from older builds were not saved: choose once after this
  change. Play from beginning / completed titles keep normal source selection.
  Movie progress ids and episode/auto-next behavior are unchanged.
- HTTP reachability cannot promise codec support or detect every provider's
  successful-HTTP placeholder clip. Existing player/ArchiveReadyWatch handles
  errors/clips after startup. No real-account/native playback verified here.


## Per-profile theme colours (Codex, 2026-10-24; unreleased)

- `StorageService.getPaletteId`/`setPaletteId` use the viewer suffix. Main keeps
  the original `nox_palette_id` key unchanged; other viewers have independent keys.
- `StorageService.init` snapshots the old shared palette into existing non-Main
  profiles once, preserving explicit profile palettes. The migration marker travels
  with backup/transfer; importing an old backup removes it and migrates next launch.
- New profiles start with the normal default (Platinum), including when copying
  Main's lists/history. A missing viewer palette never falls back to Main's colour.
- `ViewerProfileService.switchTo` invokes its `onViewerChanged` callback after
  saving the active id and reloading playback, before announcing the switch.
  main.dart wires `AppPreferences.reloadPaletteForViewer` to rebuild the app theme.
  Device settings and avatar colours are unchanged; no playlist/network reload.

## Cinemeta catalog visibility (Codex, 2026-10-24; unreleased)

Settings > Media Hub sources > **Show Cinemeta catalog**, on by default. Off
hides the automatic Popular / New / Featured rows attached to stream-only
Cinemeta sources, their genre choices and catalog search results. Custom
catalogs, tracker lists, Favourites and Recently watched remain available;
stream-only add-ons stay enabled to play IMDb titles from catalog/list add-ons.
Cinemeta metadata (posters, movie details, episode lists) remains available.
The setting is shared like Media Hub sources, persists across restarts and
travels with Media Hub data in backup/transfer. Toggling clears current search
and genre filters and applies immediately; enabling refreshes catalog rows.
Regression: `test/archive_cinemeta_catalog_test.dart`. Not built or box-tested.

## Wide cards (2026-11-08, Claude, `claude/wide-cards`)
Settings > Interface > Tabs > **Wide cards** (`AppPreferences.wideCards`, key `vesper_wide_cards`, device
look, off by default; AI settings key `wide_cards`). TV home Movies / TV Shows rows (category, Continue
Watching, watch list, favourites) become 16:9 cards 1.1x taller than posters (`_wideBrowseCards`,
`_browseScale` in tv_home_screen.dart; portrait phones keep posters). `PosterCard.wideStyle`: the
backdrop (`anyBackdropUrl`), else the poster on the left over a 24 px decode of itself (soft blur, no
filter) + dim. Visible cards without one ask `WideArtQueue` (utils/wide_art_queue.dart: after 450 ms on
screen, 2 at a time, newest first, cancelled when scrolled away, a miss never re-asked per session):
movies = `getHeroVodDescription` (get_vod_info, backdrop saved to the catalog DB), shows =
`getHeroSeriesDescription` (most panels already send it in get_series). M3U movies: poster style only.
The Expand catalog grid follows it too (`GroupCatalogScreen._wide`, sizes `PosterCard.wideStyle*`).
Not yet wide: Media Hub rows (fixed stride math + its own focused wide card), Search.

## Data pool overlay (2026-11-29, Claude, `claude/stats-overlay`)
Owner, after davidbenWered's provider sent a 6 Mbit/s episode at 4.5 (LOG-8JJQCQ): "a download speed and data
overlay so users can see how much they are actually downloading. Also the stream data request and what the provider
is giving ... tick some parts of the data pool to keep as an overlay ... 4 corners and ... transparency ... similar to
a RTSS overlay". Settings > Advanced > **Data pool overlay** (folding section): on/off, Overlay corner (4), Overlay
transparency (0 / 25 / 50 / 75 / 100 % of the black background; 100 = text with a shadow), one toggle per line
(`utils/data_overlay_options.dart`: download, need, data, buffer ticked by default; video, audio, dropped, reconnects
(Android only)). Device keys `vesper_data_overlay*`: transfers / backups keep them, sync never (each box its own).
- `services/stream_meter.dart` (`StreamMeter`, pure Dart, tested): Download speed = bytes over the last 5 s; Data used
  = Android's network byte counter since the player opened / mpv's `cache-speed` added up (gaps > 3 s not counted);
  Stream needs = the file's average (movie / episode with size + duration), else **measured** = bits per second of
  stream that arrived (played while playing + what the buffer gained, last minute, 10 s minimum, buffer drops left
  out: works for live MPEG-TS, which declares nothing), else the declared bitrate (HLS BANDWIDTH). mpv: `video-bitrate`
  + `audio-bitrate` (its own packet measure) when there is no file average.
- `StreamReading.slow` (Download speed in amber): the 30 s average under 90 % of Stream needs after 20 s of samples,
  never while a movie / episode rests on a full buffer (StatsBridge `loading` false / mpv `demuxer-cache-idle`; not live: HLS waits between segments), which also
  appends "buffer full". Read-ahead connections show as "· N connections".
- `widgets/data_pool_overlay.dart`: `DataPoolOverlayPanel` (Table of label / value, tabular figures, 12 px on phones,
  14 elsewhere), `AndroidDataPoolOverlay` (StatsBridge `getStats` once a second; new keys `loading`, `bitrate`,
  `codecs`, `audioMime`, `audioCodecs`, `audioChannels`, `audioBitrate`), `DesktopDataPoolOverlay` (only the mpv
  properties the ticked lines need). `DataPoolOverlay.positioned` = an AnimatedPositioned the players place under
  their bars: Android `PlayerScreen._dataOverlayTop/_dataOverlayBottom` (under the touch top bar, under the clock in a
  top-right corner, above the measured bar / options row `_optionsRowKey`), `DesktopPlayerScreen._dataOverlay` (same
  lift as the Data pool card). Not in PiP or the guide preview; Multiview has its own switch (Stream info, below).
Same day, owner: "only have it shown when it's On in the settings. Also add a size % alongside the transparency":
**Overlay size** (75 / 100 / 125 / 150 / 200 %, `vesper_data_overlay_size`, scales text + padding) and a player
**Hide overlay / Show overlay** button shown only while the Settings switch is on (`vesper_data_overlay_shown`, device,
default shown, never synced; `AppPreferences.dataOverlayVisible` = switch && shown && a line ticked): Android options row
tile `data_overlay` (so `opt:data_overlay` for Remote buttons), the phone pill's More (`PlayerControls.onToggleDataOverlay`),
computers' bar button + **O** key, Apple TV options tile, iPhone pill More. The button never changes the Settings switch, so
it doesn't disappear when used.
Tests: test/stream_meter_test.dart (24), player_touch_layout_test (+1). Not box-tested.
**Rebuffers** (GitHub #32, ajama-1984, 2026-12-02; owner: "You can implement issue #32"): the times the picture
stopped to buffer on this channel / file and their total time ("2 · 3.4 s"; 01:15 past a minute), counted for the
whole session (not only while the overlay or card is open), on the overlay (id `rebuffers`, ticked by default, under
Buffered) and both Stream info cards. Rules on both players: from the stream's first real playback (never its first
load / the Live buffer fill), never a seek's wait or 2 s after it, never while paused (a pause during a stall stops
its time); counted when the stall starts, its time includes a stall still going on.
- Android: vendored `VideoPlayer.sessionStalls` / `sessionStallMs()` (the `stallCounter` listener: STATE_READY arms
  the session; BUFFERING with playWhenReady and no seek within 2 s = one; `onPlayWhenReadyChanged(false)` ends the
  time), reset by a native zap (`replaceNativeStream` keeps the player); StatsBridge `rebuffers` / `rebufferMs`. A new
  player (most channel changes, each catch-up request) starts at 0 by itself. The Send-log `stalls` / `lastStallMs`
  are unchanged (they run on across zaps).
- Computers / iPhone / Apple TV: `services/rebuffer_count.dart`: `RebufferCount` (pure rules, tested) fed by
  `MpvRebuffers` (kept per player with `RebufferCount.attach`; the overlay and cards read `RebufferCount.of(player)`,
  any player object, so another engine attaches its own count): mpv `core-idle` (no = playing: arms the session), `seeking`,
  `paused-for-cache` (the underrun itself) through `NativePlayer.observeProperty`, media_kit `stream.playing` for
  pauses. media_kit's `buffering` is not used: it also goes on at every file start and with `core-idle` while seeking.
  `openDesktopStream` calls `MpvRebuffers.begin(player, channel.id)`: another channel = 0; the same one (recovery
  reopen, a catch-up jump) carries on.
Tests: VideoPlayerTest `rebuffersCountStallsAfterTheFirstReadyWithoutSeekWaits`, test/rebuffer_count_test.dart (8).
Not box-tested.
**Multiview: Stream info on every screen** (AMD, Discord #suggestions "Option for stream info when using multiview", Planned;
owner 2026-12-06: "This is for a data pool / stream info on a multiview screen"): the overlay's ticked lines on each Multiview
screen, with that screen's own player's numbers. Its own switch, separate from the full-screen player's: `vesper_data_overlay_multiview`
(`AppPreferences.dataOverlayMultiview`, device-only like the other overlay keys, in `_syncSkipExact`, off), turned on / off by
Multiview's header button **Stream info** (gold while on; Android + Apple TV headers, computers' header row; not on a portrait
phone's header), each screen's OK menu **Show stream info / Hide stream info** (Android, Apple TV, phones' tap menu) and
Settings > Advanced > Data pool overlay > **Stream info in Multiview** (the corner / transparency / size / lines rows show when
either switch is on). Same lines, corner, transparency and size as the overlay.
- `widgets/data_pool_overlay.dart` `MultiviewStreamInfo`: the box in the overlay's corner of one screen, text size from the
  screen's height (`fontSizeFor`: height / 24 in half steps, 9-14, then the Overlay size %), shrunk to fit (`FittedBox`
  scaleDown inside the room left), 6 px from the edges, under the name bar at the top (28 px), above the sound badge bottom
  right (34 px), above a full screen's bar while it shows (`barLift` 96). `DataPoolOverlayPanel.fontSize` (null = the
  player's 12 / 14) passed through `AndroidDataPoolOverlay` / `DesktopDataPoolOverlay`.
- Android `MultiviewScreen._streamInfo` (an `AndroidDataPoolOverlay` per playing, initialized screen: StatsBridge
  `getStats` once a second per screen, besides the 10 s Send-log poll) -> `MultiviewCellTile.info`; computers / iPhone /
  Apple TV `DesktopMultiviewScreen._streamInfo` (`DesktopDataPoolOverlay` per screen's mpv player) -> the Apple TV tile, the
  computers' grid cell and full tile. `MultiviewCellTile` now always wraps the picture in one Stack (picture first): a badge
  or the box coming and going never re-parents the video view. Settings read in build (`watchMultiviewInfo`: `select`
  asserts inside the grid's LayoutBuilder). Log `Multiview: stream info on|off` / `DesktopMultiview: ...`.
- `MultiviewHeaderStrip` (Android, Apple TV and the computers' / iPhone's headers): the buttons and the sound hint (computers:
  or Swap mode's pill) scroll as one strip when the bar is too narrow (the test font overflowed it by 50 px at 1280 wide with
  Stream info added; a portrait iPhone overflowed even before; a button past the edge stayed focusable unseen); the remote's
  focus scrolls a button into view, the hint goes last.
- 4 strings x 8 languages; remote.html (Multiview rows + Data pool overlay row) + guide.json. test/multiview_stream_info_test.dart
  (10: box size / place, the picture kept, Android Multiview menu on / off with the screen's player polled, Settings rows,
  Apple TV / computers header button, portrait iPhone and narrow TV headers). Not box-tested; mpv side only in widget tests (no player there).

## Radio screen (2026-12-02, Claude, `claude/radio-screen`)
Owner: "a *radio screen saver* for when people just listen to radio channels without image. Right now it's just the
previous video that just freezes" (chose it over dimming the UI). Android's native-surface zap keeps one player and
surface, and mpv's texture keeps its last frame, so a stream with sound and no video track left the channel before's
last picture up.

- **Detection** (`services/radio_detect.dart`): Android = a StatsBridge sample with an audio format and no video format
  (`mime` / `height` absent; a video format without a size still counts as a picture); mpv = `current-tracks/video/id`
  empty + `audio-params/channel-count` > 0, skipped while `vid=no` (the Apple TV plane turns the picture off during a TV
  mode switch). `RadioWatch`: 3 readings a second apart turn it on, one with a picture turns it off. Only polled while
  playing and the ticker is on.
- **Where:** Android `RadioLayer` in `VideoPlayerPane`'s Stack over the picture (`fullScreen: true` from PlayerScreen
  outside picture-in-picture; previews compact); names `PlaybackService.liveChannel`, no guide lines in catch-up.
  Computers / iPhone / Apple TV `DesktopRadioLayer` inside `PlaneVideo` (full = `fit != null`), channel from
  `desktopChannelOf(player)` (an Expando set by `openDesktopStream`). Multiview tiles unchanged.
- **Screen** (`widgets/radio_screen.dart`, `RadioScreen`): black, logo (`memCacheWidth` only, radio icon fallback), name,
  Now / Next from the guide, 5 level bars (4 fps, not the real sound: neither player hands the app audio samples) and the
  clock. Full screen: drifts to a new place every 30 s (6 s glide), dims to 15 % after 2 min without a key / tap / mouse
  (a HardwareKeyboard handler that returns false + a global pointer route: keys still reach the player). IgnorePointer +
  ExcludeFocus. Previews / under 640 px wide: logo, name, "Radio".
- Send log: `Radio: "<name>" plays without a picture: radio screen` / `... shows a picture again`.
- 1 string ("Radio") x 8 languages; remote.html "A radio channel" + guide.json. test/radio_screen_test.dart (10).

## Connection check (2026-12-02, Claude, `claude/connection-check`)
Critical (#suggestions "Track connections": "when there are multiple playlists, if the total connections are already in use
for the provider and you attempt to open a new one, drop down to a different provider"). Owner: "I don't want to slow 90% of
the users experience for one request" -> "Build ... behind a toggle in playback - call it: connection check / and add a
description. Also ... show active connections for a server with 5 and if 2 people are active on it".

- **Settings > Playback > Live TV > Connection check** (`vesper_connection_check`, device-only, in `_syncSkipExact`, off).
  Off = `ConnectionCheck.pick` returns at once: nothing asked, nothing looked up.
- **Why ask first:** a refusal was already covered (the open fails -> backup servers -> "Switch to another copy", cross-playlist
  on by default). Many panels instead cut the OLDEST stream, so the other TV dies while the new channel plays: only asking
  before opening helps there.
- **`services/connection_check.dart`:** only for a live channel (not catch-up / trailers: `transientPlayback`), on an Xtream
  account with a known limit (`ConnectionAccount.limited`: `PlaylistManager.connectionAccountOf`, key = server host + user
  name, so two playlists on one login share it), not behind Tuliprox / Dispatcharr (`serverInMiddle`: their counts aren't
  the provider's), and only when another account has a copy (`PlaylistManager.failoverCandidatesFor(crossPlaylist: true)`).
  Asks `XtreamApiService.connectionStatus` (`user_info.active_cons` / `max_connections`, every device on the account), 0.8 s
  cap (no answer = opens as usual), answer kept 15 s. Room = max - others - this device's other streams, where others =
  active - this device's streams at the answer (`myStreams`: Android `RecordingService.streamsInUse`, mpv
  `desktopStreamsByPlaylist`) and the stream this open replaces is free (`replacingPlaylist`: the check runs while it still
  plays). Full = the first copy on an account with room; else an unlimited one (not asked); else an M3U / in-the-middle copy
  as a last resort; else opens as usual. The channel keeps id / name / guide (`copyWith(url, httpHeaders)`); TopNotice
  "{full} is full ({active} of {max} in use): playing from {other}".
- **Hooks:** Android `PlaybackService._playChannel` (after the recording question, before teardown) and
  `MultiviewScreen._assign`; computers / iPhone / Apple TV `openDesktopStream` (main, mini player, Multiview, recovery).
- **Playlist Manager:** "In use now: 2 of 5" / "3 (no limit)" under Max connections (`ConnectionCheck.inUse`, asked when
  the page opens, shares the 15 s answer; orange when full; nothing when the provider doesn't answer).
- Send log: `ConnectionCheck: <playlist> N of M in use: room for "<channel>" (X ms)` / `...: "<channel>" plays from
  <playlist> (<copy>, X ms)` / `<playlist> didn't answer in X ms: "<channel>" opens as usual`.
- **Playlist selector badge** (owner: "a green number when there is free connections and a red number when it's maxed
  out"): the groups column's Jump to playlist menu shows `ConnectionBadge` at each row's end (`RollDownMenuItem.trailing`):
  "2/5" green, "5/5" red, "3/∞" green with no limit; asked when the menu opens (`inUse`, 15 s answers), filled in when the
  provider answers (the menu never waits), nothing for M3U / no answer. Works whether Connection check is on or off.
- **Multiview's channel picker** (owner: "a cue in multiview ... when adding a channel ... beside the playlist name ... the
  same kind of 1/4 cue in small"): each channel row's right side = `ConnectionSourceTag` (the playlist's name with 2+
  playlists shown, then `ConnectionBadge(small: true)`), Android `_ChannelPickerScreen` before the resolution tag and
  computers / iPhone / Apple TV `_ChannelPickerDialog`. `ConnectionCheck.inUse` shares one request per account
  (`_asking`): every row of one account = one player_api call, then the 15 s answer.
  **2026-12-03 (owner, Apple TV 1144: "I don't see the connection check in multiview"):** those two lists are only
  Search and add. OK on an empty screen / Change channel / Add screen open the guide-style picker
  (`SportsModeLivePanel`) on both Multiviews: its channel rows now carry the same tag (`showConnections: true`, Sports
  Trak's panel has none).
  Same day (owner: "the same playlist option/jump from the main guide so a user can skip to the next playlist to add a
  channel there"): with 2+ playlists that picker's groups column has a **Playlists** row under Favourites; OK = "Jump to
  playlist" (`showRollDownMenu`, groups count + `ConnectionBadge` per playlist in Multiview), the pick puts the cursor on
  that playlist's first group. Sports Trak's panel gets the jump too, without the badges. No Hide / Show there.
- **This device's own streams are counted now** (2026-12-03, same test: Blcktv "3/3" red in the Playlists menu after
  leaving Multiview, only the preview playing): `inUse` = the others' streams from the provider's last answer + this
  device's streams at the moment (`_counted`, as `_room` already did for `pick`), so a stream this device closed within
  the 15 s stops counting. On mpv a stopped player kept counting until its dispose (`_streamAccounts`):
  `forgetDesktopStream` drops it when the full-screen player stops for Multiview, when Multiview's screens stop on Back,
  and when a stream is refused (DRM / playlist off). Send log per answer: `ConnectionCheck: <playlist> answered N of M
  in use (this device: K: Blcktv x1)`; a provider still counting closed streams shows there as N > K + the others.
- 8 strings x 8 languages; remote.html row + guide.json. Tests: connection_check_test (12), connection_badge_test (5).
  Not box-tested.

## Search: Row / List per category (2026-12-02, Claude, `claude/search-lists`)
Owner: "I'd like to improve our global search too. Especially channels. A single row isn't great. Maybe add the options to view
each categories as List and for channel show the EPG similar to the Live view guide"; chose a switch per category, Live TV as
a list by default.

- **Each heading** (Live TV, Movies, TV Shows, the Media Hub's two) has a count and a **Row / List** switch
  (`SearchViewSwitch`, widgets/search_list_tiles.dart); remembered per viewer in `vesper_search_views` (`live:list,movies:row`,
  `StorageService.getSearchViews`); every category opens as a row (1140 had `live` = list; owner on 1140: "for channels row
  should be default actually otherwise you can't see any other content").
- **List lines** (`SearchListTile`): channels = `SearchChannelTile` (logo, name, playlist, now + progress bar, Next HH:MM title:
  the Live view's line, `EpgService.getCurrentProgram` / `getNextProgram`); movies / shows / Media Hub = `SearchTitleTile`
  (poster, title, rating · quality · N sources). OK opens, hold OK = the card's hold action (`HoldToActivate`), at most 150 per
  list (`_listMax`, then "Showing 150 of N: type more to narrow it down").
- **One flat lazy list** (`_buildResultRows`): each category's heading, then its card row or its lines, so a long list costs
  only the lines on screen (cache extent 600 px keeps the next line built for Down).
- **Remote** (`_moveRowFocus` / `_enterZone`): in a list Up / Down walk its lines; Up past the first = its switch, Down past
  the last = the next category; arriving from below lands on a list's last line. Up from a card row = its switch (owner on
  1140: Movies' / TV Shows' switches out of reach), Left on a line / at a card row's start = the switch too
  (`_keepInRow(atStart:)`); on the switch OK flips, Down = the first result, Up = the category above. The search field shows a
  gold ring while the remote is on it on TV (`focusedBorder` while read-only: Up "landed nowhere" on 1140). Lines scroll
  with `Scrollable.ensureVisible` jumps (keepVisibleAtEnd / AtStart by direction; the first line shows the heading).
- 3 strings x 8 languages; remote.html "Search channels" row + guide.json. Tests: test/search_lists_test.dart (4);
  global_title_search_test + search_source_menu_test pinned to the row view (written for the cards). Not box-tested.

## External player: per stream + automatic (2026-12-03, Claude, `claude/external-player`)
Discord: a NordVPN user (ESPN blocks VPN servers, so Sports Trak failed) wanted VesperTV left out of the VPN (split
tunnelling) while the video still goes through it in another player app. Owner: "easier job for us to allow external
player than maintaining our own", then "per stream (channel movie etc) - open in external player ... either *launch all
streams* (through a setting that says so) in external player or only selected one. When this is on. The player menu option
bar has a: external player button". Android only (everything is hidden elsewhere: `ExternalPlayer.onAndroid`).

- **Settings > Playback > Player:** **Player app** (always on Android): Ask each time (Android's chooser) or one of the apps
  Android lists for a video link (`vesper_external_player_app` = package, '' = Ask each time chosen, missing = never set:
  "Not set", works as Ask each time; `_label` = its name). **Open in the external player automatically**: Off (default,
  only the streams the viewer picks) / Live TV / Movies & episodes / Everything (`vesper_external_player_mode`). Device-only:
  the `vesper_external_player` prefix is in `_transferOnlySkipPrefixes` (never transferred or synced, a backup keeps it).
  The app list is asked each time a Settings screen opens (`_RecordingVolumes.initState` -> `ExternalPlayer.loadApps`).
- **One decision** (`services/external_player.dart`): `ExternalPlayer.kindOf` (live = `isLive`, Media Hub Live TV, catch-up
  `cu_`; else movie / episode; null = always here: trailers `transientPlayback`, recordings `rec_`, DRM
  `StreamDrm.headerKey`, files `/`, `file:`, `content:`, VesperTV's loopback links such as usenet sessions, no link).
  Automatic: `shouldHandle(channel, mode, android:)` / `wants`; per stream: `canOpen` (Android + `kindOf`). `handOff(channel,
  {force, from})`: true = the other app took it, false = VesperTV's player as before; `force` = the viewer's pick (mode
  ignored, every other check kept), `from` = start there (the player tile).
- **handOff:** Media Hub Live TV link resolved (`resolveLive`); Kotlin `check` (picked app still installed and takes this
  link, else APP_GONE / CANT_OPEN / NO_APP: TopNotice "... Playing in VesperTV." and the caller plays it here, nothing
  stopped); the recording question (`PlaybackService.confirmOpen`); the preview / mini player stops (`playback.stop()`: one
  provider connection, a movie's place saved); start = `from`, else the saved place for movies / episodes (not a Trakt /
  Simkl fraction) or the preview's position for catch-up; the recorder's tee link when that channel records (`openUrlFor`);
  `LiveStreamFormat.urlFor`. Completes when the other app closes: History / Continue Watching (`recordWatched`), last channel
  for live, and for movies / episodes position + duration (a 0 never wipes; MX's `playback_completion` = the end), Tuliprox
  VOD progress, Trakt / Simkl start + stop (80 % = watched).
- **Kotlin** `ExternalPlayerBridge.kt` (channel `vespertv/external_player`, request 4714): `apps` (queryIntentActivities
  VIEW + `video/*` on http / https samples, VesperTV left out), `check`, `open` (ACTION_VIEW, a picked app launched by its
  activity: MX Player only returns a result for http(s) links then; Ask each time = `Intent.createChooser` +
  EXTRA_EXCLUDE_COMPONENTS for VesperTV's own on API 24+). Extras: `title`, `headers` String[] k, v... (MX; the playlist's
  headers + VesperTV's User-Agent when it has none), `position` Int ms (MX / Just Player read an Int, VLC getLong then
  getInt), `return_result`. Results: MX / Just Player `position` / `duration` (Int) + `end_by`. `onResume` with a hand-off
  still open = back without a result. Sources in the file's header. Manifest `<queries>`: VIEW + `video/*` (alone, http, https).
- **VLC (owner's Homatics, VLC 3.7.2, APKs 1156-1161):** through its link handler (StartActivity, for a result) VLC
  relaunched its player twice and closed it ("the app flashed but VLC doesn't play it"); its VideoPlayerActivity is singleTask
  + finishOnTaskLaunch, and opened for a result it landed in a new task beside VLC's own (VLC already open): VLC's
  PLAY_FROM_VIDEOGRID then opened a second player there and both stopped. Now (`ExternalPlayerBridge.vlcPlayer`, `open`)
  VideoPlayerActivity directly, NEW_TASK + CLEAR_TASK, `startActivity` (no result: Android cancels a new task's result
  anyway), `position` as a Long; owner-confirmed on 1158 (channel + movie). VLC kept no resume point for the stream either,
  so **`VlcProgressWatch.kt`** (1161) connects to VLC's PlaybackService as a MediaBrowser (vlc-android `onGetRoot` answers
  every caller once VLC may read storage: All files access / media permission) 2.5 s after the launch, follows its media
  session (title = the `title` sent or the first title shown, `METADATA_KEY_DURATION`, PLAYING / PAUSED / BUFFERING time +
  rate; STOPPED at 0 never counts) and `onResume` answers `{position, duration}` = MX's result shape for `_afterPlay`. Log
  `VesperExternalPlayer: VLC session followed` / `VLC stopped at N s of M s`; owner-confirmed on 1161 (UglyDolls, "Resume
  · 71 min left" = 1077 s of 5246 s). VLC refusing the connection = `vlc: refused` in the answer -> Dart TopNotice once
  (`keyExternalPlayerVlcTold`, device-only by the `vesper_external_player` prefix; never for live) "VesperTV couldn't see
  where VLC stopped ... allow VLC's storage access"; Settings > Player app's help adds the VLC sentence (storage access +
  passthrough) while VLC is the chosen app (`ExternalPlayer.vlcPackage`). No sound in VLC on the Homatics (its own decoder,
  `too low audio sample frequency (0)`): VLC Settings > Audio > Digital audio output (passthrough) on (owner).
- **Vimu + the end of a title** (2026-12-13, `claude/external-vimu`; Kal-el23, Discord: episodes finished in Vimu had to be
  marked as watched by hand, a movie left there had no place). Extras and answers per app = `ExternalPlayerExtras.kt` (plain
  values, tested). Vimu (`net.gtvbox.videoplayer`, `.vimuhd`, `.vimu`; https://vimu.tv/player-api): `forcename` (title),
  `startfrom` (Int ms, only when VesperTV has a place: else Vimu's own memory decides), `startActivityForResult`, no NEW_TASK;
  answer `net.gtvbox.videoplayer.result`, `position` / `duration` Int ms, **result code 0 = stopped, 1 = played to the end,
  4 = failed** (2 / 3 = stopped, duration -1 on an error: Lampa's code). Code 1 counts as the end for Vimu only (MX Player's
  error codes start at 1). Ask each time sends every app's names together.
  **For every app:** (1) an end without a length (MX / Just leave it out, Vimu's code 1) was dropped when VesperTV had never
  played the title itself: now watched (`TrackerSync.setLocalWatched`, Trakt / Simkl told), unless the app had the screen
  under 2 min (a debrid "being downloaded" clip; `ArchiveReadyWatch` gets those with a length). (2) The show's queue is set
  before the hand-off (show page, its hold menu, Play on TV) and `PlaybackService.rememberNextEpisode` runs after it:
  Home's card says "Next: S2 E5" and the launcher row offers it. (3) The place is saved before History tells Home.
  A failed play keeps the old place. Send log `ExternalPlayer: back (code ..) after N s, answer <action> [extras]`.
  A stop without a length keeps the place but shows no bar. A whole queue inside Vimu: its API takes a list
  (`application/vnd.gtvbox.filelist`, `asusfilelist` / `asusnamelist`, `startindex` from 7.99) and its page says a stop
  returns the `url` playing; code 1 doesn't say which episodes were seen. Not built. Vimu itself not run by us.
- **Movie page "Play in external player"** (1162, owner's photo: "remove this cast button (since we have it by scrolling
  down too) and change it for Play in external player"): `MovieDetailScreen` drops Cast (the names stay in the header line,
  TMDB portraits below: Down from the buttons; Up from them = Play), and on Android with a Player app set up
  (`ExternalPlayer.showsPlayerButton`, the player tile's rule) shows Play in external player = `openInExternalPlayer` (from
  the saved place). Shows (SeriesDetailScreen) and Media Hub pages keep their Cast. iptv_cast_portraits_test: movies reach
  the portraits with Down (+1 test for the button).
- **Continue Watching holds** (1159, owner: "The contour watching row also don't have a Hold key"): TV home Movies / TV
  Shows row = `_holdMovie` / `_holdSeries(resume: episode)` (title menu + Open in external player for what OK resumes);
  Home's row `_HomeItem.resume` -> the hold menu's external row (not on a NEW-episode card). Media Hub's own Continue
  Watching cards: not (they resume a remembered stream through `openArchiveContinuation`).
- **Per stream, "Open in external player"** (`screens/external_player_open.dart`: `externalPlayerOption` row +
  `openInExternalPlayer` = `handOff(force)`, else VesperTV's full-screen player): TV home channel hold menu (live list +
  Timeline guide, `_showChannelOptions`), Home's card hold menu (`_rowMenu`, channel cards, not games), movie poster holds
  (`showTitleHoldMenu(external:)` -> `TitleHoldAction.external`: TV home Movies, Expand catalog `GroupCatalogScreen`,
  Search), provider episodes (`SeriesDetailScreen._holdEpisode`: on Android a menu Mark as watched / Open in external player
  instead of the direct toggle). Not offered: show
  posters (no single stream), Search's channel hold (a direct
  favourite toggle).
- **Media Hub** (1163, owner: "Media hub doesn't offer the external player anywhere but through the option bar"): no link
  exists before a stream is picked, so `playArchiveTitle(external: true)` picks it as Play does (resume pick / Largest file /
  Auto-play / the list) and calls `handOff(force: true)` (the app can't open it = VesperTV's player + notice). Entry points
  (Android + `ExternalPlayer.inUse`): the title page's **Play in external player** in the Cast button's place
  (`ArchiveDetailScreen`; the names line + Cast and credits below stay), a film card's hold menu (`holdHubTitleMenu` ->
  `showTitleHoldMenu(external:)`), a show page episode's hold menu (`SeriesDetailScreen.playEpisodeExternally`, set by
  `openArchiveSeries`: one episode, no Up Next). test/hub_episode_external_test.dart (2).
- **The app is named, and another can be picked once** (owner, 2026-12-13: it "opens VLC automatically without asking me
  which player to use"): `ExternalPlayer.openLabel` = "Open in VLC" (the Player app) in the hold menus, on the movie
  pages' button and the player's tile; "Open in external player" / "External player" when Android asks (Ask each time, or
  never set). Menus and movie pages have "Open in another player…" under / beside it: Android's list this once, the
  setting kept (`ExternalPlayer.choose(ask:)`, set by every such choice, used up by the next forced `handOff`).
- **Player tile "External player"** (`PlayerScreen` options row, id `external_player`, trailing after Search; reorderable):
  shown when `ExternalPlayer.showsPlayerButton` = Android + `inUse` (a Player app chosen, Ask each time included, or the
  automatic mode not Off) + `kindOf(stream) != null`. `_openExternalPlayer`: position (movies / episodes / catch-up), stop,
  close the page, `handOff(force, from:)`; the app can't open it = the player opens again. Remote arrows: `opt:external_player`
  "Open in external player" in `PlayerArrow.actions`, offered on Android only (`PlayerArrow.offered`).
- **Automatic hooks** (Android branch, before `playback.play` / the push): TV home `_selectChannel`, `_previewOrOpenChannel`,
  `_previewOrOpenCatchup`, `_openPreviewFullScreen`; phone Home `_playChannel`; Search `_openChannel`;
  MovieDetailScreen `_play`; SeriesDetailScreen `_play`; `playArchiveTitle`; ArchiveLiveTvScreen `_play`; SportsScreen
  `_play`; `openLauncherCard` (live cards); remote buttons' Full screen; LiveResumeHint; Vesper AI `playChannel` (not
  awaited). Startup "Resume last channel in full screen" with Live TV automatic: no early play / cover, the pill instead
  (`ExternalPlayer.takesLiveTv`, main.dart): VesperTV never opens another app by itself.
- **Not covered / stays here:** the guide preview, Home mini player, Multiview, Sports Trak's preview, trailers,
  recordings / downloads, DRM, usenet; inside the other app no Live pause, catch-up controls, Sources, Up Next (one title
  per hand-off), recording, Data pool, Silo heartbeats; VLC and Just Player don't take headers from an intent (VLC sends
  its own User-Agent); computers / iPhone / Apple TV (media_kit) unchanged.
- 13 strings x 8 languages; remote.html "Watch in VLC, MX Player or another player app" + guide.json.
  test/external_player_test.dart (26). Not box-tested.
- **Grid for movies / shows / Media Hub** (2026-12-03, `claude/search-grid`; owner on Apple TV 1144 via the apple session: "for
  VOD and tv shows (media hub included) users would prefer a grid type instead of list. And use either the normal poster or
  16:9 if it's on for them"): their second view is a poster grid (switch **Row / Grid**, `SearchViewSwitch.grid`; Live TV
  keeps Row / List; the saved value stays `list`). `_ResultRow.columns` = cards a line (`_gridColumns`: page width - 20 over
  card width + 12), `_gridLines` = one lazy entry per line; cards = `PosterCard` (`_titleCard(grid: true)`, the hub's own),
  16:9 `wideStyle` with Settings > Wide cards (not a portrait phone; backdrop from the title / get_vod_info / series info).
  Remote: Up / Down a line (`_moveRowFocus` steps `columns`; Down onto a shorter last line = its last card; Up past the
  first line = the switch), Right / Left explicit and wrapping to the next / previous line, Left on the first card = the
  switch; arriving from below = the last line's first card. Capped at 150 like the lists. 1 string ("Grid") x 8 languages.
  Tests: search_lists_test (+3). Not box-tested.

## Dispatcharr DVR: Record on the server (2026-12-03, Claude, `claude/dispatcharr-dvr`)
The viewer's Dispatcharr (Settings > Dispatcharr) records a channel of its playlist even with the device off, like
Tuliprox's "Record on the server": hold menu + player Channel schedule rows (Record on the server, Record every episode on
the server = a Dispatcharr series rule, every airing / new only; Record weekly on the server = a Dispatcharr recurring
rule for 1 / 3 / 6 months, set on the server's clock with package:timezone and ended early when the server's and the
device's summer time dates differ), Recordings > On the Dispatcharr server (play, stop, cancel, delete, stop a series or
weekly rule), a ready / stopped early / failed notice for every recording this device saw recording (looks every 150 s
only while on screen and something records or starts within 10 min). Only accounts with Dispatcharr DVR Access = Manage (admins)
see the record rows; View (the users' default) / None get one line saying recording needs DVR Access: Manage (menus and
Recordings), View lists and plays. Shared Dart: Android, Apple TV, iPhone, computers (Recordings shows there once
`DispatcharrDvr.serverDvr` is on). Details, endpoints, permissions, gaps: dev-notes/dispatcharr.md (last section). 19
strings x 8 languages; remote.html Recordings row + guide.json.

## Guide updates: Every hour + the Updating cue (2026-12-03, Claude, `claude/epg-hourly-cue`)
Users: "Have a 1h interval option" and "Have a visual cue that it's still loading". Owner: TiviMate shows no programmes
while it refreshes, "but that would cost the loss of the current EPG": the current guide stays on screen, a light cue says
it's updating.

- **Every hour** (Settings > Playlists & sources > TV guide (EPG) > General > Auto-refresh interval, "1 hour"): `AppConstants.refreshIntervalOptions`
  starts with `hourlyRefreshMinutes` (60); 12 h stays the default. Picked = helper text under the field (more of the box; 3 h
  or more on a slow box). An old install's stored 60 (the 15-120 min choices before the guide database) stays 12 h:
  `StorageService.getRefreshInterval` takes 60 only with `vesper_refresh_hourly` (set by `setRefreshInterval(60)`, removed by
  any other choice). Owner ("Apply all three", 2026-12-03): **closed, the guide updates every 3 h at most**
  (`ContentDue.guideInterval`, `minGuideMinutes` 180; the app's own timer stays hourly while it runs); the help text says so.
- **No stacked updates:** the timer's ticks go through `EpgService.autoRefreshTick`: skipped while an update runs, and when a
  full update STARTED less than `minAutoGap` (3/4 of the interval: 45 min for hourly) ago and loaded (`_lastUpdateStart` <=
  `lastUpdated`). From the start, not the end, so a 20-min hourly update still runs every hour; a failed one doesn't count
  (its guides keep `_scheduleRetry`'s 15/30/60/120 min, the next tick tries everything). Log `EpgService: auto-update skipped:
  ...`.
- **The cue** (`widgets/guide_updating_cue.dart`, `GuideUpdatingCue`): "Updating TV guide…" ("... 2 of 5" with several guides)
  in a small black pill, accent border + a static sync icon. Timeline guide: the right end of the hours line (beside the past
  view's Now chip); Live list view: over the video's top left, beside the list. It listens to `EpgService.updating`
  (`ValueNotifier<GuideUpdateProgress?>`, `(guide, guides)`, 0 = waiting for the live lists, null = no update) only, inside
  its own RepaintBoundary: a step to the next guide repaints the pill alone, never the rows or the TV screen. **No spinner**
  on purpose: an indeterminate spinner draws a frame every vsync for the whole update (minutes on the Homatics, §10 frame
  cost). **Full updates only** (owner): automatic, Update EPG Now, the first load, a playlist's new guides (`loadAdded`), free
  guides added in Settings (`loadGuides`), the closed-app update in the app; never the quiet retry of failed guides
  (`_retryFailed` -> `_runRefresh(cue: false)`: `isLoading` true, `updating` / `loadingGuide` untouched).
- **"Loading guide…"** (`noGuideDataLabel`) instead of "No program data available" while `EpgService.guideLoading`
  (`loadingGuide`, a ValueNotifier: `updating != null` or the first update due) = a full update runs, or the first one is due (`startAutoRefresh` with no update stored, until a run ends or no playlist has a guide): a
  whole empty Timeline row, its holes (`_holeBlock`), a catch-up row's live rest, the description panels (`_GuideNowPanel`,
  `_ProgramDetails`) and the Live list's "No program data" line; and (owner) the player's Channel schedule
  (`ChannelSchedulePanel`), info card (`LiveChannelInfoCard`), live info bar (`LiveInfoBar`), guide line (`EpgGuide`) on both
  players (DesktopPlayerScreen uses the same widgets) and Search's channel lines (`SearchChannelTile`) through
  `NoGuideDataText` / a ValueListenableBuilder on `loadingGuide`: only that text / line rebuilds when an update starts or ends. Was `isLoading || lastUpdated == null` on whole empty rows
  only ("Loading EPG…"): it stayed "Loading" for good after a failed first update or with no guide at all. The rows already
  rebuilt when `isLoading` flips (`_RowInputs.epgLoading`), so no new rebuilds.
- Shared Dart: every platform (TvHomeScreen is the UI on TV boxes, phones, computers, iPhone, Apple TV). Not changed: Sports
  Trak's "No program data".
- 4 strings x 8 languages; remote.html "How often the guide updates" + guide.json. Tests: epg_hourly_update_test (9),
  guide_updating_cue_test (3), no_guide_data_text_test (3), content_updates_test (+1).

## Frosted tab bar (2026-12-03, Claude, `claude/phone-frosted-pill`)
Owner (a screenshot of a music app on an iPhone, its bottom tab bar and mini player pill frosted but see-through): "I
like how this app's home bar is frosted but see through. I think we should add something like that to both our phone
platforms as an option in appearance." Settings > Appearance > Look > **Frosted tab bar** (`AppPreferences.frostedTabBar`,
per viewer `vesper_frosted_tab_bar`, off; AI settings key `frosted_tab_bar`, `phoneOnly`).
- **Phones only:** `FrostedTabBar.device` (widgets/phone_pill_bar.dart) = not `isTelevision`, not `isDesktopTarget`, not
  `isAppleTv` (Android phone, iPhone); the Settings row also needs `shortestSide < 600` (a tablet's layout has no pill).
  `FrostedTabBar.on(prefs)` gates the look at run time too (a synced value does nothing on a TV / computer).
- **Which pills:** the TV home's portrait-phone tab bar (`_buildPhoneTabBar`, `_frostedPill = _compact && on`) and the
  Media Hub's phone pill (`_buildPhonePill`, `_phoneLayout && on`). Not the player's pill (`PlayerPill`): it always sits
  over full-screen video (Android's platform view / native surface, which a Flutter blur can't see; mpv's texture on
  iPhone, where the blur would run again on every video frame for the whole film), and its bar hides anyway. Not the
  "Hold > to resume" chip (a solid chip, not a pill). No mini player sits above the phone tab bar (Home mini player is
  off on phones).
- **The glass:** `PhonePillShell(frosted: true)`: `RepaintBoundary` > `ClipRRect` (radius 34) > `BackdropFilter`
  (`ImageFilter.blur` sigma 24, `enabled: GlassBlur.backdrop`) > dark tint 45 % -> 60 % (`0x732B3039` -> `0x990D0F13`) +
  the sheen + a thin light rim all round (`_GlassRimPainter(frosted:)`), no drop shadow. Nothing animates; off = the old
  shell exactly.
- **The page runs under it:** `PhonePillLayout` (a `CustomMultiChildLayout`) lays the pill out first, then the page:
  off = the page above the pill (the old Column), on = the whole height with `_UnderPillConstraints` carrying the pill's
  height to a `LayoutBuilder` that sets the page's MediaQuery bottom padding to it (Scaffold `extendBody`'s way, same
  frame) and `PhonePillInset`. Same widgets both ways: switching never remounts the page (scroll places kept). Lists with
  no padding pick the MediaQuery up (groups, live list, Movies / TV Shows rows); lists with their own add
  `PhonePillInset.of` (Home's page scroll and Media Hub's rows: 40 + inset; the Timeline guide: a trailing
  `SliverToBoxAdapter` in both the labels' and the grid's lists + the grid's height). `_uiText` re-provides the
  screen's own MediaQuery (State context), so it puts the inset back. The TV home's SafeArea turns `bottom` off and its
  16 px bottom minimum moves to the pill (`PhonePillBar.bottomMinimum`, `_safeMinimum`); the Media Hub's SafeArea too
  (the pill's own SafeArea keeps the home indicator): the pill doesn't move when it's switched.
- 2 strings x 8 languages; remote.html "See-through tab bar on a phone" + guide.json. Tests:
  test/phone_frosted_tab_bar_test.dart (13: the row on phones only + off, the layout, Media Hub, TV home, Home),
  vesper_settings_tool_test (+1). Not run on a phone: blur cost and look on a real Android phone / iPhone unchecked.

## V-Musik (music from YouTube Music, 2026-12-04)

Its own tab (Android + computers, never Apple): Home (quick picks from this profile's plays, Listen again, Your
stations, Forgotten favourites, YouTube Music's own shelves, mood chips), New (new releases + charts), Radio,
Library (Liked songs, History, playlists, saved albums / playlists / artists, Import from Spotify), Search. Now
playing with timed lyrics (LRCLIB), Up next, Sound (same loudness, keep playing similar songs, stop the music)
and Info. Android plays in its own media session (MusicService.kt: notification, lock screen, headset buttons).
Music stops the live channel; a channel pauses the music. Everything else: dev-notes/v-musik.md.

**V-Musik server (2026-12-06):** V-Musik settings > V-Musik server on a box or computer shares its V-Musik with
VesperTV on an iPhone, iPad or Apple TV: they add it in Media Hub as a Jellyfin server (address + profile name + the
password the box shows) and get the V-Musik tab, fed by the box (Tailscale for away from home; lock screen / AirPods /
car controls on Apple). Android keeps the box awake while it's on and warns about standby energy modes. Never YouTube
on Apple. dev-notes/vmusik-server.md.


## Live TV extras from Nuvio One's list (2026-12-04, Claude, `claude/live-tv-extras`)
Owner, after the Nuvio One review ("5. We already have Hold right - full screen. 6. ... watch match ... 7-10 we can
add"): items 1-4 + 7 + 8 here; DNS (9), highlights (10), WireGuard and V-Musik wait for his answers (12 questions,
recommendations in HANDOFF 2026-12-04).
- **Sleep timer** (`services/sleep_timer.dart`, `widgets/sleep_timer_picker.dart`): player options row tile
  **Sleep** (Android `PlayerControls` 'sleep' before 'buffer'; Apple TV / mpv `DesktopPlayerScreen` options row).
  15 / 30 / 45 / 60 / 90 / 120 minutes or End of this programme (the guide's programme on now), Timer off.
  App-wide singleton: the tile counts down through channel changes; a minute before the end main.dart shows
  **Still watching?** (`SleepTimerPrompt`: Keep watching = +30 min, focused; Stop now; no answer = it closes and
  playback stops: `_sleepNow` pops to the first route, then `PlaybackService.stop` / `DesktopMiniPlayer.clear`).
  iPhone: the pill's More page; computers: a bedtime button on the bar (amber while it runs; `_pickSleepTimer`).
- **Guide times** (Settings > TV guide (EPG) > a playlist > Guide times, `_GuideTimes`): a time button per guide
  (its own link and More guides), -12 h to +12 h in half hours; stored per guide link (`vesper_guide_shifts`,
  `getGuideShifts` / `setGuideShift`, 0 removes it), applied while the XMLTV is read (`XmltvParseSetup
  .shiftMinutes`), the guide loads again at once. A guide shared by two playlists shares it.
- **Each live channel keeps its audio track** (`AudioTrackPreferences.keyOf` = `live:<channel.id>`, at most 300
  live entries, the last picked kept; `hasOwnChoice`): a channel never changed keeps Settings > Audio language.
  mpv: `DesktopPlayerScreen._applySeriesSubtitles` applies it for live when the channel has its own choice.
- **Timeline Left on now: tap = groups, hold = earlier programmes** (Zeek, Discord: "Hate pressing the left
  button on the guide and it takes me to a previous program"): `_handleTimelineLeft` / `_startLeftPress` (350 ms,
  KeyUp handler; a key repeat while waiting = hold) when `_TimelineGuideState.focusOnNow` (the programme on now,
  or the now slot of a row without one; false on a day picked in Go to a day). Elsewhere Left steps as before.
  Tests that walked into the past from now hold Left (catchup_guide_test `holdLeft`, guide_whole_rows_test).
- **Clean-up presets in the playlist editor** (`utils/name_cleanup_presets.dart`, editor `#addPreset`): ordinary
  regex rules: country tags from channel / group names (only the tags this playlist uses, most used first while
  the rule fits `EditRule`'s 300 characters: `countryTagsIn` via `GroupRegions.keyOf`), quality tags (HD, FHD,
  UHD, 4K, HEVC, H.265, HDR10+, 50/60 FPS, raised letters; never inside a word), 24/7, decorations. Added once
  (a second add skips rules already there).
- **Groups locked with the PIN** (Nuvio One: "PIN on any group or category"): hold OK on a Live TV group or a
  Movies / TV Shows category > Lock with PIN (the parental PIN; the first lock sets one up) / Lock again now /
  Remove the PIN lock. `PlaylistSession.groupLocks` (`vesper_group_locks_<playlistId>`, household, synced,
  remapped by `matchSyncPlaylists`, kept by `keepSyncListWhenMissing`; removing the last saves `[]`), live groups
  stored by their provider titles (a rename keeps the lock). `hiddenGroups` = the saved hidden set + `lockedNow`
  under every title the TV shows (`_HiddenAndLocked`): every list / search / row / count that leaves hidden groups
  out leaves locked ones out; **save paths use `savedHiddenGroups`** (editor server + tool, renames, merges, Group
  Management via `savedHideState`), so a lock never becomes a hide. The groups columns list them anyway
  (`listsLockedGroup`) with a padlock, no count; OK = PIN (`_ifGroupOpen`), the list / guide shows
  `_LockedGroupNotice` meanwhile; asked by name (`visibleChannels(groupTitle:)`, `visibleSeries`) they are empty.
  A channel moved / copied out of a locked group stays locked (`_myGroupOf`, `_placedVisible`); an Xtream episode (its group is the show's name) through its show's TV Shows category (`_lockedShows`, read from the catalog). Opened groups lock
  again on the profile-lock clock (main.dart `_relockIfDue`: Settings > Lock profiles again), on a profile switch
  (`applyActiveViewer`) or Lock again now; a locked channel playing then stops. Both players refuse a locked
  channel (`PlaybackService.play`, `desktopChannelLocked`); History / Recall / Continue Watching leave them out
  (`recentlyPlayed`, `recentLiveChannels`); the launcher rows never show a channel under a lock, even opened
  (`isChannelUnderLock`). Own groups can't be locked yet.
Apple session review (2026-12-04, fixed): mpv applies a live channel's own audio pick on every open (`desktopLiveAudio`
hook at the end of openDesktopStream: the guide preview taken over by full screen never reopened); `_stopLockedChannel`
reads `DesktopPlayerControl.current` (full screen empties the mini player's channel); mpv Recall (`recentExcluding`) leaves
locked channels out; `_openMedia` says why a locked channel won't open (TopNotice + `_tvError`, no recovery);
`TimelineLeft: tap|hold (... after N ms)` Send-log line. **Apple TV box-test list** (next Apple build): Sleep with 1 min
left -> Menu (= Keep watching); Timeline Left swipe vs click vs hold (the touch surface may send key up only at lift);
audio pick -> back to the guide -> full screen again; lock a group -> PIN pad with the Siri Remote -> leave longer than
Lock profiles again while full screen plays.
Tests: sleep_timer_test (8), live_audio_memory_test (3), guide_shift_and_presets_test (7), editor_presets.test.mjs,
catchup_guide_test (+3), group_locks_test (8), group_locks_tv_test (1). editor_group_move.test.mjs fails one test on
main too ("moved to Picks (my group)": the page no longer says it), not from this branch.

## Sports Trak highlights (2026-12-04, Claude, `claude/sports-highlights`)
Owner, from the Nuvio One list: "10. we can add" + "Sports highlight yes for all your recommended" (ESPN's country lists
ignored, out of App Store builds). A finished ESPN-backed game (`GameHighlights.offered`: post, not TheSportsDB / CFL /
tennis / cricket, `!kAppStoreBinary`) has **Highlights**: first in its hold menu (`_GameDialog`, autofocus) and a chip in
the stats window (`SportsGameDetailsDialog`, only once videos were found, never over the player).
- **ESPN**: the game summary's `videos` (`parseEspnSummary` -> `SportsGameSummary.videos`, `espnHighlight`): HLS link
  first, else HD / plain MP4; `geoRestrictions` not applied (the owner's NHL clips came from Canada although listed out).
- **NHL** (`api-web.nhle.com/v1/score/{date}`, one answer per day): `condensedGame` / `threeMinRecap` + every goal's
  `highlightClip` (French `...Fr` ids when the app is in French). They are Brightcove ids (account 6415718365001): the
  link is asked for when a video plays (`GameHighlights.resolve`: edge.api.brightcove.com playback with the policy key
  read from NHL's own web player script, `D3UCGynRWU_default/index.min.js`; a refused key is read again once). Links are
  signed: never kept. No key is embedded in the app.
- **MLB** (`statsapi.mlb.com`): schedule by day -> `gamePk` (teams by name, start within 6 h: doubleheaders), then
  `game/{pk}/content`: Extended Highlights = condensed game, Daily Recap = recap (`media.epgAlternate`), every clip
  (`hlsCloud` first, then `mp4Avc` / `highBit`).
- The leagues' day = UTC - 5 h (and UTC's day as a fallback): every North American start and the Europe / Asia series.
- Order (`mergeHighlights`): condensed, recaps, plays; the league's before ESPN's in each; one copy of each link. Kept 10
  minutes per game (the leagues add videos for hours).
- Playing (`widgets/game_highlights_sheet.dart`): every video's link at once when one is picked (`highlightChannels`),
  one-off channels (`arc_vod_hl_` raw ids: no playlist, `transientPlayback` = no History / resume / Trakt) in an Up Next
  queue. Android: `PlaybackService._watchOneOffQueueEnd` starts the next one at the real end (Up Next's 30 s-early would
  skip a 30 s clip; Up Next off = one at a time); Back stops the highlight. Computers / iPhone / Apple TV: the mini player
  is cleared, `DesktopPlayerScreen(queue:)`, `_checkUpNext` skips one-off videos, `_onEpisodeEnded` advances at the end.
Tests: game_highlights_test (9, fixtures from the real answers in test/fixtures/highlights), game_highlights_sheet_test (2).
Not tried on a box or an Apple TV.
Review fixes (alpha 1195 review part 2, made by the apple session, 2026-12-04): a lookup where a source failed (NHL / MLB
threw, ESPN's summary null) isn't kept the 10 minutes (`_load` says whether it was complete); NHL's player script (the
Brightcove key) is read once for videos resolved together (`_nhlKeyLoading`); `mlbGamePk` no longer matches any team
when a short name is empty. game_highlights_test +3.

## A playlist's DNS (2026-12-04, Claude, `claude/dns-choice`)
Owner, from the Nuvio One list: "9 we can add" (recommendations taken: per playlist, this device only; System asks
Cloudflare / Google when the provider's name isn't found). Settings > Playlist Manager > a playlist > **DNS** (Android,
Apple TV, iPhone):
System / Cloudflare (1.1.1.1) / Google (8.8.8.8). `vesper_playlist_dns` (playlist id -> cloudflare / google; System not
stored), in `_transferOnlySkipPrefixes`: a backup keeps it, transfer and sync don't.
- **Dart (lists, guides, logos on the provider's host)**: `PlaylistDnsOverrides` (main.dart on Android + the closed-app
  update engine, `installPlaylistDns`) gives every HttpClient a `connectionFactory` (`PlaylistDns.connect`): a playlist's
  host (servers + backups, M3U link, guides, and each stream host played) by its DNS; any other host exactly as the SDK
  (`Socket.startConnect` / `SecureSocket.startConnect`). DNS over HTTPS JSON straight to 1.1.1.1 / 8.8.8.8 (no lookup for
  them), the other service when one fails (Android 7-8 don't trust Cloudflare's certificate), A records, kept for the TTL
  (1 min - 1 h). The TLS certificate is checked against the provider's name (`SecureSocket.secure(raw, host:)`).
  System: the system's lookup first; not found = Cloudflare / Google, and that host is remembered for the run.
- **Streams (Android players)**: `PlaylistDns.streamHeaders(channel)` adds the reserved header `X-VesperTV-DNS`
  (cloudflare / google, or `auto` for a host the system didn't find) at every controller creation (PlaybackService's
  three, Multiview's). The vendored player (`StreamDns.java`) takes it out and builds the stream on
  `OkHttpDataSource` (media3-datasource-okhttp 1.9.2 + okhttp-dnsoverhttps 4.12.0) with DnsOverHttps (cloudflare-dns.com
  / dns.google reached by their own IPs) chained (`auto` = system, Cloudflare, Google); same agent, headers, 8 s connect,
  30 s read, redirects incl. http<->https. Without the header nothing changes (DefaultHttpDataSource).
- **Apple TV / iPhone (apple session, 2026-12-05; owner: "Do one and two completely", two = the DNS choice on Apple):**
  `PlaylistDns.supported` = Android + `Platform.isIOS` (Apple TV's VM says iOS too): main.dart installs the overrides
  there (lists, guides, logos, the M3U isolates' `routeFor` as on Android) and the Playlist Manager row shows. Streams:
  mpv and AetherEngine look names up themselves (FFmpeg / getaddrinfo), so `openDesktopStream` (every mpv / AetherEngine
  open: full screen, mini player, Multiview, catch-up, recovery) asks `PlaylistDnsRelay.urlFor`: a stream of a playlist
  whose `streamChoiceFor` isn't null (cloudflare / google / `auto`) opens on
  `http://127.0.0.1:<port>/dns/<token>/<session>/<link base64url>/<file name>` (file name last: players that guess the
  format from the address still can). The relay fetches it with one HttpClient per playlist whose connectionFactory is
  `PlaylistDns.connectAs` (every host of that stream by the playlist's DNS, `auto` = system then DoH, as StreamDns.java),
  the player's request headers forwarded (User-Agent, Range, Referer...), the channel's headers filling in the rest,
  never the app's `X-VesperTV-*`; `identity` asked. An answer starting with `#EXTM3U` is read whole and rewritten
  (`rewritePlaylist`: variant / segment lines, `URI="..."` of keys, maps, media and I-frame playlists, resolved against
  the redirect's final URL; `skd://` / `data:` kept); anything else streams through (status, headers, ranges, HEAD).
  The player leaving cancels the upstream response: a one-connection account is free for the next channel at once.
  Server = NetworkShare's pattern (loopback only, token in every path, a server that stopped answering after the
  background is replaced). Media Hub titles, recordings / downloads (`downloaded`) and Android never use it.
  `StreamOpenCheck` keeps the provider's own link. Checked on the PC: FFmpeg 9.1 (mpv's engine) decoded a TS stream, HLS and
  AES-128 HLS through the relay with the provider reachable only by the fake DoH name (every playlist, key and segment
  request arrived as `blocked-provider.test` with FFmpeg's User-Agent). Not run on an Apple TV / iPhone yet.
- Not yet: recordings (`RecorderService.kt` uses HttpURLConnection), computers (`PlaylistDns.supported` leaves them out;
  the relay would work there too).
Tests: playlist_dns_test (5: a local server reached as `blocked-provider.test` through the factory, the System fallback,
headers, order, DoH JSON), native StreamDnsTest (5), playlist_dns_relay_test (10: TS bytes + ranges + HEAD, headers,
HLS variants / keys / maps / segments on another host, redirect to another host, the player leaving frees the provider,
wrong token / session, what never goes through it, System after a miss = `auto`, the rewrite).

**In Add Playlist too (2026-12-08, `claude/add-playlist-dns`)**, owner: "add the DNS option when adding a playlist":
the same field (`widgets/playlist_dns_field.dart`) under the guide address (and above the WireGuard tunnel), not for File.
Saved and the profile's hosts noted before the first request (Xtream login check, M3U download, guide); a failed add
clears it; Edit login shows and keeps it. A short link whose redirect leads to another server is looked up by the
system for that login check (the M3U download that follows uses the playlist's DNS for every host). Also: the app notes
a playlist added or edited while running on Apple TV / iPhone now (it only did on Android, so a DNS choice waited for
a restart there), and the remote reaches the pickers with Down from the guide field (WireGuard's was jumped over).

## Now playing in the guide (2026-12-10, Claude, `claude/guide-now-playing`)

Owner: "We should add a *Now playing* on the channel currently playing in the guide". The Timeline guide's channel label
(`_ChannelLabel`, tv_home_screen.dart) of the live channel that plays wears a **NOW PLAYING** pill (outlined, the theme colour,
like the player drawer's WATCHING tag; 9 px, 10 on Large), a faint theme-colour fill and a 3 px bar on its left edge (the
amber "Move" outline stays outermost). The playlist name and the corner (Now playing, REC dot, 4K tag) share ONE top strip so they
cannot overlap: the name keeps its ellipsis, the corner scales down (French "EN COURS DE LECTURE" in the 136 px Logos only /
Compact / phone column). A catch-up programme counts as its live channel (`PlaybackService.liveChannel`); on Apple TV /
iPhone / computers (nothing plays through PlaybackService) the mini player's channel answers, as `_playingLive` does.
Why a `select` and not a setState: `_IfPlaying` does one `context.select<PlaybackService, bool>` per label, so a zap rebuilds
only the two labels whose answer changes, never the TV screen (CLAUDE.md §10, frame cost 3 / 18). No new string ("Now playing"
existed). The plain Live list already marked its playing row and is unchanged. Tests: test/guide_now_playing_test.dart.

**Moved onto the programme row (2026-12-11, `claude/now-playing-row`):** owner's photo (Logos only, numbers on): the tag in
the column's top-right corner ran over CP24's logo; "Can we have the Now playing in the guide itself on the channel EPG?". The
channel column keeps the fill, the bar, the playlist name, REC and 4K, never the tag. The tag (same gold outline, 9 / 10 px) sits
at the right end of the playing row's block on now, vertically centred (`_BlockNowPlaying`): a programme, or the placeholder
when nothing is listed then ("No program data available", a hole, "No game at this time"); in catch-up the block holding the
point it was opened at (`CatchupSession.playhead(startOffset)`). The window scrolled to another time = no tag, the fill stays.
The title keeps 56 px before it and ellipsizes; the tag scales down, and hides under 40 px (title first). Only blocks that can
wear it (on now, or replayable) get a `select` (`_TimelineRow._markFor` -> `_NowMark`), so a zap rebuilds only those blocks.
Logos only: the logo always leaves the top strip's 18 px (`_ChannelLabel.logoOnlyTopRoom`, height `logoOnlyHeight`: 20 px on
Compact UI's 40 px rows), so the playlist name / REC / 4K never cover it; a name standing in for a logo moves down only under a
playlist name. The plain Live list shows REC / 4K after the programme (no overlap there): unchanged.

**No bar, and the shows on now keep their box (2026-12-11, `claude/guide-now-boxes`):** Kal-el23 (Discord DM, two photos of the
full-video Timeline guide): the shows on now had no box behind their titles while the later ones did, and the bar beside the
playing channel's logo "would look cleaner" gone. (1) The 3 px bar is gone; the playing channel's label keeps its faint fill (so
the row still shows when the window is scrolled to another time) and the NOW PLAYING tag on its programme. (2) A programme on
now in the full-video guide had a dark fill scaled with Guide transparency (0.45 at the default 45 %, nothing at 100 %, a
Codex choice of 2026-11-04); the later ones keep their white 0.06 box at every setting. `guideNowFillAlpha` keeps the old
value up to about 63 % and never goes under `guideNowFillFloor` (0.3) above it. Adding the white lift on top of the dark fill
was rejected: over dark video the two cancel out. Solid guide (not full video) unchanged (black87). Tests in
test/guide_now_playing_test.dart (3 fail on the old code).

## Logos only (2026-12-04, Claude, `claude/hub-wide-ready`)
Owner: "Can we add a option to hide channel names keeping the logos only", then "narrower and logo is the way. Build it".
Settings > Appearance > Live TV > **Logos only** (`AppPreferences.guideLogosOnly`, per viewer `vesper_guide_logos_only`,
off; in Copy from another profile's Home & guide set; AI settings key `guide_logos_only`). Shared Dart: every platform's TV
home (Android TV, phones in landscape, computers, Apple TV, iPhone).
- **Timeline:** `_ChannelLabel` shows the number (when the guide shows numbers) and the logo in `logoOnlyBox` (two thirds of
  the row's height, twice as wide: 84 x 42 on a 64 px row; wide logos show big, a square one fills the height), left
  aligned, no name. `_TimelineGuideState._channelColumnWidth` = `_ChannelLabel.logosOnlyColumnWidth` (row padding + number
  + logo: 136 px with numbers on a normal row, 100 without, never under the search + Catch-up day buttons' 108; was 264).
  The 4K tag, recording dot, playlist tag, Move and Select marks stay (the logo's slot shrinks for the marks).
- **Live list:** `_buildLiveRow`: the logo box twice as wide (80 x 40), the programme line in the name's place (row label
  style, bold when focused, `_CurrentProgramLine.style`), no subtitle. Column widths unchanged.
- **No logo, or one that doesn't load:** the name, as before in the live list; in the Timeline in the logo's place on two
  lines (`GuideChannelName`, also the logo's `errorWidget`).
- Settings hides "Long channel names on two lines" while it's on. Not in Multiview's picker, Search or Sports Trak (their
  own lists).
- 2 strings x 8 languages (in the main maps, not the `k..Streams` ones); remote.html "How the list and guide look" +
  guide.json. test/guide_logos_only_test.dart (3).

Centred (2026-12-07, Discord "Center Channel Logo in Guide"): the logo sits in the middle of its box and of the
room after the number, in the Timeline and the live list (it was left-aligned). The name fallback stays left.

## Channel name width (2026-12-04, Claude, `claude/hub-wide-ready`)
Discord #suggestions "Allow increase width of live TV channel names when using timeline guide" (owner tagged it Planned;
his photo: "EPL | Chelsea vs Liverpool | Dec 5 @ 1..." cut with Long channel names on two lines already on). Settings >
Appearance > Live TV > **Channel name width** (Timeline only, hidden with Logos only): Normal / Wide / Wider
(`AppPreferences.guideNameWidth`, per viewer `vesper_guide_name_width`, 'normal'; Home & guide copy set; AI settings key
`guide_name_width`). `guideColumnWidth` (tv_home_screen.dart): the Timeline's `_channelColumnWidth` x1.3 / x1.6 (264 ->
343 / 422 on a TV), never more than 45 % of the screen width (a phone's 160 px column stays ~176 on a 390 px screen),
never narrower than normal; Logos only's narrow column wins. 4 strings x 8 languages; remote.html "How the list and guide
look" + guide.json. test/guide_logos_only_test.dart (+4).

## Release notes: the update popup scrolls + Settings > Release notes (2026-12-04, Claude, `claude/hub-wide-ready`)
Discord #suggestions "Scrollable change log on update available view" (owner tagged it Planned; his photo of the 1170 popup:
five bullets cut at two lines, the last one drawn under the stacked buttons) + "a change log page within settings".
- `widgets/release_notes_view.dart`: `ReleaseNotesText` draws a release's Markdown (`##` / whole-line bold headings in the
  accent colour, bullets and numbered "What to test" items hanging, indented Try / Check lines, `**bold**` kept, links and
  backticks dropped; `parse` + `spans`). `ScrollingNotes`: a focus stop while its text is longer than the box (or always:
  `alwaysFocusable`), Up / Down jump 60 % of the box (`jumpTo`), Down past the end = `onDownAtEnd` or the focus moves on, Up
  at the top lets it move on, a held key stops at the ends; scrollbar while it overflows, accent ring while focused.
- **Update popup** (`UpdatePromptDialog`): the whole notes, not 5 highlights (`highlights()` removed); Update keeps the
  first focus, Up from the buttons = the notes, Down past their end = Update; TV hint "Up: read all the notes" (its room kept
  while the notes have the remote, so the box doesn't jump). The three buttons on one row from 600 px wide (a ModeButton
  takes the whole width, so the dialog's button bar always stacked them), stacked on phones; content up to 640 wide.
- **Check for Updates**: the notes in a `ScrollingNotes` box (40 % of the screen high) under Download & Install (were cut at
  12 lines; `plainReleaseNotes` + its test removed).
- **Settings > Backup & devices > Release notes** (`screens/settings/release_notes_screen.dart`, not on App Store builds
  like Check for Updates): `AppUpdateService.releaseHistory` (`/releases?per_page=40`, one request per open, drafts never,
  pre-releases only on the Test builds channel, sorted by version: `releaseNotesFrom`), rows "Version X" / "Test build X" +
  date + Installed; OK = `ReleaseNoteScreen` (the notes, the remote scrolls at once).
- 6 strings x 8 languages; remote.html "Release notes" row + guide.json. test/release_notes_test.dart (5).

## WireGuard per playlist (2026-12-04, Claude, `claude/dns-choice`)
Owner, from the Nuvio One list: "Wired guard. Per playlist. Your recommended. Import on each device. Leave it out." (my
recommendations taken: per playlist incl. its login and guides, ask before playing without it, no sync, not on Apple).
Then "install the tool chain on the pc" (Go 1.27.4 in `C:/src/go`, checksum checked, PATH untouched).
- **Engine** (`android/wireguard`, README there): VesperTV's Go program, wireguard-go + its gVisor netstack in user space:
  no VPN permission, no other app's traffic. One process per tunnel, started by `WireGuardEngine.kt` (`vespertv/wireguard`:
  available / start / stop / stopAll; log lines and "ended" back to Dart). Built by the `buildWireGuardEngine` Gradle task
  for arm64 (pure Go), armeabi-v7a and x86_64 (NDK clang); ~10 MB each. Licenses in `assets/wireguard-licenses`.
- **Tunnels** (`lib/services/playlist_wireguard.dart`): `WgQuickConfig.parse` (wg-quick files as VPN providers hand them
  out: comments, several AllowedIPs lines, DNS search domains dropped, IPv6 endpoints; reasons for what's missing),
  `vesper_wireguard_tunnels` (id, name, the file) + `vesper_wireguard_playlists` (playlist -> tunnel): in
  `_transferSkipPrefixes` = never synced, transferred or in a backup file (private keys). On Android both live in
  `no_backup/wireguard.json`, not the prefs (owner, 2026-12-05: "Keep keys out of backups"): the app allows Android's own
  backup, which takes `FlutterSharedPreferences.xml` (Auto Backup to the Google account, the copy to a new phone), and
  `no_backup` (`getNoBackupFilesDir`, beside path_provider's support folder) is always left out. `StorageService
  .loadWireGuard` runs before `PlaylistWireGuard.attach` (main.dart; the closed-app update engine with `migrate: false`,
  which only reads old prefs); older alpha installs move theirs out of the prefs at the next start; writes = temp file +
  rename, one at a time. Elsewhere (tests, no engine) the prefs keep them. test/wireguard_no_backup_test.dart. Shared tunnels: one engine for
  every playlist using it. The endpoint name is looked up by the app (system, then Cloudflare DoH): Go finds no DNS
  settings on Android.
- **Dart connections**: `PlaylistDns.connect` (every HttpClient, Android): a tunneled playlist's host (servers, M3U, guides,
  stream hosts played; addresses too now) -> `PlaylistWireGuard.relayPort` (engine `/forward`, kept per host) ->
  `Socket.connect(127.0.0.1, relay)` (+ `SecureSocket.secure(host:)`: the certificate still checked against the name).
  Never direct: a tunnel that can't start fails the connection. Loopback hosts never go through it (the engine's own
  control port, a recording's local copy). The closed-app updater's engine has no tunnel: those playlists fail there and
  update once the app is open. **Background isolates** don't share `HttpOverrides.global`: the M3U list downloads in one
  (`M3uImport.run` on devices, `M3uParser.fetchAndParseInBackground` without a cache folder), so `PlaylistDns.routeFor`
  hands each the playlist's route (DNS choice + its
  tunnel's running engine) and `installRoute` puts the same hook there; every host that isolate reaches is that
  playlist's (a redirect too). Found on the emulator: the first M3U load went direct ("Failed host lookup"). This also
  gives M3U lists the DNS choice, which they didn't have.
- **Streams**: `PlaylistDns.streamHeaders` -> header `X-VesperTV-Tunnel: <control port> <token>` (`0 down` when the engine
  isn't running: the stream fails). The vendored `StreamTunnel.java` takes it out; OkHttp with a `Dns` that keeps names as
  names (127.0.0.1 tagged with the host) and a `SocketFactory` whose sockets ask the engine for their host's relay port: so
  redirects, segments on other hosts, read-ahead connections and DRM licences go through it too. `no_dns` = the device
  looks the name up and the tunnel carries the connection.
- **Before playing** (main.dart `_confirmTunnel` after the recording question; Multiview's `_assign`):
  `prepareToPlay` -> `health` (a handshake in the last 3 min or up to 8 s for the first, then `/check` of the channel's
  host:port through the tunnel; a good answer kept a minute). Down = **Play without WireGuard?** (`showWireGuardDownDialog`,
  Cancel focused); yes = that tunnel's streams go direct until it answers again (this run).
- **UI**: Settings > Playlists & sources > **WireGuard** (`WireGuardScreen`: the file typed / pasted / a link / Pick a file on
  phones / **From phone** = `PairingKind.wireguard`, Wi-Fi only, `assets/pair/pair.html` with a .conf picker; tunnels with
  Test / Rename / Remove), Playlist Manager > a playlist > **WireGuard** (No tunnel / a tunnel + WireGuard tunnels…), Add
  Playlist's three forms (once a tunnel exists: assigned before the first request, the M3U-as-Xtream probe included).
- Outside the tunnel on purpose (owner, 2026-12-05: "Yes those stays out of tunneling"): recordings (RecorderService.kt
  connects directly), downloads and the external player. Not yet: computers / Apple.
**Checked end to end** on the Android TV emulator (alpha 1195) with `android/wireguard/testpeer` running in the emulator:
file imported by its link, engine + handshake (2 s), the M3U list, the guide and the stream all through the tunnel (the
peer's log shows each request from 10.13.13.2, names answered by its DNS), the channel plays in the preview. A transfer
into the app keeps its tunnels (WireGuard keys aren't transferable, so the import never removes them).
Tests: playlist_wireguard_test (12: files, endpoints, reasons, storage never exported, Dart connections by name and by
address through a fake engine, the player header's three states, the ask + Play without memory, server not reached,
removing), native StreamTunnelTest (7, fake engine + provider on loopback), Go engine_test (5, two devices in memory).
The Dart tests found a self-waiting future in the engine start (`whenComplete(() => map.remove(...))` returns that very future).
**Review fixes (alpha 1195 review by the android session, made by the apple session, 2026-12-04):** (W1) a native-surface
channel zap (`PlaybackService._reuseNativeLive` -> `NativeVideoSurface.replaceLive`) now carries the playlist's routing
headers (`streamHeaders`; Java puts them in the asset's map, `HttpVideoAsset` takes them out): zaps went direct before,
only the first channel used the tunnel / DNS choice. (W2) `health` clears `goodUntil` at the start of every check, so a
good answer from before the server died can't override Play without WireGuard. (W7) a health check that gets no
handshake stops the engine: the next try starts it again and looks the server's name up again (dynamic DNS). (W8)
`keepPlaylists` leaves an assignment made this run alone until its playlist shows up once (`_pending`: Add Playlist
assigns before `addPlaylist`, and the manager notifies meanwhile). (W3) `PlaylistDns._hosts` keeps every playlist per
host; a tunneled one decides, then one with its own DNS choice (owner kept it, 2026-12-05: "W3 as you said"). The other side, chosen on purpose (never
direct for a tunneled playlist): a playlist without a tunnel on the same server has its Dart requests (login, lists,
guides) go through that tunnel too, and fail while it is down; its streams still go their own way (the channel's
playlist id). (W4) System: a host goes to Cloudflare / Google first only
when DoH found a name the system didn't, for 10 min (`_systemMissed` until); a lookup nobody answered (no network yet) is
asked again next time. (W5) the lookups run inside the connection's socket future (`_lookingUp`), so HttpClient's
`connectionTimeout` and cancel cover them. (W6) `relayPort`'s `no_dns` lookup prefers IPv4. (W9) StreamTunnel's relay
cache key includes the token. Part 2 of the review: (W10) `prepareToPlay` shares one health check (`_check`) and one
Play without WireGuard? question (`_asking`) per tunnel, and asks nothing for a play already left (`wanted`: main.dart
passes the play's number, `PlaybackService.playGeneration`; Multiview `mounted`); (W11) once the viewer chose to play
without it, plays don't wait: the tunnel is checked again behind them (`_recheckBehind`, at most every 30 s) and the
next play goes through it once it answers. Tests: playlist_wireguard_test (+6), playlist_dns_test (+3). W1 read on both
sides, not run on a device.

## Playlist User agent (2026-12-07, Claude, `claude/playlist-user-agent`)
Discord suggestion "Custom useragent support" (MattTheTekie): "Some channels require users to set their useragent's to
not get ads or even to play in some instances"; owner: build it. Settings > Playlist Manager > a playlist > **User
agent** (every platform; under DNS / WireGuard): Default / TiviMate / IPTV Smarters Pro / VLC / Kodi / Custom (typed in
a dialog: `_UserAgentDialog`, a `TvTextFieldGate` field, its submit goes to Save, never pops). The line under the menu
shows the string sent. Not in Add Playlist (no advanced spot there); Edit login keeps the choice.
- **Stored on the playlist**: `PlaylistProfile.userAgentPreset` (a `UserAgentPreset` name, `custom`, or null = Default)
  + `userAgentCustom`; JSON keys only when set. It describes the provider, so it travels: sync (the playlists key is
  one JSON string; `matchSyncPlaylists` keeps unknown fields), Transfer, backups, `XtreamSwitch` (`copyWith`). An older
  build ignores the keys (and drops them when it saves the list); a preset name this build doesn't know is kept and acts
  as Default. Presets are stored by name, so a later build can move a preset to a newer version string.
- **Presets** (`UserAgentPreset`, sources checked 2026-12-07): TiviMate `TiviMate/5.3.3 (Android 12)` (5.3.3 = latest,
  APKMirror 2026-06-23; format from real captures on whatmyuseragent.com/apps/mobile-app-tivimate and Dispatcharr's
  preset `TiviMate/5.1.6 (Android 12)` in core/fixtures/initial_data.json); IPTV Smarters Pro `IPTVSmartersPlayer` (its
  stream requests in a Tuliprox server log, github.com/euzu/tuliprox/issues/17; forums also quote `IPTVSmartersPro`,
  never seen in a capture: Custom); VLC `VLC/3.0.24 LibVLC/3.0.24` (libVLC's default, vlc 3.0.x `src/libvlc.c`, 3.0.24 =
  current on videolan.org); Kodi = a real Kodi 21.2 capture on a Fire TV Cube (whatmyuseragent.com/device/amazon/
  fire-tv-cube-gen-3; format `CSysInfo::GetUserAgent`, xbmc/utils/SystemInfo.cpp).
- **`PlaylistUserAgent`** (services/playlist_user_agent.dart): order **a channel's own (M3U `#EXTVLCOPT:http-user-agent`,
  `#EXTHTTP`) > the playlist's > the app's default**. Registry by playlist id (+ server hosts for guides), filled by
  `StorageService.getPlaylists` / `setPlaylists` (every read and write of the list, any isolate that reads it);
  `channelHeaders(channel)` = the channel's headers + the playlist's agent when they name none (any case);
  `withAgent(headers, default)`; `forUrl(url)` = the playlist on that host.
- **Where it's sent**: M3U download + header guides + `M3uImport` (`userAgent` passed into the isolates); Xtream
  player_api.php (`XtreamApiService._headers`, read per request; `XtreamBulkList`; the Connection check's status call);
  `XtreamSwitch` (short link + login); the provider's own guide (`EpgService._refreshOne` by host: xmltv.php, url-tvg on
  its server; free guides and other hosts keep the default). Android streams: `PlaylistDns.streamHeaders` (every
  controller: first play, reload, backup servers, Multiview tiles), native zaps (`NativeVideoSurface.replaceLive` sends
  the header's agent as `userAgent`), the unreadable-stream sniff; the vendored `HttpVideoAsset.takeUserAgent` makes a
  User-Agent header the stream's agent and takes it out of the headers (OkHttp through StreamDns / StreamTunnel sent it
  twice; DefaultHttpDataSource let the zap's default replace it). mpv / AetherEngine / iPhone PiP: `openDesktopStream`
  puts the headers on the Media (FFmpeg's `http-header-fields` User-Agent beats mpv's `user-agent`), `StreamOpenCheck`,
  `PlaylistDnsRelay` sessions. Recordings: live ones keep the channel's own agent (`RecordingEntry.headers`), the
  schedule sends `userAgent` (RecorderService.kt); downloads get it in their headers (Downloader.kt, DesktopRecorder).
  Catch-up keeps the playlist id + the channel's own agent (`CatchupSession.channelFor`). Copies from another playlist
  (Connection check, copy fallback, mpv recovery) carry their own playlist's agent. MX Player gets it in its headers
  (VLC / Just Player take none from an intent). Speed test's provider part, `StreamProbe` (editor stream test,
  Multiview), Media Hub's IPTV copies, Dispatcharr's stream warm-up.
- **Left as they are**: Tuliprox's and Dispatcharr's own APIs (`User-Agent: VesperTV`: the app's own integrations, not
  the provider's lists or streams), channel logos (image cache), free guides.
- Send log: `User agent: "<playlist>" = <preset or custom> · <string>` in the device lines (one per playlist with a
  choice). 5 strings x 8 languages. remote.html row + guide.json. Tests: test/playlist_user_agent_test.dart (20),
  playlist_manager_screen_test (+1), native VideoAssetTest (+2).

## Favourites drawer + Favourites tab (2026-12-05, Claude, `claude/favourites`)
Discord (Thefibertek, Shield): "Press the right button and it open Favorites group" (TiviMate: a box of favourite
channels over the video, what's on, no guide). Owner: "add a favorites drawer that would open on a live stream so a user
can quickly navigate their favorites list", "all those arrows / buttons will have the option" (defaults unchanged), and
"add a toggle to put movies and tv shows favorites to the main tab along that feature" (he chose Movies + TV Shows only;
favourite channels stay in Live TV and the drawer).
- **Drawer:** a Favourites tab in the player's side panel (`widgets/player_side_panel.dart`, `_PanelTab.favourites`,
  after Last channels) + the arrow choice `favourites` (`PlayerArrow.actions`, after Side drawer) that opens the panel on
  it (`startOnFavourites`). Details and rules: dev-notes/remote-buttons.md "Favourites drawer". Android `PlayerScreen` and
  Apple TV `DesktopPlayerScreen` (Siri Remote arrows); computers get the tab in the panel (Left / the edge tab), phones
  too (swipe right), no arrow remap there.
- **Tab:** Settings > Appearance > Tabs > **Favourites** (`AppPreferences.showFavouritesTab`, per viewer
  `vesper_show_favourites_tab`, off; AI settings key `favourites_tab`). Tab id `AppPreferences.favouritesTab` =
  'Favourites tab' (never 'Favorites', a group id; label `tr('Favourites')` via `_tabLabel`). `isTabHidden` hides it
  while off or with Movies and TV Shows both hidden (nothing to show; the switch row goes too); never the fallback tab.
  In `TvHomeScreen._tabs` after TV Shows, so the tabs column, the top pill and the phone pill list it before Media Hub;
  Sports Mode's rail too (`TvHomeScreen(initialTab: favouritesTab)`).
- **A browse tab** (`_isBrowseTab`, not `_hasWhatsNew`): the Movies / TV Shows machinery as is (parks the live channel,
  groups rail = `_col1Scope`, hero + rows = `_col2Scope`, `_browseRowKeys` / `_moveBrowseRowFocus`, `_handleBrowseLeft`,
  top pill Up / Down, Back content -> rail -> tabs, phone pages 1 / 2). Rail (`_buildFavouritesRail`): Movies and TV
  Shows (a hidden tab's entry goes), jumping to that kind's first row; none of that kind = a "No favourites yet." snack.
  Rows (`_buildFavouritesBrowse`): `favoriteMovies`, then `hasCatalogDb ? favoriteSeries : favoriteShowChannels` (the TV
  Shows tab's choice), through `_buildFavoritesBrowseRows` (now with `rowTitle` / `label`: pseudo groups
  `__favourite_movies__` / `__favourite_shows__`, "Movies · playlist" when 2+ playlists, one A-Z row with Mix playlists).
  Starred titles only, not favourite groups. OK = `_openMovie` / `_openSeries` with the row as group, so Back from the
  page lands on that row (`_FavoriteCardExtras.row`); hold OK = `_holdMovie` / `_holdSeries` (Remove from Favourites
  first). Rebuilds on every PlaylistManager notify like the other browse tabs (not the TV tab's liveViewSignature), so
  a removed star leaves at once; `ensureFavoriteCatalogLoaded` each build (cached). Known: the hero keeps the removed
  title until the next move (the Movies tab's Favourites view does the same).
- 2 strings x 8 languages; remote.html rows "Favourites drawer" (Full screen) and "A Favourites tab for movies and shows"
  (Movies & Shows) + guide.json. Tests: tv_favourites_tab_test (10), player_side_panel_favourites_test (8),
  player_arrow_remap_test (+2), remote_buttons_test (+1), profile_tabs_test (+1), vesper_settings_tool_test (+1).
- **Expand catalog on the Favourites tab (2026-12-09, `claude/fav-expand-catalog`):** hold OK (long-press on touch) on the rail's Movies / TV Shows = a menu with Expand catalog + Cancel (`_favouritesKindMenu`); it opens `GroupCatalogScreen.favourites` with the starred titles already in memory (`favoriteMovies` / `favoriteSeries`, M3U shows as channels), A-Z with Mix playlists, else the row's order. No catalog-DB query, so titles from several playlists open through their own playlist. Back refocuses the entry (`_firstGroupRowFocusNode` / `_favouriteShowsRailNode`). Not done: the Movies / TV Shows tabs' own Favourites row (its hold is Clear favourites).

## Expand catalog: Year (2026-12-05, Claude, `claude/year-filter`)
Discord suggestion (owner): "when in a movie category ie crime, add a separate year selection so you can choose which year
ie 1980 etc and then choose the drop down with rating and a-z order"; owner chose **years and decades**. Movies and TV Shows
alike (`GroupCatalogScreen` serves both).
- **Two buttons at the top right:** Sort and Year, glass chips (`GlassFilterChip`, widgets/glass_filter_chip.dart, moved out
  of Media Hub's Expand collection with `GlassMenuChoice`) opening glass menus (`showGlassMenu` + `GlassMenuDialog` +
  `TvDialogOption`; the choice in use checked and focused). Sort was a Material `PopupMenuButton`: same six orders, still
  saved per tab (`vesper_catalog_sort_vod|series`). Beside the title a chip reads "Sort  ·  A to Z" (label capped at 220 px,
  then "…": Portuguese's "Classificação (da mais alta à mais baixa)" is ~300 px). A phone (< 600 px wide) has no room
  there: the chips get their own row under the title (AppBar `bottom`, scrollable, Media Hub's layout) and show the choice
  alone ("A to Z", "1980s", capped at 150 px), like the old Sort button, so both fit on a 360 px screen.
- **Year menu** (`_pickYear`): All years, then section Decade (every decade with a title), section Year (every year with
  one), newest first, each with its count (`catalogYearChoices`, utils/catalog_year_filter.dart). No year anywhere: "These
  titles carry nothing to filter by.". Picking the one in use changes nothing; All years clears; a kept choice the group no
  longer has gives All years the focus. The choice (`CatalogYearFilter`: a decade or a year) is applied before the Sort
  (`keepCatalogYear`, then `sortCatalogChannels` / `sortCatalogSeries`) and kept per group (`playlistId|category|title`)
  for the app run in a static map (`_lastYear`, like Media Hub's `_GridChoice`), not saved. The "{n} titles" count, the
  first spotlight title (`_spotFirst`) and the empty text ("No titles match these filters.") follow it; the grid jumps
  back to the top.
- **A title's year:** the year in the provider's name first (`searchTitleYear` in search_title_groups.dart = Search's
  `searchTitleParts` year: "(1984)" / "[1984]" anywhere, else " - 1984" / " | 1984" at the end; "Blade Runner 2049" has
  none), with a cheap path (a bracketed year needs no title cleanup, a name without any 19xx / 20xx number has none);
  else the TMDB `releaseDate` (only with a TMDB key, once looked up; the TMDB sort's enrichment fills more while it runs,
  the grid picks them up on its next rebuild). Titles with neither are hidden while a year is chosen. Names are read once
  per load (`_nameYears`) and lazily: at the first Year menu, or at load when a kept choice needs them (3,000 mixed names
  ~14 ms on the PC, a few times that on a box). The spotlight's year follows the same rule (was TMDB only).
- **Remote** (`_onHeaderKey`, `_rowWrap`, explicit per CLAUDE.md §10): Left / Right walk Back, Sort, Year; Down from any of
  them = the grid's first title (the grid jumps to the top; a card not built yet takes the focus when the jump builds it:
  Flutter defers `requestFocus` on a detached node); Up from the grid's top row = Sort (default traversal went to Back from
  the left columns).
- 2 strings x 8 languages ('Year', 'All years'; reused 'Sort', 'Decade', '{n}s', 'No titles match these filters.', 'These
  titles carry nothing to filter by.'); remote.html Expand catalog row + guide.json. Tests: test/catalog_year_filter_test.dart
  (5), test/group_catalog_year_test.dart (7: menu + Sort + remote, kept choice + empty text, TV Shows, scrolled grid, long
  Portuguese labels on a TV and a phone, no years). Shared Dart: Android, Apple TV, iPhone and computers get the same
  screen (Siri Remote = arrows + select). Not box-tested.
**Highlights page** (2026-12-05, apple session on this branch; owner: "Rather than having to hold on a past game and
select highlights ... go in highlights. Select a league and see the highlights, filter by times, day or teams or team
and time/date"): Sports Trak's tools row has **Highlights** after My Teams (`!kAppStoreBinary`), opening
`SportsHighlightsScreen` (screens/sports_highlights_screen.dart). League chips = the viewer's Sports Trak leagues with
highlights (`GameHighlights.leagueOffered`, split out of `offered`; none = every such league), the filtered league first.
Day (`HighlightDays`): Last 3 days (default) / Last 7 days / Today / Yesterday / one day back to 13 days; with a team also
Last 30 days and This season (`teamOnly`: a whole league is read one scoreboard per day, so at most 7 days). Team: All
teams, then My Teams, then A to Z (the league's table, else the teams in the list); team leagues only. Games:
`findHighlightGames`: a team = its season schedule (`teamSchedule`, one request, any length), a league = each day's
`gamesForDay`; finished + `offered` + inside the days, newest first; null (= "Some scores could not be loaded") when the
schedule / every scoreboard failed. Rows: when + status, both teams, score (Hide scores: "at" / "vs", no status), and
once the remote rests 350 ms on a game the number of videos (`GameHighlights.forGame`, one game at a time: an MLB game
is two requests). OK = `showGameHighlights` (the game's list, plays as before), hold OK = Sports Trak's game menu
(`onMenu: _openGame`). D-pad: zones league chips / Day + Team / games, Up / Down dispatched (CLAUDE.md §10), Left / Right
held on a game; the remote goes to the newest game once the list loads unless it already moved. Phones: two-line rows,
chips scroll sideways. 12 strings x 8 languages; remote.html "Highlights by league, day and team" + guide.json.
test/sports_highlights_screen_test.dart (10). Not tried on a box.

## The TV launcher's search finds VesperTV's titles (2026-12-07, Claude, `claude/launcher-search`)
Owner: "android launcher can search through vesper content". Settings > Appearance > Tabs > **Search from the TV home
screen** (Android TV boxes only, **on by default**, device-only `vesper_launcher_search`, in `_syncSkipExact` like the
launcher rows). Which launchers can ask an app at all (researched 2026-12-07):
- **Android TV home (classic launcher) + the Google app for Android TV (Katniss): yes.** System search queries every
  installed app whose searchable has `includeInGlobalSearch` (developer.android.com/training/tv/discovery/searchable);
  sideloaded apps work (SmartTube, Kodi-style apps reported); the viewer can untick apps under Settings > Google
  Assistant > Searchable apps. No allowlist found. Results come as a row per app.
- **Google TV (Chromecast, onn, Google TV Streamer): no.** Search is Google's cloud catalog (Media Actions feed, partners
  only; Jellyfin lost its results moving to Google TV). Engage SDK = Continue Watching / recommendations, allowlisted.
- **Projectivy: no search of its own** (spocky, miproja1 #82 / #34): its search opens the box's system search, so on a
  classic Android TV box Katniss still asks us (not tested).
- **Fire TV: no** (Amazon's catalog, Universal Search and Browse, partner programme).
- **Phones: not built.** Pixel Launcher's search shows app shortcuts (ShortcutManager, 15 at most: not a catalog);
  AppSearch documents from a third-party app aren't shown by any launcher found; Samsung Finder may read a searchable
  provider (unclear, untested). Possible later: favourite channels as app shortcuts.

**How (Android):** `res/xml/searchable.xml` on MainActivity (SEARCH filter + `android.app.searchable`), authority from
`build.gradle.kts` `resValue` (`<applicationId>.search`, so the alpha has its own; `buildFeatures.resValues`).
`LauncherSearchProvider.kt` answers `search_suggest_query` from disk, never by starting the UI (the launcher asks with
the app in the background or not running): Dart's index in `files/launcher_search/` (`LauncherSearch`,
lib/services/launcher_search.dart) + the catalog database for movies / shows (its own connection, read-write + WAL like
`CatalogDatabase` (a read-only or non-WAL connection would change / fail on the journal mode), SELECT only, no collators).
Files: `scope.json` (version 1, on, live / movies / shows / hub, catalog path, shown playlists, per playlist the hidden
groups, groups with a PIN lock (opened or not: the launcher is used after VesperTV is left), a kids profile's allowlist
(adult names out), `adultGroupWords`, the result labels in the app's language), `live.tsv` (the viewer's
`visibleChannels('tv')` minus locked / adult groups and adult names, one per folded name, 60k max), `hub.tsv` +
`hub_items.json` (Media Hub titles of the movie / show rows loaded in this run, never a source under Other or a custom
type, 1500 max; none on a kids profile; a run that never opened Media Hub keeps the earlier run's titles whose source is
still on and not under Other, `keptHubTitles`). Lines: `" " + fold \t id \t title \t image \t year`; folding = TitleSearch's
(`SearchFold` in LauncherSearchIndex.kt mirrors it, same test cases). Written ~45 s after start and 3 s after each trip to
the background, live lines only when `liveViewSignature` (+ viewer, Live TV tab) changed, each file through a temp + rename.
Movies / shows: `search_name LIKE` per word on the shown playlists, prefix first, 300 rows, then the scope, ranked like
Search, one per title + year, 12 per kind, 30 in all (rank, then live / movie / show / Media Hub). Pictures only plain
public links (`safeImage`). Year / length are "required" columns: a title without a year gets this year there (never in
the text), length 0. Only the system search app (GLOBAL_SEARCH), adb's shell and the app itself get answers; other apps
on the box get nothing. Logcat tag `VesperSearch`: counts and ms, never the text.

**Opening:** a result's link is `vespertv://launcher/find?t=live|vod|series&id=` or `t=hub&k=`; "search in VesperTV"
(ACTION_SEARCH) becomes `find?q=`. `LauncherChannels.kt onIntent` keeps it as the pending link (so startup's resume stays
out of its way), Dart's `LauncherChannels.openPending` -> `LauncherSearch.resolve`: looked up again for the viewer in use
(`PlaylistManager.launcherMovie` / `launcherShow`: playlist shown, not hidden, no lock, not adult; a live channel among
`visibleChannels`, not under a lock; Media Hub: its source still on and not Other) -> `openLauncherCard` (channel plays,
movie / show page, Media Hub page; `q` = Search with the text). Gone = nothing opens (log `Launcher: search result ...`).
Send log: `LauncherSearch: on, [kids profile, ]live N, movies N, shows N, Media Hub N (P playlists)` (movies / shows =
the catalog's category counts through the scope, counted again only when the scope or `writeGeneration` changed) or
`LauncherSearch: off`.
Apple: nothing built. iPhone / Mac: Core Spotlight (`CSSearchableIndex` items + a `NSUserActivity` continuation) could
put titles in Spotlight; Apple TV: its search is the TV app's catalog (Apple's video partner programme), Core Spotlight on
tvOS not confirmed. 2 strings x 8 languages; remote.html row + guide.json.
Tests: test/launcher_search_test.dart (12), LauncherSearchIndexTest (Kotlin, 11).
**Emulator (Android TV 16, APK 1229):** index `live 7, movies 8, shows 2, Media Hub 10` with the demo playlists;
`adb shell content query --uri content://com.nox.nox_iptv.search/search_suggest_query/<text>` answers in 1-16 ms, also
with the app force-stopped (no activity started); a live result played full screen, a movie / show / Media Hub result
opened its page (cold and warm), ACTION_SEARCH opened Search with the text, a stale id opened nothing. The emulator image
has no Google app for Android TV (Katniss), so its launcher's Search sends ASSIST (an app chooser) and no launcher results
could be seen: **the real launcher row needs a real Android TV box** (Homatics: check Settings > Google Assistant >
Searchable apps lists VesperTV). Phone emulator: no index (not a TV), provider empty, app fine.

## Play on TV (2026-12-07, Claude, `claude/play-on-tv`)
Owner: "Play on TV option from a phone. Using same wifi or maybe with syncd devices (since now our sync see devices
name/Id)" -> both: the same Wi-Fi first, the sync relay when the TV isn't on that network. Discord suggestion '"Play
on Tv" button on Phone'. A phone (Android or iPhone) picks something, Play on TV, a TV by name; VesperTV open on that
TV plays it.

**Code.** `lib/services/play_on_tv/`: `play_on_tv_protocol.dart` (wire format, sealing, keys: no Flutter),
`play_on_tv_receiver.dart` (TV: UDP discovery answers, HTTP server, relay long-poll, trust rules),
`play_on_tv_sender.dart` (phone: discovery, TV list, Wi-Fi then relay), `play_on_tv_resolve.dart` (finds the item in
the TV's own playlists), `play_on_tv_items.dart` (what the phone sends for a channel / movie / episode / show / Media
Hub title; `noteHub` remembers Media Hub titles played this run, called from `playArchiveTitle`), `play_on_tv.dart`
(app singleton: storage, sync, lifecycle). TV side in the app: `lib/screens/play_on_tv/play_on_tv_host.dart`. Phone UI:
`lib/widgets/play_on_tv_sheet.dart` (`showPlayOnTvSheet`, `playOnTvOption`). Relay: `tools/pair_relay/play_link.py`.

**Who listens.** TV boxes (`DeviceTypeService.television`), Apple TV and computers (`PlayOnTv.canReceive`), while
VesperTV is in front (`AppLifecycleListener` onHide / onShow in main.dart stops / starts everything). Settings > Backup
& devices > Play on TV: on by default on TVs, off on computers (a listening app brings up the firewall question
there); Forget allowed phones. Phones never listen (`canSend`). Idle cost: one relay long-poll (50 s) when the sync is
on VesperTV's relay; no timers, no busy loop.

**Discovery (Wi-Fi).** No mDNS / Bonjour (a new plugin would need tvOS halves, and iOS needs Apple's multicast
entitlement for raw multicast / broadcast). A phone sends a small UDP probe (`{"vtv":"play?"}`) to port 47631 by
broadcast and to every address of its own /24 networks (an iPhone's broadcast fails without the entitlement; the
unicast sweep only needs the Local Network permission, NSLocalNetworkUsageDescription already in the plists). TVs answer
only private / loopback addresses, at most 20 answers a second: id, name, kind, HTTP port, and a sync tag (HMAC of the
TV's id with a key of its sync: a phone of the same sync recognises it, nobody else learns anything). The TV's HTTP
server takes port 47632 when free (else any), so the address in its sync label stays right. Its sealed
`SyncDeviceLabel` carries `r` (Play on TV id), `h` / `p` (LAN address and port) while it listens
(`CloudSyncService.playOnTvLabel`, `refreshPlayOnTvLabel` sends it at once): a synced phone tries that address even
when the probe got no answer (another subnet), then the relay.

**Messages.** `PlayOnTvItem`: kind (live / movie / episode / show / hub), name, the phone's playlist as a hash of its
provider account (`syncPlaylistAccount` in sync_merge.dart, the same identity `matchSyncPlaylists` uses: ids differ per
device) + its id + name, the raw id, group, Xtream show id, show name, season / episode; Media Hub: a hash of the
source's add-on address (an address can hold a debrid key), a trimmed meta preview, the video id. Never a stream URL:
the TV plays from its own playlists or says it doesn't have it. `PlayOnTvMessage` adds a random id, the sender's name
and kind, and the position (a movie / episode goes on at the same point: the TV writes it as its last position before
playing, both players resume from it). Answers: playing / pin / missing / refused / busy / failed (+ offline /
unreachable on the phone).

**Trust.** Same sync: AES-256-GCM with keys every device of the sync derives from its secret (HKDF, `vesper-play-v1`,
never the snapshot's own key). Not on the TV's sync: X25519 (the `cryptography` package, pure Dart): each device has a
seed kept on the device (`play_on_tv_dev_identity`, never transferred / synced / backed up), the phone seals with the
shared key; the TV asks once on screen "Allow <phone> to play on this TV?" (Allow focused = OK; Don't allow, Back or a
minute = no) and remembers the phone's public key (`play_on_tv_dev_allowed`, 20 at most). A no blocks that key 10
minutes; one question at a time, 5 per 10 minutes at most. Over the Wi-Fi every message is bound to a one-time
challenge from `GET /vtv-play/hello` (60 s, single use, sealed with the TV's id in the AAD), so a copy can't play
again; the TV's HTTP server only answers private addresses, 60 requests a minute per address. Through the relay the
AAD binds the message to the TV's place and the answer to the message id; the TV also drops ids it already took.

**Relay** (`play_link.py`, memory only, routes under `/api/sync/<id>/` so nginx's sync location covers them):
`GET .../play` (the TV's long-poll, 50 s), `POST .../play/<slot>` (a phone of the sync; waits for the answer: 30 s for
the TV to take it, then 25 s), `POST .../play/reply`. relay.py checks the sync's token and that the caller's
X-Sync-Device is a live place on that sync; the target must be a live place (409 no-device) and polling now (409
offline). 16 KB bodies, 120 messages an hour per sync, the per-IP sync budget, 400 TVs held at once (503 + Retry-After:
the TV waits 60 s), 200 waiting phones. A poll never writes the sync's meta. Devices on this sync's list gets
`"play": true` for a place polling now ("Through Sync" on the phone). Only for syncs kept on VesperTV's relay: a sync on
a Tuliprox / Dispatcharr has Wi-Fi only. Tests: `tools/pair_relay/test_play_link.py` (8) + a Play on TV step in
`smoke_sync.py`.

**On the TV** (`PlayOnTvHost`): live / movie through `AppVesperHost.playChannel` (the AI `play` tool's path: media_kit
on Apple TV / computers, the external player when set), an episode with its show's queue like the show page (Next
episode), a show opens its page, Media Hub through `AppVesperHub.play` (stream picker / Auto-play as on its page).
Found only among what the active viewer sees (`shownProfiles`, hidden groups / channels: `visibleCatalogMovie`,
`visibleCatalogShow`). A channel in a group locked with the PIN: the TV answers `pin` at once and shows the PIN pad;
the right PIN opens its groups for the run (`PlaylistManager.openLocksOf`) and plays. TopNotice "From <phone>: <title>",
or "<phone> sent <title>: not on this TV".

**On the phone.** Hold menus: TV home's live channel menu, movie / show posters (`showTitleHoldMenu` `playOnTv:`:
TV home, Search, Expand catalog, Media Hub `holdHubTitleMenu`), Home's row menu (a Continue Watching card goes on where
it was left), episodes on a show's page (hold now opens a small menu on phones: Play on TV / Mark as watched), movie
pages (IPTV + Media Hub: a Play on TV button), the player's More (Android `PlayerControls.onPlayOnTv`, iPhone
`DesktopPlayerScreen` pill): sends with the position and pauses the phone once the TV plays. The sheet lists the
Wi-Fi's TVs and the sync's TVs / computers merged by id (Same Wi-Fi / Through Sync / Not open now), sends, and shows
the answer as a snackbar; a phone not on the TV's sync sees "Press OK on <TV> to allow this phone" after 1.5 s.

**Send log** `PlayOnTv:` lines: listening / stopped, no relay path (why, once), TVs found (Wi-Fi / sync / open), the
path used and the answer, a new phone asked / allowed. No names of content, addresses, keys or ids.

**Apple.** Shared Dart: iPhone sends (its player's More + the menus), Apple TV receives. Native change: only the
NSLocalNetworkUsageDescription text in ios / tvos / macos Info.plist (no NSBonjourServices: no Bonjour). The tvOS
receiver binds a UDP socket and an HTTP server (dart:io), like the existing Wi-Fi transfer: check on the tvOS CI build
and the Game Room Apple TV.

**Tests:** play_on_tv_protocol_test (8: format, sealing, keys, pairing, label, local addresses), play_on_tv_resolve_test
(6: other playlist ids, name fallback, catalog ids, episodes by number, shows), play_on_tv_lan_test (5: discovery over
loopback, unsynced phone refused until allowed, synced phone at once, a copied message refused, the relay path both
ways with a fake relay).

### Multiview: 9 screens (2026-12-07, `claude/mv-nine`)
FK (Discord, "Option for stream info when using multiview" thread) showed another app with 9 screens; the owner doubted
more than 4 could play, so it is opt-in and says its limits. Layout button: Equal -> 1 + 3 -> Picture-in-picture ->
**9 screens** -> Equal (`vesper_multiview_nine`, device-level like the others). Shared: `multiviewSlotRects(nine:)` =
fixed 3x3 of 16:9 places (the list is always `multiviewMaxScreens` = 9 long), `nineGridMove` (arrows by place; Up from
the top row = header), `showNineScreensNotice` (9 decoders / 9 connections / 720p-1080p / weak boxes, "Don't show this
again" = `vesper_multiview_nine_tip_hidden`), presets `nine` (up to 9, no gaps; older apps open the first 4 as equal),
`MultiviewTileError` / `isDecoderShortageError`. Android: all 9 cells allocated, `_cellCount` = 4 outside 9 screens;
Enlarge off (hold = full screen); leaving 9 screens keeps the first 4 (the one with the sound among them) and closes the
rest; `_nineCopy` plays a copy already measured at 360-720p (no stream test, which costs a connection; the overload
path's `_lighterCopy` still tests later). **Out of decoders:** media3 tries every decoder for the format (hardware, then
software with decoder fallback on); when none starts, `ERROR_CODE_DECODER_INIT_FAILED` (`DecoderInitializationException`);
the vendored listener retries in place 3 times, then reports it. That screen now shows its message on the tile (channel
kept: OK > Reload / Change channel / Remove), its player is disposed (decoder + connection freed), the others play on;
same for any error a screen gives up on (`_watchTileError`), and a screen that fails to open (was a snackbar). Many boxes
will rather fall back to a software decoder and stutter (frame saver / lighter copy then). Not checked on a real box.

**Computers, Apple TV, iPhone (`DesktopMultiviewScreen`, 2026-12-07, `claude/mv-nine-apple`):** `DesktopMultiviewLayout.nine`.
Places = `desktopNineScreens`: 9 on a computer, **6 on Apple TV / iPhone / iPad** (each screen is its own mpv player:
32 MiB read-ahead, decoder frames, a texture; tvOS / iOS end an app over its memory limit and VideoToolbox plays about
four 1080p60 at full speed, past that mpv decodes on the CPU). Not measured: raise it after a device test. Send log says
which (`desktopNineScreensWhy`). The header still says "9 screens" there. Apple TV (remote): Android's round (Equal ->
1 + 3 -> PiP -> 9 screens -> Equal; the remote stays on the button), `_nineKey` = `nineGridMove`, Up from the top row =
header, hold OK = full screen (no Enlarge), Add screen up to the places, the notice when picked, leaving keeps the first
4 (`_fitFour`, snackbar). Computers / iPhone (mouse): Layout menu > 9 screens = every place of the grid shown
(`_buildNineGrid`). Presets: a 9-screen preset opens its first 6 on Apple (logged). `_nineCopy` = Android's (measured
360-720p copy; mpv records sizes); a Stream sources pick stays as picked. Not done on mpv: the per-screen decoder error
tile (mpv falls back to software decoding instead of failing; `DesktopLiveRecovery` handles stream errors). Tests:
desktop_multiview_test (+2, + opening case), desktop_multiview_remote_test (+1, round test extended). Not run on a
device: no Apple TV / iPhone / Mac run, Swift untouched.

## Playback speed (2026-12-07, Claude, `claude/playback-speed`)
Jfrsn (Discord): "Don't want to sit through a 3 hour nfl game". 0.75 / 1 / 1.25 / 1.5 / 2 / 3x for what isn't live
(`Channel.isLive` false: movies, episodes, recordings, downloads, network folder, server DVR, catch-up, trailers and
highlights). Options-row tile `speed` (also the phone pill's More and remote arrow `opt:speed`), `showSpeedPicker`
(widgets/speed_picker.dart), a GoldTag beside the badges while not 1x. Sound keeps its pitch (media3 Sonic).
- **Rules** (services/playback_speed.dart, `PlaybackSpeed`, shared with the other players): one speed in memory, tied to
  what it was picked for. `playing(channel, queue:)` on every start: same show (xt_ep_ / arc_ep_ series key, or both in
  the Up Next queue) or same catch-up channel keeps it, anything else is 1x. `closed()` (player closed) keeps a show's,
  drops the rest. `reset()` on a profile switch. Live (the Live pause copy too) is always 1x; Multiview never asks.
- **Android:** `PlaybackService.setSpeed` / `speed`; a new player gets the speed before `play()`. While not 1x, every 5 s:
  a player that reports 1x (Surround passthrough: encoded sound can't change speed) goes back to 1x with a top notice;
  dropped frames are logged once a minute (`Speed:`).
- **Computers / iPhone / Apple TV** (`claude/playback-speed-apple`): `DesktopPlayerScreen` = tile `speed` on Apple TV's
  options row (+ `opt:speed`), the iPhone pill's More, a computer bar button, the tag beside the badges; the catch-up
  programme playing is what the speed belongs to (`_speedChannel`). `desktop_stream_setup.dart`: only the full-screen
  player follows `PlaybackSpeed` (`followPlaybackSpeed` on each of its players; the guide's preview, Multiview and
  trailers stay 1x; a hand-off to the preview = `stopFollowingPlaybackSpeed`, back to 1x). Every `openDesktopStream`
  asks `playing()` for the title (before a Connection check copy) and sets `Player.setRate` (mpv `speed`, pitch kept by
  mpv's scaletempo; AetherEngine's rate, its bridge's `rate` call): mpv before the file opens (it keeps `speed` between
  files, so a live channel after a 2x film was fast), live = 1x always; after `MpvLiveCushion.opened` a picked speed is
  written again (the cushion's `start` puts 1x back when Gradual had slowed the previous live channel; it only touches
  live after that). AetherEngine: the rate after the load, a picked one always sent (whether the engine keeps it across
  loads isn't known), and never to a paused engine (AVPlayer's `rate` starts a player; unknown for the engine): a
  `play: false` open or a pick while paused is held and sent at its first play (`sendRateWhenPlaying`, a newer rate
  takes over a held one); an open that plays (`play: true`) sends it at once (`startsPlaying`: waiting for `playing`
  let a live channel after a 2x film run fast for an instant). No passthrough notice there (Android only). test/desktop_playback_speed_test.dart (10, 6 with a fake engine whose rate change starts it). Not run
  on a device: mpv's 3x on an Apple TV, AetherEngine's rate (Swift: `engine.setRate`, only compiled on CI).
- test/playback_speed_test.dart.
**V-Musik (2026-12-07, `claude/vmusik-play-on-tv`; Android phone -> Android TV / computer).** Owner: "Adding this to
vMusik would be nice too, lots easier for people to search on their phone". Kind `music` (`PlayOnTvMusic`: type song /
queue / list / album / playlist / mix, title, browse id + params, `MusicTrack.toJson` songs, index; never a sound's
address, covers' addresses do travel). Phone: a song's hold menu, album / playlist / artist pages (their buttons and the
artist photo's row), Liked / History / own playlists (the songs travel), Now playing's More (`sendMusicQueueToTv`: queue
+ position asked at send time, phone pauses once the TV plays). `PlayOnTvMusic.fit`: 12 KB of songs at most (the relay
takes 16 KB; no relay change), the playing song and the next ones whole, the rest as id / title / artist (~140 songs),
the radio carries on after. TV (`play_on_tv_music.dart`, `PlayOnTvHost._music`): resolved first through its own
V-Musik, then `openSection('music')` and `MusicPlayer` (playSong = song + radio, playList with `position:`, playRadio);
an album / playlist the TV can't open (the phone account's private one) plays the songs sent. Kids profile: a song or
each queue song (20 checked) must come back in the TV's own Songs search (Restricted Mode), never a video; albums /
playlists only through the TV's own page (`MusicKids`), never the songs sent.

**Features.** A TV lists what it takes (`f: ["music"]` in the beacon, `hello` and its sync label): music = V-Musik
supported and its tab shown. No list = the first Play on TV build: the sheet says Can't play music, a tap says Update
VesperTV on this TV; an empty list (Apple TV, hidden tab) = Can't play music. The sender checks again against `hello`
and never posts music to a TV without the feature; an older TV that got it anyway refuses it (unknown kind). A new
kind later: add a feature the same way. Tests: play_on_tv_music_test (8).

**Apple (`claude/vmusik-play-on-tv-apple`, The Senate):** `playOnTvMusicHere({hidden})` (play_on_tv.dart) =
`MusicCatalog.available && !hidden`: its own V-Musik, or an iPhone / Apple TV while a V-Musik server is added in Media
Hub. iPhone sender: `musicCanPlayOnTv` uses it (the items, sheet and menus are shared). Apple TV receiver:
`PlayOnTv._features` lists music and `PlayOnTvHost._music` takes it under the same rule, resolved through
`MusicCatalog.current` = the server's catalog. App Store word check (tools/appstore/check_apple_path.sh): clean.
test/play_on_tv_music_apple_test.dart (2). Not run on an iPhone / Apple TV.

**Not ready (2026-12-07, cillfog).** A request on Who's watching? had no app navigator, so `askAllow` answered no and
the phone was blocked 10 min (until a restart, to the viewer). Now: `PlayOnTv.ready` (main.dart: past the splash, a
profile chosen, the navigator there) false = result `notready` (older phones read it as failed), nothing asked,
remembered or counted; the selector shows "{phone} wants to play something. Pick a profile first." (it has its own
`TopNoticeOverlay`). The question (`play_on_tv_allow.dart`) answers true / false / null: only Don't allow blocks. Back,
a minute, the app leaving the screen or the page disposed = null (a disposed dialog never completes `showDialog`'s own
future, so its State completes it); the receiver also gives up after 75 s. test/play_on_tv_not_ready_test.dart (11).
### Programme pictures from TMDB (2026-12-07, `claude/tmdb-programme-art`)
.r.o.m.a.n. (Discord, "Benefits all platforms", mockups). With the viewer's own TMDB key only (no embedded key; no key =
the old look, nothing asked). Settings > Appearance > Live TV > **Programme pictures from TMDB** (per viewer
`vesper_programme_art`, on by default, hidden without a key; copied with the Home / guide profile keys). Shown in the
preview box when nothing plays (`_idlePreview`: the Timeline's highlighted programme, else the one on now; backdrop +
TMDB's title logo, else the title) and on Dispatcharr server recording cards (`_RecordingCard.artTitle`: backdrop behind
the words, channel logo small in a corner). `services/programme_art.dart` (`ProgrammeArt`): `lookupTitle` drops "New" /
"Live" tags and skips generic listings (News, Paid Programming, No program data, Movie, sign-off, idle event names) and
games (`isGame`: vs / v / @); `_match` = TMDB search/tv then search/movie, exact folded title (`TitleSearch.fold`, name or
original name), then the same without the episode part (`withoutEpisode`: "Deadliest Catch: Runaway Train"); a "(1995)"
in the title must agree within a year; two exact matches = the more popular. One search per title, 3 at a time, 429 =
everyone waits Retry-After; the logo (`/images`, en then no language) only where a logo shows. Cache by folded title,
misses too: memory + `vesper_programme_art_cache` (device-only, `_transferSkipPrefixes`), 30 days, 3000 max; a failed
request is retried after 10 min. `widgets/programme_art_view.dart`: `ProgrammeArtBuilder` (own `select` on the switch:
nothing on the TV tab's signature) + `ProgrammeArtPreview`. Box-sized shades only (no full-screen gradient). Images
through `hdImageUrl` at the box's width, decoded at it.
**Guide `<icon>`:** used since 2026-12-16 (next section), before TMDB.
Apple: the preview's art only shows in `_idlePreview`, i.e. with no mini-player controller, so no `PlaneVideo` /
native-plane hole is mounted under it; it is plain Flutter on every platform. Not checked on a device.

### Game posters + the guide's own programme pictures (2026-12-16, `claude/game-posters`)
.r.o.m.a.n. (Discord, "Posters for Sporting Events in the TV Guide", like Teamarr's); owner: we draw them ourselves,
every platform, then "1 first, and we fill those who don't have them". Order in every picture slot
(`ProgrammePictureBuilder`, widgets/game_poster.dart): **the guide's own picture > our drawn game poster > TMDB** (above).
Slots: the preview box with nothing playing (`_idlePreview`) and Dispatcharr one-off recording cards (their channel found
in the playlists by the programme's tvg id, else the server channel's name: `_playlistChannelFor`; series / weekly rule
cards keep TMDB only). The guide's details card and the player's live info card have no picture slot: not changed.
- **Guide pictures:** `xmltv_parser.dart` reads a programme's `<icon src>` and XMLTV 1.1 `<image type=...>` (a backdrop /
  still first: the slots are 16:9, then the icon (Teamarr's posters), then any other image), web links only, <= 1000 chars
  (`programmeImageUrl`). `EpgRow.image` (rows going in only; rows read back carry null). EpgDatabase schema 5: column
  `programme.img` -> `programme_image(id, url UNIQUE)`, each address stored once (a show's picture repeats per airing; a
  700k-row guide with pictures would otherwise keep the same link hundreds of times); written only when a row has one (the
  insert without the column otherwise, so old-schema tests and guides without pictures are unchanged); `rowHash` adds the
  address only when there is one (rows without keep their old value: no rewrite of every guide after the update), so a
  changed picture rewrites its row; unused addresses dropped after each trim / clear (`_dropUnusedImages`, nothing read
  when the table is empty). Read one programme at a time (`imageAt`, a key lookup) through `EpgService.programmeImage`
  (last 200 answers kept per guide update). Shown whole (`BoxFit.contain`) over the same picture covering the slot, dimmed
  by a plain fill (no blur: weak boxes), decoded at the slot's size (`ProgrammeImageFill`); one that fails is never asked
  again this run and the slot rebuilds with the next.
- **Game poster** (`GamePoster`): Sports Trak's colour card (`TeamMatchBackground` + `TeamCardFace`, its baked colours):
  league logo + name (+ LIVE) on top, logos / codes, time or score (status only with Hide scores), "Chicago Bulls at Utah
  Jazz" under it (the feed's own joiner). No team colours in the feed = the card's charcoal pair
  (`TeamCardColors.plain`); an event without opponents (UFC, golf, F1) = the league logo, its title and time. Own layer
  (RepaintBoundary), nothing animates.
- **Which game** (`services/guide_games.dart`, `GuideGames`): no matcher of its own. The programme's day from Sports Trak's
  feed (`SportsService.gamesForDay`, cached), the games starting from 30 min before the programme to its end (`during`),
  `SportsChannelMatcher.shared` + `matchDay` (its cached guide index) + added sources, then `gameOnChannel`. Sports Trak off
  = none (`getSportsOff`, `MultiviewSports.leagues`); more than 12 h past / 3 days ahead = none. Asked only where a picture
  shows, after 350 ms at rest; one lookup at a time, the newest request wins; answers (misses too) kept per channel +
  start, 64 of them; a live / upcoming game is asked again after a minute (the score), others after 15.
Tests: test/game_posters_test.dart (14). Not checked on a device.
**Round 2 (owner on box 1341: never a poster, TMDB's "NBA Basketball" league logo on every NBA game):**
- Two causes, both reproduced in test/game_poster_lookup_test.dart with the real matcher. (1) `matchDay`'s default
  `limit` 8 (Sports Trak's cards): with 8+ channels naming the game, the viewer's own team channel ("US: NBA ATLANTA HAWKS
  FHD", guide "NBA Basketball") was cut; the lookup asks `GuideGames.matchLimit` 80. (2) `_dateInName` read "@ 16 Dec
  08:30 PM ET" as Dec 8 (month + the HOUR), so the owner's NHL event slots failed the date check: in Sports Trak too.
  Now the number after the month is a time when two digits follow it and then no digit (bugs-and-fixes row).
- `during`: a game starting before the programme ends whose first 3 h reach into it (a block starting at the top of the
  hour after the puck drop, a long block starting hours before); the pre-game show ending at the start and a post-game
  show aren't.
- TMDB waits: while the game lookup hasn't answered (`GuideGames.answered`), the slot keeps the place's own look, never
  TMDB's picture (a game's guide title, "NBA Basketball", has one); a failed lookup answers "no game" (TMDB then).
- Send log `GamePoster: <channel> <time>: found NBA Hawks at Heat` / why not (no game at that time (N that day), not
  matched to this channel (game: N other channels), Sports Trak off, not in the days Sports Trak loads, lookup failed).
- The full-video guide's details card (`_GuideRowDetails`, TV + phones) shows the guide's picture or the game's poster
  (`ProgrammePictureBuilder(tmdb: false)`), 16:9 at the card's height (<= 40 % of its width) left of the words.
- Tests set `GuideGames.debugFind` (none) and `settle` 0 in flutter_test_config.dart.

### Event channels before their event (2026-12-16, same branch)
Owner's log: NHL 02 / NHL 04 answered 404 at 18:33 for their 20:30 / 21:00 ET games (the provider sends nothing until
the event). `eventNotStartedMessage` (channel_name_events.dart): an event channel's name with a start in the future
(`parseChannelNameEvent`) + HTTP 404 / 410 or an empty answer = "This event starts at {time}." / "...tomorrow at
{time}." / "...on {date} at {time}." (viewer's time, 12/24 h) instead of the error, on Android's error screen
(player_controls.dart) and the mpv player's (`_tvErrorView`). Android's player already gives up on a 404 at once
(`isGoneError`); mpv's `DesktopLiveRecovery._trouble` stops reconnecting once `StreamOpenCheck.statusFor` has the
provider's 404 for such a channel (the first try may still go: the provider's answer comes after mpv's failure).
3 strings x 8. test/event_not_started_test.dart.

## Home Continue Watching: one row or two (2026-12-08, Claude, `claude/home-continue-merge`)
Owner (via Julius): one row is the default again (the look before 2026-12-06); two rows are a choice. Settings >
Appearance > Home > **Continue Watching**: One row / Playlists and Media Hub apart (`AppPreferences.homeContinueApart`,
per viewer `vesper_home_continue_apart`, off; AI settings key `home_continue_rows` = `one` / `apart`).
- `HomeScreen._continueRows()` builds both kinds for every caller (load, episode alerts, Media Hub details, a setting
  change: `didChangeDependencies` watches it). One row = `_continueRow(kind, playlists:, hub:)` with both lists sorted by
  `at` (play order, NEW notices first), no `hub_continue` row.
- `HomeRows` order / hidden state stay as they are in both modes. One row: the playlists' cards when Continue Watching is
  shown, the Media Hub's when Continue Watching · Media Hub is shown (a row hidden while they were apart keeps its
  titles out), placed where Continue Watching is, else where the Media Hub row is. Hold OK > Hide this row in one-row
  mode hides both kinds. Edit Home rows still lists both.
- **A finished episode keeps its show** (Critical, Discord): `_continueRow` dropped any >= 95 % title; TV Shows' own row
  keeps them. Now a finished movie drops, a finished episode keeps its show unless `PlaybackService.episodeAfter` (the
  show page's queue from this run, no fetch) says it was the last; then the card says "Next: S1 E4" (code read from the
  queued episode's `S1E4 — ...` name) and OK opens the show page (no resume of the finished one). Unknown (another run,
  no queue) = the show stays under its name, like TV Shows. Media Hub (`ArchiveService.continueWatching`) already moved
  to the next unfinished episode after the last finished one and drops a show only when every known episode is done:
  no change there. test/home_continue_split_test.dart (+1; fails with the old skip).

## Home: Recent recordings (2026-12-12, Claude, `claude/home-recordings`)
Owner: "Also add an option in the Home settings to show recent recordings". `HomeRowKind.recordings` (id `recordings`,
never rename) after Recent channels, **off by default**: `HomeRows.parse` adds a missing `recordings` id hidden (other new
rows come in shown). Settings > Appearance > Home > **Recent recordings** = that row's show switch (saves `HomeRows`,
bumps `HomeRows.editedElsewhere` so an open Home reloads); Home's Edit Home rows and the walkthrough's Home rows page list
it too (`HomeRows.offered`). Only where VesperTV records (`HomeRows.recordingsHere` = `RecordingService.supported`,
Android): elsewhere the row is never offered nor shown (`visible` / `offered` leave it out), its saved choice is kept.
Row = `RecordingService.recentForHome`: recordings, not downloads, finished with something recorded (`playable`) or still
recording (a REC pill), newest first by start, 20 max; scheduled / waiting / missed / empty failures never; none = no
row. Cards: `_RecordingCardFace` (a game: both teams' logos + "vs", never the score; golf / racing: the event; a channel:
its logo + the programme). OK = `playRecording` (recordings_screen.dart, shared with the Recordings tab: a recording in
progress plays live from the recorder's tap, a finished one its file). Hold OK = Play first, then Delete recording (not
while recording; the menu entry is the confirm, as in the Recordings tab), then the row's usual entries. Home listens to
`RecordingService` and reloads only when the listed ids / states change (the recorder notifies every few seconds).
Tests: home_rows_test (+4, 6 expectations updated), home_recordings_row_test (8). Not checked on a box.

## Trakt / Simkl: paused movies in Continue Watching (2026-12-08, Claude, `claude/trakt-paused-movies`)
cillfog + Critical (Discord): a movie paused on the phone never reached the TV; Trakt's Continue watching had no movies
paused in VesperTV. Three parts:
- **Nothing saved was Trakt's minimum progress, not a bug**: cillfog's ~30 s tests stayed under it; 2+ minutes showed in
  Trakt's Continue Watching and the Media Hub row (`/scrobble/pause` works). Send log `TrackerScrobble: <tracker> <action>
  <ids> N % -> HTTP x`, `TrackerScrobble: stop skipped (no duration)`, `TraktPaused: movies N (M without IMDb), episodes K`.
- **A provider movie without a TMDB id** (`WatchTracker.startedChannel` -> `_lookedUpMovieTmdb`): with a tracker connected
  and the viewer's TMDB key, the single exact title / year match (`ArchiveDiscoveryService.tmdbIdFor`, as provider shows'
  pages), once per movie per run; never stamped on the movie.
- **Paused elsewhere -> Continue Watching here**: `TrackerSync.syncCatalog` (20 s after launch, on connecting an account)
  keeps the catalog movies the trackers hold as paused (provider TMDB id match, 0-95 %, the viewer can see them:
  `PlaylistManager.visibleVodByIds`), newest 20 (`pausedMoviesFor(viewer)`, `pausedMoviesChanged`). Home's playlists row
  (`_continueRow`, both Continue Watching modes) and the Movies tab's row (`TrackerSync.withPausedMovies`) put each before the
  first play here older than its pause: play times are kept from this build on (`vesper_played_at`, per viewer, device-only,
  300 newest; a play from before counts as newer). A play here wins; Remove from history hides one until a newer pause
  (`vesper_trakt_paused_hidden`, device-only). Computed once per pass, never in build. Not: episodes; a movie the provider
  sent no TMDB id for (the TV doesn't look catalog movies up). A profile switch runs that profile's pass
  (`TrackerSync.viewerChanged`, 3 s later, the 5-minute history cache reused).
Tests: trakt_movie_lookup_test (3), trakt_paused_continue_test (4).

## Search: typing, ranking, Sort and Year (2026-12-08, Claude, `claude/search-typing`)
Owner's work Fire Stick (1239, LOG-EV8DPH), cillfog (Discord suggestion "Add sorting / filtering to search", LOG-MCDWXJ) and
the owner ("newer" or by years).
- **Typing**: a keystroke only updates the field (`_query`); the results follow once typing has RESTED (`_shown`,
  `_applyQuery`; `TypingWait`: 1 s after the last remote press on VesperTV's keyboard, arrows included, 1.5 s after the
  last letter on another keyboard; one letter never searches, the search key does at once, emptying is instant: owner on
  1261, 350 ms after the last letter still ran between letters, see TypingPause below). Before, each key rebuilt the page (every live channel ranked, every row built: 425-517 ms on the stick,
  Fire OS's keyboard waiting on it) and asked the catalog 250 ms later (8 searches in 13 s, queueing). The catalog and the
  guide are asked one at a time per kind (`_askOneAtATime`): words typed meanwhile wait, the newest only is asked.
- **Ranking** (`CatalogDatabase._searchRows`): the candidates (row id + name key, off the search index alone, 5000 max) are
  ranked before the cut: the title itself (`searchTier` 0: provider tags 4K / UHD / FHD / HDR / SUB / VOST / MULTI / IMAX /
  3D / LATINO in front and a year at the end ignored), then starts with the words, then the words inside, the shorter name
  first; only the best 2 x limit rows are read, and among them a whole word beats one inside another (`TitleSearch.rank`).
  "War": "WAR", "4K: War (1983)", "War Games" first; "Swat": "S.W.A.T." first, "...takes watch" last. Two-letter language
  tags aren't stripped (the key has no spaces: "en" would cut "Entourage"). PC, 184k movies: 13-26 ms (was 8-12 unranked).
- **Sort / Year chips** on Movies, TV Shows and the Media Hub's two rows, after the Row / Grid switch (Wrap: they go under
  the name on a phone). Sort (`SearchSort`, services/search_sort.dart): Best match / Newest first / Oldest first (the year in
  the name, else the release date, then the added date; unknown last) / A to Z / Z to A, per viewer (`vesper_search_sorts`).
  Year: Expand catalog's menu (`catalog_year_filter.dart`: All years, decades, years with counts), kept for the app run; a
  kept year that keeps nothing of new results is left aside for them. Both apply to the matched set after the cut. Remote:
  Right from the switch = Sort, Right = Year, Left back; Down from either = the results. 3 strings x 8 ("A to Z" / "Z to A"
  reused). Not done: a playlist filter (cillfog's "not from my provider" titles came from sources merged into his
  Dispatcharr, one playlist) and an exact / contains / fuzzy switch (the ranking covers it).
- Also on this branch: one-time search index builds wait for the remote to rest 30 s (`UserActivity`); Android shows no
  programmes (at once) until the guide's title list exists, instead of the 6-7 s sieve.
Tests: search_lists_test (+4), catalog_search_test (+2), search_sort_test (4), programme_search_test (+2).

## Focus style Quiet + Graphite (2026-12-08, `claude/quiet-focus`)
Owner-approved ("less flashy"; some users want less glow). Settings > Appearance > Look > **Focus style**: Standard
(as before) / Quiet. Per viewer (`vesper_focus_style` via `_vk`, reloaded by `reloadPaletteForViewer`), AI settings key
`focus_style`. One shared Dart look for every platform.
- **One switch point:** `FocusLook` (lib/utils/focus_look.dart), a ThemeExtension put on every theme by
  `RefinedFinish.apply(base, refined, quiet:)` (root theme in main.dart, the TV home's theme, `tvThemeFor`, which caches
  per palette + finish + focus style). Quiet forces `RefinedFinish` off (no gloss / bevel / reflection) and gives the
  filled / outlined / text / icon buttons a quiet focus style. Widgets read `FocusLook.of(context)` and the helpers:
  `zoom` (cards at most 1.03), `duration` (focus animations at most 120 ms), `curve` (ease-out, no overshoot),
  `focusedText` (white instead of the accent), `card` (2 px off-white outline at 60 % + one static dark shadow),
  `row` (white tint ~13 % + outline), `selectedBar` (a painted 3 px accent bar at the start side: a rounded box
  can't take a one-sided border).
- **Widgets routed through it:** TvMenuTile (tint via ListTile's focusColor: a coloured box above a ListTile asserts),
  ModeButton, TvDialogOption, glass / roll-down menu rows (`GlassMenuSurface.rowDecoration`), MinimalGlassFocus,
  PosterCard, the TV home's `_SelectableRow` (tabs, live list) + `_GroupRow` (groups, live styles keep their rest frame),
  Timeline programme blocks, the player's options-row tiles, bar buttons and ring buttons.
- **Not yet routed (Standard look still in Quiet):** screen-specific focus visuals in series / movie title pages,
  Sports Trak cards, Search list tiles, Media Hub spotlight / rail, Home, Recordings, profile cards, Multiview.
- **Still in Quiet (`claude/quiet-pills`):** the decorations that loop never start their controller and keep their rest
  frame: Sports RedZone's breathing, Multiview's SWAP blink (Android + computers / Apple, stays lit), the cast bubbles'
  drift on title pages. The WATCHING / LIVE tags and the Sports hero / team glow have no looping animation in the code
  (nothing to stop). The Vesper orb's pulse is left: it only runs while Vesper thinks (status, not decoration).
- **Cost:** none added: a static shadow, no BackdropFilter, no repeating controllers; quiet decorations are consts.
- **Graphite** palette (`graphite`): hand-built scheme like Dark / Gold (`CyberpunkPalette.surface` = charcoal
  `#1D2024`, surface containers / outlines in soft greys), accent dusty blue `#9BB0CC` (contrast 7+ on its surface),
  secondary `#66778F`. In the registry, Settings' Theme color, the AI `theme` choices, 8 languages.
- Contrast checked in tests (focus_style_test): outline vs page 6.7:1 on Dark / Gold, 6.1:1 on Graphite; white text
  on the tint > 10:1. Not checked on a TV from 3 m yet.

## TV and On Demand tabs (2026-12-08, `claude/watch-tabs`)
Owner-approved; replaces the old tab list in both Main tabs styles (no setting). Main tabs: Home · Search · Multiview ·
Sports Trak · **TV** · **On Demand** · Media Hub · V-Musik · **More**. (A first version had one Watch tab holding TV too;
owner: "users prefer having TV separated to keep it easier and more natural. So TV its own button and On Demand for
movies and series".)
- **TV** is its own main slot / row (`_tabFocusNode('TV')`), no sub-pill, no hold menu.
- **On Demand** = the choices still shown (`AppPreferences.onDemandTabs`: Movies, TV Shows shown as **"Series"**, the
  opt-in Favourites tab). Ids never change; "Series" is only the On Demand label (`_onDemandLabel`, its own key
  `Series{tab}` with an empty placeholder: `tr('Series')` is one title's kind, singular in most languages). The rest
  of the app keeps "TV Shows". The pill label may take two lines in the slot's width (`TvPillItem.twoLines`).
- OK on On Demand = `onDemandOpens` (the per-viewer default `vesper_on_demand_default` = movies / series /
  favourites, else the first choice left); hold OK (HoldToActivate, long press on touch) = "Open by default" (glass
  menu). AI settings key `on_demand_default`. One choice left = On Demand is that tab (it takes the tab's focus node,
  no sub-pill / children, a hold is a press); none = no On Demand.
- **Top pill:** `TvTopPill.subItems` + `subAnchorId: 'ondemand'` = a smaller pill hung under On Demand, centred on it
  (`CompositedTransformFollower`, no extra layout pass; its room follows the text size, `subHeightFor`), in the same
  focus scope (`_col0Scope`, depth 0), shown while an On Demand choice is the tab on screen. Down from On Demand = the
  sub-pill's current choice; from any other slot (TV included) straight to the page. Down from the sub-pill = the
  page (`_leavePillDown`); Up from the page = the sub-pill (`_focusPill` / `_subPillNode`) on Movies / Series, the
  TV slot on TV; Up from the sub-pill = On Demand, Up on the main pill = nothing; Left / Right stop at each pill's
  ends. Back: page -> groups -> sub-pill (`_moveColumnFocus` target 0) -> On Demand (`_onSubPill`) -> exit as before;
  on TV: page -> groups -> TV slot. The choices use the tab nodes (`_tabFocusNode`), so every "focus the tab" path
  (recovery, `_restoreTvTab`, launch) lands on the current choice. Apple TV: Menu on the sub-pill goes back to On
  Demand (`_reportAppleTvRoot` leaves it out, `_appleTvFocusMoved`). The sub-pill's ~48 px makes On Demand pages sit
  lower than TV (different tabs); Movies <-> Series never shift.
- **Left column:** TV, then On Demand + its choices indented (always shown: calm), then Media Hub, V-Musik, a divider
  and a **More** row opening the pill's More menu (`_openPillMore`). Up / Down move through the rows, Right enters the
  page, Left / Back come back to the same row.
- **More** (`_pillMoreItems`): Recordings / Downloads (Apple TV: the server's, once a DVR / network folder is there),
  Settings, Update Content, Vesper AI, Sort groups (TV tab), Minimize / Windowed (computers), Exit.
- Not changed: portrait phones' bottom bar and ☰ menu, Home as a page (its pill gets the TV and On Demand slots, never
  the sub-pill), Sports Mode's rail (its own destination list), Startup › Open on.
- Tests: on_demand_tabs_test (23: both layouts, every arrow / Back path incl. TV's, OK / hold, one-choice, no On
  Demand, TV hidden, profile remount, pill_auto, Search / More closed again, Open on = Movies, per-viewer default),
  top_pill_text_scale_test + updated top pill / What's New / Favourites tab / Home pill / server Recordings /
  navigation tests.

## Main tabs round 2: On Demand opens and closes, Move, Move to More (2026-12-08, `claude/tabs-round2`)
Owner's feedback on 1243. (1) "there's no way to close that sub menu": On Demand's choices show only while the remote
is in them. Top pill: OK on On Demand opens its default (a section already on screen stays) and moves the remote INTO
the sub-pill (`TvTopPillController.openSub`, after the rebuild that gives the pill its sub-pill); Down on On Demand
opens it too; it closes as soon as the remote leaves it (Up = On Demand, Down = the page, a move along the main pill;
`_subOpen` / `_subEntered`). It is an `OverlayPortal` + `CompositedTransformFollower` over the page's top edge: no
reserved room, the page never moves (the 48 px On Demand vs TV difference is gone). Up from the page = the tab's slot
(`_landingNode`: On Demand's own, closed). Left column (owner's photo: "it isn't collapsible"): the choice rows are
folded by default; OK on On Demand unfolds them with the remote on the current one (`_unfoldOnDemandRows`,
`_onDemandRowsOpen` ValueNotifier so only that part rebuilds); they fold as soon as the remote leaves them (Up to On
Demand, Down past the last, Right into the page, another tab: `_watchOnDemandRows`, a FocusManager listener); Back on
one = On Demand. On Demand's row shows the open section under its name. The column has one row per tab plus More
(no spacer rows; one thin line before More). Every "focus the tab" path goes through `_landingNode` (folded / closed
choices and tabs in More are never asked for focus while not built); `_focusWhenBuilt` retries a few frames and the
focus recovery honours it (`_focusAsked`).
(2) "Hold - move - left right": hold OK on a main tab = a glass menu: **Move**, **Move to More**, On Demand's **Open
by default…**, **Reset tab order** (when not default). Move mode (`_movingTab` / `_movingOrder`): ‹ › on the slot
(▲ ▼ on the row; taps move it too), Left / Right (pill) or Up / Down (column) swap it with its shown neighbour (hidden
tabs keep their place), OK / Back end it and save. More stays last. **Move to More**: the tab becomes an entry in
More's menu right after Settings (Settings stays first); the remote lands on the tab beside it; hidden on the last two
tabs. In More, hold OK on such an entry (`RollDownMenuItem.holdValue`) = **Move to tabs** (back before More, the
remote on it). Recordings / Downloads starts in More. Settings, Update Content, Vesper AI, Sort groups, the window
rows and Exit never move. Saved per viewer: `vesper_tab_order` = `{"tabs": [...], "more": [...]}`
(`AppPreferences.tabOrder` / `moreTabs`, `parseTabLayout`: unknown ids out, missing ones appended to their default
list); AI settings key `tab_order` (a `parse`d setting). Home's own pill follows the order (no hold menu there); the
portrait phone bar and Sports Mode's rail are unchanged. Startup › Open on still works for a tab in More (the remote
lands on More).
Tests: on_demand_tabs_test (31), top_pill_text_scale_test (overlay), updated What's New / Favourites tab / browse /
navigation tests.

## The left tabs column back to 1.0.75's (2026-12-10, `claude/tabs-column-classic`)
Owner: "the users are mixed [up] between our new On Demand. Especially on the left tab layout. So can the left tab
layout be in its original form and without the More ... Keeping the top pill layout as it is", then "Keep the
reordering". Main tabs = column (`_buildTabsColumn`): every option its own row, no On Demand, no More: Home, Search,
Multiview, Sports Trak, | TV, Movies, TV Shows, the Favourites tab, Media Hub, V-Musik, Recordings / Downloads (Apple
TV: Recordings once a Tuliprox / Dispatcharr DVR or a network folder is there, `_serverRecordingsShown`), | Vesper,
Update Content, Settings, | Minimize / Windowed (computers), Exit. Sort groups stays above the groups
(`_withGroupSort`, column only, as before). Portrait phones keep Home / Search / Multiview only, as 1.0.75.
- Its own order, per viewer: `AppPreferences.columnTabIds` / `columnTabOrder`, key `vesper_tab_order_column`
  (unset = 1.0.75's order), apart from the pill's `tabOrder` (`vesper_tab_order`): Movies, TV Shows and the Favourites
  tab move one by one in the column, as one On Demand slot in the pill. Hold OK on a movable row (`_columnTabMenu`) =
  Move / Reset tab order (no Move to More, no Open by default). Move mode is the pill's (`_movingTab`,
  `_startTabMove` / `_moveTab` / `_endTabMove` save to the style in use, `_moveNode`). Hidden rows keep their place.
  The line between Sports Trak and TV only in the untouched order; the fixed rows' lines always.
- Focus: `_landingNode` = the tab's own row in the column (`_tabFocusNode(tab)`), so Back, Open on, returns from
  Home / Media Hub land on Movies / TV Shows / the Favourites tab themselves. The column's On Demand fold-out
  (`_onDemandRowsOpen`, `_destRow`, `_onDemandChoiceRows`) is gone; the pill's sub-pill is unchanged.
- AI apps: `tab_order` stays the pill's; new setting `column_tab_order` (a list of `columnTabIds`).
- Shared Dart: Apple TV and computers get the same column. Tests: on_demand_tabs_test (left column (classic) group:
  rows, Movies row, Move saved + restart + pill untouched, pill move leaves the column, hidden row, Open on),
  server_recordings_entry_test, top_pill_test, on_demand_return_focus_test; four tests back to their 1.0.75 form.

## Title links (vespertv://title, 2026-12-16)
Vesper Home (KC900/vesper-home#9) wants to open VesperTV on a movie / show from its Details screen. Proposed there by
the owner and accepted: `vespertv://title?type=movie|series&imdb=tt...&tmdb=...[&season=&episode=]`, ACTION_VIEW with
`setPackage("com.nox.nox_iptv")`. Android only (intent filter host `title`, `LauncherChannels.kt` TITLE_HOST, the same
pending-link path as `vespertv://play`: waits for the UI and a picked profile).
- `TitleLink.parse` (lib/services/title_link.dart): type movie / film / series / show / tv; imdb = `tt` + 5-10 digits;
  tmdb = a positive number; at least one id; season / episode only for a series (read, the show's page opens as is).
- `openTitleLink` (lib/screens/title_link_open.dart): no IMDb id + the viewer's TMDB key = TMDB external_ids. Then the
  Media Hub page when an add-on plays IMDb titles (`hubSourceFor`: stream-only first, then Trakt / list-only; never
  under Other; not on a kids profile or with Media Hub hidden); its Sources list the playlists' copies too. Else the
  playlist's movie / show with that TMDB id (`PlaylistManager.movieByTmdb` / `showByTmdb` over
  `CatalogDatabase.idsWithTmdb`, then launcherMovie / launcherShow's viewer checks: hidden, locked, adult). Else the
  top notice "Title not found for this link". Nothing plays by itself (`&play=1` was offered for later).
- Send log `Launcher: open title link (movie imdb tmdb)` and `TitleLink: ... -> Media Hub page | playlist movie page |
  not found` (no ids in the log). Test: test/title_link_test.dart.
- Not tried with Vesper Home itself or on a box; an IPTV title only matches when its catalog row has a TMDB id (the
  provider's own, or TMDB enrichment with the viewer's key).
- **Media Hub or the playlists (owner, 2026-12-18, `claude/vesper-home-ids`):** both sides are looked up at once
  (`_hubPage`: hubSourceFor + TMDB external_ids + `archive.meta`; `_playlistPage`: movieByTmdb / showByTmdb). Only one
  has it = that one. Both = Settings > Playback > Movies & TV Shows > **Titles opened from other apps** (Android, per
  viewer `vesper_title_link_opens`: `ask` default / `hub` / `playlists`, `TitleLinkOpens`; AI `settings` key
  `title_link_opens`): Ask = a small glass menu (`askTitleLinkSide`: Media Hub focused, then the playlist's name or
  "Your playlists"; Back / a tap outside = nothing opens). The page the viewer was on stays until a page opens
  (`openLauncherCard` hands title links over before its popUntil), so Back in the question and "not found" leave it.
  Send log `TitleLink: ... -> Media Hub page | playlist page [(both, setting)] | asked (both) | not found`, then
  `TitleLink: chose Media Hub | chose playlist | chose nothing (Back)`. Decision: `titleLinkPage` (test/title_link_test.dart).
- **Ids on the Watch Next cards (same branch; Vesper Home's dev: "include the TMDB or IMDb ID on your Watch Next cards
  and let me know where to read it"):** the card's intent URI (TvContract `COLUMN_INTENT_URI`), extra query parameters
  after `k` (and a live card's `v`) on `vespertv://launcher/open`, in the title link's words, each only when known:
  `type=movie|series`, `tmdb=` (positive number), `imdb=` (`tt` + digits); an episode / show card carries the SHOW's
  ids, an episode also `season=` / `episode=` (Media Hub's own numbers, an IPTV episode's from its "S2E4 — " name).
  Live channels and games: none. E.g. `vespertv://launcher/open?k=cw:…&type=movie&tmdb=603&imdb=tt0133093`,
  `vespertv://launcher/open?k=hub:…&type=series&tmdb=1399&imdb=tt0944947&season=2&episode=4`; the column holds it as
  `intent://launcher/open?k=…&type=…#Intent;scheme=vespertv;launchFlags=…;component=com.nox.nox_iptv/.MainActivity;end`,
  read with `Intent.parseUri(uri, Intent.URI_INTENT_SCHEME).data?.getQueryParameter("tmdb")` (alpha build: scheme
  `vespertv-alpha`). Sources: `LauncherCard.tmdb` / `imdb` (Media Hub
  `meta.imdb` + a `tmdb:` meta id = `LauncherChannels.hubIds`; IPTV movies `Channel.tmdbId`; IPTV shows
  `XtreamSeries.tmdbId` / `FollowedShow.tmdbId`; an IPTV episode card's show id from the catalog,
  `PlaylistManager.catalogTmdbIds` in `fillCatalogIds`, one lookup per send), checked by `realTmdb` / `realImdb`.
  `LauncherCard.linkIds` -> map field `link` -> `LauncherChannels.kt cardLink` (fixed order type, tmdb, imdb, season,
  episode). Dart's `launcher/open` handler reads only `k`. Existing cards update once: the payload changes (Dart's
  `_lastSent`) and the new intent URI differs (`hasAnyUpdatedValues`). XtreamSeries has no IMDb id, so IPTV show cards
  carry TMDB only. Apple TV's Top Shelf links are unchanged. Tests: test/launcher_channels_test.dart (title ids group).
  Not run on a box or with Vesper Home.

## Channel links (vespertv://play)

Discord "Deep Link to Play Live Channel From Remote Page" (fusioxn, 2026-12). `PlayLink`
(`lib/services/play_link.dart`; `ChannelLink` is already the model of linked channels).

- `vespertv://play?stream_id=123` (`Channel.streamId`, or `xt_live_123`), or `?channel=<name>`; `&playlist=<name>`
  (case-insensitive) narrows either. A name: as written first, then `TitleSearch.fold` equality (never a part of a
  name). Without `playlist`, the TV tab's playlist order, first hit. `stream_id` wins over `channel`.
- Looked up for the viewer in use among `visibleChannels(category: 'tv')` minus anything under a PIN lock (opened or
  not). Not found = TopNotice "Channel not found for this link". The alpha build's scheme is `vespertv-alpha`.
- Android: its own intent filter (host `play`, VIEW + BROWSABLE), taken by `LauncherChannels.kt` into the same
  pending link as the launcher cards; Dart `LauncherChannels.openPending` handles it on phones too (the rest of the
  launcher links stay TV only), waits for the viewer pick and for a due profile relock, then
  `openLauncherCard` (external player setting included). A pending link skips the startup resume.
- UI: hold OK on a live channel > **Channel link** (`widgets/channel_link_dialog.dart`): text + QR, Copy link off the
  TV. Android and computers.
- **Apple TV / iPhone: no link handling and no menu entry.** Computers register no `vespertv://` scheme.
- Not run on a device. Tests: play_link_test.

## Mix playlists in groups (2026-12-09, Claude, `claude/mix-group-playlists`)
Discord suggestion (Ruben2020), owner: build it. Settings > Appearance > Live TV > **Mix playlists in groups**
(per viewer `vesper_mix_group_playlists`, off; AI settings key `mix_group_playlists`): the TV tab's live
groups are one list across playlists instead of a run per playlist.
- Order: `vesper_mixed_group_order` (per viewer, synced, live-sync key, profile copy "visibility"),
  `<playlistId>::<title>` entries; `mixGroupsInOrder` (playlist_manager.dart) puts saved groups first, a group
  not in it right after the group before it in its own playlist (else before its playlist's first saved group,
  else at the end). Sync remaps the playlist id like the Favourites order (`_SyncPlaylistRemap` composite list).
  Renames follow (`PlaylistSession.carryLiveGroupState` / `carryRuleRenames` -> `StorageService.renameMixedGroup`).
  The playlists' own group orders are untouched: turning it off = exactly the old column.
- TV (`_orderLiveGroups`, `_liveColumnGroups`): Move Up / Down / Move to Top go through
  `PlaylistManager.moveMixedGroup` across playlists; Sort groups A-Z / Z-A sorts across every playlist
  (Provider order = the mixed order); starting a move while sorted saves the sorted order first. No playlist
  divider rows; each group shows its playlist name under it (`_GroupRow.detail`, 2+ playlists). Own groups,
  Favourites / History / Catch-up / Recently added stay above. Playlists ▾ jumps to the playlist's first group in
  the mixed list; per-tab Hide works as before. Colour… > Select more groups and the Sports Mode Live TV panel
  follow the same order. `liveViewSignature` part `mixGroups` (switch + order).
- Editor: Groups > **All playlists** (2+ playlists): every playlist's live groups in the mixed order with
  playlist tags, drag / arrows / Undo; Save order = `POST /api/groups/all` (`GET` lists), turns the switch on.
  Hide / rename stay per playlist (the page says to pick Live TV). Viewer check 409 as for every route.
- Vesper / AI apps `groups` move (`moveGroupsWhere`): across playlists in the mixed order when on.
- Movies / TV Shows: not done. The same store would extend cheaply (a `type` in the key name, `vodGroups` /
  `seriesGroups` through `mixGroupsInOrder`), but the browse rail's moves go through `_browseRailGroups` and
  `PlaylistSession.moveGroup(shown:)`, which need the same mixed branch.
- Tests: test/mix_group_playlists_test.dart (16).

## OLED black (2026-12-09, Claude, `claude/oled-black`)
Owner's TV photo: every tabs / groups row sat on a dark-blue rounded box with a shadow (Refined finish's unfocused glass).
Settings > Appearance > Look > **OLED black** (per viewer `vesper_oled_black`, off, synced, profile copy with the Look keys; AI key
`oled_black`). `OledBlack` (lib/utils/oled_black.dart) is an InheritedWidget set only by `TvHomeScreen.build`; under it
`SettingsGradientBackground` is plain black, `RefinedFinish.decorate` returns an unfocused non-artwork box unchanged (no
tint, bevel, shadow), `_SelectableRow` / `_GroupRow` drop the 4 % white wash, `PhonePillShell` (top pill, phone tab bar) is
black with its light edge (no gradient, sheen, shadow; frosted / V-Musik glass untouched). Focused rows keep fill + ring,
the selected row its marker, group colours / live styles draw. Settings pages, dialogs, Home page, Media Hub: unchanged
(no scope). The full-video guide's scrims (guide transparency) are the user's own and stay. test/oled_black_test.dart.

## Playlist Manager: tabs (2026-12-10, Claude, `claude/playlist-tabs`)
Owner + a Google TV Streamer user: the playlist pane was two columns, the right one (Content Overview, Full Catalog Sync,
DNS, WireGuard, User agent) far longer than the left, so scrolling left the left empty and "not intuitive". A playlist's page
(`_PlaylistDetailsPane`, playlist_manager_screen.dart) now keeps its header (name, Edit login, Delete) and has a row of tabs
(`GlassFilterChip`, the Expand catalog's chips) with one screenful each:
- **Overview**: Playlist enabled, Profiles (2+ profiles), In use now (Xtream with a known limit), content counts + Last
  updated / Added, Group Management, Hidden Channels. **Updates**: Update content every + Update automatically (Xtream login
  *and* M3U link, see dev-notes/closed-app-updates.md "M3U links"), Xtream: Live stream format: HLS; M3U without movies / shows:
  a line that those come with an Xtream login; a file playlist: no schedule, the "choose it again" note. **Connection**: DNS,
  WireGuard (where supported), User agent, Backup Servers (Xtream). **Login**: Login Details, the M3U URL or the File rows.
  The M3U **Updates** tab also shows the last refused scheduled update in one line (`playlist-update-refused`: a web page /
  empty list, or a much smaller list with "Update Content applies the new list anyway"; `PlaylistManager.m3uRefusalOf`).
  No tab is ever empty (the User agent is on every platform), so none is hidden.
- **Remote** (explicit, CLAUDE.md section 10): Right from the list / a tap on a row = `_PaneEntry.enter` (Playlist enabled on
  Overview, else the tab showing); Up from a column's first control = the tab; Left / Right move the tabs and show the one
  reached (the last stays); Down = the first control (`_firstControl`: highest, then leftmost focusable under the body;
  none = stays), brought into view (`revealOnScreenSoon`: the tab's body may be scrolled). Left elsewhere in the pane
  (`playlistPaneLeft`): the control on the left in the same band when there is one (Edit beside Delete, the left button of
  a row), else back to the list; never while typing in a gated text field (that Left is the cursor's). Two columns side by side (>= 640 px) cross
  with Right / Left to the other's first control; narrower stacks them and the tabs scroll sideways. A page is made again for
  another playlist, so it starts on Overview.
- Strings (8 x 8): Overview, Updates, Connection, Login, the no-movies line, the "link did not give a playlist" error and the
  two "Last update refused" lines.
- Tests: test/playlist_manager_screen_test.dart (group 'playlist tabs').

## VesperTV's own on-screen keyboard (2026-12-10)

Report: r/VesperTV (fracl11, Hisense U8QG Google TV, 1.0.75): OK on Add Playlist's Name raised Gboard TV, "nothing moves
on keyboard", every other keyboard the same; Android sent the D-pad to the app instead of the IME (a known Flutter-on-some-TVs
issue, flutter#154924). Not reproducible on the Android TV emulator. Owner-approved design; nothing changes when it's off.

- **Setting:** Settings > Advanced > Device fixes > **On-screen keyboard**: TV keyboard (default) / VesperTV's keyboard
  (Android TV boxes, Fire TV too, chosen by hand). `AppConstants.keyTvKeyboard` = `vesper_tv_keyboard`, device-only
  (`_transferSkipPrefixes`: never transferred, synced or backed up). `AppPreferences.tvKeyboard`.
- **How it types** (`lib/widgets/vesper_keyboard.dart`, `VesperKeyboard`): a Flutter `TextInputControl`. The gate sets it
  with `TextInput.setInputControl` *before* turning read-only off, so the field's input connection tells Android
  `TextInputType.none` (no system keyboard) while the field is a normal editable one (its cursor shows). Keys go through
  `TextInput.updateEditingValue` -> `EditableTextState.updateEditingValue`, the same path as an IME: formatters, max length,
  `onChanged`, obscured text. Done = `TextInputClient.performAction(config.inputAction)` (onSubmitted / onEditingComplete /
  next focus), then the keyboard closes after the frame (the action's own focus change lands first; ending typing before it
  left an unfocus with nothing focused). The connection closing (`hide`) removes the panel and restores the platform control.
- **Remote:** the field keeps Flutter's focus; an early key handler (`FocusManager.addEarlyKeyEventHandler`) takes arrows
  (explicit grid: Left / Right along the row, Up / Down = the nearest key by its middle; at an edge a new press wraps to the
  row's other end / the bottom or top row, a held arrow's repeats stop at the edge: owner, 2026-12-10), OK (type; repeats:
  Backspace / cursor keys repeat, a letter just typed becomes its capital once) and **Back** (closes only the keyboard;
  `HeldKeySwallow.restOfPress` keeps its repeats / release from the page). **Android 16 (target SDK 36 = predictive back)
  sends popRoute for the remote's Back even when the app took the key** (emulator, 2026-12-10: Settings went back to its
  categories on the press that closed the keyboard; popRoute came 10 ms after the key-down), and every PopScope on the page
  then runs. So the panel is a route of its own (`_KeyboardRoute`, PopupRoute, `requestFocus: false`, no barrier colour, no
  animation): popRoute pops it, never the page; after a Back key it stays 700 ms to catch that popRoute. The page below isn't
  "current" meanwhile: `TvTextFieldGate._canRecover` accepts it (`VesperKeyboard.guards`). The press that opened it types nothing (`_openingKeys`). An
  Enter / numpadEnter within 2 s of a close doesn't reopen it (Fire OS sends one when its keyboard closes).
- **Panel:** bottom centre, ~55 % of the screen's width (460-620, x1.15 on Large interface size; 528 x 241 at 960 x 540:
  the first one was 960 wide and the owner's Homatics 1260 said "takes up the whole screen"), keys 31 high, letters 16; its own line shows the field's text + cursor (dots for a password), so what it covers
  doesn't matter. Letters page: digits, qwerty, Backspace, Shift (once / caps lock / off), `. @`, bottom row ?123 / .com /
  http:// / https:// / space / ← / → / Done (labelled Next / Search / Go / Send / Done from the field's action). Symbols page:
  `@ . - _ / : ? = & %`, `# ! + * $ , ; ( )`, `~ ' " [ ] { } < > |`. Latin only.
- **Voice typing (2026-12-14, a Fire Stick user via Evilmaggot: the remote's voice button searched Amazon):** where
  `VoiceInput.available` (Android's speech recognizer: Google TV / Android TV with Google's app) the bottom row gets a
  microphone key before space (`_Kind.voice`, `_letterRowsVoice` / `_symbolRowsVoice`; not for a password). OK on it =
  `VoiceInput.listen` (the same bridge as Vesper AI, `VoiceBridge.kt`; RECORD_AUDIO asked the first time), the key turns
  red, "Listening..." in the hint line, partial words greyed in the typed line at the cursor; the final words are typed at
  the cursor (a space first after a word); OK on it again = stop (the words come), Back closes the keyboard and cancels.
  Errors in the hint line with Vesper AI's own strings. **Fire TV: not possible** (Amazon's docs: Fire TV doesn't support
  Android's speech recognizer; the remote's microphone is Alexa's, apps never get it): no key; the setting's subtitle says
  to keep the TV keyboard for the remote's microphone (Amazon's keyboard types what's said). Apple TV: no recognizer on
  tvOS. The offer names the microphone key where the box can listen. Send log `TextGate: VesperTV keyboard listening`,
  `TextGate: voice typing: <code>`. Tests: vesper_keyboard_test "voice typing" (8, mocked `vespertv/voice` channels). Not
  run against a real recognizer / remote microphone (does the remote's microphone open for an app's recognizer on Google
  TV? Vesper AI's listening says yes).
- **Skippy on the Homatics (1260):** the panel is drawn by Flutter in the page's frames (Gboard is its own window), so a
  page rebuilding on every letter froze it: presses queued and the highlight jumped. Settings search rebuilt every
  category's rows + all results per change, cursor-only included (1.36 s for the first letter on the box). Now
  `TypingPause` (lib/utils/typing_pause.dart): results follow the text once typing has rested (1261: 220 ms was still
  shorter than the way to the next letter; now `TypingWait`: 1 s after the last remote press on VesperTV's keyboard, arrows
  included (`VesperKeyboard.presses`), 1.5 s after the last letter on another keyboard), empty at once (also down to one
  letter: `minLetters` 2, the search key `now()` shows any length), never for the cursor alone; Settings search shows 20 results + "N more settings match: keep typing" (search key = results at once).
  PC widget benchmark (test/settings_search_typing_cost_test.dart): one letter's frame 213-335 ms -> 6-15 ms. Same pause on
  Multiview's channel search and Channel linking / EPG channel matching (each filtered every channel per letter).
- **The offer** (`TvTextFieldGate._noteStuckKey`): setting off, typing with the TV keyboard, an arrow or OK reaching the
  field while the keyboard is up (an inset says so; else `keyboardShown`, null = nothing) twice within 10 s in one typing
  session = "The TV's keyboard isn't taking the remote." [Use VesperTV's keyboard] [Keep the TV keyboard]. Use = the setting
  on + ours opens on that field. Never on Fire OS / Apple TV. **Since 2026-12-14 (Evilmaggot, onn 4K Pro: it opened during a
  stuck Left with Gboard still up, remote dead, box unplugged; bugs-and-fixes):** only separate presses count (no repeats,
  nothing within `burstGap` 300 ms of the same key's release, nothing in `openingGrace` 1.5 s after OK); the offer waits
  `offerQuiet` 800 ms without a key and is dropped when one repeats; it ends typing, waits a frame, hides the keyboard again
  until it's gone (no inset, `keyboardShown` not true; else no offer); swallows every key still down; Back closes it, it
  closes itself after `offerTimeout` 30 s; any answer but Use and any keyboard picked in Settings is kept on the device
  (`vesper_tv_keyboard_asked`, `AppPreferences.tvKeyboardAsked`, device-only). Send log:
  `TextGate: TV keyboard not taking the remote (N keys reached the app while it was up)`, `TextGate: offered VesperTV's
  keyboard: used|kept`, `TextGate: VesperTV keyboard opened` / `closed: Back`.
- Tests: test/vesper_keyboard_test.dart (keys, formatters, password, holds, Back key / held Back / popRoute / root page,
  arrows after Back, Next, Enter after close, the offer), test/vesper_keyboard_screens_test.dart (Add Playlist, Settings
  search, a dialog field).
- **Apple TV (2026-12-11, owner: "Could vesper keyboard work with TvOS? I find the apple keyboard to be so bad"):** the
  same setting shows on Apple TV (default Apple's; its help says what's lost: dictation, typing from the iPhone's keyboard
  notification). There NO input connection opens at all: flutter-tvos opens tvOS's full-screen keyboard from a proxy text
  field whenever a connection does, and whether it honours `TextInputType.none` is unknown (engine source not public). So
  the gate keeps the field read-only (`_ownDirect`) and `VesperKeyboard.open(field: EditableTextState)` types into it
  directly: `userUpdateTextEditingValue(v, SelectionChangedCause.keyboard)` (formatters, max length, `onChanged` all run
  on a read-only field) and `performAction` for Done / Search / Next; no `setInputControl` / `restorePlatformInputControl`,
  no `TextInput.hide` from `_stopTyping`. The press that opened it reaches the keyboard's early handler in the same
  dispatch and the field is already there to type into (on Android `_client` isn't attached yet): `_justOpened` (until a
  microtask) swallows it. While it's up none of the `_fullScreenKeyboard` workarounds apply: `isEditing` is true (Add
  Playlist's / the Multiview picker's field-to-field handlers leave its arrows alone), the PopScope doesn't let the page go
  (Menu = popRoute pops the keyboard's route first), the app going to the background ends typing. **Touch surface:** the
  engine sends a swipe as a run of separate arrow presses (stock 80-110 ms apart), each a KeyDown, which would wrap round
  at every edge: on Apple TV (`debugSwipeArrows`) a press within `swipeGap` 250 ms of the last one in the same direction
  is the same swipe and stops at the edge; a new swipe / click wraps. Click-slides after OK are already dropped by
  `AppleTvRemote.clickSlide`. Held OK repeats come from `HeldOkRepeat` (500 ms, then 50 ms: Backspace repeats, a letter
  becomes its capital once). Play/Pause isn't the keyboard's (ignored, as on Android). Panel: 30 above the bottom on the
  960x540 canvas (tvOS's 60 pt bottom safe area; `TvCanvas` reports no padding). Tests:
  test/vesper_keyboard_apple_tv_test.dart (10: no text input at all, read-only, typing, formatters / number-only,
  password, Search action, Menu / Back close only it, swipes), vesper_keyboard_screens_test runs its 3 screens on Apple
  TV too. Not run on an Apple TV (CI build not run yet either).

## History as a group (2026-12-10)
Owner: users want History "in the guide as a normal group". The TV tab's History row (sentinel `_historyColorKey`
= `'__history__'`, also its colour key) now opens in the list / Timeline guide like Favourites: up to 30 live
channels from `PlaybackService.recentLiveChannels` (newest first; playlists off for the viewer and PIN-locked
groups left out, as before). `_historySnapshot` freezes the list while the group shows (a channel played from it
would otherwise jump to the top under the remote) and is read again when History opens next. Hold OK on a channel
there: Remove from History (`removeFromHistory`); hold OK on the row: Colour… / Delete watched history… as
before. The old popup of 10 names (`_showHistoryPopup`) is gone. Settings > Appearance > Live TV > History group
hides it; hidden while open = the usual fallback group. Tests: test/history_group_test.dart (5).

## Stop live TV / V-Musik when you leave (2026-12-11, `claude/leave-stops-playback`)
Reddit (Flimsy_Program_8551): "when I am on the main sports hub or home page the live tv or vmusic is constantly
playing...anyway to stop as soon as I go back from that livetv or music page". Owner: "Add both but I think the remote
play/pause stops a live channel. Not the musik tho".
- **Settings > Playback > Live TV > Keep playing on Home and Sports Trak** (`AppPreferences.keepLiveOnPages`, per
  viewer `vesper_keep_live_on_pages`, on; AI key `keep_live_on_pages`). Off: Home (also with its mini player, which
  then starts empty: `_homeKeepsLive`) and Sports Trak (`_openSports`; not Sports Mode, which is the root) park the
  channel like Media Hub (`_parkLiveChannel(resumeOnReturn: true)`), and the guide plays it again on return
  (`_resumeParkedLive` / `_resumeParkedDesktop`). A launch that opens on Home / Sports Trak with the Startup resume
  in the guide waits for the guide instead of playing behind them (main.dart `waitForGuide` ->
  `TvHomeScreen.resumeWhenBack`, Send log `Resume: when the guide shows`; kept for that viewer only and at most 1 h:
  `takeLaunchParked`, a profile switch never plays another viewer's channel). Sports Trak opened without the tabs (a
  game card on Home, a launcher row) parks too (`SportsScreen.initState` -> `TvHomeScreen.parkLiveForPage`), and
  any page closing onto the TV tab plays a parked channel again (`didPopNext`). On by default: owner, 2026-10-20
  (Sports Trak keeps the channel). Settings and Search still keep it.
- **V-Musik settings > Playback > Listening > Keep playing after leaving V-Musik** (`MusicPlayer.keepAfterLeaving`, in
  the profile's music settings JSON only when off). Off: `MusicScreen` watches its route's `popped` (never the Music
  only root) and `MusicPlayer.leftMusic` pauses.
- **The remote's Play/Pause pauses V-Musik anywhere** (`services/music/music_remote_keys.dart`, `MusicRemoteKeys`: an
  early key handler installed in main.dart): Play/Pause, Pause or Stop while music plays = pause, the press's repeats
  and release taken too; paused music = the key goes to the page as before (Home: plays the card / stops its mini
  player; Sports Trak: preview). Music never plays under a video, so players keep their keys. A learned button with
  play_pause / stop goes through `pauseIfPlaying` (`RemoteButtonActions.run`) and `MusicRemoteKeys` leaves keys
  `RemoteButtons.owns` alone: Flutter calls EVERY early handler (handled by one doesn't stop the others), so both
  acting gave pause + the page's Play/Pause on release. A new press clears a release that never came. Remote
  assistance (Help someone) suspends it (`MusicRemoteKeys.suspended`). Send log `MusicKeys: ... pauses the music`.
  Apple TV unchecked: if tvOS also hands the Siri Remote's Play/Pause to MPRemoteCommandCenter (AppDelegate's
  togglePlayPause), the music could pause then play again: check `MusicKeys:` in a Game Room log.
- remote.html: Home mini player row + 2 rows; guide.json rebuilt. 4 strings x 8. Tests: test/leave_stops_playback_test.dart
  (17), vesper_settings_tool_test (+1 key). Reviewed by The Spartan (learned button, launch channel per viewer,
  lost release, Sports Trak entry points: fixed). Shared Dart: Apple TV / iPhone / computers get the same (the launch path on
  media_kit through `_resumeParkedDesktop`). Not run on a box.

## Movies / TV Shows: History group, Remove from watch history, All as a catalog (2026-12-11, Claude, `claude/browse-history`)

Owner: "Currently our MOVIE and tv show (IPTV) Watch history only shows up when we press the ALL group. And a hold OK
on a title doesn't offer remove from watch history ... Also All doesn't have an expand catalog".

- **History group** (`_showHistory`, under Favourites in the Movies / TV Shows groups column): one row of the tab's
  watched titles, newest first (`services/browse_history.dart`: `loadBrowseHistory` over
  `PlaybackService.recentlyPlayed`, which already drops PIN-locked titles). Kind = `xt_vod_` / `xt_ep_` (or a
  series id), M3U entries by `M3uParser.entryCategory`. Kept: playlist shown for the viewer
  (`isPlaylistEnabled`), movie group not hidden / locked / allowed on a kids profile (`canSeeMovie`); a show is one
  card (its newest episode) checked by its own category read from the catalog database
  (`PlaylistManager.seriesByIds` + `canSeeShow`: an episode only knows its show's name); a show missing there is kept
  except on a kids profile. Media Hub plays have their own playlist id and stay out. Read when History opens and kept
  while it shows (like the TV tab's `_historySnapshot`). OK: movie page / show page / an M3U episode plays.
- **History size:** the history kept 30 entries in all, so an evening of zapping pushed the films out. Now 30 live
  channels + 100 movies / episodes (`PlaybackService.keepRecentlyPlayed`).
- **Remove from watch history** (`TitleHoldAction.removeFromHistory`, first in `showTitleHoldMenu`) on History's cards
  and on All's Continue Watching cards: `PlaybackService.removeFromHistory`, as Home's card does (an episode takes its
  whole show; a movie paused on Trakt / Simkl is hidden from Continue Watching). **Resume points are kept** (Home's
  choice): the title leaves History and Continue Watching, playing it again carries on. Hold OK on the History row:
  Delete watched history… for that tab (`removeTitlesFromHistory`, positions kept too; Settings' clear still drops
  them). No Colour… on the browse rows (the browse groups have no colours).
- **Switch:** Settings > Appearance > Movies & TV Shows > History in Movies and TV Shows (per viewer
  `vesper_hide_browse_history`, shown by default; AI key `hide_browse_history`). Its own switch, not the TV tab's
  History group one: one viewer may want channel history and not movie history.
- **All: Expand catalog** (hold OK on All; OK too with Open groups as expanded catalog): `GroupCatalogScreen.all`, every
  title of the groups the tab shows (`vodGroups` / `seriesGroups` not hidden, minus playlists hidden on the tab), with
  Sort + Year. Paged from the catalog database, never all titles in memory: the groups go into a temp table
  (`setAllCatalogGroups`: hundreds of groups are past SQLite's parameter limit on older Androids), the titles' row ids
  are sorted once into a TEMP table (`pos` follows the sort) and read back 50,000 at a time as `group_concat` strings,
  each parsed in `compute` (`allCatalogKeys`, an `Int32List`, ~1 MB for 250k; one row of 250k ids came close to
  Android's 2 MB CursorWindow; no window functions, Android 7-10's SQLite is older than 3.25; one read at a time), pages of
  60 are read by row id (`vodByKeys` / `seriesByKeys`, 24 pages kept, a loading card holds a title's place and the
  remote's focus). Year: the year index (`allCatalogYears`: row id -> year of the name / provider / TMDB date, 5,000
  rows a read, names checked in `compute`) is read the first time the Year menu opens (or a kept choice needs it), then
  the keys are filtered in Dart. TMDB sort = the release dates already known (no lookups for a whole catalog). Gone
  series (`GoneSeries`) are not filtered in All. Send log: `AllCatalog: vod N titles, sort X, keys in N ms`,
  `AllCatalog: years of N titles in N ms`, `BrowseHistory: Movies N title(s)`.
- Tests: test/browse_history_test.dart, test/all_catalog_test.dart.

## Home: a V-Musik button beside the Settings gear (2026-12-11, `claude/home-music-shortcut`)

Owner: "Home should have a VMusik shortcut ... beside the setting shortcut to the left". Home's profiles row has a second slim tab (profile index -2, `_musicNode`, `Icons.graphic_eq`, tooltip "V-Musik", a brand) left of the Settings gear's (-1); both open into a round button on Left / hover. Left walks profile -> gear -> V-Musik -> out of Home, Right walks back. OK = `openMusic` over Home (`_parkMini` first: a channel in the mini player stops and waits behind the resume pill, as for a movie; a song starting stops a live channel by itself, `MusicPlayer.stopVideo`); Back lands on the button. Only with the gear and `!AppPreferences.musicTabHidden` (hidden, a kids profile, Apple with no V-Musik server): else the gear alone as before. Phones unchanged (their pill has V-Musik). Tests: test/home_settings_gear_test.dart (3).
- Box 1265 (owner's Homatics): All's first page crashed the app: the page's keys (an `Int32List` view) went to sqflite as arguments, which Android's sqflite casts to a List (`int[] cannot be cast to java.util.List`). `CatalogDatabase.sqlKeyArgs` copies them into a plain list; rule in CLAUDE.md §10. Keys for 131,385 titles (TMDB sort) took 3.8 s there.
## The phone's tab bar = the TV pill, On Demand with a sub-pill (2026-12-11, `claude/phone-pill-ondemand`)

Owner (iPhone photo): "Clean up the phone pill. We could have the same thing as TV pill. on demand with the two options as sub menus", then "Favorites should be in that same sub menu like the TV". A portrait phone's bottom pill (`_buildPhoneTabBar`) is `_shownTabs()` (the TV pill's own list: `prefs.tabOrder`, hidden ones left out) minus Search / Multiview (the header icon, the ☰ menu): Home, Sports Trak, TV, On Demand, Media Hub, V-Musik by default; tabs moved to More (`prefs.moreTabs`) are entries of the ☰ menu (`tab:<id>`). One opener, `_openPhoneDest`. On Demand = `_onDemandTarget` (the default choice, or the one on screen, shared with the TV's `_openOnDemand`). With 2+ choices (`prefs.onDemandTabs`: Movies, Series, the Favourites tab) a `PhonePillSubBar` (phone_pill_bar.dart: the tab pill's glass and slots, centred) floats above the bar in the same Column, so the page (or the frosted `PhonePillInset`) clears both; one choice = no sub-pill. No Favourites slot of its own.

**It shows only after a tap on On Demand** (owner on 1267: "the sub menu pill should disappear when a selection has been made. Clicking on demand again will reopen it"): `_phoneSubOpen`. On Demand from another tab = the default choice + the sub-pill open; on an On Demand tab it toggles the sub-pill and stays on the current choice (`_openPhoneOnDemand`). A pick switches the tab and closes it (the tab already on screen included); any other bar slot, a tab change and the first drag of the page (`ScrollStartNotification` with `dragDetails`) close it too. The bottom inset / frosted `PhonePillInset` follows it (the bar alone when hidden). Tests: test/phone_pill_ondemand_test.dart (10), tv_favourites_tab_test.dart (the phone case).
## The resume reminder: smaller, and where it sits (2026-12-11, `claude/resume-pill-place`)

Owner (a TV photo of the pill over the guide): "can we make it smaller and add the option to move it. Middle bottom. Bottom right". `ResumePill` (live_resume_hint.dart, shared by `LiveResumeHint` and the computers' `DesktopLiveResumeHint`) is about 70 % of the first one (padding 10x5, radius 16, border 1, dot 7, name 11, hint 9.5 with an 11 arrow, 240 wide at most). Settings > Advanced > Info and tips > Reminder position, only while the reminder is on (`resume_pill_place`, device key `vesper_resume_pill_place`, `LiveResumeHint.pillPlace`, moves at once): Bottom middle (default) / Bottom right / Bottom left, 24 px from the edge inside the SafeArea (`resumePillPositioned`); a portrait phone keeps its 104 px bottom clearance. Taps and hold-Right unchanged. 3 strings x 8 (Bottom left / right reused). Tests: test/live_resume_pill_test.dart (10).

### Recent recordings on Apple TV / iPhone (2026-12-12, `claude/apple-parity-1`)

Owner: "record from my Homatic and watch on Apple box". Apple records nothing, so the row lists the network folder:
`RecordingService.homeFromNetwork` (not Android, `networkBrowseOnly`) and `HomeRows.recordingsHere` = Android, or that
with a folder saved (`networkFolderSet`): no folder = never shown nor offered. `networkRecentForHome` lists the share at
most every 2 minutes (a share that doesn't answer keeps the last list), `recentNetworkForHome` keeps files whose details
say `kind` channel / game (downloads and hand-put files left out), newest first by the details' `date`, 20 at most;
`networkCardEntry` draws them as a channel card (logo + programme: the details carry no teams). OK / hold > Play =
`playDownloadChannel(f.toChannel())`, the Recordings tab's path; no Delete. Settings help says "network folder" there.
Tuliprox server recordings are not in it (they need the Recordings page's per-playlist server lookup). Computers: not
offered (they download but don't record). Tests: home_recordings_row_test.dart group "Apple TV / iPhone" (4). Only
run in tests: not on an Apple TV / iPhone with a real share.
## Posters: size and shape (2026-12-12, Claude, `claude/poster-look`)

Owner (photo of a launcher's card settings): "customize their poster sizes and shape. They can quick toggle vertical or 16:9 as right now and a make it your own setting where they can do more", then "a card display to the left where users can see the actual changes before applying it". Settings > Appearance > Look > **Posters** (Vertical / Wide (16:9): the old Wide cards switch, now per profile; the device value was copied once to every existing profile, `_migrateViewerWideCards`, flag `vesper_wide_cards_migrated`) and **Make it your own…** (`screens/settings/poster_look_screen.dart`): a flat preview at true size on the left (a row title + 2 rows of real `PosterCard`s with the viewer's own titles from `allCachedVod` / `allCachedSeries`, placeholders otherwise; the first card drawn focused through `PosterCard.showFocused`; computers 1.26x like the TV home), controls on the right (stepped rows: Left / Right one step, Up / Down always leave; tap / drag), Reset to default, Apply last. Steps only change a draft (`ValueNotifier`, the preview and controls rebuild); Apply saves; Back with a draft asks Apply / Discard (glass menu, Apply focused; `SettingsScaffold.onBack` = `maybePop` so the app bar arrow asks too). `PosterLook` (`utils/poster_look.dart`, per viewer key `vesper_poster_look`, JSON of step indexes): size 70-150 % (10 % steps), Card width and Card height -30..+30 % in 5 % steps on top of the size (the poster box only: the title row follows the size; wide cards are 16:9 at the size x the width factor, the height factor makes them taller), corners 0 / 4 / 7 / 10 / 14 / 18 / 24 px, spacing 4 / 8 / 12 / 16 / 22 / 28 / 36 px, Show titles; defaults = the old card (100 %, 10 px, 12 px, titles). **No cap on a TV or computer (owner, round 2: "make it go to 150%" on the 960 x 540 box): the screens make room.** `PosterLook.fitBanner`: a banner gives up only what the cards grew past the standard look, and only what the rows lack, so the standard look keeps today's banner exactly on every screen (even where the first row already peeked under it). The Media Hub's hero (`_heroHeightFor`), the collection pages' hero (hub_folder_screen) and the TV home's browse banner (`_BrowseHero.heightIn`) get shorter so a focused row shows whole (the Media Hub / collections: slim hero, 88 px minimum; the TV home banner: none under 72 px); Home's hero too (`_heroHeightIn`, slim = no description, cut at the top, none under 72 px). Measured in widget tests at 150 % + height 30 % (the worst): 960 x 540 Media Hub card 216-535 (hero ~109 px, slim), 1280 x 720 Media Hub 308-627; TV home Movies with a computer's 1.26x on top (worse than a box): 960 x 540 card 112-464 (vertical) / 112-499 (wide), banner gone, 1280 x 720 334-685 / 298-685; Home 960 x 540 176-516, 1280 x 720 345-685. Only a phone (shortest side under 500) caps: 120 % and no taller cards (on its side it's ~390 high: the rows can't hold a 279 px card under anything); the page's size control stops there. `PosterCard.width` / `posterHeight` / `titleHeight` / `height` / `wideCardWidth` / `wideStyle*` / `sourceHeight` / `gap` / `extraGap` are getters over `PosterLook.current` now (no listener per card); every layout sum that had "+ 12" for the card padding uses `PosterCard.gap`, grids and row stacks add `extraGap` between rows. Screens rebuild through `AppPreferences.posterLook` (`context.select` / their existing watch). Where it applies: TV home Movies / TV Shows / Favourites rows (`_browse*`, `_categoryRowBottomPadding`), Expand catalog (`group_catalog_screen`, columns follow), Home rows (own sizes 100 x 150 / 176 x 99 x scale, gap 14 + extraGap, corners, titles + subtitle hidden; each row keeps its own shape), Search grids and rows, Media Hub rows (`_cardExtent`, `_wideExtent`, `_cardRowHeight`; the focused card's widening keeps working at the new size), Expand collection / catalog (`archive_catalog_screen`), collection pages (`hub_folder_screen`), collection tiles (corners, gap, titles), Watch list, title pages' Explore more rows + credits grid (`archive_discovery_panel`). Not: live channel lists, episode rows' own sizes. Vesper AI `settings`: `wide_cards` (now "Wide (16:9)"), `poster_size` (70-150), `poster_width` / `poster_height` (-30..30), `poster_corners` (0-24), `poster_spacing` (4-36): nearest step; `poster_titles`. Profile copy (Home & look) copies both keys. 21 strings x 8. Tests: poster_look_test (14: defaults, each setting, width / height shape the poster not the title, the phone cap, storage, per profile, migration), poster_look_remote_test (8: Media Hub Right x20 + Down / Up at 70 % and at 150 % + height 30 % on 960 x 540 and 1280 x 720, Expand catalog columns 70 / 100 / 150 % / width -30 % = 16 / 12 / 9 / 16 at 1280 wide, the page's draft / Apply / Back + Discard / Reset), poster_look_tv_rows_test (8: TV home Movies, vertical + wide, both screens, big and standard look), poster_look_home_test (6: big look + standard look with the mini player on / off, Home's hero 183.6 at 960 x 540 / 244.8 at 1280 x 720), poster_look_defaults_layout_test (7: fitBanner keeps the usual banner for any screen at the standard look; Media Hub hero 200 with What's New on / off and the collection page hero 200, both screens). poster_look_tv_rows_test also runs the standard look: the Movies banner is today's (computer: 238 at 960 x 540, 248.4 at 1280 x 720 incl. its 18 px gap; a box's 210 is the same rule).

## Stream sources: Also on (2026-12-12, `claude/same-show-sources`)

Owner, with a user's screenshot of another app's source sheet ("Forensic Files" on "US| 24/7 CRIME", "US| TUBI",
"US| PRIME"): "add a second tab to our right drawer where our sources sit and show matching programs sources".
- `showLiveSourceDrawer(sameShow:, onSameShow:)` (live_source_drawer.dart): tabs **Sources** (unchanged, first) and
  **Also on** (`live-source-tabs`; first named Same show, owner on 1283: "I think Same show should be called Also On").
  Right on Sources = Also on, Left there = Sources, Left on Sources closes as before;
  taps on touch. The list is asked once, when the tab first opens (`_sameAsked`), spinner meanwhile. OK on a row closes
  the drawer (answer null) and calls `onSameShow`: Android `PlayerScreen` = `_playback.play(c)`, `DesktopPlayerScreen`
  (Apple TV / iPhone / computers) = `_switchTo(c)`: a normal zap (history, the channel's own Sources). 60 rows
  (`SameShow.max`), then **Load more ({n} more)** adds 60. Multiview's drawers get no tab (no `sameShow`).
- `SameShow.find` (services/same_show.dart):
  - A game Sports Trak knows on the channel (`PlayingGame.check` / `on`, Sports Trak on): the game's sources as This
    game has them.
  - Else the programme on now (`getCurrentProgram`) -> `sameShowParts`: `isFillerProgrammeTitle` out, then
    `ProgrammeArt.lookupTitle` (drops New / Live / (New) tags; generic titles like Paid Programming, News, Movie and
    games -> null), then the episode taken off: `S2 E4` / `S02E04` / `Season 2 Episode 4` / `Episode 4` / `Ep 4`, else
    " - Episode title" (a spaced dash: "Spider-Man" keeps its own), folded (`TitleSearch.fold`). Same key = same show;
    the same episode on both = Same episode.
  - The airings: `EpgService.searchProgrammes(key, ahead: 1 min, maxTitles 60, limit 3000)` (the title list / sieve,
    as Search), kept when on now and the same key; mapped to `visibleChannels('tv')` by `normalizeEpgId(epgId)` like
    Search's Programmes row, so hidden channels / groups, PIN-locked groups, a kids profile's allowlist and playlists
    off for the viewer are already out. The index (guide id -> channels) is made once per channel list (an Expando on
    the cached list), in slices of 4000 with a frame between (60k channels on the UI isolate never hold the remote;
    copying them to an isolate costs more).
  - Out: the channel itself, its copies (`channelCopyKey`: they are its Sources) and channels on the same guide feed;
    one row per channel (`channelCopyKey`). Order: Same episode first, then A-Z.
  - Row: logo, name, 4K tag (`Real4kChannels`), Same episode, "{minutes} min left", playlist (2+), quality
    (`measuredOf().label`, else the name's).
- Send log: `SameShow: "<key>" N airings, M channels in X ms`.
- 5 strings x 8. remote.html row (Live tab) + guide.json.
- Tests: test/same_show_test.dart (11): the title rule (tags, episodes, fillers, generic, games), a guide (copies, same
  feed, a later airing, another show, hidden; Same episode first then A-Z; playlist names), the game case, 60,000
  channels with 2,000 showing it (PC: 60 ms first, 30 ms with the index made), the drawer's tabs (Right / Left, asked
  once, OK, Left on Sources closes, no tabs without, tap, Load more, empty). Not run on a box (Homatics speed unmeasured)
  or Apple; the players' wiring is read, not widget-tested.
- **The left drawer's look** (owner on 1283, phone photos: "use the same kind of menu texture as our left drawer.
  Especially on phone since that drawer that's the whole screen"): `widgets/player_panel_parts.dart` holds the left
  panel's pieces, now used by both: `PlayerPanel.widthOn` (400, at most 88 % of a phone: no more full-screen page),
  `PlayerPanel.surface` (black 62 %, no live blur), `PlayerPanelTabs` (underlined text tabs: Sources | Also on; Multiview's
  drawer shows one "Stream sources" tab), `PlayerPanelRow` (plain row, the gold box when picked), `PlayerPanelTag`
  (WATCHING; CURRENT STREAM, 4K, SAME EPISODE here), `PlayerPanelLogo`, `PlayerPanelLines`, `PlayerPanelHint` (the
  keys line at the bottom). The drawer has no title / X any more and no dimmed barrier (a tap beside it still closes
  it). `PlayerSidePanel` itself uses the same widgets (its look unchanged). Media Hub's source drawer
  (`archive_source_drawer.dart`) is its own widget: unchanged.
## Movies / TV Shows: their own search (2026-12-12, `claude/tab-search`)

Owner, with a photo of the Movies tab: "a little magnifier sitting at the top right of the groups for a quick search
into movies or series"; on 1284 (the first version: a row of its own above What's New, opening Search scoped to the tab):
"It's not very clean. Can it be floating" and "can the search happen directly inside the movie section. Not just a
shortcut to the global search".
- **The button** (`_withTabSearchButton`, around `_buildBrowseGroupsColumn` in `_groupsScope`): a round glass button
  (`tv-tab-search`, node `_tabSearchFocusNode` in `_col1Scope`) floating over the column's top-right corner: the column's
  rows unchanged. Dim until focused (the accent ring then); hidden while the column is folded to icons and while it is
  scrolled down (it would sit on a row's count). Up from the first group = it (`_groupsUp`, bound at depth 1 for both tab
  layouts: the button sits inside the first row's band, default traversal never finds it), its own Up = the pill (else
  it stays), Down = the first group, Right = `_enterBrowseColumn`.
- **The search in the section** (`_buildMainArea`): OK opens `_tabSearchField` (`tv-tab-search-field`, a pill at the
  content area's top) over the tab's own content; a TV opens its keyboard on OK, a phone / computer types at once
  (`TvTextFieldGate.startEditing`). Typing waits for `TypingWait` (as Search), then `_runTabSearch`: the catalog's
  `searchVisibleVod` / `searchVisibleSeries` (the viewer's filters: hidden groups, playlists off, kids, locks), else the
  shown M3U entries ranked like Search (`TitleSearch.rankFolded`). Results replace the slideshow / rows
  (`_buildTabSearchResults`): the tab's own PosterCards (hold menu, OK = the title page with `_lastOpenedBrowseGroup` =
  the result row, so Back returns there), 12 a row (rows the row moves already walk), "{n} movies" / "{n} shows" over
  the first; none = "No movies match this search." / shows. While results show, What's New / Favourites / History are
  set aside (`_tabSearchHideUnder`: the row moves then follow the results) and come back with an empty field or the end.
- Remote: Down from the field = the first result, Up from the first row = the field (`_moveBrowseRowFocus`), Left = the
  groups (the search stays). A group picked (What's New, Favourites, History, All, a category: `_scrollToBrowseGroup`)
  or another tab ends it; Back ends it first (`_handleBack`): the content comes back and the remote lands on the
  magnifier (through the first group row when the column was folded).
- Owner on 1285 (the round button over What's New: "That search is unreachable. Just have it outside of the groups
  column but attached to it sticking out a little bit", Julius 2026-12-12): on TV / computers the magnifier is a tab
  drawn by the content area at its top-left edge (`_tabSearchTab`, rounded on its right side, no left border), its
  focus node parented to `_col1Scope` (`Focus(parentNode:)`) so having it keeps the groups column open; shown while
  the groups column shows (depth <= 1). Up from the groups' TOP row, whichever it is (`_isTopGroupRow`: the first row's
  node, or no row above while the list isn't scrolled) = the tab; log `TabSearch: Up from the top group = the
  magnifier`. Phones keep the floating button on the groups page.
- Owner, 2026-12-13, with a photo (top pill, What's New on): "it takes a Up arrow to reach. Also it's a little offset ...
  up with the first group (what's new if on or favorites if not) and have a right arrow get into it. Only if you're on
  that first group. Down from the search (without a OK) moves into the current window". TV / computers only:
  `CompositedTransformTarget` on the first group row (`_firstGroupLink`; Favourites takes `_secondGroupLink` while it
  isn't first) + a `CompositedTransformFollower` in the content area = centred on the row at any Interface size. Right
  on the first row = the tab (`_groupsRight`; else `_enterBrowseColumn`); on the tab Down / Right = `_enterBrowseColumn`
  (the open search's field first), Left / Back = the first row, Up = the pill (else it stays). Up from the first row no
  longer reaches it. Log `TabSearch: Right on the first group = the magnifier`. Phones unchanged.
- The keyboard closing (owner on 1291, also in test build 1287: its Search key "brought the focus to the top pill"):
  Flutter drops focus on an action key, and the TV home's focus recovery raced the text field gate for it. Now
  `onEditingComplete` keeps it, and the recovery takes the field, never the tabs, while the search is open.
  `TvTextFieldGate.onTypingEnded` (action key, Back, Down after a Back Gboard never reported) -> `_tabSearchClosed`: words
  still waiting are searched at once, and the first result takes the remote when it's there (`_landOnTabResults`), its row
  back at its start; nothing found, or the viewer moved meanwhile = left alone. Back on Google TV's floating Gboard isn't
  reported: the remote stays on the field until the next arrow. Checked on the Android TV 16 emulator with Gboard and
  VesperTV's keyboard.
- Phones: the button floats over the groups page, OK opens the content page with the field.
- `SearchScreen.onlyTab` (the first version) is gone; the global Search is unchanged.
- 6 strings x 8 (Search Movies / TV Shows, {n} movies / shows, the two no-match lines). remote.html row (Movies & Shows)
  + guide.json.
- Tests: test/tab_search_test.dart: floating at 960 and 1280 (not a list row, What's New at the top, clear of the
  labels' text), the remote moves above and the row alignment (Normal / Large / Compact) with the pill and the left column, the field in place (no page), typing shows this tab's titles
  only, Down / Up, Back ends it onto the magnifier, TV Shows' own titles and the no-match line, a group picked ends it, a
  result's page returns to the results, not on the TV tab. Not run on a box.

**Results in a grid** (2026-12-13, `claude/tab-search-grid`; owner: "Holding OK on the result show also show : show results
in grid layout"). Hold OK / long press on a result > **Show results in a grid** / **Show results in rows**
(`showTitleHoldMenu(searchGrid:)`, `TitleHoldAction.searchLayout`, only from the section's search). Per viewer, Movies and
TV Shows apart: `StorageService.getTabSearchGrid(movies:)`, `vesper_tab_search_grid_movies` / `_shows`.
- `_buildTabResultsGrid`: a lazy list of fixed-height lines, the rows' own cards (`_tabResultCard`: poster look, wide cards),
  as many columns as fit; a phone shrinks them a little when that fits one more. No banner over it (one line was all that
  fitted under it at 960 x 540), so a phone's tap opens a title at once there.
- Keys are all explicit (`_onTabGridKey`): Up from the top line = the field, Left from the first column = the groups (a held
  Left stops), Right from a line's end = the next line, CH+ / CH- = a screenful.
- The cards share their focus nodes between both layouts (`_tabResultNode`): with another node for a row's first card, the
  switch dropped the remote on the search field.
- test/tab_search_test.dart, group "results in a grid". Not on a device yet.
## Game cards in the teams' colours (2026-12-14, Claude, `claude/team-cards`)

Owner's mockup of Home's Today's games ("more colorful with the teams colours", then "a premium feel"); from three
rendered looks he picked **Glass with the ghost logos at 18 %**. Home's Today's games and every Sports Trak card (Live
now, Later, Final, See all, the live list's grid) of a team game with both colours in the feed: the two teams' colours
blurred behind smoky glass, each team's logo very large and faint behind the glass on its own side (ESPN's
dark-background logo, 1.2 blur), the real logos about half the card's height with their codes, the time or the score
in the dark middle (tabular figures, "7:00 PM" with a small PM, "97 – 101" with a light dash), the clock / FINAL small
under it. Title, league, channel and every badge (LIVE, REC, reminder, WATCHING, odds, Hide scores, the Multiview
check) stay where they were; Home's LIVE pill sits at the top middle (it covered the away logo).

- **Colours** (`TeamCardColors`, lib/widgets/team_match_card.dart): ESPN `color` + `alternateColor` (now parsed into
  `SportsTeam.altColor`). Two colours closer than 28 (CIE76 in Lab) read as one team: the pair that keeps the most
  real colours (not grey / black / white) wins, then the fewest changes, the home team changing first: 76ers red
  against Magic blue (not navy / grey), Heat red / Bulls black, Lightning white. White / light grey = silver, yellow
  and other light colours a deep gold-like tone, black a charcoal (`tone`). No colours in the feed (fights, golf,
  racing, TheSportsDB's leagues, CFL without them) = the old card.
- **Highlight**: a thinner gold ring (1.5 px) with a soft outer glow, and the setup walkthrough's light
  (`WalkthroughEdgeSweep`, now with optional width + glow) once round the edge, near-white, `TeamCardSweep.duration`
  1600 ms (the walkthrough's is 900), 150 ms after the remote lands (a fast scroll never starts it), cut when it
  leaves. Quiet focus style / reduced motion: no light, no glow (Quiet keeps its outline).
- **Frame cost / memory**: the colours baked once per pair and size at a quarter size (~5 KB), the glass once per card
  size for every card (~70-140 KB), at most 64 images (oldest go); ghosts decoded at 128 px; the focused card's light
  repaints its own layer only, for 1.6 s; nothing repeats.
- **Pictures**: `flutter test tool/team_cards_sheet_test.dart --dart-define=OUT=<folder> --dart-define=LOGOS=<logos>`
  renders the real cards at 960x540. Tests: test/team_cards_test.dart (18).

## News (2026-12-15, Claude, `claude/news`)

Owner (with a reader app's photo): a News tab with outlet chips, topic chips, the list on the left and the story big on
the right, "personalize it by country and even states/province/region", "out of app store for now". Android +
computers; every call site is behind `kAppStoreBinary` (the compiler drops it on Apple: check_apple_path 0).

- **Sources:** public RSS / Atom only, no keys, no scraping: the headline, summary, picture and time the feed gives
  (`NewsFeedParser`: RSS 2.0 / RDF / Atom; picture = media:content (widest) / media:thumbnail / image enclosure /
  itunes:image / the first `<img>` in the item's HTML, never the story's page). The feed bank is
  `assets/news/news-feeds.json`, with `docs/news-feeds.json` (vespertv.app/news-feeds.json) fetched once a day and
  merged over it (a country there replaces the bundled one), like device-defaults.json. Country → regions (state /
  province...) → outlets → topic feeds; Google News is every country's extra outlet and the fallback for a region
  with no outlet (`/rss/headlines/section/geo/<place>`). Verified 2026-12-15 (HTTP 200, 3+ items, newest item under
  45 days, title checked): CA 72 outlets / 128 feeds (13 of 13 regions), US 129 / 201 (51 of 51), GB 21 / 62, FR
  36 / 96, ES 27 / 78, IT 31 / 70, DE 25 / 67, PL 22 / 40, GR 16 / 23, BR 35 / 60, UA 12 / 21, PT 10 / 25. Not
  found / blocked: AP, PBS, CNN (stale), ESPN, TSN, RDS, Le Soleil, Postmedia papers, Reach (UK locals), FAZ, BR24,
  RTVE. Some (CalMatters, VTDigger, Halifax Examiner, Suspilne...) sit behind Cloudflare and may refuse a box.
- **Choices** (`NewsPrefs`, per viewer `vesper_news`, synced): country (default the device's; national news), regions
  (several, any country: `CC:RR`, an empty CC = the main country; owner: "I live in Quebec but work in Ontario"; the
  old single `region` reads as one entry), hidden outlets, topics, Breaking news. The feed mixes every picked
  region's outlets, newest first, no story twice; each regional story says its region (`regionNameOf`); 2+ regions =
  a region chip row (All · Québec · Ontario) above the outlets, which then list that region's outlets
  (`outletsOf`). Watch live and Breaking count every picked region's outlets. Settings > News (its own category) + Settings > Appearance > Tabs > News (per viewer
  `vesper_show_news_tab`, off). Never on a Kids profile (`AppPreferences.newsTabHidden`).
- **Tab** (`NewsScreen`, main tab id `news` after V-Musik, phone: ☰ menu): one focus node per row (header, outlets,
  topics, stories), the stories list lazy with a fixed extent and an index (never focus on an unbuilt card);
  pictures decoded at their box size. OK = `NewsStoryScreen` (summary, QR of the link, Watch live); hold OK = hide
  the outlet. Refresh every 15 min only while the tab is open; feeds kept 10 min.
- **Reader view** (owner: "a reader view for the full story, falling back to the QR"): the story page's first button
  **Read the full story** = `NewsReaderScreen`. `NewsReader.read` fetches only the story opened (redirects, 8 s, 3 MB,
  the news user agent, no cookies, nothing saved but pictures in the image cache), `extractArticle`
  (news_reader_extract.dart, pure Dart on `compute`, package:html): drops script / nav / header / footer / aside /
  forms and anything named comment, share, related, promo, cookie, consent, ad, sidebar, newsletter... (unless it holds
  1500+ characters of paragraphs); the story = the `<article>` / articleBody / `<main>` with 600+ characters of
  paragraphs, else the parent scoring most paragraph text; keeps paragraphs, subheads, quotes, lists, its photos
  (data-src / srcset, no logos / icons / pixels) and captions; the publisher's scripts never run. Falls back to the
  summary + QR ("This story can't be shown here...") on no answer / timeout / not HTML / too big / under 600
  characters / a paywall, sign-in or cookie wall (`_wallPhrases`, 8 languages). Text follows Interface size; Up / Down
  96 px (held 288), Page Up / Down a screen, jumpTo only; the outlet's favicon + name and a small QR at the top,
  "Read on {outlet}" + QR at the end. Sample 2026-12-15 (`dart run tool/news_reader_sample.dart 20`, the newest story of
  20 national outlets): 15 clean (CBC, NPR, BBC, franceinfo, ANSA, ERT, tagesschau, TVN24, Ukrainska Pravda, g1, CBS,
  Guardian, El Mundo, Corriere, Spiegel); fallback: El País (403), CTV (wall), Le Monde + RTP (short), Kathimerini (no
  link in its feed). Tests: test/news_reader_test.dart + test/fixtures/news/.
- **Watch live** (`newsChannelsFor`): the viewer's visible live channels (hidden groups out): a channel whose NAME
  names the story (event-style names like `NEWS 03: White House briefing @ 15 Dec 02:00 PM ET`, read with
  `parseChannelNameEvent`, or 24/7 names with the programme in them) first, then a guide programme on now naming it,
  then the outlet's own channel (`channels` aliases in the bank, else its name, whole words), then the country's
  other news networks. Idle slots (`NO EVENT`) never. Same significant-word overlap as Breaking news.
  Never blocks the page (owner's Homatics, box 1316: 4-5 s MainStall per story on ~8k guide channels + big playlists):
  the story page shows first, Watch live fills in after with a spinner (`newsChannelsForAsync`); the names are folded
  once per channel list (`NewsChannelIndex`, kept while `visibleChannels` returns the same list) and both the index
  and the match run in slices of at most 6 ms; what's on now = `EpgService.getCurrentProgram` (the guide slice
  already in memory, no database read); the answer is kept per story (`NewsService.watchLiveFor`, 50). Send log
  `News: Watch live, N channel(s) of M in T ms`.
- **Breaking news** (`BreakingNewsOverlay`, off by default, per viewer): while the app is open, every 10 min, each
  shown outlet's top feed (Google News left out: it carries the others). Breaking = 3+ different outlets with the same
  story (`sameStory`: folded significant words, 3 shared, 2 for short headlines, 30 % of the shorter) in their top 3,
  all published within 30 min of each other, the newest in the last hour (`findBreaking`). Once per story
  (`vesper_news_breaking_seen`, device-only). Top-left under the game reminders and the goal alert
  (`GoalsAlertOverlay.occupiedHeight`, new). Focus never moves to it. Owner: "Play pause is a good idea and limit Dpad
  navigation glitches": while it shows, Play / Pause opens it anywhere (the full-screen player too) instead of
  pausing: an early key handler (`FocusManager.addEarlyKeyEventHandler`) registered only while it shows, the rest of
  the press swallowed (`HeldKeySwallow`); a learned Play / Pause through `BreakingNewsOverlay.takePlayPause`
  (RemoteButtonActions.run). A ⏯ hint on it. A tap / click opens it too. The story stays on top of the News tab
  (All + Top stories) with a BREAKING tag for an hour (`NewsService.pinBreaking`, memory only).
- Tests: test/news_test.dart (parser RSS / Atom / pictures, clustering, Watch live incl. an event-named channel with
  no guide, region picker + Google fallback, the tab's focus, the bundled bank).

## Update content at a set time (2026-12-17, Claude, `claude/content-time`)

Android: Playlist Manager > Updates > Update content at a set time (off by default): every playlist + the guide each
day at that time, one household setting synced to every device (each 0-10 min later), waits while the box is in use;
Vesper AI key `content_update_time` + action `update_content`. Details: dev-notes/closed-app-updates.md (last section).

## AI apps add sources + keep only some countries (2026-12-17, Claude, `claude/ai-add-source`)

Owner: "add this playlist <creds> and remove all non US and CA groups". Tool `add_source`
(vesper_ai/add_source_tool.dart): list (never a password) / add kind xtream (server + user + pass, or a get.php /
player_api.php link), m3u (a get.php link goes through its Xtream login), jellyfin / emby, silo (profile + pin),
plex (a plex.tv/link code, then action status), addons (manifest links; not in App Store builds). A remote app
asks on the TV; an Xtream login is tried (`XtreamApiService.authenticate`) before anything is saved, then Add
Playlist's steps (addPlaylist + loadPlaylist, removed again on an error), the answer waits up to 60 s for the live
groups; Movies / TV Shows warm up 90 s later (`addSourceWarmDelay`) so a hide in the next call is left out.
Refusals: wrong_login / expired / not_reachable, secrets taken out of the words. Duplicates: same host + user or
link. Kids profiles refused. No remove. groups hide `keep_prefixes` (+ `no_tag` keep / hide, `playlist`,
`dry_run`): `groupHasPrefix` per tag, `groupCountryTag` (2-3 letters + a separator) for "no tag"; one TV question,
one `setGroupsHidden` per playlist. vesper_help topic `add_source`; remote.html row; 5 strings x 8.
test/vesper_add_source_tool_test.dart (10). Not run against real providers / servers.
## Search in hidden groups (2026-12-17, Claude, `claude/search-hidden-groups`)
Owner: "Do we have a toggle to allow search to look through hidden groups" -> "Yes. Even the ai could if *search in
hidden groups* is mentioned". Sports Trak already had its own (dev-notes/sports-channels.md).
- Settings > Appearance > Live TV > **Search in hidden groups** (`vesper_search_hidden_groups`, per viewer via `_vk`,
  off). `PlaylistManager.searchesHiddenGroups` (never on a kids profile).
- Live TV: `PlaylistManager.searchChannels({hiddenGroups})` = `visibleChannels('tv')` + each session's
  `liveChannelsOfHiddenGroups()` (channels hidden one by one and PIN-locked groups stay out), cached as `tv/search`.
  Search's live rows, the name folding and the Programmes row use it. A result from a hidden group says
  "Hidden · playlist" (`SearchScreen._liveSource`).
- Movies / TV Shows: `searchVisibleVod` / `searchVisibleSeries` take `hiddenGroups` (default the setting);
  `_hiddenFromSearch` lets a saved hide through, never a PIN lock (not opened) or a kids profile's limits. No Hidden
  tag on movie / show results (their rows group copies).
- AI `search` tool: `hidden_groups: true` when the viewer asks ("search the hidden groups"); the setting on does it
  too. Results from a hidden group carry `hidden_group: true`. A kids profile gets nothing more even when asked.
- TV tab, Sports Trak, Multiview's picker and the AI's play-by-name are unchanged.
- Tests: test/search_hidden_groups_test.dart (6). Not tested: the AI tool end to end (no tool-box test harness).
## Own Movies / TV Shows groups, sorted by an AI (2026-12-18, Claude, `claude/ai-vod-groups`)

Owner, 2026-12-18: "Would the MCP AI connector be able to go through the whole VOD and series group and then create
new groups based on their streaming app ... Creates a group named Netflix and moves these 100 titles in", "I'd prefer
keeping it for the AI MCP connector. It's smarter", then "The goal would be to clean up the vod and series list into
known services" (catalogs up to 279k movies in one playlist). No in-app "group by service" button: an AI decides, the
app gives it the titles, the facts and a background job.

- **Groups** (`lib/services/user_vod_groups.dart`, `UserVodGroups` / `VodGroupList` / `VodGroup`): per viewer, synced
  (`AppConstants.keyMyVodGroups` = `nox_my_vod_groups`, `sync_merge._json` remaps playlist ids in each group's number
  map, its other ids and the hidden categories; ProfileCopy visibility). A title is **copied** in (stays in its
  category, can be in several groups). Ids: an Xtream title `<pid>::xt_vod_<n>` / `<pid>::series_<n>` is kept as a
  sorted `Int32List` per playlist and saved as base-36 gaps (~2.5 characters a title; a sorted 279k catalog ~1 MB);
  other ids whole. At most 400,000 titles per tab. Read / written off the UI isolate when big (`decodeAsync` /
  `encodeAsync`). Merges / removals copy runs (`setRange`), never every number, so a flush into a 200k group is cheap.
  Row order: the AI's `order`, then each playlist's titles newest first (higher stream id), then other ids.
- **PlaylistManager** ("Own Movies / TV Shows groups" section): `ensureVodGroupsRead`, `vodGroupsOf`,
  `addToVodGroup` / `removeFromVodGroup` / rename / delete / move / order, `editVodGroupsOf(viewerId, ...)` (the sort
  writes to the profile that started it), `ensureVodGroupRows` + `vodGroupItems` (each group's first 60 titles the
  viewer can see, read 120 at a time from the catalog database), `catalogCategoryVisible` (playlist shown, category
  not hidden / PIN-locked, a kids profile's allowlist, never an adult category for kids), `visibleCatalogCategories`.
  Browse tabs rebuild on every change: nothing in `liveViewSignature`.
- **TV home**: own groups in the groups column after All (`_myVodGroupsId`, `_GroupRow`), their rows after
  Favourites (`_buildMyVodGroupRows`, not in the Favourites view). OK on a title = its page, hold OK = the title menu
  with **Remove from {group}** first (`showTitleHoldMenu(removeFromGroup:)`). Hold OK on a group: Expand catalog (All's
  grid with an ids filter: `GroupCatalogScreen.all(ids:)`, `CatalogDatabase.setAllCatalogGroups(ids:)`), Rename…,
  Delete this group, Show the provider's categories again (when hidden), Stop sorting titles (while the sort fills
  it).
- **Hide the provider's categories**: one value per tab (`VodGroupList.hidden`: true = the whole tab, or a set of
  `<pid>` NUL `<category>`), never the categories' own hidden state; the rail and the rows leave them out
  (`vodCategoryHiddenByGroups`), All / Search / Favourites / Continue Watching / History still have every title.
- **Watch providers** (`lib/services/watch_providers.dart`): TMDB `/movie|tv/{id}/watch/providers` with the viewer's
  own key, the device locale's country (else US); flatrate, free + ads, rent, buy as TMDB provider ids, names apart.
  Cached 30 days in `vesper_watch_providers.db` (own file, device-only, 300k titles max, `prune` at launch). 8 at a
  time, at most 40 starts a second, a 429 pauses every request for its Retry-After (1-60 s, 4 tries). Data by
  JustWatch: credited in the Settings footer. `StreamingBrands.brand`: one brand per service (plans with ads, Amazon /
  Apple TV / Roku channel resellers, HBO Max = Max...), unknown names pass through cleaned.
- **The sort** (`lib/services/streaming_sort_job.dart`, `StreamingSortJob`): `plan` (title count, with a TMDB id,
  lookups still needed: exact under 20k, else from a 4,000-title sample; estimate at 40/s), `start`, `status`, `stop`,
  `resumeSaved` (main.dart, once `StartupJobs.settled`). Pages of 200 titles by row id per category
  (`CatalogDatabase.categoryBriefs`, `categoryTitleCounts`), a yield after each; titles placed in batches every 60 s
  (one save), with the cursor (`AppConstants.keySortJob`, device-only, never transferred): a restart carries on there,
  titles done come from the cache. Only while VesperTV is on screen (`AppLifecycleListener`). TMDB not answering = the
  same page again after 15 s .. 5 min (3 rounds of some failing, then on); no key = stopped. Every service: groups by
  brand (taken over when a hand-made group has the name), a title on several services in each, titles on none / no
  TMDB id in "Not on a streaming service"; at the end services under `min_titles` (10) go into "Other services", the
  groups are ordered by size, Other services, the leftovers last; hide_categories applied. A run on a section takes
  each processed title out of the sorted groups it no longer belongs to (refresh); nothing leaves the catalog. Pill:
  `widgets/sort_job_pill.dart` ("Sorting titles · 1,240 of 15,087", in `_TvTopBar` and `PillBarStatus`, its own
  listener, at most once a second). Send log: `SortJob: start ...` / `SortJob: done ...` (counts, ms, no titles).
- **AI** (`vesper_ai/my_vod_groups_tool.dart`, `my_groups` with `tab: movies | series`; tv unchanged): list,
  categories, titles (pages up to 500: ref `v…` / `w…`, title, year, tmdb; `VesperToolbox.titleRef`, 60,000 kept),
  create, add (500 a call, one TV question), remove, rename, delete, order, move, streaming (100 refs), sort_by_service
  (estimate, then `confirm: true`; one TV question), job_status, job_stop, hide_categories, show_categories. vesper_help
  topic `vod_groups` (the clean-up flow first). docs/remote.html "Sort movies into your own groups with an AI".
- Tests: user_vod_groups_test, vod_groups_tool_test, streaming_sort_job_test, tv_own_vod_groups_test.
- Not done: Move Up / Down of an own Movies / TV Shows group on the TV (the AI's move does it); an M3U kept in
  memory has no catalog rows, so the listing, the sort and Expand catalog skip it (its titles can still be added by
  search refs).
## Phone player swipes: channel and volume (2026-12-18, Claude, `claude/phone-swipes`)
Owner (Android phone): "I tried to switch live tv channel through swipe up down ... nothing switched, I couldnt find any
buttons ... a swipe up or down should switch channels and a swipe left or right could raise or lower volume" -> "Yes, as
described". `widgets/player_swipes.dart` (`PlayerSwipes`) over the full-screen picture, phones only (Android `_touch` =
not a TV box; iPhone = `isIosTarget`, never Apple TV / computers):
- Up = the next channel, down = the previous (`_zapChannel(+1 / -1)` = CH- / CH+, the list the channel came from); 60 px
  or a 600 px/s flick; live only (`_zapChannel` refuses otherwise), none while the side panel is open.
- Left / right = volume while the finger moves, four fifths of the width = the whole range, a bar (icon, level, %)
  that fades 0.9 s after. Android: the phone's media volume (`MediaVolume`, channel `vespertv/media_volume`,
  `MediaVolume.kt`, `setStreamVolume` without the system bar). iPhone: the player's own volume (mpv, the saved
  desktop volume; iOS lets no app set the phone's volume).
- The side panel: a swipe right that starts in the left fifth (`PlayerSwipes.panelZone`; was a swipe right anywhere),
  or the left-edge tab as before; a swipe left closes it. Not at the very edge only: Android's back gesture is there.
  The iPhone player had no swipe for it before.
- Controls on top keep their drags (the seek bar, the side panel's list): the deepest drag recogniser wins.
- Tests: test/player_swipes_test.dart (7). Not run on a phone.
## Reset VesperTV (2026-12-18, Claude, `claude/reset-app`)
Owner: a setting that wipes this device and starts like a fresh install. Settings > Help > **Reset VesperTV**
(`SettingsAction` `reset_app`, every platform, Settings search, kept in Music only). Never a Vesper AI / AI-app tool.
- **Who:** hidden on a kids profile (and refused there by `openAppReset`); refused while Remote assistance hosts
  (`remoteAssistHosting`: any state but idle / ended, so a helper can't wipe the box); a household parental PIN is
  asked first (`promptForPin`). Rules in `resetBlock` (screens/settings/reset_app_screen.dart).
- **Page:** what goes / what stays, **Make a backup first** (Backup & restore, where `BackupService.supported`),
  with Sync on **Also take this device off the sync** (on: `AppReset.leaveSync` = `devices()` -> the `you` slot ->
  `removeDevice`, 8 s cap, any failure / offline = the reset goes on), **Erase and start fresh** -> `confirmErase`:
  Cancel focused, Erase deaf for 1.2 s (a Timer) and until the OK that opened it is released, `SwallowHeldActivate`.
- **Android:** `AppReset.kt` (channel `com.nox.nox_iptv/device_type`, `resetApp`): our TvProvider preview channels
  and Watch Next rows deleted (best effort), then `ActivityManager.clearApplicationUserData()`: the process ends, the
  app does not reopen by itself. Backups (MediaStore Download/VesperTV) stay. Recordings / downloads on a USB drive or
  SD card are in the app's folder there (`getExternalFilesDirs`, RecorderScheduler.kt), so the page says they go too
  (not checked on a device whether Android empties a removable volume's app folder).
- **Everywhere else** (an open SQLite file can't be deleted on Windows): `AppReset.markForNextLaunch` writes
  `vesper_reset_pending` in the support folder, and `AppReset.wipeIfMarked` runs in main.dart's `_launchSetup`
  (AppLog's setup, before the log file, SharedPreferences or any database opens; on Apple TV before
  `AppleTvStorage.install`). It erases the support folder (Windows `%APPDATA%\com.nox\nox_iptv`: prefs JSON, guide,
  profiles, logs, cloud_sync.json...), the app's own cache folder (`getApplicationCacheDirectory`: app-specific on
  every platform), the iPhone's tmp, and from Documents only `nox_catalog.db*` / `vesper_archive.db*` (Documents may be
  OneDrive\Documents and holds the backups: never swept). Never the shared temp folder on a computer. Apple TV: Caches
  swept around Caches/Documents (backups). iPhone / Mac / Apple TV: NSUserDefaults `flutter.` keys cleared too. A file
  that won't go is tried 5 times 300 ms apart (the old process may still hold it right after a restart), then left
  and logged as `folder/name` (no user path); the marker always goes.
- **Restart:** Windows / Linux `restartApp()` (Sync's Restart now); Mac quits (`restartApp` has no relaunch there);
  iPhone / Apple TV never quit (App Store rule): the page stays on "Close VesperTV and open it again", the next launch
  erases. Log lines `AppReset:`, logcat `VesperReset`.
- Tests: test/app_reset_test.dart (16: marker / no marker, held-open file on Windows, missing folders, Apple TV layout,
  backups and other Documents files kept, leaving the sync incl. offline / hanging, the gate, the confirm guard).
  Not run on any device.

## Streaming sort: titles without a TMDB id found by name (2026-12-18, Claude, `claude/streaming-by-name`)
Owner's box (1352): the AI sort by streaming service placed almost nothing; his provider gives no TMDB ids (1,343 of
1,343 "2026 Releases" titles without one) and the job looked up only titles with one. Now (`WatchProviders.searchMany`):
- A title without a provider TMDB id: `search/movie` / `search/tv` for its cleaned title
  (`TmdbEnrichmentService.searchTitleOf`, public now; year from the name, else the provider's), the first 5 results
  checked with `TmdbEnrichmentService.sameTitle` (title or original title key equal, years within one). One passing
  = matched; two or more and no year, or no single exact year, = not matched (`WatchProviders.pickMatch`).
- Cached on the device 30 days (table `found` in vesper_watch_providers.db, version 2; "no match" = id 0), keyed by
  kind + title key + year; read before asking. NEVER written into `Channel.tmdbId` / the catalog's tmdb_id (Trakt,
  Simkl and Skip intro trust it as the provider's own).
- Same pacing (40 a second, 8 at a time) and 429 pause as the watch providers; a search that fails = the page again
  later, like a provider ask. The estimate counts the searches (each search + its providers' ask).
- job_status / the AI's answer: `matched_by_name`, `not_found_on_tmdb` (to "Not on a streaming service" as before;
  `skipped_no_tmdb` kept with the same number), `unknown`. The `streaming` action for refs uses the same fallback
  (`matched_by_name`, `not_found_on_tmdb`). vesper_help topic vod_groups says so.
- Tests: test/streaming_by_name_test.dart (10); streaming_sort_job / vod_groups_tool counts updated for the search.

## Stream dashboard on the phone (2026-12-19, Claude, `claude/stream-dashboard`)
Owner (via El Capitain): "scan the code on our phone and access a data dashboard ... only see the current stream that is
playing", like Dispatcharr's / Tuliprox's Grafana panels but from the player's side. Android only so far.
- Entry: Settings > Advanced > Data pool overlay > **Stream dashboard on your phone** (dialog: QR, address, Stop the
  dashboard) and the player's Stream info card (QR beside the Data pool card, TV / wide screens only: not on a phone).
  Showing the QR starts the server; nothing on the card takes focus.
- Server (`lib/services/stream_dashboard/stream_dashboard.dart`, `StreamDashboard.instance`): HttpServer on the LAN, port
  8800-8809 (else any), the editor's pattern (`privateLanIpv4`, no-store / no-referrer / nosniff / DENY headers), never the
  relay. Token = 16 random bytes in the QR's URL fragment (never sent as a URL), header `x-dash-token` on `/api/state`;
  anything else 401 / 404. Stops 15 min after the last phone request, or Stop. Page = `assets/dashboard/dashboard.html`
  (self-contained, canvas charts, no CDN), words + language put in at serve time (`StreamDashboard.page`, `</` escaped).
- Collecting (`tick`, 1 s): only while a phone asked in the last 30 s (`watching`) or the Data pool overlay is on
  (`overlayOn`, so a phone opened later has the last hour); otherwise no timer. Per player key (`main` = the app root's
  `mainPlayer`, `tile1..9` = Multiview's `_dashboardTiles`): StatsBridge `getStats` through `AndroidDataPoolOverlay.read`
  (the overlay's own maths: StreamMeter download / measured need), into `StreamHistory` (60 min of 1 s samples + 500
  events, memory only). Marks: counter rises (rebuffers + seconds, reconnects / loadErrors with the native reason,
  tsSplices, tsJumps), picture changes (size / fps / codec / HDR), channel changes, and `note()` from LiveFreezeGuard
  (nudge / reload), the restart loop (`[RESTART_LOOP ...]`) and the player's "Source changed" (Tuliprox / Dispatcharr).
  Connections in use: `ConnectionCheck.inUse` for the main player's playlist, once a minute while watching.
- Never shown: addresses, logins, the stream URL (channel and playlist names only; tested).
- Not in it: the decoder's name (StatsBridge has none; NativeSurface knows it), VodStallLog's own lines (their stalls come
  in as rebuffers), a hand-picked Sources pick without a server switch.
- Apple TV / computers (mpv): a reader like `DesktopDataPoolOverlay._poll` per player (`cache-speed` -> `StreamMeter.addSpeed`,
  `demuxer-cache-duration`, `video-params`, `RebufferCount.of`, `DesktopLiveRecovery` reconnect lines as events) feeding the
  same `StreamHistory`; `DesktopPlayerScreen` / `DesktopMultiviewScreen` set `mainPlayer` / `tiles` with a player-agnostic
  type (today `DashboardPlayer` holds a `VideoPlayerHdrController`). tvOS needs the Local Network text (already there for
  Play on TV).
- Tests: stream_dashboard_test (8: ring, waits, counters to marks, nothing read when nobody looks, no address shown, the
  token, routes, page escaping). The page script was also run in node against a fake DOM and TV answer. Not run on a box or
  with a real phone.
- **Bitrate panel** (owner on box 1365: "people want to see bitrate, that's how they compare quality"): right after the
  download chart. Each second carries `nd` (= `StreamReading.needBps`, the media bitrate), `ns` (m measured / f file /
  d declared), `dc` (StatsBridge `bitrate`, HLS variant) and `bp` (bits per pixel = nd / (w x h x fps), no verdict).
  Now / average / lowest / highest over the range picked, counted from the last channel mark only (a channel change
  starts them again); a light line where the channel changed; declared drawn dashed. "Stream needs" is called
  **Bitrate** everywhere now (dashboard, Data pool overlay line, its Settings tick).
- **Compare tab** (owner: "when switching sources ... keeping some data from the previous one on a separate tab"):
  `stream_compare.dart` (`StreamCompare`, per player). A source = channel id + its URL's hash + the server's source
  name after a Tuliprox switch (`StreamDashboard.note(source)` sets `serverSource`). One channel = `channelCopyKey`
  words equal and region tags equal or one empty ("UK: BBC News FHD" = "BBC News HD"; "US: ESPN" != "CA: ESPN").
  Each second goes to the source playing: played time (gaps count 5 s at most), bitrate avg / min / max, bits per
  pixel, delivery (download / bitrate), counter deltas (rebuffers, reconnects + load errors, dropped), its own
  longest run without bytes, last picture / audio. 10 sources per channel, 3 channels, cleared on `stop()`. Sorted by
  average bitrate, a bar against the top one, the playing one tagged. Not split: a Dispatcharr switch that keeps the
  same URL (its reconnect) stays one source.
- Box 1366 round (owner, TVA Sports: no fps, so no bits per pixel; 68 % red with 11-14 s buffered; a 3 s wait red):
  fps falls back to the `rendered` counter (frames / s while playing and not buffering, EMA ~5 s, snapped to a usual
  rate within 3 %); Delivery = the 30 s download average (`av`) over the mean bitrate of the same 30 s, red only under
  90 % while the buffer fell more than 1 s in those 30 s, green from 100 %, else plain; Longest wait red at >= 10 s
  or within 2 s of what was buffered, amber >= 5 s. Compare's delivery = total downloaded / total bitrate.
- Box 1367 round (two "QC: TVA Sports · BlckDom" rows): each Compare row has a second line = the copy's group +
  its Stream sources row ("Source 2 · FHD", `StreamDashboard.notePicked` from the Android player and Multiview,
  keyed by the address's hash, cleared on stop), else "Copy n" in the order played. Bits per pixel is its own
  labelled row under Bitrate (Compare and the Bitrate panel), with one hint line: compare it between copies with the
  same frame rate.
## Own Movies / TV Shows groups by hand (2026-12-19, Claude, `claude/vod-groups-manual`)
Owner (via El Capitain): own groups could only be made / filled by an AI (`my_groups` tool). Now on the TV, phones and
computers (the same menus):
- `showTitleHoldMenu(addToGroup:)` -> `TitleHoldAction.addToGroup` (after Add to Favourites) -> `addTitleToVodGroup`
  (widgets/vod_group_pick.dart): the profile's own groups of that kind with a check on those holding the title,
  "New group…" (`askGroupName`), then `PlaylistManager.addToVodGroup` (copied in, stays in its category, any number of
  groups; "Already in {group}" / full). Movies tab rows, Expand catalog (category 'vod') and Search take movies; every
  show (XtreamSeries) everywhere. Not offered: an M3U show entry on TV Shows (a channel, kind 'vod' would be wrong),
  Media Hub titles (their ids aren't catalog ids), title pages (no hold menu).
- Groups column: hold OK on a Movies / TV Shows category or on All > New group… (`_createMyVodGroup`; All's menu shows
  it without a catalog database too, Expand catalog only with one).
- Groups made by hand have `auto == null` (`VodGroupList.create` without auto), so the streaming sort's hand-made rule
  applies to them.
- 5 strings x 8 (the snack bar names each language's own "Add to group…"); remote.html row + guide.json.
- Tests: tv_own_vod_groups_test (+4: add to a group with the check + saved form + several groups + "Already in", New
  group… from the title (no auto, saved), All > New group…, category > New group…).
## Select…: bulk moves for channels and groups (2026-12-19, Claude, `claude/select-bulk-moves`)
Owner (via El Capitain): Select… (hold OK on a channel) had Favourites / Add to group… / Hide; now bulk moves too, and
Select… on the live groups column.
- `utils/bulk_move.dart`: `bulkMove(items, picked, up|down|top)` (each ticked run one place, keeping their order; top =
  ticked first in their order) and `withShownOrder` (the shown entries reordered, the rest (hidden) in their slots).
- Channels (`_moveSelection`): on the list as the TV shows it (`_currentLiveChannels`); Favourites ->
  `orderFavoriteLiveChannels` (refused with a message when a mixed Favourites list is sorted A–Z: "pick Revert to original
  order"), an own group -> `setChannelOrder` once, a provider group -> `setChannelOrder` per playlist (Mix playlists in
  groups: each playlist keeps its own order). History / Catch-up / Recent: "can't be moved here". The selection stays
  (press again). Move to group… = `placeChannels(copy: false)` into an own group (new one possible). "Move to
  Favourites" is the existing Add to Favourites (not added twice).
- Groups (`_groupSelection`, `_GroupRow.iconWrap` = `_GroupSelectionIcon`): hold OK on a live group > Select…; OK ticks,
  hold OK = Move up / Move down / Move to Top / Hide these groups (`_startPendingHide` each), Back ends; the same top bar.
  Order on the column's list (`_liveColumnGroups`): mixed -> `setMixedGroupOrder`, else
  `PlaylistManager.reorderShownGroups` per playlist (hidden groups keep their slots). Refused while the groups are
  sorted A–Z ("switch to Provider order"). Live TV only (Movies / TV Shows categories: not done).
- `liveViewSignature` covers all of it already (group order, channelOrderVersion, favourites order): tested.
- 8 strings x 8; remote.html row + guide.json.
- Tests: select_bulk_moves_test (6: bulkMove / withShownOrder; real M3U playlist groups with a hidden one, channels,
  favourites, each read back by a new PlaylistManager on the same storage = after a restart, signature changes),
  select_hide_history_test (+3 on the TV: channel Move to Top / Move down, groups Select… + Move to Top + Back, sorted
  A–Z refused).
## Play on TV through a profile's own sync (2026-12-19, Claude, `claude/playontv-profile-sync`)
cillfog (Discord, via El Capitain): phone on profile A's sync only, Fire Stick with its own household + A shared to it
"from another household"; Play on TV and Vesper Remote worked on the same Wi-Fi, failed outside ("fails to find device").
The relay path only ever used the household sync (`CloudSyncService.playOnTvAccess`).
- `CloudSyncService.playOnTvAccesses()`: the household's + each joined profile sync (own profiles', guests'), each a
  `PlayOnTvSyncAccess` with `viewer` = that profile here (keys cached per secret); `playOnTvDevicesOn(access)` = that
  sync's Devices list. `refreshPlayOnTvLabel` also covers profile engines (and runs with the household sync off), so a
  TV's Play on TV label (id, Wi-Fi address) is on every sync it is on.
- Phone (`PlayOnTvSender`): TVs from the household's list, then each profile sync's (`profileAccesses`,
  `syncedDevicesOn`), merged by Play on TV id; `PlayOnTvTv.via` = the sync its relay `slot` is on (the household's when
  the TV is on both, a profile sync's when only it says the TV is open); `send` goes through `tv.via`.
- TV (`PlayOnTvReceiver`): one relay long-poll per sync (`_poll`, `polling`): the household's + the profile ON SCREEN
  only (`PlayOnTv` filters `profileAccesses` by `getActiveViewerId`): each poll is ~72 requests an hour against the
  relay's per-address budget (SYNC_PER_HOUR 1200) and a home has several TVs behind one address. Each poll round runs
  `_relayLoop` again: a profile switch starts / ends the profile poll within one round (<= 50 s); before that a message
  from the old profile's sync is still checked below.
- Through a profile's sync, a message plays only while that profile is on screen (`viewerOnScreen`); else
  `PlayOnTvResult.otherprofile` (older phones read `failed`), the phone says "Switch {tv} to your profile first, then
  try again.", the TV a notice "{phone} wants to play for {profile}. Switch to {profile} first." (10 s apart). The TV's
  profile is never switched from a phone (it could leave a Kids profile or skip a locked profile's PIN).
- Not changed: the Wi-Fi path (its `st` tag is the household's: a phone on a profile sync alone pairs once there, as
  before) and Vesper Remote, which connects to the TV's Wi-Fi address only (no relay path for anyone: away from home it
  can't reach the TV, whatever the sync). No relay change.
- Tests: play_on_tv_profile_sync_test (7: both polls, A on screen plays, another profile refused + told, a sync gone /
  a profile switched to ends / starts its poll, phone with only a profile sync finds + reaches the TV, a TV on both
  syncs once via the household, the profile sync used when the household says closed), profile_share_test "Play on TV
  through Anna's sync" (2, on the local relay: accesses, the TV's label on her sync, her devices from the TV).
