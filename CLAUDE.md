# VesperTV — working notes for Claude Code

Read this first in any fresh session. It is the project's memory: what it is, how to build/ship it,
the rules that were learned the hard way, and every bug that has already been fixed (so it doesn't
get re-introduced or re-investigated).

## 1. What this is
Flutter **universal media player** for **Android phones, Android TV boxes (Formuler), Fire
Sticks, and Windows 10/11 PCs**: live IPTV (M3U + Xtream Codes, XMLTV EPG), the **Media Hub**
(user-added REST add-ons + the user's own **Jellyfin / Emby** server) and **Trakt / Simkl** watch
tracking. GPL-3.0, open source, always free, no ads, no tracking, bring-your-own sources (the app
ships no content).

- **Name:** VesperTV (formerly **NoXPlayer**; "NoX TV Player" in some UI text). Renamed in Oct 2026
  because "NoXPlayer" collided with a well-known Android emulator that had a malware scandal.
  "Vesper" = evening star; brand is **black + gold**, logo is a gold "V" with a four-point star.
- **Repo:** https://github.com/NoXqc/VesperTV (renamed from `NoXqc/NoXPlayer`; GitHub auto-redirects
  web/API/git/download URLs from the old name — **never create a new repo called `NoXPlayer`**, it
  would break those redirects for every old install and link).
- **Site:** https://vespertv.app (GitHub Pages from `docs/`, HTTPS enforced). DNS is at Cloudflare,
  4 `A` records (185.199.108-111.153) on the apex + `www` CNAME → `noxqc.github.io`, all
  **DNS only / grey cloud** (an orange proxy cloud breaks Pages' certificate issuance). `docs/CNAME`
  = `vespertv.app`. The old `noxplayertv.com` *marketing site* is gone, but **keep that domain registered** - it is still used by other infrastructure (details are in a private notes file on the owner's PC, outside the repo).
- **Community:** Discord https://discord.gg/nwb2mtYatk, Reddit r/VesperTV. **Downloader (AFTVnews) code: `1760256`**.
- **Package / identifiers deliberately NOT renamed** (renaming would orphan every install's data and
  break in-place updates): Android `applicationId` `com.nox.nox_iptv`, Dart package `nox_iptv`,
  Windows exe `VesperTV.exe` (was `nox_iptv.exe` until the post-3.53.1 build; CMake `BINARY_NAME`; `ProductName`/`CompanyName` in Runner.rc stay `nox_iptv`/`com.nox` because they name the user-data folder), signing alias `noxplayer`, SharedPreferences keys, cache names like
  `noxplayer_posters`. Only user-visible strings, icons, URLs and docs were renamed.

**The owner** tests on real devices and sends phone photos/screenshots of the TV. Most bugs only show
up on real boxes (weak CPUs, D-pad remotes, Fire OS quirks) — emulators/tests are not a substitute.
Keep replies short; make routine calls yourself; **confirm before anything destructive or
outward-facing** (deleting releases, force-pushes, posting). Only commit/release when asked.

**Two release channels (owner, 2026-11-21): weekly stable every Sunday + test builds (GitHub
pre-releases) in between.** The owner spends 40+ h a week on this beside a full-time job and asked for
help slowing down. **End every fix / feature report with where it goes**, one line: **→ test build**
(someone is waiting to try it, or it's risky), **→ Sunday's weekly update** (everything else), **→ hotfix**
(crash at launch, lost data, nothing plays, updater broken), or **→ box test** (only his box). Don't push
for mid-week releases; if he asks for a stable release on another day than Sunday, ask whether he means a
test build or a hotfix. Table, branches, versions and steps: `dev-notes/release.md` §0.

## 1b. No more Codex (owner, 2026-11-12)
The owner upgraded his Claude plan and dropped Codex: Claude does all the work, so don't offer to
hand tasks to Codex or write Codex prompts. All 157 `codex/*` branches were merged and deleted locally
that day. `AGENTS.md`, the `cdx` / `cdx-do` tags and the "cdx, …" entries in this file and HANDOFF are
history: read them as notes about past work, and treat any open `cdx-do` item as Claude's.

## 1c. Android and Apple together (owner, 2026-11-30)
Owner: "We need to be more efficient at adding things to Apple at the same time as we do android", and "double verify
apple builds to be compatible and not assume a android code will just work".
- **One codebase:** since 2026-11-30 the Apple TV branch (`claude/appletv-catchup`) is merged into main. Android, Apple
  TV, iPhone and computers all build from main; new work starts from main. Don't start another long-lived platform branch.
- **Every feature gets its Apple side in the same change.** Android plays through ExoPlayer (`PlaybackService`,
  `PlayerScreen`, `MultiviewScreen`, the vendored plugin's Java, app Kotlin); Apple TV, iPhone and computers play
  through media_kit / mpv (`DesktopPlayerScreen`, `DesktopMiniPlayer`, `DesktopMultiviewScreen`, `desktop_*` services).
  A change on one stack does nothing on the other. The report says what each platform got.
- **Never assume Android code works on Apple: double-verify every Apple build.**
  1. Gates (lib/utils/desktop_platform.dart): `isAppleTv` = tvOS only, `isIosTarget` = iPhone / iPad only,
     `usesMediaKit` = computers + iPhone + Apple TV. Apple TV's Dart VM also says `Platform.isIOS`: never use
     `Platform.isIOS` alone to mean "iPhone". Android-only MethodChannels (vendored plugin, Kotlin) have no handler on
     Apple: gate the call or catch `MissingPluginException`.
  2. tvOS is not Android TV: Siri Remote (Menu = Back, touch surface, held OK repeats, no number keys), its focus
     engine, a full-screen system keyboard (§10 text fields), safe area, `TvCanvas` scaling, the native video plane
     (`plane_video.dart`, `apple_tv_video_plane.dart`), App Store rules (`appStoreBuild`), no ADB (live log via
     pymobiledevice3, buttons via pyatv: dev-notes/apple-tv.md).
  3. Before calling an Apple build ready: analyze + tests, then the tvOS CI build (`gh workflow run tvos-build.yml
     --ref <branch> -f testflight=false`): Swift is only compiled there. Every push to main runs the iPhone and Mac
     builds (ios-build.yml, macos-build.yml): check they pass.
  4. Say what was only tested on Android.
- **Builds (owner, 2026-12-07): never an APK per feature or fix.** When 3-4 features are ready, ask him: "build one to
  test internally, cut a test release, or wait?" (he also asks "where do we stand" and decides). **One bigger Apple TV test build after 1-5 Android-tested
  features** (owner: an Apple TV build is 20-40 min, one per change isn't worth it), with the list of what's in it so
  he tests everything at once. Install on Game Room (atvloadly IPA URL, dev-notes/apple-tv.md "Sideloading") only when
  he says.
- **Two sessions as a team (optional):** one session on Android, one on Apple, each in its own worktree and named
  (`claude --name android` / `claude --name apple`, or `/rename`). They message each other by name (`@apple ...`):
  Claude Code's cross-session messaging (2.1.234+ on native Windows, on by default; `/peers` lists the sessions;
  setting `crossSessionInbound` accept / hold / refuse). Messages are plain text and never approve permission prompts.
  Split: the Android session builds the feature, the shared Dart and the APK, then tells the Apple session the branch;
  the Apple session writes the media_kit / tvOS side on that branch (after the Android session is done with it, or on
  a branch made from it) and makes the batched Apple TV build. Each worktree reads CLAUDE.md from its own branch:
  commit shared notes to main. Agent teams (one lead + teammates, `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`) exist
  too, but are experimental, and two teammates editing one file overwrite each other.

## 2. Start-here checklist for a clean session
1. `git pull`, then `git status` (ignore the untracked `*-windows-x64.zip` and
   `third_party/video_player_android/pubspec.lock` — local artifacts).
2. Machine facts (Windows PC): repo `C:\Users\aarse\NoXPlayer`; Flutter `C:\src\flutter`; JDK 17
   (JDK 21 for the native player tests: `C:\Program Files\Microsoft\jdk-21.0.13.21-hotspot`, not on PATH/JAVA_HOME);
   Android SDK `C:\Android\Sdk`; apksigner `C:\Android\Sdk\build-tools\36.0.0\apksigner.bat`;
   keystore `C:\Users\aarse\keystores\noxplayer-release.jks` via git-ignored `android\key.properties`
   (originals also on drive `E:\`). Files are CRLF here (autocrlf) — "LF will be replaced by CRLF"
   warnings are normal. `flutter pub get` dirties generated plugin files under linux/macos/windows —
   `git checkout` them before committing.
   **VPS** (NOX-VPS; login + details in the owner's private `C:\Users\aarse\VPS.md`, key auth from
   `~/.ssh/id_ed25519`, works from the Bash tool): runs the pairing relay + transfer vault (`tools/pair_relay/`, `pair.vespertv.app`)
   **and the owner's streams (Tuliprox) behind the same nginx** — back up first, `nginx -t`, then
   `systemctl reload nginx` (never restart). Deploy steps: `tools/pair_relay/README.md`.
3. Use Bash (Git Bash) or PowerShell. In Git Bash, **prefix adb commands that take `/sdcard`-style
   paths with `MSYS_NO_PATHCONV=1`** (it mangles them). Big multi-line heredocs sometimes break the
   Bash tool — write a script file with the Write tool and run that instead.
4. `flutter analyze` must report the baseline **16** info-level issues (no errors). Don't add new ones.
5. Check the current state of releases: `gh release list` (latest should be `1.0.39` unless noted
   in §13).

## 3. Layout (what matters)
- `lib/main.dart` — bootstrap + splash, layout choice (TV vs phone), welcome/add-playlist prompt for
  new users, Windows `window_manager` init, post-splash auto-resume of the last channel.
- `lib/screens/tv_home_screen.dart` — the whole TV UI (tabs, groups, live list, Timeline guide,
  Movies/TV Shows browse + hero, Windows Minimize/Close rows). Huge file, full of load-bearing
  comments. Read them.
- `lib/screens/player_screen.dart` + `lib/widgets/player_controls.dart` — Android/TV fullscreen
  player (primary row, chevron-revealed secondary row, quality/FPS/audio-channel badges).
- `lib/screens/multiview_screen.dart` — Multiview, 2 stacked or 4 (2x2) screens (remembered),
  connection-tip popup with "Don't show again", channel picker with group+search+EPG-now subtitle. Windows has its own `desktop_multiview_screen.dart`.
- `lib/screens/desktop_player_screen.dart`, `lib/services/desktop_mini_player.dart`,
  `lib/widgets/desktop_live_resume_hint.dart` — the **entirely separate Windows playback stack**
  (`media_kit`). Android uses `video_player_hdr` + `PlaybackService`/`PlayerScreen`. Changes to one do
  not affect the other; features must be built twice.
- `lib/services/playlist_manager.dart` / `playlist_session.dart` — per-playlist state, catalog
  loading, hidden groups/channels, backup-server failover. `playback_service.dart`,
  `epg_service.dart` + `epg_database.dart` (guide in sqflite), `catalog_database.dart` (sqflite), `storage_service.dart` (prefs/cache),
  `app_update_service.dart` (GitHub release updater). Transfer to another device:
  `cloud_transfer.dart` (internet, encrypted upload to the relay's vault — the main Send path) +
  `device_transfer.dart` (same Wi-Fi), UI `screens/settings/transfer_screen.dart`. Backup &
  restore: `services/backup_service.dart` + `android/.../BackupStore.kt` (Download/VesperTV via
  MediaStore; Windows Documents\VesperTV), UI `screens/settings/backup_screen.dart`; Transfer and
  Restore share `screens/settings/replace_setup.dart` (clear caches, import, exit).
- `lib/screens/settings/*` — Settings screens (Add Playlist is a 3-pane LokTV-style layout).
- **Media Hub** (code name Archive — files/classes/keys stay `archive_*`): `screens/archive_screen.dart`
  (tab), `archive_detail_screen.dart` / `archive_playback.dart` (play, series via
  `SeriesDetailScreen`), `services/archive_service.dart` (sources, rows, routing per source kind),
  `archive_api_service.dart` (add-on REST schema), `media_server_api.dart` (Jellyfin/Emby),
  `tracker_api.dart` + `tracker_sync.dart` + `watch_tracker.dart` (Trakt/Simkl: rows, read-back,
  scrobbling), `screens/settings/{archive_sources,media_server,trackers}_screen.dart`. Details in
  §10 "REST/JSON Add-on Architecture" and §13.
- Multiview extras: `services/multiview_sports.dart` (picker Live now / Sports),
  `widgets/game_channel_chooser.dart`, `widgets/auto_hide_overlay.dart` (tile name bar).
- `lib/screens/welcome_add_playlist_screen.dart` — first-launch "Hey beautiful Human" prompt.
- `lib/widgets/`: `poster_card`, `hold_to_activate`, `live_resume_hint`, `tv_menu_tile`,
  `mode_button`, `pin_pad`, `sidebar`, `epg_guide`, `roll_down_menu` (the black/gold menu that
  unrolls under a button: Media Hub row hold menu, groups column Playlists menu).
- Palettes: `lib/utils/constants.dart` (`cyberpunkPalettes`, `AppConstants.appName`),
  `lib/models/cyberpunk_palette.dart`, `lib/utils/tv_theme.dart`.
- `third_party/video_player_android` — **vendored, patched** ExoPlayer plugin (see §9).
- `assets/icon/` — logo sources; `gen_icon.py` regenerates all icons + the TV banner (§8).
- `docs/index.html` — the entire marketing site (single file) + `docs/assets/` screenshots (§8).
- `windows/runner/main.cpp`, `Runner.rc` — Windows runner (window title "VesperTV").

## 4. Build / check
- Native Robolectric tests (vendored player) need Java 21: from `android/`,
  `./gradlew :video_player_android:testDebugUnitTest -Dorg.gradle.java.home=<JDK 21>`.
  All 233 pass since 2026-11-07 (fixtures now stub `getCurrentTracks()` with `Tracks.EMPTY`
  and pick the event listener among VideoPlayer's three). Don't change signing/build secrets.
- `flutter analyze` — baseline **16** info issues, none errors. `flutter test` — `test/device_transfer_test.dart` (real LAN sockets).
- Android: `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk` (~68 MB).
- Windows: **kill the running app first** (`Get-Process VesperTV | Stop-Process -Force`) or the link
  step fails with `LNK1104: cannot open VesperTV.exe`. Then `flutter build windows --release`
  (output `build\windows\x64\runner\Release\VesperTV.exe`) and zip the **whole Release folder** as
  `VesperTV-windows-x64.zip` (the exe needs the DLLs/`data` folder beside it — a bare .exe will
  not run, which is why the site links the zip, not the exe).
- Windows build needs **`nuget`** on PATH since the in-app trailers (flutter_inappwebview_windows
  downloads WebView2 with it; `NUGET-NOTFOUND` = missing). Installed via
  `winget install Microsoft.NuGet` (2026-10-23). Android: the plugin is vendored (§9-style,
  `third_party/flutter_inappwebview_android`, proguard file fix).
- Only run `dart format` on files you edited (`dart format lib` reformats unrelated files).
- Don't launch the Windows exe from an automated PowerShell session to test it — it can show a blank
  white window there (proven unrelated to `window_manager`); the owner launching it normally works.

## 5. Signing (READ BEFORE BUILDING A RELEASE)
- `android/key.properties` + the `.jks` keystore are **git-ignored secrets**. Alias `noxplayer`.
  `storeFile` is an absolute path for that machine (Windows: forward slashes).
- If key.properties is missing/wrong the build **silently signs with the debug key** — that APK
  cannot install over a real install. Always verify:
  `apksigner verify --print-certs app-release.apk` → SHA-256 must be
  `c92a346ac5b6191a373b3572fa0fbd72abdd5f64db497bd321617b8cc4562431`.
- Never commit the keystore/passwords. Losing the key = existing installs can never update.
- Android requires `versionCode` (the `+N` in `pubspec.yaml`) to never go
  down, even if the visible version resets. Always bump N on every build you intend to install.
  (Stable **+422**, 1.0.39; native-surface beta **+425**; latest release 1.0.69 **+827**.)
  Since 2026-11-21 `version:` holds the **next** stable name (after 1.0.72: `1.0.73+N`); a test build
  (pre-release) is built with `--build-name=<next>-dev.<N> --build-number=<N>` (dev-notes/release.md §0.2).

## 6. Release workflow (details in `dev-notes/release.md` — read it before releasing)
Only release when the owner asks ("update the latest", "cut it", "fully release", `/cutr`). **Two channels
since 2026-11-21 (release.md §0):** the **weekly stable on Sunday** (a new normal release, Latest: Android +
Windows + Linux, announced in the release channel) and **test builds** (`/cutr test`: GitHub pre-release tagged
`<next>-dev.<N>`, Android, offered only on Settings > Check for Updates > Update channel: Test builds,
announced to testers via `DISCORD_TEST_WEBHOOK` when set). Hotfix = the only mid-week stable (§0.4).
Weekly outline: `pubspec.yaml` `<ver>+N` (versionCode `+N` must always rise) → `flutter analyze` → build APK +
verify signature (§5) → build Windows + zip → **commit & push first** → `gh release create <ver> --target <sha>
--latest … app-release.apk VesperTV-windows-x64.zip` → make sure the tag equals HEAD → move `stable` to it →
Linux + Mac: `gh workflow run linux-flatpak.yml`, `linux-build.yml` and `macos-build.yml` with `--ref main -f
release_tag=<tag>` → verify
downloads/hashes, the OLD `NoXqc/NoXPlayer` redirect links and AFTVnews code `1760256`. The Stable updater offers
any *different* tag (`_isDifferent`) except to a test-build install (newer only); never leave two `.zip`/`.apk`
assets on a release.

## 7. Test devices (details in `dev-notes/devices.md`)
**Main box since 2026-11-13: Homatics Box R 4K Plus `10.0.0.64:5555`** (owner: the Formuler is gone; its notes below are history).
Formuler Z11 Pro MAX `10.0.0.46:5555` (IP changes; was `192.168.1.46`), Fire Stick 4K Max (AFTKM) `10.0.0.26:5555` (2026-10-27; was `192.168.1.33`, USB `G072JN0733471CJ6`). Install with `adb install -r` after verifying the signature. Not rooted: no run-as on the Formuler, but `adb logcat` works (Flutter `print` shows as tag `flutter` even in release). **Don't drive the owner's Formuler over adb to debug** (owner, 2026-10-15) — add temporary on-screen debug output and ask for a photo, or use the Fire Stick when he hooks it up. The sidebar's bottom row is "Exit VesperTV" since 2026-11-05 (a plain full exit; it was "Disable and exit", which disabled every playlist); Back > Exit is a warm exit (`services/app_exit.dart`, moveTaskToBack). Hold-Select via adb needs `input swipe X Y X Y 1800`, not `--longpress`. The owner keeps the Formuler on **Dark / Gold**.

## 8. Branding & website (details in `dev-notes/branding-and-site.md`)
Brand = black + gold, gold "V" + star logo. Launcher icons + TV banner come from the rendered gold logo `assets/icon/logo_source.png` (owner, 2026-11-12): `python assets/icon/gen_from_logo.py` then `dart run flutter_launcher_icons` (`gen_icon.py` = the old drawn mark). Default Platinum theme accent = gold. Site is the single file `docs/index.html` (carousel, hero sky). Fire OS keeps old launcher icons after updates — known, unfixable in-app.

## 9. Vendored ExoPlayer plugin
`third_party/video_player_android` is a patched copy of `video_player_android` **2.12.2** (matches
what `video_player_hdr ^1.2.0` resolves to), wired in through `dependency_overrides`. Patch adds
`org.jellyfin.media3:media3-ffmpeg-decoder` with `EXTENSION_RENDERER_MODE_ON` (was PREFER until
`dbc88fc` — PREFER software-decoded plain AAC) plus a context-less `AudioSink` (so `setVolume`
works, no HDMI passthrough) in `PlatformViewVideoPlayer.java` **and** `TextureVideoPlayer.java`,
fixing silent **AC3/E-AC3 5.1** audio on boxes without a licensed Dolby decoder. Also patched:
Multiview-only buffer sizes + 4 s stuck-playing detection (`TextureVideoPlayer`), in-place
error/ENDED/frozen-video recovery (`ExoPlayerEventListener`, delayed + frozen-video watchdog only for
texture players), and **`VideoPlayerPlugin.createForTextureView` forces the SurfaceTexture-backed
producer** (`FlutterRenderer.debugForceSurfaceProducerGlTextures`) — the ImageReader producer
ignores the decoder's crop rect, which showed 720p Multiview tiles with a green area on a Fire Stick
(MTK). Only safe while Impeller stays off (Skia/GL). Also added (1.0.18): **`SubtitleBridge.java`**
(MethodChannel `vespertv/subtitles` + EventChannel `vespertv/subtitles/cues`, attached in
`VideoPlayerPlugin.registerPlayerInstance`) — lists/selects embedded text tracks and streams cue text;
every player starts with text tracks disabled. Added in 1.0.24: **live closed captions**
(`HttpVideoAsset.liveCaptionExtractors`: `DefaultExtractorsFactory.setTsSubtitleFormats(CEA-608)`,
so every .ts stream lists a "CC" track, empty when the channel has none; `SubtitleBridge` flags it
`cc`), **decoder fallback** (`setEnableDecoderFallback(true)` in both players), and
`VideoPlayer.dispose` **removes its listener before `release()`**: a 4K release on the Fire
Stick passes ExoPlayer's 500 ms timeout, and the error recovery then re-prepared the released
player on the main thread (an ANR was seen once). **If `video_player_hdr` or its constraint
is ever bumped**, re-sync the vendored copy to the new version and re-apply all of these patches
plus the gradle dependency line. Migrating to `media_kit` on Android was researched and
rejected (HDR + Android-TV hardware-decode risk). Also patched (1.0.27):
`ExoPlayerEventListener.describeCause` appends `[HTTP 404 Not Found] [ERROR_CODE_…] cause: …` to
the error string; Dart reads it (`httpStatusFromPlaybackError`) and the player's error screen
always shows the details (owner: show any error so user photos can be diagnosed).
Added in 1.0.31 (**Data pool**): `StreamStats.java` (a `TransferListener` counting network bytes,
set by `HttpVideoAsset`), `StatsBridge.java` (MethodChannel `vespertv/stats` → nowMs / bytes /
rendered / dropped frames), `VideoAsset.streamStats()`, `VideoPlayer.streamStats`, and
`videoPlayer.streamStats = videoAsset.streamStats()` in both `VideoPlayerPlugin` create methods.
Uses `android.util.LongSparseArray`; new classes need `@OptIn(markerClass = UnstableApi.class)`.
Next release: **`ExoPlayerEventListener`** gives up on HTTP 404/410 at once (`isGoneError`) and after
3 failures in a row without reaching READY (`consecutiveErrors`); the 10 s window alone never fired
when each attempt took ~6.5 s to fail (endless spinner on a dead Media Hub link).
Unreleased (`+397`): **restart-loop cap** (`restartLooping`, main platform-view player only via
`capRestartLoops`; Multiview tiles keep recovering): more than 6 in-place restarts in 60 s of any
kind (errors, BEHIND_LIVE_WINDOW — never counted before — live ENDED, frozen video) even with READY
in between → `stop()` + error `[RESTART_LOOP n in 60 s: reason xN]`. Dart
`PlaybackService._watchRestartLoop` logs it (native restarts never reach Send log otherwise), shows
Reconnecting..., waits 3 s and runs `reloadCurrentChannel` once per channel per 2 min; else the
error screen. User video: guide preview flashing after Back from full screen until a channel change.
Test +991 (2026-11-24): **`LiveFreezeGuard`** (`lib/services/live_freeze_guard.dart`, main player, Android):
a live picture stuck 3 s while it plays with >= 1 s buffered (timestamps jumped: a server switch or a
reopened source, a provider encoder restart; Homatics held every frame, sound on) → Pause/Play, still
stuck 3 s later → `reloadCurrentChannel`, at most 2 reloads per 5 min. Only after the channel showed
frames (radio / starting never), not paused / buffering / catch-up / background / during
`watchSourceSwitch` (which nudges itself, also after a Tuliprox 502 "returned to current member"). Log
`LiveFreeze:`. +995: also no frame for 10 s with < 1 s buffered while >= 2 MB arrived (`bytes` stat) = a reload
(the player waiting for good on one silent track: "Target buffer size reached with less than 500ms").
Added in 1.0.34: **`BufferBudget.java`** — on devices under 2.5 GB RAM (or `isLowRamDevice`),
`setTargetBufferBytes` 64 MB in `PlatformViewVideoPlayer` and 32 MB in `TextureVideoPlayer` (the
time limits alone let a 4K remux fill ~140 MB of Java heap; the Fire Stick ran out of memory).
Test +476 (cdx, 2026-10-27): **`OnDemandLoadControl.java`** wraps the main
player's existing load control. Dart explicitly enables it for non-transient
movies/episodes (`VodBuffering`, `Channel.isLive`); post-seek reserve5s,
depletion/rebuffer reserve10s, unchanged byte-budget escape/min/max/back buffer.
Live and texture policies are unchanged. **`VodPlaybackTrace.java`** adds bounded
credential-free state/buffer/audio-underrun telemetry for5min after configure/seek.
The owner's +475 stutter recovered without a restart; buffer starvation versus
audio stalls remains unconfirmed. See `dev-notes/vod-seek-buffering.md`.
Unreleased: **`AudioPassthrough.java`** (MethodChannel `vespertv/audio`, `setPassthrough`) — opt-in
HDMI passthrough: `PlatformViewVideoPlayer.buildAudioSink` gives `DefaultAudioSink.Builder(context)`
when on (AC3/E-AC3 Atmos/DTS to the receiver, app volume no longer applies); otherwise the
context-less sink above. Multiview tiles never pass through. Since PR #12 (corporate-gadfly, issue #9,
2026-11-22) the Compatibility video main player does too (`AndroidVideoPlayerOptions.allowEncodedAudio`,
`TextureVideoPlayer`): Fire OS 6 sticks are on Compatibility video by default and their Dolby E-AC-3 decoder
gives stereo, so 5.1 there needs passthrough. A passthrough player is never handed into Multiview
(`PlaybackService.canHandOverToMultiview`: it reopens as PCM). Notes: dev-notes/six-channel-audio-investigation.md.
Unreleased (2026-11-25, `claude/dts-software`): **`DtsSoftwareDecoders.java`** - `setMediaCodecSelector` on both
players: DTS / DTS-HD (`audio/vnd.dts`, `.hd`) never get a platform decoder while FFmpeg (`dca`) decodes them. Amlogic
firmware lists DTS decoders without the licence library behind them: silent DTS on an onn 4K Pro (LOG-33PC25). DTS:X
profile 2 / DTS Express keep the box's; passthrough never asks the selector. `DtsSoftwareDecoders.TrackSelector` (both
players' track selector) ranks such DTS as the box's hardware decoder did: media3 puts hardware before channel count, so
a software DTS 7.1 lost to an AC3 2.0. Same note, section "DTS on Amlogic boxes".
Unreleased (2026-11-09): **`MatroskaAtmos.java`** (`HttpVideoAsset` wraps the extractors factory):
MatroskaExtractor never flags Atmos (only TS frames and MP4's dec3 do), so Media Hub MKVs showed
"E-AC-3 5.1". An MKV E-AC-3 track's first frame goes through `Ac3Util.parseAc3SyncframeInfo`; JOC
= codecs `ec+3` (MIME stays `audio/eac3`, so decoding/passthrough don't change; Dart's `isAtmos`
reads it). The format waits for that frame like the TS reader's. The wrapper must forward the
factory's subtitle setters or MKV subtitles break. TrueHD too (owner, 2026-11-09): the first frame's
major sync, 4+ substreams and substream_info bit 7 (16-channel presentation, as MediaInfo reads it)
= codecs `truehd-atmos`, which `VideoPlayer.audioCodec` passes to Dart. `MatroskaAtmosTest` (12).
Test +993 (2026-11-24): **`TsSplice.java`** (`HttpVideoAsset`: `TsSplice.wrap(MatroskaAtmos.wrap(...), stats)`,
wraps `TsExtractor`, live input only = no length; files pass through). A splicing server (Tuliprox failover
switch / reopen, provider encoder restart) starts the next source at a new PAT/PMT + keyframe with its own
PIDs and timestamps (Tuliprox aligner.rs: versions continued, discontinuity flag, NO PID/PTS rewrite);
media3's single-PMT TsExtractor reads PAT/PMT once and keeps one time base: a jump back moved the audio clock
while decoded frames waited (picture still, sound on, as long as the jump: 14-19 s on the owner's Homatics),
other PIDs were never read. `FilterInput` hands the reader whole checked packets; `ProgramFollower` follows
PAT/PMT (CRC-checked, single program, single-packet sections) and maps a new program's streams onto the first
PMT's PIDs by resolved stream type in order (others -> 0x1FFF; packets of a new PAT dropped until its PMT);
+994: a type with no match (another codec: owner's HEVC -> H.264 pick froze picture then sound on 993) =
`SPLIT`: the old reader gets END_OF_INPUT at that PMT (flushes), a fresh TsExtractor (`freshTs`, same factory
setup) starts there with the program's PAT copied in front, `Rejoin` maps its n-th track of a type to the first
reader's (extras discarded; endTracks/seekMap ignored), the renderer swaps decoders on the new format;
`Timeline` keeps A/V times continuous: one shared offset, a jump = back from the track's last sample (audio 1
s, video 1.5 s; after a program change 0.25 / 0.6 s) or ahead of the newest sample of any track (5 s / 1.5 s),
continued at newest + one sample; a track still on the old offset keeps it for samples that continue it.
`StreamStats.tsSplices/tsJumps` -> StatsBridge -> Dart `LiveReconnectLog` "TsSplice: N source switch(es), M
time jump(s)"; native log tag `TsSplice`. `TsSpliceTest` (10, incl. stock media3 jumping back / losing other
PIDs). Native suite 281 (JDK 21 at C:/Program Files/Microsoft/jdk-21.0.13.21-hotspot).
Unreleased (2026-11-12, `claude/live-subtitles`): **`SubtitleBridge` picture subtitles** — DVB (European live
channels), PGS and VobSub tracks are listed (`image`) and their bitmap cues go to Flutter as PNG bytes + place
(`images` in the cue event; `SubtitleOverlay._pictures`). `mimeOf`: subtitles parsed during extraction say
`application/x-media3-cues` with the real format in `codecs`. (Automatic subtitles from the sound, on-device
sherpa-onnx through an `AudioTap` processor, were tried in +740 and scrapped by the owner the same day: too
inaccurate. Recoverable from commit c18de49.)
Unreleased (2026-11-21, +956): **`ReadAhead.java` + `ReadAheadDataSource.java`** - big movie files
(40 Mbit/s+, armed from Dart `VodStallLog` via StatsBridge `setReadAhead`) download over up to 3
connections when one is slower than the file, into a 64 MB memory ring (a 4 GB ring FILE was tried
first: the Homatics read it back from flash at 6 MB/s); `HttpVideoAsset` wraps progressive files,
`VideoPlayer` releases it. Details: `dev-notes/read-ahead.md`.
Unreleased (2026-11-22, +958, `claude/drm-clearkey`): **`StreamDrm.java`** - M3U `#KODIPROP` DRM (ClearKey keys,
Widevine / PlayReady / ClearKey license servers) arrives as the reserved header `X-VesperTV-DRM` (Dart
`StreamDrm`); `HttpVideoAsset` removes it before any request, sets `MediaItem.DrmConfiguration` and a
`DrmSessionManagerProvider` (`LocalMediaDrmCallback` for playlist keys). Details: `dev-notes/drm.md`.
Unreleased (2026-12-05, `claude/sub-sync`): **`SubtitleDelay.java`** - Subtitle sync: both players' `buildTextRenderers`
give the stock `TextRenderer` (final) inside a `ForwardingRenderer` that hands it every position minus a static delay
(`SubtitleBridge` `setSubtitleDelay`, ±10 s, positive = later; one value for every player like `AudioDelay`). The renderer
is built with no looper and `Shown` relays its cues to the player's output on the app thread, so a later delay can take
off a timed cue that now starts after the position (CEA-608 keeps its text). `SubtitleDelayTest` (9). dev-notes/features.md.
**Licensing (2026-11-26, owner):** Flutter's original code here is BSD (`LICENSE`); VesperTV's own files and changes are GPL-3.0 (`LICENSE-VESPERTV.md` in the folder). A new file starts with `// Copyright (C) 2026 VesperTV contributors` + `// SPDX-License-Identifier: GPL-3.0-only`; a Flutter file you change gets the `// Changed by VesperTV contributors` lines under Flutter's header (keep them on a re-sync).
**Recording (1.0.32) is NOT in this plugin** — it is app-side Kotlin (`RecorderService.kt`,
`RecorderScheduler.kt` in `android/app/.../nox_iptv/`), so a plugin re-sync doesn't touch it.

## 10. Hard-won rules (don't re-learn these)
- **cdx, 2026-10-29: Moving a focused widget between containers can skip scope
  focus callbacks.** Sports Mode league reorder crosses between the top row and
  sidebar using the same FocusNode. Derive sidebar visibility from focused-entry
  membership and reconcile parent Back/last-entry state after layout; cached
  scope focus alone left the selected league hidden (or the rail stuck open).
- **Release-safe focus keys (cdx, 2026-10-27):** `FocusNode.debugLabel` is always
  null in release builds. Never derive widget keys, IDs or behavior from it.
  Media Hub +473 used `ValueKey(node.debugLabel!)`: controls became ErrorWidgets
  and D-pad could not enter cards, despite passing debug widget tests. +474 uses
  explicit stable control IDs; regressions clear diagnostic labels before rebuild
  and enter the grid through the wrapped TV connector row.
- **M3U playback type (cdx, 2026-10-26):** use `channel.isLive`, not
  `Channel.isLiveId(channel.rawId)`, whenever the Channel exists. M3U Movies/TV Shows
  use group-title classification but ordinary tvg-id/ch_N identifiers: those IDs alone
  look live. `onDemand` stores catalog type without renaming IDs; parser, legacy M3U
  cache restore and recent-history restore apply the same group rule. Xtream live groups
  are never reclassified by their names. Since 2026-12-06 (`M3uParser.tabOf`) a live link (.ts / .m3u8, `/live/`,
  Xtream's `/user/pass/<id>`) in a movie / series group stays in Live TV unless it plays a file or
  the name is an episode (LOG-YJRPX8). Never infer VOD from controller duration.
- **Cold-start splash is deliberately slow (~20-25s with a big second playlist).** Entering the UI
  early lets remote input crash weak boxes. Do not cap/shorten it (`_bootstrap` in main.dart).
  The time is the catalog pre-load + `_waitForCategoriesToSettle`, not a timer (floor 2.6 s).
  Re-asked after the SQLite EPG (2026-10-18): owner chose to **leave it as is**. Since 1.0.31
  there is an **opt-in, device-only Fast startup** (Settings > General > Startup,
  `AppPreferences.fastStartup`): the splash loads Movies/TV Shows for at most 3.5 s, then the UI
  opens and the rest loads behind it (owner timed Formuler 30 s → 4 s, Fire Stick 4K 14 s → 5 s,
  stable). **On by default since 1.0.51+541 (owner, 2026-10-31: tested on several devices, they handle it);** an explicit user choice is kept. Never transfer it. The
  Android last-channel auto-resume after the splash was once removed (decoder start + the old ~25 s
  EPG decode made cold start sluggish); since the SQLite EPG it's back, **on by default** behind
  Settings > General > Startup: "Resume last channel in full screen" or "…with the guide open"
  (plays in the preview box / Windows mini player); at most one on, both off = nothing plays
  (Android shows the "Hold > to resume" pill). Both platforms honor it (Windows used to always
  resume full screen). Settings > General > Tabs can hide Movies/TV Shows (`AppPreferences
  .hideMoviesShows`: tabs column and search).
- **D-pad focus:** default directional traversal is unreliable across differently shaped columns/
  rows — use explicit dispatch (`_moveColumnFocus`, the Timeline guide's own Up/Down/Left/Right,
  one `FocusScopeNode` per zone + `CallbackShortcuts`). No per-row `FocusScope`. Any programmatic
  scroll uses `jumpTo`, never `animateTo` (caused an ANR-length freeze on a big list). Pause periodic
  timers when covered (`RouteAware`). Remote "hold Select" = `HoldToActivate`; `InkWell.onLongPress`
  is touch-only.
- **Frame cost on weak boxes (2026-11-12, Homatics +740..+745, measured with the `Frames:` Send-log
  line: 100+ frames or 5+ frames of 33 ms in 10 s).** (1) Never leave a repeating AnimationController
  running when its widget is gone: the splash pulse ticked for the app's whole life and redrew every
  screen ~60 times a second with nothing changing. (2) A Theme built in `build` must come back equal:
  `RefinedFinish.apply` memoizes (its button styles hold closures), or `Theme` rebuilds everything under
  it (a 1.2 s frame per group change). (3) Per-D-pad-step state (guide focus `_guideFocus`, live list
  `_liveListFocused`) lives in a ValueNotifier, never a TvHomeScreen setState. (4) The transparent
  Flutter view of the native video surface is a TextureView again by default since +789 (Advanced >
  Device fixes > Draw the menus inside the app window, `flutter.vesper_ui_texture` in
  `MainActivity.getRenderMode`). The SurfaceView mode (+745..+788, chosen when texture mode's Android
  frames took 61 ms) put the menus on their own layer, which the Homatics' GPU blended (dumpsys
  SurfaceFlinger: CLIENT): at 4K HDR10 output frames showed half-drawn (black lower part, jagged edge).
  As a TextureView: video + window both DEVICE, Flutter raster 17-26 ms, Android frames 23 ms median.
  Check `dumpsys SurfaceFlinger` for a CLIENT layer before changing it back. (5) Side-column
  scrolls jump (`_ensureVisible`); columns and the background are separate RepaintBoundaries.
  (6) Channel logos decode at their box size (`memCacheWidth` only: with a height too, Flutter's exact
  resize stretched wide logos into squares); full-size logos filled the image cache and re-decoded on
  scroll. (7) `_SlideSteadyWidth` (TV): during a column slide the live list / guide keeps one width,
  clipped, and takes the slot's width when it lands: one layout per slide, not one per frame (+746).
  (8) `withTvThemeIfNeeded` (Sports Trak, the player, Search, title pages, Settings pages) builds its
  theme once per palette + finish (`tvThemeFor`): its button styles hold closures, so a theme built per
  build never compared equal and RefinedFinish.apply's memo missed (+764). (9) Sports Trak: a step
  between cards / guide rows / feed rows bumps `_heroTick` (hero, team glow, selected row), never a
  SportsScreen setState; the 30 s poll skips its rebuild when scores, clocks and channels are unchanged
  (`_gamesSig`, `_matchesSig`); the RedZone pill breathes 3 times, then only while focused.
  (10) Focusable cards / rows built on InkWell / ListTile get their own layer and Material (`InkLayer`):
  their focus ink was painted by the nearest Material (a whole page or panel). (11) `GlassBlur`
  (refined_finish.dart): over Multiview's moving tiles, live blurs are off (`BackdropFilter.enabled`) and menu
  animations are instant (`GlassBlur.motion`): on the Homatics, 2 x 1080p60 native tiles leave each UI frame
  45-59 ms. (12) A hidden player bar must not follow the 100 ms position (`PlayerControls.active`).
  (13) No always-on BackdropFilter over a page that animates: blur the picture once, small
  (`SettingsBackdrop.blurred`; Who's watching's panel glass, +773). (14) A page whose only catalog state is a
  star `context.select`s it (`PlaylistManager.favoritesVersion`, `isChannelFavorited`): the catalog warm-up
  notifies up to every 400 ms, and a root `context.watch<PlaylistManager>` rebuilt the movie / show pages,
  Expand catalog and Search on each (+774). `select` asserts inside a LayoutBuilder: select in `build`.
  (15) Hold menus / roll-downs (`showGlassMenu`, `showRollDownMenu`): the glass is the page captured
  small and blurred ONCE on open (`GlassFrost`), never a live BackdropFilter; rows (`TvDialogOption`)
  sit on an `InkLayer`; `GlassMenuSurface` without a menu's capture (a page using it, Sports Trak's Pick the channel) draws a darker fill, never a live blur (110-130 ms frames, 2026-11-21); Refined finish's focused-row glass (`MinimalGlassFocus`: group rows, TvMenuTile,
  ModeButton) is a tint, not a blur (Home row menu photo, +782). (16) Home's backdrop cuts instead
  of crossfading while the mini player plays on the native surface: the two full-screen fading
  pictures + the video's memory traffic gave half-drawn frames (black lower half, jagged edge) on
  the Homatics; not HWC (Disable HW overlays didn't help), one decoder only (+783). The deeper cause
  was the menus' own SurfaceView layer being GPU-blended: see (4) (+789). (17) A computer keyboard's
  Esc / Backspace = Back through `DesktopBackKey` (a late key handler calling the root navigator's
  `maybePop`): a screen that handles Esc itself wins, and a `PopScope` decides. A page with custom
  back logic must route it through its PopScope (`DesktopPlayerScreen` is `canPop: false` ->
  `_handleBack`, or a live channel was dropped instead of handed to the mini player).
  Measured 2026-11-13 with `Frames:` over adb logcat (Settings, Multiview); an audit agent's list in HANDOFF.
  (19) **Full-screen gradients are expensive on the Homatics: bake them** (2026-11-21, measured with temporary layer
  switches in Sports Trak's Pick the channel, `Frames:` avgRaster): all layers 50 ms; without the team-colour glow (two
  full-screen LinearGradients) 30; without the Settings wallpaper backdrop (radial gradient + scaled picture + 50 % dim)
  37; without the panel shadow 45; without the league logo 50; all four off 7. `widgets/baked_backdrop.dart`
  (`BakedBackdrop`): decorations painted once into a 1/8-size image (`toImageSync`, cached by layers + size, shared),
  drawn stretched with FilterQuality.low; `SettingsBackdrop` bakes the dim into its 160 px wallpaper and skips the hidden
  gradient. Result: 24 ms. Any new full-screen gradient behind a page: use BakedBackdrop.
  (20) **Frost: the backdrop and the still glass panels on it are one picture** (2026-12-15, box 1306: guide step p90
  Frost 17 -> 13 ms, Frost + Refined 20 -> 15; the box's GPU pays per blended full-screen layer, not CPU work).
  `widgets/frost_bake.dart`: a TV home panel is `FrostGlass(bake: true)`; the picture is made only after the panels held
  still (600 ms + a second look 150 ms later), never on a press, and made again when the layout signature in
  TvHomeScreen's build changes. New TV home state that moves a panel goes into that signature. Panels go in cut by their
  parents' clips (a clipped-away column showed as a ghost strip). Android only (`FrostBake.supported`); Apple /
  computers draw the plain panels. Compare looks on ONE build in one session (Frost off / on), warm, never against an
  older build's run. Details: dev-notes/frost-theme.md.
  (18) **The TV screen does not watch PlaylistManager** (2026-11-18, +838..+847): it listens and rebuilds on the
  TV tab only when `PlaylistManager.liveViewSignature()` changes (live lists, hidden, edits, merges, own groups,
  viewer, groups + order, channel order (`PlaylistSession.channelOrderVersion`), playlists, favourites (starred groups
  too) + their order and sort, error); the browse tabs rebuild on every change as before. The
  Movies / TV Shows warm-up notified every few hundred ms for minutes on big playlists and each rebuild cost
  300-850 ms on the Homatics. **New PlaylistManager state shown on the TV tab must go into liveViewSignature** (or
  read with its own `context.select`, like `_TvTopBar`'s spinner), or the TV tab won't update. Group counts there
  use `liveGroupCountShown` (recount only when the live inputs change, `liveCountsShown` repaints the column);
  `PlaylistSession._liveChannelsOfGroup` indexes live channels by group (a group change scanned ~27k channels per
  playlist), Favourites uses it too. Send log: `Frames: ... parts(max/total ms)` names the slow part (`TimedSubtree`,
  `PerfDiagnostics.part`), `LiveView: changed [...]` says what rebuilt the TV tab. Details: dev-notes/tv-guide-speed.md.
- **Never declare an accessibility service in VesperTV itself (2026-11-24):** Play Protect blocks such a sideloaded APK
  outright (no Install anyway). The service lives in the "VesperTV remote buttons" add-on (`android/remotebuttons`,
  `RemoteKeysLink.kt`; dev-notes/remote-buttons.md). Same for SMS / notification-listener permissions.
- **Buttons the box keeps (2026-11-12, +751/+752).** Firmware can take remote buttons as Android "global
  keys" before any app: on the Homatics TV (KEYCODE_GUIDE 172), YouTube / Prime / app button
  (KEYCODE_NES_SHORTCUT_04/02/08 = 5118/5116/5122) and Settings (176) go to `com.nes.tvglobalkeyhandler`;
  Netflix is handled inside WindowManager and can never be caught. `RemoteKeyService` (an accessibility
  service the viewer turns on, Settings > Remote buttons links to it) sees keys first and, while VesperTV is
  on screen, hands it GUIDE, the viewer's learned buttons (`RemoteKeys` sends their Android key codes) and
  any button while Settings learns. It takes the release of every press it took (the firmware acts on the
  release) and makes its own key repeats (a taken key gets none, holds need them). A sideloaded app's
  service is an Android 13+ "restricted setting": App info > allow restricted settings, or
  `adb shell appops set com.nox.nox_iptv ACCESS_RESTRICTED_SETTINGS allow`. From Git Bash,
  `settings put secure enabled_accessibility_services a/b:c/d` needs `MSYS_NO_PATHCONV=1` (the mangled value
  dropped the Homatics' Monet launcher service once); keep other apps' entries in the list.
- **Fire OS's on-screen keyboard swallows the physical Back button — known, unfixable limitation.**
  Confirmed via a raw `getevent` capture (clean `KEY_BACK`) plus Flutter-side logging of
  `logicalKey.keyId`: pressing Back on a Fire TV remote while the on-screen keyboard has D-pad
  focus never reaches the app as Back/Escape/browserBack at all. Fire OS's own keyboard overlay
  intercepts it first and resynthesizes it as ordinary keyboard-internal D-pad navigation
  (arrowRight/arrowDown moving the on-screen selector) immediately followed by a synthetic
  `numpadEnter` — indistinguishable, by the time Flutter sees it, from the user genuinely
  navigating the keyboard and pressing Enter on purpose. That synthetic Enter is what fires
  `TextField.onSubmitted`/`TextInputAction.next`, advancing focus to the next field instead of
  closing the keyboard. No app-level fix exists. A Formuler box does not have this problem (Back
  closes its keyboard normally).
- **Text fields on a TV box go through `TvTextFieldGate` (`widgets/tv_text_field_gate.dart`,
  1.0.24):** the field stays `readOnly` (no keyboard) until OK, so the D-pad can pass over it.
  A plain `TextField` raises the keyboard as soon as it's focused: on Fire OS that took the
  remote, and Back then cleared all focus. Never reopen the keyboard on Enter/numpadEnter,
  because Fire OS sends a numpadEnter when Back closes its keyboard (Add Playlist and the Sports
  picker did that, so Back reopened the keyboard forever). The keyboard also never follows Next
  into the next field: Fire OS reports Back as that same Next action, so it can't be told apart
  (tried, 2026-10-19: Back walked field to field). A new field on TV: wrap it, and give
  its `onSubmitted` a focus target. **Every** field is gated since 1.0.26 (EPG matching, channel
  linking, TMDB key, profiles, backup-server dialog were the last — Fire TV user report);
  dialogs/pickers without a node use `FocusNodeOwner`. `test/tv_text_field_gate_guard_test.dart`
  fails the build on any ungated `TextField`; a deliberate exception needs a
  `// tv-text-field-gate: exempt — why` comment (Timeline filter, Windows Multiview picker).
  **Arrows on a gated field move focus on TV (1.0.35):** once a field has a cursor (typed in once),
  EditableText's arrow actions moved the cursor and consumed the key even read-only with the
  keyboard closed (Flutter's text-field fallback for arrows is "stay") — the long-standing "stuck in
  the search field". The gate overrides `ExtendSelectionVerticallyToAdjacentLineIntent` /
  `ExtendSelectionByCharacterIntent` with `focusInDirection`, deferred a microtask and skipped if
  focus already moved: Flutter delivers the key to the field even after a `HardwareKeyboard`
  handler handled it (Add Playlist's `_handleFieldEscapeKey`), and that handler must win.
  `test/tv_text_field_gate_test.dart`. Those overrides are enabled only while the field itself has focus
  (`_FieldArrowAction`): they also cover buttons inside the field (clear X, password eye), where an always-enabled
  one swallowed the arrow (Settings search, 2026-11-27). **Apple TV (2026-11-22):** the system keyboard is a full-screen
  page that has the remote to itself, and Menu closes it without telling the app (no inset, no Back,
  the input connection stays open), so the gate stayed "typing" and Down moved the cursor: Search
  results were unreachable (Mycue66, TestFlight 954). On Apple TV only (`_fullScreenKeyboard`): an
  arrow reaching a typing field ends typing in the HardwareKeyboard handler; `isEditing` is always
  false (screens' own field handlers registered before the gate's, like Add Playlist's, take the first
  Down); Menu pops the page at once; the app going to the background keeps typing (Siri dictation,
  unconfirmed: `TextGate:` Send-log lines). Never on Android: Gboard forwards cursor arrows while up.
  **Android, a keyboard with no inset (2026-12-05):** Google TV's floating Gboard reports no size and Back closes it
  without telling the app; an arrow reaching a typing field then asks Android (`keyboardShown` on the device_type
  channel = the window's IME insets source visibility, Android 11+): hidden = typing ends and the arrow moves focus
  (`_checkClosed`). Not on Fire OS (Back drops focus there); unknown (older Android) = as before.
  **A gated field shows whole when focus comes to it on TV (2026-12-05):** Flutter's D-pad traversal reveals only the
  focused node's own box, a field's line of text, so a field reached with Down stayed cut (border, label) at a scrolling
  panel's edge; a plain `requestFocus` reveals nothing at all. The gate calls `revealOnScreenSoon` (utils/reveal_on_screen.dart)
  on focus; a screen moving focus to a button with `requestFocus` reveals it the same way (Debrid accounts' and TMDB's Save).
  Text under a list's last control never gets focus: floating panels wrap their body in `RevealListEnd`, which shows the
  list's end when the remote reaches that control (Dispatcharr / Online subtitles notes, 2026-12-05).
- **Sports Trak, Settings and Search keep a background live channel playing** (owner reverted the
  1.0.24 parking on all three, 2026-10-20). Movies/TV Shows/Media Hub still park it
  (`_parkLiveChannel`). The parking was added because the video stayed on screen over those pages
  on some Fire TV sticks (newer sticks on an older Fire OS build; not on the owner's updated 4K
  Max). Fix = opt-in **Settings > General > Background video** (`AppPreferences
  .hideVideoOnSports`, device-only): `_pushOverLiveVideo` removes the picture's platform view
  while the page is open, stream + sound keep going. Don't re-add the parking.
- **A `Focus(onKeyEvent: …)` wrapper around focusable children must be `canRequestFocus: false,
  skipTraversal: true`.** A plain one is itself a focus target: D-pad traversal landed on
  Multiview's invisible grid-sized wrapper instead of the next tile and the remote looked stuck
  (Fire Stick, 1.0.26 header overlay).
- **A plain focusable widget (not a text field) competes with Flutter's own default directional
  traversal — `HardwareKeyboard.instance.addHandler` loses that race.** `add_playlist_screen.dart`'s
  `_handleFieldEscapeKey` reliably overrides arrow keys while a *text field* has focus only because
  `EditableText` swallows arrow keys internally. For a non-text-field widget (e.g. `ModeButton`,
  `TvMenuTile`), default traversal still runs and overrides a raw handler's `requestFocus()`. Use
  `CallbackShortcuts` for that case — it intercepts before default traversal.
- **EPG lives in `EpgDatabase`, never fully in memory.** `EpgService` getters stay synchronous:
  now/next from a preloaded ~4 h slice, `getPrograms` loads Timeline rows on demand and signals via
  `guideRowsLoaded` (not `notifyListeners` — `TvHomeScreen` watches the whole service, so that would
  rebuild the entire TV screen per scrolled row). Don't reintroduce a whole-guide load or save.
- **`requestFocus` on an item a lazy `ListView` hasn't built does nothing** (off-screen chip/tile
  has no context). Jumping focus to "the selected one" needs a non-lazy row
  (`SingleChildScrollView`) + `Scrollable.ensureVisible`, or a target that is on screen.
  **`requestFocus` on a node that isn't attached is kept, not dropped** (2026-12-06, LOG-DP9SR9): Flutter lands
  it whenever that node attaches, maybe minutes later, so the press looks dead and the remote jumps later.
  Request focus only on a built node (`_focusNodeBuilt`), else scroll it in and use `_focusBrowseWhenBuilt`.
  **A node keeps its old context after its widget is gone** (2026-12-05, LOG-HH6T7J): Flutter's
  `FocusAttachment.detach` never clears `FocusNode.context`, so a card that scrolled out of its lazy row
  (or whose rows were built again) still answers `node.context != null`. "Built" = `node.context?.mounted
  ?? false`. Sports Trak took such a card for built: no scroll to it, no focus, but its zone moved on, so the
  next Down / Up skipped a row (`_cardBuilt`, `_focusRowCard`).
- **Never pass a typed list (`Int32List`, a `sublistView`) as sqflite arguments** (2026-12-11, box 1265): the platform channel sends it as a Java `int[]` and sqflite on Android casts its arguments to a `List`: `ClassCastException` on its own thread = the app dies (All catalog's first page). The PC's ffi SQLite takes it, so tests pass: copy into a plain list (`CatalogDatabase.sqlKeyArgs`).
- **Never call `notifyListeners()` mid-build.** `PlaylistManager.notifyListeners` defers anything
  fired during the build phase (fixed Group Management checkmarks not repainting).
- **A platform channel the native side calls on its own (lifecycle, PiP, links): keep one Dart handler for the app's
  life, never `setMethodCallHandler(null)`.** Flutter's channel buffer keeps a platform message that arrives while no
  handler listens and hands it to the next handler set: Android's "stopped" from a trip to Home paused the next
  full-screen player (2026-12-05, `PhonePictureInPicture`). No owner = drop it in Dart; check the lifecycle when the
  message means "the app is off screen".
- Composite `Channel.id` (`playlistId::rawId`) vs raw `Channel.rawId`: EPG lookups and
  `Channel.isLiveId` need **rawId**. EPG lookups go through `Channel.epgId` (override → `epgKey` →
  rawId). Channel ids come from the provider's EPG id, which copies share (ESPN 4K/HD/FHD), so
  every live-list load path runs `Channel.withUniqueIds` — add it to any new load path.
- Back button: walks content → groups → tabs, exits the app only from the tabs column (`PopScope`
  in TvHomeScreen).
- The "live island" pill / mini player share **one controller** across preview/fullscreen/pill; see
  the comments before touching `PlaybackService`.
- **Multiview audio swap = `setVolume` only (confirmed on Formuler + Fire Stick).** Never toggle
  audio *tracks* in place (`setAudioTrackTypeDisabled`) — tried twice, worse both times (frozen
  frame + looping audio, stalls). The "recreate both controllers on every swap" workaround
  reconnected two streams per Select press and fought the provider's connection limit; it's gone.
- **Multiview needs one provider connection per screen — that was the real cause of the old
  "freezes every ~40-60 s".** Most accounts behind the owner's Tuliprox really allow **1**
  connection (provider `user_info`), whatever Tuliprox's `max_connections` says. Two tiles on one
  such account kick each other; Tuliprox reconnects and splices the new upstream into the same
  socket (TS sync lost, timestamps jump back 15-26 s) → ExoPlayer audio discontinuity → freeze.
  No player can fix that; don't chase it again. One tile per account, or a 2+-connection provider,
  ran clean 25+ min. The popup on entering Multiview explains this to users.
- **"Open in Multiview" from the player must `await _playback.stop()` before pushing**, otherwise
  the fullscreen stream and its audio keep playing underneath.
- **Windows** is a separate world: `DesktopWindow` (`services/desktop_window.dart`) creates the
  window **full screen** by default (`WindowOptions(fullScreen: true, titleBarStyle: hidden)`) or
  **windowed** (sidebar toggle, remembered); leaving full screen needs `windowManager.show()`
  after `setFullScreen(false)` or the window vanishes (§13, 1.0.23). It cannot minimize while
  fullscreen → `_minimizeWindow()` exits fullscreen first and `onWindowRestore` re-enters it
  (not when windowed);
  `SystemNavigator.pop()` does nothing on Windows → use `windowManager.close()`; mouse "hold" needs
  the pointer `LongPressGestureRecognizer` inside `HoldToActivate` (keyboard Enter-hold alone did not
  work for mouse users); the last live channel is saved in `DesktopPlayerScreen`
  (`setLastChannelId`) because nothing else writes it on Windows.
- **Every user-visible string goes through `tr()` with a French entry in `lib/l10n/fr.dart`**
  (same `{placeholders}`). Never `tr()` a string that is also an id in logic (tab ids, 'All'/
  'Favorites' group entries, standings column labels) — translate at the display site. Details in
  `dev-notes/features.md` (Languages).
- **A screen that swaps its focused widget for another (keypad → summary) must give the new view
  a focus target** (`autofocus` + key handling); otherwise the remote has nothing focused and
  looks frozen (Transfer "Ready to copy", 2026-10-16).
- **`CallbackShortcuts` must be an ancestor of the focused node.** If it wraps only the body, it
  misses an AppBar `TextField`, so wrap the whole Scaffold (Search screen).
- Open-source principle: **no embedded API keys.** Anything needing a key (TMDB, a future
  OpenSubtitles) is bring-your-own-key in Settings.
- **REST/JSON Add-on Architecture (Media Hub, code name Archive):**
  The player plays HTTP(S) URLs (it has no torrent client: `infoHash`/`ytId`/`externalUrl` entries
  are skipped). Debrid-backed add-ons (Torrentio + Real-Debrid/TorBox etc.) are fine and supported —
  owner, 2026-10-21: users are worldwide, don't judge their sources. Their uncached streams
  (`[TB download]`, `[RD download]`…) 302 to a ~0.1 MB "being downloaded" clip; see
  `ArchiveReadyWatch` (Ready tag) and `DebridApi` (Settings > Advanced > Debrid accounts: keys for the Ready tag only, never a way to add content; the page says so and opens Media Hub sources).
  Two kinds of add-on source: a **stream-only** add-on on IMDb ids gets its grids/metas from
  Cinemeta (`ArchiveCatalogProvider`) and only `/stream/` goes to the add-on; an add-on with **its
  own catalogs** (any type, any id scheme — since 1.0.24) is browsed and played entirely from its
  own `/catalog/`, `/meta/`, `/stream/`. Custom types (not movie/series) keep their type string
  (`ArchiveCatalog.wireType` / `ArchiveMeta.wireType`) for requests and are browsed under Movies
  behind the genre picker's **Other** entry only (`ArchiveService.otherGenre`; kept out of the
  normal rows, search and Recently watched — adult add-ons, owner 2026-10-19).
  **Jellyfin / Emby** (1.0.24, `services/media_server_api.dart`, `screens/settings/
  media_server_screen.dart`): a server is an `ArchiveSource` with `server` (`MediaServerLogin`:
  kind, userId, token, deviceId), libraries = catalogs, direct `/Videos/{id}/stream?static=true`
  (no transcoding; key `ApiKey` Jellyfin / `api_key` Emby; auth header `Authorization` vs
  `X-Emby-Authorization`+`X-Emby-Token`; Emby tried under `/emby`). Owner added a real Emby server
  successfully on 1.0.24 (2026-10-19); Jellyfin still only mock-tested. Not done: watched-state sync, server subtitles, Quick Connect.

## 11. Known bugs & fixes (full table in `dev-notes/bugs-and-fixes.md`)
Look there before debugging. Still-open items: the **Fire OS stale launcher icon** (not fixable). The
old ~50 s EPG delay is **fixed** by the SQLite EPG store (0.5 s on the Formuler) — Windows check pending.

## 12. Features (details in `dev-notes/features.md`)
Timeline/Live guide, player secondary row + badges, Multiview, welcome prompt, hide channels, Expand catalog, backup servers, palettes, **viewer profiles** (never rewrite Main's storage keys), **languages** (EN/FR/ES/IT/EL/DE/PL/UK/PT), **Transfer to another device** (Wi-Fi + internet vault, built to grow into cloud sync). Read the file before changing any of these.

## 13. Status & open items (as of 2026-10-24)
- **Claude (El Capitain), 2026-12-20 - release 1.0.77 (beta), +1368 (latest): the Sunday weekly stable** (owner: "push all of them and /cutr"). Android + Windows + Linux + Mac. Since 1.0.76: new splash, Deep blue + Frost looks, new-install look (Dark / Gold, OLED black, no column lines), stream dashboard on the phone (live charts, Bitrate + bits per pixel, Compare), own Movies / TV Shows groups by hand + AI streaming-service sort (hand groups never emptied; groups shown after a restart), Select… bulk moves + groups, profile-first sync (own page, profile syncs, Profiles on this device, mother ship, 6 devices), PlaylistsHere (a device loads only its shown profiles' playlists; launch question per viewer; expired accounts not asked), Vesper Remote (web, Apple TV, computers), News tab, VPN helper v2 (scores + V-Musik lookups), event refresh held while playing, Storage diet, title links fast, VOD 10 s timeout, Play on TV through profile syncs, MainStall diagnostics. Owner-tested in box builds 1358-1367. Analyze 14, 6392 tests. Notes: dev-notes/releases/1.0.77.md. main moves to 1.0.78 after the cut. Next build > 1368.
- **Claude, 2026-12-18 - storage diet (`claude/storage-diet`, worktree `VesperTV-claude-storage`, not merged):** EyePeeTeeVee
  (Discord, old TCL Fire TV): data "larger and larger after every content update", 3 GB; owner: fresh install 1.17 GB. Measured
  (test/benchmarks/storage_growth_benchmark.dart): no per-update leak; the write-ahead logs (never truncated), files that never give
  pages back on computers, orphan poster files and turned-off playlists' catalogs grew. On for everyone: `journal_size_limit` 16 MB
  + a TRUNCATE checkpoint after a big write (`DbMaintenance`), orphan poster sweep (+ a byte budget only when low on space),
  leftovers tidy. Settings > Backup & devices > **Storage** (sizes, Clear posters, Free space from turned-off playlists, Compact
  now, 3 opt-in switches, low-space note + one-time notice). Owner's rule: no slowdown (A/B timings in dev-notes/storage.md).
  Not run on a device.
- **Claude, 2026-12-18 - AI apps sort Movies / TV Shows into own groups (`claude/ai-vod-groups`, worktree
  `VesperTV-claude-aivodgroups`, from main d863b58a):** owner: "go through the whole VOD and series group and then create
  new groups based on their streaming app", "keeping it for the AI MCP connector", "clean up the vod and series list into
  known services" (up to 279k movies a playlist). Own Movies / TV Shows groups (`UserVodGroups`, per viewer, synced,
  titles copied in, compact ids), rows after Favourites + groups-column entries after All (hold OK on a title: Remove from
  {group}; on a group: Expand catalog / Rename… / Delete / Show the provider's categories again / Stop sorting titles).
  `my_groups` tab movies / series: categories, titles (pages of 500, refs v… / w…), create / add / remove / rename /
  delete / order / move, streaming (TMDB watch providers, JustWatch data, viewer's key, cached 30 days on the device),
  sort_by_service (estimate first, confirm starts `StreamingSortJob` in the app: batched saves, resumes after a restart,
  pill "Sorting titles · n of total"), job_status / job_stop, hide_categories / show_categories (one flag). vesper_help
  topic `vod_groups`. Details: dev-notes/features.md (last section). Tests: user_vod_groups, vod_groups_tool,
  streaming_sort_job, tv_own_vod_groups. Not run on a device or against the real TMDB API; Apple shares the Dart, no tvOS
  CI run.
- **Claude (The Prez), 2026-12-14 - box build 1.0.77-dev.1300 (`claude/next-1300`, not on main):** main f8065896 (1.0.76) + search results grid, big movies start once + resume at the saved place (`claude/one-connection`), keyboard offer freeze + mic key, recording margins for programmes / series, Back keeps Favourites, update popup focus, Bingecat grey card, Windows ISRG roots, `GuideTag:` / `GuideGroup:` log lines. NOW PLAYING left on the old channel: not reproduced. Rows in dev-notes/bugs-and-fixes.md. Then box build 1.0.77-dev.1301 (`claude/next-1301`) = 1300 + shorter movie start (2 s at 1.1x, emulator 2.8 s / 1.9 s to the picture), Sports Trak / Home team cards (glass + 18 % ghost logos, 1600 ms edge light), four Brazilian leagues; owner's private link for work. Then box build 1.0.77-dev.1307 (`claude/next-1307`, Homatics only, owner tests before any test build) = 1301 + onHide sync send (`claude/sync-on-hide`), `_both` / `rebaseHeldEdit` keep an emptied list removed (`claude/sync-revert`), Logos only shows the name while a logo loads (`claude/logo-loading`), the What's New slideshow preloads the next slide (`claude/slide-fade`), and the opt-in **Frost** look (`claude/frost-theme`, Settings > Appearance > Look, per viewer, off with OLED black; TiviMate-style guide blocks, Refined finish = bubble guide; dev-notes/frost-theme.md). A fresh worktree has no `android/key.properties` (git-ignored): copy it from the main checkout before a release build, or the APK is debug-signed. Next build > 1307.
- **Claude (The Prez), 2026-12-13 - release 1.0.76+1298 (latest, tag 7a9706f4; Android + Windows + Linux + Mac), first out as test build 1.0.76-dev.1296** (Android pre-release, the same code; owner: "Put on the test branch android only"; the lower number lets the stable 1298 install over it; a local box build also called 1296 never left the PC), released the same day ("Cut the release"). Not in it: the search results grid (claude/release-1299) and the big movie start fix (claude/one-connection, uncommitted) (owner: "I will try to release just before the NFL Sunday starts"; logo fix in: "Yes"): the Sunday weekly = test build 1287 (main 17b53985) + `claude/logos-centred` (GitHub #46: Logos only centres the logo in its row; the room above it only on a row with a playlist name, so the 4K tag may touch the logo's corner by 2-3 px) + `claude/tab-search-right` (owner's photo: the Movies / TV Shows magnifier hangs level with the first group and Right from that group reaches it; owner on box build 1291: the keyboard's Search key sent the remote to the top pill, also in 1287: the first result takes it now, `TvTextFieldGate.onTypingEnded`; El Capitain on the owner's Homatics, 1293). Android + Windows + Linux + Mac; no TestFlight (owner decides those himself, never along with an Android release). + **Faster downloads** split in two (owner, 2026-12-13: "off by default for IPTV a separate one for media hub"): Media Hub on as before, IPTV off = never more than 1 connection for a provider's file, also an IPTV copy played from a Media Hub title; turning it on is refused when every playlist allows 1 connection and asked first otherwise (`FasterDownloadsCheck`) (`VodStallLog.readAheadPlan`, `PlaybackService.readAheadSourceOf`; Kal-el23's clients: freezes in VesperTV, fine in Vimu, which opens one; most people have max connection 1). + `claude/read-ahead-brake` (`ReadAhead.java`: with 2+ connections any refusal / cut / early end = ONE connection for the rest of the film, restarts and seeks included; at most 6 unplanned opens a minute; a clean end before the known length is a cut, not the film's end). Measured on the owner's Homatics against a fake one-connection provider, 108.8 Mbit/s film, build 1293: kill = 107 connections in 15 s, refuse 403 = 517 refusals + an 88 s freeze; Vimu = 1 connection, no freeze. + the whole next build (owner: "Id rather wait for B with all the testings on the box I'm confident"), `claude/next-077`: PiP on Android TV (dev-notes/tv-pip.md), the bigger movie buffer (dev-notes/read-ahead.md), external players' progress + "Open in {app}" / "Open in another player…", back to the opened card, looping channels + TsSplice after a clock restart, online subtitles only for the same film (#47), hidden groups saved at once, Right-hold fix, field focus ring, What's New in Large, key flood + database lock logs, Aether cover nits. Analyze 15, 5384 tests. Checked on the Android TV emulator (1288): fresh install + the whole setup walkthrough with the remote; 1.0.75 -> 1.0.76 over an M3U playlist keeps the playlist, a starred group, a hidden group and a favourite. Found, not in it: a group hidden less than 30 s before the app closes isn't saved (`claude/hide-saved-at-once`), thousands of sqflite "locked for 10 s" warnings filled two logs (`claude/db-lock-diag`). Notes: dev-notes/releases/1.0.76.md. Next build > 1299.
- **Claude, 2026-12-12 - test build 1.0.76-dev.1287** (owner: "1286 on test branch ... Make sure everything is in there from tonight's work I'd like to ship everything in tomorrow's stable"): Android pre-release from main = TestFlight 1278's main + `claude/vmusik-nowplaying-clean` (V-Musik Now playing: slim TV band that fades, no square cover over the phone's art backdrop; My genres / Moods & genres chips switch; band shadows through GlassBlur.shadows), `claude/same-show-sources` (player Stream sources drawer: Also on tab = the same programme on other channels, both drawers in the left drawer's look via widgets/player_panel_parts.dart), `claude/tab-search` (Movies / TV Shows search in the section: magnifier tab on the groups column's edge, results replace the slideshow / rows), `claude/copies-hidden-groups` (editor Hide lower-quality copies: a copy in a hidden group never hides shown ones; Duplicates says "group hidden"; di5cord20 LOG-MDBZMR) and the apple session's `claude/aether-switch-cover` (Apple: one spinner on the AetherEngine switch, mpv's plane / a texture capture kept as the last picture, Back from an AetherEngine full screen focuses the channel's row; not run on an Apple device). Box 1286 = the same without the Apple branch. Analyze 15. Next build > 1287.
- **Claude, 2026-12-12 - TestFlight 1.0.76 (1278), iPhone + Apple TV** (owner: "Make sure every new android features are in iOS TvOS before pushing to testflight", then "Commit and build for testflight"): main = test build 1270 + PR #45 (Linux render size) + `claude/walkthrough-wow` / `-mode` (Basic or Advanced page), `claude/guide-now-boxes`, `claude/hidden-release` + `claude/free-connection-apple` (Free the connection when you leave: Android 2 min after Home, Apple TV at once on hide; off by default), `claude/editor-numbers`, `claude/home-recordings` + `claude/apple-parity-1` (Recent recordings row, on Apple from the network folder; in-app hourly idle content updates on media_kit), `claude/guide-text-colour`, `claude/poster-look`, `claude/vmusik-step-ytm`, `claude/playontv-ios-crash`, `claude/browse-up-fix` (Up lands on the card the row was on), `claude/vmusik-personalize` (V-Musik Personalize), `claude/aether-when-hdr` (Automatic: full screen keeps the preview's mpv unless DV / HDR or Atmos / TrueHD is known; mpv failing -> AetherEngine; AetherEngine live edge cushion from the Live buffer value; GitHub #28: a host mpv's mbedTLS can't speak TLS with goes through the app's loopback relay). Apple parity scan of everything since TestFlight 1245: only Android-only by nature left (Remote assistance host, Android TV launcher channels / search). Analyze 15. Box 1277 had everything but Personalize, the Apple parity work and the AetherEngine rules. Next build > 1278.
- **Claude, 2026-12-11 - test build 1.0.76-dev.1270** (owner: "Push them on the test branch two discord mods will test"): Android pre-release from main = test build 1269 + `claude/walkthrough-all` (the first-setup walkthrough: "First time on VesperTV?" on a fresh launch, Yes = a guided setup over the real screens with a coach pill, every part skippable, Settings > Help > Setup walkthrough runs it again; parts by The Spartan `claude/walkthrough`, SONNET `claude/walkthrough-profile-sports`, The Senate `claude/walkthrough-hub-music`; dev-notes/walkthrough.md) + `claude/assist-mouse` (Remote assistance: clicks, holds, wheel and right-click = Back from the helper onto the Android host; assist.html deployed on the VPS the same day, tools/pair_relay/README.md). Analyze 15, 5049 tests. Not on a device yet (the walkthrough changes the first launch: needs a fresh-install check). Next build > 1270.
- **Claude, 2026-12-11 - test build 1.0.76-dev.1269** (owner: "push a testbuild with all fixes a user was waiting on the download"): Android pre-release from main = `claude/goal-overturn-confirm` ("disallowed" only after a second poll confirms it), `claude/uk-match` (UK football + rugby channel matching), `claude/leave-stops-playback` (Keep playing on Home and Sports Trak; V-Musik keep playing after leaving + remote Play/Pause pauses it), `claude/browse-history` (Movies / TV Shows History group, Remove from watch history, All as a catalog; sqflite plain-list crash fix), `claude/home-music-shortcut` (V-Musik button beside Home's Settings gear), `claude/guide-runs-out` (a guide that runs out updates early, app + closed), `claude/phone-pill-ondemand` (phone bar = TV pill, On Demand sub-pill, ☰ Recordings on Android phones), `claude/resume-pill-place` (smaller resume pill + Reminder position), `claude/atv-vesper-keyboard` (VesperTV's keyboard as an Apple TV choice; no tvOS CI run yet), `claude/vmusik-phone-overlay` (V-Musik phone controls over the cover; landscape overflow), `claude/now-playing-row` (NOW PLAYING on the programme row, Logos only room). Analyze 15, 4892 tests. Next build > 1269.
- **Claude, 2026-12-10 - test build 1.0.76-dev.1263** (owner: "Yes cut it", after box 1262 on the Homatics: "search feels a lot nicer now"): Android pre-release = test build 1260 (main b076b22b) + `claude/box-1262` = `claude/guide-now-playing` (NOW PLAYING tag on the playing channel in the Timeline guide; playlist tag + corner tags share one strip), `claude/help-version-assist` (Settings > Help: version under the header; Remote assistance = one row, Get help / Help someone; Help someone directly where AssistHost isn't supported), `claude/history-group` (History opens as a group like Favourites; left out of 1260 by mistake), `claude/keyboard-size-speed` (VesperTV's keyboard 55 % x 45 % of a TV, edge wrap on a new press; Settings search results capped at 20), `claude/search-after-typing` (`TypingWait`: searches 1 s after the last press on VesperTV's keyboard / 1.5 s after the last letter otherwise, none on 1 letter, search key at once; Settings search, Multiview picker, Channel linking, EPG matching too), `claude/idle-updates` (`BoxInUse`: the hourly content job runs in the app while on screen when nothing plays / records and no input for 30 min; early window min(interval/4, 12 h)). Box installs 1261 / 1262 on the Homatics. Analyze 15; full suite 4754 (7 skipped) on 6e9793c2. Next build > 1263.
- **Claude, 2026-12-10 - test build 1.0.76-dev.1260** (owner: "Push another testbuild including all fixes and the vesper keyboard"): Android pre-release = test build 1254 (main 74770280) + local `claude/next-1255`: tabs column back to 1.0.75's (57a33213, top pill unchanged), `claude/vod-group-names` (Movies / TV Shows categories: hide per tab + rename), `claude/cw-details` (Continue Watching hold OK > Details), `claude/mix-no-playlists-row`, `claude/epg-shrink-guard` (a guide that comes back short / cut keeps the channels it left out + retry; owner's TVA / LCN / Noovo), `claude/ai-watch-state` (AI `watched` tool), `claude/playlist-tabs` (Playlist Manager tabs + scheduled M3U updates with a refusal guard), `claude/sports-by-league` (Sports Trak By league), `claude/vmusik-art-backdrop` (V-Musik Album art background), `claude/tv-keyboard` (VesperTV's own on-screen keyboard, Advanced > Device fixes, off by default, offered when the TV keyboard ignores the remote; Hisense U8QG). Box installs 1255-1259 on the Homatics. Analyze 15, full suite 4712 (7 skipped) on dd88be5a. Next build > 1260.
- **Claude (team leader), 2026-12-10 - test build 1.0.76-dev.1254** (owner: "Push the test release with all the other
  branches"): Android pre-release from main = remote assistance (since 1247) + `claude/fav-expand-catalog` (Favourites
  tab: hold OK on Movies / TV Shows = Expand catalog), `claude/oled-black` (Settings > Appearance > Look > OLED black),
  `claude/sports-open-all` (Settings > Sports Trak > Open on my favourite league, SONNET; Discord AlaskanAxeman),
  `claude/speed-test-native` (Android speed test reads through native threads, `SpeedTestDownload.kt`, channel
  `vespertv/speedtest`; Homatics wired: app 188 Mbit/s vs the box's curl 795; The Spartan + keep-alive fix),
  `claude/tuliprox-generic-sync` (Tuliprox's renamed sync: `sync` / `sync_path` / `X-Player-App`, old names as fallback,
  saved old roots move over; The Spartan), `claude/timeline-hold-left` (a held Left on now = one step back, the rest of
  the press swallowed: its repeats walked into the groups), `claude/tuliprox-path-header` (Player API path from
  `X-Tuliprox-Player-Api-Path` on player_api.php, JSON field as fallback; uzumaki: never probe), `claude/az-scripts-kept`
  (GitHub #40 name order) + merge fix (the mixed group sort uses `sortedByName`). Box APKs 1251-1253 were installs on the
  owner's Homatics (now wired at 10.0.0.103). Not in it: testflight-1245 (Apple version bump), main-all-nine (obsolete),
  the long-held branches. Analyze 15. Next build > 1254.
- **Claude (team leader), 2026-12-09 - Remote assistance merged into main** (owner: "Build it" -> box + phone APKs 1248-1250
  -> "Works amazing I'm very impressed" -> "Commit"; Julius + The Spartan + SONNET): Mom's box: Settings > Help > **Remote
  assistance** (Android only, `AssistHost`): a 6-digit code, "Let {name} help you?" + a 4-digit check number (OK guarded
  1.2 s), then the helper sees VesperTV's screen (app root RepaintBoundary -> JPEG, only after a drawn frame) and presses
  its buttons; gold banner; Stop / hold Back 3 s / leaving VesperTV ends it. Helper: Settings > Help > **Help someone**
  (every platform: TV keypad + the remote; phones a pad with Full screen landscape) or **pair.vespertv.app/help** (web).
  End-to-end encrypted (X25519 + AES-GCM, sid-bound), relay memory-only (`tools/pair_relay/assist_link.py`, **deployed on
  the VPS 2026-12-09**, nginx `/api/assist/` + zone `pairassist`). Presses = `RemoteAssistBridge.kt` dispatching to the
  activity with real repeats (Instrumentation injection needs INJECT_EVENTS: refused on Android 14); Back = onBackPressed
  (a helper can't end a move mode with Back: OK); Home / Guide / Play-Pause / FF / RW / the ☰ (= Settings) = VesperTV's
  own `RemoteButtons` actions, never Android keys. Spartan's 13-point review fixed. Details, limits, what was checked:
  dev-notes/remote-assist.md. Tests: remote_assist_host (7), remote_assist_crypto, assist_helper_screen (13),
  assist_web_vectors, relay test_assist_link (11), node test_assist_page (11). Box-tested by the owner (Homatics <->
  Xiaomi). Not yet: Apple TV / iPhone as Mom's side, a profile switch mid-session. Next build > 1250.
- **Claude, 2026-12-09 - test build 1.0.76-dev.1247** (owner: "Yes copy it on my Homatic"): Android pre-release from main 34519b4f (= test build 1246) + `claude/yt-gated-video` (YouTube "not a bot" refusals: one retry with a fresh visitor id, or the current one inside the 2-min refresh gap; never kept as a miss; visitor id kept 1 h; pause + notice only when the retry is refused too; trailers + V-Musik. Owner's Homatics 2026-12-09: a stale visitor id, then random ~1-in-30 refusals on a fresh one) and `claude/mix-group-playlists` (Settings > Appearance > Live TV > Mix playlists in groups + editor Groups > All playlists; Discord Ruben2020). Next build > 1247.
- **Claude (team leader), 2026-12-09 - test build 1.0.76-dev.1246** (owner: "Cut a test release with all the new stuff from 1244"; Apple's TestFlight 1.0.76+1245 = main 3e86c2a7, same day): Android pre-release from `claude/test-1246` = main + `claude/channel-deeplink`, `claude/live-reopen-overlap`, `claude/up-to-pill`, `claude/vmusik-botcheck-review`, `claude/tuliprox-switch-noadmin` (Tuliprox source switch with the playlist's own login: DONFLIX, no failover-switch was ever sent without an admin sign-in), `claude/pill-one-line` (top pill no longer jiggles on focus, labels one line) and `claude/music-only` (Music only + Windows notification-area V-Musik server). Analyze 15, 4526 tests. Next build > 1246.
- **Claude, 2026-12-08 - a link that plays a live channel (`claude/channel-deeplink`, worktree `VesperTV-claude-deeplink`, from main 3e86c2a7):** Discord (fusioxn, Android TV): "vespertv://play?stream_id=123 ... let other apps or a remote open VesperTV straight to a specific live channel" (only favourites' launcher links existed). `vespertv://play?stream_id=` / `?channel=` (+ `&playlist=`), resolved for the viewer in use (hidden / PIN-locked / another profile's = "Channel not found for this link"); `PlayLink` + the launcher's pending-link path, now taken on Android phones too; a link waits for a due profile relock. Hold OK on a live channel > Channel link (text + QR, Copy off the TV; Android + computers). Apple: no link handling, no menu entry. 5 strings x 8; remote.html row + guide.json; dev-notes/features.md "Channel links". test/play_link_test.dart (11). Not run on a device.
- **Claude (The Spartan), 2026-12-08 - a reopened live stream doesn't play its resent seconds again (`claude/live-reopen-overlap`,
  worktree `VesperTV-claude-reopen`, from 3e86c2a7):** owner (test build 1244, Xiaomi phone, RDS from an Xtream provider, Live
  pause on, LOG-7BAVZ6): "the stream rewinds itself", more towards the end. The phone's network dropped every connection at
  once ("Software caused connection abort"); Timeshift's writer reopened the channel and the provider's server started the new
  connection 12 s (later 8 s) back on the same clock; TsSplice smoothed the jump ("timestamps jumped -12.0 s on video,
  continued"), so those seconds were copied and played twice. The Timeshift jumps after it were the owner's taps. Vendored
  `TsResend.java`: tracks each PID's last decode time (PES DTS, else PTS; PCR for a PID without PES); after OUR reopen
  (`Timeshift` writer loop + `restartWriter`, and `LiveReconnectDataSource`'s live retry without Live pause) each PID's
  packets are dropped until it passes that time. A first time more than 30 s back or any time ahead, PIDs the old stream
  didn't have, a stream that isn't MPEG-TS (50 aligned packets in a row needed), 4 MB without a held PID or 256 MB dropped =
  nothing held: TsSplice as before. A splice inside one connection never comes here. logcat `VesperReopen: after the reopen:
  dropped N KB resent (X s already received)`. Row in dev-notes/bugs-and-fixes.md. Tests: TsSpliceTest (+7: the 12 s resend
  plays once, the non-Live-pause retry, in-connection splice / other clock / new program unchanged, MP3 never held),
  TimeshiftTest (+1). SONNET's review: ExoPlayer reopens a cut live TS from position 0 (not the byte reached), so without Live pause nothing was dropped; the lost read now marks the address (`cutUri`), proven with a real ExoPlayer in TsSpliceTest. Still replayed without Live pause: a server that CLOSES the stream (the next copy is a new source). Native suite 360. Android only (mpv's DesktopTimeshift not looked at). Not run on a device.
- **Claude, 2026-12-09 - V-Musik "Music only" (`claude/music-only`, worktree `VesperTV-claude-musiconly`, from main
  3e86c2a7):** owner asked whether V-Musik should be its own APK / repo; chose a switch instead ("Build #1 as long as the
  Vmusik as a server keeps working"). V-Musik settings > App > **Music only** (Android + computers, device-only
  `vesper_music_only`, asks then restarts): `MusicScreen(home: true)` is the root, Back at its tabs leaves the app, and
  the live TV / catalog / guide work never starts (closed-app update job cancelled, launcher search index removed);
  the V-Musik server, Android Auto, profiles, sync, backups, updates (`LaunchUpdate`, shared with the TV home) keep
  working; VesperTV settings keep only `SettingsCatalog.musicOnlyRows`. Run flag `AppPreferences.musicOnly` (static,
  launch only). 7 strings x 8; remote.html row + guide.json; dev-notes/v-musik.md "Music only". test/music_only_test.dart
  (5). Not run on a device. Same branch, owner: "keep using vMusik server in background operation ... on Windows":
  V-Musik server > **On this PC** (Windows): Keep running when VesperTV is closed (closing = notification-area icon,
  `AppExit.hideInstead` / `DesktopTray`), Start with Windows (HKCU Run `--background`, no window), PC kept awake while an
  iPhone / Apple TV plays (`MusicServer.listening`); icon + Run key + sleep are the runner's (windows/runner/desktop_tray.cpp,
  no plugin); a second launch shows the tray copy. 11 strings x 8; dev-notes/vmusik-server.md "Windows: keep running".
  test/desktop_tray_test.dart (6). Release build compiles; not run on the PC.
- **Claude (team leader), 2026-12-08 - test build 1.0.76-dev.1244** (owner on 1243: the sub menu must open / close, the left column grew a row, "Hold - move" to reorganize, "Move to More", Settings first in More; `claude/tabs-round2` The Spartan + SONNET review b63eeb6e): On Demand's sub-pill = OverlayPortal + follower (no page shift), opens on OK / Down with the remote in it, closes when the remote leaves (Up = On Demand, Down = the page); column children folded until OK (`_onDemandRowsOpen`), no Divider spacer rows (one line before More); every "focus the tab" path through `_landingNode`. Hold OK on a main tab = Move / Move to More / Open by default… / Reset tab order; Move mode (`_movingTab`, ends + saves on OK / Back / focus taken elsewhere); More = Settings first, then tabs moved there (hold = Move to tabs; Recordings starts there), then the fixed items; >= 2 tabs stay; per viewer `vesper_tab_order` {tabs, more} (AI `tab_order`, refused when not a layout). Home's pill follows the order; phone bar / Sports Mode rail unchanged. Not seen on a box: the overlay above the preview video. Next build > 1244.
- **Claude (team leader), 2026-12-08 - test build 1.0.76-dev.1243** (owner: "Put on test branch with the rest when ready"): (1) **TV + On Demand main tabs** (`claude/watch-tabs` The Spartan, reworked after the owner: "TV its own button and On Demand for movies and series"; The Senate's Apple TV Menu fix c4ed23c3; SONNET reviews e9c57b26 + 20eb365c): both Main tabs styles = Home · Search · Multiview · Sports Trak · TV · On Demand · Media Hub · V-Musik · More (no setting). On Demand = Movies | Series (+ the opt-in Favourites tab): OK = per-viewer default `vesper_on_demand_default` (AI `on_demand_default`), Hold OK = "Open by default", a sub-pill hung under it (pill, `TvTopPill.subItems`, CompositedTransformFollower, `subHeightFor` text scale) / indented rows (column); Down reaches the sub-pill only from On Demand. "Series" label only on the sub-pill (`Series{tab}` key); tab ids unchanged. More = Recordings / Downloads (moved out of the tabs; `_ServerRecordingsRow` removed), Settings, Update Content, Vesper AI, Sort groups, Exit / Minimize. Apple TV: Menu on the sub-pill goes back to On Demand (`_reportAppleTvRoot` + `_onSubPill`). Portrait phones unchanged. **Owner tests on Android before any tvOS build** (The Senate holds). (2) **DNS in Add Playlist** (`claude/add-playlist-dns` SONNET, The Spartan review): `widgets/playlist_dns_field.dart`, set before the first request, failed new add = System; Apple notes new / edited playlists without a restart; Add Playlist's DNS / WireGuard pickers reachable by remote (own CallbackShortcuts; guide field Done = first picker). (3) **Phantom movies** (`claude/phantom-movies` The Spartan + SONNET review; cillfog): `CatalogDatabase.pruneUnlistedCategories` after each successful get_vod / get_series_categories (log `CatalogPrune:`), a drop of more than half the titles or categories over 1000 titles is held 30+ min; Search / What's New keep to listed categories meanwhile. Analyze 15. Next build > 1243.
- **Claude (team leader), 2026-12-08 - test build 1.0.76-dev.1242** (owner: "ship with quiet and graphite"): (1) **Provider years** (`claude/provider-years` The Spartan + SONNET review; cillfog LOG-2VLXYL: his trimmed Dispatcharr names carry no year): Xtream lists' own year (Dispatcharr: get_vod_streams `year` / `release_date`, get_series `releaseDate`) into column `provider_year` (catalog schema 12, `utils/provider_year.dart`), release_date untouched (TMDB / What's New); year order everywhere = name > provider > TMDB (`knownYear`); `_rowsSigVersion` 2 = the next Update Content rewrites every category once; Search's Year chip / Sort Newest-Oldest look up up to 200 undated results on TMDB with the viewer's key ("Finding years…", only the open menu recounts). (2) **Focus style Standard / Quiet + Graphite palette** (`claude/quiet-focus` + `claude/quiet-pills`, The Spartan + SONNET review; owner: users want a less flashy look): per viewer `vesper_focus_style`, `FocusLook` ThemeExtension (utils/focus_look.dart, == / hashCode, in RefinedFinish.apply / tvThemeFor keys): Quiet = 1.03 lift, off-white outline + one static shadow, neutral tint + white text instead of the accent fill, a side bar for selected, Refined finish forced off (saved choice kept), RedZone / SWAP / cast-bubble animations never start. Not routed yet (still gold in Quiet): source / episode drawers, player side panel, Sports Trak cards / rows, Home cards, title pages, Search tiles, Media Hub spotlight, computers' player bar. Analyze 15. Next build > 1242.
- **Claude (team leader), 2026-12-08 - test build 1.0.76-dev.1241** (owner: "Yes cut it"; cillfog on 1240, LOG-D536X5, OnePlus, his Dispatcharr): Search: an undated copy ("WAR", the 2026 show) no longer joins dated copies ("4K: War (1983)") unless its catalog year matches, so the Year filter / Sort never hide a title behind another's year (owner: keep them apart, "safer"; Xtream lists carry no year, so "Avatar" + "Avatar (2009)" are two cards without a TMDB key); a show whose get_series_info answers 404 (`XtreamHttpError`) leaves TV Shows rows / Expand catalog / Search for the run (`GoneSeries`, per playlist + series id; a load that works or Update Content brings it back), its page says the provider has no episodes (8 languages); Search keeps to listed series categories (`listedSeriesCategories`). (`claude/search-years` The Spartan + SONNET review). Analyze 15 (a curly_braces info removed), 4353 tests. Next build > 1241.
- **Claude (team leader), 2026-12-08 - test build 1.0.76-dev.1240** (owner's work Fire Stick on 1239, LOG-EV8DPH / LOG-JUNJ9U: programme search 185-417 ms via the title list, epg soon 3.2 s; "Search keyboard was slow"; cillfog (Discord suggestion, LOG-MCDWXJ) "War" missing the show WAR, "Swat" matching "takes watch"): Search: results follow 350 ms after typing pauses (the search key at once), catalog / guide queries one at a time per kind, newest wins; Android shows no programmes before the title list exists; one-time index builds wait for 30 s with no key / touch (`UserActivity`, 30-min cap); catalog ranking before the cut (exact title ignoring provider tags 4K/UHD/SUB... + year, starts with, words together, apart, shorter; candidates prefix-first, max 5000); Sort chip (Best match / Newest / Oldest / A-Z / Z-A, per viewer `vesper_search_sorts`) + Year chip (Expand catalog's decades / years) on Movies / TV Shows / Media Hub (`claude/search-typing` + SONNET review); startup log marks updateAsked / updateAnswered / profilePicked, `StartupJobs.preloadBehindUi` + guard (the 1239 "longer splash" was the Update content question, owner-confirmed) (`claude/splash-timing`); Custom posters accept `%7Bimdb_id%7D` (Discord encodes braces when copying a link) (`claude/poster-encoded`). Analyze 16, 4338 tests (one earlier run had a single flaky failure, not reproduced). Next build > 1240.
- **Claude (team leader), 2026-12-08 - test build 1.0.76-dev.1239** (after the owner's work Fire Stick logs LOG-XDMFCK / LOG-63BD76 on 1238: Home 6-17 ms frames, ESPN 4K fine, searchVod 0.86 s, but programme search 26 s idle and "epg soon" 7-20 s every 15 min): "epg soon" from the (stop, start, channel_id, title) index then descriptions only for what's on now (PC 450 -> 45 ms); programme search through a `title_list` table (title, folded key, last stop; incremental remake at each guide update end, (title, stop) index; PC 1-16 ms per keystroke), sieve fallback 48 h; a search never builds an index, builds at >= 3 min and idle (PerfDiagnostics.activeJobs, StartupJobs.launching, guide update), 10-min cap (`claude/guide-slice-speed` + SONNET review + `claude/guide-slice-titlelist`); `StartupJobs` (lib/services/startup_jobs.dart): launch jobs one at a time, none while the remote moves, settle at 3 min; Home's game cards from the feed with the channel match on rest / OK / settle ("Looking for the channel…"), matcherPrepare one at a time (`claude/startup-spread`). Analyze 16, 4319 tests. Not box-measured. Next build > 1239.
- **Claude (team leader), 2026-12-08 - test build 1.0.76-dev.1238** (owner: "Just put it on the test branch I'll test at work and send log"): Android pre-release = `claude/speed-batch` (from 1236): slowdown fixes from LOG-JREGT4 (a Fire Stick, 715k-programme guide) + LOG-R9AZZH (owner's Homatics) + a live adb session on the Homatics (Home idle 49-52 ms per frame, Search open 6.2 s, "tva" 6.6 s). Programme search asks the guide only from 3 letters (LIKE sieve on the read connection, index (stop, start, channel_id, title) built 3 min after launch; answers during a guide update on Android, 3 s cap) (`claude/programme-search-fast`); catalog search reads rowids off a (search_name, playlist_id, category_name) index, dropped around 5000+-row writes, built after launch (`claude/catalog-search-fast`); Home backdrop / spotlight / channel glow gradients baked (`BakedBackdrop`), collection tile on its own layer (`claude/home-baked-backdrop`); What's New trending matched in one query per page, per profile per day (`claude/whatsnew-match-once`); live list load backoff 30 s / 2 min / 10 min, damaged saved list re-downloaded, cache writes temp + rename (`claude/live-cache-corrupt`); read-ahead worker crash (NPE after another thread closed its OkHttp source, owner's Homatics 1231) (`claude/readahead-crash`); Continue Watching one row by default / apart (setting), a finished episode keeps its show (Critical) (`claude/home-continue-merge`); Trakt: scrobble log lines, TMDB id at play for a movie without one, Trakt-paused catalog movies in Continue Watching (cillfog: a partial watch under Trakt's minimum isn't saved, no code bug) (`claude/trakt-paused-final`). Analyze 16, 4300 tests. APK 1237 (without Trakt) was installed on the Homatics at 06:08; the box dropped off the network ~06:10 (cause unknown), so NOT box-measured. Next build > 1238.
- **Claude (team leader), 2026-12-07 - test build 1.0.76-dev.1236** (owner: "When this is done cut a test release. Use the help bot to announce"): Android pre-release from main = `claude/merge-next` (sessions Julius Ceasar / The Spartan / The Senate / SONNET the soldier): l10n texts out of the Streams maps + guard (46 x 8 were English on Apple), #39 watch list merged by title in sync, #42 Xtream "Filter error, bad data" = retry uncompressed (`PlainReply`), #37 Apple TV bar Down, Honduras league, Logos only centred, Multiview 9 screens (Apple: 6), Edit login keeps the profile (`PlaylistProfile.withLogin`), playback speed 0.75-3x (`PlaybackSpeed`, both stacks, never live), help bot search + site texts, V-Musik second address (HMAC proof, `/VesperMusic/v1/prove`), V-Musik Play on TV (Android + Apple with a V-Musik server), App Store build without YouTube / Spotify words (check_binary bans them; iPhone trailer embed allowed), Play on TV "not ready" before a profile is chosen (cillfog lock-out), TMDB programme pictures in the idle preview + Dispatcharr recording cards (`ProgrammeArt`, viewer's key only). iOS CI on merge-next 147f82e7 passed check_binary. Not box-tested. Next build > 1236.
- **Claude, 2026-12-07 - test build 1.0.76-dev.1231** (owner: "Deploy the vps then cut the test build"): Android pre-release from main = Apple's V-Musik server + saved line ids (`claude/test-1225`), Live pause LIVE tag only after going back (`claude/live-own-delay`), Open on leaving isn't a crash (`claude/start-guard-leave`), per-playlist User agent (`claude/playlist-user-agent`), Android TV launcher search (`claude/launcher-search`), Play on TV from a phone (`claude/play-on-tv`; its relay routes deployed on the VPS the same day, both smoke runs passed). Analyze 16, 4148 tests. Next build > 1231.
- **Claude (android session), 2026-12-07 - Live pause: the channel's own delay is live (`claude/live-own-delay`, worktree
  `VesperTV-claude-livedelay`, from main 9a8762b3, uncommitted):** owner (Homatics, Live buffer off, "other customers" too):
  "even if I don't go backward ... I see the live golden tag ... We want to hit live to go live, but now we lose the buffer";
  Zeek (Discord): after the gold LIVE "it'll start stuttering/pausing for like half a sec ... constantly"; owner: "We should
  show the Live now when we're just building the buffer" -> "Live now should only appear when we purposely hit
  rewind/-10/seek backward or we are in catch-up". `behind` counts what the player holds ahead (start-up burst,
  stalls, Gradual's cushion); `atLive` allowed 6 s and LIVE jumped to 1 s behind the newest part (a bursting provider's gaps
  then froze it). `TimeshiftState.wentBack` (a skip / scrub back until live, however small; a pause, absorbed when it ends
  within 6 s) is now the only thing that makes `atLive` false; `ownDelay` / `away` / `reach`: the channel's own delay (most
  `behind` of the last 30 polls while at live) is live for the tag, LIVE, the timeline and skip targets; only a move ahead
  snaps to live;
  LIVE lands back at it (`_jumpToOwnLive`, at most `ownDelayMax` 15 s, under 3 s the live edge as before). Multiview's
  full-screen screen unchanged; mpv already did this (`DesktopTimeshift._slack`). Send log: the own delay once 10 s in, and
  where LIVE lands. remote.html Pause & rewind row + guide.json; dev-notes/live-pause.md; bugs-and-fixes row. Tests:
  live_timeshift_test (+4, 2 updated). Android only (the copy is Android's). Not box-tested.
- **Claude (android session), 2026-12-07 - Open on: leaving the app isn't a crash (`claude/start-guard-leave`, worktree
  `VesperTV-claude-startguard`, from main 9a8762b3, uncommitted):** owner (Xiaomi phone, 1216, LOG-DV98CB): "my phone is set to
  launch on VMusik ... Every other launch it goes to vMusik and the other one on live TV". `StartupRoutes`' crash guard (a start
  section that crashes the app opens TV next time) was cleared only by a 15 s timer: his app was swiped away ~4 s after each
  launch, so each next launch opened TV. An `AppLifecycleListener` (inactive / hide) in `StartupRoutes` ends the guard when the
  app leaves the screen; `_guardDone`; Send log `StartupRoute:` when the guard opens TV / a leave ends it. Sync wasn't involved
  (Open on is device-only). Shared Dart (every platform). test/startup_routes_test.dart (+1, 56 pass). Not box-tested.
- **Claude, 2026-12-07 - a User agent per playlist (`claude/playlist-user-agent`, worktree `VesperTV-claude-playlistua`,
  from main 9a8762b3, uncommitted; APK 1228 = 1.0.76-dev.1228, not installed):** Discord suggestion "Custom useragent
  support" (MattTheTekie: "Some channels require users to set their useragent's to not get ads or even to play"); owner:
  build it. Settings > Playlist Manager > a playlist > **User agent** (every platform, under DNS / WireGuard): Default /
  TiviMate `TiviMate/5.3.3 (Android 12)` / IPTV Smarters Pro `IPTVSmartersPlayer` / VLC `VLC/3.0.24 LibVLC/3.0.24` / Kodi
  (a real Kodi 21.2 Fire TV string) / Custom (dialog, `TvTextFieldGate`); the line under it shows what is sent. Not in Add
  Playlist; Edit login keeps it. Stored on `PlaylistProfile` (`userAgentPreset` + `userAgentCustom`, keys only when set):
  syncs / transfers / backs up with the playlist, `XtreamSwitch` keeps it, older builds ignore it (and drop it when they
  save the list), an unknown preset name acts as Default. `PlaylistUserAgent` (registry filled by
  `StorageService.getPlaylists` / `setPlaylists`): **a channel's own M3U User-Agent > the playlist's > the app's default**.
  Sent by: M3U download + header guides + `M3uImport` (into the isolates), Xtream player_api.php (`XtreamApiService`, per
  request; bulk lists; Connection check), `XtreamSwitch`, the provider's own guide (`EpgService` by host), Android streams
  (`PlaylistDns.streamHeaders` = every controller, native zaps send the header agent as `userAgent`, sniff), vendored
  `HttpVideoAsset.takeUserAgent` (a User-Agent header = the stream's agent, out of the headers: OkHttp sent it twice),
  mpv / AetherEngine / iPhone PiP (`openDesktopStream` headers; FFmpeg's header-field UA beats mpv's `user-agent`),
  `StreamOpenCheck`, `PlaylistDnsRelay`, recordings (`userAgent` -> RecorderService.kt; live ones keep the channel's own),
  downloads (headers: Downloader.kt / DesktopRecorder), catch-up, cross-playlist copies, MX Player (VLC / Just Player
  take no headers), speed test, `StreamProbe`, Media Hub IPTV copies, Dispatcharr warm-up. Left out: Tuliprox's /
  Dispatcharr's own APIs, logos, free guides. Send log: `User agent: "<playlist>" = <preset> · <string>`. 5 strings x 8;
  remote.html row + guide.json; dev-notes/features.md "Playlist User agent" (preset sources). Tests:
  playlist_user_agent_test (20), playlist_manager_screen_test (+1), native VideoAssetTest (+2). Analyze 16, full suite
  4060 passed (7 skipped). Found, not fixed: Add Playlist's Edit login rebuilds the profile and drops its backup servers, extra guides
  and tab priorities (only the UA was added to what it keeps). Not run on any device (no box / Apple / computer check of
  a provider seeing the new UA), no tvOS CI build.
- **Claude, 2026-12-07 - the TV launcher's search finds VesperTV's channels, movies and shows (`claude/launcher-search`, worktree `VesperTV-claude-launchsearch`, from main 9a8762b3, uncommitted; APK 1229):** owner: "android launcher can search through vesper content". Researched first: only the classic Android TV home's search (Google app for Android TV, Katniss) asks a sideloaded app (searchable.xml `includeInGlobalSearch` + a suggestions provider); Google TV and Fire TV search only partner catalogs; Projectivy has no search of its own (its button = the box's search); phones: Pixel shows app shortcuts only, Samsung Finder unclear (not built). Settings > Appearance > Tabs > **Search from the TV home screen** (Android TV boxes, **on by default**, device-only `vesper_launcher_search`). `LauncherSearchProvider.kt` (+ `LauncherSearchIndex.kt`, res/xml/searchable.xml, authority `<applicationId>.search` via `resValue`, `buildFeatures.resValues`) answers from disk without the UI: Dart's `LauncherSearch` (lib/services/launcher_search.dart) writes `files/launcher_search/` scope.json (shown playlists, hidden groups, PIN-locked groups (opened or not), a kids profile's allowlist, adult words, labels, catalog path) + live.tsv (visible live channels minus locked / adult, one per name) + hub.tsv / hub_items.json (Media Hub titles of the rows loaded this run, never Other; none for kids) ~45 s after start and 3 s after each trip to the background, only what changed; movies / shows are read from the catalog database (own WAL connection, SELECT only) through that scope. Answers only the GLOBAL_SEARCH holder, adb shell and the app. A result = `vespertv://launcher/find?t=&id=` (or `k=` / `q=`): `LauncherChannels` pending link -> `LauncherSearch.resolve` checks it again for the viewer in use (`PlaylistManager.launcherMovie` / `launcherShow`) -> `openLauncherCard` (channel plays, movie / show / Media Hub page, "search in VesperTV" = Search with the text). Send log `LauncherSearch: on, live N, movies N, shows N, Media Hub N (P playlists)` / `off`; logcat tag `VesperSearch` (counts, ms). 2 strings x 8; remote.html row + guide.json; dev-notes/features.md "The TV launcher's search finds VesperTV's titles". Media Hub index = rows loaded this run, else the earlier run's minus sources off / under Other. Tests: launcher_search_test (12), LauncherSearchIndexTest (Kotlin, 11); analyze 16, full suite 4051. Emulator (Android TV 16): provider answers in 1-16 ms, also with the app stopped; live / movie / show / Media Hub results and "search in VesperTV" open right, cold and warm; the image has no Google app for Android TV, so **the launcher's own result row was not seen: needs a real Android TV box** (and Google TV / Fire TV won't show it). Apple: not built (iPhone / Mac Core Spotlight possible; Apple TV search = the TV app's partner catalog).
- **Claude, 2026-12-07 - Play on TV from a phone (`claude/play-on-tv`, worktree `VesperTV-claude-playontv`, from main
  9a8762b3, uncommitted; APK 1.0.76-dev.1230):** owner: "Play on TV option from a phone. Using same wifi or maybe with
  syncd devices" -> both (Wi-Fi first, the sync relay otherwise); Discord '"Play on Tv" button on Phone'. A phone
  (Android, iPhone) picks a live channel / movie / episode / show / Media Hub title > Play on TV > a TV by name; VesperTV
  open there plays it from its OWN playlists (no stream URL travels; found by a hash of the provider account like
  `matchSyncPlaylists`, the raw id, then the name / season + episode), through the AI `play` tool's paths, so profiles,
  history, Continue Watching and the parental PIN apply (a PIN-locked group asks on the TV). From the player, a movie /
  episode goes on at the same point and pauses on the phone. Receivers: TV boxes + Apple TV (on by default), computers
  (off; Settings > Backup & devices > Play on TV, Forget allowed phones), only while VesperTV is in front. Discovery:
  UDP probe port 47631 (broadcast + the phone's /24 unicast sweep: no Bonjour / mDNS plugin, iPhone needs no multicast
  entitlement), TV HTTP server port 47632 (`/vtv-play/hello` one-time challenge, `/vtv-play/send`). Trust: same sync =
  AES-GCM with keys derived from the sync secret; other phones = X25519 pairing + "Allow <phone> to play on this TV?" once
  (key remembered, device-only `play_on_tv_dev_*` keys never transferred / synced). Relay: `tools/pair_relay/play_link.py`
  (memory only, `/api/sync/<id>/play` long-poll 50 s, `/play/<slot>`, `/play/reply`, sealed bytes, live places only,
  limits) + `"play"` in the devices list; **NOT deployed** (README "Play on TV redeploy"). TV's sealed sync label carries
  its Play on TV id + LAN address. Code `lib/services/play_on_tv/`, `screens/play_on_tv/play_on_tv_host.dart`,
  `widgets/play_on_tv_sheet.dart`; entries in the hold menus (live channel, posters via `showTitleHoldMenu(playOnTv:)`,
  Home rows, episodes: hold on a phone now opens a small menu), movie pages, the player's More (Android + iPhone).
  Details dev-notes/features.md "Play on TV"; remote.html 2 rows + guide.json; 23 strings x 8 (Sonnet agent). Apple:
  NSLocalNetworkUsageDescription text only (ios / tvos / macos). Tests: play_on_tv_protocol_test (8), _resolve_test (6),
  _lan_test (5, real loopback sockets + a fake relay), relay test_play_link.py (8) + smoke step. Untested: real devices
  (two emulators were busy), the tvOS / iOS builds (sockets on tvOS, the iPhone's Local Network prompt), the VPS relay.
- **Claude, 2026-12-07 - stable 1.0.75+1224 released** (owner: "make sure nothing is left aside and /cutr we missed our Sunday release", a Monday). Owner's pick of what ships: test build 1213 + `claude/highlights-team-day`, `claude/m3u-xtream-auto`, Apple's `claude/m3u-live-groups`, `claude/vmusik-auto`, `claude/ai-music-save`, `claude/programme-search`, `claude/home-continue-done` (merged here). Held for test build 1.0.76-dev.1225 later that day (owner: "The others for a test build later today"): Apple's `claude/vmusik-server` (df41e330) and `claude/saved-follow` (aace8b7e); local branch `claude/main-all-nine` (8408ffa1) = all nine merged, full suite 4090 green. Still held on purpose: the Google TV Streamer rule (`claude/streamer-compat`, waits for #23's reporter), `claude/linux-gpu` (#30), the mpv LiveCopy (`claude/shared-fixes-1092`), `claude/hub-prewarm` (dropped), `claude/reddit-helper` (blocked), `claude/debrid-resolve` (parked). Analyze 16, 4039 tests. Android + Windows + Linux + Mac. main then moves to 1.0.76.
- **Claude, 2026-12-06 - Movies / TV Shows: the remote stuck on What's New's Play (same branch `claude/highlights-team-day`):** Kal-el23 (Shield, test build 1213, LOG-DP9SR9 + video; owner: "Same Shield Kal El remote focus issue with the tv show and movie tab"): "just can't move have to close the app". With the slideshow up, Up / Down on its buttons went to `_moveBrowseRowFocus` with the row index / keys of the poster rows shown last and asked an unbuilt poster for focus (Flutter keeps such a request and lands it when the node attaches): nothing moved, the remote jumped later; Left only armed the rows' press-twice edge. Now Up = the pill, Down = the categories on the row under What's New (1215 had Down do nothing: his 1215 log LOG-CSEETN was ~40 Downs in a row between the slideshow and the pill, "Still happening"; APK 1218), Left = the groups at once; row moves scroll an unbuilt row in and focus it when built; Right from a category while the slideshow loads stays; the left-edge hint fits. Send log `BrowseFocus:` + `KeyTrace:` (Movies / TV Shows / Favourites: every remote press, the focus before / after with its place and "unbuilt", 400 a run). Row in dev-notes/bugs-and-fixes.md; rule in §10. test/top_pill_whats_new_test.dart (+1, fails on the old code). Shared Dart (Apple TV too). Not on a box yet.
- **Claude, 2026-12-06 - team schedules dropped every finished game (`claude/highlights-team-day`, worktree `VesperTV-claude-hlteam`, from main 2185a3fa, uncommitted):** owner (Homatics, test build 1213): "In the highlights if I select a team for yesterday it say no game has finished for that day but in the main section ... I see all games and the highlights". ESPN's team schedule gives a finished game's competitor one leader category as an object where the scoreboard has a list; `_scoreboardLeaders` cast it `as List`, threw, and the per-event catch in `parseEspnTeamSchedule` dropped the game (Montreal's real schedule: 30 finished games of 84 lost). So Highlights with a team found nothing, and My Teams' "Last game" line never showed. `_leaderCategories` takes a list or one object and skips anything else. Checked against ESPN's real NHL / NBA / EPL / college football schedules for 2026-12-05. Row in dev-notes/bugs-and-fixes.md. test/team_schedule_finished_games_test.dart (2, fail on the old code). Shared Dart (every platform).
- **Claude, 2026-12-06 - M3U playlists switch to their Xtream login by themselves (`claude/m3u-xtream-auto`, worktree `VesperTV-claude-m3uxtream`, from main 2185a3fa, uncommitted):** GitHub #38 (unrealjello, TCL Google TV, LOG-DRNWVE): a synced M3U playlist loaded one entry on the TV while TiviMate had everything; owner: "I thought we added a fix that M3u list gets converted into XC long time ago?" -> "Yes". Add Playlist's `get.php` -> Xtream switch (2026-11-06) only ran when a playlist was saved. Now `XtreamSwitch` (shared) also runs in PlaylistManager before an M3U download: a playlist with no copy on this device (came through sync) at start, and Update Content; also a short link whose redirects end at a whole-catalog `get.php` (`loginOf` / `redirectTarget`: headers only, 8 s in all, stops at the get.php, logs no address). **Owner (via the apple session, Dwayne LOG-YJRPX8): "make sure it won't break anything"**: channel ids change with the switch (M3U tvg-id / `ch_N` -> Xtream EPG id / `xt_live_N`), so `PlaylistManager.xtreamSwitchBlocker` keeps the M3U, before any request, when anything is saved under them for any profile (`StorageService.channelDataFor`: per-playlist hidden channels / edits / order / guide links + any key or value naming `<playlistId>::`, What's New caches left out), for File playlists, a WireGuard tunnel or a DNS choice, and a `get.php` with filter parameters (`plainExport`). Edit login on an existing M3U with such data keeps the M3U too (it switched since 2026-11-06 and dropped them). No login / a refusal is remembered 7 days per link hash (`keyXtreamSwitchChecked`, device-only, never the link). A list's own channel links are never used to find a login (apple's step 2, declined: a curated m3u4u-style list carries the provider's login and would become the whole catalog). The switched profile syncs to the other devices (their device-only per-channel memories, e.g. audio track per channel, start over). Row in dev-notes/bugs-and-fixes.md. test/xtream_switch_test.dart (11; the keep-the-M3U case fails without the blocker). Reply posted on #38 (Edit login > Save meanwhile). Shared Dart (every platform). Not box-tested.
- **Claude (apple session), 2026-12-06 - M3U live groups named like series / movies stay in Live TV (`claude/m3u-live-groups`,
  worktree `VesperTV-claude-m3ulive`, from main 2185a3fa, uncommitted):** Dwayne (Discord, LOG-YJRPX8, Google TV Streamer,
  1213, M3U): Group Management listed live groups ("UK| APPLE TV+ SERIES RAW", "UK| REALITY SHOW TV RAW") under TV Shows;
  load `live 19836, movies 85, shows 71 (71 episodes)`. `M3uParser.groupCategory` went by the group name. `M3uParser.tabOf`
  (parser, `M3uList`, `m3u_import`, `withCatalogType`): in such a group a live link (`liveLink`: .ts / .m3u8, `/live/`, Xtream's
  `/user/pass/<id>`, Dispatcharr proxy) = Live TV unless it plays a file (`onDemandLink`) or the name is an episode; other
  links keep the group's tab; Xtream `/movie/` `/series/` unchanged. Row in dev-notes/bugs-and-fixes.md; §10 rule.
  test/m3u_live_groups_test.dart (7); m3u_catalog_cache_test's fixture gives films a file link. Shared Dart (every platform). Dwayne confirmed on test APK 1219 ("Fixed using that build", after re-adding his playlist).
- **Claude, 2026-12-06 - V-Musik in Android Auto (`claude/vmusik-auto`, worktree `VesperTV-claude-vmusikauto`, from main 2185a3fa, uncommitted; APK 1216):** owner: "Anyway to get the Vmusik to work with my android auto" -> "The square app on GitHub ... worked natively and isn't on play store do what must be done". MusicService is a media3 `MediaLibraryService` + `automotive_app_desc` (media) + the `MediaBrowserService` action: the car's tabs Quick picks / Liked songs / Playlists / Recent, its search, a picked song, "play X" by voice, Play with nothing loaded = the last queue (`MusicCarLibrary`, MusicCar.kt). Lists and plays are Dart's (`MusicCar`, music_car.dart, channel `vespertv/music_car`): a picked song goes to Dart's MusicPlayer and `onSetMediaItems` fails (media3 1.9.2's legacy path ignores that), so the queue stays Dart's. App closed: V-Musik's own Dart (`MusicBrain`: a headless engine on `musicCarMain`, SharedPreferences + JNI plugins + SecretBox). One Dart at a time; the next one takes the playing queue over (`MusicPlayer.adoptNative`, MusicLink `queue`, never sent again); MusicLink holds car calls and song lookups until Dart's "ready" and drops events before it; "a car" = the service bound with the browser action. List covers through `MusicArtProvider` (content://, only YouTube covers it listed). main.dart: no channel resumes over music that plays (`_musicPlaying`, launch + warm return). Sideloaded: Android Auto's Unknown sources must be on. Details: dev-notes/v-musik.md "Android Auto"; remote.html row + guide.json. Tests: music_car_test (18), MusicCarTest (5). Phone emulator with a platform MediaBrowser client: lists, covers, play, voice, Next, takeovers both ways, the idle save, resume. **Owner-confirmed in his car** (Xiaomi phone, APK 1216 from its own DL link: "Work on my android auto"); 1216 is also on the alpha link (alpha testers moved to main). Same branch: the top notice keeps its dark pill with Transparent popups on (its text ran over V-Musik's search field; the setting is for reminders and goal alerts), row in dev-notes/bugs-and-fixes.md, top_notice_overlay_test (+1); APK 1217. Next build > 1217.
- **Claude (android session), 2026-12-06 - AI apps save albums / artists to V-Musik's Library (`claude/ai-music-save`,
  worktree `VesperTV-claude-aimusicsave`, from main 2185a3fa, uncommitted):** Discord (an AI app told a viewer: "Ask the
  VesperTV developer ... to add 'save album' and 'save artist' to the AI tools. Once they do, I can fill those sections in
  one go from your backup"); owner: "All three". `music` tool actions **save** (albums "Artist - Album" + artists by name +
  album / artist refs, up to `_musicSaveMax` 100 per call, 4 lookups at a time; an album only when its title, editions aside
  (`_musicBaseTitle`), and its artist (in the card line) agree, both ways round; an artist by the same name, a leading
  "The" aside (`_musicArtistKey`); answer saved / already_saved / not_found / library_now), **unsave** (looked up in the
  Library, no search) and **saved** (kind albums / artists / playlists, refs, counts, 300 per kind). One TV question per
  call for remote apps (2 strings x 8). `MusicLibrary.setSavedMany` = one write (new ones on top in order, saved ones keep
  their place). vesper_help overview + topic "music"; remote.html row + guide.json. test/vesper_music_tool_test.dart (+4).
  Analyze 16. AI apps must reconnect the connector to see the new actions. Not run against the real YouTube Music API.
- **Claude (android session), 2026-12-06 - programme search in Search (`claude/programme-search`, worktree
  `VesperTV-claude-progsearch`, from main 2185a3fa, uncommitted):** Discord suggestion "Program search" (AlaskanAxeman: "search
  for programs when doing a search like on Tivimate"); owner: "All three". Search has a **Programmes** row right after Live TV:
  the guide's shows whose title holds every word typed, on now or in the next 7 days, soonest first, on the viewer's own
  channels only (`visibleChannels('tv')` by `normalizeEpgId(epgId)`, first copy; a guide channel none of them shows is left
  out). `EpgService.searchProgrammes`: the guide's titles once (`EpgDatabase.titlesBetween`, DISTINCT), folded off the UI
  isolate above 2000 (`prepareProgrammeTitles`, `compute`), ranked like channel names (`rankProgrammeTitles` = TitleSearch:
  case, Latin accents, any script; SQLite's LIKE only ignores ASCII case), the 60 best titles' airings
  (`EpgDatabase.programmesTitled`, `title IN`, 300 max). Titles kept 10 min / until the guide updates, loaded when Search
  opens (`warmProgrammeSearch`) and dropped when it closes (`releaseProgrammeSearch`, generation-guarded). Not the Sports Trak
  slice scan (`programmesStartingWithTitle`: 6 slices kept, lowercase-only). Row = cards (logo, title, "On now · 21:00–22:00 ·
  TSN" / day + time · channel); List = `SearchProgrammeTile` lines with the on-now progress; its switch says List, not Grid.
  OK: on now = `_openChannel`, later = `openProgrammeActions` (programme_actions.dart: the channel schedule panel's
  `showProgrammeActions` call: reminder, record, record series, the Dispatcharr DVR warmed 0.9 s); hold OK = that menu. 1
  string x 8 ("Programmes", after "On now"). remote.html row + guide.json. Tests: programme_search_test (5, a real in-memory
  guide), search_lists_test (+2). Analyze 16, full suite 3987. PC benchmark, 200k programmes / 40k titles: titles read +
  folded 227 ms (while Search opens), then ~100 ms a search. Shared Dart (every platform). Not run on a box.
- **Claude (android session), 2026-12-06 - two Continue Watching rows on Home + Done on the watch list (`claude/home-continue-done`,
  worktree `VesperTV-claude-homedone`, from main 2185a3fa, uncommitted):** Critical (Discord, via the owner): "IPTV continue
  watching on home and a separate row for the media hub continue watching. Users can hide whatever they don't need. Also he
  wants a *Done* (checkmark) on his watchlist". (1) `HomeRowKind.hubContinue` (`hub_continue`, "Continue Watching · Media Hub")
  after `continueWatching`: `_continueRow(hub:)` builds the playlists' cards or Media Hub's (a followed show's NEW / card-less
  notice goes to the row of its kind, `FollowedShow.isMediaHub`); `HomeRows.parse` puts a missing `hub_continue` right under
  Continue Watching, hidden when Continue Watching was (it showed those titles); Watch list / collections still follow the pair.
  `refreshHistoryDetails` now runs for the Media Hub row. (2) `WatchListItem.done` (ms in the JSON, `isDone`, `withDone`),
  `WatchList.setDone`; `load()` = still to watch (saved order) then done, newest done first. Home's Watch list row: hold OK >
  **Mark as done / Mark as not done** first (`_HomeItem.toggleDone`, check_circle like PosterCard.watched, the release tag hidden);
  Media Hub > Watch list and Movies / TV Shows' Watch list rows: hold OK opened nothing but Remove at once, now
  `showWatchListItemMenu` (widgets/watch_list_menu.dart: Mark as done / Remove from watch list / Cancel) + `watched: isDone`.
  Projectivy's Watch Next leaves done titles out. AI `watchlist`: actions `done` / `undone` (by ref or name, the list first),
  `done: true` in list. An older build saving the list drops the marks (unknown field). 4 strings x 8 (Sonnet agent; Greek
  "ολοκληρωμένο" could be reviewed). remote.html 2 Home rows + the Vesper watch list row; guide.json rebuilt. Tests:
  home_continue_split_test (new), home_rows_test (+3, 2 updated), watch_list_test (+4), archive_watch_list_screen_test (hold =
  menu). Analyze 16. Shared Dart (every platform). Not box-tested.
- **Claude (apple session), 2026-12-06 - V-Musik server: a box shares V-Musik, Apple plays it (`claude/vmusik-server`,
  worktree `VesperTV-claude-vmserver`, from main 2185a3fa, uncommitted; android session's keep-awake + standby warning
  merged in from `claude/vmusik-keepawake`):** owner: "Since apple won't have vMusik ... a server ... apple users add it to
  media hub", "Similar to what AIOstream does with jellyfin", "in their car or at the gym", "We never mention YouTube",
  "Build it and use android if needed", "Finish it all". V-Musik settings > V-Musik server (Android, computers): `MusicServer`
  (lib/services/music_server/) answers on 8097 as a Jellyfin-style server, each profile a login (name + a password the box
  makes), `/VesperMusic/v1/` music calls answered by that profile's own `YtmClient`, songs' HLS passed through the box
  (`/Audio/<id>/seg`, HMAC-signed pieces). iPhone / iPad / Apple TV: Media Hub > Jellyfin with the box's address (Tailscale
  away from home) -> `MediaServerLogin.music`, `ServerMusicCatalog.active`, the V-Musik tab with V-Musik's own screens
  through the new `MusicCatalog` interface (`YtmClient implements` it; `MusicCatalog.current` / `resolveMusicAudio` put the
  YouTube Music client behind `kAppStoreBinary`: `tools/appstore/check_apple_path.sh` = 0 words with the Apple path in the
  build). Lock screen / AirPods / car: `AppleNowPlaying` + Swift `VesperNowPlaying` (both AppDelegate.swift). Not on Apple:
  account sign-in, Spotify import, music videos, equalizer. 33 strings x 8 (+ the android session's 4); remote.html 2 rows +
  guide.json. After an audit (14 confirmed issues, all fixed): sign-in limit counted before the body, capped bodies, piece
  stall timeout, 10 sign-ins per profile, the box never names the service to Apple (`MusicWire.neutral`), the box's
  signed-in account on the iPhone (Home / Library / likes), newest server wins, Android refuses to add one, calls / AirPods
  out pause (Swift). Details, tests, what's unchecked: dev-notes/vmusik-server.md. Tests: music_server_test (12),
  vmusik_server_mediahub_test (9), music_now_playing_apple_test (5), + android's keep-awake / standby warning tests. Real
  service checked through the server on the PC; APK 1221; no device yet; Swift only compiles on the iOS / tvOS CI.
- **Claude (apple session, for the android session), 2026-12-06 - saved state follows an M3U line's channel (`claude/saved-follow`, worktree `VesperTV-claude-savedfollow`, from main 2185a3fa, uncommitted):** MattTheTekie (Discord, LOG-5KKYAS, 1213, RK322x): his Japanese group sorted A-Z came out interleaved after the next update. M3U lines without a tvg-id are `ch_<n>` (their place in the file); lines added above handed those ids to other channels, so his saved order (and hides, editor renames / backups, favourites) landed on the wrong channels. On a list this device downloaded (device-only counters, never a cache restore or a sync's re-check), a saved line id with maybe another channel on it (or a same-named copy moved onto it) is rescued like a missing one, a removed channel's saved state is parked until it is back, and channel order, hidden channels and the editor layer follow, all moves at once; line identities in their own synced key, recorded by new lists and by what each save touched. An adversarial review (19 findings: cold start before the state loads, profile switch, removed channel, same-named copies, sync) was fixed and re-checked. Details: dev-notes/bugs-and-fixes.md (row after Kal-el23's favourites). test/saved_live_lines_test.dart (15; the repro fails on main). No new strings. Shared Dart (every platform). Not on a box; his existing order needs one new A-Z after the update.
- **Claude, 2026-12-06 - test build 1.0.75-dev.1213** (owner: "I want the whole Alpha to go out as a test build with all the other fixes and branches"): Android pre-release from main = every alpha source as synced for alpha 1210 (V-Musik, Live TV extras, Sports Trak highlights, DNS + WireGuard, hub-wide-ready, sports-row-skip, pip-stale-stop, top-notice-clear, favourites, editor-favourites, sub-sync, year-filter, local-file, panel-end, sports-ai-games, game-stats) through `claude/alpha-into-main` (00366798: the alpha tree on 340a4c17, minus the alpha sync tool and the alpha testers' private download link), Apple's `claude/desktop-picture-fit` (514ff66e) and `claude/multiview-stream-info`. The source worktrees still hold the same changes uncommitted: rebase or drop them before more work there. Not merged: linux-gpu, the shared-fixes LiveCopy, hub-prewarm, reddit-helper. Analyze 16, 3980 tests. Not announced (no DISCORD_TEST_WEBHOOK). Next build > 1213.
- **Claude, 2026-12-06 - Multiview: Stream info on every screen (`claude/multiview-stream-info`, worktree
  `VesperTV-claude-mvstats`, from main e3e15631, uncommitted):** AMD (Discord #suggestions, "Option for stream info when using
  multiview", Planned, all builds); owner: "This is for a data pool / stream info on a multiview screen". The Data pool
  overlay's ticked lines on each screen with that screen's own numbers (`MultiviewStreamInfo` in data_pool_overlay.dart: the
  overlay's corner, text sized by the screen and shrunk to fit, clear of the name bar / sound badge / full-screen bar). Its own
  switch `vesper_data_overlay_multiview` (device-only, off): Multiview header **Stream info** (Android, Apple TV, computers),
  screen OK menu **Show / Hide stream info** (Android, Apple TV), Settings > Advanced > Data pool overlay > **Stream info in
  Multiview**. Multiview headers now scroll as one strip (`MultiviewHeaderStrip`: the extra button overflowed the bar);
  `MultiviewCellTile` keeps one Stack so the box never re-parents the video view. 4 strings x 8 languages; remote.html +
  guide.json; dev-notes/features.md (Data pool overlay, last paragraph). test/multiview_stream_info_test.dart (10). Not
  box-tested; mpv only in widget tests.
- **Claude, 2026-12-05 - V-Musik: watch the song's video (`claude/v-musik`, uncommitted):** owner: "I'd like to be able to watch
  the songs video if there is one" (his "video button fails" was Start radio, not a bug). Now playing: a **Video** pill when the
  song has a music video; hold menu: **Watch the video** when it's known. Found (`music_video.dart`, `MusicVideos`): a music
  video is its own; signed in, YouTube Music's Song / Video pair in `next` (`playlistPanelVideoWrapperRenderer.counterpart`, now
  kept on the song as `MusicTrack.musicVideoId` ('mv') instead of a queue entry of its own); signed out YouTube Music never
  pairs (probed many songs / clients), so a Videos-chip search then the artist's Videos row, matched by artist + cleaned title
  (live / acoustic / remix / covers / lyric uploads rejected), once per song, saved with the queue. Plays full screen through
  the trailers' path (`YouTubeStreams.resolve().large` in `TrailerVideo`, which gained fit + controls; web player once as a
  fallback); music paused, then the song carries on at the video's point when the lengths are within 10 s. Not for kids, not
  Apple. Emulator (TV, 9103): found, played, resumed. Not checked: phone, computers, signed in, a real box. Details:
  dev-notes/v-musik.md "Watch the song's video". test/music_video_test.dart (23).
- **Claude, 2026-12-05 - V-Musik settings in sections + Sound + Look + Storage (`claude/v-musik`, uncommitted):** owner, with a
  music app's settings: "Just some more settings we can add. Also have dedicated sections for settings instead of a plain list";
  picked Sound, Storage & clean-up, Glass look. First page = sections (account, Playback, Look, Import from Spotify, Storage, App),
  each a page of cards that open in place (`music_settings_parts.dart`; account page `MusicAccountScreen` / `openMusicAccount`).
  **Sound** (a worker): 10-band equalizer + preamp + 15 presets + saved presets (Android: our own media3 AudioProcessor
  `MusicEqualizer.kt` in MusicService's sink only, limiter, 30 ms glides; computers: mpv `af` lavfi equalizer, preamp in mpv's
  volume lowered by the peak), Output device (Android `setPreferredAudioDevice` by kind + address, `MusicOutputs.kt`; mpv
  `audio-device`), Data saver (YouTube's HE-AAC rendition 233 beside 234); `MusicSound` (device-only key `vesper_music_sound`,
  backups keep it); fixed: mpv levelling was cubed (-3 dB = -9 dB). **Look**: `MusicLook` (per profile `vesper_music_look`):
  phone glass (Frost, amount, Colour, Tint, edge light, live preview) via `PillGlass` on `PhonePillShell` (other pills
  unchanged), Now playing background. **Storage**: sizes + Clear covers / listening history; covers in their own cache
  (`persistentCacheManager('vmusik_covers')`). Details: dev-notes/v-musik.md "Settings in sections...". Tests:
  music_settings_sections_test (7), music_sound_test (20), music_equalizer_screen_test (4), MusicEqualizerTest (10),
  MusicOutputsTest (4). Not checked on a device: the equalizer's sound, output switching on real hardware, Data saver playing,
  mpv's filter / devices, the glass on a real phone.
- **Claude, 2026-12-05 - Vesper AI / AI apps: the `music` tool (`claude/v-musik`, uncommitted):** owner: "Does the AI MCP
  connector has any skill on the musik" -> "Yes and also create a XYZ playlist with # songs. And someone could even add
  artists names as references or specifications". `music` (vesper_ai/music_tool.dart): search / play (song + radio, album,
  artist Mix, V-Musik playlist, liked) / pause / resume / next / previous / now_playing / queue / like / playlists /
  create_playlist / add_to_playlist (the AI's "Artist - Title" picks first via `bestMatch`, reference artists' top songs +
  their Mix radio fill to count 1-100, only_artists, no song twice). Refs t / c / p. vesper_help topic "music". Remote apps
  ask on the TV (2 strings x 8). App Store builds drop it (kAppStoreBinary first). remote.html row + guide.json.
  Details: dev-notes/v-musik.md (last section). test/vesper_music_tool_test.dart (8). Not run against the real YouTube
  Music API or a real AI app yet.
- **Claude, 2026-12-05 - V-Musik holds on the Fire Stick (`claude/v-musik`, uncommitted):** owner: "on my fire stick in vMusik.
  Hold up or hold down didn't jump to the top menu or player pill. It simply rapids fire". `MusicHoldKeys` restarted its two
  seconds on every key-up; a remote repeating a held arrow as new presses gets a release made up by Flutter before each one
  (`synthesized`), or sends press, release, press... A hold now goes on through those (made-up release, or a press within
  `HeldKeySwallow.repeatGap` 90 ms), and `HeldKeySwallow` swallows through them too (shared: player arrow holds, Sources
  drawer). Send log `MusicHold:` = which way the remote sends a hold. Which way the owner's Fire Stick sends it is not known
  (not on adb); the player's arrow holds still end on any release. Details: dev-notes/v-musik.md (Remote round). Tests:
  music_hold_keys_test (8; the focus-tree case fails on the old code), live_source_drawer_back_release_test waits out the gap.
- **Claude, 2026-12-05 - V-Musik: related videos, kids profiles, remote rows, TV pill, typing (`claude/v-musik`, uncommitted; APK 1202):**
  owner's screenshot ("old number sev": racy videos in Videos) + "rows wrap ... a random spot", "the player bar should
  retract to a small pill ... Holding down 2-3 sec ... Holding UP ... top pill" + an onn user ("You cannot go down to
  those results"). (1) `MusicSearchFilter`: Videos (and the quick results while typing) keep only videos sharing the
  words typed (YouTube pads vague searches; Restricted Mode keeps them). (2) Kids profiles: `YtmClient.kidsProfile` ->
  `enableSafetyMode` on every request + no music video anywhere (`MusicKids`, `MusicTrack.isVideo`). (3) Left / Right
  along the focused row, ends stay (`MusicRowsKeys` -> `MusicRows.side`; the old direction search went into the Songs
  grid). (4) TV mini player = a 400 px pill that opens into the bar with the remote on it (`MusicTvMiniBar`); hold Down
  2 s = the bar, hold Up 2 s = the tabs (`MusicHoldKeys`); album / artist pages too. (5) `TvTextFieldGate` asks Android
  whether a no-inset keyboard is still up when an arrow arrives (`keyboardShown`, Android 11+, not Fire OS): Google TV's
  floating Gboard closes on Back without telling the app. (6) Songs grid rows 69 px (`SongRow.extent`). Reproduced (5)
  and the row wrap on the Android TV emulator. Details: dev-notes/v-musik.md "Remote, search and kids round". Tests:
  music_search_filter_test, music_tv_remote_test, tv_text_field_gate_floating_test.
- **Claude, 2026-12-05 - V-Musik settings: optional YouTube Music sign-in + merged bars (`claude/v-musik`, uncommitted):** owner: "link my YouTube/Gmail account to V musik- to get my quick picks", "Do option one. It's optional ... we don't keep anything on our server and logging from phone as we usually do", then "I also don't see the settings for Musik" + Square's merged bar. New V-Musik settings page (`screens/music/music_settings_screen.dart`: tabs pill Settings slot on TV / computers, round button on a phone's Home, Library tile, Settings > General > Tabs). Sign-in = Google's page in a web view (`music_google_sign_in.dart`), music.youtube.com cookies + SAPISIDHASH (`YtmClient`), one per profile in its own file (`ytm_account.dart`: Android no_backup + AndroidKeyStore `SecretBox.kt`; never in prefs, so never in Transfer / backups / sync / Send log / AI tools); TV boxes: Use your phone = QR to a page the TV serves on the Wi-Fi, which opens VesperTV on an Android phone (`YtmLinkBridge.kt`, `vespertv://ytm`), the phone signs in and POSTs the sign-in sealed with the QR's key straight to the TV (`ytm_link.dart`); iPhone users sign in on the TV. Signed in: Home = the account's own Home, Library = its playlists / albums / artists (`ytm_library.dart`), likes and counted plays go to the account (history switch). Phones: Merge the bars when scrolling (off; `MusicPlayer.mergeBars`, `MusicScreen._phoneBars`). Settings > Profiles & startup > Open on: V-Musik (owner: "I'd use my VesperTV app on my phone for the music 90% of the time"; device-only like every Open on choice, no channel resumes at start). Import from Spotify inside V-Musik (owner: "Build option 1 and 2 ... these settings should all be within V musik ... Almost as if V-Musik is a standalone app within vesper"): the whole library from Spotify's data download (`spotify_export.dart`, `spotify_library_import.dart`, TV gets the ZIP from any phone's browser: `spotify_file_server.dart`), one playlist by link, or the transfer-service guide; V-Musik settings: Import + Open VesperTV on V-Musik. Sign-in page on a TV: `WebViewFocus.kt` gives the web view Android's focus (the D-pad reached nothing before). 90 strings x 8. Details: dev-notes/v-musik.md (last two sections). test/ytm_account_test.dart (18). Not checked: a real Google sign-in, the D-pad in the sign-in page on a box, the merged bars on a phone.
- **Claude, 2026-12-04 - V-Musik: music from YouTube Music (`claude/v-musik`, worktree `VesperTV-claude-vmusik`, from main 340a4c17):** owner: "the music section ... adapt it to V-Musik" (Square), then "V musik- all your recommended. Keep it organic with quick picks (based on history) and all the rest a music app offers" + his Square screenshots. Its own tab (Android + computers; never Apple: `MusicPlayer.supported`); signed-out YouTube Music (InnerTube WEB_REMIX, `services/music/ytm_client.dart` + `ytm_parser.dart`); the sound = the **Vision Pro client's HLS audio-only rendition (itag 234)** through `YouTubeStreams.resolveAudio` (the itag 140 / 251 files stop after ~1 MB without YouTube's token, measured 2026-12-04); loudness levelling from `playerConfig.audioConfig`. Android plays in `MusicService.kt` (media3 `MediaSessionService`, own ExoPlayer; songs are `vmusik://<id>` resolved through Dart by a `ResolvingDataSource`; `addSession` or no notification) via `MusicLink.kt` (`vespertv/music`); computers through `MpvMusicEngine`. `MusicPlayer` (queue, radio that keeps going, shuffle, repeat, sleep timer, plays at 30 s), `MusicLibrary` per profile (library synced; plays + queue device-only), Home quick picks from history, Spotify import (embed page). Music stops the live channel; a channel pauses the music. Details: dev-notes/v-musik.md. Emulator-checked (phone, landscape + portrait); D-pad on a TV box not yet.
- **Claude, 2026-12-04 - Live TV extras from Nuvio One's list (`claude/live-tv-extras`, worktree
  `VesperTV-claude-livetvextras`, from main 340a4c17, uncommitted; APK 1179 = items 1-4 + 7, APK 1180 = all, not installed):** owner after
  the Nuvio One review ("7 we can add that. 8. We can add..."). (1) **Sleep timer** in the player options (15 min - 2 h or the
  programme's end, Still watching? a minute before; `services/sleep_timer.dart`). (2) **Guide times** per guide link (-12 h
  to +12 h, `XmltvParseSetup.shiftMinutes`). (3) **Each live channel keeps its audio track** (`AudioTrackPreferences`
  `live:` keys, 300 max). (4) **Timeline Left on the programme on now: tap = groups, hold = earlier programmes** (Zeek,
  Discord). (7) **Editor clean-up presets** (country tags the playlist uses, quality tags, 24/7, decorations). (8) **Groups /
  categories locked with the parental PIN** (hold OK > Lock with PIN): listed with a padlock, everything inside hidden
  everywhere else until the PIN opens it; `hiddenGroups` = saved hides + locked groups, save paths use
  `savedHiddenGroups` (a lock never becomes a hide). Details: dev-notes/features.md "Live TV extras from Nuvio One's
  list". 25 strings x 8 languages; remote.html + guide.json. Apple: Sleep on Apple TV's options row, the iPhone pill's More
  and computers' bar, mpv live audio memory and the mpv lock gate are shared code, not run on an Apple device. Not box-tested.
- **Claude, 2026-12-04 - Sports Trak highlights (`claude/sports-highlights`, worktree `VesperTV-claude-highlights`, from main
  340a4c17, uncommitted):** owner after the Nuvio One review: "Sports highlight yes for all your recommended". A finished
  game's hold menu (first) and stats window: **Highlights** = ESPN's videos (summary `videos`, country lists ignored) + NHL's
  condensed game / recap / every goal (api-web.nhle.com score feed, Brightcove links asked for at play time with the key
  NHL's player script carries; French versions in French) + MLB's condensed game / recap / clips (statsapi). OK plays full
  screen, the rest follow at each real end (both players). Not in App Store builds (`kAppStoreBinary`). Details:
  dev-notes/features.md "Sports Trak highlights". 6 strings x 8 languages; remote.html + guide.json. Tests:
  game_highlights_test (9), game_highlights_sheet_test (2). Not box-tested.
  **+ Highlights page (apple session, 2026-12-05, owner: "Can you build a highlight specific section in sports Trak ...
  Select a league and see the highlights, filter by times, day or teams or team and time/date"):** Sports Trak tools row
  > **Highlights** (after My Teams, never in App Store builds) = `SportsHighlightsScreen`: league chips, Day (last 3 / 7
  days, one day back to 13; a team adds last 30 days + this season, read from its season schedule), Team (All teams, My
  Teams first), finished games newest first with a video count where the remote rests; OK = the game's videos, hold OK =
  the game menu. 12 strings x 8; remote.html + guide.json; dev-notes/features.md "Highlights page".
  test/sports_highlights_screen_test.dart (10). Not box-tested.
- **Claude, 2026-12-04 - WireGuard per playlist (`claude/dns-choice`, with the DNS choice below, uncommitted):** owner:
  "Wired guard. Per playlist. Your recommended. Import on each device. Leave it out." + "install the tool chain on the pc"
  (Go 1.27.4 at `C:/src/go`). VesperTV's own Go engine (`android/wireguard`: wireguard-go + gVisor netstack in user space, no
  VPN permission) started per tunnel by `WireGuardEngine.kt`; built by the `buildWireGuardEngine` Gradle task (arm64 pure Go,
  armv7 / x86_64 with the NDK's clang). Dart `PlaylistWireGuard`: wg-quick files kept on the device only (`_transferSkipPrefixes`:
  never synced / transferred / backed up; Android's own backup never sees them either: `no_backup/wireguard.json`, owner
  2026-12-05), a tunnel per playlist; `PlaylistDns.connect` sends a tunneled playlist's hosts
  through engine relay ports (never direct), the player through header `X-VesperTV-Tunnel` -> vendored `StreamTunnel.java`
  (OkHttp sockets to relay ports, names kept as names). Before playing: health check, else **Play without WireGuard?**.
  Settings > Playlists & sources > WireGuard (paste / link / file / From phone over Wi-Fi), Playlist Manager + Add Playlist
  pickers. Recordings, downloads and the external player stay outside the tunnel (owner, 2026-12-05); not yet: computers /
  Apple. 36 strings x 8 languages. Details: dev-notes/features.md
  "WireGuard per playlist", android/wireguard/README.md. Tests: playlist_wireguard_test (11), StreamTunnelTest (7), Go
  engine_test (5). Checked end to end on the Android TV emulator with `android/wireguard/testpeer` (see below).
- **Claude, 2026-12-04 - a playlist's DNS (`claude/dns-choice`, worktree `VesperTV-claude-dns`, from main 340a4c17,
  uncommitted):** owner after the Nuvio One review ("9 we can add"; recommendations taken). Settings > Playlist Manager > a
  playlist > **DNS** (Android): System / Cloudflare / Google, this device only. Dart: `PlaylistDnsOverrides` (every
  HttpClient, a playlist's hosts only; DoH JSON to 1.1.1.1 / 8.8.8.8, the other on failure; System = the system first,
  then DoH for a name it can't find). Streams: header `X-VesperTV-DNS` -> vendored `StreamDns.java` = OkHttp + DnsOverHttps
  (media3-datasource-okhttp + okhttp-dnsoverhttps 4.12.0); no header = the default source as before. **Apple TV / iPhone
  (apple session, 2026-12-05, owner: "Do one and two completely"):** `PlaylistDns.supported` (Android + iOS/tvOS) installs the
  overrides and shows the row; mpv / AetherEngine streams open through `PlaylistDnsRelay` (loopback, token, the playlist's DNS
  for every host of the stream via `PlaylistDns.connectAs`, HLS playlists rewritten, the rest streamed through) from
  `openDesktopStream`; FFmpeg checked on the PC (TS, HLS, AES HLS), not on an Apple device yet. Not yet: Android recordings,
  computers. Details: dev-notes/features.md "A playlist's DNS". 4 strings x 8 languages. Tests: playlist_dns_test
  (5), StreamDnsTest (5). Not box-tested.
- **Claude, 2026-12-04 - lighter guide updates + a read connection (same branch `claude/hub-wide-ready`; owner: "it feels like the app has slow down on launch" ... "You can make the EPG lighter"):** his launch: a 5-guide update 507 s (~211k programmes rewritten at 0.5-2 s per 1000), guide reads waiting up to 17.6 s. `EpgDatabase.startSync` / `syncBatch` / `finishSync` (schema 4, column `h` = `rowHash`): only new / changed rows are written, rows not sent again deleted after a complete guide, rows gone past left to the trim. Android: guide reads on a second read-only connection (WAL), falling back to the main one. PC benchmark 208k rows: same guide 2.2 s -> 0.55 s, window +3 h 2.6 -> 1.2 s; box not measured yet (Send log `(W written, U unchanged, R removed)`). Interval stays synced (owner: "users would prefer a sync'd EPG"); each device still downloads its own guide. Details: dev-notes/tv-guide-speed.md (last section). test/epg_light_update_test.dart (9).
- **Claude, 2026-12-04 - Continue watching on Trakt matches Trakt (same branch `claude/hub-wide-ready`; owner: "Critical still reports issues with trakt"):** Critical (Discord): "How do I update my continue watching on trakt list .. it doesn't match what's currently on trakt". The row was only Trakt's paused items (`/sync/playback`) and was kept 12 h like any catalog. TV Shows now = Trakt's own Continue Watching, `/sync/progress/up_next_nitro?intent=continue` (Trakt's API contract; debrify does the same) + shows of paused episodes, latest first, hidden / dropped shows out; Up Next failing = paused only (`TraktContinue:` log). Tracker Continue watching rows: stale after 5 min, read again after each stop / pause scrobble (`refreshTrackerContinue`). Row in dev-notes/bugs-and-fixes.md; remote.html row + guide.json. test/trakt_continue_test.dart (6). Not run against a real Trakt account: ask Critical to try the APK.
- **Claude, 2026-12-04 - Channel name width + scrollable release notes (same branch `claude/hub-wide-ready`; owner: "Check the two suggestions in discord that I tagged with Planned. Here's the photos to match each one and proceed"):** (1) Settings > Appearance > Live TV > **Channel name width** (Timeline, not with Logos only): Normal / Wide / Wider = the channel column x1.3 / x1.6 (264 -> 343 / 422), at most 45 % of the screen (`guideColumnWidth`; per viewer `vesper_guide_name_width`; AI key `guide_name_width`). (2) **Release notes**: the launch update popup shows the whole notes formatted (`ReleaseNotesText`) in a box the remote scrolls (`ScrollingNotes`: Up from the buttons, Down past the end = Update; TV hint), its three buttons on one row from 600 px (ModeButton fills its width, so they always stacked); Check for Updates' notes scroll the same way; **Settings > Backup & devices > Release notes** lists GitHub's releases (test builds on the Test channel, Installed marked) and opens each one's notes (`AppUpdateService.releaseHistory`). Not on App Store builds. Details: dev-notes/features.md "Channel name width", "Release notes". 10 strings x 8. Tests: release_notes_test (5), guide_logos_only_test (+4). Not box-tested.
- **Claude, 2026-12-04 - Logos only (same branch `claude/hub-wide-ready`, owner: "Can we add a option to hide channel names keeping the logos only" -> "narrower and logo is the way. Build it"; APK 1175 = this + the Media Hub fixes below):** Settings > Appearance > Live TV > **Logos only** (per viewer `vesper_guide_logos_only`, off; AI key `guide_logos_only`): the Timeline shows number + a logo twice as wide as tall (84 x 42 on a 64 px row) without the name and its channel column narrows to them (`_ChannelLabel.logosOnlyColumnWidth`: 136 px with numbers, was 264; 108 minimum for the search + day buttons); the live list's logo box doubles in width and the programme takes the name's line. No logo / a logo that fails = the name. Details: dev-notes/features.md "Logos only". 2 strings x 8 (main maps: the first try landed in the `k..Streams` maps, vesper_settings_tool_test caught it). test/guide_logos_only_test.dart (3). Analyze 16, 3561 tests. Not box-tested. Next build > 1175.
- **Claude, 2026-12-04 - Media Hub wide cards open with their picture + the focused card's top no longer cut (`claude/hub-wide-ready`, owner: "Do 1. And also when the title gets the focus the top of its poster gets cutoff by the backdrop"; APK 1174):** LOG-Y7F953 (Fire Stick 4K AFTKRT, 1170, video): nothing moved by itself (a remote click before each move); after 2 s the card widened into an empty box, the logo popped in, the backdrop faded in. (1) `WideCardArt` (widgets/wide_card_art.dart, `HdImageHold` in hd_network_image.dart): 0.3 s into the rest the Media Hub tab and collection pages load the wide card's backdrop + logo at `PosterCard.wideArtDecodeWidth` / `wideLogoDecodeWidth` (same image-cache entries the card uses) and widen at 2 s (0.5 s with card trailers) or once the backdrop is in (logo 1 s more at most); a backdrop that fails keeps the poster (card trailers: still widens). (2) `RowSideClip` (widgets/row_side_clip.dart): those rows' ListViews are `Clip.none`, cut at their sides only (the row's own clip cut the 1.10 zoom's top edge; the page backdrop was already under the rows), + 6 px room under each row title (`_zoomRoom`, rows 6 px taller). Rows in dev-notes/bugs-and-fixes.md. Tests: hub_wide_card_ready_test (7, fail on the old screen), `WideCardArt.debugLoad` in flutter_test_config. Analyze 16, 3558 tests. Shared Dart (every platform). Not box-tested. Next build > 1174.
- **Claude, 2026-12-05 - phones: native video surface off by default (same branch `claude/sports-row-skip`, APK 1201):**
  owner's phone video (stable + alpha): Sports Trak with a live game in the small player, every scroll down glided back to
  the top (a two-row page = ~160 px of room) with the video black each time; owner: Settings > Advanced > Device fixes >
  Native video surface (beta) off "fixed it for me". The surface became default on for every Android device on 2026-10-25
  (9095148a) though it was made for TV boxes; on a phone the SurfaceView moved under each scrolled frame (relayout of
  `android.R.id.content`) made the page lose its place. Not reproduced on the phone emulator (vesper_bg_test, also with a
  live game; a diagnostic build showed no hero or page change). Now: untouched = on for a TV box, off for a phone / tablet,
  an explicit choice kept. MainActivity `nativeVideoSurfaceOn()` / `isTelevisionDevice()` (shared with the `isTelevision`
  channel), `StorageService.getNativeVideoSurface(onByDefault:)`, `AppPreferences.nativeVideoSurface` uses
  `isTelevision` (read after it is set in main.dart). Emulators: phone starts "native video surface off" and plays the
  preview through the platform view; TV still ON. test/native_surface_preferences_test (+4). The cause itself (why the
  moving surface shifts the page) was not pinned down: phones simply don't use it now.
- **Claude, 2026-12-05 - Sports Trak skipped Later today on remote presses (`claude/sports-row-skip`, worktree
  `VesperTV-claude-sportsrow`, from main 340a4c17, uncommitted; APK 1200):** LOG-HH6T7J + video (alpha tester, onn 4K
  box, 1198; "also on stable"): in Sports Mode with a game in the big player, Later today was never reached again: from
  Live now one Down did nothing and the next went to Tomorrow; from Tomorrow's See all the same upwards. Not lag (that
  window had < 5 slow frames). Later today's remembered card was far along the row; the big player and back built every
  row again from its start, and the card's node still held its old context (Flutter never clears it), so
  `_focusModeCard` took it for built: no jump, `ctx.mounted` false = no focus, while `_focusZone` moved `_zone` on.
  Reproduced on the Android TV emulator (Alpha 1198: Right 12 cards in Later today, Up to the big player, Down x2).
  Fix: `_cardBuilt` (mounted context), `_focusRowCard` (both layouts; jumps the row, focuses after the frame, a second
  jump, then the nearest built card of that row; a newer request or a real focus move cancels a waiting one),
  `_jumpRowTo` measures a built card (the Hold hint under a card can be wider than the card: a long translation or font
  made every card wider than `widthOf`), regular Sports Trak's Left / Right and See all return check `mounted` too.
  Row in dev-notes/bugs-and-fixes.md; §10 rule. Tests: sports_mode_test (+2, both fail on the old code). Analyze 16,
  3553 tests. Emulator: 1200 reaches the remembered card after the big player. Shared Dart: Apple TV / computers too.
  Not on a real box yet. Next build > 1200.
- **Claude (android session), 2026-12-05 - phones: full screen paused after a trip to Home (`claude/pip-stale-stop`,
  worktree `VesperTV-claude-pipstop`, from main 340a4c17, uncommitted):** cillfog (Discord, LOG-N4EPNR, 1170) and the owner
  (LOG-UPYRTT, alpha 1198, Xiaomi): Sports Trak's small player -> full screen "sometimes" paused, Play resumed it. The
  "stopped" Android sends on every `onStop` (for a closed PiP window) was kept by Flutter's channel buffer while no
  full-screen player listened, then delivered to the next one's handler = `controller.pause()`. Every phone mini player
  -> full screen path, not only Sports Trak. `PhonePictureInPicture`: one handler for the app's life (`_listen`), a
  "stopped" while resumed is ignored. Row in dev-notes/bugs-and-fixes.md, rule in §10. test/phone_picture_in_picture_test.dart
  (+2, fail on the old code). Analyze 16, 3553 tests. Not run on a phone (the emulator has no playable channel for this flow).
- **Claude (android session), 2026-12-05 - usenet notice taken down at once (`claude/top-notice-clear`, worktree
  `VesperTV-claude-topnotice`, from main 340a4c17, uncommitted; owner: "apply them after the di5sc0rd bug"):**
  di5cord20 (Discord, LOG-3D38NK, 1170): "Opening the usenet file…" stayed after the file opened. `TopNoticeOverlay`
  ignored a cleared message, so the 90 s notice stayed its full time; `TopNotice.hide` + the overlay rolls it up at
  once. Row in dev-notes/bugs-and-fixes.md. test/top_notice_overlay_test.dart (+1). Analyze 16. Shared Dart (every
  platform shows the overlay; usenet itself is Android only).
- **Claude (android session), 2026-12-05 - Favourites drawer in the player + opt-in Favourites tab (`claude/favourites`, worktree `VesperTV-claude-favourites`, from main 340a4c17, uncommitted):** Discord (Thefibertek, Shield): "Press the right button and it open Favorites group" (TiviMate). Owner: "a favorites drawer that would open on a live stream", "all those arrows / buttons will have the option" (defaults unchanged), "a toggle to put movies and tv shows favorites to the main tab" (Movies + TV Shows only). (1) **Drawer:** arrow choice `favourites` ("Favourites", after Side drawer in `PlayerArrow.actions`: every arrow + hold in Settings > Backup & devices > Remote) -> `_runArrowAction` `case 'favourites'` in `PlayerScreen` and Apple TV's `DesktopPlayerScreen` -> `_openPanel(favourites: true)` -> `PlayerSidePanel(startOnFavourites: true)`. Every side panel has a Favourites tab after Last channels (`_PanelTab.favourites`): `orderedFavoriteLiveChannels(mixPlaylists:)` (the TV tab's Favourites group order; re-read on `favoritesVersion` / after `ensureLiveChannelsLoaded`), logo, name, what's on, playlist name with 2+ playlists, WATCHING; the highlight starts on the playing channel; OK plays on key down (OK on the playing one closes). Opened on Favourites, a found game doesn't jump to This game and `_lastTab` isn't written (a later Left opens the drawer as before). The game-tab fall-throughs now go through `_channelTab`. (2) **Tab:** Settings > Appearance > Tabs > **Favourites** (`AppPreferences.showFavouritesTab`, per viewer `vesper_show_favourites_tab`, off; AI key `favourites_tab`); id `AppPreferences.favouritesTab` = 'Favourites tab' (label via `_tabLabel`, never 'Favorites'); hidden while off or with Movies + TV Shows both hidden. After TV Shows in the tabs column, top pill, phone pill and Sports Mode's rail. A browse tab (`_isBrowseTab`, not `_hasWhatsNew`) reusing the Movies / TV Shows machinery: rail = Movies / TV Shows (jump to the row; none = "No favourites yet." snack), rows = `favoriteMovies` then `hasCatalogDb ? favoriteSeries : favoriteShowChannels` via `_buildFavoritesBrowseRows(rowTitle:, label:)` (starred titles only, not favourite groups; a hidden Movies / TV Shows tab keeps its row out); OK = the title page (Back lands on the row: `_FavoriteCardExtras.row`), hold OK = `_holdMovie` / `_holdSeries` (Remove from Favourites first); rebuilds on every PlaylistManager notify like Movies. Docs: remote.html (Side panel, new Favourites drawer + Favourites tab rows, arrow choices) + guide.json, dev-notes/remote-buttons.md, dev-notes/features.md. 2 strings x 8. Tests: player_side_panel_favourites_test (8), tv_favourites_tab_test (10), player_arrow_remap_test (+2), remote_buttons_test (+1), profile_tabs_test (+1), vesper_settings_tool_test (+1). Analyze 16; full suite 3574 passed (7 skipped). Untested on a box and on Apple TV (Siri Remote arrow -> drawer path has no test). No APK built.
- **Claude (android session), 2026-12-05 - playlist editor Favourites tab (`claude/editor-favourites`, worktree `VesperTV-claude-editorfav`, from main 340a4c17, uncommitted):** Discord suggestion "Favorite group channel editor" (Thefibertek: "edit my channels list and order in the FAVORITE group"); owner: "Through the playlist editor." New **Favourites** tab on the editor page: the viewer's favourite live channels from every playlist, exactly as the TV's Favourites lists them (`orderedFavoriteLiveChannels` with the TV's Mix playlists / Sort favourites; never writes the Mix setting); reorder (drag by the grip, ⤒ ▲ ▼, tap the number for a place, A–Z) then **Save order** (`orderFavoriteLiveChannels` with every id = the whole order; an A–Z / Z–A sort goes back to Original, the page says so); ✕ (starred rows), unstar group and **Add** (search over every playlist the viewer sees, `TitleSearch` like Search, folded names kept per channel in an `Expando` while the editor is open) apply at once with an **Undo** and keep an unsaved order. A row there only because its group is starred is never "removed" with a star toggle (it would ADD a star): ✕ explains and offers to unstar the group; search offers Star it too. Mix off is still one saved order across playlists (the TV's own Move Up / Down crosses playlist runs and labels them), so the page orders one list with playlist tags + a note. Routes `GET /api/favorites`, `GET /api/favorites/find`, `POST /api/favorites/{order,remove,group,add}` (each awaits `ensureLiveChannelsLoaded`; viewer check 409; `lastChange` = tr('Favourites'), no new Dart strings); page deep link `tab=favorites` ready for a TV QR (none on the TV yet). **TV redraw fix:** `PlaylistManager.setGroupFavorited` bumps `favoritesVersion` and `liveViewSignature` gained `favouriteGroups` (a group unstarred from the phone left its channels on the TV tab). Details: dev-notes/iptv-editor-plan.md "Favourites tab"; remote.html row + guide.json. Tests: playlist_editor_favorites_test (9; the 2 redraw tests fail without the fix), editor_favorites.test.mjs (8). Already failing on main, untouched: editor_group_move.test.mjs "move into a custom group" (expects "moved to …", the tag says "moved" since 16a85f65). Analyze 16, 3560 tests (7 skipped). Not run in a browser or on a TV; no APK.
- **Claude (android session), 2026-12-05 - Subtitle sync (`claude/sub-sync`, worktree `VesperTV-claude-subsync`, from main 340a4c17, uncommitted):** Discord suggestion "add subtitle sync like the audio sync". Owner's choices: kept per title (that movie, or every episode of that show; a live channel keeps its own and its catch-up shares it; anything else starts at 0), ±10 s, positive = subtitles later. **UI:** tile `subtitle_sync` after Audio sync (Android TV options row, phone bar + pill's Audio & subtitles page, Apple TV options row, iPhone pill), shown while picked subtitles are on (`SubtitleTracks.trackOn` from `select`, or `externalFor`) or the title has a delay; Subtitles > Subtitle sync in every platform's Subtitles menu (computers: their way in); remote arrow action `opt:subtitle_sync`. Dialog `widgets/subtitle_delay_adjuster.dart` = Audio sync's (Left/Right 0.1 s, a hold 0.2 then 0.5 s, +/-/Reset for touch, a line "Saved for this title / every episode of this show / this channel"). **Memory:** `services/subtitle_delay.dart` (`keyOf`: series key / `title:<id>` / `live:<id>`, `cu_` -> its live channel), JSON `vesper_subtitle_delays` per viewer, last 300 titles, read once per profile, saved 600 ms after a change or when the dialog closes; device-only like the audio delay (`_transferOnlySkipPrefixes`: no transfer/sync, backups keep it). **Android:** vendored `SubtitleDelay.java` (§9), set by `PlaybackService` (its `notifyListeners` checks for a new title / controller) + downloaded files through `SubtitleDelay.applyToCaptions` (video_player_hdr: a POSITIVE caption offset = EARLIER, so the offset is -delay; set twice, `setCaptionOffset` looks up with the old offset). A change while playing: earlier = the renderer catches up at once; later = a timed cue that now starts after the position comes off and returns there; CEA-608 keeps its text; live: earlier only as far as buffered. Multiview tiles get 0 (no button there). **mpv:** `openDesktopStream` sets `sub-delay` on every open (mpv keeps it between files), `desktopSubtitleDelayChanged` (main.dart listener) on a change. **AetherEngine (Apple 18+ full screen, the Automatic default): no subtitle delay, tile and menu item hidden there - apple session: an AetherPlayer subtitle-delay call (Swift) wired like `audioDelay`.** Found, not fixed: M3U `#EXTVLCOPT:sub-file` / Media Hub `subtitleUrl` captions are downloaded into the controller at every open (`_loadCaptions`) but never drawn (SubtitleOverlay draws `value.caption` only when `externalFor` is that player, set only by `useExternal`; not in the Subtitles menu; mpv never gets the URL). Tests: subtitle_delay_test (18), player_arrow_remap_test +1, native SubtitleDelayTest (9; suite 333 pass). Analyze 16, full suite 3570 pass (7 skipped). Native tests need `android/gradlew(.bat)` + `gradle-wrapper.jar` (git-ignored; copied from the main repo here). Strings in all 8 maps; docs/remote.html row + guide.json; dev-notes/features.md (Subtitles). Nothing on a box yet (no APK built).
- **Claude (android session), 2026-12-05 - Year filter in Expand catalog (`claude/year-filter`, worktree `VesperTV-claude-yearfilter`, from main 340a4c17, uncommitted):** Discord suggestion ("add a separate year selection so you can choose which year ie 1980 etc and then choose the drop down with rating and a-z order"); owner chose years and decades. Expand catalog (`GroupCatalogScreen`, Movies + TV Shows) has two glass chips at the top right: **Sort** (was a Material `PopupMenuButton`; same orders, still saved per tab) and **Year**: All years, then every decade and every year the group has, newest first, with counts. The choice filters before the Sort; the "{n} titles" count, the first spotlight title and the empty text ("No titles match these filters.") follow; kept per group for the app run (static map, not saved). A title's year = the year in its name (`searchTitleYear`: Search's `searchTitleParts` rule + a cheap path; "Blade Runner 2049" has none), else TMDB `releaseDate`; names read once, lazily (first Year menu or a kept choice). The spotlight's year uses the same rule (was TMDB only). Remote: Left / Right walk Back, Sort, Year; Down = the first title (grid jumps to the top); Up from the grid's top row = Sort (was Back from the left columns). A phone (< 600 px) gets the chips in a row under the title showing the choice alone; labels capped (220 / 150 px, "…"). `GlassFilterChip` / `GlassMenuChoice` moved out of Media Hub's Expand collection into widgets/glass_filter_chip.dart (both screens use them). 2 strings x 8 languages; remote.html Expand catalog row + guide.json; dev-notes/features.md "Expand catalog: Year". Tests: catalog_year_filter_test (5), group_catalog_year_test (7). Analyze 16, 3563 tests. Shared Dart, nothing platform-specific; not box-tested, no APK built.
- **Claude (android session), 2026-12-05 - Playlist from a file (`claude/local-file`, worktree `VesperTV-claude-localfile`, from main 340a4c17, uncommitted):** Discord suggestion "Upload local playlist files from phone or cloud"; owner chose **File + phone upload** ("will not work with Sync"). Add Playlist's left list ends with **File**: phones, iPhone and computers open the system picker (Android: `LocalImportStore.pickFile`, ACTION_OPEN_DOCUMENT `*/*`, request **4715** since 4714 is the external player, + streamed `copyImportFile` with `maxBytes` / `TOO_LARGE`; iPhone / Mac / Windows / Linux: file_selector with a Playlists + All files filter, Flatpak via the portal). The file is copied at pick time to `imported_playlists/<micros>-<name>` (`PlaylistFileImport`, 200 MB cap) after a light check (`problemOf`: an `#EXTINF` before any `#EXT-X-` in the first 4 MB; HLS / web pages / empty refused; no full parse on the UI isolate) and saved as an M3U with the new **`PlaylistProfile.localFile`**. **TV boxes and Apple TV** also show a QR (`PlaylistUploadPanel` + `PlaylistUploadServer`: its own same-Wi-Fi server, `GET/POST /u/<token>`, raw body streamed to disk, `assets/pair/upload.html` with a progress bar, never the relay); Android TV keeps Choose a file too (NO_PICKER = a message, and phones then get the QR); Apple TV has no picker (`canPick`). **Sync leaves these playlists out** (`exportForSync`) and every sync write puts them back (`_keepDeviceOnlyPlaylists`: live, held for the launch, removed key); Transfer / backups carry the copy (restore keeps the picked name). Playlist Manager shows **File: name** + Choose the file again (Edit login opens on File; a new pick replaces the copy and deletes the old one); Update Content re-reads the copy; a missing copy (Apple TV Caches) gives a clear error. Import from storage now sets `localFile` too. Details: dev-notes/features.md (Add Playlist > File), dev-notes/cloud-sync.md. Tests: playlist_file_test, playlist_upload_server_test, sync_local_playlists_test (relay case: a held rename at a Fast startup launch keeps the file playlist), add_playlist_file_test. Analyze 16, 3572 tests (+21; 7 skipped). Kotlin compile-checked (`:app:compileDebugKotlin`). **Not tested on any device** (Android picker on the Homatics / a phone, the QR upload from a phone, Apple builds: no tvOS / iOS CI run). Merge with `claude/dns-choice`: both add a §13 entry here and change `tools/discord_help_bot/guide.json` (re-run `build_guide.py`); my l10n blocks sit after "Choose a folder", not at the end.
- **Claude (android session), 2026-12-05 - floating panels show the note under their last control (`claude/panel-end`,
  worktree `VesperTV-claude-panelend`, from main e3e15631, uncommitted):** owner, after the Debrid fix: "Same UI bug with the
  dispatcher tab and add ons, but those only cutting off the bottom line of text". Dispatcharr (signed out) and Online
  subtitles end with a small note under their last button; text can't take focus, so the remote stopped on Connect / Add,
  the list never scrolled its last 13-17 px (960 x 540) and the note's last line stayed cut at the panel's edge.
  `RevealListEnd` (lib/utils/reveal_on_screen.dart) around every floating panel's body (`SettingsScaffold._buildFloating`):
  when the focused control is the last one in its vertical list (no control below it) and at most 40 % of the list's height
  is still hidden, the list jumps to its end, never past the control. test/panel_list_end_test.dart (4; 3 fail without it).
  Analyze 16, 3558 tests. Shared Dart (Apple TV / computers' floating panels too). Not box-tested.
- **Claude (android session), 2026-12-05 - AI apps see every game of the day + the ones with no channel
  (`claude/sports-ai-games`, worktree `VesperTV-claude-sportsai`, from main e3e15631, uncommitted):** Kal-el23 (Discord):
  "today there are 48 live NCAA games, but the AI can only retrieve 25 games per league, including games that have
  already finished ... see all the live games and identify which ones are missing channels"; owner: "build this".
  `sports_today` listed the first 25 games as they came and `_gameMatchList` matched channels for 25 only.
  `sportsTodayAnswer`: live first, then upcoming, then finished; every game matched (cap 400); `state`, `no_channel`,
  `counts`, 60 per answer + `page`; a listed game without a channel says `no_channel: true`. vesper_help "sports" +
  dev-notes/vesper-ai.md + bugs-and-fixes row; remote.html row + guide.json. test/vesper_sports_today_test.dart (4).
  Analyze 16, 3558 tests.
  Shared Dart (every platform's Vesper / AI apps). AI apps must reconnect the connector to see the new parameters.
- **Claude (android session), 2026-12-05 - Game stats in the player + Sports Trak's game menu (`claude/game-stats`, worktree
  `VesperTV-claude-gamestats`, from main e3e15631, uncommitted):** Kal-el23 (Discord), owner: "build this": "add a Game
  Stats option to the bottom menu while watching a game? and the game options menu in Sports Trak? ... access the stats
  directly and possibly have them displayed in full screen". (1) Player: a **Game stats** tile (id `game_stats`, after
  Sources, reorderable, `opt:game_stats` in Remote arrows) while the live channel (not catch-up) shows a game Sports Trak
  knows and Sports Trak is on: Android TV's options row, the phone pill's More, Apple TV's options row, the iPhone pill's
  More, the computers' bar. It opens the stats over the whole picture, see-through (`SportsGameDetailsDialog.fullScreen`,
  `showFullScreenGameStats`; computers centred, max 1280 wide; narrow phones and the side panel's layouts unchanged; the
  score line refreshes with each 30 s load); Watch on plays that channel (another source becomes the game's pick, as in
  the side panel); Hide scores as Sports Trak's setting. (2) `PlayingGame` (services/playing_game.dart): the game on a
  channel, shared with the side panel's This game (replaces its private `_lastPlaying`); looked up 3 s after a channel
  starts and when the bar / options row opens if a minute old, no poll; the matcher only runs with a game live or within
  30 min. (3) Sports Trak's hold menu on a game: **Game stats** right above Play here (the list opens scrolled to it;
  at the top it was out of sight on a 960x540 TV), centred stats, Watch on = the menu's watch. 1 string x 8 languages;
  remote.html 2 rows + guide.json; dev-notes/features.md (Sports Trak bullet after the side panel's). Tests:
  test/game_stats_test.dart (11). Analyze 16, 3565 tests (7 skipped). Apple side (DesktopPlayerScreen) checked by analyze and
  reading only: no widget test can build it, no tvOS CI build run. Not box-tested.
- **Claude (android session), 2026-12-05 - text fields show whole on TV + Debrid accounts' Save (`claude/debrid-panel`, worktree
  `VesperTV-claude-debridpanel`, from main 340a4c17; merged into main 2026-12-05 with the apple session's What's New fix, owner:
  "Add/merge apple fix when done"):** owner: "The real debrid API key page also cuts the text
  field in its window". Settings > Debrid accounts (floating panel; a 1080p box = 960 x 540): Down onto the token field
  scrolled only its line of text into view (Flutter's traversal reveals the focused node's own box), so its border stayed cut
  at the panel's edge; Down to TorBox / Save went through the page's own handler (`requestFocus`, no scroll): focused out of
  sight. `TvTextFieldGate` now reveals the whole field when it gets focus on TV (`revealOnScreenSoon`,
  `lib/utils/reveal_on_screen.dart`: `showOnScreen` after layout, 12 px clear of the edge, a jump), so every gated field in a
  scrolling page shows whole; the Debrid and TMDB key pages reveal Save after their own Down. Row in dev-notes/bugs-and-fixes.md.
  test/tv_field_reveal_test.dart (2, both fail without the fix). Analyze 16, 3553 tests. Shared Dart (Apple TV gets it too). Not
  box-tested.
- **Claude (apple session), 2026-12-05 - What's New took the remote from the categories (`claude/whatsnew-focus`, worktree
  `VesperTV-claude-wnfocus`, from main 340a4c17; committed + merged into main 2026-12-05 by the android session, owner:
  "Add/merge apple fix when done"):** Kal-el23 (Discord, Shield, alpha 1198, LOG-RRYWKD + video):
  Movies, top pill, What's New on: Up / Down between the categories sometimes did nothing, then Play had the focus. Back on a
  tab whose slideshow was built before and loads again, `_enterBrowseColumn` took Play for built (its node kept the old
  context), so Down from the pill asked a detached node for focus: nothing, then Flutter ran that request when the reloaded
  slideshow attached Play. `_focusNodeBuilt` (mounted context) there and in `_focusBrowseWhenBuilt`, `_focusFirstGroupRow`,
  the focus recovery, `_moveColumnFocus`. Also in main / stable (same code). Row in dev-notes/bugs-and-fixes.md.
  test/top_pill_whats_new_test.dart (+1, fails before). Shared Dart (every TV platform). Not on a box yet. Not checked: the
  same pattern in Media Hub's `_focusWhenBuilt` (archive_screen).
- **Claude (apple session), 2026-12-03 - Apple network folder: second play after the background (`claude/smb-server-resume`, owner: "Commit I trust you"; Apple TV 1171 on Game Room):** LOG-44HN2X (1167, tvOS 26.6.1): a Homatics recording over SMB played, then 35 min later said "Source did not respond within the opening budget" on AetherEngine and on Automatic (mpv too). tvOS took the loopback player server's socket back while the app was in the background, the Dart server never heard it, so `_server` was reused and the player got "Could not connect to the server" in 12 ms. `NetworkShare._ensureServer` now checks the port still answers (`answers`, 400 ms connect) and that the server isn't closed (`port` throws), else starts a new one (log: "player server on ... stopped answering ..., new one"); two opens at once share one start (`_starting`). Test +5 (3 fail on the old reuse). Not box-confirmed yet: play, Apple TV Settings, back, play again.
- **Claude, 2026-12-03 - wake fixes (`claude/wake-fixes`, owner: "Do them", then "commit"):** Discord (A Swing n dingleing, LOG-8WJJ7Q, onn 4K Pro = Google TV + Projectivy, Open by itself on "wakes up"). (1) **Remote buttons add-on 3** (c03d6b23, on the site since that push): any launcher is the home screen (`frontAllows(front, homes)`: HOME-intent apps + `KNOWN_LAUNCHERS`; Projectivy covers Google TV's launcher, so version 2 took it for another app after a long sleep); its last 8 decisions go to VesperTV in STATUS (`autoStartNotes`) -> Send log **== Open by itself** (`AutoStart.diagnostics`: choice, add-on state, overlay, notes); `AutoStart.addonVersion` 3. (2) **`LiveComeback`** (Android): a live channel playing when the app left, away >= 2 min = `reloadCurrentChannel` at live on return (`PlaybackService.noteHidden` / `comeBack`, main.dart `_comebackLifecycle`); video_player had resumed a paused stream hours old = frozen picture. (3) **Add-ons install through a PackageInstaller session** (`SessionInstall.kt`, `installApkSession`, fallback `installApk`): Android 13+ locked the add-on installed from a file as a restricted setting and Android TV's App info has no Allow restricted settings (owner needed `adb shell appops set com.nox.nox_iptv.remotebuttons ACCESS_RESTRICTED_SETTINGS allow`); box-checked on 1173 (installer VesperTV, packageSource 0, a11y turned on by hand). Details: dev-notes/remote-buttons.md (Add-on version 3, session install), bugs-and-fixes rows. Tests: live_comeback_test (6), auto_start_test (+2), AutoStartPolicyTest (+1). Analyze 16, 3546 tests. Box: APK 1173 on the Homatics (LiveComeback not seen on a real long sleep yet). No test build (owner). Next build > 1173.
- **Claude, 2026-12-03 - test build 1.0.75-dev.1170** (owner: "Commit and push a test build. It's worth it with an external player and the sports helper"): Android pre-release from main (external player, Sports helper, Dispatcharr DVR, guide hourly + cue, Search Grid, Multiview picker fixes, editor group rules, PR #35 catch-up, Gemini fix, phone frosted tab bar). Analyze 16, 3538 tests. Not announced (no DISCORD_TEST_WEBHOOK). Next build > 1170.
- **Claude, 2026-12-03 - Vesper AI on Gemini: HTTP 400 on every question (`claude/gemini-items`, owner: "Fix it"):** Discord (Jfrsn): "function_declarations[8].parameters.properties[refs].items: missing field". `GeminiProvider._schema` copied only type / properties / description / enum / required, so every list parameter lost its `items`; the `refs` lists (favourites order, own groups, 2026-11-09 = 1.0.73) made Gemini refuse the whole request (Claude / OpenAI accept it). `GeminiProvider.schema` keeps `items` recursively. test/vesper_ai_providers_test.dart walks every Vesper tool's converted schema (fails without the fix). Row in dev-notes/bugs-and-fixes.md. Analyze 16, 3538 tests. Not run against the real Gemini API.
- **Claude (apple session), 2026-12-02/03 - AetherEngine: a second player on Apple 18+ (`claude/apple-aether`, worktree
  `VesperTV-claude-aether`, moved onto main 2d3b5c59 on 2026-12-03, uncommitted; backup of the old state = local branch
  `claude/apple-aether-backup-1203`; Apple TV builds 1160 / 1164 on Game Room):** owner (after Lume's engine list): "a more
  proficient player for newer OS and keep ... our mpv player ... switch automatically and even let the users try to force
  one or the other". AetherEngine 7.78.0 (LGPL-3 + App Store exception; FFmpeg -> VideoToolbox -> AVPlayer: real Dolby
  Vision / HDR mode switch) plays FULL SCREEN on iOS / tvOS 18+, every full screen since 1164 (owner: "aether should be
  used in every fullscreen when selected": a live channel from the preview reopens on it); previews, mini player,
  Multiview, trailers and older systems stay mpv. Settings > Playback > **Video player** (Automatic: mpv when a stream
  fails to open there / AetherEngine / mpv; `vesper_player_engine`, device-only). `third_party/vesper_aether`: engine
  Swift package (`VesperAetherBridge`) built on CI by `tools/apple/build_aether_engine.sh` (+ `aether_xcode26_fixes.py`:
  GitHub's Xcode 26.6 refused two benchmark spots), embedded but never linked, loaded by `VesperAetherPlugin` on 18+
  only; picture behind the transparent Flutter view (`AetherPlane`). Dart: `AetherPlayer` is a media_kit
  `PlatformPlayer`, so `DesktopPlayerScreen` keeps its code (`_useMpv` on a failed open); `AetherVideo` hole + the radio
  layer (`RadioDetect.aetherAudioOnly`); quality tags (`_noteAetherMeasure`). **Atmos with heights** (owner chose it,
  2026-12-03, knowing the engine's patent caveat; "we can test a next build if it passes Testflight review"): traits
  `TrueHDObjectAudio` + `DTSXObjectAudio`, `objectAudioRendering = .render(.l714)`, lossless 7.1 bridge on 8-channel
  outputs. 1160 (LOG-2WYQKG): Krampus 4K DV switched the TV to Dolby Vision 24 Hz, TrueHD Atmos came out E-AC-3 5.1 (no
  traits yet); 1164: Atmos heights worked, one refused live HDR master latched SDR for the run -> 1167 asserts
  `panelIsInHDRMode` with Match Content (no latch) + engine telemetry in the Data pool / overlay (download speed from
  the provider's bytes, not the loopback). Open: live 4K HDR10 masters refused `-11868` (tone-mapped fallback) on the
  owner's DV-output Apple TV; DV films fine. Merged into main 2026-12-03 (owner: "Commit"). Details, channel, what's
  unverified: dev-notes/aether-engine.md. Tests: aether_player_test (16), player_engine_test, aether_video_test,
  aether_plugin_sources_test, radio_screen_test (+1).
- **Claude (apple session), 2026-12-03 - mpv live: quick reconnects + measured quality (`claude/mpv-live-fixes`, worktree
  `VesperTV-claude-mpvlive`, from main 2d3b5c59, uncommitted; Apple TV build 1164):** owner on 1160 (LOG-2WYQKG): ESPN 4K
  rebuffered, "Reconnecting" never came back until he reloaded by hand (the provider had stopped sending; ~60 s); and his
  second playlist's sources showed no quality tags. (1) `MpvFreezeGuard.noData` (8 s without a picture, < 256 KB arriving)
  reconnects at once; a reopen mpv can't open or that brings < 256 KB in 6 s goes to the next try (was 15 s each); those wait
  2, 2, 4, 8... s (`DesktopLiveRecovery.quickWaits`). (2) mpv records each live stream's size / fps / codec 5 s and 20 s in
  (`DesktopLiveRecovery.recordMeasured` -> `PlaylistManager.recordMeasured`): Stream sources and Multiview's picker show it on
  Apple TV / iPhone / computers, as Android's players did. Rows in dev-notes/bugs-and-fixes.md. Tests:
  desktop_live_quick_reconnect_test (3), mpv_freeze_guard_test (+3). Analyze 16. Android untouched. Not run on a device yet.
- **Claude, 2026-12-03 - phone frosted tab bar merged into main + pushed (owner: "Commit" after APK 1169 on his phone):** `claude/phone-frosted-pill` (2024f1c3). Settings > Appearance > Look > **Frosted tab bar** (off, per profile, Android phones + iPhone only: `FrostedTabBar.device` = not a TV box / computer / Apple TV, phone-sized screen): `PhonePillShell(frosted:)` = one clipped BackdropFilter (sigma 24) + 35-50 % tint (owner: "a little more see through maybe 10%", was 45-60) + light edge; pages run under the main tab pill and the Media Hub phone pill, last row above it; player pill unchanged. `AppPreferences.frostedTabBar` starts false and `FrostedTabBar.on` checks the device first (LateInitializationError in 10 Media Hub tests on the merged main). Vesper AI settings `frosted_tab_bar` (phones). test/phone_frosted_tab_bar_test.dart (13). Not on main: claude/hub-prewarm (dropped: VLC's own HTTP stalls, not TorBox; dev-notes/features.md external player).
- **Claude, 2026-12-03 - "Commit all": 7 branches merged into main + pushed** (owner, after box APK 1165): `claude/search-grid` (Search Grid per category), `claude/editor-group-rules` (editor group rules, Groups Undo, safe merges), `claude/espn-refused` (ESPN refusals behind a VPN + the Sports helper add-on: android/sportshelper, published by GitHub Pages at vespertv.app/addons/VesperTV-sports-helper.apk with this push, never a release asset; dev-notes/sports-helper.md), the Apple session's `claude/appstore-strip` and `claude/mv-connections` (their own entries below), `claude/dispatcharr-dvr` (Dispatcharr server DVR: record once / every episode / weekly with an end date in the server's time zone (`timezone` package), Recordings > On the Dispatcharr server, ready notices, DVR Access: Manage to record; dev-notes/dispatcharr.md) and `claude/epg-hourly-cue` (guide every hour, closed-app every 3 h at most, "Updating TV guide…" pill + "Loading guide…" during full updates). Merges kept both sides of end-of-file additions (l10n, notes) and one tv_home_screen listener line; guide.json rebuilt. Box: all of it ran together as APK 1165 on the Homatics. Not on main: `claude/hub-prewarm` (agent), `claude/phone-frosted-pill` (stopped), Apple's `claude/apple-aether` / `claude/mpv-live-fixes`. Next build > 1165.
- **Claude, 2026-12-03 - external player merged into main + pushed (owner: "Commit the external player work"):** `claude/external-player` (c422b01a). Settings > Playback > Player: Player app + Open in the external player automatically (Off / Live TV / Movies & episodes / Everything), Android only. Open in external player in the hold menus (channels, Home cards, movie posters, provider episodes, Continue Watching rows), the player's External player tile, the movie page's Play in external player (in the Cast button's place, Android + a Player app; Cast removed on every platform, names in the header + portraits below), Media Hub (`playArchiveTitle(external:)`: title page button, film card hold, show page episode hold). **VLC** (Homatics, VLC 3.7.2): opened at VideoPlayerActivity in its own cleared task, no activity result (its link handler / a for-result launch made VLC relaunch its player twice and close it); `VlcProgressWatch.kt` follows VLC's media session (MediaBrowser to its PlaybackService; needs VLC's storage access) for the stop point (owner-confirmed 1161: Resume 71 min left); no sound in VLC on Amlogic = VLC's passthrough setting. Box APKs 1155-1163 (1163 = Media Hub entry points, built, not installed). Details: dev-notes/features.md "External player". Apple: nothing shows (gated `ExternalPlayer.onAndroid`); the Cast button removal is shared.
- **Claude, 2026-12-03 - PR #35 merged (owner: "Test the PR on the PC to confirm and merge it if it does"):** the automatic fix for GitHub #31 (jnelsonus, NVIDIA Shield, LOG-QXWZUW on 1140). Not the Shield: his panel answers each request in 1.0-1.3 s and serves catch-up as one ~3 GB `.ts`; after a big skip's new request (on the whole minute) the player sought the remaining 5-52 s past the 1.6-1.7 s downloaded, so media3's TsBinarySearchSeeker probed the file one request per guess (17-26 s still picture); the owner's Homatics / Fire Sticks / Apple TV seek in 3-5 s on his providers. `PlaybackService._seekToCatchupStart`: a `.ts` catch-up start waits paused on its first picture until the start point is downloaded (`CatchupFormat.seekInMemory`, 200 ms polls), then seeks in memory; unknown buffer = seeks at once, stalled 2 s or 15 s gone = seeks in the file as before; `_watchCatchupEnd` now armed before the wait. HLS unchanged. Log `Catchup: start point +Ns downloaded after X s, seeking in memory`. Checked on the PC: analyze 16, catchup_skip_test 10, full suite 3352. Not run on a box (needs a slow `.ts` panel); #31 left open for the reporter.
- **Claude (apple session), 2026-12-03 - App Store builds leave the torrent / debrid / add-on code out (`claude/appstore-strip`,
  worktree `VesperTV-claude-appstore`, from main 6d4b6902, uncommitted):** App Review rejected Apple TV 921 / 929 (Guideline
  2.5.19, 2026-11-24, "based on code in the submitted binary": torrent / debrid streaming, content aggregation; found by the
  Android session in App Store Connect, no reply sent, 1117 still Waiting for Review); owner via Android: "Tell apple to
  proceed with the fix". `appStoreBuild` only hid them. Now `kAppStoreBinary` (const `VESPER_APPSTORE`, set on every Apple
  release build in ios-build.yml + tvos-build.yml) and `appStoreBuild` starts with it, so the compiler drops the code;
  texts naming those services moved to per-language Streams maps (`kFrStreams` ..., 27 keys x 8) that only other builds
  read; torrent / usenet "only" chips through a neutral `ArchiveLeftOut` (`leftOutLinks` in archive_left_out.dart),
  `LinkOpenFailed` for usenet; AIOStreams' Jellyfin handling, Stremio import / links, subtitle add-ons, the collections
  pack, Cinemeta's catalog rows gated. Kept: Cinemeta as metadata (Trakt / Simkl title pages on Apple). Proof:
  `tools/appstore/check_binary.py` on the built app (CI fails before any upload), locally through `flutter assemble`
  android_aot (40 s): 0 words with the define, APK 1148's code had 342; without the define all still there (Android
  unchanged). Details: dev-notes/apple-platforms.md "App Store binary". test/appstore_binary_test.dart. Replies to App
  Review and any upload / Remove from Review are the owner's.
- **Claude (apple session), 2026-12-03 - Apple TV 1144 box test + Multiview connection fixes (`claude/mv-connections`, worktree `VesperTV-claude-applecheck`, from main 6d4b6902):** 1144 installed on Game Room 08:07 (owner: "Install on gameroom"); owner: radio, catch-up days, channel numbers, playlists per profile, Rebuffers / Dispatcharr sync / What's New / EIHL good; search good (grid for Movies / TV Shows / Media Hub = Android session's branch). Fixed here: (1) no connection tag in Multiview's guide-style picker (`SportsModeLivePanel`, both Multiviews: `showConnections`); (2) "3/3" in the Playlists menu right after leaving Multiview: `ConnectionCheck.inUse` counts this device's streams as they are now (`_counted`), mpv stopped players leave the count (`forgetDesktopStream`); no stream was left open (Back stops + disposes every screen). Send log `ConnectionCheck: X answered N of M in use (this device: ...)`. Rows in dev-notes/bugs-and-fixes.md + features.md (Connection check). Shared Dart: Android TV's Multiview picker gets the tag too. (3) Same day, owner (after TestFlight / Game Room 1153): "the same playlist option/jump from the main guide so a user can skip to the next playlist to add a channel there": the picker's groups column has a **Playlists** row under Favourites with 2+ playlists (`_playlistsKey`); OK = roll-down "Jump to playlist" (each playlist's groups count + `ConnectionBadge` when `showConnections`), the pick puts the cursor on its first group (opens there with Show channels while moving through groups). No Hide / Show there (main guide only). No new strings. remote.html Add a screen + guide.json. sports_mode_test (+2). **Box-confirmed** on the Homatics, APK 1155 (= tf-1153 + the jump; owner via the Android session: "Multiview is very nice now"). Apple TV: tags + "3/3" fix in TestFlight / Game Room 1153; the jump not yet on Apple TV.
- **Claude, 2026-12-02 - Fire Stick fixes on 1140, merged into main (owner: "Merge to main so it can build a TvOS build"), APK 1143:** (1) **Multiview picture in picture: the third screen played sound, no picture** (owner's work Fire Stick 4K Max, LOG-TH6TWN): screen 3 decoded 59.9 fps on its native tile, under the big screen. Small screens are now born in the media overlay layer (`NativeMultiviewTiles.nextIsTile(overlay:)` -> `MultiviewTiles.newTile(.., overlay)`), `restack` shows a moved tile again two Choreographer frames later (was 32 ms: a busy stick ran no layout pass in between), `MultiviewTiles:` layer notes in Send log. (2) **Search**: every category opens as a Row (owner), Up from a card row = its Row / List switch (Movies / TV Shows were unreachable), the search field shows a gold ring on TV while read-only (Up "landed nowhere"). (3) **Connection cue in Multiview's channel picker** (owner: "beside the playlist name ... 1/4 cue in small"): `ConnectionSourceTag` on Android's and computers' / Apple's pickers; `ConnectionCheck.inUse` shares one request per account. Rows in dev-notes/bugs-and-fixes.md, features.md. Analyze 16, 3350 tests, native MultiviewTilesTest 12. Not tested on a Fire Stick / Apple TV. Apple TV sideload build from this main (apple session).
- **Claude (apple session), 2026-12-02 - Apple review of the 9 branches below (`claude/apple-main-check`, worktree
  `VesperTV-claude-applecheck`, from main 7de220ca; owner via Android: "Check with the apple session if anything needs
  done to get these branches to work on Apple"):** (1) **Apple TV plane vs radio channels** (there before the merges; the
  radio screen makes it common): `AppleTvVideoPlane._confirm` took a stream with sound and no picture for a plane that
  doesn't work and kept that player on the texture for the run (a radio channel resumed in the guide's preview = every
  channel after it 8-bit SDR). It now waits while `RadioDetect.mpvAudioOnly` (not during `vid=no`), starting flag + step
  off; bugs-and-fixes row. (2) Settings help on Apple: What's New on App Store builds = "They play from your own media
  server" (no add-ons / Cinemeta there); provider channel numbers on Apple TV without the number-keys sentence (Siri
  Remote). 2 strings x 8 languages. Checked, no change: radio layer over the plane's hole (Apple TV) / texture (iPhone),
  number keys (digits only), connection check (DesktopMultiviewScreen goes through `openDesktopStream`), search focus
  (same as the 1116 fix), catch-up days, Dispatcharr sync, What's New switch (`_digitalOn` App Store branch kept). To
  look at on a device: the day button in the narrow iPhone guide column, search List mode with the Siri Remote.
  AetherEngine (`claude/apple-aether`) needs its own radio layer at its next rebase (dev-notes/aether-engine.md).
  Apple TV sideload build 1141 when the owner says (testflight=false: "Nothing goes to Testflight", 2026-12-02).
- **Claude, 2026-12-02 - merged into main + pushed (owner: "Commit all branches and build"), APK 1139:** `claude/sports-eihl` (EIHL in Sports Trak), `claude/whats-new-switch` (What's New's own switch), `claude/playlist-profiles` (entry below), `claude/channel-numbers` (provider numbers + number keys, off by default), `claude/catchup-days` (Catch-up group: Go to a day + a time), `claude/radio-screen` (logo / name / guide for sound-only channels), `claude/dispatcharr-sync` (sync on the viewer's Dispatcharr App Data, dev-notes/cloud-sync.md), `claude/connection-check` (Settings > Playback > Live TV > Connection check, off; Playlist Manager In use now; green / red badge in the Playlists menu), `claude/search-lists` (Search: Row / List per category, Live TV as a guide list). Details per branch: dev-notes/features.md + HANDOFF. catchup_days_guide_test tapped 12:00 without scrolling to it: the time menu opens on this time of day, so in the evening the tap missed (test only, fixed). Analyze 16, 3342 tests. Not on main: `claude/test-1135` (build vehicle), `claude/linux-gpu` (waits for #30). Apple session review: plane waits on radio channels + 2 Apple help texts (74ae5fbf). Released as **test build 1.0.75-dev.1140** (Android, GitHub pre-release; no TestFlight). Not box-tested. Next build > 1140 (Apple TV sideload = 1141).
- **Claude, 2026-12-02 - Data pool Rebuffers + catch-up skips past what's loaded, merged into main (owner: "Yes fix the
  catch-up skip commit both so they can test in the next build"):** (1) **Rebuffers** (`claude/rebuffer-count`, GitHub
  #32, ajama-1984; reply posted promising the next test build): times the picture stopped to buffer on this channel /
  file + total time ("2 · 3.4 s"), counted all session, on the Data pool overlay (`rebuffers`, ticked by default, under
  Buffered) + both Stream info cards. Not the first load, not a seek's wait, not while paused; another channel = 0.
  Android: vendored `VideoPlayer.sessionStalls` / `sessionStallMs()` -> StatsBridge `rebuffers` / `rebufferMs` (Send-log
  `stalls` unchanged). mpv: `services/rebuffer_count.dart` (`RebufferCount` + `MpvRebuffers`: core-idle / seeking /
  paused-for-cache; `RebufferCount.of` / `attach` for any player, the Apple session will attach AetherEngine's).
  dev-notes/features.md (Data pool overlay). (2) **Catch-up skip** (`claude/catchup-skip`, GitHub #31, jnelsonus, Shield,
  LOG-5C67GR, the issue says 6C67GR): a 4 min fast forward in a `.ts` catch-up took 18.3 s (media3 searched the 6.93 GB
  file one request per guess on a 1.2-1.5 s panel; other players 4.4-5.5 s). `PlaybackService.seekPlayer` (bar skips,
  scrub bars, the remote's skip, Vesper seek): outside what the player holds (`CatchupFormat.seekInMemory`) = a new
  request from that time; inside it / HLS catch-up = seek. mpv unchanged (not measured). bugs-and-fixes row +
  dev-notes/catchup-plan.md. Tests: rebuffer_count_test (9), VideoPlayerTest (+1), catchup_skip_test (8). Not
  box-tested. APK 1132 = #32 alone (before the merge).
- **Claude, 2026-12-01 - playlists per profile (`claude/playlist-profiles`, worktree `VesperTV-claude-playlistprofiles`,
  from main a498c8e2, APK 1128):** owner (via the apple session): "I enabled two playlist on my main profile and they got
  enabled on my wife's profile". Settings > Playlist Manager > Playlist enabled now changes the profile in use only
  (`PlaylistManager.setPlaylistShown`) + a **Profiles** row (2+ profiles, `SourceProfilesRow`: `setPlaylistProfiles`).
  Per viewer OFF list `vesper_playlists_off` (`_vk`, synced, remapped by `matchSyncPlaylists`, live via
  `applyActiveViewer`); `PlaylistProfile.enabled` stays the household "some profile uses it" (loads, updates, guides,
  pairing: `_loadedSessionsSorted`). Off for the viewer = hidden everywhere for them (`_shown`: TV tab + guide in
  `liveViewSignature`, Movies / TV Shows, Search, Favourites, Sports Trak, Media Hub IPTV copies, Vesper tools) and its
  channels refused in `PlaybackService.play` (2 strings x 8 in all) and on mpv in `openDesktopStream` (`desktopPlaylistOff`, apple session's
  review); Recall leaves them out, mpv's run Recall list is per profile. New profile = every regular profile's off list
  together. remote.html "Different playlists for each profile" + guide.json; dev-notes/features.md (viewer profiles).
  test/playlist_profiles_test.dart (9). Shared Dart only (every platform). Not box-tested.
- **Claude (apple session), 2026-12-02 - picture modes stretched on computers / iPhone (`claude/desktop-picture-fit`, worktree
  `VesperTV-claude-picturefit`, from main a498c8e2, uncommitted):** found while building AetherEngine's picture: the
  full-screen mpv player's `OverflowBox` kept its tight parent's minimum, so every picture mode's box grew back to the whole
  screen and `BoxFit.fill` stretched the picture (likely the iPhone "too wide in every mode" report). `FittedPictureBox`
  (`OverflowBox` min 0) in `_video`. Android and the Apple TV plane were never affected. Row in dev-notes/bugs-and-fixes.md;
  test/fitted_picture_box_test.dart (7). Owner: "Fix the picture mode". Not tested on a computer / iPhone.
- **Claude, 2026-12-01 - AI apps can move provider groups (`claude/mcp-group-move`, worktree `VesperTV-claude-groupmove`,
  from main ec50f0e3):** owner: "our MCP can not move providers groups ... two people tried today without success" ("Move
  all US prefixe groups to the top"); only `my_groups` (own groups) could order. Vesper / AI apps `groups` action **move**
  (tab tv / movies / series): `prefix` (a tag or word at the start, brackets / bars ignored: "US" = "US| ESPN", "|US| News",
  not "USA"; `groupHasPrefix`), `contains` (TitleSearch words) or `group` (one name); `to` top / bottom / before / after +
  `target`. `PlaylistManager.moveGroupsWhere` + `PlaylistSession.groupTitlesInOrder` -> `setGroupLayout(order:)` per
  playlist (a playlist's groups move among its own, like Move Up / Down); no TV question (Move Up / Down undoes it). vesper_help
  example; remote.html "Reorder groups with an AI" + guide.json. test/vesper_group_move_tool_test.dart (4). AI apps must
  reconnect the connector to see the new action.
- **Claude (apple session), 2026-12-01 - network folder on Apple TV / iPhone: watch what the Android box records
  (`claude/apple-network-folder`, worktree `VesperTV-claude-applesmb`, from main 19ddb9d3, Apple TV build 1126):** owner:
  "Why is there no recording on tvOS ? Also no SMB" -> recording can't be (tvOS suspends apps, purgeable storage),
  SMB can -> "Yes build it. I'd like to record from my Homatic and watch on Apple box". A Dart SMB2 client
  (`lib/services/smb/`: SMB 2.0.2 / 2.1, NTLMv2 + SPNEGO, own MD4, signing when required, no SMB 3) and
  `NetworkShare` (browse / play / delete; mpv plays through a loopback range server) behind RecordingService's
  recorder calls (`networkBrowseOnly` = `Platform.isIOS`, `_browse`, `networkFolderSet`). Settings > Network folder
  (Save only), Recordings tab (portrait iPhone: ☰ More) for a Tuliprox DVR or a saved folder, OK plays, hold =
  Play / Delete. Android
  unchanged. 7 strings x 8 languages; remote.html + guide.json; Info.plist local network text (tvOS added).
  Details + how the live Samba tests run: dev-notes/downloads.md "Apple TV and iPhone". Tests: smb2_client_test
  (MD4 / MS-NLMP vectors + live Samba, plain + signing required), network_share_test. The Homatics' real recording
  played through it with ffmpeg on the PC; not run on an Apple TV yet.
- **Claude, 2026-12-01 - Media Hub usenet streams through the Nuvio usenet engine (`claude/usenet`, worktree
  `VesperTV-claude-usenet`, from main 19ddb9d3):** di5cord20 (LOG-ZY594F): AIOStreams usenet ("Stremio NNTP": `nzbUrl` +
  `servers`, no `url`) worked in Nuvio, VesperTV listed nothing; owner: "Yes build it" after "Nuvio is open source". The APK
  ships the engine (Go, GPL-3.0, github.com/NuvioMedia/nuvio-usenet-engine; ARM executables ~11 MB each, downloaded + SHA-256
  checked by the `fetchUsenetEngine` Gradle task, `lib/<abi>/libnuvio_usenet.so`, `useLegacyPackaging` + `extractNativeLibs`,
  licenses in assets/usenet-licenses); `UsenetEngine.kt` starts it (protocol 1 like NuvioTV's UsenetSidecar) and
  `UsenetStreams` opens a stream on it and plays the 127.0.0.1 link (`resolveArchiveOption`, fresh each play, closed when the
  player leaves). iPhone / Apple TV / computers: "Usenet only" chip + message. 3 strings x 8 languages; remote.html
  "Watch from usenet" + guide.json. Details: dev-notes/usenet.md, android/usenet/README.md. Tests: usenet_streams_test (5),
  UsenetEngineTest (4). di5cord20 confirmed 1127 plays his AIOStreams usenet streams (2026-12-01).
- **Claude, 2026-12-01 - Media Hub IPTV copies from leftover catalog rows (`claude/hub-iptv-rows`, worktree
  `VesperTV-claude-hubrows`, from main 2a055be4, APK 1124):** cillfog (LOG-66V8L3, 1122, fresh start): the copies still
  answered 404 (the 1122 direct-link fix wasn't the whole story) while Movies played the film. Copies now come only from
  categories the provider still lists (`HubIptvSources.copyMismatch`, `PlaylistManager.listedVodCategories`: an Xtream
  category it stops listing keeps its rows in the catalog database) and the year is read from the provider's title first
  (`copyYear`: a stored date can be another film's TMDB stamp). Log `HubIptvSources: same title: xt_vod_N ...` names the
  rows and verdicts. 1124's log (LOG-DJBEBQ): the row Movies plays was "other title" ("The Odyssey 2026": a bare year
  after the title) -> `mismatch` takes a bare year as the year when the rest is the title and the Hub year is known
  (APK 1125). Row in dev-notes/bugs-and-fixes.md; hub_iptv_sources_test (+3). Analyze 16. Not
  confirmed on his Dispatcharr yet.
- **Claude, 2026-12-01 - merged into main + pushed (owner: "Merge&commit all and testbuild"):** (1) **Phone What's New slideshow + switch** (`claude/phone-slideshow`, owner on 1118: "No slide show" -> "a toggle"): Media Hub phone = slideshow as item 0 of the rows' list (`_phoneSpotlightOn`), Home on a phone = first in the page, Settings > Appearance > Movies & TV Shows > What's New slideshow (`vesper_hub_whats_new`, per viewer, on). (2) **Sync on the viewer's own Tuliprox**
  (`claude/tuliprox-sync`, uzumaki's Tuliprox 3.3.215 PR #1018): `SyncServer` (+ Player API login), `SyncServerRefused`, move / follow through the synced note `vesper_sync_home` (`SyncEngine.switchTo`: the mover replaces an older copy, followers keep their base), link codes carry the server, relay copy kept alive; Settings > Sync where / move / Devices no limit; Tuliprox admin sign-in refreshed on resume + 6 h, refused player sign-ins forgotten; timed syncs wait while off screen (`CloudSyncService.onScreen`). Owner-confirmed on the Homatics + phone (1121): moved, the other device followed on its own. dev-notes/cloud-sync.md (last section). (3) **Media Hub IPTV copies 404** (`claude/hub-iptv-direct`, cillfog LOG-ZDAGD9): `resolveArchiveOption` plays an IPTV copy's playlist address as is (a pre-followed one-time redirect was spent), no reuse on Resume; titles match without spaces. (4) **BKFC + Super League + RFL Championship** (`claude/sports-bkfc`): TheSportsDB 4567 / 4415 / 4589; BKFC date-only cards (`dateOnlyAtMidnight`), no rugby league tables on the free key. Plus Apple's `claude/sync-keep-lists` (#29) and `claude/linux-video`. Analyze 16, 3219 tests.
- **Claude (apple session), 2026-12-01 - sync never removes hidden groups / favourites a device left out (`claude/sync-keep-lists`,
  worktree `VesperTV-claude-synckeep`, from main b2522d62, uncommitted):** GitHub #29 (paulsmid, Mac 1.0.74 LOG-N89DVV + Android
  TV, Sync on): every hidden group back after an update on both; favourites survived. The updater never touches settings;
  the only automatic remover is sync: a key missing from one device's upload removed it everywhere, and a build whose export
  drops lists (non-Android before 1.0.74, 5231a10) is still out there. `keepSyncListWhenMissing` / `syncViewerIds`
  (sync_merge.dart) + `SyncEngine.keepWhenServerMissing` / `_withKeptKeys` + the service's `keepWhenMissing`: hidden / shown
  groups, hidden channels, starred groups, favourites missing on one side = unknown (the upload puts them back); a deleted
  profile's keys still go. `syncKeyLabel` shortens playlist ids (the log said `<token>`). dev-notes/cloud-sync.md "Lists a
  device left out are kept" + bugs-and-fixes row. test/sync_keep_lists_test.dart (7; the #29 case fails without the fix).
  Analyze 16, 3181 tests. Asked paulsmid for his Devices on this sync list + a TV Send log (#29 comment).
- **Claude (apple session), 2026-12-01 - Linux: Flatpak on X11 first + GPU video through media_kit_video 2.0.1
  (`claude/linux-video`, worktree `VesperTV-claude-linuxvideo`, from main b2522d62, uncommitted):** GitHub #30 (CachyOS KDE
  Wayland, RX 9070 XT, LOG-3XHDZA): black window on Wayland (GTK had no OpenGL setup for it), blue picture on the GPU path,
  4K stutter on Software video. Flatpak `--socket=x11` + `--env=GDK_BACKEND=x11,wayland`; `media_kit_video: ^2.0.1` (upstream
  "fix(linux): flutter 3.38.x h/w render": mpv in its own OpenGL ES context, EGLImage to Flutter; Windows / Mac / iPhone /
  Android code identical to 1.3.1, its unused controls + screen_brightness / volume_controller gone, registrants follow).
  Software video stays the Linux default until the GPU path is confirmed on real hardware. No Linux machine here: not run.
  dev-notes/linux.md "GitHub #30" + bugs-and-fixes row.
- **Claude, 2026-12-01 - learned Play / Pause + HD slideshow trailers, merged into main + pushed (owner: "Great commit"
  after box APK 1118):** `claude/apple-trailers` (Apple's 1113 / 1116 / 1117 commits, entries below) came in under
  `claude/slide-trailer-hd`. (1) **A learned Play / Pause goes to what the remote is on first** (`claude/learned-playpause`):
  owner (Homatics 1110) "nothing played from either media hub or home slideshow"; live log `HomeMini: Play/Pause turns the
  mini player off`, no `Spotlight:` line: his Play / Pause is a learned button (Settings > Remote buttons, add-on on),
  `RemoteButtons` takes it in a HardwareKeyboard handler before the focus tree and `RemoteButtonActions.run('play_pause')`
  went to Home's hook / `togglePlayPause`. With no player open it is now handed to the focused node and its parents first
  (`RemoteButtonActions.sendMediaKey`, as Rewind / Fast forward did); also Sports Trak (learned Play / Pause = preview /
  watch, like the real key). Owner-confirmed 1115. (2) **HD slideshow trailers** (`claude/slide-trailer-hd`): owner "quality
  is bad" (the 360p card file); `findForSlide` -> `findIn(large: true)` -> `CardTrailer.fileFor(large)` =
  `YouTubeTrailerStream.large` (HLS, like title pages); cards keep `resolveSmall`. Owner-confirmed 1118. Tests:
  spotlight_trailer_test (+2), slide_trailer_hd_test (2). Rows in dev-notes/bugs-and-fixes.md + remote-buttons.md.
- **Claude (apple session), 2026-12-01 - slideshow trailers on Apple + a Trailer button on phones (`claude/apple-trailers`,
  worktree `VesperTV-claude-appletrailers`, from `claude/apple-1113`, uncommitted):** owner chose "iTunes on Apple TV +
  YouTube embed on iPhone" and "Trailer button on phones" (phones had no way to start the slideshow trailer: Play / Pause
  only). `CardTrailer.findForSlide` / `canFindForSlides` / `slideCanHave` (the card trailers' `find` unchanged):
  Android + computers = `findIn` as before; Apple TV = `AppleTrailers` (`services/apple_trailers.dart`: iTunes Search API,
  keyless, films only, `kind == feature-movie`, same folded title + year +-1, the viewer's country then US, remembered;
  `media=movie` answered nothing; previews 640x356), else an add-on's direct (non-YouTube) trailer; a show's Play / Pause
  stays the slide's Play button (`trailerFor`); iPhone / iPad = the trailer's YouTube link, which `TrailerVideo` plays in
  YouTube's embedded player (`YouTubePlatformView`, allowed on the App Store; YouTube's own files stay off). `HubSpotlight`:
  touch screens (`touchScreen`: iPhone / iPad or a non-TV Android) get a round icon-only Trailer button (`_SpotButton
  iconOnly`, tooltip "Trailer", stop icon while it plays) after More info, buttons in a `Wrap`; TV focus order unchanged.
  remote.html + guide.json. Tests: apple_trailers_test (5), spotlight_trailer_test (+4: button, TV none, no slide trailer,
  390-wide phone fits). Not run on an iPhone / Apple TV (web view + iTunes playback). **What's New on Apple** (owner on 1113:
  no slideshow / Home switch on Apple TV; it was off in every App Store build): `_digitalOn` on `appStoreBuild` = a connected media
  server with movie / series libraries (or the IPTV copies) instead of a stream add-on; same Trakt / TMDB list as Android, titles
  play from the server (`_serverTitleStreams`, looked up by name). Settings > Appearance > Home > What's New on Home on Apple TV
  too (help: "...they play from your own media server.", 8 languages). `debugAppStoreBuild` (app_store.dart) for tests;
  hub_digital_releases_test +3. Owner for App Review: point to the server. Analyze 16, 3168 tests.
- **Claude (apple session), 2026-12-01 - Apple TV build 1113 (`claude/apple-1113`, from main 96f90f8a):** (1) **Skip
  intro / credits / Next episode unreachable with the Siri Remote** (owner on 1106: "I can't reach skip intro or outro in any
  tv shows"): `DesktopPlayerScreen` gave `SkipSegmentButton` no focus node and never mapped OK to it. Now Android's flow:
  OK on the picture while the pill shows = skip, Up from the player bar = the pill (else the Watch game pill), Down = the
  bar, pill hint OK / Up (`_skipFocus`, `_skipShowing`, `_onSegmentsChanged`); the Watch game pill's Down returns to the
  bar. No widget test (needs libmpv). (2) Plane Send log: the first 10 s line adds `AppleTvVideoPlane._output` (draw size
  `osd-dimensions`, `video-target-params` gamma / primaries / max-luma / pixelformat = HDR or tone-mapped SDR to the TV,
  `video-bitrate`), for the owner's 4K DV episode that looked "dotted" on 1106 (LOG-LTBHA4: plane on, 4K p010 PQ, 0
  dropped; Rings of Power 40 GB looked crisp = likely the file). Also in 1113 through main: What's New dates, Media Hub rows
  on Home, slideshow trailer (off on every Apple build: `appStoreBuild` includes `Platform.isIOS`), speed test, hold Right =
  Sources. Next (owner): trailers on Apple = iTunes previews on Apple TV (films, 640x356) + YouTube embed on iPhone.
- **Claude, 2026-12-01 - merged into main + pushed (owner: "commit all branches push them and create a test build"),
  released as test build 1.0.75-dev.1112:** Apple's `claude/mpv-source-switch` (entry below) + `claude/ios-build-fix` (verbose
  iOS build log) + the branches below. **Held back (uncommitted in `VesperTV-claude-sharedfixes`):** the mpv LiveCopy
  (`lib/services/live_copy/`, the app's own copy + loopback server for mpv; never run on a device, would replace main's
  DesktopTimeshift), its older DesktopSourceSwitch (Apple's version is in main) and the Siri Remote `_rightHold`.
- **Claude, 2026-12-01 - What's New films by their first digital release (`claude/whats-new-dates`):** owner: "spiderman
  brand new day is many months old. The Odyssey too", then (1110, with his TMDB key) "titles nobody knows". A film is
  listed when its FIRST digital release in the viewer's country (`PlatformDispatcher` locale country, else US, else
  anywhere) is in the last 30 days. No key: Trakt streaming + dvd calendars, a theatrical pre-filter (180 days), top 60
  by votes, then `movies/{id}/releases` each (`firstDigital`); all lookups failing = the old calendar pick. With the
  viewer's TMDB key (owner: "tmdb should superceed the Trakt"): `discover/movie` (region, `with_release_type=4`,
  popularity, `vote_count.gte=20`, 3 pages) + `movie/{id}?append_to_response=release_dates,external_ids` (type 4);
  TMDB failing = Trakt. Order `bestKnownFirst` (Trakt votes / TMDB popularity, newer on a tie): newest first put
  unknown films on the slideshow. Slides say "On digital {date}" (`HubSpotlight.metaLine`). Shows unchanged. Real
  Trakt check (CA, 2026-11-30): The Odyssey, Resident Evil, Heart of the Beast, Primetime... (20). TMDB path not run
  against the real API. test/hub_digital_releases_test.dart.
- **Claude, 2026-11-30 - What's New slideshow trailer (`claude/spotlight-trailer`):** owner: "can our pause/play remote
  starts the trailer for that movie or show". `HubSpotlight.findTrailer` (Media Hub: `CardTrailer.findIn` with the
  page's source; Home: `_spotlightTrailer` via `whatsNewSource`): Play / Pause plays the trailer over the backdrop
  with sound (spinner by the badge while it looks, TopNotice "No trailer found for this title."), again = stop; a
  move, the next slide (`_cuts` remounts the AnimatedSwitcher so the old trailer's sound can't carry), leaving or
  TickerMode off stops it; the slideshow waits while one plays. Only where `CardTrailer.canFind`
  (`YouTubeStreams.supported`: never iOS / Apple TV / App Store builds): there Play / Pause still presses the slide's
  Play button. Apple asked the owner about another source (iTunes previews / iPhone web player). 1 string x 8
  languages; remote.html. test/spotlight_trailer_test.dart (3).
- **Claude, 2026-11-30 - Media Hub rows on Home (`claude/hub-rows-home`):** Critical (Discord) asked for a Trakt row on
  Home; owner chose "Any Media Hub row". Row bar menu **Show on Home / Remove from Home** + a house button in the row
  settings (`archive_row_settings` nodes[5]); `rowPreferences` flag `home` (`ArchiveService.homeRowKeys`,
  `setRowOnHome`, `canShowOnHome`: not search / collections / continuations, `homeRows()`); `HomeRowKind.hubRows`
  (`hub_rows`, after collections); Home loads them (`_hubHomeRows`, 30 a row, `hub.open()` once), OK opens the title
  page / show, hold = Remove from Home (`hub|` ids). Vesper AI `hub_rows` home / unhome + `on_home`.
  `widgets/hub_row_label.dart`. 1 string x 8 languages; remote.html. Tests: home_hub_rows_test, home_rows_test,
  archive_row_settings_keys_test. Not box-tested with the Siri Remote.
- **Claude, 2026-11-30 - Speed test (`claude/speed-test`):** owner: "a speed test in the app so a user can see how
  much internet the app is getting" (chose "Internet + your provider"). Settings > Help > **Speed test**
  (`services/speed_test.dart`, `screens/settings/speed_test_screen.dart`): Cloudflare download (4 connections, each on
  its own isolate: the main isolate capped it at ~55 Mbit/s) + ping from `Server-Timing` `cfL4 min_rtt` (two header
  values: `headers[...]`, never `headers.value`), 429 / 403 = "pausing this connection ... Try again in {n} min"; then
  the provider's own channel (the last watched) paced against its clock (TS PCR `TsClock` / HLS segment times):
  keeps up >= 0.95, just keeps up >= 0.85, else too slow; playback stops first, skipped while recording. Side by side
  from 700 px wide. Box-tested on the Homatics and Apple TV 1106. 34 strings x 8 languages; remote.html. Tests:
  speed_test_test (12, local fake Cloudflare + provider), speed_test_screen_test (3).
- **Claude, 2026-11-30 - /suggest + GitHub sponsors in Discord (tools only):** `tools/discord_help_bot/suggest.mjs`
  (`claude/discord-suggest`): the /suggest form for #suggestions (forum post tagged Under review, 👍/👎, similar
  open posts offered first, 10 min cooldown), live on the VPS. `.github/workflows/sponsors-discord.yml` +
  `.github/scripts/discord_sponsors.py` (on main ef9c58b0): every 30 min, new GitHub sponsors thanked in #general
  (public by name, private never; secrets SPONSORS_TOKEN with read:user only + DISCORD_SPONSORS_WEBHOOK; an
  Organization's login would need read:org, so it isn't asked). First: @willo71.
- **Claude (apple session), 2026-12-01 - Apple batch (`claude/mpv-source-switch`, worktree
  `VesperTV-claude-mpvswitch`, from main 5c422e03, uncommitted):** (1) **Tuliprox source switch on mpv** (owner: "add
  all these to TVos and iOS"; Android's half on `claude/shared-fixes-1092`): `services/desktop_source_switch.dart`
  (`DesktopSourceSwitch.watch`, `MpvSwitchPlayer`) from `DesktopPlayerScreen._watchServerSwitch` via
  `playPickedLiveSource(onServerSwitch:)`. Measured with the Windows libmpv against a splicing fake server (15 s burst,
  next source spliced in with a new PAT/PMT, scratch tool, not in the repo): same PIDs = 14.6 s with nothing done, 2.3 s
  with `drop-buffers` 1.5 s after the switch (also with Live pause & rewind armed); new PIDs = mpv lists the new tracks
  but stays on the old PID, picture frozen for good (drop or picking the tracks by hand didn't help) -> the stream
  opens again (2.8 s). "Source changed to X." 0.75-1.5 s after the new picture (250 ms polls). Paused / back in the
  copy = kept. Uses main's DesktopTimeshift, not the uncommitted LiveCopy (owner's plan). Hold Right = Sources comes
  from the shared `PlayerArrow.right` default (Android's commit); `_pressOptionTile('live_sources')` already opens
  Sources here. test/desktop_source_switch_test.dart (8). (2) **History includes channels zapped in full screen**
  (`_recordLive` -> `PlaybackService.recordWatched`, like Android's `play()`; trailers / catch-up out): they only reached
  the in-memory Recall list; also feeds the speed test's channel list. (3) **Apple TV plane gave up on slow 4K files**
  (LOG-Q857UL, 1103): `AppleTvVideoPlane._confirm` counted 4 s from `time-pos`, which a 4K MKV had 6.6 s before its
  first frame, and marked the player failed: the episode played on the texture (8-bit, SDR, stretched). Now
  `planeVerdict`: 4 s from the first decoded picture (`video-params/w`), 12 s of playback moving (core-idle no, not
  paused-for-cache) with nothing decoded, 60 s nothing at all (not failed). test/apple_tv_video_plane_test.dart (+4).
  (4) **Pause & rewind text on mpv**: the copy grows while the channel plays (~3 GB/h HD) up to the device's limit
  (`copyLimitGb`: computer 16, Apple TV 6, iPhone 3), then reopens at live; was "about 2 GB for 30 minutes" (owner kept
  the default ON). 8 languages; remote.html Android row no longer says "not yet" for computers / Apple TV; guide.json.
  Analyze 16, 3112 tests. Not tested on an Apple TV / iPhone. Also in the coming Apple TV build:
  `claude/desktop-open-reason` (own worktree, rebased on 5c422e03) and the speed test (Android's `claude/speed-test`).
- **Claude, 2026-11-30 - the Apple TV branch is in main (`claude/appletv-catchup` merged, owner: "Yes" to "one branch
  for both"):** 51 commits (mpv live pause + timeline, native video plane, Apple TV remote / Menu / comeback, render
  size steps, backup-server failover + freeze watchdog on mpv, Top Shelf / display match / no-blur pieces). Two review
  passes on what main gained (player stack; app shell / settings / widgets) for gates that let Apple TV-only code
  reach Android, computers or iPhone. Fixed from the review: the preview's open survives a quick second OK (full screen
  took the player: `DesktopMiniPlayer._openToken`), `Tuliprox.release` leaves a newer start of the same link alone (it
  could forget or end the new stream: test in tuliprox_player_routes_test), `GlassBlur.movingVideo` Apple TV only (menus
  lost their glass on computers / iPhone while the preview played), the mpv live copy on Linux in the app's cache folder
  (`/tmp` is RAM on Fedora / Arch). Shared on purpose, untested on computers / iPhone: the mpv live pause copy (on by
  default, 30 min), the frozen-picture watchdog, backup-server failover, Tuliprox release on preview zaps. New rules in
  §1c (Android and Apple together, double-verify Apple builds, batched Apple TV builds, two sessions as a team).
- **Claude, 2026-11-30 - catch-up carries on where it was left (`claude/catchup-resume`, worktree
  `VesperTV-claude-catchupresume`, from main aedea300):** owner: "is there a way for the player to remember its last
  position when resuming on that catch-up" + "Another progress line colour maybe ?". `services/catchup_resume.dart`
  (`CatchupResume`): per viewer, device-only (`vesper_catchup_places` in `_transferSkipPrefixes`: written every 15 s
  while catch-up plays). Both players note the place (Android `PlaybackService._noteCatchupPlace`: 5 s timer, `stop`,
  `_teardown`; computers / iPhone / Apple TV `DesktopCatchup._notePlace`). A programme picked again in the Timeline
  guide or the player's Channel schedule carries on there + TopNotice "Resumed at {time}"; Watch from the start,
  previous / next programme, skips don't. Forgotten: < 1 min in, last 2 min / 5 %, caught up with live, stopped at
  its programme end; 15 days, 150 places. Guide: `CatchupPlaceLine` (light blue `0xFF4FC3F7`) under part-watched past
  programmes. 1 string x 8 languages; remote.html "Carry on a catch-up programme" + guide.json; dev-notes/catchup-plan.md
  (last section). Tests: catchup_resume_test (8), catchup_resume_playback_test (4), catchup_guide_test (+1). Owner-
  confirmed on the Homatics (1099) and the Apple TV (1098).
- **Claude, 2026-11-30 - free guides by country + guide updates off the main thread (`claude/epg-update-filter`,
  worktree `VesperTV-claude-epgfilter`, from main aedea300):** owner: Update EPG spun ~7 min on the Homatics (one guide
  wrote ~154,000 programmes) + "even hidden channels" -> "Build 1-3"; then "fetch free EPG directly from the app"
  + "The more countries the better" -> "Yes build it". (1) Each guide's channel filter is read after the live lists
  load (`PlaylistManager.guideFilters` -> `EpgService.guideFilters`; not loaded = skipped + retried, all hidden =
  skipped). (2) `EpgService.stallGuard` (2 min idle / 60 min) replaces the 10-minute cap. (3) Per-guide log lines.
  (4) Guides are read on a background isolate (`xmltv_parser.dart`, `parseXmltvInIsolate`). (5) Settings > TV guide
  (EPG) > More guides > **Free guides by country** (`free_guides.dart`, `free_guides_screen.dart`): epgshare01's own
  list (69 countries + networks), the countries the groups name ticked, add -> link sure matches -> load, remove with
  its links; AI `epg_matching` action `free_guides`. Extra guides cap 5 -> 15 (`PlaylistProfile.maxExtraGuides`).
  23 strings x 8 languages; remote.html "Free guides by country" + guide.json. Details: dev-notes/free-guides.md.
  Tests: epg_update_filter_test (8), free_guides_test (4), free_guides_screen_test (2). Owner on the Homatics (1102):
  free guides worked, 156 channels matched ("usually the most watched ones").
- **Claude, 2026-11-30 - Multiview picture-in-picture (`claude/multiview-pip`, worktree `VesperTV-claude-mvpip`, from
  main aedea300):** .r.o.m.a.n. (Discord) + owner ("Next project a multiview / pip style"): "a PiP mode with up to 3
  PiP's on the right overlaying a full screen". Third layout after Equal / 1 + 3 on every platform (header button
  cycles; computers' Layout menu), `vesper_multiview_pip`, presets `pip`. Screen 1 = the whole area, small screens
  (only those playing or being picked) on its right edge bottom-up (`multiviewSlotRects(pip:)`); Add screen,
  `_pipKey` (Right / Down = small ones, Up / Down among them, Left = big, Up past the top = header), hold OK / Move to
  the big screen / Swap mode as 1 + 3, removing the big one moves the first small one up. Android native tiles: a
  small screen's SurfaceView goes to the media overlay layer (`NativeTileHole.overlay` -> `setTiles` `overlay` ->
  `MultiviewTiles.restack`, surface made again: a short blink on a swap). No new strings (reuses "Picture-in-picture").
  remote.html Multiview rows (also fixed: OK = menu, hold = enlarge / swap) + guide.json rebuilt;
  dev-notes/features.md. Tests: multiview_layout_test (+3), multiview_presets_test (+2), desktop_multiview_test (+1),
  desktop_multiview_remote_test (+2), native MultiviewTilesTest (3). Owner on the Homatics (1102): "Pip/multiview
  works well"; Apple TV build 1103 on `claude/appletv-catchup`.
- **Claude, 2026-11-30 - Trakt history read-back after Trakt's July API change (`claude/trakt-watched-pages`,
  worktree `VesperTV-claude-traktpages`, from main f4305423):** cillfog (Discord): Trakt history never pulled down,
  scrobbling fine. Trakt 2026-07-03 (#775): `/sync/watched/*` = page 1 of 100 unless paged, shows' seasons only with
  `extended=progress`: no episode was ever marked. `TrackerApi._traktPages` (250 a page, page-count header / empty /
  repeated page stop) + `extended=progress`; the film backfill reads every film with a provider TMDB id from the
  catalog database (`CatalogDatabase.vodTmdbIds`). Row in dev-notes/bugs-and-fixes.md. Tests: trakt_watched_pages_test,
  catalog_vod_tmdb_ids_test. Not tested against a real Trakt account.
- **Claude, 2026-11-30 - why an mpv stream won't open (`claude/desktop-open-reason`, worktree
  `VesperTV-claude-openreason`, rebased on main 5c422e03):** LOG-NSNXPY (iPhone, 1.0.74+969): every channel "Failed to open"
  in 2.5 s, endless spinner, nothing said why (owner: likely the provider, max connection 1; "Yes add the lines to
  the log"). `StreamOpenCheck`: after mpv's "Failed to open" (iPhone, Apple TV, computers) the app asks the provider
  once itself and logs `DesktopPlayer[tag]: provider answer: HTTP 403 ... (refused: connection limit)` / `HTTP 200 ...
  (the provider sends this stream: the player failed for another reason)` / `no answer (...)`; a refusal replaces
  "Reconnecting..." on screen (404 / 410 = "Your provider doesn't have this channel any more", owner: "Yes do the
  404"). Row in dev-notes/bugs-and-fixes.md. test/stream_open_check_test.dart (11). Checked on
  Windows with the real libmpv against a local server (403 "Max connections reached" -> connection-limit line +
  message; 404 -> HTTP 404 line; the check sends mpv's user agent, one extra request per failure). Not tested on an
  iPhone / Apple TV.
- **Claude, 2026-11-30 - shared fixes from the Apple TV 1092 review (`claude/shared-fixes-1092`, worktree
  `VesperTV-claude-sharedfixes`, from main 6d3db439; owner: "Yes add them to main"):** found while merging main into
  `claude/appletv-catchup` (dev-notes/apple-tv.md "Up to par with main (build 1092)"). Home asks the mounted TV home for
  its pill (`HomeScreen.rootPill`): a profile switch on Home with the top pill crashed Home (the kept pill called the
  disposed TV home), and Home opened at start (Open on = Home) had no pill; Play / Pause on Home's slideshow presses its
  button, on the pill nothing; the slideshow takes the room the pill + profiles leave (overflowed a 540-high TV by
  ~50 px); Up from Home's first row after the mini player stopped; Media Hub keys under 520 px high; computers'
  Multiview bar Left / Right; grid screens' subtitles keep media_kit's fit; the pill's More menu anchored with
  `rollDownAnchorOf`. Tests: home_pill_remount_test (failed before), home_top_pill_test (+1), home_whats_new_test (+1).
  Analyze 16, 2925 tests. Not box-tested on Android.
- **Claude, 2026-11-30 - Apple TV up to par with main, build 1092 (`claude/appletv-catchup`, worktree
  `VesperTV-claude-atvcatchup`; NOT merged into main):** owner: "Can you put tvOS up to par and double check
  everything for new bugs. I will test TvOS when done". main (1.0.74 + 1091) merged in (aeeed950), four review passes,
  fixes in 7828f2eb + d6365076; details: dev-notes/apple-tv.md "Up to par with main (build 1092)". **Fixes that
  matter on Android / computers too, only on this branch so far:** Home crash after a profile switch with the top pill
  (`HomeScreen.rootPill`), Home's pill missing at start with Open on = Home, Home + What's New + top pill overflowing a
  540-high TV, Play / Pause on Home's slideshow / pill playing the card under them, Up from Home's first row after the
  mini player stopped, Media Hub keys under 520 px high, computers' Multiview bar Left / Right. Analyze 16, all tests
  pass; tvOS CI build 1.0.75+1092. Next build > 1092.
- **Claude, 2026-11-28 - Pause & rewind live TV + the live timeline on mpv (`claude/atv-timeshift`, worktree
  `VesperTV-claude-atv-timeshift`):** Android's Live pause & rewind on computers / iPhone / Apple TV through mpv's demuxer
  cache on disk (`services/desktop_timeshift.dart`: `cache=yes`, `demuxer-seekable-cache=yes`, `cache-on-disk=yes` +
  `demuxer-cache-dir` in the temp folder, `demuxer-donate-buffer=no`, `demuxer-max-back-bytes` = minutes x 2 MiB of index),
  full-screen live only; skips / LIVE / "−1:23" tag / Play after a pause like Android; past what's kept = catch-up; copy
  file limits (append-only file: reopen at live past it). Apple TV bar's live timeline is a remote target
  (`widgets/desktop_live_timeline.dart`: Left / Right, OK, Back cancels) into the copy and catch-up. Settings row on
  media_kit too. Measured on Windows libmpv 0.36 (harness + a real Player); not on an Apple TV yet. Details + Send-log
  lines: dev-notes/live-pause.md "Computers / iPhone / Apple TV".
- **Claude, 2026-11-28 - Apple TV catch-up round + sideload .ipa (`claude/appletv-catchup`, worktree
  `VesperTV-claude-atvcatchup`, from main d32d2d4, uncommitted):** owner borrows an Apple TV 4K 1st gen (A1842, tvOS 26)
  and asked for a sideload path + "any Linux Windows or Android bug and features that is missing on the TvOS". (1)
  `tvos-build.yml` uploads the release build as an unsigned `.ipa` on every run (artifact `VesperTV-tvOS-ipa`,
  `tools/tvos/package_ipa.sh`) for atvloadly on Windows (dev-notes/apple-tv.md "Sideloading"). (2) GitHub #20 (968: every
  movie closed the app; the tester's Match frame rate off = fixed): **Match frame rate off by default**, tvOS mode-switch
  start / end logged + an `AppLog.step`, `VesperCrashNote` (uncaught NSException -> `NativeCrash:` next session); cause
  still unknown. (3) Merged in: text-field fix 10e5528, Receive keypad layout. (4) From two audits: back from the Home
  screen reopens live (`AppleTvComeback`: media_kit paused it forever), Tuliprox release in the preview / on close / before
  Multiview, Multiview from the tabs resumes in the guide, Dispatcharr source-pick reconnect on media_kit, User-Agent names
  the device, Sports Trak remote hints, Vesper `sources` / settings gates. (5) Second pass (owner: "Why not adding them
  now"; four parallel branches `claude/atv-*` merged in): mpv live pause & rewind (`DesktopTimeshift`, disk copy), live
  timeline scrub, Settings > Remote arrows + holds in `DesktopPlayerScreen`, backup-server failover + frozen-picture
  watchdog in `DesktopLiveRecovery` (`live_backup_servers.dart`, `mpv_freeze_guard.dart`), Recall after a relaunch, Sports
  Trak Play in Multiview + the Multiview tip on media_kit, Live buffer tile, Read replies aloud (`VesperSpeech`), Tuliprox
  server Recordings row, instant startup resume (Apple TV only). Generous Send-log lines everywhere (owner). Test build
  **1050** (pushed branch, tvos-build run 46148429304); list + log prefixes: dev-notes/apple-tv.md "Second pass".
  Next build > 1050.
- **Claude, 2026-11-30 - top pill: Down stuck after a tab change (`claude/pill-whatsnew-down`, worktree
  `VesperTV-claude-pillwhatsnew`, from main 1ce7495e):** Evilmaggot (Discord, Fire Stick + 4K Max, 1.0.74): Main tabs = top
  pill + Tabs > What's New on, going between Live TV / Movies / TV Shows "eventually gets stuck", Down no longer enters the
  section. Up from the content sets `_pillReturnDepth` 2; a new tab = fresh `_col2Scope`, so Down focused the empty scope
  and the recovery put focus back on the pill. `_moveColumnFocus`: depth 2 on a browse tab with nothing to restore =
  `_enterBrowseColumn`. Also true with What's New off (the test fails there too without the fix). Row in
  dev-notes/bugs-and-fixes.md; test/top_pill_whats_new_test.dart (3). Analyze 16, 2922 tests. Released as **test build
  1.0.75-dev.1091** (owner: "Test build since it's a pretty urgent one"). Not box-tested. Next build > 1091.
- **Claude, 2026-11-29 - release 1.0.74 (beta), +1090 (latest): the second Sunday weekly stable** (owner: "/cutr" right
  after "Commit all uncommitted work"). Android + Windows (zip from the same commit) + Linux (Flatpak + tarball) + Mac
  (`VesperTV-macos.dmg`, the first weekly with the Mac app's own Check for Updates) via CI `release_tag`. Since 1.0.73:
  live pause & rewind + Skip buttons, Data pool overlay, faster downloads for any slow file, Media Hub What's New +
  spotlight (Home option), fast trailers + card trailers, Search again / Torrents only, sources + Trakt / Simkl per
  profile, top pill, group colours + live styles (+ scenes, own styles), group rename, Select… Hide, History group
  switch, Multiview presets / sources / full-screen bar (all platforms), player Episodes + arrow holds, subtitle style,
  DTS in software, MKV second-SeekHead seeks, Tuliprox Player API (+ extras, DVR, input names), Dispatcharr Redirect,
  Silo #21, faster Update Content + closed updates after a reboot, sort groups on your phone, profile lock + tabs per
  profile + kids safeguards, Sync devices, From another device, Open by itself, remote buttons add-on, Settings folds,
  Mac weekly, desktop catch-up .ts, pt-PT (PR #19), Android 7.0 roots, #23 Streamer crash, live-pause crash, Sports
  Trak ANR / hidden groups / off switch. Analyze 16, 2919 tests (native 310 on the merged main). Notes:
  dev-notes/releases/1.0.74.md. For the owner, not public: the 8 branches merged on the release day (overlay button +
  size, What's New Home v3, Select Hide, phone groups, read-ahead-all, desktop Multiview bar, input names, Transfer
  keypad) ran only in box / Downloader APKs 1081-1089, never in a published test build. `main` moves to 1.0.75 after
  the cut. Next build > 1090.
- **Claude, 2026-11-29 - Tuliprox sources name their provider (`claude/tuliprox-input-names`, worktree
  `VesperTV-claude-tpxnames`, from main 9ec0ac96):** uzumaki (via the owner's photo of Stream sources: "Tuliprox · Quelle 1
  · 90 % zuverlässig"): "add the input name for the sources so we can know which provider it is". The Player API redacts
  input names by design; with an admin login in Settings > Tuliprox, `Tuliprox._withInputNames` fills them from the admin
  failover-members route (same uid, by member_vid, 1.5 s cap, 403 remembered). An `input_name` on the player routes'
  members would show for everyone with no app change. remote.html Tuliprox Sources row + guide.json;
  dev-notes/tuliprox-player-api.md item 2. test/tuliprox_player_routes_test.dart (+2). Not box-tested.
- **Claude, 2026-11-29 - Multiview full-screen bar on computers / iPhone / Apple TV (`claude/desktop-mv-bar`, worktree
  `VesperTV-claude-desktopmvbar`, from main 9ec0ac96):** owner: "Yes add it" (the Android bar, `claude/mv-sources`).
  `DesktopMultiviewScreen`: Apple TV's full screen (remote layout) gets Android's bar: Down opens it (`_onFullscreenKey`
  from the screen's listen-only `_onKey`), Up / Back close it (`_onBarKey`, PopScope), 6 s idle hides it; Pause / Play,
  Audio track (`DesktopAudio.tracksOf` / `label`), Subtitles (`DesktopSubtitles.embedded`, Off = `SubtitleTrack.no()`),
  Stream sources (live), Reload, Exit full screen; skip back / ahead only for files (`_canSkip`: not live, a duration;
  Live pause & rewind is the Android player's copy, mpv has none). Computers / iPhone (click layout) had no per-screen full
  screen: the hover bar gets a **Full screen** button (`_tvEnterFullscreen`), the screen then fills the window
  (`_buildFullTile`, takes the screen's focus stop; the other screens keep playing muted), the mouse moving / a tap shows
  the bar (no focus), a mouse resting on it keeps it, double-click / Esc / Back leave; keyboard Down / Space / Left /
  Right. The full screen and Apple TV tiles draw subtitles in the viewer's Subtitle style. `_BarButton` moved to
  `widgets/multiview_bar_button.dart` (`MultiviewBarButton`, + mouse hover), used by both screens. No new strings.
  remote.html + guide.json. No widget test (a playing screen needs libmpv). Not tested on a computer / Apple TV.
- **Claude, 2026-11-29 - Sort the groups on your phone (`claude/phone-groups`, worktree `VesperTV-claude-phonegroups`, from
  main 9ec0ac96):** owner: "a QR code when a playlist is being added / inside the group management ... sort with your
  phone before even saving the playlist". Group Management > **Use your phone** (TV boxes / computers; app bar + under
  Confirm): a QR opening the playlist editor on that playlist's Groups page; one editor server per Group Management page,
  kept until it closes (phone saves show at once). Add Playlist's Download content question: **Choose on your phone**
  (Choose Groups First + the QR; categories shown from the phone wait for Confirm's download). Editor page Groups tab:
  **Live TV / Movies / TV Shows** (Movies / TV Shows: hide + order; `GET/POST /api/groups?kind=`,
  `PlaylistSession.setGroupLayout`), deep link `#code&pl=&tab=groups&kind=`. 6 strings x 8 languages; remote.html +
  guide.json. Details: dev-notes/editor-group-move-copy.md (last section). Tests: playlist_editor_groups_test (+3),
  group_management_phone_test (3). Not box-tested.
- **Claude, 2026-11-29 - Faster downloads for any file that falls behind (`claude/read-ahead-all`, worktree
  `VesperTV-claude-readaheadall`, from main 9ec0ac96):** Reddit (davidbenWered, LOG-88RB32): a 6.3 Mbit/s episode came in
  at 3.2-5.4 and froze twice; owner: "extend that feature to all files ... only works if your IPTV provider gives you more
  than 1 connection". The read-ahead (several connections + 64 MB memory ring, +956) arms for files under 40 Mbit/s too,
  once the download falls behind (`VodStallTracker.downloadBehind`), and only when the source allows 2+ connections
  (`PlaybackService._readAheadConnections`: Media Hub = 3, the playlist's Xtream `max_connections`, "0" = unlimited = 3 (owner: "0 can be counted as unlimited";
  `XtreamApiService` / `PlaylistProfile.unlimitedConnections`, Playlists shows Max connections: Unlimited), M3U / unknown = off);
  big files keep arming at the start, now capped by the account's limit too (`setReadAhead` `maxConnections` ->
  `ReadAhead.setMaxConnections`, 1-3). `VodStallLog.readAheadPlan`. Settings row renamed **Faster downloads** + new help
  (8 languages). Logs `VodBuffer: read-ahead on (download slower than the file), up to N connections` / `... not used: the
  subscription allows 1 connection`. Tests: vod_stall_log_test (+4), xtream_unlimited_connections_test (2), ReadAheadTest (+1, 11). dev-notes/read-ahead.md.
  Not box-tested.
- **Claude, 2026-11-29 - Data pool overlay (`claude/stats-overlay`, worktree `VesperTV-claude-statsoverlay`, from main
  9ec0ac96):** owner after LOG-8JJQCQ (provider slower than the file): "download speed and data overlay ... the stream
  data request and what the provider is giving ... tick some parts of the data pool to keep as an overlay ... 4 corners
  ... transparency ... similar to a RTSS overlay". Settings > Advanced > **Data pool overlay**: on/off, corner,
  transparency, a toggle per line (Download speed, Stream needs, Data used, Buffered ticked; Video, Audio, Dropped frames,
  Reconnects). Download speed turns amber when the provider stays under what the stream needs (`StreamReading.slow`).
  Both players (Android StatsBridge + new keys `loading` / `bitrate` / `codecs` / audio format; mpv `cache-speed` etc.).
  Device-only keys, never synced. Then (owner): **Overlay size** (75-200 %) and a player **Hide overlay / Show overlay**
  button only while the Settings switch is on (options row tile `data_overlay`, phone / iPhone pill More, computers' bar +
  O key, Apple TV tile; it never flips the setting). Details: dev-notes/features.md "Data pool overlay". 33 strings x 8
  languages (l10n not dart-formatted); remote.html + guide.json. test/stream_meter_test.dart (24),
  player_touch_layout_test (+1). Not box-tested.
- **Claude, 2026-11-29 - Media Hub What's New: digital releases + Netflix-style spotlight (`claude/hub-whats-new`, worktree
  `VesperTV-claude-hubnew`, from main 9ec0ac96):** owner: "a what's new to media hub but we'd need to target the digital
  releases not what's in theater", "can't this be used instead of having a user adding a TMDB API key?", then a photo of
  Netflix's home: "it's a slide show. Build it for tv show also and add an option to show it on home". Lists = Trakt's
  public calendars with only the app's own Trakt client id (no viewer key): films `calendars/all/streaming` (this / last
  year's), shows `calendars/all/shows/premieres` (new seasons + series), last 30 days, most votes first, IMDb ids, metahub
  posters / backdrops / logos (`services/hub_digital_releases.dart`). Rows: a virtual list-only source first in
  `ArchiveService.enabledSources` (not on kids profiles / App Store / without a stream add-on / with Show Cinemeta catalog
  off). **Spotlight** `widgets/hub_spotlight.dart` at the top of Media Hub Movies / TV Shows (in the hero's place while the
  remote is above the rows) and, with Settings > Appearance > Home > **What's New on Home** (per viewer, off), across the top of
  Home (opens on it; full width, 58 % high, the backdrop blank behind it, gone while the mini player plays; slides = the
  Trakt list: 1087 tried the playlists' New rows, which hold 1990s films a provider added lately, reverted in 1088). 8 strings x 8 languages; remote.html + guide.json; dev-notes/hub-collections.md (last section).
  Tests: hub_digital_releases_test (7), hub_spotlight_test (5), home_whats_new_test (2). Not box-tested.
- **Claude, 2026-11-29 - Hide from Select… + History group switch (`claude/select-hide-history`, worktree
  `VesperTV-claude-selecthide`, from main 9ec0ac96):** owner: "Add a toggle to hide the history group. When hold Ok-
  select... On channels. Add an option to hide them. Instead of promoting : hold ok: add them. Maybe Hold ok: see options".
  Hold OK > Select… > hold OK menu gains **Hide these channels** (`_hideSelection`; `PlaylistManager.setChannelsHidden` /
  `PlaylistSession.setChannelsHidden`: one save per playlist, hidden channels are in `liveViewSignature` already; the remote
  stays on a channel left); the Select bar says "Hold OK: see options" (was "add them"). Settings > Appearance > Live TV >
  **History group** (per viewer `_vk`, `vesper_hide_history_group`, reloaded on a profile switch; Playlists-row
  `rowsAbove` and Select more groups follow it); Vesper AI `settings` key `hide_history_group`. 7 strings x 8 languages
  (l10n not dart-formatted). remote.html + guide.json. test/select_hide_history_test.dart (3). Not box-tested.
- **Claude, 2026-11-29 - Settings sections fold (`claude/settings-folds`, worktree `VesperTV-claude-settingsfolds`, from main
  17835303):** owner: "a sub group has a drop down ... In appearance if I want to tweak my live tv I need to scroll through all
  the tabs toggles". `settingsSectionWidgets` (TV pane + phone category page): a category with 2+ titled sections shows
  each as a `SettingsFoldHeader` (title, the rows' names while folded, count; OK / tap opens, folds the open one; OK again
  folds), one open per category (`_openSections`, kept while the app runs). Untitled sections and Start here always show;
  Right from the rail lands on the first row on screen (a folded header gets `firstNode`). Search unchanged. Old tests turn
  folding off (`debugFoldSettingsSections = false` in test/flutter_test_config.dart); test/settings_folds_test.dart (3) turns
  it on. No new strings. remote.html + guide.json. Not box-tested.
- **Claude, 2026-11-29 - Devices on this sync (`claude/sync-devices`, worktree `VesperTV-claude-syncdevices`, from
  main 17835303):** Reddit (Individual-Room27): "How can I see which devices are limited ... avoid waiting 30 days";
  owner: "Add it". Settings > Backup & devices > Sync > **Devices on this sync**: name, icon, last synced, Remove (frees
  the place; that device gets `device-removed` and stops). Names travel sealed with the sync key (`X-Sync-Label`), the
  relay keeps them beside the slot without reading them; a device refused for the limit lists them too and joins after a
  Remove. Relay: `GET /api/sync/<id>/devices`, `DELETE /api/sync/<id>/devices/<slot>`, meta `lbl` + `gone`. Details:
  dev-notes/cloud-sync.md "Devices on this sync". 9 strings x 8 languages; remote.html + guide.json. Tests:
  test_sync.py (+4), test/sync_devices_test.dart (5), sync_screen_test.
- **Claude, 2026-11-29 - Multiview: Stream sources per screen (`claude/mv-sources`, worktree `VesperTV-claude-mvsources`,
  from main 17835303):** AMD (Discord photo of the player's Stream sources): "a menu like this but in multiview ... select a
  lower quality stream to allow for more multiview streams". A screen's OK menu > **Stream sources** (live) on Android
  `MultiviewScreen._openSources` and `DesktopMultiviewScreen._openSources`: `liveSourceRows` + `showLiveSourceDrawer` +
  `playPickedLiveSource` (Tuliprox / Dispatcharr paths as in the player; Dispatcharr's in-channel switch = that screen
  reloads after `reconnectDelay`). The pick keeps the channel (copyWith url / headers); Android adds it to `_lighterTried` so
  the automatic 720p copy never overrides it. No new strings. remote.html + guide.json. No widget test (tiles need a real
  player). Not box-tested. Same branch (owner, Fire Stick 1073): Back in the drawer closed Multiview (the release of Back) -> `HeldKeySwallow.restOfPress` in live_source_drawer.dart; and **full screen: Down = the screen's bar** (OK there opens the screen's menu): Pause/Play, skip back/ahead by `SkipStep` (recordings / movies seek; a live screen arms Live pause & rewind when it goes full screen: `LiveTimeshift.arm(c, tile: true)` -> native `setTimeshift(..., tile)` lets a texture player keep the copy, one screen at a time, `LiveTimeshift.switchOff` on leaving full screen = back to live; LIVE button + behind label), Audio track / Subtitles when the stream has them (`SubtitleOverlay` on the full tile), Stream sources (live), Reload, Exit full screen; Up / Back close it, 6 s idle hides it, Play/Pause key works in full screen (`_showBar`, `_buildFullscreenBar`, `_BarButton`). test/multiview_fullscreen_bar_test.dart, live_source_drawer_back_release_test.dart. Computers / Apple TV / iPhone: `claude/desktop-mv-bar` (entry above).
- **Claude, 2026-11-29 - Main tabs: Top pill (`claude/top-pill`, worktree `VesperTV-claude-toppill`, from main 17835303):**
  owner: "an optional Main tab style where our left tab becomes a top pill style (similar to our bottom one on phone)";
  "Have both as option" (stays / slides away); "Exit and vesper AI inside more". Settings > Appearance > Look > **Main tabs**
  (`vesper_main_tabs` per viewer: `column` / `pill` / `pill_auto`; `AppPreferences.topPill` / `topPillSlides`). Not on a
  portrait phone (`_compact`). `widgets/tv_top_pill.dart` (`TvTopPill`: `PhonePillShell` + focusable slots, own Left / Right,
  Down = `onDown`, scrolls with `ensureVisible` jumps; `TvPillItem`; `TopPillSpec` for Home). TV home: the pill is the top
  bar (`_pillBar`: pill + clock / Updating spinner `_PillBarStatus`; app name dropped) on **`_col0Scope`** = depth 0 as the
  tabs column was, so Back walks content -> groups -> pill and every "focus the tabs" path works; no tabs column / divider
  (`_SlideSteadyWidth` counts none). Up at the top of the groups / list (`_upOrPill`: `focusInDirection(up)` else the pill),
  from the Timeline search button, or above the first browse row (`_moveBrowseRowFocus`) = the pill (`_focusPill` keeps
  `_pillReturnDepth`; Down = `_leavePillDown`). Left at depth 1 does nothing. Slides away = `AnimatedAlign` heightFactor 0
  while depth > 0 (still built so the scope can take focus). More = Vesper AI, Sort groups (TV tab; its top-bar button is
  off with the pill), Minimize / Windowed (computers), Exit; owner's 1077 photo: **Settings + Update Content moved into More**
  so every slot fits, the pill a little shorter, the clock + Updating spinner INSIDE the pill's right end
  (`PillBarStatus`, `TvTopPill.trailing`, also on Home's pill) because beside it the pill looked off centre. **Home stays a page** (video hand-off untouched) with its own
  pill (`HomeScreen.topPill`: Up from the profiles, or the first row without them, = the pill; its slots leave Home first
  via `_leaveHomeThen` = Home's own Back, then act). `_openMediaHub` split out of the column row. 5 strings x 8 languages
  (l10n files NOT run through dart format: main's aren't format-clean). remote.html "Tabs in a pill along the top" +
  guide.json. Tests: top_pill_test (4), home_top_pill_test. Not box-tested.
- **Claude, 2026-11-28 - Multiview presets (`claude/mv-presets`, worktree `VesperTV-claude-mvpresets`, from main
  d32d2d4):** owner (Apple TV 1069 test): "we should add *save preset* for multiview on all platform-up to 5 presets".
  Header **Presets** on Android `MultiviewScreen` and `DesktopMultiviewScreen` (computers / iPhone / Apple TV), one menu
  `widgets/multiview_presets_menu.dart`: OK opens a preset (playing channels keep their player, the rest close before the
  new ones open), hold = Rename… / Replace with these screens / Delete, Save these screens as a preset (5 max: asks which
  to replace); opening Multiview empty shows the presets first. `services/multiview_presets.dart`: channels (live only,
  id + name, found by name when the id is gone), equal / 1 + 3, the screen with the sound; per viewer
  `vesper_multiview_presets`, synced (ids remapped). 8 languages; remote.html + guide.json; dev-notes/features.md
  (Multiview). test/multiview_presets_test.dart (11). Not box-tested.
- **Claude, 2026-11-29 - phone player pill (`claude/phone-player-pill`, worktree `VesperTV-claude-playerpill`, from
  `claude/phone-data-pool`):** owner: "a menu option bar ... keeping the pill" of the main tabs / Media Hub; option 1
  (5 slots + More) with "More just swaps the first pill with a new one ... scrolling left or right". `widgets/player_pill.dart`
  (`PlayerPill`, `PlayerPillPage`: a slot that swaps the pill for Back + its slots, sideways scroll, back to the first pill
  when the controls hide); `phone_pill_bar.dart` split into `PhonePillSlot` / `PhonePillShell` (tabs look unchanged).
  Android `PlayerControls._pillSlots` (touch bar; `LabeledIconButton` draws as a slot under `PlayerPill.inPill`): live
  Favourite / Recent / Audio & subtitles (Audio, Subtitles, Audio sync) / Info / More (the rest of the bar's actions);
  catch-up LIVE / Previous / Next programme / Audio & subtitles / More; movies Favourite / Next episode / ... iPhone
  `DesktopPlayerScreen._touchPillSlots` the same (gains Audio sync, Start over, Skip, Multiview, linked channel).
  remote.html "The player's pill". test/player_touch_layout_test.dart (pill group). Not tested on a phone.
- **Claude, 2026-11-29 - Data pool on Android phones (`claude/phone-data-pool`, worktree `VesperTV-claude-phonepool`,
  from main d32d2d4):** owner (phone, landscape): Data pool display on, no card. Android opens it with OK or the
  options row's Stream info, and the touch bar has neither. Touch bar: Stream info (chart) button at the end while
  the setting is on (`PlayerControls.onStreamInfo`, `PlayerScreen._toggleTouchDataPool`). iPhone already had its
  Data pool button. remote.html Data pool row, bugs-and-fixes row, test/player_touch_layout_test.dart.
- **Claude, 2026-11-29 - Column lines: Transparent (`claude/column-lines-clear`, worktree `VesperTV-claude-linesclear`,
  from main d32d2d4):** uzumaki (Discord, via the owner's screenshot): "add transparent option to seperator lines".
  Settings > Appearance > Look > Column lines > **Transparent** (id `none`): no lines between the columns, across the
  tabs column / under the preview / the guide's hours, no programme outlines (space kept, focused cell keeps its
  ring). Vesper AI `column_lines` value `none`. 8 languages; remote.html + guide.json; dev-notes/group-colours.md.
  tv_group_colors_test, vesper_settings_tool_test. Not box-tested.
- **Claude, 2026-11-29 - network folder missing from Save to (`claude/network-folder-picker`, worktree
  `VesperTV-claude-netpicker`, from main d32d2d4):** AMD (Discord photo): Network folder settings showed his NAS,
  "Save recordings and downloads to" offered only This device. Settings loaded the places once at open; the
  `_RecordingVolumes` mixin reloads them when `RecordingService`'s network folder changes. Row in
  dev-notes/bugs-and-fixes.md. No widget test (the service is a singleton on the real app folder). Not box-tested.
- **Claude, 2026-11-29 - subtitle style (`claude/subtitle-style`, worktree `VesperTV-claude-substyle`, from main
  d32d2d4):** a user via the owner: "customize subtitles? Such as font or removing the black box". Settings > Playback >
  Audio & subtitles: Subtitle size (was only in the player), **Subtitle background** (Black box / Faded box / Outline only /
  Shadow only), **Subtitle colour** (white / yellow / aqua / green), **Subtitle font** (Default / Serif / Monospace); the
  player's Subtitles menu > **Subtitle style** (both players). `utils/subtitle_style.dart` (`SubtitleStyle`: ids saved,
  device-only keys `vesper_subtitle_background|colour|font`, kept out of sync like the size); Android `SubtitleOverlay`
  (box = decoration, outline = 8 shadows ~1/16 of the text size), media_kit `SubtitleView` style (computers, iPhone, Apple
  TV). Fonts by name: Android / Linux generic `serif` / `monospace`, else Georgia / Consolas (Windows) / Menlo (Apple).
  Picture subtitles unchanged. Vesper AI keys subtitle_background / colour / font. 8 languages; remote.html "Change how
  subtitles look" + guide.json. test/subtitle_style_test.dart. Not box-tested.
- **Claude, 2026-11-27 - Update while VesperTV is closed: why it rarely worked (`claude/closed-updates-fix`, worktree
  `VesperTV-claude-closedfix`, from main d32d2d4):** owner: "I still get the update content prompt on launch". (1) After a
  reboot a box without a clock battery is on its firmware's date when WorkManager reschedules: the owner's Homatics had
  both our jobs at `Delay=+185d20h` (`dumpsys jobscheduler`). `WorkClock.kt` re-enqueues any of our jobs waiting > 12 h
  on TIME_SET (`WorkClockReceiver`), 3 min after boot and at every launch; Send log `jobWait=` + `repaired:`. (2) With
  the app left in memory (Back) the job gave up when the app's own guide timer / a launch sync / the warm-up was already
  running (`app result=partial ... took=0s` every hour in user logs): it now waits for them, 8-min budget. (3) The job
  syncs a quarter of the interval (max 3 h) before due (`ContentDue.earlyFor`), so a launch rarely finds it due. Details:
  dev-notes/closed-app-updates.md "Why it rarely worked". Tests: content_updates_test, epg_guide_priority_test.
  Same branch, owner: "Build both, if the one request doesn't work on a provider then it falls back to its usual update":
  **Update Content in one request per list** (`services/xtream_bulk_list.dart`: `get_vod_streams` / `get_series` without a
  category to a temp file, indexed on an isolate, each category decoded from it; any failure = per category as before,
  remembered 7 days) + **no rewrite of a category that came back the same** (`category_sigs`, `upsertVodCategory(sig:)`).
  Owner's Tuliprox ("Dom", 1 connection) from the PC: ~20 min one by one -> 12.9-17.5 s, nothing new 10 s, sampled
  categories identical. Details: dev-notes/catalog-save-speed.md (last section).
- **Claude, 2026-11-27 - Media Hub: Search again when no stream was found (`claude/hub-search-again`, worktree
  `VesperTV-claude-searchagain`, from main d32d2d4):** Discord (Kal-el23): "no stream available" often (a slow add-on
  past its own time limit, AIOStreams 7 s by default, answers with nothing) and the source chip's Retry couldn't be
  reached with the remote ("I'm never able to get to that toggle"). The stream list's empty state now has a focused
  **Search again** tile (`ArchiveStreamSession.searchAgain`: every source that failed or found nothing asks again;
  `canSearchAgain`), it keeps the remote while they answer and the first stream that comes takes it (`_searchNode`); a
  chip of a source that found nothing asks it again (it only filtered to an empty list); the picker's key-listening
  `Focus` wrapper is `canRequestFocus: false, skipTraversal: true` (§10). Player Stream sources drawer: OK = Search
  again when nothing is listed, else a Search again row after the streams (Down). 3 strings x 8 languages; remote.html
  "No stream found? Search again" + guide.json. test/archive_search_again_test.dart (6). Log `ArchiveStreams: search
  again sources=N`.
- **Claude, 2026-11-27 - Open by itself: VesperTV after a restart or waking up (`claude/auto-start`, worktree
  `VesperTV-claude-autostart`, from main d32d2d4):** Discord request + owner "Build it". Settings > Profiles & startup >
  Startup > **Open by itself** (TV boxes): Off / When the box starts / ...or wakes up (`vesper_auto_start`, device-only).
  Restart: `BootReceiver` -> `AutoStart.kt` (needs Display over other apps; 1 px overlay for Android 15). Wake: the remote
  buttons add-on **version 2** (`AutoStartWatch.kt`: SCREEN_ON, never over another app; also after a restart), told the
  choice over the link. Settings explains what's missing (`AutoStart.need`). Details: dev-notes/remote-buttons.md "Open by
  itself". Tests: test/auto_start_test.dart, AutoStartPolicyTest (app 3 + add-on 6).
- **Claude, 2026-11-27 - Sports Trak "not responding" on big playlists (`claude/sports-trak-anr`, worktree
  `VesperTV-claude-sportsanr`, from main bde3ba0):** LOG-X7Z2W2 (SHIELD, 1036, 32k channels, 7 extra leagues): every 30 s
  poll held the UI 3.2-3.5 s (`MainStall ... jobs=[matcherPrepare]`), twice = ANR. `SportsChannelMatcher._matchDay` now
  breathes every 8 ms (`_Breather`), reads only each game's window of guide hits (sorted once, titles normalized once),
  same-league `namesOtherGame`, memoized `_fewestTerms`. Same results (dump compared); PC hold 482 -> 27 ms. Row in
  dev-notes/bugs-and-fixes.md; test/sports_matcher_speed_test.dart.
- **Claude, 2026-11-27 - live style scenes: sprites on a timeline + the editor (`claude/live-style-scenes`, worktree
  `VesperTV-claude-scenes`, from main bde3ba0):** owner: "Scope the sprite-scene engine", then "Loop on focus ... Rest when
  out of focus/highlight. Editor page now and AI connector updated". A style's `scene` (`services/live_style_scene.dart`,
  engine 2): pixel sprites (palette characters, frame sets, fps) and actors still or on a path of timed points (play,
  flip, hop `arc`, ease, show windows); `scene.at(t)` is stateless. Still = its `rest` moment; focused = plays from rest and
  loops, a visit is whole loops of >= 30 s (`LiveStyleBackground.visitFor`) so it stops on the rest moment; remote leaves
  = rest at once. `paintScene`: crisp (whole device pixels, cached frame images). Bank +4 original scenes (fox-trail,
  rocket-ride, sleigh-ride, slapshot); 1.0.73 and older leave engine-2 styles out. Site: **vespertv.app/styles/editor.html**
  (pixel editor + path table + live preview + notes + copy / load / built-ins, autosave) with `docs/styles/scene.js` = the
  Dart rules in JS (change both; `node tools/styles_editor/scene.test.mjs`), make.html `#scenes`. AI `live_styles`: SCENES
  format + `scene_notes`. Details: dev-notes/live-group-styles.md "Scenes". test/live_style_scene_test.dart.
- **Claude, 2026-11-27 - Your own live styles (`claude/live-styles-import`, worktree `VesperTV-claude-mystyles`, from main
  0593622):** owner: "import custom live groups so if users want to build their own". Colour… > Live styles… > **Your own
  styles…** / Settings > Appearance > Look > **Your live styles** (`MyLiveStylesScreen`): a link to a style file or the text
  (typed, a computer's paste, **From phone** = `PairingKind.styles`, 200 KB); `MyLiveStyles` makes ids `my-<id>`, saves
  `vesper_live_styles_mine` (household, synced), refreshes links once a run when the gallery opens; "Your styles" first in
  the gallery. Vesper AI / AI apps: tool `live_styles` (list / add / remove; the format is in its description). Site:
  vespertv.app/styles/make.html + starter.json. Details: dev-notes/live-group-styles.md "Your own styles".
  test/my_live_styles_test.dart. Same branch: on a touch screen (phone / tablet: no remote focus, a tap opens the group)
  styled rows and gallery previews move for 12 s when they show, then rest (`LiveStyleBackground.touchMovesFor`).
- **Claude, 2026-11-27 - black window after Update Content (`claude/update-content-black`, worktree
  `VesperTV-claude-ucblack`, from main 9d2573c):** LOG-5L9ZYS (Mac 1.0.73, "also on iOS"): Back / Esc / back swipe closed the
  progress page early and the update's closing `pop()` took the home off (empty navigator = black). `runBehindProgressPage`
  closes only that page; Update Content (Xtream + M3U) and Add Playlist's warm-up use it. A progress page pushed and closed
  around an await: never `navigator.pop()` blind. Row in dev-notes/bugs-and-fixes.md.
- **Claude, 2026-11-27 - catch-up on computers / iPhone: the `.ts` switch (`claude/desktop-catchup-ts`, worktree
  `VesperTV-claude-dcatchup`, from main 0593622):** LOG-WFEVGV (Mac 1.0.73, NL panel, NPO): every catch-up black, the
  panel's `.m3u8` never served its first segment; the desktop `.ts` switch only listened to media_kit's error stream
  (which leaves out `ffmpeg/demuxer` / `lavf` open failures) and had no 4 s rule. `DesktopCatchup.openFailed` + a
  `CatchupFormat.hlsPatience` timer (picture or moving position = playing), like Android. Row in dev-notes/bugs-and-fixes.md.
- **Claude, 2026-11-27 - What's New TMDB matches + Settings search focus (`claude/tmdb-trending-match`, worktree
  `VesperTV-claude-tmdbmatch`, from main 804013c):** cillfog (Discord). (1) With a TMDB key, What's New put trending
  films' posters / dates / ids on other catalog titles ("The Odyssey" 2026 on "The Navigator: A Medieval Odyssey - 1988",
  "Steps" on "The Fantastic 4: First Steps", "Hexed" 2026 on "Hexed (1993)"): the trending pass took the first word-search
  hit. Now `TmdbEnrichmentService.sameTitle` (title / original title, year from the catalog NAME first, +-1, no other
  TMDB id) and the last list's wrong stamps are cleared on the next refresh (`_undoWrongStamps`). Stamps from older
  weeks' lists stay (not remembered). (2) Settings search: the search key left focus on the clear X and Down did
  nothing; `onEditingComplete` goes to the first result and `TvTextFieldGate`'s arrow actions only act while the field
  has focus (every gated field with a button inside: clear X, password eye). Rows in dev-notes/bugs-and-fixes.md.
  Tests: whats_new_tmdb_match_test, settings_search_focus_test.
- **Claude, 2026-11-26 - a Trakt / Simkl account per profile + the phone's Connect window (`claude/trakt-profiles`, worktree
  `VesperTV-claude-traktprofiles`, from main 4c4ba57):** Discord (cillfog): "Can Trakt / Simkl be scoped per profile, or is it
  just one login for all profiles?" (owner: "work on it") + his phone photo: Connect Trakt's code ran down one letter per
  line past the window. Accounts stay Media Hub sources; each profile uses at most one of each kind (its own Enabled):
  `trackerSource` = the enabled one, `trackerAccounts`, `sameTrackerUser` (same name = same account, new token),
  `addTracker(login, profileIds:)` (null = this profile + the profiles that had that user), later accounts get
  `trakt://account/<name>` (the first keeps `trakt://account`), `_oneTrackerPerProfile` (also run by `setSourceProfiles`,
  so Media Hub sources' Profiles row keeps the rule): those profiles leave other accounts of that kind, an account on no
  profile is removed (one profile = the old replace). `TrackerSync` keys its 5-min history cache by the profile's logins.
  Trakt & Simkl screen, 2+ profiles: subtitle names the profiles, OK = Profiles / Use another account on this profile /
  Disconnect (says which profiles lose it); connecting offers another profile's account first, then asks Which profiles
  get it (`SourceProfiles.pick`; first account = the usual choice). Connect window (`TrackerSignInDialog`): < 600 px wide
  stacks the steps over the QR, the code is one line (FittedBox), phones / computers get Open in browser + Copy code;
  scrolls inside its 520 px box (AlertDialog `scrollable` asks the QR's intrinsic height: LayoutBuilder assert). 8
  languages; remote.html "A Trakt or Simkl account for each profile" + guide.json. test/tracker_profiles_test.dart (7).
- **Claude, 2026-11-26 - TMDB sort remembered + faster; provider movies tracked without their page (`claude/tmdb-cache`,
  worktree `VesperTV-claude-tmdbcache`, from main 4c4ba57):** owner: Expand catalog's TMDB sort ("Fetching TMDB release
  dates... x/y") took forever at every open. Causes: (1) a content update rewrites each category's rows from the provider
  (`_upsertVodCategory` delete + insert, M3U `INSERT OR REPLACE`), dropping every TMDB date / poster / backdrop and
  get_vod_info's artwork; (2) titles TMDB doesn't have were never marked, so they were searched again each open; (3) a search
  hit cost a second (details) request, 5 per batch + 150 ms pauses, a new connection per request. Now: schema v11
  `tmdb_checked` (`Channel` / `XtreamSeries.tmdbCheckedMs`); `CatalogDatabase._keptValues` carries release_date, poster_url,
  backdrop_url, provider_poster/backdrop_url, tmdb_checked through Xtream category replaces and M3U imports (tmdb_id is NOT
  carried: the provider's own id comes fresh); `TmdbEnrichmentService`: `needsLookup` (no date or poster AND not asked in
  30 days), one request per title (search results carry the art; a provider id that 404s falls back to search), 8-worker
  pool, one kept-alive `http.Client`, 429 pauses everyone (Retry-After), a title TMDB didn't answer for stays pending, one
  `setVodTmdb` / `setSeriesTmdb` write, Send log `TmdbEnrich:`. A searched id is no longer stamped into `tmdbId` (Trakt /
  Simkl / Skip intro trust it as the provider's). Trakt gap: `WatchTracker.startedChannel` (both players) registers an
  Xtream movie (`xt_vod_`) with its own TMDB id when no page did (launcher row, History, Vesper); episodes still need the
  show page. test/tmdb_cache_test.dart (7); catalog_search_test expects schema 11. Not box-tested, speed not measured.
- **Claude, 2026-11-26 - YouTube's bot check: say why trailers don't play (`claude/yt-bot-notice`, worktree
  `VesperTV-claude-ytbot`):** LOG-FYXL6N (SHIELD, 1036): no card trailer, ever; every client answered `LOGIN_REQUIRED`
  "Sign in to confirm you're not a bot" while the owner's PC got the same trailers. The VPS's address got exactly that answer,
  and no other anonymous client (android_vr, tv, tv_simply, tv_embedded, web, mweb, web_embedded, the YouTube Music apps)
  gets past it: YouTube flagged the viewer's connection (a VPN). Not fixable in the app. `YouTubeStreams` now logs YouTube's
  reason, pauses lookups 2 min after a bot check (`botCheck`) and `takeBotNotice()` is true once per block (again after a
  trailer came through). `tellIfYouTubeBlocked()` (detail_trailer.dart) shows the top message (TopNotice, like Tuliprox's
  busy notice): a Media Hub card right away; a title page only when YouTube's web player then gave up too (error or its 20 s
  timeout), never while a trailer plays. 8 languages; remote.html trailer row + guide.json. test/youtube_streams_test.dart (+4).
- **Claude, 2026-11-26 - Let's Encrypt roots for Android 7.0 (`claude/old-android-certs`, worktree `VesperTV-claude-certs`):**
  Discord: 2015 Sony Bravia (KDL-50W755C, Android 7.0): no movie / show posters, some channel logos missing; IBO Pro and a
  TiviMate rebrand show them. Android 7.0 (SDK 24 = the app's minSdk) lacks ISRG Root X1 (added in 7.1.1) and X2 (14), and
  Flutter's HTTP client trusts the device's root store: every Let's Encrypt image host failed the handshake. Proven on the PC
  with a Dart client trusting no built-in roots: valid-isrgrootx1/x2.letsencrypt.org fail, + X1 / + X1 + X2 = 200.
  `services/extra_root_certs.dart` (`ExtraRootCerts.installIfNeeded`, main.dart right after the sqflite setup) adds both to
  `SecurityContext.defaultContext` on SDK < 25 only (newer ones have X1; adding a root twice throws
  CERT_ALREADY_IN_HASH_TABLE); log `ExtraRootCerts:`. Java side (ExoPlayer, downloads): `res/xml/network_security_config.xml`
  = system + `@raw/isrg_root_x1` / `x2` with `cleartextTrafficPermitted="true"` (the config makes Android ignore
  usesCleartextTraffic). Roots from the Windows store / letsencrypt.org, SHA-256 pinned in the test
  (test/extra_root_certs_test.dart, 4). Release APK checked (config + both raw certs survive shrinking). Not tested on a
  7.0 device (no API 24 emulator image here).
- **Claude, 2026-11-26 - live group styles + Colour… on Favourites / History / Catch-up (`claude/live-groups`, worktree
  `VesperTV-claude-livegroups`, from main 1670eb2):** owner: "a bank of *live* group[s] that users could download ... Christmas
  ... snowflakes that starts to move on focus ... shooting stars *vesper style* ... sports" + colours for Favourites / History /
  Catch-up. Colour… > **Live styles…** = a gallery of 25 styles (Seasonal, Vesper, Sports, Fun) from
  `docs/styles/group-styles.json` = vespertv.app/styles/group-styles.json (site, not the relay: a new style is a commit; the
  relay's pending deploy). A style is data (fade + particle layers: shape x motion), saved as `style:<id>` where colours are
  (synced; older apps = no colour); still at rest, moving only while focused, 30 fps, 30 s per visit (`LiveStyleBackground` timer +
  `LiveStylePainter`, own RepaintBoundary; Homatics: any moving frame = a full-screen raster, ~21-27 ms). Favourites / History / Catch-up / Recently added: hold = Colour… + the old action (own-scope keys
  `__favorites__` etc.); Select more groups lists them first. Vesper AI / AI apps `groups` colour `style` + the four rows by name (`list` gives `rows`). Details + format + how to add a
  style: dev-notes/live-group-styles.md. Tests: live_group_styles_test, tv_live_group_styles_test (+ tv_group_colors,
  catchup_guide, vesper_my_groups updated).
- **Claude, 2026-11-26 - "Torrents only" in the Media Hub stream list (`claude/torrent-only-message`, worktree
  `VesperTV-claude-torrentonly`):** Reddit (davidbenWered, LOG-MGPDXB, KPN Amlogic box): after Import from Stremio every title
  said "No playable stream"; his Torrentio had no debrid service, so it answered 76 torrent links only (`torrents=76
  accepted=0`), which Stremio's own torrent engine plays and VesperTV never does. `ArchiveApiService.fetchStreams(skippedTorrents:)`
  counts the infoHash entries it leaves out; `ArchiveStreamSession.torrentsOnly` / `onlyTorrentsFound`; the picker chip says
  **Torrentio · Torrents only** (was No streams) and, with nothing playable, the picker and the player's Sources drawer say
  torrents can't play + turn on a debrid service in the add-on (`torrentsOnlyMessage`). 8 languages; remote.html "Watch with
  Real-Debrid or TorBox" + guide.json. test/archive_torrents_only_test.dart (4). Analyze 16, 2636 tests.
- **Claude, 2026-11-26 - trailers in our own player + Media Hub card trailers (`claude/fast-trailers`, worktree
  `VesperTV-claude-fasttrailers`, on main, APK 1032 on the Homatics):** owner (ARVIO video): our
  background trailer took 7.6-8 s on the Homatics (YouTube's web player 6-7 s of it). Owner chose ARVIO's way ("1 but
  not muted"): `services/youtube_streams.dart` asks YouTube's player API as its Vision Pro / Android / iPhone apps (no
  key; against YouTube's terms, breaks when YouTube changes; not App Store / Apple TV) and `TrailerVideo` plays the file
  (title pages: HD playlist, cards: 360p mp4); a failed file falls back to the web player once. `TrailerService`: add-on
  details pages at once, then Cinemeta, stream lists last; `quick` for cards; kept by title. Settings > Playback >
  **Trailers on Media Hub cards** (device, off): the card widens at 0.5 s, the trailer starts at 1 s with sound
  (`widgets/card_trailer.dart`, `PosterCard.wideVideo`, ValueNotifier slot); a card widens / shrinks with its row
  alone (`_wideTicks`: was a ~470 ms screen rebuild each). Homatics: card 1.6-1.8 s, title page 2.1-2.6 s (was
  7.6-8 s). Details: dev-notes/automatic-detail-trailers.md (last section). remote.html "Trailers on Media
  Hub cards". Tests: youtube_streams_test, hub_card_trailer_test, detail_trailer_test, addon_trailer_test.
  Then (8d16314, APK 1033 on the Homatics, box-tested): collections' pages (wide card) + Expand collection / catalog (focused 16:9 card, Wide
  cards only) through one `CardTrailerSlot`; test/hub_collection_trailer_test.dart.
- **Claude, 2026-11-26 - European Portuguese (`claude/pt-portuguese`, worktree `VesperTV-claude-pt`; owner: "You can complete
  Ricardo's work"):** GitHub PR #19 (Ricardo-Simoes, pt-PT, `lib/l10n/pt.dart`, 2,829 keys, compiled clean, no placeholder
  mistakes) merged with his commits kept; the 76 strings added since he started (Tuliprox DVR / own connection, network
  folder delete, group colours, Skip buttons, Pause & rewind, update-didn't-install, Episodes) filled in his style in a
  marked block for his review. Wired: `l10n.dart` (`Locale('pt')`, `_dictionaries`, `_ptOrdinal`, Sports words), Settings
  + Vesper AI pickers `Português (Portugal)`, `VoiceInput.language` `pt-PT` (Ukrainian has none there yet: falls back to
  en-US). test/l10n_portuguese_test.dart; vesper_profiles / vesper_settings tool tests list it. dev-notes/features.md.
- **Claude, 2026-11-26 - MKVs whose index is named by a second SeekHead (`claude/timeshift-crash`, same worktree):**
  cillfog (stable + test): every skip in Marshals (provider VOD, MKV) restarted the episode; VLC / browser / the provider's
  app seek fine. LOG-JKB6RY: `seek targetMs=1133600` -> `position reason=2` (seek adjustment) posMs=0 = media3 saw the file
  as unseekable. The real file (range-probed, owner gave the link; nothing kept): Lavf 60.20.100, the front SeekHead's only
  entry points to a second SeekHead at the end (seg+228162855), which names Cues (1,420 points, seg+228114316). media3's
  MatroskaExtractor reads the first SeekHead only (no chain) -> `SeekMap.Unseekable`. `MkvSeekHeadFix.java` (in
  HttpVideoAsset's `network` chain, files only): on an open at byte 0 with a known length it reads 4 KB, and when the first
  SeekHead names no Cues but another SeekHead, one range request (<= 4 KB) reads that one and the entry is rewritten in
  place to name the Cues (same 4-byte ID + position widths, <= 8 bytes change); else pass-through. Log tag `VesperMkv`.
  MkvSeekHeadFixTest (6; fixtures src/test/resources/mkv: one_seekhead.mkv = ffmpeg 9.1 output, two_seekheads.mkv = the
  same rebuilt into the Lavf 60 layout; media3 alone = unseekable, with the fix = seekable). A run against the real link got
  HTTP 509 (the provider's limit), not retried. Native 309.
- **Claude, 2026-11-26 - Live pause: channel change ended the app (`claude/timeshift-crash`, worktree
  `VesperTV-claude-tscrash`; merged into main without the held Streamer rule):** cillfog (Discord, OnePlus CPH2449, Android 16,
  LOG-PESV4J): "crash (java)" < 1 s after a zap with the copy on (5STAR -> ITV1 in the guide, no pause needed); the
  restart's resume-in-the-guide made it look like being sent out. `Timeshift.release()` / `restartWriter()` close the
  writer's connection from another thread; media3's `DefaultHttpDataSource.close()` nulls its stream, so a read that
  starts just after throws a NullPointerException, and the writer loop only caught IOException: uncaught on
  `vesper-timeshift` = app death (fast phone + fast local Dispatcharr stream = a wide window; the owner's phone never hit
  it). Now the read catches RuntimeException, the whole writer loop is guarded (anything = a failed connection, note
  `writer stopped: X`), `closeQuietly` and the release thread too. `TimeshiftTest`
  `release_whileTheWriterReads_neverEndsTheApp` (failed before: uncaught NPE). Plus `JavaCrashNote.kt`: a default
  uncaught-exception handler writes the thread + exception chain (first frames, links removed) to
  `files/vespertv_java_crash.txt`; Send log's Last exits prints it under the matching `crash (java)` (Android keeps no
  Java trace). JavaCrashNoteTest (3). Same branch (cillfog: his channels come through Dispatcharr in **Redirect** mode =
  straight to the provider): after a zap the old load woke with `STOPPED` and reopened the OLD channel while the new one
  opened (two provider connections). `Timeshift.release()` = the player moves on (`leaving`): a load reading the copy
  waits for its cancel (ExoPlayer interrupts it -> InterruptedIOException), up to `leaveWaitMs` 3 s, then the network as
  before; `switchOff()` (Dart turns the setting off, `VideoPlayer.setTimeshift`) keeps the old "back to the network".
  TimeshiftTest +2 (12).
- **Claude, 2026-11-26 - guide rows with holes (`claude/guide-holes`, worktree `VesperTV-claude-guideholes`, from main
  3ad3bb0):** owner's photo (Homatics, Compact UI + compact guide): ESPN 2 4K / ESPN 4K rows blank across the view (the box's own guide had
  nothing after ~06:30 for them; his iPhone's had: a source refresh failing, see HANDOFF). A row
  drew "No program data available" only with NO programme in the window; a guide that ended early (or an event-only channel)
  left every other stretch empty, and Down jumped sideways to the far block. `_TimelineRow._holes` +
  `_holeBlock`: uncovered stretches >= 5 min get the placeholder (OK = live, registered for Up/Down); on a catch-up row the
  past part is a catch-up block. test/guide_holes_test.dart; guide_whole_rows_test's Down now lands on the placeholder.
  **Real cause (owner: "Update EPG fixed it"):** `EpgService._runRefresh` counted an update as done when ANY guide
  loaded (`lastUpdated`, no retry), so a guide that failed beside one that worked waited the whole interval while its
  rows ran out. Now the failed guides alone are retried after 15 / 30 / 60 / 120 min (`_scheduleRetry(failedUrls)`,
  `_retryFailed` -> `_runRefresh(only:)`: the others keep their channels = priority kept, `lastUpdated` unchanged);
  log `EpgService: N of M guide(s) failed (hosts), retry in X min`. Retry state is in memory (a restart waits the
  interval). test/epg_guide_priority_test.dart (+1).
- **Claude, 2026-11-25 - Tabs + Minimalist per profile (`claude/profile-tabs`, worktree `VesperTV-claude-profiletabs`, from
  main 3ad3bb0, APK 1021 built):** owner bug: his wife's profile (Minimalist, Movies / TV Shows hidden, Media Hub on) changed
  his profile too: the Tabs switches + Minimalist were device keys. Now per viewer (`_vk`), reloaded on a switch
  (`reloadPaletteForViewer`), old value copied once to existing profiles (`_migrateViewerTabs`); with 2+ profiles Minimalist
  leaves Launch with profiles selector / Open on / Keep groups open alone. dev-notes/features.md (viewer profiles),
  remote.html "Each profile has its own tabs", test/profile_tabs_test.dart. Analyze 16, 2625 tests. Not box-tested.
  Same branch: Home's profiles row has a **Settings gear** left of the first profile (owner photo: "a little gear icon
  for a setting shortcut"; `_SettingsGear`, profile index -1, `_gearShown` = the TV / tablet / computer row only; Up lands on
  the profile in use, Left = gear, Left again = out of Home as before; `requireUnlock` then `SettingsMenuScreen`).
  test/home_settings_gear_test.dart. 2026-11-26 (owner: "kind of hidden to the left with a small indicator"): a slim
  tab until Left reaches it (or a mouse hovers), then it opens into the gear and the cards slide right; APK 1023.
- **Claude, 2026-11-25 - NEW tag on Continue Watching + player Episodes list (`claude/cw-new-tag`, worktree
  `VesperTV-claude-cwnew`, from main 98632fe):** Kal-el23 (Discord) + owner: "I'll do both". (1) Home's New episodes row
  is gone (`HomeRowKind.newEpisodes` removed; a saved `new_episodes` id is dropped by `HomeRows.parse`): a "Notify me"
  notice puts a gold NEW tag + "S2 E4 is available" on the show's Continue Watching card and moves it first (newest
  notice first); a finished show (no card) comes back as one; a followed show's scheduled next episode = "Airs in N
  days" on its card (upcoming-only cards for shows not in the row are no longer shown). Hub card with a notice opens the
  show page (`_openFollowed`, reads the notice) instead of resuming. (2) Player **Episodes** (options row tile id
  `episodes`, phone / computer top bar, remote buttons `opt:episodes`): `widgets/episode_drawer.dart`, opens on the
  episode playing, Up/Down, Left/Right or CH+/CH- = season, OK plays. Android `PlaybackService.episodeList` +
  `setUpNextQueue(seasons:)`; computers / iOS / Apple TV `DesktopPlayerScreen.queueSeasons`. Tests:
  home_new_episode_tag_test, episode_drawer_test, home_rows_test. Not box-tested. Same branch (owner: "can the AI mcp add
  colors to group" + "select more group"): Colour… > **Select more groups…** (`widgets/group_multi_pick.dart`: tick the
  column's groups, then one colour; `PlaylistManager.setGroupColorMany`, one save per playlist), Vesper AI `groups` action
  `colour` (exact name or words, own groups too, `none` clears, no TV confirm) + `settings` key `column_lines`. Needs the
  app update; AI apps must reconnect the connector to see the new action. Tests: tv_group_colors_test,
  vesper_my_groups_tool_test, vesper_settings_tool_test. 1017: Select more groups' button at the top; 1020: Back = cancel
  (hint "OK: tick · Back: cancel · Right: choose the colour"). Options row **Skip** tile (id `skip_step`, `widgets/skip_step_picker.dart`, `SkipStep.changes`;
  movies / episodes / catch-up / Live pause; computers too). test/skip_step_picker_test.dart.
- **Claude, 2026-11-25 - issue diagnostics (`claude/issue-diagnostics`, test build 1.0.74-dev.1014):** GitHub open issues reviewed. (1) #23 Google TV Streamer native crashes in the guide preview, no clue where: Send log's "Last exits" (now 5) lists each native crash's report (Android 12+ `ApplicationExitInfo.getTraceInputStream` tombstone: signal, cause / abort, crashing thread + 14 frames, the dead process's last 12 log lines), `TombstoneSummary.kt` (own small protobuf reader, falls back to library strings), read off the main thread. (2) #22 Fire TV "says installed, doesn't update": `UpdateAttempts.kt` notes the APK's / installed version, free MB and installer before the install (own prefs file, never transferred) and at the next start logs `VesperUpdater: updated to` / `did not install`; Check for Updates shows "The update to {version} didn't install ..."; Dart `AppUpdate:` lines. (3) #20 Apple TV 968 movies close the app: `AppLog.step` / `stepDone` write the current step synchronously to `vespertv_step.txt` (the main log is async and loses its last lines in a native crash); the next session logs `LastStep: the previous session ended during: ...` (Apple TV open 10 s, DisplayMatch ask 8 s). Tests: TombstoneSummaryTest, UpdateAttemptsTest, app_log_step_test, update_install_failure_test. **Found + fixed (test build 1.0.74-dev.1020):** #23's crashes = PowerVR driver null pointer in glDrawArrays on the MAIN thread (Hybrid Composition: the guide preview is a platform view when the native surface is off) with the menus on a TextureView. `getRenderMode` forced the TextureView on every box since +789 although the switch only shows with the native surface; now TextureView = native surface on AND the switch (off = Flutter's own SurfaceView, as before +789).
- **Claude, 2026-11-25 - Sports Trak: Find games in hidden groups (`claude/sports-hidden-groups`, worktree
  `VesperTV-claude-sportshidden`, from main 84c3eb6):** owner: a toggle so Sports Trak matches channels from hidden groups.
  Settings > Sports Trak > Channels > **Find games in hidden groups** (per viewer, off). `PlaylistManager.sportsChannels()` /
  `sportsHiddenChannels()` feed every Sports Trak place (matching, pickers, Networks, Multiview Live now, This game, reminders,
  Vesper game tools); channels hidden one by one stay out; never on a kids profile. Details: dev-notes/sports-channels.md.
- **Claude, 2026-11-25 - the Android player says VesperTV (`claude/vesper-user-agent`, worktree `VesperTV-claude-useragent`,
  from main 84c3eb6):** owner: Tuliprox's player column showed iMPlayer / TiviMate and "ExoPlayer" for us. Every Android stream
  without its own User-Agent now sends `VesperTV/<version> (Linux; Android) ExoPlayerLib/1.9.2` (`services/player_user_agent.dart`,
  set at startup into the vendored plugin's `AndroidVideoPlayer.defaultUserAgent`, which was the constant 'ExoPlayer'); the native
  zap (`NativeVideoSurface.replaceLive`) sent none (Android's `Dalvik/...`) and now passes the same one. Playlist / channel
  User-Agents still win. Computers keep `kDesktopStreamUserAgent` (libmpv is blocked by some panels); recordings / downloads keep
  `VesperTV (Linux;Android X) ExoPlayerLib/1.4.1`. test/player_user_agent_test.dart; NativeVideoSurfaceTest passes.
- **Claude, 2026-11-25 - DTS always in software (`claude/dts-software`, worktree `VesperTV-claude-dts`, from main
  84c3eb6):** dajokahn (Discord, onn 4K Pro, LOG-33PC25): DTS-HD movies silent with passthrough off; the box's
  Amlogic DTS decoder was used (listed, unlicensed). `DtsSoftwareDecoders` sends DTS / DTS-HD to FFmpeg on every box
  (§9) and keeps the old track pick (`TrackSelector`: hardware rank for DTS whose box decoder was hardware). Native
`DtsSoftwareDecodersTest` (8). Homatics +1005: Gladiator II's DTS 5.1 track picked by hand = sound through FFmpeg (owner);
the track-rank fix is in 1006. Still needs dajokahn's onn (test build).
- **Claude, 2026-11-25 - Live pause & rewind on one connection + Skip buttons (`claude/live-pause`, worktree
  `VesperTV-claude-livepause`, from main 84c3eb6):** owner + cillfog (Discord): pause / rewind live without catch-up and
  without a second connection; then "-30/+30 or -15/+15 ... also our normal -/+10". Vendored `Timeshift.java` +
  `TimeshiftDataSource.java`: once Dart arms it (live MPEG-TS, main player) the player's connection becomes a writer thread
  filling a rolling copy (cacheDir/timeshift, 16 MB files; 32 MB memory when storage is short); the player reads the copy;
  jumps land on a PCR/random-access keyframe via seekTo(0) (a live load reset); a dropped connection reopens under the
  player (TsSplice). `VideoPlayer.seekTo` ignores Dart seeks on a live stream while it runs: video_player_hdr's play()
  seeks live to 0 (position clamped to duration 0), which made every Play after a pause reconnect to "now". Dart
  `LiveTimeshift`, `PlaybackService.timeshift*`, info bar -N / +N / LIVE + "−1:23" tag, timeline scrub (catch-up past
  the copy), remote Rewind/FF. Settings > Playback > Live TV > Pause & rewind live TV (0/10/30/60 min, default 30) and
  Player > Skip buttons (5-60 s, `SkipStep` / `SkipIcon`, every skip button incl. desktop). Not HLS / Multiview / mpv yet.
  dev-notes/live-pause.md; fake provider tools/fake_live_ts. TimeshiftTest (9), live_timeshift_test (14).
- **Claude, 2026-11-25 - group colours (`claude/group-colours`, worktree `VesperTV-claude-groupcolours`, from main
  5856373):** owner: "a red contour and red lettering to my Sports group", still highlighted normally when on it. Hold OK
  on a live group or an own group > **Colour…** > No colour + 8 presets (`utils/group_colors.dart`, stable ids saved);
  `_GroupRow.tint` = a fine fade behind the row when the remote is elsewhere (was outline + name in 996; owner
  asked for a gradient instead, `claude/group-colour-gradient`). Same branch: Settings > Appearance > Look > **Column lines** (the column dividers
  + the guide's, Default / Theme color / White / the 8 presets, per viewer, `columnLineColorOf`). Per viewer + playlist like the group star
  (`vesper_group_colors_<playlist|own>`), synced, follows a rename, in `liveViewSignature`. Details:
  dev-notes/group-colours.md. Tests: group_colors_test, tv_group_colors_test.
- **Claude, 2026-11-24 - Tuliprox Player API extras (`claude/tuliprox-api-extras`, worktree `VesperTV-claude-tpxextras`,
  from main dc1f3c2):** uzumaki merged the Player API into develop (3.3.206/207, the VPS runs 3.3.207); owner: "Add them
  all for future proofing". Sources: **Your own connection** (split a shared stream, then switch just for you), member
  health labels (Unstable, % reliable, retry in N s). Event socket (`/me/events`): busy reasons on computers too, "another
  device took over", "the server moved this channel", recordings refresh. **Server DVR**: hold menu Record on the server /
  weekly, Channel schedule, Recordings "On the Tuliprox server" (snapshot over the binary `/ws`). Watch progress to /
  from the server for Tuliprox movies / episodes. Channels / EPG / bouquet / MCP: API only. One-off recordings send an
  empty target (Tuliprox after 3.3.207 fills it in); 3.3.207 refuses it -> MCP fallback. Details: dev-notes/tuliprox-player-api.md item 11; remote.html
  "Sources on a Tuliprox channel", "Record on the Tuliprox server". test/tuliprox_player_extras_test.dart (18).
- **Claude, 2026-11-24 - kids adult groups, profile switch speed, Search typing (`claude/kids-adult-speed`, worktree
  `VesperTV-claude-kidsadult`, from main b05fd52):** wile.e.coyote's log LOG-GT8TZG (Onn 4K, 1.0.74-dev.980, 277k movies,
  68k channels; saved in Logs/). (1) Kids search still found adult movies: the profile allowed almost everything (Show
  All, then only the TV tab's adult group hidden). Owner OK'd a safeguard: groups named XXX / Adult / Porn / 18+ / +18
  (`utils/adult_groups.dart`, also What's New's SQL list) are always hidden on a kids profile, never saved as allowed,
  padlock on the Groups page, Vesper `allow_groups` skips them. (2) Profile switches waited 30-64 s on Home's Recently
  added (one IN query sorted every row): one query per playlist on `(playlist_id, added_at)`
  (`CatalogDatabase._newestRows`). (3) Search froze ~3 s per letter: 68k names overflowed the 60k fold caches;
  `TitleSearch.prepare` / `rankFolded` + an Expando per channel, folded while the keyboard opens. Details:
  dev-notes/bugs-and-fixes.md (3 rows), features.md (viewer profiles), remote.html "What a Kids profile can see".
- **Claude, 2026-11-24 - Media Hub sources per profile (`claude/source-profiles`, worktree `VesperTV-claude-sourceprofiles`,
  from main d5aa980):** owner: users want different sources / Stremio imports per profile ("for this profile or a drop
  down to select which profiles gets it"). **Profiles** row (2+ profiles only) on Add a source, Import from Stremio and
  each source's options: Only this profile / Every profile / ticks (kids = PIN). Writes every profile's Enabled + the
  shared default (a profile made later gets only what every regular profile has); an add-on another profile already
  has is turned on for the chosen profiles instead of "Already added". Details: dev-notes/features.md (viewer
  profiles); remote.html "Different add-ons for each profile". Tests: source_profiles_test, source_profiles_picker_test.
  Same branch: **leaving the Media Hub ends its search** (owner: it was still there next time; the query lives in the
  app-wide ArchiveService): `ArchiveScreen.dispose` clears every type's search when the last Media Hub page closes
  (`_openPages`; a title page / player over it keeps it). test/archive_search_leave_test.dart (fails without).
- **Claude, 2026-11-24 - start screen after a profile pick / switch (`claude/profile-switch-home`, worktree
  `VesperTV-claude-profilehome`):** wile.e.coyote (Discord, Open on = Home, profiles selector on): (1) picking a profile in
  Who's watching after Back opened TV, not Home: `StartupRoutes` applied Open on to the first build only; now
  `reopen` (main.dart `_finishProfileSelection`) builds the start section again, clearing the crash-guard flag if armed.
  (2) After a switch from Home's profile cards, Back from Home opened Who's watching: the TV root (keyed by viewer)
  remounts under Home and the new one lost `_returnToTv` (700 ms guard + tabs focus); `_remountHandOver` carries it
  (and Home as the root tab on phones). Tests: home_back_navigation_test (16 remount cases, 8 failed before),
  startup_routes_test. His other items: kids search = test build 979/980; second playlist hidden on kids = intended
  (allowlist); slow profile load = waiting for a log. Analyze 16, 2499 tests. Not box-tested.
- **Claude, 2026-11-23 - player arrows: holds + options-row tiles (`claude/arrow-holds`, worktree `VesperTV-claude-tvhold`, merged
  with main 625e6f7):** the 2026-11-21 arrow holds (Hold Left / Right / Up / Down in the player, 550 ms) were never committed;
  committed 10e67f4 + main merged. Owner: let an arrow (or a held one) be any options-row button, e.g. hold Right = Sources.
  `PlayerArrow.actions` + `opt:<tile id>` (Sources, Audio track, Subtitles, Audio sync, Recall, Start over, Reload, Live
  buffer, Stream info, Picture, Multiview, Search); `PlayerOptionsOrder.activate` presses the hidden row's tile through its
  InkWell's ActivateIntent. Owner box test +983: hold Left = Back to the guide sent the arrow's repeats into the guide
  (hours back in catch-up): `HeldKeySwallow` keeps the rest of a press (hold or non-zap press) from what it opened.
  Details: dev-notes/remote-buttons.md; remote.html "Choose what the arrows do in the player".
- **Claude, 2026-11-23 - Debrid accounts page wording (`claude/debrid-help`, worktree `VesperTV-claude-debridhelp`):** owner:
  many users think Settings > Advanced > Debrid accounts is where their debrid add-ons go. The page now opens with a box
  "This page doesn't add movies or shows" + where content comes from (a Media Hub source such as Torrentio / AIOStreams
  set up with the debrid key) + **Open Media Hub sources** (focused first on TV); the key text below is shorter; the
  Settings row subtitle says "Only for the Ready tag. Add content in Media Hub sources". 7 languages; remote.html "Watch
  with Real-Debrid or TorBox" + guide.json. test/debrid_page_test.dart.
- **Claude, 2026-11-23 - Profile lock (`claude/profile-lock`, worktree `VesperTV-claude-profilelock`; merged into main, test build 1.0.74-dev.980):** users (via the
  owner): a kid leaving the app or starting it in the morning landed in Main. Settings > Profiles > a profile > **Lock
  with PIN** (any non-kids profile, `ViewerProfile.isLocked`; on/off asks the PIN): opening it asks the household PIN
  everywhere (Who is watching?, Home cards, profile page, Vesper `profiles`), a start with it in use shows Who is
  watching?, and so does coming back after **Lock profiles again** (Every time VesperTV is left / 1 / 5 / 15 / 30 min /
  1 h, default 5, device-only; main.dart `_lockLifecycle` + `_relockIfDue`, `profileRelockDue`). Kids cards show a
  child icon now, the padlock = locked. Details: dev-notes/profile-lock.md. Not box-tested before test build 980.
- **Claude, 2026-11-23 - kids profile search leak (`claude/kids-search`, worktree `VesperTV-claude-kidssearch`; merged into main, test build 1.0.74-dev.979):**
  Discord (wile.e.coyote): adult group hidden, kids profile + PIN, a quick search still showed adult content and
  played it. A kids profile's hidden groups were "groups the playlist lists minus the allowlist", so anything unlisted
  counted as shown: catalog movies under a category the provider renamed / dropped (never pruned from the DB),
  Xtream channels in an unlisted category (Uncategorized), editor renames, and every group before the list loaded.
  Now `_KidsHiddenGroups`: hidden unless allowed (allowlist title or its editor name; own groups and NUL move titles
  pass). Media Hub (owner: "Add the media hub safeguard" + PIN on its sources): on a kids profile every source is
  off until turned on for it (`ArchiveService.isKidsProfile`, a source with no saved Enabled = off; one added there
  is on there), and Media Hub > Sources / Servers ask the PIN (`_openWithPin`; Settings already did). Details:
  dev-notes/features.md (viewer profiles), remote.html "What a Kids profile can see". Tests: kids_search_test (3 of
  4 failed before the fix), kids_media_hub_test.
- **Claude, 2026-11-23 - Tuliprox Player API (`claude/tuliprox-user-api`, worktree `VesperTV-claude-tpxuser`,
  test +971):** Tuliprox's dev (uzumaki) added `/api/v1/me/*` (branch `feature/player_user_api`, on the owner's VPS).
  VesperTV signs the playlist's own user in (user + password from the stream URL, memory only) for **Sources without
  an admin login** (own stream's failover members with quality, switch with plain refusal words), **ends the previous
  stream on a channel change / stop** (`DELETE /me/streams/{uid}`, uzumaki: "on channel switch, drop the previous";
  Android `_playChannel` + `stop()`, computer player on channel change only), and words **`X-Tuliprox-Fallback`**
  (native `StreamStats.fallback` + `[Tuliprox reason]` in HTTP errors) with channels already playing that can be
  joined, listed in Sources. Old servers / no player features = the admin routes as before. Tuliprox e5704880
  (VPS since 16:17): the Player API is found through `player_api.php` `server_info.player_api_path` (no Settings
  sign-in needed, `vesper_tuliprox_found`) and Android takes the exact stream uid from `X-Tuliprox-Stream-Uid`.
  The player's Sources / Tuliprox messages roll down from the top (`TopNotice`, `widgets/top_notice_overlay.dart`):
  the bottom snackbar covered the options row and Sources. Owner-tested +971..+974 on the Homatics + phone: zaps
  release the old stream, busy reasons in words, a full account joins a running channel (`free_shared_joins`).
  Source switches still land 20-30 s late (the player sits ~20 s behind live: Tuliprox bursts; asked the dev).
  Details: dev-notes/tuliprox-player-api.md. Analyze 16, 2468 tests + native StreamStats 15.
- **Claude, 2026-11-23 - Rename a group on the TV + by voice (`claude/group-rename`, worktree
  `VesperTV-claude-grouprename`):** owner: groups could only be renamed in the playlist editor (or by Your AI's
  `rename_group`), and his voice try did nothing. Hold OK on a live group > **Rename…** / **Use the provider's name**,
  on an own group > **Rename…** (`askGroupRename`; `PlaylistManager.renameLiveGroup` / `renameUserGroup`); the
  group's order, star, hidden state, channel order and editor placements follow the new title
  (`PlaylistSession.carryLiveGroupState`, `UserGroups.rename` / `renameRef`). Vesper: `my_groups` rename + built-in
  "rename the group X to Y" in 6 languages (no AI key needed). Name dialogs dispose their controller after the close
  animation (use-after-dispose assertion). Details: dev-notes/editor-group-move-copy.md, dev-notes/vesper-ai.md.
  Tests: group_rename_test, tv_group_rename_menu_test. +970 on the Homatics.
- **Claude, 2026-11-23 - faster catalog saves (`claude/desktop-catalog-speed`, worktree `VesperTV-claude-catalogbench`):**
  uzumaki (Tuliprox dev, Linux): Update Content / Add Playlist "extremely slow" (164k movies, 44k shows, `SlowDb:
  upsertVod n=1610 541ms`). Xtream movie / show saves now use `_insertMany` (many rows per INSERT, like the M3U import)
  and the four single-column category / playlist indexes are dropped (covered by `(playlist_id, category_name)`). On
  Windows / Linux every sqflite database shares ONE `sqflite_common_ffi` isolate, so a long save also delays guide /
  Movies reads. Measured in a CPU-capped Linux container (`tool/bench/`, image `vesper-bench`): database alone 2.4x
  faster, the app's save path ~25-30% (0.2 CPU: 21.4 -> 15.8 s, worst read wait 408 -> 303 ms; the rest is handing
  rows to that isolate). New Send log line `CatalogSync:` (downloads vs saves). Next steps + numbers:
  dev-notes/catalog-save-speed.md. Analyze 16, 2445 tests. Test APK +967. Not box-tested.
- **Claude, 2026-11-23 - Dispatcharr Redirect streams in Sources (`claude/dispatcharr-redirect-sources`, worktree
  `VesperTV-claude-dredirect`):** cillfog (Discord): streams on a Redirect stream profile played as the channel but not
  when picked in the player's Sources. Dispatcharr 0.34.1 redirects only channels; one stream on Redirect gets 188 bytes
  then nothing (reproduced on the PC's test server). A Redirect stream now plays the provider's address for an admin
  login (shown `url`; no X-API-Key to the provider) or `skip_redirect=true` with the key for others (Dispatcharr proxies
  it). Redirect = Dispatcharr's own rule (locked profile "Redirect"; stream profile else the default), read via
  `DispatcharrApi.streamProfiles`. Analyze 16, 2442 tests. Details: dev-notes/dispatcharr.md (2026-11-23). Not box-tested.
- **Claude, 2026-11-23 - "From another device" + iCloud backups + Apple TV parity (merged into main + pushed for
  Sunday 2026-11-29's 1.0.74; Apple TV part needs a test box):** (1) `claude/welcome-sync`: first launch gets a third
  button **From another device** (Sync code / Receive a transfer / Restore from iCloud / Restore a backup;
  `FromAnotherDeviceScreen`, `WelcomeChoice`), iPhone / iPad Backup folder in Files (`BackupFolder`, Swift
  `VesperBackupFolder`), iPhone / iPad / Apple TV **Also save to iCloud** + **Restore from iCloud** (CloudKit private DB
  `iCloud.app.vespertv.player`, record `Backup` per device, Swift `VesperICloud` in both runners, entitlement-presence
  guard): dev-notes/icloud-backups.md. (2) `claude/appletv-parity`: Apple TV match frame rate (tvOS 17+
  `AVDisplayCriteria`, SDR only, `AppleTvDisplayMatch` + Swift `VesperDisplay`), 128 MiB player buffer, no passthrough
  on tvOS + "Sound out" row, options row tile order, **Top Shelf** rows (TopShelf extension added in CI by
  `tools/tvos/add_topshelf_target.rb`, App Group `group.app.vespertv.player`), and `tvos-build.yml` signs the archive
  ad hoc with the entitlements (an unsigned archive lost iCloud / App Group): dev-notes/apple-tv-parity-plan.md.
  Apple portal (container, App Group, both App IDs, `app.vespertv.player.TopShelf`) + CloudKit `Backup` schema
  (deployed to Production) done 2026-11-23. Swift only compiled by CI. Analyze 16.
- **Claude, 2026-11-23 - Move Up / Down redraw + double-Down wrap (`claude/channel-move-redraw`, worktree
  `VesperTV-claude-moveredraw`):** owner (Homatics): moving a channel Up / Down showed nothing until OK, then it
  appeared in its new place. Not the wrap (his guess): since the TV guide speed-up (10c94bb, 1.0.70) the TV tab
  redraws only when `liveViewSignature` changes, and neither a group's channel order (`PlaylistSession.channelOrder`,
  also the editor's Channel order) nor the Favourites order / sort was in it; OK's own setState redrew it.
  Now `channelOrderVersion` (bumped on move, editor order, viewer load) + the stored Favourites order and sort are in
  the signature (own groups were already in via `_myGroups`). Owner also asked that the Timeline guide's wrap (Down on
  the last channel -> first, +950) take a **second Down**: the first stops, a new press within 2 s wraps; a held
  Down's repeats never wrap (`_noteDownRelease` HardwareKeyboard watcher, armed row cleared in `_trackFocus`).
  Tests: playlist_editor_groups_test (redraw: failed without the fix), guide_programme_steps_test (second Down, held
  Down), guide_whole_rows_test. Analyze 16, 2402 tests. Test APK +965. Not box-tested.
- **Claude, 2026-11-22 - Transfer keypad fits a TV screen (`claude/tvos-receive-keypad`, worktree
  `VesperTV-claude-tvkeypad`, from main 75e94a6):** owner's Apple TV photo: Settings > Transfer > Receive on this device
  cut the Back / 0 / OK row off. Measured at 960x540: the stacked page (notes, 16-slot code, status, 4 rows of 76x58
  keys) ended at 584 px, so Android TV boxes scrolled too; Apple TV's safe area (60/80 pt = 30/40 here) cut row 3 as
  well. Wide and short (>= 720 wide, < 600 high): code + notes on the left, keypad on the right
  (`_entrySideBySide`; the code shrinks to fit, `FittedBox`); upright phones keep the stack. By size, not OS
  (owner: "this needs to carry over other os"): tested on an Android TV box, Apple TV, Android / iPhone on their side
  (390 high: the stack didn't fit there either), Windows / Mac / Linux windows. Keys' remote moves are explicit
  (`_onKey` grid), so nothing changed there. Last row now ends at 422 px. `test/transfer_keypad_fits_test.dart`.
  Analyze 16, 2408 tests. Not box-tested.
- **Claude, 2026-11-22 - M3U header guides + `.xz` guides (`claude/m3u-header-epg`, worktree `VesperTV-claude-m3uepg`,
  74de60a, merged into main + pushed for Sunday 2026-11-29's 1.0.74):** a user's M3UPT list (m3upt.com/iptv, Portuguese public channels) showed no guide.
  Its guides are named in the list's own header, `#EXTM3U url-tvg="…epg-m3upt.xml.xz,…epg-locomotion.xml.xz"`, which
  VesperTV read for catch-up only, and both are `.xz`, which it couldn't open (gzip only). Now: (1) `M3uParser.guideUrlsOf`
  (`url-tvg` / `x-tvg-url` / `tvg-url`, comma lists, web links only); every download reports them (`fetchAndParse
  onGuides` -> `M3uList.guideUrls`, both the isolate parse and `M3uImport`); `PlaylistManager._keepPlaylistGuides` saves
  them as `PlaylistProfile.playlistEpgUrls` (null = never read) and hands new ones in use to `onGuidesFound` -> main.dart
  `EpgService.loadAdded` (loads at once, not a guide update: `lastUpdated` / retry untouched). A playlist added before this
  build reads its list's first line once at start (`M3uParser.fetchHeaderGuideUrls`, `PlaylistSession._readGuidesOnce`).
  **A blank EPG URL on an M3U = its list's guides** (`PlaylistProfile.mainEpgUrls` / `guideUrls`, like an Xtream panel's
  own xmltv.php); a typed one wins. Used by `epgSources`, the playlist editor (Main guide, Main guide 2), Vesper AI
  `epg_matching`, `ContentDue`, Send-log redaction; EPG settings shows them as the blank field's hint. (2) `.xz` guides:
  `EpgService._autoDecompress` sniffs the XZ magic, `_unxz` writes the download to a temp file and unpacks it file to
  file on a background isolate (`package:archive` 4.2.0, now a direct dependency); a cut file = "Damaged .xz guide".
  Real check: M3UPT's 1.7 MB guide = 39 MB XML, 91 of 157 channels filled, 3.5 s on the PC. `archive`'s own XZEncoder
  writes streams its decoder flags incomplete: tests use a real xz-utils fixture. `test/m3u_header_guides_test.dart`
  (16). Analyze 16, 2398 tests. Not box-tested. Same day: **`VesperTV-macos.dmg` attached to release 1.0.73** (CI run
  45083800016 = the release commit 8260255, owner: "Just put it on GitHub"); from 1.0.74 every Sunday release gets it
  through CI and the Mac app's Check for Updates (entry below). Next build > 963.
- **Claude, 2026-11-22 - Mac in every Sunday release (`claude/mac-weekly`, worktree `VesperTV-claude-macweekly`, from
  ca7b47c, merged into main + pushed for 1.0.74; owner: "windows Linux Mac should all be part of sunday's updates"):** `macos-build.yml`
  takes `release_tag` like the Linux workflows (build main, check tag = commit, upload `VesperTV-macos.dmg` with
  `--clobber`, delete older versioned DMGs); dev-notes/release.md §6 step 4b runs it with the Linux ones. Only the
  `.dmg` goes on a release, never the Mac `.zip` (old Windows updaters take the first `.zip`). App: macOS Check for
  Updates now reads releases (`AppUpdateService`: only Linux returns null; `pickAsset('macos')` takes `.dmg` or
  `-macos.zip`) and opens the DMG in the browser like Windows' zip, with its own hint (7 languages); test builds are
  APK-only so a Mac never sees them. README + site: Mac card (#mac, macOS 12+, Open Anyway) and buttons; download
  labels lost their version (they said 1.0.72 after 1.0.73: nothing in the Sunday steps updates them). 1.0.73
  already has the DMG (attached by hand, run 45083800016); its Mac app can't check for updates yet (1.0.74 can).
  Mac app not tested on a Mac (CI build only).
- **Claude, 2026-11-22 - release 1.0.73 (beta), +963 (latest): the first Sunday weekly stable** (owner: "/cutr").
  Android + Windows + Linux (Flatpak + tarball via CI, release_tag). The `stable` branch was created on the release
  commit. Since 1.0.72:
  - weekly stable + test builds (Update channel), version + build in Settings > Help, Send log in Help;
  - PR #12 Fire OS 6 passthrough in Compatibility video;
  - read-ahead for big movie files;
  - M3U DRM (ClearKey / license servers / stream headers);
  - 4K Reload, Dispatcharr reconnect after the switch;
  - guide whole rows + 7 days ahead, programme steps, OK on a group, wider logos;
  - player options row order + transparency, Left = Back to the guide;
  - Sports Trak matching + launcher Live now row, Silo, editor Duplicates sort;
  - TV focus + baked backdrops.
  Apple TV work rides along in the shared code. NOT in it: the Apple TV text-field fix `claude/appletv-search-focus`
  10e5528 (TestFlight 962 only), arrow holds (`claude/arrow-holds`, uncommitted). Analyze 16, 2382 tests. Notes:
  dev-notes/releases/1.0.73.md. `main` moved to 1.0.74 after the cut. Next build > 963.
- **Claude, 2026-11-21 - guide rows + reach, Apple TV remote (merged into main for Sunday's 1.0.73, owner: "Yes"):**
  Unbeaten82 (Apple TV, full-video guide, Compact UI): (1) the bottom channel was always cut off: a focused block off the
  view sideways called `Scrollable.ensureVisible`, which also scrolled the rows to the block's top, 4 px inside its row;
  `_ProgramBlockState._revealHorizontally` now scrolls sideways only, the rows' scroll clamps (no iOS / tvOS bounce).
  (2) The guide stopped 5 h ahead: Right / swipe / a computer's sideways wheel past the usual window (1 h back, 5 ahead)
  opens a later 6 h window like catch-up's, up to 7 days (`_anchorFor`, `_shiftTo`, `_shiftPastEdge`); Back = now; a
  programme crossing a window edge is one press. Every OS (one shared guide). (3) Details card line heights (Compact cut
  2 px). `test/guide_whole_rows_test.dart`. Apple TV: touch surface setting (dev-notes/apple-tv.md, TestFlight 954), hold
  OK repeats (`held_ok_repeat.dart`, 952), 4K HDR `hwdec-image-format nv12` on iOS / tvOS (929). **Unbeaten82 confirmed on
  TestFlight 954 (2026-11-22): no more solid blue on UHD channels, and the guide's bottom row shows whole.** Next build > 954.
- **Claude, 2026-11-21 - Silo media server (`claude/silo-server`, worktree `VesperTV-claude-silo`):** Discord (BallerMC)
  + owner: Silo (siloserver.org) in the servers connector, every OS incl. iOS, standalone (owner: "not just through
  jellyfin"). Settings > Media Hub sources > **Connect Silo** (its own row; also inside Connect a media server): the
  server's usual address, a TV code approved on its `/activate` page (QR) or a
  password, then a household profile (+ PIN). Native `/api/v2` (`services/silo_api.dart`), not its Jellyfin port (needs a
  second address the admin sets). `MediaServerKind.silo`; `MediaServerLogin` gained `refreshToken` / `profileId` /
  `profileName` / `profileToken` (8 h access token renewed on a 401, saved by `ArchiveService._keepServerLogin`). Play =
  a session per play (`POST /playback/start`, original file, signed link, no header): the stream link is a placeholder
  `…#silo-file=<id>` resolved in `archive_playback._resolve`; never reused from a resume, no downloads. Both players
  report to `SiloSessions` (60 s heartbeat; Silo ends a play after 5 min without one). Tested against a real Silo in
  Docker (`silo-test`, localhost:8090) + `test/silo_api_test.dart`. Details: dev-notes/silo.md.
- **Claude, 2026-11-21 - player batch +945..+950 (`claude/player-options-order`, merged into main with
  release-channels; main = `1.0.73+950`, the first Sunday stable's name):** TV player options row order (hold OK on a
  tile = move, `vesper_player_options_order`, `lib/widgets/player_options_order.dart`; tile ids are saved, never rename),
  Settings > Playback > Player: **Player bar transparency** + **Options row transparency** (per viewer, 0 % solid,
  15 % = old look, 100 % clear, `playerMenuAlpha`), Timeline guide Down on the last channel wraps to the first, Sports
  Trak top row clock (Show clock). **Reload on 4K** (owner LOG-PSBGV7): the S905X4 has ONE 4K HEVC decoder, so
  `reloadCurrentChannel` first lets the same player re-take the stream (`_reuseNativeLive`), 4K (>= 3000 px or
  `Real4kChannels`) closes the old player before the new one (`_replaySame` + `play()`), HD keeps build-then-swap
  (test/reload_4k_decoder_test.dart). +950 is on the Homatics; the 4K Reload is not box-tested yet.
- **Claude, 2026-11-21 - weekly stable + test builds (`claude/release-channels`, owner: "lets implement it. it will
  help me slow down"):** AMD's Discord suggestion. Stable every **Sunday** (first: 1.0.73 on Sunday 2026-11-22), test builds
  = GitHub pre-releases `<next>-dev.<N>` in between, hotfix = the only mid-week stable. App: Settings > Check for
  Updates > **Update channel** Stable / Test builds (`vesper_update_channel`, device-only, never transferred);
  `AppUpdateService.checkForUpdate(channel:)` (test = `/releases/latest` + `/releases?per_page=20`, highest version
  with an asset, `pickNewest`), semver `compareVersions` (`1.0.73-dev.951 < 1.0.73`), `shouldOffer` (a test-build
  install only takes newer: no downgrade offers); "Test build … is available" in the screen and the launch popup.
  7 languages. Discord: pre-releases go to `DISCORD_TEST_WEBHOOK` (purple embed; skipped until the owner sets the
  secret). Docs: dev-notes/release.md §0 (table of what goes where, branches, versions, hotfix, switch-over),
  §6b (test build steps), CLAUDE.md §1 (end every report with **→ test build / → Sunday / → hotfix / → box test**),
  `/cutr test`. 1.0.72 and older can't see test builds (no setting): testers switch after installing 1.0.73.
- **Claude, 2026-11-21 - Linux on the 1.0.72 release (owner: Flatpak on the release + future releases build it):**
  `VesperTV-linux-x86_64.flatpak` (Linux Flatpak run 44890879246) + `VesperTV-linux-x64.tar.gz` (Linux build run
  44853299883), both from the release commit 6f693f8, replace `VesperTV-1.0.70-869-linux-x64.tar.gz`. Names without a
  version so the site / README link `releases/latest/download/...`; the site's Linux buttons open the Linux card (#linux)
  with both. Both workflows take `release_tag` (dev-notes/release.md step 4b): build main, check tag = commit, upload,
  delete older versioned Linux files. The Flatpak is only CI-tested (installs, no missing libraries, runs 20 s under Xvfb),
  not yet on real hardware (VA-API, playback).
- **Claude, 2026-11-20 - release 1.0.72 (beta), +928 (latest):** owner chose to release from just before the Apple TV
  merge (can't box-test its Android player rework yet), plus Settings > Interface > Guide > Long channel names on two lines
  (per viewer, off). Android + Windows (zip from the same commit); Linux asset stays 1.0.70-869. Released from
  `claude/release-1072` (d44ebea + the option + this commit) = origin/main; local main also has the Apple TV merge
  (fa006a3) on top, unreleased, needs a box test (+927). Since 1.0.71: the sync fix (held settings written at every
  launch, safe held edits), scan to link, Dispatcharr / Tuliprox sign-ins in Transfer / sync / backups, guide programme
  details + edge to edge, channel numbers, editor Link guide / Channel order, Media Hub IPTV copies in Sources, phone
  Media Hub pill, Ukrainian, backup How often, Update Content refreshes the guide. Site / README Windows + Linux
  buttons now use `releases/latest/download/...` (the 1.0.70 tag links were 404 after the in-place rename). Notes:
  dev-notes/releases/1.0.72.md. Next build > 928.
- **Claude, 2026-11-20 - sync fix + scan to link, +924 (`claude/sync-held-fix`, merged into local main, not pushed,
  not released):** a user's TV 1 lost favourites / group changes after linking TV 2. 1.0.71's fast launch skipped the
  pre-load sync with Fast startup on, the only one allowed to write held keys (`SyncState.deferred`), so linked
  devices never got playlists / settings (after a remapping join: nothing), and an edit there + one failed round sent
  the stale list up as removals. Fix: `SyncEngine.applyHeld` (offline, base as the server) via
  `CloudSyncService.applyHeldBeforeLoad` on every launch (marker `cloud_sync.json.held`), held state kept until a
  round completes, `rebaseHeldEdit` merges JSON objects field by field. Owner-tested +923 (box -> cleared Xiaomi):
  everything arrived, first restart 2 s for 213 settings (owner OK), normal launches 2 ms. Dispatcharr / Tuliprox
  sign-ins now go with Transfer, sync and backups (a payload without one keeps the device's). Link a device QR =
  `pair.vespertv.app/sync#code` (App Link, relay `/sync` + assetlinks deployed), joins only on OK. Details:
  dev-notes/cloud-sync.md, HANDOFF.md. Next build > 924.
- **Claude, 2026-11-20 - guide details + phone Media Hub pill (merged into local main, not pushed, not released; +911 on the Homatics,
  +910 on the owner's Xiaomi):** (1) Full-video Timeline guide (owner's TiviMate photo): resting **1 s** on a programme opens a card under
  its row (title, times, progress + min left, description), over the programmes only; any move closes it. 3-row layout grows upward
  (`_GuideDetailsGrow`), Expand pushes rows down. Both guide lists use `widgets/gap_extent_list.dart` (`GapExtentList`: fixed rows + one gap,
  O(1) offsets; NOT `itemExtentBuilder`, whose varied list sums every row above per layout). Settings > Interface > Guide > Programme
  details in the guide (per viewer, on). Full video is edge to edge: no SafeArea side minimum (top bar keeps 16 px), hidden columns' dividers
  0 wide, `_SlideSteadyWidth.columnsWidth` counts the dividers. (2) Phone Media Hub (`_phoneLayout` = narrow, not TV): one top row (Back,
  Media Hub, small search pill, Live TV, Servers, Refresh), no hero, bottom pill Movies / TV Shows / Sources / Sort (old Menu) / Discover
  (More catalogs); shared `widgets/phone_pill_bar.dart` also draws the TV home's phone tabs. Owner: "perfect". Analyze 16, 2224 tests.
  Next build > 911.
- **Claude, 2026-11-19 - release 1.0.71 (beta), +905 (latest):** owner said "/cutr" after "Merge all including Tuliprox". Android + Windows
  (zip built from the same commit); the Linux asset stays `VesperTV-1.0.70-869-linux-x64.tar.gz` (not rebuilt). New version name because
  the updater compares tag vs versionName. Since 1.0.70: catch-up `.ts` fallback / instant -10 / Dispatcharr `.ts` (`services/catchup_format.dart`),
  frame-rate fix (Match 60 Hz, FPS badge), Dispatcharr Connect adds its playlist + same format + admin switch + phone Sources tab, Tuliprox
  Sources + Settings page (end-user API / reconnect headers: the Tuliprox developer agreed to add them, fine-tune then), Media Hub More catalogs +
  OK popup badges + slimmer rail + mouse rows, one player-bar focus ring, fast launch + one-line guide channels, phone Sports Trak / Guide / launch
  resume group, big-playlist editor (56k channels), stream test audio, international cricket on ESPN. Analyze 16, 2204 Flutter + 252 native
  tests. Notes: dev-notes/releases/1.0.71.md. Next build > 905.
- **Claude, 2026-11-19 evening - catch-up speed, frame rate, focus (see HANDOFF "STATE NOW"):** Xtream catch-up asks
  `.m3u8` first (exact start, cheap seeks; dev-notes/catchup-plan.md) but some panels build HLS on demand (12-44 s,
  Fire TV LOG-76X9CH) and Dispatcharr's `/timeshift/` serves `.ts` only (`.m3u8` = 404): `services/catchup_format.dart`
  saves `.ts` per playlist (after a refusal or 4 s without a picture), catch-up keeps a 30 s back buffer (-10 was a
  12-17 s server round trip), `FrameRateProbe` uses the average gap (ms-rounded PTS 16/17 ms read 58.82 fps = no
  60 Hz match). Branch `claude/catchup-ts-fallback` uncommitted; +900 on the Downloader link. Merged in main 8d6bd5f:
  Media Hub **More catalogs** (AIOMetadata Home-off catalogs) + smaller rail. Committed, not merged: Dispatcharr
  Connect adds its playlist (9cb0d57), one player-bar focus ring (9ead7a5). Next build > 901.
- **Claude, 2026-11-19 - Media Hub rows with a mouse (computers), +869 (merged to local main, not pushed, not released):**
  owner on PC/Linux. `isDesktopTarget` only (TV/phones unchanged): hovering a poster 350 ms shows its backdrop + hero (small
  delay so a sweep doesn't swap backdrops; off the posters the selected title comes back; hovers right after an arrow key are
  ignored), a click selects + widens the card at once (`PosterCard.onSelect`), a click on the selected card or a double click
  opens it, the row no longer jumps the pick to the left edge (`_revealCard` only brings it into view) and a shrinking wide
  card to its left doesn't slide it away (`_keepPlaceAfterCollapse`). `widgets/desktop_row_scroller.dart`: own mouse drag
  (Flutter's Scrollable starts a mouse drag after 1 px, which ate clicks; this one starts at kTouchSlop like the tap), arrows on
  row hover toward more (animateTo one screen: computers only), loads more near the end. Owner-tested on Windows ("very well
  done"). `test/archive_mouse_rows_test.dart`. Analyze 16, 2132 tests. Next build > 869.
- **Claude, 2026-11-18 - release 1.0.70 (beta), +861 (latest):** owner said "Commit merge and /cutr". Android first; same day owner asked "push windows and Linux": Windows zip (from 026e521) + Linux `VesperTV-1.0.70-861-linux-x64.tar.gz` (CI from e689309, apt step now times out/retries) added, site/README point at 1.0.70. Was Android only;
  Windows stays 1.0.68, Linux 1.0.63 (+702). Since 1.0.69: group tools (TV Group management shown first + All / Shown /
  Hidden + Countries "Hide every group"; editor Groups tab hidden fold, bulk hide, country chips + Keep only; Discord
  clayts450 / Jacek), Dispatcharr (+837..+859), Select…, subscription ending reminder, This game: Choose a different
  channel, TV guide speed (+847), Multiview start/tags, live resume after Hub/Home/Multiview, Sources switch fix, leagues.
  Analyze 16, 2127 tests. Notes: dev-notes/releases/1.0.70.md. Next build > 861.
- **Claude, 2026-11-18 - +851..+859 (merged to local main, not pushed, not released):** Dispatcharr > Sources in the player
  (`DispatcharrSources`: first / only / vesper; the channel's own row says Automatic) + `X-API-Key` on picked Dispatcharr
  streams (user shown instead of Anonymous). **`PlaybackService._reuseNativeLive` never reuses the player for a channel
  with httpHeaders** (NativeVideoSurface.replaceLive takes only the URL: AMD's LOG-AP4L8B). Sources list shared in
  `services/live_sources.dart`. Vesper AI tools `sources`, `network_folder`, settings key `dispatcharr_sources`. TV hold
  OK > Select… (tick channels: Favourites / Add to group…, `_selection` ValueNotifier). Subscription ending reminder
  (`provider_expiry_overlay.dart`, Xtream expiresAt, once a day). Leagues: Ekstraklasa + Polish I liga (TheSportsDB),
  Swiss, Eerste Divisie, Irish. Guide titles in team codes ("TOR @ BOS") + picker chip. Network folder result above
  the buttons. Next build > 859.
- **Claude, 2026-11-18 - This game: Choose a different channel (`claude/game-search-sources`, +850 on the Homatics):** Discord request via the
  owner (a game's 2-3 matched channels were all wrong for one provider's names; searching meant leaving the game). The player's Left
  panel This game tab ends with **Choose a different channel** (`PlayerSidePanel._findChannel`, Android + Windows): Sports Trak's own
  picker + Remember this channel? through the shared `pickChannelForGame` (sports_screen.dart), then the pick plays. Tried in the live
  Sources drawer first; moved here (it already lists the game's channels). Box-tested with a temp 12 h game window. Testing picks on the
  owner's box: never Forget my pick (`clearFor` also removes team picks). Next build > 850.
- **Claude, 2026-11-17 - release 1.0.69 (beta), +827 (latest):** owner said "/cutr". Android only; Windows stays 1.0.68, Linux 1.0.63 (+702). Live player one bottom info bar, sync fix (an edit on a held key wiped other devices' favourites, `rebaseHeldEdit`), Send-log sync lines, plus +809..+822 (stream badges, movie buffer, Sources, closed-app updates, Multiview decoder, seek bar). Notes: dev-notes/releases/1.0.69.md. Next build > 827.
- **Claude, 2026-11-16 - Stream badges (`claude/stream-badges`, worktree `VesperTV-claude-badges`, test +812, uncommitted):**
  owner showed Xperience's Nuvio badge packs. Settings > Playback > Movies & TV Shows > **Stream badges**: paste a
  Nuvio / Fusion badge pack address (same URL as Nuvio's Badge URLs; From phone = `PairingKind.badges`); Media Hub
  source picker + player source drawer show its pictures (`StreamBadgeRow`), else VesperTV's own format tags as gold
  `GoldTag`s. Pack patterns are Java regexes: leading `(?i)` -> case-insensitive, Java-only syntax skipped
  (`streamBadgeRegExp`); matched in an isolate killed after 8 s (a runaway third-party pattern turns the pack off, never
  freezes the box). Loaded on first use, never at startup; re-downloaded after 24 h. Device-only. Format, drawing rules
  and measurements: `dev-notes/stream-badges.md`. Next build > 812.
- **Claude, 2026-11-14 - release 1.0.68 (beta), +802 (latest):** owner said "/cutr and update git and website with the new windows zip". Android **and Windows** (zip built from the same commit; Windows was on 1.0.61, site/README Windows links now point at 1.0.68); Linux stays 1.0.63 (+702). Since 1.0.67: Minimalist switch + Home tab switch, live list rows lose the eye/star (hold OK menu) and the info card no longer covers the list, guide follows the clock, Media Hub Expand collection / Sort and Filter / AIOStreams as a Jellyfin server, Multiview recordings, Sports Mode next 3 days, Windows feedback batch (+797/+798, Stop in full screen disposes the taken player, one Exit row). Analyze 16, 2001 tests; native suite not rerun. Notes: dev-notes/releases/1.0.68.md. Next build > 802.
- **Claude, 2026-11-13 - release 1.0.67 (beta), +781:** owner said "/cutr". Android only; Windows stays 1.0.61,
  Linux 1.0.63 (+702). Since 1.0.66: the glide to / from full screen reworked after frame-by-frame recordings against
  TiviMate on the Homatics (video trails the guide by 2 frames = no black on Back, 220 ms easeOutCubic in, Timeline row
  cache, `SemanticsGate.kt`, stay in the group after full screen), poster hold menu (favourite / mark watched; movies and
  shows, IPTV + Media Hub), Media Hub player title top left, phone Home in the pill, Sports Trak next 3 days, Ask before
  exiting, Group Management any-word search, sync 4 devices, frame cost pass 2, trailers texture composition. Test
  machine is now the Homatics `10.0.0.64:5555` (Formuler gone). Analyze 16, 1969 tests; native suite not rerun (nothing
  native changed in the vendored player). Notes: dev-notes/releases/1.0.67.md. Next build > 781.
- **Claude, 2026-11-13 - frame cost pass 2 (`claude/exit-prompt`, +768..+774, committed on the branch, not
  merged to main: another session had uncommitted l10n work there):** Settings (owner: "Settings fixed"),
  Multiview menus, then an audit of every TV screen (Home, TV show page, Media Hub folder, Networks, player bar,
  shared cards and rows), its leftovers (+774: warm-up rebuilds, Multiview `_active`, Hub Live TV `_cursor`).
  Rules (10)-(14) in §10. Owner's +772 bugs fixed in +773: Home profile strip stayed big after Down
  (`_focusCard` cleared `_inProfiles` without setState), Media Hub row eye toggled twice (the Homatics remote
  sends an OK repeat ~420 ms after a press when the release is late; Flutter's `select` -> ActivateIntent
  includes repeats, so `_RowEye` swallows them; `HubEye:` log), Who's watching slow (live blur). +774: an add-on
  GET is asked once more after a connection error (`ArchiveApiService._get`; Continue watching from Projectivy
  said "No playable stream" seconds after playing, `failed=ClientException`). Details: HANDOFF.md.
- **Claude, 2026-11-13 - Ask before exiting (`claude/exit-prompt`, test +767):** Discord request (older viewers
  left with one Back too many after the warm exit dropped "Exit VesperTV?"). Settings > Profiles & startup >
  Startup > Ask before exiting (Android, off by default): `AppExit.askFirst` makes `AppExit.back` show the old
  Exit / Stay dialog (Stay focused) at the TV home tabs, Sports Mode and Who's watching; Exit is still the
  warm exit. Next build > 767.
- **Claude, 2026-11-13 - Sports Trak: next 3 days + one top row (`claude/sports-days`, test +764):** owner
  photo of regular Sports Trak (Cards). Today shows rows for Tomorrow and the two days after it right under
  Later today (Final stays last), loaded after today's rows (`_loadUpcoming`, `gamesForDay` per day, cached
  like any day); channels matched one day at a time (each its own 36 h guide window; on the 30 s poll at
  most every 5 min). A game listed on two days (golf week, past midnight) shows on its first day only.
  Another day picked in the menu = that day only; Sports Mode unchanged. The day strip + tools rows became
  Sports Mode's one row (live count, Today ▾ day menu, Standings, My Teams, Networks) in Cards and Guide,
  phones too. The Cards body is a non-lazy column (Down into an unbuilt row did nothing). Frame cost items
  (8)/(9) in §10. **+765 phone Home** (owner photos): rows 12 px from the edge on phones (was 40); a phone
  on its side has no hero (like portrait) and its mini player sits in the profiles row while a channel plays,
  beside a round on/off button (`_PhoneMini`, the `homeMiniPlayer` switch Settings hides on phones). Phone =
  portrait, or not TV / computer and shortest side < 500 (a TV box is 540). +766: turning the phone to portrait
  on Home showed an empty page (`_phonePage` 2 has nothing for Home). Owner on +764: Sports Trak "feels great".
  Next build > 766.
- **Claude, 2026-11-13 - phone Home in the pill (main, +757, owner-tested on his phone, not released):** portrait
  phone only (`_compact`). Bottom pill = Home | TV | Movies | TV Shows | Media Hub | Sports Trak; the More slot
  became a floating round ☰ (`_phoneGear`, roll-down menu: Settings, Multiview, Update Content, Exit not on iOS).
  Home is the root's own tab there (`_openHome` -> `_onTabChanged('Home')`, `HomeScreen(embedded, phoneHeader)`:
  Home draws the title row with the profiles beside "Home"), **no hero** and no focused-card backdrop (wallpaper
  only). Open on Home starts as that root tab (`StartupRoutes.homeInRoot`, `portraitPhone`), not a page over it
  (it hid the pill). Tablets / landscape / TV unchanged. iOS branch: `TARGETED_DEVICE_FAMILY = "1,2"` (iPad tester
  saw the iPhone-only window). Next build > 757.
- **Claude, 2026-11-12 - release 1.0.66 (beta), +753 (latest):** owner said "Commit and /cutr". Android only;
  Windows stays 1.0.61, Linux 1.0.63 (+702). Since 1.0.65: Remote buttons (+738) with Fast forward / Rewind and
  "Buttons your box keeps" (RemoteKeyService, §10), Interface size Compact / Normal / Large + passed columns hide
  on TV, Polish, DVB/PGS picture subtitles (Automatic subtitles removed), Goals alert delay, Vesper AI
  epg_matching, fuller Transfer, TV home speed on weak boxes (+745/+746), Largest file skips season packs, Clock in
  full screen (Settings > Appearance > Language and clock), resume after a native live zap. Analyze 16, 1941
  tests. Notes: dev-notes/releases/1.0.66.md. Next build > 753.
- **Claude, 2026-11-11 - Remote buttons (main, uncommitted, test +735 on the Homatics only):** owner: assign VesperTV actions
  to spare remote buttons + remap the full-screen player's arrows. Settings > **Backup & devices** > Remote
  (owner: a remote is a device), TV boxes only: learn mode (press a button, pick a short press + a hold),
  Left/Right/Up/Down in the player (drawer / last channel / CH+ / CH- / bar / nothing; defaults unchanged),
  Reset. Per viewer, never transferred, kept by a backup. Keys are taken with
  `FocusManager.addEarlyKeyEventHandler` (a HardwareKeyboard handler can't stop the player also acting).
  20 actions reuse the TV home openers and Vesper AI's player tool. Analyze 16, 1901 tests. Owner tests 2026-11-12.
  `dev-notes/remote-buttons.md`. Next build > 735.
- **Claude, 2026-11-11 - release 1.0.65 (beta), +732 (latest):** owner said "check all branches, merge and /cutr".
  Android only; Windows stays 1.0.61, Linux 1.0.63 (+702). Merged into main: `claude/hub-collections` (Media Hub
  collections + the Settings revamp it stacks on: glass Settings rows, Media Hub sources list + Manage from phone (relay
  /hub, already deployed), Countries, row eye), `claude/video-fit` (picture modes), main's editor Move / Copy, EuroCup /
  BCL + ESPN backoff, Xtream bare host, phone league move bar, and another session's 4K badge thresholds (IMAX ratio).
  New Vesper AI tools `collections` and `hub_rows`; `movies` / `shows` catalog types read as movie / series
  (`ArchiveType.aliasOf`). Not merged: appstore/linux/macOS PR branches, debrid, tunneling, native-surface-prepare,
  network-cards. Analyze 16, 1886 tests. Notes: dev-notes/releases/1.0.65.md, dev-notes/hub-collections.md. Next build > 732.
- **Claude, 2026-11-11 - Interface size Compact / Normal / Large (main, uncommitted, not released):** owner: Large for older viewers with weaker eyesight. Replaces the Compact UI switch (Settings > Appearance > Look > Interface size, per profile, `vesper_ui_size`; the old `vesper_compact_ui` seeds it and stays in step). TV home only: wider columns, taller rows, bigger logos, text 1.2x (`_uiText`), Timeline rows 84. Not box-tested. `dev-notes/compact-ui.md`. Same day: on a TV box a passed column (tabs, then groups) now hides completely like the full-video guide (`_hidesPassedColumns`; touch/mouse keep the icon strip), and Sort groups moved from above Favourites into the top bar over the groups column (`_withGroupSort`, focus parented to `_col1Scope`, Up from Favourites / Down back by hand) so Favourites lines up with Home. Test APK +733 has only the sizes.
- **Claude, 2026-11-11 - playlist editor Move / Copy to group (main, uncommitted, not released):** owner: tick
  several channels in the editor and change their group; Move and Copy clearly different; destination = a custom
  (own) group or a group of any playlist. Editor Channels bar: Move to group… / Copy to group… / Reset group, applied on
  the TV at once. `UserGroups` gets `pmoves` + `copies` (`GroupRef`), `PlaylistManager._withPlaced` lists them, sync maps
  the ids; TV hold OK on a copy = Remove from group / Move Up / Down. Limits revisited the same day: provider groups
  that receive channels keep their own order (`porder`), Search/Multiview follow the destination's hidden state
  (`_flatPlaced`), kids profiles can use it but a placement never shows a group their allowlist hides. Not
  box-tested. `dev-notes/editor-group-move-copy.md`.
  Same day: the game menu's channel rows name the playlist when the sources span playlists (`sports_screen.dart`).
- **Claude, 2026-11-11 - EuroCup + Basketball Champions League, ESPN/TheSportsDB/IntroDB credits (main, uncommitted):**
  Discord request (Black1914). Two bank leagues right after EuroLeague (`basketball.eurocup` TheSportsDB 4547,
  `basketball.bcl` 4548; no tables, free-key 3 games/day goes through the round fetch; series phrases are the full
  names, never a bare "champions league" = football). Greek EuroCup spellings are a guess, unverified. TheSportsDB's
  free key 429s fast (Retry-After 80 s+): probe ids one request at a time. Owner also asked for explicit
  non-affiliation text: README Credits, site footer and the Settings credits footer (one new `tr()` string, FR/ES/IT/EL/DE)
  now say ESPN, TheSportsDB, IntroDB and the leagues/teams shown are not affiliated/endorsing. Legal context discussed:
  public unauthenticated endpoints, called from each device, cached; no 429/Retry-After backoff on the ESPN path yet.
- **Claude, 2026-11-10 - release 1.0.64 (beta), +710 (latest):** owner said "merge and commit the last branches then
  cutr". Android only; Windows stays 1.0.61, Linux 1.0.63 (+702). Everything merged to main since 1.0.63: record a show
  to come + series recording, Compact UI (both below), downloads + network folder (+699..+702), Home live card + wallpaper
  (+704, +706 mini player keys, +707 wallpaper behind Who's watching), player drawer "This game", phone player in the
  iPhone's look, QMJHL, event channels sharing one EPG id, hub title pages from a metadata add-on, Vesper audio/subtitle
  phrases, Back from Home fix. `claude/windows-parity-2` is merged but not shipped (no Windows build). Site/README
  "Next release" tags removed. Analyze 16, 1779 tests. Notes: dev-notes/releases/1.0.64.md. Next build > 710.
- **Claude, 2026-11-10 - Compact UI (released in 1.0.64):** Settings > Interface > Tabs > Compact UI (owner: some
  apps use a smaller UI). Per profile (`vesper_compact_ui` via `_vk`, no fallback to Main's value: a new profile
  starts off). TV home only: slim top bar, tabs 136 / groups 220 wide, tighter rows + smaller text, Timeline rows 40
  with one-line titles, channel column 136. Top-level `_compactUi` set each build. `dev-notes/compact-ui.md`.
- **Claude, 2026-11-10 - record a show to come + series recording (`claude/series-recording`, released in 1.0.64):**
  owner: no way to record an upcoming programme from Live TV, nor a series. Android only. Timeline hold OK on a
  future block = **Record this show** (focused, first) + **Record series…** (Every airing / Skip repeats = same guide
  description); also on a show on now (records it at once), the plain list, and the player's Channel schedule dialog.
  `SeriesRule` in recordings.json (channel id + `seriesTitleKey`), `RecordingService.addSeries/refreshSeries/stopSeries`,
  `EpgService.upcomingPrograms`; refresh 75 s after startup + after each guide update (new airings only while the
  app runs; scheduled ones fire closed). 8 days / 20 airings per series, conflicts skipped, cancelled airings remembered.
  Red dot on scheduled Timeline blocks, Recordings > Series cards. Not box-tested. `dev-notes/series-recording.md`.
- **Claude, 2026-11-10 - +707 player drawer "This game" + wallpaper behind Who's watching (main, pushed, not released):**
  Left in the full-screen live player (`PlayerSidePanel`, Android + Windows) gets a first tab **This game** when the
  playing channel shows one of the viewer's live / about-to-start games (`gameOnChannel` in sports_channel_matcher:
  exact channel > quality copy (`channelCopyKey`), then pick > evidence > live > score). Sources = Sports Trak's list
  (`SportsChannelLists.mergeAddedSources`, shared with `_rematch`), WATCHING tag, OK = switch + save as the game's pick.
  Panel stays 400 wide (owner: the stats pop-up opens to its right). Test APK +707 on the /dl/ link (owner testing).
  Home wallpaper page: switch "Also behind \"Who is watching?\"" (per viewer, `keyWallpaperOnProfiles`, not
  transferred); the startup selector crossfades to the highlighted viewer's wallpaper. Not built yet. Site + README
  refreshed the same day (Linux card, new screenshots, "Next release" tags: `dev-notes/branding-and-site.md`).
  Next build > 707.
- **Claude, 2026-11-10 - Home live channel look + Home wallpaper (test +704, merged to main, not released):** Discord
  idea (Kal-el23). Focused live card: logo large + LIVE, programme title, channel + times, guide description
  (`_LiveHero`); glow in the logo's colours (`services/logo_colors.dart`), theme colour for white/grey logos.
  **Settings > General > Home wallpaper** (per viewer, a file: never transferred; From phone = `PairingKind.wallpaper`,
  1920x1080 crop in pair.html) supersedes the glow (owner); art and game backdrops keep their own. Mini player got a
  2 px light frame + shadow. Owner-tested +703/+704 on the Formuler ("Very nice", "Sits nice"). Details:
  `dev-notes/home-look.md`. **+706 Home mini player keys** (owner, like the guide): OK on a live card = mini player,
  OK on the playing card = full screen, Play/Pause = off (plays the card only when nothing plays); resting on a card
  plays only with Preview on highlight on (`_scheduleMini`). No mini player / recording conflict = full screen.
  Next build > 706.
- **Claude, 2026-11-10 - +702 (main 75a905f, pushed, not released): copy from the network folder** (owner: box downloads
  overnight, tablet copies them before a trip). Finished network files get `.vespertv/<file>.json` details; Recordings >
  On the network folder lists the share; OK = Copy to this device (a download from `smb://`, no speed/connection
  limit) or Play from it; Settings > Network folder > Save only. Details: dev-notes/downloads.md. Not device-tested;
  APK `…/dl/767QiZBxaOhL/VesperTV-test-702.apk` (Formuler still unreachable). Next build > 702.
- **Claude, 2026-11-10 - test +701 (main fec820a, pushed, not released):** owner confirmed the downloads path: Tonight
  at 2:00 saved 72 Hours (4.46 GB MKV) to the SMB share, played and seeked from it. +701 adds: Recordings download
  card = the poster's own colours (was the Sports Trak sheen, a flat gold block) + network-folder size in the footer;
  tennis skips ESPN's summary (HTTP 400) and any 4xx summary isn't retried (stays null: goal alerts rely on it);
  landscape phone guide + Vesper keyboard inset ported from the iOS branch; built-in audio/subtitle voice phrases
  (`_tracks`, dev-notes/vesper-ai.md). Analyze 16, 1722 tests. Formuler didn't answer on 10.0.0.46: APK on
  `pair.vespertv.app/dl/767QiZBxaOhL/VesperTV-test-701.apk`. Next build > 701.
- **Claude, 2026-11-09 - merged on local main (3f49f15, pushed 2026-11-10, not released):** QMJHL league
  (31d26cc), guide fix below (f1f64f2), `claude/phone-safe-area` (Settings `SafeArea(top: false)`, Android 15 nav
  bar) and `claude/downloads` (entry below). Analyze 16, 1713 tests. Next build > 700.
- **Claude, 2026-11-09 - event channels sharing one EPG id (f1f64f2):** a provider gives `tsn4mel` to 61 event
  channels (TSN+ 05-45, ESPN+ 49, Disney+ Events 49…): every row showed that id's guide or the first name's game
  (name events are keyed by EPG id). `Channel.epgId` = own `rawId` when `epgKey` is set (id shared) and the
  provider name is an event channel's (`isEventChannelName`: `… @ date time zone` or a numbered idle slot);
  network copies (ESPN 4K/HD) keep sharing, overrides win. Idle slots (`TSN+ 07: NO EVENT`) without a guide get
  "No game at this time" across the row (`EpgService.idleEventIdsProvider`, cheap `mayBeIdleEventChannelName`
  pre-filter: ~350k names per pass). Event channels now count as "no guide" (editor, Auto-Pair), like unique ones.
  `test/event_channel_epg_test.dart`. Not box-tested.
- **Claude, 2026-11-09 - Downloads + network folder (`claude/downloads`, test +699, merged 3f49f15, not released):** owner
  asked for offline watching. Download button on IPTV/Media Hub movie pages and show pages (episode or season),
  sheet warns (provider connection, Wi-Fi, providers that forbid it) and suggests **Tonight at 2:00** (Left/Right
  change it). Native `Downloader.kt` (one at a time, Range resume, survives reboot via the recorder scheduler,
  speed limit Like watching/10/25/50/none, 5 Mbit/s while anything plays, waits while the player/Multiview/a
  recording uses the account's last connection). **Network folder** (SMB, `NetworkFolder.kt`, smbj 0.14.0) for
  recordings and downloads, played back through a 127.0.0.1 Range server. Not device-tested. Details and test
  checklist: `dev-notes/downloads.md`. Owner tested +699 ("works well"); +700 adds From phone to the
  network folder. Next build > 700.
- **Claude, 2026-11-09 - phone player in the iPhone player's look (main, unreleased, not pushed):** owner photos
  (iPhone touch player vs Android phone bar). `PlayerControls.touchLayout` (PlayerScreen passes `_touch`): no title,
  no transport in the bar; elapsed | seek | length, badges left + buttons right (portrait: buttons on their own line).
  `PlayerTouchTransport` = big round -10 / play-pause / +10 in the middle with the bars (live: play-pause). Touch top
  bar: fade instead of the black band, title + clock + compact EPG line, **Sources** for Media Hub (touch had no Right
  key). TV boxes unchanged (remote bar + options row). `test/player_touch_layout_test.dart`. iOS side lives on
  `claude/appstore-build` (`DesktopPlayerScreen` touch layout, PiP, background audio; dev-notes/ios.md there).
- **Claude, 2026-11-09 - release 1.0.63 (beta), +698 (latest):** owner said "/cutr". Android +698; Windows stays
  1.0.61 (the Home mini player's Windows path was never run). **Linux** `VesperTV-1.0.63-702-linux-x64.tar.gz` added
  2026-11-10 (owner asked; `claude/linux-build` 29347e8 = main 2a70e8e merged, CI build; README points at it). New version name because the updater compares tag vs
  versionName. Includes the +695 batch below (Home mini player, compact Settings, stream language ranking, MKV Atmos
  labels, Vesper AI media_hub tool) plus: Media Hub **largest file = largest with the viewer's language**, alone or among
  others (`ArchivePlaybackPreferences.languageTier` capped at 2) and it wins over Auto-play; Vesper AI `media_hub`
  sources always lists best + `best_rule`, `settings` gains 5 `media_hub_*` keys, `favorites` move / order, new
  `my_groups` tool (`vesper_ai/my_groups_tool.dart`: own live groups). Pushed to origin/main from
  `claude/hub-largest-language`; local `main` in the main checkout was left alone (another session had uncommitted
  Sports files there), so `git pull` it when that session is done. Analyze 16, 1675 tests; native suite not rerun
  (nothing native changed since +695). Notes: dev-notes/releases/1.0.63.md. Next build > 698.
- **Claude, 2026-11-09 - batch committed on main (+695, released in 1.0.63):** **Home mini player** (owner
  photo; approved on the Formuler +695): `home_screen.dart` `_MiniPlayer` at the hero's top right plays the live
  card the remote rests on (Preview-on-highlight rules: 0.8 s after an arrow key, History after 10 s, never over a
  recording's only connection); OK = full screen on the same stream (`PlayerGlideRoute.open`; Windows
  `DesktopMiniPlayer.take`); ⏯ on the playing card / Stop / hold OK > Stop mini player turns it off and it stays off
  until ⏯ plays a card (`_miniOff`, app run). Settings > Interface > Tabs > Mini player on Home (per viewer, on by
  default, not on phones); with it on Home no longer parks a live channel (`HomeScreen.showsMiniPlayer`). Home at a
  cold start now fills its history/favourite rows when they load (`PlaybackService.historyLoads`,
  `ensureLiveChannelsLoaded`). Windows path never run. Same commit: compact Settings on TV/computers
  (`CompactMenus`), profiles selector switch moved to Settings > Profiles, Media Hub stream language ranking
  (`stream_languages.dart`), TrueHD/E-AC-3 Atmos labels for MKVs (§9), audio pickers name the language, Vesper AI
  `media_hub` tool + audio/subtitle + next/previous episode, remote FF/RW 10-row jumps. Analyze 16, 1667 Flutter +
  245 native tests. Next build > 695.
- **gmtherien (fork contributor), 2026-11-04 - macOS desktop (PR, unreleased):** macOS reuses the Windows
  media_kit stack. `lib/utils/desktop_platform.dart`: `isDesktop` (Windows or macOS, dart:io) and
  `isDesktopTarget` (same, target platform) replace the "computer" `Platform.isWindows` /
  `TargetPlatform.windows` checks; identical on Windows and Android. Keep `Platform.isWindows` for
  drive letters, WebView2, sqflite FFI. Sandbox on; macOS-only backup Export / Restore from a file
  and Choose a folder. `AppUpdateService.pickAsset`: Windows never takes `-macos.zip`. **Never attach
  a Mac zip to a release** until Windows installs have pickAsset. CI `.github/workflows/macos-build.yml`
  = unsigned artifact. Not signed/notarized. Details: `dev-notes/macos-desktop.md`.
- **Claude, 2026-11-08 - release 1.0.61 (beta), +683 (latest):** owner said "/cutr". Android first; the same day the owner had **Windows** (zip built from 7599296: every media_kit player closes before the window, `AppExit.quit`; tag moved there) and the first **Linux** build (beta, `VesperTV-1.0.61-683-linux-x64.tar.gz` from `claude/linux-build` 2620c66, works on a Steam Deck in an Ubuntu 24.04 distrobox; Software video on by default there, `dev-notes/linux.md` on that branch) added to the release. Site/README Windows links now point at 1.0.61. New version name because the updater compares tag vs versionName. Everything merged to local `main` since 1.0.60: event channels + guide speed (+677), TV launcher rows for Projectivy / Android TV (`claude/tv-channels`), Codex 3-hour EPG refresh, Preview on highlight + Back leaves at once + warm-resume fix (`claude/focus-preview`), resume after Who's watching (+682, another session), Vesper AI `settings` tool (`claude/ai-settings`: ~50 settings, clear history, update guide; `dev-notes/vesper-ai.md`), README rewrite. Not in it: Windows, macOS, iOS/Linux branches. Analyze 16, 1604 tests; native player suite not rerun (only its tests changed). Notes: dev-notes/releases/1.0.61.md. Next build > 683.
- **Claude, 2026-11-08 - merged to local `main` for a Formuler test (+680, released in 1.0.61):** event-guide
  (entry below), `claude/tv-channels` (Settings > Interface > TV home screen: Watch Next + a "Favourite channels" app
  channel through TvProvider for Projectivy / Android TV; `services/launcher_channels.dart`, `LauncherChannels.kt`,
  `dev-notes/launcher-channels.md`), Codex `codex/epg-3h` (3-hour EPG refresh) and `claude/focus-preview`:
  **Preview on highlight** (Settings > Interface > Guide, opt-in per viewer, TV + computer): the live list / Timeline
  channel plays after 0.8 s with no key, only when a nav key caused the highlight (`_noteKey` HardwareKeyboard handler
  in `tv_home_screen`); History after 10 s (`PlaybackService.play(recordHistory: false)`); never over a recording's
  only connection. **Back at the root leaves at once on Android** (TV home tabs, Sports Mode, Who's watching;
  `AppExit.back`, warm exit; a computer still asks; tests: `test/warm_exit_helper.dart`). **Warm-return resume:**
  `_episodeNotificationOpened` was never reset, so after one notification tap no warm return resumed until a cold
  start; now reset in `AppExit.beforeWarm`, and Send log says `Resume: skipped (why)`. Not box-tested. Next build > 680.
- **Claude, 2026-11-08 - release 1.0.62 (beta), +689 (latest):** owner said "cut it". Android only; Windows/Linux
  stay 1.0.61. Wide cards (Settings > Interface > Tabs: 16:9 backdrop cards in TV home rows + Expand catalog,
  `WideArtQueue`), Vesper AI game_channel / groups channels / sports quality + on_at_game_time, profiles + parental
  tools (PIN only on the TV pad), "No game at this time" around name-only events. Notes: dev-notes/releases/1.0.62.md.
  AI apps cache the tool list: reconnect the connector after new tools. Next build > 689.
- **Claude, 2026-11-07 - event channels + guide speed (released in 1.0.61, +677; test APK +677 had 1-2 only):**
  (1) TV header "Updating..." stuck after a background update: `PlaylistSession.isLoading` is now derived (list load
  or on-screen row loads). (2) **Guide from channel names**: `services/channel_name_events.dart` reads
  `NBA 01: Nuggets vs. Pacers @ 7 Nov 04:58 PM ET` (US/UK/EU DST, GMT+-N; no zone or date = skipped, 96 % of 3,666
  real names read), `PlaylistManager.channelNameEventsByEpgId` -> `EpgService.nameEventsProvider`; 3 h block merged
  only where the provider has nothing real (fillers like Signing Off cut around it); `hasPrograms` stays the
  provider's guide. (3) Event channels are renamed daily but the saved Xtream live list only changed with a full
  update (users saw yesterday's games): `refreshLiveList` when the list has event channels and is > 1 h old, after
  startup + every 10 min in the foreground, one playlist at a time (`LiveRefresh:` log). (4) EPG DB WAL +
  synchronous NORMAL (a 255k-programme refresh took 3.5 min on a Google TV Streamer, LOG-QSG4PB) and a failed
  refresh retries after 15/30/60/120 min (standby mid-refresh hit the 10-min limit, LOG-RJQ6N6). (5) Match
  resolution never picks below 1080p (onn 4K Pro at 720p scaled UI and video differently). Not box-tested.
  Next build > 677.
- **Claude, 2026-11-07 - release 1.0.60 (beta), +676 (latest):** owner said "/cutr". Android only; Windows stays 1.0.45. New version name because the updater compares tag vs versionName (a re-uploaded 1.0.59 never reaches 1.0.59 installs). Watch list by hand (button on IPTV + Media Hub pages, Movies/TV Shows row, Media Hub page with Movies + TV Shows rows, AI adds Media Hub titles), player Buffer button, Back on Updating Content opens the app (+ opt-in Update in the background), Sports Trak Guide layout / card size / source pick fix, Favourites sort (Codex), macOS PRs from gmtherien (not released; CI builds zip + DMG). Notes: dev-notes/releases/1.0.60.md. Next build > 676.
- **Claude, 2026-11-06 - release 1.0.59 (beta), +669:** owner said "commit push everything and cut a
  release". Android only; Windows stays 1.0.45 (windows-parity is merged in main but its UI is untested and no zip
  was built). Vesper AI, player-bar pill, Codex EPG logos, big M3U, startup responsiveness, goal overturned.
  Relay (Vesper AI link, OAuth auto-approve) deployed on the VPS. Notes: dev-notes/releases/1.0.59.md. Next build > 669.
- **Claude, 2026-11-06 - Vesper AI on `claude/vesper-ai` (+660, not merged/released, relay part not
  deployed):** voice/typed/phone commands (built-in, free) + bring-your-own AI key (Claude / OpenAI-compatible /
  Gemini) + AI apps over MCP through the relay (`tools/pair_relay/ai_link.py`). One tool layer
  (`lib/services/vesper_ai/vesper_tools.dart`). Remote voice key off by default. Design, limits, deploy steps:
  `dev-notes/vesper-ai.md`.
- **Claude, 2026-11-05 - release 1.0.58 (beta), +632 (latest):** the 1.0.57 release renamed quietly (owner: no
  announcement) so 1.0.57 installs are offered the fixes: transparency slider no longer traps the remote, guide layout
  per profile. The updater compares tag vs versionName only: replacing an APK under the same tag never reaches users
  already on that version. Notes: dev-notes/releases/1.0.58.md. Next build > 632.
- **Claude, 2026-11-05 - release 1.0.57 (beta), +630:** owner said "cut it". Android only; Windows
  stays 1.0.45. TV player flow (OK = bar + info card, Down = options row, Up/Down = channel with nothing on screen,
  live timeline into catch-up, no TV top bar), Audio sync +/-5 s (vendored `AudioDelay`), Notify me with the app closed
  (WorkManager; `android/app/proguard-rules.pro` keeps its Room DB - +621 crashed without it), Sports phone notifications
  (Codex, alarms + specialUse foreground service), Media Hub Live TV (`isLiveTv`, `hublive_` channels), per-profile
  Media Hub Enabled/Show under Other, cloud sync, playlist editor, ATMOS badge, sports channel fix. Analyze 16, 1372
  tests. Notes: dev-notes/releases/1.0.57.md. Next build > 630.
- **Claude, 2026-11-03 - release 1.0.56 (beta), +606 (latest):** owner said "cut the release". Android only; Windows
  stays 1.0.45. Big-playlist work from a 13-playlist / ~350k-channel user (Samsung + Onn 4K Pro logs): cached
  `PlaylistManager.visibleChannels`/`catchupLiveChannels` (cleared in notifyListeners), catalog index
  (playlist_id, category_name), single catalog DB open, cached catch-up days, 2-min pause for a server that doesn't
  answer / refuses (lifted when it answers), SlowMain/SlowFrame diagnostics. Not a 100% fix for that user: one-time
  ~17 s freeze when 13 live lists finish loading + 7 s rowCounts diagnostic remain (HANDOFF). Analyze 16, 1158 tests;
  native unchanged since 1.0.55. Notes: dev-notes/releases/1.0.56.md.
- **Claude, 2026-11-03 - release 1.0.55 (beta), +599:** owner said "cut it". Android only; Windows stays 1.0.45
  (Windows parity work is committed in cd6654c but NOT shipped: no Windows build/zip; do it when the owner asks).
  Multiview rework + Sports Trak league rail + Play in Multiview, Live now group, missing episodes (Up Next on one with no
  stream shows "No playable stream for this title.", never skips), live read timeout 30 s + Gradual buffer + HLS format,
  big-playlist diagnostics, catalog warm-up stops after a dead server (retry once), donations paused until GitHub Sponsors
  (docs/support.html). Analyze 16, 1153 Flutter tests pass; native Java tests NOT run (no JDK 21 on this PC).
  Notes: dev-notes/releases/1.0.55.md.
- **Claude, 2026-11-01 - hot fix release 1.0.53 (beta), +556:** Android only, Windows stays 1.0.45. VOD
  recovery resumes at the position (was the live path: seekToDefaultPosition = 0; a stream cut mid-episode restarted it):
  `ExoPlayerEventListener` onDemand (from setOnDemandBuffering), `markResumePoint`, `cutShort` (early ENDED = reconnect at
  position), HTTP 416 = real end. Google TV keyboard: an arrow reaching a gated field while typing ends typing (Gboard reports
  no inset; not Fire OS). No device test before release (owner). Notes: dev-notes/releases/1.0.53.md.
- **Claude, 2026-11-01 - release 1.0.52 (beta), +555:** owner tested +554 and said "cut it". Android only;
  Windows stays 1.0.45 (owner: bring Windows up to the Android version later). Media Hub redesign (title-logo hero,
  wide focused card, glass left rail with Search pull-out that folds to icons), rugby/cricket/PDC darts leagues, team
  ranks, Watch game button, league goal alerts + scorer, fight matching, Up Next setting, Google TV keyboard fix,
  clock-change day fix (`SportsService._aroundDay`, calendar days not +/-24 h). Notes: dev-notes/releases/1.0.52.md.
- **Claude, 2026-10-31 - release 1.0.51 (beta), +541:** owner tested +540 on the Formuler and asked for the
  release and announcement. Android only; Windows stays 1.0.45. German (lib/l10n/de.dart, machine-translated), expanded
  catalog spotlight design + opt-in "Open groups as expanded catalog", Interface > Guide page (+ Compact guide, custom
  EPG URL in EPG > General), transparent popups (+ test popup), Support and Discord entries, Fast startup now ON by
  default, resume pill off by default, Sports Mode Right/OK key changes. Notes: dev-notes/releases/1.0.51.md.
- **cdx, 2026-10-30 - release 1.0.50 (beta), +534:** owner requested push and a new
  release after +533 acceptance. Android only; Windows stays at1.0.45 with its
  existing website links. Includes Plex/server streams from tracker lists,
  IPTV cast portraits, title-page row order, Android skip intro/credits and
  phone touch lock, updater storage/download guards, Sports preferences/odds,
  My Teams preferred channel and compact league header/quality setting move.
  Analyze16 baseline,1090 Flutter and15 guide tests pass;87 guide entries
  verified. Signed package/version checked. No queued Home mini player or
  Plex Live TV work added. Notes: dev-notes/releases/1.0.50.md; final push,
  publication and download verification state: root HANDOFF.md.
- **Claude, 2026-10-30 — test builds +532/+533 on main (owner-tested, all OK; Codex releases next):**
  - **Skip intro / credits (Android):** IntroDB (`api.introdb.app/segments?imdb_id&season&episode`,
    keyless, Nuvio's source) via `services/skip_segments.dart`; ids from `WatchTracker.itemFor`
    (Media Hub IMDb; IPTV TMDB -> IMDb with the user's key). Many providers send **no** series ids
    (LOG-UPRJ8M): `SeriesDetailScreen._syncTrackers` then uses the single exact title/year TMDB match
    (`ArchiveDiscoveryService.tmdbIdFor`, shared with the cast photos). `widgets/skip_segment_button.dart`:
    white pill, auto-hides after 10 s, back with the bar; OK skips while no bar button has focus, Up
    from the bottom bar focuses the pill (`_skipFocus`, ▲ hint), credits + queued episode = Next
    episode. Settings > Playback > Skip intro (on by default; owner never answered on default-off).
    Send log: `SeriesIds:` / `SkipIntro:`. Windows not done. Episodes only.
  - **Betting odds** (Settings > Sports Trak > Betting odds, off, per viewer): ESPN scoreboard
    `competitions[0].odds` -> `SportsOdds` (`sportsOddsOf`), game card line, matchup middle slot when
    no injury, `_OddsTable` in the stats pop-up. Display only: never bet links / in-app betting
    (sportsbooks have no third-party bet API; licensing risk). Sports Mode setting moved to Sports Trak.
  - `cleanDisplayTitle` drops "4K: " / "4KDV: " colon prefixes (only quality tags before the colon), so
    IPTV 4K categories get cast. Merged Codex phone touch lock + Plex streams for tracker/list titles.
  - Parked ideas: `dev-notes/plex-live-tv.md`; Home live mini player (HANDOFF.md).
- **cdx, 2026-10-30 — IPTV cast portraits** (`codex/iptv-cast-portraits`):
  IPTV movie/show pages reuse Media Hub portraits/actor credits with a saved
  TMDB key. Cast jumps to the row; selected credits open matching IPTV details.
  Positive provider TMDB id or unique exact title/year lookup; no key retains
  provider-name bubbles. Analyze16/1046Flutter and15Node pass; guide84 verified.
  See dev-notes/iptv-cast-portraits.md. No package/upload; hosted APK530 predates
  this and updater storage guard. Actual TMDB/provider/device QA pending.
- **cdx, 2026-10-30 — updater storage/download guards**
  (`codex/updater-storage-check`, stacked on hosted test530): Android StatFs
  cache free-space check requires3x GitHub APK size before HTTP. Plain localized
  shortfall errors; invalid/partial/oversized downloads removed before Install.
  Old update APK deleted at next cold launch, guarded against activity recreation.
  See dev-notes/app-updater-storage.md. Analyze16/1025Flutter pass and Kotlin
  debug compilation succeeds. Hosted APK530 predates this change; no version
  bump/installable APK/install/upload. Cold-launch/low-space device QA pending.
- **cdx, 2026-10-30 — signed test APK1.0.49+530** (`codex/test-apk-530`):
  includes Plex, title-page row order, My Teams preferred channel, country
  preference, preferred playlist and hide-empty-leagues. Analyze16/1005Flutter
  pass; package/version and release certificate verified. Owner approved VPS
  upload; test APK is live on pair.vespertv.app/dl/ under its versioned filename.
  Public HTTP200/full-download SHA256 verified. No device installation, server
  configuration/service change, public release or push. Next newly built APK
  must exceed530. Exact download URL/hash and state: root HANDOFF.md.
- **cdx, 2026-10-30 — Hide empty Sports leagues**
  (`codex/hide-empty-sports-leagues`, stacked on preferred playlist): new
  off-by-default, per-viewer Sports Trak setting follows the selected day.
  Navigation hides confirmed empty leagues; unavailable schedules remain.
  Saved membership/order/favourite and Edit leagues are preserved; quiet
  selected league falls back to All. See dev-notes/sports-league-visibility.md.
  Analyze16/1005Flutter and15Node tests pass; guide83 verified. APK529 predates
  this and preferred playlist. Formuler install still on hold; no build.
- **cdx, 2026-10-30 — Sports preferred playlist**
  (`codex/sports-preferred-playlist`, stacked on test APK529 sources): new
  per-viewer Settings > Sports Trak > Preferred playlist. Comparable matches
  rank playlist before country/quality; saved picks, added sources and
  game evidence retain precedence. Both capped fallback paths prioritize
  eligible preferred-playlist copies. See sports-country-preferences.md.
  Analyze16/977Flutter and15Node tests pass. APK529 predates this change;
  Formuler installation still on hold. No build/version bump/publication.
- **cdx, 2026-10-29 — local test APK1.0.49+529** (`codex/test-apk-529`):
  all four completed changes (Plex, title-page order, My Teams preferred channel,
  Sports country preferences) built in release mode. Analyze16/965Flutter pass;
  release certificate and package/version verified. Owner explicitly asked to
  wait before Formuler installation: **not installed; wait for owner instruction**.
  Artifact/hash in root HANDOFF.md. No push/release; next new build >529.
- **cdx, 2026-10-29 — Sports country preferences**
  (`codex/sports-country-preferences`, stacked on prior three features): new
  Settings > Sports Trak > Preferred channel countries, per viewer. Final
  ranking only; explicit picks and game evidence precede generic suggestions,
  other countries remain fallbacks, unset preserves previous ranking. See
  `dev-notes/sports-country-preferences.md`; no package or publication.
  Analyze16,965Flutter and15Node tests pass; physical-box/provider QA pending.
- **cdx, 2026-10-29 — My Teams preferred channel**
  (`codex/my-teams-preferred-channel`, stacked on title-page/Plex): hold team >
  Set preferred channel works without a current game; visible live channels,
  search/groups, Automatic reset, per-viewer storage. Existing game overrides win.
  Remote guide/help index updated locally; no bot/VPS deployment.
  Analyze16,951Flutter and15Node tests pass. No build/install; box QA pending.
- **cdx, 2026-10-29 — title-page row order** (`codex/title-page-row-order`,
  stacked on Plex): Customize title page beside Explore more saves per-viewer
  collection/related/cast order; actors can be first. Shared Hub movie/series
  panel, explicit remote navigation, FR/ES/IT/EL. See media-hub-experience.md.
- **cdx, 2026-10-29 — Plex connector** (`codex/plex-media-server`): shared
  Jellyfin/Emby/Plex connector adds Plex phone/QR sign-in and owned/shared server
  selection. Libraries/search/metadata/episodes/direct versions/subtitles use the
  existing Hub and Android/Windows playback paths. No transcoding or multipart
  stitching. Analyze16 and945Flutter tests pass; real Plex sign-in/playback pending.
  See `dev-notes/plex-media-server.md`; no package/publication.
- **Claude, 2026-10-29 — Android hotfix release 1.0.49+528 (latest):** global search
  speed (Media Hub replies throttled 350 ms + rows capped at 100, cached `TitleSearch.fold`
  with ASCII fast path, memoized local matches, stable row keys/nodes, indexed
  `ArchiveService.isFavorite` — it decoded the whole favourites JSON per poster per build);
  **From phone** for TMDB key + Custom posters (`screens/settings/phone_link_screen.dart`,
  `PairingKind.apiKey`/`poster`, Wi-Fi only); Sports Mode: Back from full screen opened from
  the Live TV guide refocuses the guide (`_refocusAfterFeed` checks `_liveOpen`; Shield report).
  Owner-tested +525/+527. APK only, Windows stays 1.0.45. Next build > 528.
- **Claude, 2026-10-29 — Android hotfix release 1.0.48+524:** discovery rows scroll
  steadily (`archive_discovery_panel.dart`: minimal row jumpTo; page reveals the row's keyed
  Column, NOT a card — ensureVisible measures against the nearest viewport; Explore more minimal
  scroll; D-pad test asserts focus on screen + Up never scrolls down). New Settings > Media Hub >
  **Custom posters** (`ArchivePosters`, `vesper_archive_poster_pattern`, device-only):
  `{imdb_id}`/`{tmdb_id}`/`{type}` pattern; `ArchiveMeta.posterUrl` is now a getter over
  `originalPosterUrl` (what toJson saves). APK only, Windows stays 1.0.45. Next build > 524.
- **Claude, 2026-10-29 — Android release 1.0.47+520:** Codex's Media Hub experience
  (all 6 Nuvio-plan priorities, dev-notes/media-hub-experience.md + Claude follow-ups: Windows
  headers/subtitles, 41 translations, movie page scroll-to-top), live player Right = last channel,
  TV boxes ignore audio-focus loss (`streamController` mixWithOthers on TV), main player
  reconnects a live stream the server closed (`PlatformViewExoPlayerEventListener
  .reconnectWhenLiveEnds`; Xiaomi MIBOX4 freeze, LOG-RY6KT6/FF6ZV5: provider drops every ~60 s,
  now a hiccup), cache-folder recreate. APK only; Windows stays 1.0.45 (same exception as 1.0.46).
  Debrid torrent resolution parked on `claude/debrid-resolve` (owner: not doing it).
  Notes: dev-notes/releases/1.0.47.md. Next build must be > 520.
- **Codex, 2026-10-29 — Android release1.0.46+514:** includes local main through
  0f296e5 (owner-tested +513), all league/preview/stats fixes and Multiview Swap.
  Remote tips and79-entry help index now cover Guide/EPG, the Sports Mode Live TV
  panel, Back chain, big/small player flow, Swap mode and profile-root Back.
  Analyze16 baseline,915Flutter tests and15Node guide tests pass. Owner deferred
  Windows build/testing: keep release1.0.45 and pin website Windows links there;
  release1.0.46 has only an APK, so Windows' updater offers no new zip. See
  dev-notes/releases/1.0.46.md and root HANDOFF.md for publication status.
- **Claude, 2026-10-29 — merged to local `main` for release, test +503 (Formuler):**
  - **Multiview 1 + 3 Swap mode** (Android): hold OK > Swap mode or the header button;
    arrows rotate the playing screens through the big one (controllers move, nothing
    reconnects), sound only from the big screen, blinking SWAP pill in the black band
    under it + gold flash per swap; OK/Back ends. Hold menu = taller scrollable sheet.
  - **Sports Mode player flow** (owner-worded): first game = big player beside the feed;
    Down to the cards = small player; OK on a card there plays in the small player
    (`_setPreview` keeps `_modeBrowsing`); Up from the first row = big player again
    (`_backToFeed` before the See all chip step).
  - **Back with Launch with profiles selector on** (`services/profile_gate.dart`): Back
    at the TV / Sports Mode root stops playback and returns to Who's watching
    (`main.dart _returnToProfiles`); Back there = Exit prompt (Stay focused). Off = unchanged.
  - Includes Codex's `codex/sports-league-fixes` (1e0dd53, tests 500/501). Analyze 16,
    906 tests pass. Owner approved +503 and asked Codex to release/announce.
  - **Remote Guide/EPG key** (`services/guide_key.dart`, +504..+508): opens the live guide
    from anywhere (TV home: pop to it, TV tab, playing channel). Formuler EPG = Linux
    KEY_PROGRAM (scan 362) mapped by its locked keylayout to Android keycode 228 (found
    with an on-screen key probe; its logcat is empty) — `GuideKey.isGuide` accepts
    KEYCODE_GUIDE, scan 362 and keycode 228. Sports Mode root: the in-page Live TV panel.
  - **Sports Mode Live TV panel** (+510..+513): OK on a channel plays it in the Sports
    Mode player itself (channel-only preview: feed layout's big video; no games = shared
    `_HeroVideo` alone), OK again = full screen on the same session; Right on a group (no
    guide open) = into the page; Left from the page = back to the open panel. Sports Mode
    Back: page -> rail (player alive) -> rail Back stops it -> Back quits. Regular Sports
    Trak (mode off) unchanged. Owner tested through +513; 915 tests, analyze 16.
- **cdx, 2026-10-29 — Sports Mode league navigation** (`codex/sports-league-fixes`,
  unreleased): vertical sidebar move uses Up/Down; horizontal rows use Left/Right.
  Rail visibility and Back state survive focused-league reparenting across the
  fifth slot. All is a visible one-press dropdown of every enabled league, with
  All leagues first; normal Sports Trak tap/hold behavior retained. No enable
  cap reproduced or settings rewritten. Investigation + implementation notes:
  `dev-notes/sports-league-investigation.md`; device acceptance pending.
- **cdx, 2026-10-28 — release preparation 1.0.45 (beta), +496:** owner asked
  to follow the merge/release handoff. Real branches claude/sports-mode-rail
  (863da01, Menu/Live TV/provider-failure) and codex/startup-profile-selector
  (bbb9733, owner-approved +494) merged; test494 snapshot stashed, excluded
  experiments unchanged. Matching Android/Windows release packages; guide and
  help index updated. Exact validation/publication state: root HANDOFF.md;
  user-facing notes: dev-notes/release-1.0.45.md. Analyze16, all872 Flutter
  tests,15 guide tests and6 deployment-script tests pass.

- **Claude, 2026-10-28 — Sports Mode Live TV panel, test +495** (`claude/sports-mode-rail`,
  committed with the +493 Sports Menu/provider-failure work): rail Live TV opens groups + a
  see-through guide inside Sports Mode; OK = full screen, Back returns to the guide, Back x3
  closes. "Open full Live TV" row = TV home. Installed on the Formuler (version 495 verified);
  owner approved, asked Codex to merge and release. Analyze 16, 860 tests pass.
  Details: `dev-notes/sports-mode.md` (Live TV panel). Next build must be > 495.
- **cdx, 2026-10-28 — startup profile selector** (`codex/startup-profile-selector`):
  Settings > General > Startup > Launch with profiles selector (off by default,
  device-only). After the existing splash, a bounded frosted panel lists all
  viewers with photos and explicit remote arrows. Existing switchTo/PIN gate
  applies before the short selection animation; only then are startup routes
  and automatic playback created for the chosen viewer. No Home flash or
  previous-viewer playback. See `dev-notes/startup-profile-selector.md`;
  owner tested +494 on Formuler and approved; included in release +496.

- **cdx, 2026-10-28 — release preparation 1.0.44 (beta), +492**
  (`codex/release-1-0-44`): owner requested publication and Discord announcement
  after accepted +491. Matching Android/Windows packages, Sports Mode explicitly
  labelled a beta feature in release notes and remote guide. Includes every main
  change since public +472; excluded branches unchanged. Analyze baseline16,
  all852 Flutter tests and15 guide tests pass; both signed Android package and
  full Windows ZIP built/version-checked (492). Exact artifacts/publication in
  HANDOFF.md; notes in dev-notes/release-1.0.44.md.

- **2026-10-28 — merged to local `main` (not pushed), ready for Codex to release: +491.**
  Contains +484 programme reminders/recording, +485 compact live info, +486 Red/Blue
  palettes, +487 Codex **Sports Mode** (opt-in sports-first home, per viewer) and Claude's
  +488..+491 Sports Mode layout: TV rail hidden until Left (`SportsModeShell.collapse`,
  `Offstage` keeps nodes focusable), day strip -> `day:menu` roll-down chip, and while a
  game plays a **feed** of the day's games beside a big video (`_buildFeed`, one focus node;
  OK watch, Right full screen, hold OK stats, Down past end = card rows under a small hero,
  Up back). Owner-tested on the Formuler +491 ("we have a winner"); Windows not rebuilt, no
  widget test for the feed (needs a matched playing channel). Details:
  `dev-notes/sports-mode.md`. Next build must be > 491. Excluded branches unchanged
  (native-surface-prepare, network-cards, tunneling-test).
- **cdx, 2026-10-28 — Sports Mode** (`codex/sports-mode`): opt-in per-viewer
  sports home, five ordered leagues in the left rail and remaining leagues/All/
  Edit leagues in a floating bar. Shared SportsScreen engine, day/tools and
  My Teams/live/upcoming/final rows; explicit rail/control/row focus and scroll.
  Toggle in Sports Trak and Interface settings. Single root route on startup,
  preview stays fixed on TV, Live TV Back returns to sports. Test +487 installed
  on Formuler (version/hash verified); analyze baseline 16, all851 tests and15
  guide tests pass. Physical acceptance pending; exact details in HANDOFF.md.
  See dev-notes/sports-mode.md.

- **cdx, 2026-10-28 — Red / Blue palettes** (`codex/red-blue-palettes`):
  standalone vivid vermilion Red; Habs replaced by vivid royal Blue. Existing
  `habs` / `green_orange` preferences resolve to Blue without rewriting storage.
  Localised EN/FR/ES/IT/EL labels; same Aqua-style accent treatment and Refined
  finish behavior. Test +486 installed on Formuler (version/hash verified);
  analyze baseline 16 and all 832 tests pass. Owner palette acceptance pending;
  exact checks/artifact details in HANDOFF.md.

- **cdx, 2026-10-28 — compact live info** (`codex/compact-live-info`):
  Channel schedule is inside the live/catch-up info card header. Narrower card,
  smaller logo/padding, one-line description, lower placement; same Up/OK/Down/Back
  handlers/node. Narrow/large-text screens keep the action inside on its own row.
  Test +485 includes +484 reminders/recording; analyze baseline 16 and 831 tests
  pass. Signed APK installed on Formuler (version/hash verified); owner acceptance
  pending. Exact checks/artifact details in HANDOFF.md.

- **cdx, 2026-10-28 — programme schedule actions** (`codex/programme-reminders-recording`):
  upcoming Channel schedule shows Remind me / Record, with cancellation and stable
  remote focus. Viewer/device-local reminders notify5min before and at start while
  open; exact EPG-window recordings use the existing Android alarm/boot scheduler
  and Recordings tab. Storage/overlap checks and guarded same-channel tap handoff.
  Production-signed+484 (all +483 features) installed over+482 on Formuler,
  version/hash verified; analyze16,825Flutter/15help tests pass. Device acceptance
  pending; exact artifact state in HANDOFF.md.
  See `dev-notes/programme-schedule-actions.md`. No publication/native-player edits.

- **Claude, 2026-10-27 (main, unbuilt): Team Schedule + Media Hub fixes.** Hold OK on a team in
  Standings / My Teams = menu Schedule / Follow-Unfollow (`showSportsTeamMenu`). Schedule =
  `screens/sports_schedule_screen.dart`, month calendar (one focus node, own arrows, CH+/CH- month),
  data `SportsService.teamSeason`: soccer reads ESPN `soccer/all/teams/{id}/schedule` (+`fixture=true`)
  so cups come along; `_eventLeague` gives each event its competition (bank entry, else built from the
  event's `league.slug`/`alternateId` logo). My Teams unchanged (league path). Media Hub: the Refresh
  button re-reads every add-on manifest (`refresh(manifests: true)`; a stream-only AIOStreams that gained
  TMDB catalogs never upgraded); own-catalog `tmdb:` titles retry with the details' `imdb_id` and ask
  stream-only add-ons too (`_imdbVideoId`); shared Cinemeta search rows/hero chip name every add-on.
- **cdx 2026-10-27 — broader title search:** `codex/broader-title-search`
  shares Unicode/accent/separator matching across global M3U/live, Xtream's full
  SQLite cache (schema9, bounded backfill) and Media Hub. Hub preserves provider
  aliases, merges bounded spelling queries and supports search-only catalogs;
  old saved manifests upgrade without re-adding. Production-signed test+477 is
  installed on Formuler (version/hash verified); analyze16,774Flutter tests pass.
  Device search acceptance pending. See `dev-notes/broader-title-search.md`.

- **cdx 2026-10-27 — post-seek stutter candidate:** `codex/vod-seek-buffering`
  adds explicit shared IPTV/Media Hub VOD buffering reserves and bounded native
  diagnostics after comparing LOG-EW8Q8X with recovered LOG-QHP444. No decoder,
  audio-track selection or live timing changes. Production-signed test +476 is
  installed on Formuler (version/hash verified); actual seek improvement pending
  owner testing. Analyze16,760Flutter/87targeted native tests passed.
  See `dev-notes/vod-seek-buffering.md` and HANDOFF.md.

- **cdx 2026-10-27 — Media Hub source cards:** `codex/mediahub-source-grid`
  redesigns the shared Settings/Hub Sources page with add/connectors at the top,
  playback-source and catalog/list grids, role labels and per-card controls.
  Explicit responsive D-pad rows, stable toggle/dialog focus and immediate scroll;
  no player/storage changes. +473 release diagnostic-key failure was fixed in
  +474 (see section10); owner confirmed improved navigation, requested smaller
  cards. Production-signed +475 is installed on Formuler: roughly one-third card
  area,3 columns at960px/4 at1280px, same direct controls/dark glass. Analyze16,
  755 tests; owner accepted compact size on Formuler (2026-10-27). See `dev-notes/mediahub-source-grid.md`
  and root HANDOFF.md. No publication.

- **cdx 2026-10-27 — release 1.0.43 (beta), +472:** owner requested release and
  Discord announcement after Claude merged all branches. Timeline is the fresh-install
  guide default; saved choices remain. Includes +464–471 cast/source-size/guide fixes,
  Android 1+3 Multiview, per-match score alerts and configurable reminder timing.
  APK + Windows built; analyze16,740Flutter/15Node/6deployment tests pass.
  Publication/download/announcement results: root HANDOFF.md.

- **cdx 2026-10-27 — match score alerts:** `codex/match-score-alerts` adds the game
  hold-menu Set/Remove goals alert for this match, using the existing top-left popup.
  Both teams, independent of My Teams opt-in; per-viewer/device persistence, Hide
  scores respected, duplicates suppressed. Existing cached polling/baselines reused.
- **cdx 2026-10-27 — reminder timing:** `codex/reminder-timing` adds a right-side
  game reminder picker (15min/1h/1day/1week + kickoff, or kickoff only). Existing
  reminders migrate to15min; per-game timing survives rescheduling and can be edited.
  Passed choices disabled, stale notices discarded; team defaults remain15min.
  See dev-notes/sports-tab.md and root HANDOFF.md for verification/integration state.

- **cdx, 2026-10-27: Playing source marker** (`codex/current-source-tag`): shared
  Media Hub source drawer uses a persistent gold Current stream tag and thin outline
  independent of cursor focus. Matches refreshed links by unique same-provider file
  identity; ambiguous/missing matches retain the known playing entry. No probes,
  saved-choice changes, new strings or playback restart on selecting Current.
- **cdx, 2026-10-27: IPTV file size** (`codex/iptv-file-size`): Data pool shows
  file totals from existing progressive-player HTTP headers, with Media Hub metadata
  fallback; never a manifest/chunk size or downloaded-byte estimate. Owner authorised
  the stats-only native exception; no additional requests or decoder/surface changes.
  See `dev-notes/iptv-file-size.md` and root HANDOFF.md for checks.

- **Codex 2026-10-27 — catch-up help:** `codex/catchup-help` adds Android catch-up
  controls and provider limits to the remote guide, site FAQ/features and README.
  Bot index has 66 entries; plain catchup/catch-up/catch up questions are supported.
  Guide Back/Now is distinguished from full-screen LIVE/Fast-forward. Deploy status:
  root HANDOFF.md. No app/player changes; Windows catch-up remains pending.
- **Released 1.0.42 (beta), +463, 2026-10-27** (previous release; tag on `1651df1`, Discord announced).
  Includes catch-up (Android), Refined finish + translucent columns, Aqua, reminders on all game
  cards, decoder HDR reporting and audio track labels. The notes ask users to run Update Content +
  Update EPG Now once. Next build must be > 463.
- **cdx, 2026-10-27: Aqua palette** (`codex/aqua-theme`, from committed test459):
  cyan/teal vivid pair in the existing palette registry, localised label in all
  four dictionaries. Existing picker/profile persistence/refined/translucent paths
  unchanged. Added Aqua to the existing finish geometry/focus test matrix.

- **Claude, 2026-10-27: Catch-up (Android) done, owner-tested (+461 Formuler, +462 Fire Stick
  with Codex's Aqua)** on `claude/catchup`; local `main` fast-forwarded to it, not pushed. Plan,
  Blcktv probe and task split: `dev-notes/catchup-plan.md`.
  - **Playback:**
    - Each catch-up request plays a transient `cu_` channel (never live, own id); its live channel
      is `PlaybackService.liveChannel`. Use liveChannel for anything matching groups/rows/history.
    - `playCatchup` / `backToLive` / `togglePlayPause` (pause > 90 s = timeshift).
    - Native `setFiniteMode`: no live recovery for finite archive streams.
    - `_playGen`: overlapping plays used to leak a player and its connection.
  - **Guide:**
    - Left into the past remounts on an anchored window (`onShiftWindow`); Back = back to now.
    - `_guideHoldFocus` keeps focus through block rebuilds and remounts. Without it the focus
      recovery opened the columns, and fast presses flicked to the search button.
  - **EPG:**
    - Catch-up ids keep up to 7 days of past.
    - The catch-up list is re-read lazily (live lists load after launch).
    - A refresh awaits `ensureLiveChannelsLoaded`.
  - **Left to do:** Windows (C4) and the docs/remote page (C5, Codex). See HANDOFF.md.
- **cdx, 2026-10-27: C2 catch-up URL builder** (`codex/catchup-url`, from dd16643):
  standalone CatchupKind plus catchupUrl/catchupPhpUrl/catchupUrlForLog; no Channel
  dependency or callers. Fixed server-offset minute URLs, UTC templates and
  credential-free diagnostics. See `test/catchup_url_test.dart` and root HANDOFF.md.

- **cdx, 2026-10-27: Refined translucent columns** (`codex/refined-translucent`,
  from installed glass test458): full-video guide scrims now scope see-through
  refined fills for tabs/groups/guide while retaining rounded bevels/reflections.
  Ordinary settings/panels keep the solid finish; no focus/video/config changes.
  See `dev-notes/refined-finish.md` and root HANDOFF.md for checks.

- **Claude, 2026-10-26: Live audio tracks (+457 on the Formuler; labels after it, not installed).**
  `_AudioTrackButton`/`_SubtitleButton` are keyed by controller + channel id: the full-screen bar
  stays mounted across zaps (and native live zap keeps the controller), so the track lists were
  read once per player screen and later channels never showed their tracks. They now re-read 5x
  over 15 s (not stopping at 2+, the old stream's tracks linger right after a native zap). Picker
  labels: name, else language (placeholders `mis`/`mul`/`und`/`zxx`/`qaa` skipped), else
  "Audio n", plus codec + layout (`DataPoolCard.codecName`/`channelsName`). Send log line
  `AudioTracks: <channel> n=… m3u8=… ts=… [lang|label|codec|ch]` once per stream (temporary
  diagnostic; keep until the CBC case below is closed). Owner: TSN2 shows 4 tracks (MIS/MUL).
  **CBC Montreal (Samiam23, "commentary", TiviMate switches it):** a raw PMT probe of the stream on
  Trex (2 copies, .ts + .m3u8) and Blcktv showed ONE AAC `eng` track (audio_type normal) on
  2026-10-26 ~21:30 ET; our log agreed (n=1). Likely a programme-time described-video track. Next:
  when Sam sees it, TiviMate screenshot + our Send log + a re-probe at the same moment. Unrelated
  fact verified in media3 1.9.2 source: HLS TS segments key tracks by stream type
  (`TsExtractor` MODE_HLS), so a second same-codec audio PID inside HLS segments is dropped;
  plain .ts (our Xtream default) keys by PID and keeps all of them.
  Analyze baseline is now **16** (the rewritten label code removed one info). Also cleaned
  `C:\Users\aarse`: all 13 worktrees + 21 old build/snapshot folders + 199 loose
  `VesperTV-*` logs deleted (every branch verified merged; unmerged branches kept, no folders).
- **cdx, 2026-10-26: Release 1.0.41 (beta), +455 authorised.** Includes all completed
  Codex work through Goals alert plus previously integrated Claude profiles/trailers/zap freeze.
  All worktrees audited: Claude's dirty zap-freeze source is already present (native file identical;
  guide patch reverse-applies). Old native-surface-prepare is superseded; network-cards-only notes
  are historical; tunneling-test remains deliberately excluded per dev-notes/merge-all-20261025.md.
  Android + Windows, latest release with beta in title; retain previous releases. Exact final
  build/publication checks in HANDOFF.md. See dev-notes/release-1.0.41.md for user-facing changes.


- **cdx, 2026-10-26: Compact source drawer / Back correction (+454).** On wide screens drawer width is30% capped320logicalpx (was500), compact124px rows scaled for larger text; provider/current marker, advertised formats, description summary and file size retained. Portrait layout remains full. Both Android and Windows player routes block Back while drawer opens/closes and for700ms after dismissal; Left/Back close once, late source selection cannot pop the player. Shared PlaybackModalBackGuard. Owner confirmed Windows Resume works on+452.

- **cdx, 2026-10-26: Home Back regression correction (+453).** Owner reported Back returns Home to TV then opens Exit in +452. Duplicate key/platform Back reproduces this in tests. TV root ignores exit requests for700ms after returning from Home/Hub/Sports; normal later Back still confirms Exit. Covered root cannot handle Back, Home ignores Back repeats. Tested profiles visible/hidden and initial Home/sidebar Home with system/key/duplicate paths. No native player changes.

- **cdx, 2026-10-26: Local test build +452 (owner requested merge/build/install).** All Codex work including Windows movie/episode resume and saved source URL retrieval merged locally. Production-signed VesperTV-1.0.40-test.452.apk installed in place on Formuler Z11 Pro MAX; installed version452 and SHA256 match verified. Windows ZIP VesperTV-1.0.40-test.452-windows-x64.zip built (exe version1.0.40+452), full release folder/CRC checked. Analyze17, all552tests passed. No Windows launch or box UI navigation. No push, GitHub release, VPS deploy or Discord announcement; published release unchanged. See HANDOFF.md for hashes/artifacts.

- **cdx, 2026-10-26: Retrieve saved source URL** on `codex/view-source-url` (merged locally in +452): Media Hub source settings add View source URL for add-ons and media servers. Opens full selectable/scrollable URL with Copy URL; add-ons copy exact saved manifest URL, media servers copy base URL without internal user fragment. Tracker rows omitted. URLs remain hidden until requested and are never logged by this action. No source state changes.

- **cdx, 2026-10-26: Windows VOD resume** (merged locally in +452) on `codex/windows-vod-resume`: desktop player now saves per-viewer movie/episode position and duration every5s and before exit/source changes, records Continue Watching history, and opens files at saved positions through media_kit Media.start. Applies to IPTV and Media Hub, including M3U VOD. Tracker fraction resume waits for known duration; source-file changes keep explicit current position. Live/transient/download-placeholder playback excluded; no native player edits; Windows binary built in +452, runtime testing pending.

- **cdx, 2026-10-26: All Codex branches merged into main locally (owner requested).** Includes M3U movie controls/cache migration, per-profile audio/subtitle resume, Playback settings, live playlist tag, Boxing/WWE/AEW, Media Hub Right source drawer and phone PiP. Discord bot source and historical research/audit also merged; generated help index refreshed from current guide. Old proposals archived under `dev-notes/legacy-*-proposal*.md` so the owner's root PROPOSAL.md remains untouched. No new APK/version, deployment, push, release or announcement. Merge verification is in HANDOFF.md.

- **cdx, 2026-10-26: Boxing / WWE / AEW events** on `codex/boxing-wrestling-events` (merged locally). Optional Fighting bank entries use verified TheSportsDB schedules (4445/4444/4563), existing UFC workflow. Named boxing bouts show fighters; wrestling/unpaired cards show event title/time/venue, same themed cards and channel controls. SportsGame.isEventOnly guards absent opponents in menus, side panel and recordings. No invented live scores/winners, standings or announced matches. Free feed schedule/result completeness limited; official website importers not used. See dev-notes/sports-tab.md.

- **cdx, 2026-10-26: Live playlist gold tag** on `codex/live-playlist-tag` (based on Playback settings). Android live OK/zap info card shows current channel's playlist name beside the channel title, even without EPG; Windows live player bar shows the same label. Resolves via channel.playlistId; unknown/blank names omitted, long labels ellipsised. GoldTag extracted from Real4kTag so both use the existing amber outline pattern. No behavior/default/native changes; merged locally, not in a new APK.

- **cdx, 2026-10-26: Playback settings category** on `codex/playback-settings`, based on track-resume f8e49ce. Moves Background video, Audio (including new language defaults), Frame rate & resolution (formerly Display), Data pool, Trailers, Multiview tips, Resume reminder and Media Hub largest-file playback into Playback. Interface retains theme/tabs/favourites; General retains Startup. Same preference keys/defaults/platform gates. Largest-file option moved from source management without changing its behavior. Merged locally, not in a new APK; see HANDOFF.md.

- **cdx, 2026-10-26: Audio/subtitle Resume** on `codex/mediahub-track-resume` (merged locally). Android Playback > Audio adds per-viewer preferred audio/subtitle languages (source default/off initially). Manual VOD audio is remembered by language+label, not transient track IDs; applies on initial/reconnect/backup controller creation. Subtitle memory now includes Media Hub series and individual movies, explicitly remembers Off and is per viewer; main legacy keys retained. Android waits for player initialization, guards stale requests; Windows subtitle restoration uses the same memory. Audio preferences are Android only (Windows has no audio-track picker). Does not prove the separate 47GB-to-7GB source report: same file can reopen with different default tracks. No vendored-player changes.
- **cdx, 2026-10-26: Phone picture-in-picture** on `codex/phone-picture-in-picture` (source only, not in test APK+451). Android 8+ phones/tablets enter PiP from playing fullscreen video via Home; Android12+ auto-entry, older versions onUserLeaveHint. PhonePictureInPicture native bridge and route-aware Flutter wrapper hide overlays while retaining the video pane; playback pause/covered routes disarm entry, stopped Activity pauses video. TV hardware excluded natively and in Dart. Native Kotlin compilation and Flutter tests required; real-phone PiP rendering not yet verified. No vendored-player changes.

- **cdx, 2026-10-26: Test APK +451** (owner requested): Hide profiles and Media Hub resume/size branches merged into main locally. Adds stable hashed file identity plus resume/size diagnostics for the reported 47GB-to-7GB episode case, whose exact cause remains unconfirmed from LOG-T8WJEC (+449). Test by selecting the desired file once, exiting and resuming the same episode from Media Hub, pressing OK for size, then sending a fresh log. Legacy records cannot reconstruct missing file identity when both old link and description change. No GitHub publication or Discord announcement requested.

- **cdx, 2026-10-26: Hide profiles** under Settings > Interface > Tabs on `codex/hide-home-profiles` (not released). Off by default, stored per viewer with Home settings; removes only Home profile cards, keeps clock/Windows Back and safe D-pad focus including empty Home. Home profile-copy includes the setting. See HANDOFF.md for verification.
- **cdx, 2026-10-26: Media Hub resume/size investigation** on `codex/mediahub-resume-file` (not released). Size parsing now includes stream names; preserve supplied filename/videoHash for hashed resume identity when links/descriptions change, reject structured byte conflicts, retain legacy matching. Safe `ArchiveResume` and `MediaFileInfo` byte diagnostics distinguish selection/fallback from popup metadata. User-specific 47GB->7GB cause needs reproduction log; do not claim confirmed. The separate drawer has since been merged locally from `codex/mediahub-stream-drawer`.
- **cdx, 2026-10-25: Media Hub source drawer** prepared on `codex/mediahub-stream-drawer` (not released): Right with player controls unfocused opens alternative stream files, provider/format labels and sizes; OK changes source at the current position. Shared drawer/session feeds Android and Windows; choices remain scoped to title/episode/viewer. See HANDOFF.md for verification and commit.
- **cdx, 2026-10-25: Discord help prepared locally.** `tools/discord_help_bot/README.md` documents a no-AI `/howto` app indexed from `docs/remote.html`; regenerate `guide.json` when the guide changes. Node HTTP and Worker adapters included. Not registered/deployed: hosting and Discord application setup pending. Release-announcement webhook is not a bot credential.

- **Prepared release: VesperTV 1.0.40 (beta), +449 (2026-10-25).** Owner requested
  the current integrated tree and Live now grid, APK + Windows, GitHub publication with
  (beta) in title and Downloader pointing to it. Publish as latest (not GitHub prerelease,
  otherwise Downloader/updater skip it). Source/provider outages remain separate known issues;
  no claim that TorBox service errors or every custom-source title are fixed.

- **Codex Live now grid (2026-10-25, codex/live-games-grid, unreleased):** Sports Trak
  Live now > See all uses the same _GameCard, width and Wrap spacing as Later today.
  SportsLiveListScreen retains polling, final-game retention, stats on OK, menu on hold and
  watch on Play/Pause; optional card builder replaces dense rows for the hub. Explicit D-pad
  moves by actual grid columns; partial last row remains reachable without horizontal wrapping.

- **Codex diagnostic follow-up +448 (2026-10-25):** LOG-9XBM8M finally captures the custom
  source with type AdultVideo, playable=0. Rendering has not started for this failure.
  Genre menu deliberately excludes genres of sources grouped under Other; Other alone does
  not prove a catalog/type mismatch (or a native-video problem). Source checks from desktop
  still succeed; device playback root cause remains unresolved. Log raw vs accepted catalog/stream
  counts, manifest counts even when unchanged, and short public lookup references (URLs and long
  opaque ids hashed). Refresh now includes mixed standard/custom catalogs, previously skipped.

- **Codex, 2026-10-25: custom Media Hub source investigation** (`codex/custom-source-refresh`).
  +446 owner log shows custom rows empty; exact playback failure remains unconfirmed.
  Owner clarified adult source says "No playable stream", distinct from Torrentio upstream
  TorBox-unavailable response reproduced outside the app. Same ArchiveApiService live test
  successfully fetched custom catalogs, full metadata and playable links; native surface untouched.
  Fix: custom-only source manifests update on open/explicit Refresh (previously only accepted
  transitions to stream-only). Preserve latest enable/Other choices, retain saved data on failure,
  do not resurrect removed sources; queued force refresh retains force. Hashed ArchiveStreams
  diagnostics distinguish empty options from HTTP failures without URLs/credentials.

- **Codex, 2026-10-25: Native video surface defaults ON** (`codex/native-surface-default`, +446).
  Missing device preference defaults to true in BOTH StorageService and MainActivity startup
  (transparent Flutter window must match Dart on the first launch). Explicit saved on/off choices
  remain unchanged. Owner requested hiding the Green flicker fix and Compatibility video
  switches from Settings; their stored preferences/device fallback logic remain intact.
  Playlist enabled D-pad fix is a1e8c38 (`codex/playlist-enable-focus`), included in this build.
- **Codex focus/history/storage batch** (2026-10-25, based on Claude +444):
  theme colour work explicitly on HOLD. Focus recovery uses concrete tab nodes;
  Home/Hub/Sports return to TV rail with guide closed. Empty/lazy movie entry
  retains a selector. Distant group/poster jumps defer focus until layout, with
  bounded retries invalidated by Back/tab/route changes. Return also clears the
  Timeline filter/keyboard. Playlist Manager Right enters details, Left/Back returns
  to selected playlist. Media Hub history hold asks Cancel/Remove in glass menu.
  Backup & restore imports M3U files and included Media Hub manifest sources
  from USB/external storage; owner clarified this scope instead of local-video
  collection import. Private M3U snapshots accompany backup/transfer and clean up
  with their playlist. See `dev-notes/external-storage-import.md`. Owner requested
  build/install on Formuler when complete; no GitHub/Discord publication.

- **Claude, 2026-10-25: Fire TV trailers + Trailers setting** (`claude/firestick-trailer`, on +442;
  test build **+444** installed on Formuler + Fire Stick): Fire OS's WebView draws `<video>` on its
  own native overlay (`SurfaceViewOverlayCore$NoPunchingSurfaceView`, seen in `dumpsys activity top`).
  Hybrid composition = black with audio (background and Trailer button, beta on or off); texture
  composition shows it but **above all Flutter UI**, so Fire TV plays trailers full screen. Texture
  mode only for manufacturer Amazon (`youtube_platform_view.dart`, getprop once); other devices keep
  hybrid. Toggle moved Theme -> Settings > Interface > **Trailers** with the note "On Fire TV sticks,
  the trailer plays full screen." (4 languages). Analyze 17, 481 tests. Formuler re-check pending.
- **Claude, 2026-10-25: Formuler zap frozen frame** (in Codex's +442 integration): Formuler 4K/HDR
  video is on a hardware plane that PixelCopy/screencap read as solid (0,150,0) green, so capture can't
  work. `NativeVideoSurface` keeps two SurfaceViews on the Z11 Pro MAX: a zap moves the decoder to the
  offscreen one, the old one stays on screen with its last real frame + spinner, swap 120 ms after the
  new first frame. Owner: "works well". Also guide `_ensureRowVisible` viewport guard (Back crash).
- **Known, not bugs (2026-10-25):** Multiview tiles can't show HDR (texture path): Formuler 4K tile is
  green, Shield tile washed out; full screen fine. Proposed: tiles prefer the channel's HD copy; owner
  is asking Sam to compare TiviMate Multiview first. Fire Stick 4K freezing = weak Wi-Fi (resolved).

- **Codex large custom Media Hub catalogs** (codex/mediahub-large-catalog,
  2026-10-25): owner confirms slow main horizontal rows under Other after refresh.
  Vertical browse used an eager Column: every catalog's poster strip stayed
  mounted/loaded, and focus rebuilt all rows. Use fixed-extent lazy vertical rows
  with one-row cache; row jumps materialize destination before card focus. Keep
  remembered horizontal positions and custom IDs/Other filtering. Sparse focus
  nodes avoid allocating every preceding card on distant jumps. Row headings are
  one line; Windows rail title is constrained to avoid overflow. Synthetic
  100,000-item/100-row regressions cover bounded posters, D-pad and distant jumps.
  This addresses a concrete scaling cost; the reported unexpected exit has no
  crash/OOM log yet, so its cause remains unconfirmed. Owner requests +442 build
  and Formuler install including preceding manager/popup changes. No publication.

- **Codex compact source popup** (codex/compact-source-popup, 2026-10-25):
  owner requests smaller Media Hub source/size cue, roughly three rows. Width
  320 -> 240 logical pixels, padding 16/12 -> 10/8, source/size text 15/14 ->
  12/11. Source wraps up to two lines above file size; same shared Android,
  Windows and in-app YouTube overlay, 5-second timeout and focus unchanged.
  No new strings, version bump, APK or install. Includes prior combined manager
  commit f5baae0 as its parent; local main still 6d05ae4.

- **Codex combined Playlist Manager** (codex/playlist-manager-panes, 2026-10-25):
  persistent playlist list and inline details on one route. D-pad highlighting
  selects details without enabling an account or changing playback; OK/click
  enters the details pane. Wide screens use a sidebar, phones a list above details;
  detail quadrants stack in narrow panes. Existing edit/delete, backup servers,
  groups, hidden channels and sync controls retained. Delete stays on this route
  and falls back to another playlist or the empty Add Playlist state. No new
  settings, strings, version bump or APK. Device acceptance pending.

- **Codex IPTV trailer shading/startup** (codex/iptv-trailer-shading, 2026-10-25):
  owner confirms Hub movie looks correct; IPTV has a rectangular brightness boundary.
  Wide movie/series retained backdrop gradients were bounded to a partial art panel;
  use full-viewport bounds to match the trailer. Keep same-title, same-URL preview
  alive when late metadata resolves rather than restarting its iframe. No deliberate
  startup delay; lookup/provider buffering remains. Local +441 test; hardware
  confirmation pending. See `dev-notes/automatic-detail-trailers.md`.

- **Codex trailer playback follow-up** (codex/trailer-playback-performance, 2026-10-25):
  owner reports +439 stuttering and no sound. Remove Opacity around the platform
  video (always painted, including preload); fade an ordinary Flutter cover and
  artwork instead. Enable audible automatic trailers; update all four languages.
  Local +440 test. Composition is a suspected cause, not a proved hardware fix;
  device acceptance pending. No native player or WebView composition-mode edits.

- **Codex trailer backdrop follow-up** (codex/trailer-backdrop-fade, 2026-10-25):
  owner tested +438 and requested full-page video behind poster/details instead of
  split preview. Retain original detail layout, 650ms artwork/video fade on playing,
  fade back at end/error, readable gradients; automatic iframe controls off and
  cannot steal focus. Manual Trailer player unchanged. Local test +439 follows;
  see dev-notes/automatic-detail-trailers.md for behavior and provider limitation.

- **Owner-requested Formuler test package (Codex, 2026-10-25):** build 1.0.39+438
  from the combined main integration. Analyzer baseline 17; all 472 Flutter tests
  pass; integrated native suite 134 pass. Signing/install result and artifact
  recorded in the main-checkout HANDOFF.md. No GitHub/Discord publication.
- **Owner-authorised local integration (Codex, 2026-10-25):** completed Codex stack plus
  Claude's device-defaults branch and source snapshot from claude/zap-freeze-surface
  integrated for main. Claude's snapshot retains version 1.0.39+437; no new package
  built, installed, pushed or released here. Formuler dual SurfaceViews retain the
  outgoing hardware frame instead of PixelCopy, plus guide viewport-dimension guard.
  Details and excluded historical experiments: dev-notes/merge-all-20261025.md.
- **Codex automatic detail trailers** (codex/automatic-detail-trailers, unbuilt, 2026-10-25):
  Settings > Theme > Automatic trailers, off by default, IPTV and Media Hub movies/shows.
  Muted direct-video backdrop; official YouTube preview beside/above details (uncovered).
  Cancel lookup/dispose on leave, background, error/end; await stop before Play/Trailer.
  No history/queue/native changes. dev-notes/automatic-detail-trailers.md; device test pending.
- **Codex Home game timezone fix** (`codex/home-game-local-time`, unbuilt, 2026-10-25):
  Home's game cards/backdrop and hero status formatted SportsGame.start as UTC;
  Sports Trak already converts to device-local time. Add toLocal at both Home
  format sites. Keep model/feed times UTC and existing 12/24-hour preference.
  No feed/cache change, hardcoded timezone or offset. No build/install/release.
- **Codex Media Hub selected-file cue** (`codex/mediahub-file-info`, unbuilt, 2026-10-25):
  OK on movies/episodes shows source label + reported file size in the top-right for
  5 seconds, independently of Data pool. Main-player taps and in-app YouTube controls
  show it too. Selected option metadata follows resume and resolved next episodes;
  redirect copies retain it in memory, never in channel JSON. Unknown sizes say so.
  Android/Windows players and Media Hub's in-app YouTube path included; external
  YouTube app cannot show our overlay. French/Spanish/Italian/Greek strings added.
  No build/install/release; Formuler remains +435 pending owner frozen-frame test.
- **Codex Expand Timeline guide** (`codex/expand-timeline-guide`, unbuilt):
  Android Theme > Live TV guide > Timeline > Full-screen video now has Expand.
  Off by default, saved on device like other guide layout preferences. On fills
  the guide area with rows and hides the floating programme card; filtering keeps
  its keyboard space. Grid state and Back preserved. No player changes; +435
  frozen-frame capture still awaiting owner test. No build/install/release yet.
- **Codex frozen-frame + spinner follow-up** (`codex/frozen-zap-spinner`, local test +435):
  owner confirms +434 covers green but dislikes logo on every zap. Prepare one recent
  720px-max frame on a worker while the Formuler channel plays, never wait during zap;
  display cached frame + small spinner until first frame. Reject dark/bright uniform
  green and blank captures; invalidate late results on source change/hide/dispose.
  Logo + spinner remains if capture unavailable. See dev-notes/frozen-zap-spinner.md.
  Actual 4K capture validity still needs the owner's box test; no GitHub publication.
- **Codex Formuler transition follow-up** (`codex/formuler-green-cover`, local test +434):
  +433 green-capture heuristic did not help. LOG-A44B6U shows no green rejection,
  capture callbacks after 180-224 ms on several zaps, and some source loads around
  4-5 seconds. Removed heuristic and skip PixelCopy entirely on this exact Formuler
  model: immediate existing opaque logo cover until first frame, no capture wait.
  Other devices retain last-frame capture. Decoder/HDR/reuse behavior unchanged;
  green origin still unproven, owner test required. GitHub publication still held.
- **Owner release preference (2026-10-24):** wait for an explicit request before
  publishing future updates to GitHub. Sports +432 stays local; public beta stays +431.
- **Codex Sports 4K default correction** (`codex/sports-default-4k`, local test build +432, unpublished):
  highest-quality preference now defaults on. Saved picks first, then matched 4K
  sources across broadcasters (not only copies of one channel); game cards and
  menus keep the same ordering after merging added sources. Explicit opt-out stays
  respected. Media Hub largest-file setting and episode resume remain unchanged.
- **Codex handoff batch +431** (`codex/handoff-fixes`, owner authorised all handoff tasks):
  merged Claude diagnostics/thread/guide fixes and subtitle-link routing, retaining Cinemeta toggle.
  Bounded indexed Sports title slices with shared caches/background literal matching; atomic
  matcher snapshots fix concurrent-index RangeErrors; saved picks persist; optional quality copies.
  Media Hub episodes remember their stream like movies; optional largest-file start per viewer.
  Home history hold removal; Sports frame uses actual constraints; private image/row diagnostics.
  Native Formuler-only Realtek-first renderer, equivalent-HDR metadata reuse, transient last-frame
  cover for decoder swaps; explicit new-playback surface handoff and Android 9 paused output fix.
  Hardware acceptance remains pending. See `dev-notes/handoff-fixes-431.md`.
- **Codex Cinemeta catalog switch** (`codex/cinemeta-catalog-toggle`, unreleased):
  Settings > Media Hub sources > Show Cinemeta catalog (default on). Off hides
  automatic browse/search rows; custom catalogs, stream add-ons and metadata
  remain available. Details: `dev-notes/features.md` (Cinemeta catalog visibility).
- **Combined native beta +428** (`codex/native-live-zap`): owner requested GitHub
  beta including Claude's `d87c688` prepare diagnostics, layered on the existing
  early-bind fix and newer live reuse. All pending theme/reminder/browse/episode
  work included. Analyze17, Flutter428/native104 tests pass; device results pending.
  Keep the existing beta tag/asset URL and prerelease status; stable unchanged.
- **Codex native live zap** (`codex/native-live-zap`, owner test +427):
  reuse the native live player's session/output across channel zaps; reset stats,
  recovery and metadata state, guard rapid A->B->A, fall back on failure.
  +426 preview log showed stable rect yet blackouts; actual improvement needs
  owner testing. Details: `dev-notes/native-video-surface.md` (Native live zap).
- **Codex native channel handoff** (`codex/native-channel-handoff`, owner test APK +426):
  bind native output before prepare, skip clear-before-release, retain rectangle
  while replacing a player; texture/beta-off unchanged. Includes pending browse,
  per-profile colours, compact reminders and Coming soon branches. Analyze17,
  Flutter426 and native96 tests pass; whole-TV blackout still needs box validation.
  See `dev-notes/native-video-surface.md` (Native channel handoff follow-up).
- **Codex episode Coming soon tag** (`codex/episode-coming-soon`, not packaged):
  future-dated IPTV/Media Hub episodes show a translated badge on shared series
  thumbnails (wide cards and phone list). Uses validated `EpisodeAiring` dates;
  unknown/invalid dates and date-only today stay unlabelled; playback unchanged.
- **Codex Movies/TV Shows native return** (`codex/browse-video-transition`, unbuilt):
  retain the playing native beta controller across browse tabs instead of disposing
  it; audio continues like Settings. Legacy parking and Home/Media Hub unchanged.
  See `dev-notes/native-video-surface.md` (Movies / TV Shows return follow-up).
- **Codex native beta follow-ups** (`codex/native-surface-fixes` 6222f16, included in beta +425, from
  `f1ceb95`): retain last surface rect beneath covering routes/transitions, seed
  decoder/format diagnostics from player creation/current format, and guard
  guide scroll resets/mirroring until dimensions exist. Details and device checks:
  `dev-notes/native-video-surface.md` (Codex fixes after Formuler +424 feedback).
- **Native video surface (beta)** (`claude/native-surface`, test builds `+423`/`+424`/`+425`;
  Codex follow-ups above included in +425): opt-in, restart-applied; main Android player in a plain SurfaceView behind a transparent
  Flutter view instead of the platform view. For AMD's Fire TV Cube (4K HDR10 decoded as 1080p SDR,
  LOG-CFN2FE) and Sam's NVIDIA Shield (green flicker; Compatibility video loses HDR). Tunneling test
  `+420` is not the fix. Full Send-log diagnostics (`NativeSurface:` / `VesperNativeSurface`).
  Design, risks, test checklist: `dev-notes/native-video-surface.md`. Codex takes diagnostics.
- **Codex, unreleased: independent profile theme colours** — `codex/profile-theme-colours`:
  viewer-scoped palette keys, one-time preservation of existing shared colours, and
  immediate theme reload on profile switch. Main key stays unchanged. Details:
  `dev-notes/features.md` (Per-profile theme colours).
- **Codex, unreleased: reminder card styling** — `codex/reminder-card-style`: prominent
  64px team crest, stronger faded background logo, accent border and time badge.
  Reminder timing/focus behavior unchanged. Owner confirmed 1.0.39 reminders work.
- **Release 1.0.39 (`+422`, 2026-10-23):** integrates the five completed Codex branches
  below: Windows Home Back arrow, player clock, all Open on startup destinations,
  per-game/automatic team reminders with faded-logo popup, and Media Hub movie
  resume from the selected stream. Tunneling test +420 is excluded. Native-device
  checks remain pending except the owner-confirmed Windows Home arrow.
- **Codex lower player bar clock** (`codex/player-bar-clock`, included in 1.0.39): current local time
  beside the channel/stream title on Android/TV and Windows (`widgets/player_bar_title.dart`),
  using the existing 12/24-hour setting. No player changes; native device check pending.
- **Codex Open on startup flash fix** (`codex/start-on-home`, included in 1.0.39): all destinations
  resolve before the first frame. Home/Media Hub/Sports use the initial route stack; Movies/TV
  Shows initialize the keyed TV root on the chosen tab. Keeps Back navigation, selected-tab
  focus, hidden-tab/crash fallback and Sports background-video workaround. Routing is in
  `utils/startup_routes.dart`; Fast startup/splash budgets unchanged. Native checks pending.

- **Codex, included in 1.0.39: game reminders** — `codex/game-reminders`: hold an upcoming
  My Teams/followed-team game > Remind me / Cancel reminder, or automatic reminders
  for every game from either followed team (30-minute foreground schedule refresh).
  Faded selected-team logo behind the popup text. Global non-focus-stealing
  popups 15 minutes before and at scheduled start while foregrounded, per viewer/device.
  Details and limits: `dev-notes/sports-tab.md` (Per-game reminders).
- **Codex, included in 1.0.39: Media Hub movie resume source** — `codex/media-hub-resume-source`
  saves the selected provider/file as viewer-scoped fingerprints, re-matches fresh
  stream links on resume, and falls back to alternatives if absent/unreachable.
  Details/limits: `dev-notes/features.md` (Media Hub movie resume source).
- **Shipped: 1.0.38 (`+419`, 2026-10-23, latest; test builds `+414`/`+416`/`+417` = pre-releases
  `1.0.37-test.*`, not deleted yet — owner OK needed):** Home page (profile cards that shrink
  while browsing rows, hero, Today's games: My Teams → starred league → rest, finals gone 60 min
  after ending, matchup backdrop), profile photos/editor/copy-from-Main and per-profile Media
  Hub + Recent channels, Networks remembered picks, EFL1/EFL2, Match frame rate/resolution +
  Stream HDR, Green flicker fix (test), in-app YouTube trailers (Cinemeta built in, never the
  title from a stream add-on), season mark-watched, next-episode air date, remote scrub bar,
  Extra small subtitles, Data pool Dolby Vision profile + fallback. Every bullet below marked
  Unreleased/Codex down to 1.0.37 is in it. **Open:** HDR10 on AMD's Cube; frozen frame while
  zapping (next).
- **Profile proposal (Codex, 2026-10-23):** portrait cards/hold-to-edit, LAN QR/local
  photos, new create/edit pages and opt-in independent copies from Main; season-wide
  watched/unwatched with one tracker batch per account. See `dev-notes/profile-cards-photos.md`.
  Includes the Hub-key/empty-recent-history isolation fixes also pending in Claude's
  checkout; review overlap when integrating. switchTo/applyActiveViewer unchanged.
  Native device acceptance pending; no build/push/release.
- **In-app trailers (Codex, 2026-10-23):** official YouTube IFrame on Android/Windows;
  user-installed add-ons only, Xtream supplied trailers first, strict IMDb identity. Direct
  trailers use transient normal-player channels (no history/tracking). See
  `dev-notes/external-trailers.md` for origin/Referer, WebView prerequisites and controls.
  Native playback/remote checks pending; no build/push/release.
- **Codex next episode air date** (`codex/next-episode-air-date`, unreleased): shared series
  header shows the next known airing from supplied episode dates, or exact-id TMDB (user key) /
  Cinemeta metadata. Hidden when unknown; no playback/watch-state changes. Details and limitations:
  `dev-notes/features.md` → Next episode air date. Not built or device-tested.
- **Unreleased (Claude, `claude/match-frame-rate`, 2026-10-23): Match frame rate / resolution**
  (TiviMate-style, AMD's Fire TV Cube request). Settings > Interface > **Display** (Android,
  device-only, off by default): Match frame rate (+ "Only switch between 50 and 60 Hz") and
  Match resolution. `services/display_match.dart`: as soon as frames arrive, declared fps
  (StatsBridge `frameRate`) else the first 16 frames' timestamps (vendored `FrameRateProbe`, a
  `VideoFrameMetadataListener`, median gap, StatsBridge `ptsFps`; ~0.3 s; was 2 s + 2 s of frame
  counting = "clunky" on AMD's Cube, LOG-HR6JNB) → `vespertv/display` `match` in app-side
  `DisplayModes.kt` (`DisplayModePicker`: snaps to 23.976/24/25/29.97/30/50/59.94/60; 25/30 →
  50/60 Hz, 24p kept unless 50/60-only; resolution = smallest mode holding the video) →
  window `preferredDisplayModeId`. Zapping keeps the mode; `PlaybackService.stop()` resets;
  Android restores it when the app leaves the screen. Send log: `DisplayMatch:` lines. Data pool
  got a **Stream HDR** row (StatsBridge `hdrKind`: DV / HDR10 / HLG / SDR — "Device HDR" is only
  what the box supports). Mode text logs as `3840x2160 50.00 Hz` (an `@` was redacted as an e-mail).
  Formuler: 1080p60 → 1080p50 confirmed. AMD's Cube: rate + resolution switch work; **HDR10 doesn't
  trigger** there (open: is the stream HDR? does HDR trigger with matching off?).
- **Codex unfolded Back tap fix** (`codex/unfolded-back-tap`, unreleased): owner reports
  visible header arrow does nothing on an unfolded Google Pixel 10 Pro Fold. Reproduced
  focus-dependent navigation in a widget regression: when the destination column cannot
  accept focus, `requestFocus` emits no column-change callback and the groups stay hidden.
  Header arrow/system Back now share `_handleBack`; non-TV Back explicitly updates visible
  depth as well as requesting focus. TV remote handling stays on its existing focus path.
  Full-video layout uses Flutter's target platform so Android tests on Windows exercise its
  fully hidden columns (the old dart:io Windows guard silently skipped that layout in tests).
  Coverage includes Android/Windows sizes, blocked focus for tap/system Back, folding and
  unfolding, compact portrait and TV. Actual Pixel device check pending; no build/install.
- **Unreleased (Claude, `claude/device-defaults`, 2026-10-23): automatic per-device defaults**
  (`services/device_defaults.dart`). Rules match getprop manufacturer/model/hardware/socModel/sdk
  and turn `hideVideoOnSports` / `compatVideo` on by default; a user's own switch always wins
  (storage getters return null = never set). Bundled list + `docs/device-defaults.json`
  (vespertv.app, fetched once per launch, cached in `vesper_device_defaults`; same id replaces a
  bundled rule, empty `set` disables). Settings shows "Automatic: on for this device."; Send log
  prints `Device defaults: …` + fingerprint. First entry: **Fire TV Cube 3rd gen `AFTGAZL`** →
  Background video (user report). **Keep the bundled list and the JSON in sync** (a test checks).
  Shield → compatVideo deliberately not added yet (Samiam23's Media Hub stall, HANDOFF).
- **Shipped: 1.0.37 (`+413`, 2026-10-22, latest; test build `+412` = pre-release `1.0.36-test.412`,
  deleted):** every bullet below marked Unreleased down to 1.0.36 (Codex batch: Data pool bottom
  panel, live group sort, 1/3/6 h content updates, favourite networks kept, live CC fit; Claude:
  Media Hub/Add-ons pages reach Add, Multiview Up hint). Notes in the release body.
- **Shipped: 1.0.36 (`+411`, 2026-10-22; test builds `+402`..`+410` = pre-releases
  `1.0.36-test.*`, deleted):** every bullet below marked Unreleased (Codex + Claude) down to 1.0.35.
  Notes in the release body. Fire Stick-tested by the owner at work (Networks crash fixed in +405).
- **Unreleased (Claude, 2026-10-22, `+412`):** the five Codex commits below are merged into main
  (fast-forward) + review fixes `15bfb57`. **Media Hub sources** and **subtitle Add-ons** pages
  are a non-lazy `SingleChildScrollView` + `Column`: with 11 sources the lazy ListView never built
  the Add field, so the remote couldn't reach it (user: "is there a limit?" — there isn't).
  **Multiview** (TV): a small Up-arrow tab at the top centre while the header is hidden, so users
  find the header (2/4-screen layout); touch keeps its tap handle.
- **Codex reverse-order fixes (unreleased, 2026-10-22):** four stacked branches above
  `551b5ed`: `codex/data-pool-bottom` → `codex/live-group-sort` →
  `codex/hourly-content-sync` → `codex/persist-favorite-networks` (tip contains all four;
  no main merge/push/build). **Data pool**: bottom panel, two side-by-side stats tables,
  bounded/scrollable on short screens; captions stack above its actual height. Existing OK,
  10 s timeout and setting preserved. **Live groups**: filter icon above Favourites (Up then
  OK), Provider order / Name A–Z / Name Z–A, device-only `vesper_live_group_sort`.
  Each playlist stays together, own groups sort separately; manual moves restore stored order;
  favourite channel order untouched. Remote tips updated; D-pad/persistence regression coverage.
  **Update content every**: adds 1/3/6 hours to existing day choices. Optional
  `PlaylistProfile.syncFrequencyHours` overrides legacy days; due check uses `syncInterval`.
  Absent field keeps old cadence; backup/transfer, unrelated profile edits, launch prompt and
  automatic-update decision tested. Playlist editor preserves interval and autoSync.
  **Favourite networks**: reproduced an older picker saving over newer favourites.
  `SportsChannelLists.save` preserves unedited sections and merges favourite additions/removals;
  captured viewer prevents a delayed save writing to another viewer. Existing JSON keys/ids
  retained; known/unknown cards, reopen, source picker, transfer and removal regressions.
  Networks hold menu uses Material for its translucent background (ListTile ink/debug warning).
  Real device checks remain for these four changes.
- **Codex caption follow-up** (`codex/live-caption-fit-timing`, stacked above the batch;
  owner approved starting it): embedded CC preserves explicit broadcast rows and scales down
  only when needed to fit the actual available width. Regression fixtures include 32-column
  Small captions, narrow parents, phones and accessibility scaling. Movie/file subtitles keep
  word wrapping. Incoming cue snapshots already replace text immediately: no Dart queue,
  debounce or roll-up accumulation found. Tests now assert replacement without advancing time
  and rapid roll-up snapshots without a backlog. The 1 s blank-only grace remains (new text
  cancels it immediately), as do Off/track/source/controller clears. Vendored player unchanged.
  Reported TSN1 speech lag is **not reproduced or confirmed fixed**: needs owner live-stream
  comparison of arriving cues and speech. No build/install/device test.
- **Codex unreleased sports ranking follow-up** (`codex/sports-ranking-measurement`):
  offline remeasurement in `dev-notes/sports-ranking-measurement/results.md` (current code vs flat
  cutoff, plus historical baseline). Found stale event feeds bypassing event-date checks through
  the team fallback: same date guard now applies there, and dates accept `8th Nov` / `Nov 8th`.
  Keeps undated team feeds and current dated events; no guide/user-pick change. Two regressions.
  No observed copy-identity collision in 104 reviewed groups. CFL November-event false suggestions
  removed; real TSN/RDS coverage still needs a fresh guide reaching Oct 23 23:00 UTC. No streams,
  account configuration, device operation, build or release involved.
- **Codex external trailers** (`codex/external-trailers`, unreleased): IPTV/Hub movies and
  shows share a handler-aware Trailer action. Supplied metadata -> user-key TMDB -> strict
  Cinemeta identity; no guessed first result. External YouTube app/browser only, no movie
  history/queue/tracking calls. `dev-notes/external-trailers.md`; device return checks pending.
- **Codex Sports Channels phase 2** (`codex/sports-channel-rules`, dependent on phase 1):
  filters including Unknown, user tag corrections, updating lists with manual overrides,
  game/team/league user sources and lazy More sources. Composite IDs and viewer visibility
  remain mandatory; see `dev-notes/sports-channels.md`. No stream probing or game-rights claims.
- **Codex Sports Channels phase 1** (`codex/sports-channels`, unreleased): Games/Channels
  within Sports Trak, conservative network categories, manual/group multi-select lists,
  viewer-scoped composite references, Backup/Transfer and viewer deletion. Shared Sports
  preview/fullscreen path; hold adds to list/versions. `dev-notes/sports-channels.md`.
- **Unreleased fix (Codex, `codex/fix-vod-favorites`, 2026-10-22):** Movie/series favourites now
  toggle from saved ids and synchronize browse copies. Saved favourites are resolved from the
  catalog independently of the 300/category browse cap (400-id query batches, per viewer), with
  hidden/allowed-group and enabled-playlist filtering. Search/Expand/detail stars read saved state.
  Ten regressions in `test/vod_favorites_test.dart`; investigation and fix notes in
  `dev-notes/vod-favorites-investigation.md`. Sony-specific user reproduction still unconfirmed.
- **Unreleased (Codex, `codex/favorites-channel-order`):** TV Favourites supports the existing
  hold OK → Move Up / Down mode in the live list and Timeline guide (unfiltered). Independent
  per-viewer order across playlists (`vesper_favorite_live_order`, composite channel ids), including
  favourited-group channels; manual order wins over playlist/A-Z defaults, new entries append.
  Provider/own-group order stays separate. Backup/Transfer carry the order. Remote tips updated.
- **Unreleased (Codex, `codex/wide-guide-back`):** Wide non-TV layouts (unfolded phones/tablets)
  show a header Back button when inside groups/content, using the existing PopScope handling.
  Full-video guide mode hid the side columns while only compact portrait had a touch Back arrow.
  Reopening columns now keeps their child layout wide enough during the animation (no row overflow).
  Six widget regressions cover wide sizes, portrait, fold/unfold and TV; real foldable check pending.
- **Unreleased (Claude, 2026-10-22, `+410`, on the Formuler; all Codex branches above merged into main):**
  **Restart-loop cap** (§9). **Live HLS host learning verified** (`learnHlsHost` sniffs first: one
  dead `.ts` answering with an error page marked its whole server as HLS, every other channel then
  failed "does not start with the #EXTM3U header" until restart — Romanian channels, Discord photo;
  `unlearnHlsUrl` retries a wrongly-HLS `.ts` once as TS; MANIFEST_MALFORMED gets the source-reply
  sniff; `test/hls_host_test.dart`). **Sports audit item 5** (`distinctCopiesFirst`,
  `channelCopyKey` keeps the region tag, drops 4K/FHD/HD…: 8 distinct channels, then their quality
  copies; `test/sports_channel_copies_test.dart`; not re-run through the audit harness).
  **`vespertv.app/apk`** (`docs/apk/index.html`): backup to Downloader code 1760256 when a network
  blocks go.aftvnews.com.
  **Movies / TV Shows rows follow the Expand catalog sort** (`utils/catalog_sort.dart`
  `CatalogSort`, shared with `GroupCatalogScreen`): `PlaylistSession._rowSort` reads
  `vesper_catalog_sort_vod|series`; cached loads pass `CatalogSort.orderBy` to
  `getVodCategory`/`getSeriesCategory` (ORDER BY before the 300 cap, so "Date added/updated" really
  puts the newest in the row), provider loads sort the full list before `take(300)`; a new sort in
  Expand calls `PlaylistManager.applyCatalogSort` (drops that tab's loaded rows, they reload).
  User request (Discord). `test/catalog_sort_test.dart` checks SQL order == Dart order.
  **Surround passthrough (Dolby Atmos)** — Settings › Interface › Audio (Android,
  `AppPreferences.audioPassthrough`, device-only, off by default; §9). Atmos had been impossible
  since 2026-10-07 (passthrough off for Multiview audio bleed); Discord user missed it. Multiview
  entry points stop the main player first, so Multiview never needs the switch turned off.
  **Sports banners** (`SportsBackdrop` in `widgets/sports_widgets.dart`): the picked league's logo
  (Sports Trak, not on "All") / the selected team's (My Teams) large and dimmed behind the page,
  sport icon without a logo; ≤512 px decode, static. No player photos (no source).
  **Subtitle size** (Small 0.8 / Normal / Large 1.25 / Extra large 1.5; last row of the Subtitles
  menu on Android + Windows; `AppPreferences.subtitleScale`, device-only): scales
  `SubtitleOverlay` and the Windows `SubtitleViewConfiguration.textScaler`.
  **Update automatically** (per playlist, `PlaylistProfile.autoSync`, Playlist Manager > Full
  Catalog Sync): `PlaylistManager.dueSyncIsAutomatic` skips the launch "Update content now?" when
  every due playlist has it on. **Open on** (Settings > General > Startup,
  `AppPreferences.startSection` tv/movies/series/hub/sports, device-only; `effectiveStartSection`
  falls back to TV when hidden): `TvHomeScreen._openStartSection` once per launch; with full-screen
  resume on and another section chosen, `_autoResumeLastChannel` plays in the background instead.
  **Sports rows**: still Live now / Later / Final (owner: keeps live first, D-pad friendly — the
  user asked for a row per league / a wrapping grid); `_byLeague` groups each row by the user's
  league order (My Teams games first), `_LeagueDivider` between leagues on "All"; rows of 5+ get a
  **See all** chip (`_headerChipStep` generalises Live now's chip; `_SectionGridScreen`, non-lazy
  Wrap, OK returns to the card in the row).
  **Sports Trak › Channels redesigned** (owner: "boring, looks like Settings"; hockey filter missed
  TSN/ESPN/Sportsnet/TVA/RDS): `services/sports_networks.dart` `kSportsNetworks` (league / sports /
  regional; most specific first — ESPN+ before ESPN, US SportsNet before Sportsnet; `sports` null =
  every sport) drives `SportsChannelLibrary` tags (a network adds the sports it carries),
  `category` and `groups` (one card per network: TSN 1–5 + copies, `compareNetworkChannels` order;
  an unknown sports channel gets its own card). Screen: hero (preview video or logo, now/next),
  rows My lists / League / Sports / Regional of `_NetworkCard`s with explicit arrows; OK previews
  the card's first (or held-picked) channel, OK again full screen, hold = pick a channel / add to
  list / Edit list. `test/sports_networks_test.dart`.
  **+404 Fire Stick crash fix** (opening Sports Trak froze/killed the app): the Channels page sat
  in Sports' `IndexedStack`, so it was built on every Games rebuild and took the focus; now built
  only while shown. Network/category/sort keys cached per `Channel` (Expando); rows rebuilt only on
  playlist/filter/list changes (`_dirty`). 20k channels: ~250 ms per rebuild -> ~30 ms once.
  **Start-section crash guard**: `vesper_start_section_pending` set while opening, cleared after
  15 s; still set at launch = open on TV that once.
  **+405**: +404 still crashed on opening Channels (log LOG-T9PWPS: no Dart error, the process was
  killed — memory). Card rows are now lazy `ListView.builder`s (`_cardStride`, `_focusCard`
  scrolls an unbuilt card into existence), and sports channels of no known network go to a last
  row **Other sports channels** (a big "Sports" group gave hundreds of one-channel cards). Renamed
  **Networks**, a chip beside Standings / My Teams (zone 2), not the league-bar text button.
  Separate, not fixed: that log shows repeated "database has been locked for 10 s" at startup.
  **+406 Search**: a Movies result (and an M3U show item) opens `MovieDetailScreen` (Play, Trailer,
  description) instead of playing; hold OK = favourite on every result row (live, movies, TV shows,
  Media Hub via `ArchiveService.toggleFavorite`) with the Added/Removed snackbar. Live channels still
  play on OK. User report: hold played the title.
  **+407 Networks**: Back = stop preview, else back to Games — the Games `PopScope` allowed popping
  while Networks showed, so Back left Sports Trak and the hero preview moved to the main player;
  Networks' `PopScope` never pops, the Games chip stops a preview first (`_leave`). The Games hero's
  preview carries into Networks (`initialPreview`). Hold menu = `_GlassMenu` (blurred, black 0.74)
  + **Favourite this network** (`SportsChannelLists.favoriteNetworks`, row "Favourite networks" on
  top). Patterns tightened: Tennis/Golf/MLS need the channel's own name ("TSN+ 01: ATP 250 Tennis…"
  was in Tennis Channel), TSN+ and Tennis+ are their own cards.
  **+408**: one Back from Networks returns to Games with the mini player still playing (it used to
  stop it, a second Back left). `SportsScreen._openNetworks` remembers the previewing game,
  `_closeNetworks` relinks the same stream to it, restores it if another channel was picked, and
  stops a Networks-only preview (the hero needs a game).
  **+409**: hold OK on the **All** league chip = roll-down (`_openLeagueMenu`, `showRollDownMenu`)
  of every league in the bar (owner, +410: ECHL/AHL were missing on a quiet day), "N games · N live"
  or No games, plus All
  leagues; with a filter on it fetches the day for every league. Remote tips updated (Networks).
- **Codex branch, unreleased: live caption readability** (`codex/live-caption-readability`).
  `SubtitleBridge` sends selected MIME/CC state, explicit resets on Off/track change and cue row
  coordinates; format-only diagnostics use logcat tag `VesperSubtitles` (no URLs/caption text).
  `SubtitleOverlay` allows CEA-608/708 captions 90% screen width (was 80%) and bridges empty
  updates for at most 1 second; repeated blanks do not extend the hold. Off, controller changes and
  downloaded subtitles clear the hold immediately. Timed non-CEA/add-on captions keep exact clears;
  per-series selection remains unchanged. Each CueGroup is a complete snapshot, not history to append:
  preserve its multiline text and order positioned CC boxes by row when coordinates are comparable.
  Widget coverage includes TV/phone sizes, blanks, source/track changes and downloaded captions.
  Owner's actual track MIME and improvement on a real live stream are still unverified; this does
  not add the separate subtitle font-size setting mentioned below. No build/install/release.

## 13. Status & open items (as of 2026-10-22)
- **Historical trailer research (Codex, 2026-10-22; superseded by shipped trailer work):** `dev-notes/trailers-research.md` covers IPTV + Media
  Hub movies/shows. Four public Cinemeta samples supply YouTube trailer IDs without a key;
  external Trailer buttons are the recommended first cut, optional TMDB fallback. No feature
  implemented; earlier external-only/on-hold decision remains. Embedded YouTube needs a separate
  platform spike/product decision; direct server trailer files are another playback kind.
- **Shipped: 1.0.35 (`+396`, 2026-10-22, latest; `+395` owner-tested on the Formuler; test build `+389` = pre-release `1.0.35-test.389`):** **Hide Recordings** (Settings › Tabs, `hideRecordings`, Codex `codex/hide-recording-tab`). Media Hub show page shows its source chip (`SeriesDetailScreen
  .sourceLabel`) and an hourglass on the tapped episode + Play while streams load (`_startingId`,
  extra presses ignored). **Add-on links resolved once before playing** (`services/stream_resolver.dart`
  `resolveRedirects`, `archive_playback._playUrl`; media servers skipped; `_track` keeps the original
  link for `ArchiveReadyWatch`): a 4K DV episode took 6.5 s to start on a Shield (user log) because
  every range request re-walked add-on → debrid API → CDN; measured on a TorBox remux 2.3 s → 0.65 s
  for 3 requests. **No endless retry on dead links** (§9). Shield user's 47 GB Carrie link was an
  HTTP 404 retried 18x. **Unplayable video no longer crashes the app**: a DV profile 5 episode
  (`dvhe.05.06`) on the Formuler (no DV decoder) went READY on audio alone and the platform view's
  `sendInitialized` NPE'd on the null video format (also seen on 1.0.30). `ExoPlayerEventListener
  .sendInitializedOrReportUnplayable` now pauses and errors with `[UNSUPPORTED_VIDEO: mime codecs
  size]`; `_friendlyPlaybackError` has a Dolby Vision message (owner-confirmed). DV profile 8 (and 4)
  already plays as HDR10 via media3's HEVC fallback; profile 5 can't; profile 7 could (not done).
  **CFL** in Sports Trak (Codex, merged). **Sports matching, audit items 1+2**
  (`dev-notes/sports-matcher-audit*`, harness on branch `codex/sports-matcher-audit`):
  `_usNetworkNames` (CBSSN, NFL Net, NHL Net, NBC Sports Phil, USA Net: US-tagged exact network
  only); `prepare` signature hashes every id/name/epgId (was count+first+last: stale index after a
  rename); `MatchReason.teamChannel` + labels say "no guide listing" for team-channel/broadcaster
  suggestions; `whyNoMatch`/`NoMatch` explain an empty game (only on a hidden channel — named;
  upcoming game's kickoff has under half the channels listed as now — `EpgService.guideCoverageAt`,
  not MAX(stop): a few week-long listings hid a 2-day guide; nothing names it), shown on the
  hero, game menu, live list and side panel. `prepare(hidden: playlist.hiddenLiveChannels())` at
  **every** call site (the signature includes it; mixing would re-index each time). Restricted
  viewers get no hidden list. Phone-installed `+395`; not box-tested.
- **Shipped: 1.0.34 (`+388`, 2026-10-21, latest; test builds `+386`/`+387` = pre-releases
  `1.0.34-test.386`/`.387`, `+388` owner-tested on the Fire Stick):** **list-only add-ons** (`ArchiveSource.listOnly`,
  stored `listOnly`): a manifest with movie/series catalogs on IMDb ids (or no idPrefixes) and no
  `stream` resource is accepted instead of "This source offers no streams" — rows from its own
  `/catalog/`, metas from Cinemeta, Play asks every stream-only source (same path as tracker lists).
  User's case: Streaming Catalogs (`catalog.ers.pw`, Netflix/Disney+/Prime/Apple TV+/HBO Max),
  verified live (10 rows, Cinemeta metas). `test/archive_list_only_test.dart`.
  **Global Search › Media Hub**: after the playlists' rows, a gold "Media Hub" heading, then its
  Movies / TV Shows (`ArchiveService.searchRows(underOther: false)` — no Other/adult content, doesn't
  touch the tab's own search state; 500 ms debounce; hidden with Hide Media Hub).
  **Unreadable-stream sniff** (Android, `PlaybackService._sniffUnreadable` + `sniffStream`): on
  ERROR_CODE_PARSING_CONTAINER_UNSUPPORTED for a link the `.ts` rule doesn't cover, the first KB is
  read once per link: `#EXTM3U` = retried as HLS (`_hlsUrls`); JSON/HTML/text = the reply goes on the
  error as `[SOURCE_REPLY:kind HTTP n] text` and `_friendlyPlaybackError` shows it in plain words;
  a no-URL line goes to Send log. User case: Media Hub TV show via TorBox add-ons — couldn't reproduce
  with Torrentio+TorBox (10 episode/pack links all MKV). No stream picker = one stream, so likely a
  Jellyfin/Emby `.strm` library: a body that is only an http(s) link = `link`, played instead (address
  never shown/logged). Pre-release `1.0.34-test.386` has it. Windows: not done.
  **Add-on import** (`services/addon_import.dart`): the Media Hub sources link field takes many
  `manifest.json` links at once (`AddonImporter.linksIn`, even run together) — each checked, Media Hub
  sources saved in one go (`ArchiveService.checkSource`/`addCheckedSources`), subtitle-only ones go to
  Settings > Add-ons; summary dialog. **Import from Stremio** (`screens/settings/stremio_import_screen.dart`,
  `StremioAccount`): QR + 4-letter code from `link.stremio.com/api/v2/create`, poll `/read` every 3 s
  (error 101 = not signed in yet), `api.strem.io/api/addonCollectionGet`, checklist, then `logout`.
  Built-ins (protected, Cinemeta, 127.0.0.1) skipped. Undocumented Stremio API; the signed-in `/read`
  shape (`result.authKey`) — **owner-verified on the Fire Stick (2026-10-21)**: real sign-in, list, Streaming Catalogs added. Nuvio: needs
  Nuvio's Supabase anon key (`api.nuvio.tv`) — owner chose not to ship it (2026-10-21); paste links instead.
  **Expand catalog remembers its sort** per category (`vesper_catalog_sort_vod|series`, shown beside
  the Sort icon; a saved TMDB sort re-runs its lookups). **Data pool on VOD** (Android): OK on a
  movie/episode (provider or Media Hub) opens the Data pool card alone when the setting is on.
  **Quality badge uses width too** (`qualityLabelForTrack`): 3840x1600 films were "HD", 1920x800 had
  none. `test/video_quality_test.dart`. Not done: subtitle size setting (asked by the same user).
  **Player buffer budget** (§9 `BufferBudget.java`): a 4K remux ANR'd the 1.7 GB Fire Stick (whole
  device out of memory, kswapd 82 %, VesperTV killed as not responding). Under 2.5 GB RAM the main
  player caps its buffer at 64 MB, texture players at 32 MB. Owner: a 4K Spider-Man remux then
  played well (tiny lag at start); memory log: app ~320 MB PSS, device free RAM low point 55 MB.
  **`AGENTS.md`** added: Codex (or any agent) reads it first; it points here.
- **Shipped: 1.0.33 (`+385`, 2026-10-21; Formuler-tested):**
  - **Media Hub Ready tag** (`services/archive_ready_watch.dart`): a Media Hub stream under 90 s is a
    source's "being downloaded" clip — no resume point, no Trakt/Simkl scrobble, no auto-advance;
    on leaving the player the title is queued (persisted, device-only `vesper_hub_ready_watch`),
    checked every minute for 24 h; poster shows outlined **Fetching…**, then gold **Ready**
    (cleared on the next play). Ready = the user's debrid account lists the URL's 40-hex torrent
    hash as finished (`services/debrid_api.dart`, Real-Debrid `/torrents` + TorBox `/torrents/mylist`,
    keys in Settings > Media Hub > **Debrid accounts**), else the same URL now serves ≥50 MB and ≥4×
    the clip (Torrentio: clip `videos/downloading_v3.mp4` 0.1 MB vs TorBox CDN file). Owner saw
    Fetching… on the Formuler; the Ready flip itself not yet seen on a box.
  - **Big Sky Football / Basketball** (League bank › **College**): `SportsLeague.espnGroup` adds
    `groups=` (scoreboards) / `group=` (standings) to ESPN's whole-sport feeds (20 = Big Sky football,
    5 = men's basketball; verified live). Any other conference = one entry.
  - **AHL + ECHL** (Hockey bank, TheSportsDB 4738 / 4916, no tables). AHL matched on the Fire Stick.
  - **Remote tips**: site page `docs/remote.html` (tabs per screen, search, print = PDF), linked
    from the site nav + How to use it; Settings > General > Remote tips = QR to it. Update the page
    whenever a hold menu or remote move changes.
- **Shipped: 1.0.32 (`+384`, 2026-10-21; test build `+383` on the Formuler + Fire Stick):**
  - **Recording (Android only)** — Sports Trak games (game menu `_recordTiles`: "Record until the
    show ends" / "Record until I stop it", 4 h max) and live channels (hold menu), margins 5 min
    before / 30 after, **auto-record ONE team** (all its leagues). Native `RecorderService.kt`
    (foreground service, wake + Wi-Fi lock, HLS loop, `LiveTee`: watching the recorded channel
    plays `127.0.0.1` so both share one provider connection) + `RecorderScheduler.kt` (exact
    alarms `USE_EXACT_ALARM`, `BootReceiver`, channel `vespertv/recorder`). Dart
    `services/recording_service.dart` (device-only `recordings.json`), Recordings tab row
    (`screens/recordings_screen.dart`: game cards = both teams, **never the score**; channel
    card = logo + program at start), Settings > Recording (app storage or USB/SD), conflict popup
    when the account's connections are used. 20 GB cap, stops at 1 GB free (start needs 1.25 GB).
    **Red REC cue** (`widgets/rec_cue.dart`): dot by a recording channel on the live list +
    Timeline guide corner, "● REC" pill before the player badges, on Sports game cards (outlined
    dot = scheduled) and beside the hero's status. Fire Stick-verified: record, tee, stop,
    playback with seek. **Unverified:** scheduled start with the app closed / standby,
    HLS-behind-.ts, USB/SD, conflict popup, auto-team over days, the REC cue on a box.
    Notification text is English only. Windows: no recording.
  - **Send log** (Settings, `services/app_log.dart` capture zone + `redact`,
    `send_log_screen.dart`) → `POST pair.vespertv.app/api/log` → owner's private Discord channel
    (relay `_log_post`, webhook only in root-only `/etc/pair-relay.env` `PAIR_LOG_WEBHOOK`).
  - **NBA channel matching** (`_networkAliases`, `_callSign`, team channels step 2b): 11/11 on the
    Fire Stick. **Menus:** `widgets/tv_dialog_option.dart` replaces every `SimpleDialogOption`
    (gold focus row, `SwallowHeldActivate` — a held OK on a focused first row activated it), TV
    forces the focus highlight (`alwaysTraditional`); Formuler + Sony CEC remote recheck pending.
- **Shipped: 1.0.31 (`+382`, 2026-10-21; test builds `+374`..`+381` on the Formuler and
  the Fire Stick, all owner-tested):**
  - **Own live groups** (`services/user_groups.dart`, `UserGroups` owned by `PlaylistManager`,
    key `nox_my_groups` **per viewer, across playlists**; moves keyed by `Channel.id`, own channel
    order across playlists). Hold OK on a channel → **Move to group…** (own groups, New group…,
    Back to <provider group>) / **Remove from {group}**; hold on any live group → **New group…**;
    hold on an own group → Move Up/Down, Move to Top, New group…, Delete. Own groups are rows
    under Favourites/History (`_myGroupsId` sentinel) and are never hidden with a playlist (a
    first per-playlist version was — owner test). Sessions only know `myGroupOf` → `liveGroupOf`;
    the loaded `Channel.group` stays the provider's. TV group selection is **by title**, so own
    group names are made unique against provider titles. Not done (owner: fine as is): hiding an
    own group, Search by own group, kid-profile allowlist.
  - **Settings = left panel + right pane** (`settings_menu_screen.dart`): Playlists & guide /
    Media Hub (sources, Add-ons, Trakt & Simkl, TMDB) / Interface (Theme, Tabs, Background video,
    Data pool, Favourites, Multiview, Resume reminder) / General (Language, Startup, History) /
    Device & data (Transfer, Backup, Updates). The focused category's description + rows show on
    the right; Right/OK enters, Left/Back returns (each column its own `FocusScope`, plain default
    Up/Down inside); phone = list → category page. `GeneralSettingsScreen(sections:, title:)`
    shows one section without its header.
  - **Fast startup** (opt-in, §10).
  - **Data pool** (Settings > Interface > Data pool, off by default): OK on a live channel opens a
    second card with resolution, fps, codecs, declared + measured bitrate, variants, audio tracks,
    buffer, HDR, dropped frames, playing-for timer (`widgets/data_pool_card.dart`, native §9).
    Never shows the server host; no channel probing.
  - **Black-flash fix** on channel change (`PlaybackService.switching` + `VideoPlayerPane`
    spinner; `switching` is set before `_teardown()`, `currentChannel` is not).
  - **Greek football club names** (`greekBroadcastNames`, 197 clubs) — confirmed by Black1914.
  - **Media Hub**: the floating bar starts with **Search** (+ Clear); rows no longer lose the
    selector after ~15 Rights (`_cardExtent` missed PosterCard's own 6 px padding → 12 px short per
    step; now exact + `itemExtent`).
  - **Transfer** already carried all Sports Trak data (test proves it); its text now says so.
    Settings row subtitle: "Copy all of your data to another device".
  - **Faster channel changes: not done.** The main player already starts at
    `bufferForPlaybackMs` 500; time each step on the Fire Stick before changing anything (reusing
    one ExoPlayer would be the big win — ask first).
  - Site: dedicated Sports Trak / Media Hub sections (`#sports`, `#media-hub`) + new screenshots.
    Never show a piracy add-on's name in a site screenshot (the Media Hub shot's source chip was
    painted out).
- **Shipped: 1.0.30 (`+373`, 2026-10-20, latest; test `+372` = pre-release `1.0.29-test.372`,
  confirmed by the Greek user — Nova Sports found):**
  - **Greek-only guide titles:** Strong8K's Nova guide says `Live: Μπάσκετ: Χάποελ Τελ Αβίβ -
    Βίρτους Μπολόνια` (EuroLeague only in the description, which isn't searched).
    `greekForeignTeamNames` (greek_sports_names.dart): 19 EuroLeague clubs' Greek spellings from
    Nova's listings, same shape as the Greek clubs; `greekTeamFor` searches both lists.
  - `_foldAccents`: č ć š ž đ ş ğ ı ł ą ę ń ś ź ż ő ű ř ě ů ț ș ă ("Beşiktaş" split words).
  - **App language Greek → GR channels rank first** for every league (`_languageTags`, +20 like
    `homeTags`). Only Greek: the other languages' viewers mostly watch North American feeds.
  - Strong8K test account for guide checks: the disabled "dom OG" playlist in the Windows app.
- **Shipped: 1.0.29 (`+371`, 2026-10-20, latest; test builds `+369`/`+370`, pre-release
  `1.0.28-test.370` for a Greek Discord user) — released before that user finished testing
  (owner: best we can do for now):**
  - **Greek:** UI language `lib/l10n/el.dart` (machine-authored, not native-reviewed); leagues
    Super League 2 (`gre.2`), EuroLeague, Greek Basket League (TheSportsDB; basketball has no
    free tables → `hasStandings: false`); `SportsLeague.homeTags` ranks a league's own-country
    channels first; `greek_sports_names.dart` transliterates Greek guide titles and maps 23 clubs.
  - **TheSportsDB day cap:** the free `eventsday` returns at most **3 games per league/day**
    (SL2 user: games missing). A capped day now loads its whole round(s) from `eventsround`
    (uncapped) and keeps that UTC day. `eventsseason` caps at 15 and `eventsnextleague` at 1.
  - **Matching:** `sportsDbShortName` strips BC/SK/FC/Basket/Baloncesto/Pallacanestro… (feed
    names never matched guides); EuroLeague `seriesPhrases` incl. raw Greek spellings — team
    leagues accept a series-only guide title unless it names another game. Unconfirmed on a
    real Greek guide (Nova Sports).
  - **Box score** (`_BoxTable`): trailing columns that don't fit are dropped, names keep 96 px
    (NBA's 7 columns overlapped the other team on the Formuler). Owner-checked.
  - **Windows:** Media Hub detail had no back arrow at wide widths — arrow at every width + Esc.
    Owner-confirmed.
- **Shipped: 1.0.28 (`+368`, 2026-10-20, latest; test builds `+361`..`+367`, pre-release
  `1.0.28-test.362` for a Fire OS 6 user):**
  - **Sports Trak:** Romanian Liga I/II, Croatian HNL, Serbian SuperLiga, Bulgarian First League
    from **TheSportsDB** (`SportsLeague.sportsDbId`, `services/sports_db_source.dart`; ESPN has
    none of them, its `rou.1` is frozen in 2025). Free public key `123` (shared, not a secret).
    Free tier: day's games + scores, next game, **top 5** of the table, no live minute/box
    score. Rate limit ~10 quick requests then 429 with a growing `Retry-After`, so one day per
    league (not 3), a token bucket in `SportsDbSource.get`, live refresh 2 min.
  - **HLS behind a `.ts` URL** (Strong8K via `live.flixnest.app`): `.ts` 302s to an `.m3u8`, and
    ExoPlayer picks its reader from the URL → ERROR_CODE_PARSING_CONTAINER_UNSUPPORTED.
    `learnHlsHost` retries once with `formatHint: hls` and `streamController` opens that host's
    live `.ts` as HLS for the session (player + Multiview). Owner-confirmed on the Formuler.
  - **Compatibility video** (Settings > General > Background video, `AppPreferences.compatVideo`,
    device-only): main player as a **texture** instead of the platform view. Default on for
    Android 7 and older (`DeviceTypeService.sdkInt`): a 1st-gen Fire TV Stick 4K (Fire OS 6.7)
    showed the picture twice, stripes, and the guide stuck on screen after Back. Unconfirmed
    (the user hasn't tested yet). Texture players use Multiview's buffer policy (§9).
  - **Media Hub:** Favourites row per category (hold OK on any poster toggles; Recently watched
    keeps hold = remove), `keyArchiveFavorites`; **stream-only regression fix**: an IMDb stream
    add-on with only custom-type catalogs was read as "own catalogs" since 1.0.24 (only its row
    under Other) — it's stream-only again (Cinemeta grids), stored sources re-checked once per
    launch (`_recheckCustomOnlySources`); custom-only add-ons without IMDb streams stay in Other
    (owner-checked with an adult add-on). **Whole source under Other**: an own-catalog add-on
    with any custom-type catalog (`ArchiveSource.autoOther`) goes entirely under Other — its
    plain "series" shows too (adult add-on report), TV Shows gets an Other filter — and every
    add-on source has a **"Show under Other"** switch (Settings > Media Hub sources,
    `otherChoice`, stored as `other`) so either direction can be undone; Refresh after changing.
    Floating bar under Other starts with **Back to main**. PosterCard's InkWell focus highlight
    is off (it showed as a stray box under the zoomed card). Owner-confirmed.
  - **Real 4K tag** (`services/real_4k_channels.dart`, `widgets/real_4k_tag.dart`): a live
    channel that decoded at 2160p (Android at 4 s / 12 s, Multiview at 6 s, Windows from mpv's
    height) gets a gold 4K tag on the live list and the Timeline guide (corner badge); lower
    playback removes it. Never from the name. Not in search / side panel yet.
  - **Windows:** volume slider + mute in the player bar (M key too), remembered per PC
    (`keyDesktopVolume`/`keyDesktopMuted`). Owner-confirmed.
  - Playlists menu eye icon on non-TV devices (owner-confirmed on the phone); `/pickup` command.
  - **Trailers: on hold** (owner). Only safe way = open the YouTube link in the YouTube app /
    browser, button hidden when nothing can open it; never extract YouTube streams in-app.
- **Shipped: 1.0.27 (`+360`, 2026-10-20, latest; test builds `+351`..`+359` were on the Formuler and
  the Fire Stick):** playback error codes on screen (§9); hold OK on a live channel
  (guide or list) = menu with **Move Up / Down** inside its group (`PlaylistSession.moveChannel`,
  `nox_channel_order`; the plain list's hold now opens that menu instead of favouriting);
  Settings > General **collapsible sections** (`_section`), **Mix playlists in Favourites**
  (A-Z across playlists), **Background video** opt-in (§10); **Backup & restore** (§3; Android
  11+ can't list another install's files, Fire TV has no file picker — only Fire OS 7 sticks see
  old backups after a reinstall); Media Hub sources show "Use the Other filter…" under sources
  with custom-type catalogs; Jellyfin/Emby **From phone** (`PairingKind.mediaServer`; it and the
  link kind are **Wi-Fi only** — the relay's deployed pair.html predates them, redeploy only if
  the owner asks); Media Hub **hold a row button = roll-down menu** (Expand catalog =
  `screens/archive_catalog_screen.dart` grid, Go to row); groups column **Playlists ▾** row under
  History (What's New/Favourites/All in Movies/Shows): jump to a playlist, Right = **Hide/Show
  that playlist's groups in this tab only** (`keyHiddenPlaylistGroups`, per viewer, channels stay
  in Search/Favourites); Multiview stuck-focus fix (§10). Owner said "very good" to the menus,
  From phone and the jump; owner confirmed the Multiview fix and Backup save + restore on the Formuler (2026-10-20). Unconfirmed: restore after a full uninstall, error screen, move, Windows.
- **Open (2026-10-19 evening):** no real Trakt/Simkl account has signed in yet (all mock-tested +
  live endpoint/client-id checks) — first user reports are the real test. Jellyfin only
  mock-tested (owner confirmed a real Emby server). Windows Multiview has no header-overlay /
  full-screen fade (hover controls instead) — do it only if asked.
- **Shipped: 1.0.26 (`+350`, 2026-10-19, latest, commit `e3c3f51`):** every text field gated + guard test (see §10, Fire TV report).
  **Multiview header = overlay** (user report: it squashed the 2x2): grid fills the screen; header
  slides down on Up from the top row (`_onGridKey` → `_revealHeader(focus: true)`, `_headerFirst`),
  Down returns to tile 0, hides 1.5 s after focus leaves (`_headerScope` listener), shown 4 s on
  entry; touch/mouse get a top-centre handle. Multiview **full screen**: name + back arrow fade
  after 4 s, any key/tap reveals; while hidden the first OK only reveals (Back always works).
  **Trakt/Simkl read-back** (`services/tracker_sync.dart`): history (watched episodes per show,
  watched movies, paused items; Trakt `/sync/watched/*` + `/sync/playback`, Simkl
  `/sync/all-items/... extended=full` + `/sync/playback`) cached 5 min, merged across accounts,
  matched by IMDb (Media Hub) or provider TMDB id (IPTV `Channel.tmdbId` / `XtreamSeries.tmdbId`)
  and written into the saved positions (only fills in: never clears a mark or overwrites a local
  resume). Unknown length → `StorageService.setResumeFraction` (1e6 scale + flag; `PlaybackService`
  converts on start). Applied on opening a series/movie page and to the whole VOD catalog 20 s
  after startup / on connect (`syncCatalog`). "Continue watching on Trakt/Simkl" rows (`*.playback`,
  re-derived for old accounts in `ArchiveService.sources`). IPTV plays now scrobble too (TMDB),
  hold-OK episode toggle pushes to `/sync/history(/remove)`. IPTV *shows* don't join the TV tab's
  Continue Watching until opened once (episode ids need `get_series_info`). Mock-tested + live
  401 path checks; no real account yet.
- **Shipped: 1.0.25 (`+349`, 2026-10-19)** — everything in the next bullet (was the
  "unreleased" list). Owner trusted the mock tests; real Trakt/Simkl sign-in still unconfirmed.
- **1.0.25 contents:** Multiview quad tiles **fill** their quarter
  (`_MaybeAspect`, no aspect lock — owner: black side bands on a landscape phone); **portrait
  phone = always 2 screens** (`_portraitDual`: toggle hidden, screens 3-4 paused, audio moved).
  Picker **Live now** = one row per game, OK opens every matched channel
  (`widgets/game_channel_chooser.dart`), the choice saved as the game's pick
  (`MultiviewSports.rememberPick` → Sports Trak uses it too). **Tennis** (`SportsKind.tennis`,
  `_parseTennis`: main-draw singles only, score = sets won, matched like fights) — ATP + WTA,
  and **NCAA men's/women's soccer** in the league bank. README rewritten for the universal player.
  Game stats **Goals** section now lists every hockey goal (from ESPN `plays`, type `goal`:
  period, clock, scorer, assists, running score) — the box score keeps only the top 3 per position,
  so a 4-0 showed two scorers (owner photo, 2026-10-19).
  **Trakt & Simkl** (Settings > Trakt & Simkl, `screens/settings/trackers_screen.dart`,
  `services/tracker_api.dart`, `services/watch_tracker.dart`): device-code sign-in (code + QR on
  the TV); an account is an `ArchiveSource` with `tracker` (`TrackerLogin`) whose catalogs are its
  lists (Trakt watchlist/trending, Simkl watching/plan-to-watch) by IMDb id, metas from Cinemeta,
  Play via stream-only add-ons. Scrobbling: `playArchiveTitle` registers the channel →
  `PlaybackService.play`/`_teardown` and `DesktopPlayerScreen` report start / stop (≥80 % = watched,
  else pause). Jellyfin/Emby items carry `ProviderIds` IMDb (`ArchiveMeta.imdbId`). **No secret,
  no relay:** the Trakt app (developer.trakt.tv, owner's GitHub-linked account, Production,
  redirect `https://vespertv.app/trakt`) is a public client — device token + refresh take only
  `kTraktClientId` (verified against the live API 2026-10-19). Simkl = **AUTH V2** app of type "TV,
  devices & command line" (V1 /oauth/pin retired ~2027; V2 = `POST /oauth2/device` + `/oauth2/token`
  device grant, 7-day tokens refreshed with the client id, QR opens `verification_uri_complete`); both client ids set (verified live). Credits: Settings footer + Trakt & Simkl screen +
  README "Credits". Mock-tested plus a live Trakt device-code check; no real sign-in yet.
- **Shipped: 1.0.24 (`+348`, 2026-10-19).** Archive/Extras tab renamed **Media Hub**
  (user-facing only; code/files/keys still `archive_*`); site repositioned as a "universal media
  player"; add-ons with their own catalogs of any type/ids (Other filter); **Jellyfin / Emby**
  sources (see §10 REST/JSON); Multiview name bar auto-hides after 4 s (`widgets/auto_hide_overlay.dart`,
  it covered the NHL score bug; speaker dot bottom-right meanwhile) and the Multiview picker got
  **Live now** (Sports Trak games playing now + matched channel) and **Sports** shortcuts
  (`services/multiview_sports.dart`; Windows: chips). Also live CC captions, decoder fallback,
  ANR fix on 4K release, `TvTextFieldGate`, Fit/Fill screen, parking live on Sports/Settings/Search.
- Donations will go through GitHub Sponsors (pending approval). After approval: `FUNDING.yml`,
  site/README links and an About row. Relay `X-VesperTV-App` enforcement (`PAIR_REQUIRE_APP=1`) is
  ON since 2026-10-17 (service file backed up on the VPS as `pair-relay.service.bak-*`).
- **Shipped: 1.0.23 (`+346`, 2026-10-18).** +340 (owner: "perfect"):
  Extras rail is now only Movies / TV Shows / Refresh / Extras sources; the row jumps (Popular /
  New / Featured / Recently watched, not search results) moved into the floating bar before
  Search + Genre (`_barRows`, `_barRowNodes`; bar scrolls sideways, `_focusBarNode` keeps the
  focused button visible; Up from a row lands on that row's button). The "big library" crash
  reporter says his library now loads fine (not reproduced by us; the lazy-rows idea stays a
  fallback if it comes back).
  **+342:** picker sheets scroll (Audio Track was a plain Column, ran off screen with ~12 tracks;
  subtitle sheets not lazy so the autofocused language exists; `TvMenuTile` reveals itself on
  focus, `test/menu_sheet_scroll_test.dart`). **Channel-change flash fixed** (owner-confirmed on the
  Formuler): `PlaybackService.play` now notifies + waits a frame and 250 ms *before* `play()`, so
  the platform view's surface exists first — playing surface-less then attaching mid-stream made
  the box's decoder restart (one frame, black until the next keyframe, picture).
  **+343:** the old phone `HomeScreen` is **gone** (+ its orphans `sidebar`, `channel_list_tile`,
  `mini_player_bar`); `TvHomeScreen` is the only home, Settings > Theme > Layout = Auto / TV
  (a saved 'phone' reads as 'auto'). Portrait phone bottom bar always has **Extras** (after the tabs,
  before Sports Trak; Hide Extras removes it) and the More page no longer lists it.
  **+345 (phone, owner: "very good"):** fullscreen player on touch: a left-edge tab (with the bars) and
  swipe right open `PlayerSidePanel` (live only), swipe left / tap the video closes it, panel max
  88% wide. Landscape touch Pull stats = full height right against the panel, 64 px tap-out strip
  on the right, `useSafeArea: false` (TV unchanged). **Taps on a video:** a `GestureDetector`
  *around* the platform view never fired on a phone — use `widgets/video_tap_layer.dart` (invisible
  layer *over* it): TV-tab preview (off while the pane shows an error) and the Sports hero
  (tap = `_play` full screen, also Windows click).
  **Windows (+346):** sidebar **Windowed / Full screen** row (`services/desktop_window.dart`, live
  switch, remembered with the window bounds, both keys skip Transfer). **window_manager gotcha:** an
  app *started* full screen saved its style before the first show (no `WS_VISIBLE`), so
  `setFullScreen(false)` hid the window (frozen ghost frame, window-less process, style
  `0x04CF0000`) — `show()` right after fixes it. Fullscreen player: `PlayerSidePanel` (tab on the
  left edge, Left key when the bar isn't focused, Esc / click closes, `onPlay: _switchTo`); Pull
  stats on Windows = its own card (≤980 wide, 88% high) beside the panel, not the phone layout.
- **1.0.22 (`+339`, 2026-10-18):** Extras **genre filter**
  (Search + Genre in a floating pill at the top centre, per category — owner didn't want them in the
  rail with Movies/TV Shows; Up from the first row reaches it; genre picker + search are `_FloatingPanel` dialogs in the same style; **Recently watched** row per category from `ArchiveService.recordWatched` (on play, `vesper_archive_history`, hold OK = remove) and per-category **recent searches** (`vesper_archive_recent_searches`), both Extras transfer keys. Open: a user's "big library" source sent the app to the launcher — not reproduced; suspect memory: every row is built at once and each catalog fetches 2 pages: `ArchiveCatalog.genres` from the manifest's `genre` options, Cinemeta's
  list for provider rows, `withGenre`; "New" hides while a genre is picked; genre labels translated
  under `genre.` keys — "History" alone is watch history). **Favourite league** (League manager: hold
  OK on any of your leagues = menu: favourite on/off, send back; per viewer
  `vesper_sports_favorite_league`, `favoriteSportsLeague()`): Sports Trak opens filtered to it, its
  live games lead the side panel's Live now. **Pull stats**: hold OK on a game in the fullscreen side
  panel = `SportsGameDetailsDialog(overStream:)` see-through, right of the panel (hold = key repeat,
  like `HoldToActivate`). Phone tab bar labels scale down (FittedBox) instead of "Sports T…". Portrait
  phone: the resume pill hides while the TV preview shows (`_syncPreviewHint`, released when a
  screen is pushed). **Windows parity:** one-row player bar (`DesktopPlayerScreen._buildBar`),
  subtitles (`widgets/desktop_subtitles.dart`: file tracks + add-ons + per-series memory, media_kit
  draws them; Settings > Add-ons now shown on Windows), Sports hero mini player via
  `DesktopMiniPlayer` (second click/Enter = hero, again = full screen on the same session, Back
  returns to the hero). Owner tested the Android side on the Formuler; Windows untested.
- **1.0.21 (`+335`, 2026-10-18)** — **Extras tab** (code name
  Archive: `archive_*` files, `ArchiveService`, storage keys unchanged): user-added Stremio-schema
  add-on sources; a stream-only source on IMDb ids gets Popular / New (this year) / Featured rows,
  search and metas from Cinemeta (`ArchiveCatalogProvider`), Play asks every stream-only source's
  `/stream/` and shows "Choose a stream" when there are several (direct http(s) only). Shows open
  the regular `SeriesDetailScreen` (its `loadEpisodes`/`playEpisode`/`showFavorite` hooks, see
  `archive_playback.dart`); episode queue = URL-less placeholders resolved when due
  (`PlaybackService.setUpNextQueue(resolve:)`, `DesktopPlayerScreen.resolveQueued`), keeping the
  picked source + stream name. Search = server + loaded rows, word-prefix ranked
  (`ArchiveService.rankSearch`). Rows page in as focus nears the end (own scroll controller per
  row — focusing an unbuilt lazy card does nothing). Back from the rail fixed (PopScope canPop was
  stale). Extras sits under TV Shows in the tabs column; Settings > General > Tabs: Hide Extras,
  **Hide Multiview** (row + player button). Transfer: "Include Extras tab data" (off = payload
  marker, receiver keeps its own Archive keys). Phone "send a link" (`pair.html` `#…link`) is
  **Wi-Fi only on purpose** (owner, 2026-10-18): the VPS relay's `pair.html` is deliberately
  left without link mode — don't redeploy it unless the owner asks (revisit if users request it).
- 1.0.20 (`+330`, 2026-10-17) — the Sports tab is renamed
  **Sports Trak** (`AppConstants.sportsTabName`, a brand: never translated, `{tab}` placeholder in
  sentences); **live games list** ("See all · stats" beside Live now with 2+ live games: dense rows
  with situation + top players, OK = stats pop-up with box score / injuries / team stats /
  standings from ESPN `summary`, ▶❚❚ or hold > Play = full screen, Back = list, league logo
  backdrop); channel search much faster (guide scan: one team's names per game, superstring terms
  dropped, 15 min cache keyed by `EpgService.lastUpdated`, one app-wide
  `SportsChannelMatcher.shared`, hub shows last visit's channels at once); explicit Left/Right on
  the game rows (fast scrolling jumped rows). Details: `dev-notes/sports-tab.md` (Live games list).
- 1.0.19 (`+320`, 2026-10-17) — relay app check ON (Transfer over
  the internet / From phone need 1.0.16+, announced as a privacy change); hold OK on an episode =
  mark watched/unwatched (watched episodes restart from 0); **Neon Green** palette (`vivid` flag,
  `#2FD414`); portrait phone: bottom tab bar (TV/Movies/TV Shows/Sports/More, page 0 = "More"),
  live preview drawn once above the phone pages (shown on groups too), full-width Multiview picker;
  Sports: OK on another card while the hero plays = its details beside the same video (`_heroPick`),
  "WATCHING" pill on the playing card; Multiview 4 screens touch (tiles aligned to centre, 1.08
  boost). Formuler-only green 4K HDR Multiview tile = won't fix (bugs-and-fixes.md).
- 1.0.18 (`+309`, 2026-10-18) — **subtitles**: embedded MKV/MP4
  text tracks (Subtitles button, native `SubtitleBridge`, Flutter `SubtitleOverlay`) and **online
  subtitles from Stremio-protocol add-ons** (Settings > Add-ons, official OpenSubtitles v3 listed off,
  recent online languages one press away;
  a choice made on an episode carries to the rest of that series (movies manual). Player bar = one row
  (title | buttons | badges + time; slim seek bar above for VOD), Down focuses Play/Pause, pickers use
  `TvMenuTile`, OK in fullscreen live = info card, Sports game menu "Play here", coloured Live-now
  scores, Audio-track button retries, What's New skips disabled playlists + rebuilds a stale TMDB list,
  Search keeps the keyboard closed after picking a recent search. Details: `dev-notes/features.md`
  (Subtitles & add-ons). Windows: none of the player/subtitle work (separate player).
- 1.0.17 (`+294`, 2026-10-18) — Sports hero controls reworked
  (owner-tested Fire Stick/Formuler/phone): OK on a card only selects it, ▶❚❚ plays it in the hero,
  OK on the playing game = fullscreen at once; phone = tap focuses / tap plays in hero / tap
  fullscreen; phone Sports page scrolls as one + portrait hero; white play/pause icons in hints
  (`_KeyHintText`); `HoldToActivate` needs a key repeat to count a hold (first OK on the Fire Stick's
  Favourites opened "Clear favourites?"). Details: `dev-notes/sports-tab.md` (Hero mini player).
- 1.0.16 (`+289`, 2026-10-17) — **Sports hero mini player** (Android: Play/Pause on a game card plays its channel in the hero, video left + small VS layout right; OK = fullscreen on the same stream, Back stops it; see `dev-notes/sports-tab.md` "Hero mini player"); **unique channel ids** for channels sharing an EPG id (`Channel.withUniqueIds`, `epgKey`; fixed favourites/hide hitting every ESPN copy); hold OK on a tab's Favourites row = clear that tab's favourites (`PlaylistManager.clearFavorites`); What's New full-screen backdrop + default view; launch update prompt; Search/EPG-overlap/Transfer-focus fixes; relay app header; `TRADEMARKS.md`. Windows: no Sports preview yet.
- 1.0.15 (`+284`, 2026-10-16) — Favorites tab removed: favourites live behind one **Favourites** entry per tab (Movies/TV Shows: starred rows per playlist + favourited groups; TV: starred + favourited groups' channels); playlist labels with 2+ playlists (Search cards, TV Favourites list + Timeline guide); 12/24 h clock (Settings > General); splash greeting bank of compliments (one per cold start); phone: header search icon, tap shows both player bars, rotate button in the top bar, browse posters tap = preview / tap again = open. Details: `dev-notes/features.md` (1.0.15).
- 1.0.14 (`+271`, 2026-10-16) — **Transfer over the internet**: Send = encrypted upload to the relay's vault for 1 h / 24 h / 7 days, 16-digit code, works any number of times until expiry or Delete now; the Wi-Fi transfer is the "Both devices on the same Wi-Fi?" tile on that screen; Receive takes 9 or 16 digits. Relay deployed on the VPS (`tools/pair_relay`, vault on disk in `/var/lib/pair-relay`). Built to grow into cloud sync later. Also the +268 provider-duration + browse-banner title fix. Details: `dev-notes/features.md` (Transfer over the internet). Owner tested Fire Stick ↔ phone: "flawless and superfast".
- 1.0.13 (`+267`, 2026-10-15) — redesigned TV Show + movie detail pages (`series_detail_screen.dart`, `movie_detail_screen.dart`, shared `widgets/detail_header.dart`, `utils/display_title.dart` title cleanup; per-episode progress from existing saved positions, watched = >=95%); HD images (`utils/image_urls.dart` keyless TMDB size upgrade, `widgets/hd_network_image.dart` decode caps, provider backdrops via `get_vod_info`/`get_series_info`, `CatalogDatabase` v8); hero/carousel go dark -> backdrop (no poster flash, `_focusedArtPending`); hold the Sports RedZone pill to pick its channel; Back-from-guide focus safety net. Next keyless artwork option if wanted: TVmaze (series/episodes, CC BY-SA, no key).
- 1.0.12 (`+261`, 2026-10-15) — Android player CH+/CH- (and PgUp/PgDn) zap through the list the channel was picked from (`PlaybackService.zapList`, skips same-id duplicates) with a 3 s info card; hold OK on History = delete watched history; Add Playlist button black until focused; site shows the translucent guide. Windows: no CH zapping.
- 1.0.11 (`+259`, 2026-10-15) — Settings > General: hide Movies/TV Shows tabs, Startup = full screen / guide-preview / nothing (Android + Windows); Sports: watching another listed channel becomes that game's pick, glowing NFL RedZone pill, opens on the league row; Movies/TV Shows hero backdrop fades behind the first row, focused poster title no longer clipped.
- 1.0.10 (`+254`, 2026-10-14, 4 Formuler screenshots attached) —
  **full-screen video behind the Timeline guide** (Theme toggle, 3-row translucent guide, side
  columns hidden in the guide, corner description card), **fullscreen side panel** on Left (Last
  channels / My Teams / Live now; Left no longer exits the player — Back only), and Movies/TV Shows
  stopping a background live channel but keeping it resumable. All Android only — Windows parity
  not done. Details: `dev-notes/features.md`. **Next:** ask the owner.
- 1.0.9 (`+246`, 2026-10-14) — **Select = preview, Select again =
  fullscreen** on the Timeline guide + Live list (Android and Windows, `_previewOrOpenChannel`,
  `DesktopMiniPlayer.play`; see `dev-notes/features.md`), **event sports** in the League bank
  (golf PGA/LPGA/DP World/LIV, UFC/PFL, F1/NASCAR/IndyCar — leaderboard cards, F1 per session,
  fight cards = main event) and **racing championship standings** (drivers + F1 constructors).
  Details: `dev-notes/sports-tab.md` (Event sports). Not done: UFC rankings / golf points race
  (no usable free data), wrestling / horse racing (only an EPG-based idea). **Next:** ask the owner.
- 1.0.8 (`+240`, 2026-10-14) — **Spanish + Italian** (es.dart/it.dart,
  same 614 keys as fr.dart), **Transfer to another device** (Settings, last row: copies the
  whole setup over the home network, `services/device_transfer.dart` +
  `screens/settings/transfer_screen.dart`, see `dev-notes/features.md` → Transfer), Settings menu
  lost its Add Playlist row (it's in Playlist Manager). Owner prefers **batched releases** (a few
  features per cut). **Next:** ask the owner.
- 1.0.7 (`+235`, 2026-10-14) — Sports **League manager**
  (replaces the Edit leagues dialog): 13 base leagues + a bank of 63 ESPN leagues
  (`kSportsLeagueBank`, add / hold-to-send-back, per viewer), cups without a table kept out of
  Standings, and an empty single-league day offers "Next game: <date>". Details:
  `dev-notes/sports-tab.md` (League manager).
- 1.0.6 (`+232`, 2026-10-14) — **phone mode**: `TvHomeScreen`
  adapts to portrait phones (one column at a time, `_compact`/`_phonePage`; "auto" layout now
  uses it on phones — the old `HomeScreen` was deleted in +343), touch/mouse group pick collapses the side columns, Add Playlist / My Teams stack
  in portrait, Standings scrolls sideways on touch. Details: `dev-notes/features.md` (Phone mode).
- 1.0.5 (`+230`, 2026-10-14) — Sports on Windows: back arrow + Esc
  on the Sports screens, the whole Sports UI scales up on big displays (`SportsScreenFrame`,
  design width 1440, never shrinks — owner checked on a 4K monitor), and mouse ‹ › arrows on the
  game-card rows (`SportsRowArrows`). All Windows-only / no-ops on TV boxes.
- 1.0.4 (`+229`, 2026-10-14) — French + language picker (Settings > General > Language,
  `lib/l10n/`, see `dev-notes/features.md`) and the "Hey beautiful Human" splash greeting.
  Releases are announced on Discord (gold embed, `.github/workflows/discord-release.yml`, run by
  hand after an in-place release — `dev-notes/release.md` step 8).
- 1.0.3 (`+226`, 2026-10-14, tag on `d02200e`) — the Sports tab:
  scores, channel matching, Standings, **My Teams** (see `dev-notes/sports-tab.md`), plus Add
  Playlist "From phone" and the resume-pill fixes/switch (details below). Site + README advertise it
  with Formuler screenshots (`docs/assets/shot-sports.jpg`, `shot-my-teams.jpg`,
  `shot-standings.png`, `shot-follow.png`). Sports on Windows checked + fixed in
  1.0.5. **Later:** the "Not yet" list in `dev-notes/sports-tab.md` (Sports
  Multiview, phone layout, BYOK providers) — ask the owner which first.
- 1.0.2 (`+207`, 2026-10-13) — TV tab focused at launch, Settings >
  General History clearing (also on Windows). 1.0.1 (`+206`) added Settings > General (resume last
  channel at startup, Multiview tip toggle). The 1.0.0 release was retagged in place each time; tag `1.0.0`
  (`+204`) remains. 1.0.0 restarted the version numbers and included
  the SQLite EPG store, visible playlist password and the Multiview fixes (volume-only audio swap,
  auto-recovery, SurfaceTexture green fix, wakelock, connection-tip popup, 2/4-screen layout; see
  §9-§10). Releases/tags older than 3.52 were deleted; their history is in `previousreleases.md`.
  Tags 3.52.0-3.53.3 and the 3.53.3 release remain. Apps on ≤3.52.3 can't see 1.0.0 (old updater
  wants a higher number) — they reinstall from vespertv.app / Downloader `1760256`.
  Still to check: SQLite EPG on Windows. (Fire Stick "Update EPG Now" confirmed fixed by the owner,
  2026-10-13.)
- **What went into 1.0.3:** Sports v1 + Standings + **My Teams** (follow from Standings,
  starred/first games, team details screen; owner happy with it 2026-10-14). Site: carousel slides
  2-4, features cluster 04 / SPORTS, a Sports how-to group. Also fixed the "Hold > to resume" pill rendering with
  Flutter's yellow-underline debug text (no Material ancestor; Android + Windows), and the pill is
  now **hidden while Sports is open** (`LiveResumeHint.hideWhileMounted()` — a counter both pills
  watch; hold-Right still resumes), plus a Settings > General switch to turn the pill off. Also
  **Add Playlist > "From phone"** (QR → phone form; Wi-Fi path tested on the Formuler, VPS relay
  live at `https://pair.vespertv.app`, both paths verified with the real TV) — see `dev-notes/features.md`.
  Owner tested Sports on 2026-10-14 and the feedback round is in (OK plays / hold = menu, league
  reorder by hold, gold focus look).
- **Test builds** for the owner's Fire Stick go to a GitHub **pre-release** (skipped by the updater
  and `/latest`), sideloaded via Downloader with the direct asset URL; delete it once shipped.
- **Roadmap (owner, 2026-10-12):** ~~fix Multiview~~ (done 2026-10-13). **Next:** a **Sports tab** (design draft: `dev-notes/sports-tab.md`)
  with live scores, BYOK supporting **two** sports APIs (user picks/pastes a key in Settings; hard
  part is matching games to channels).
- **Offline downloads (planned 2026-11-01, not started):** movies/episodes for offline play,
  Android phones first, then Windows. Plan + hard parts (offline cold start first):
  `dev-notes/offline-downloads-plan.md`.
- **Ideas discussed, not started:** OpenSubtitles integration (BYO key); Windows player-controls
  secondary-row parity; widen `epgPastRetention` for catch-up later (owner wants it, after basics/
  stability); (done) EPG speed rework; (done) rename of `nox_iptv.exe`→`VesperTV.exe`
  (CMake `BINARY_NAME`; user data location is unaffected).
- Competitor reference: **LokTV** (paid) — cached EPG, sports tab, multiview, simple add-playlist.

## 14. Git
- Commit only when asked; end commit messages with the attribution trailer Claude Code provides.
- Never `--no-verify`, never force-push `main` (force-moving a **tag** to HEAD is the one sanctioned
  exception, §6.4).
- Local junk is git-ignored/untracked on purpose (`nox_*.png` screenshots, `*.apk`, `*-windows-x64.zip`).

## 15. Session hygiene (token efficiency)
- **User logs:** the owner saves users' Send-log files in `Logs/` (repo root, git-ignored) for the agents
  to read, e.g. `Logs/LOG-F28YBG.txt`. Read them from there; never commit or quote secrets from them.
- **Two agents:** Claude and Codex share this repo. `AGENTS.md` is the entry point for Codex (and its
  hard rules, branch etiquette, task split and handoff/pickup steps); `CLAUDE.md` stays the single
  rulebook. Only one agent works at a time; commit before switching; Codex works on `codex/*` branches.
- **One task per session.** Long sessions get lossy compaction and re-read the whole history after the
  1-hour prompt-cache expires. Finish a task, commit, then start fresh (`/clear` or a new session).
- **Hand off, don't drag.** Before a session ends or compacts, run `/handoff` (project command in
  `.claude/commands/handoff.md`): it writes `HANDOFF.md` (git-ignored). **If `HANDOFF.md` exists, read it
  first**, then delete or overwrite it once its contents are done/obsolete.
- Don't read giant files whole (`tv_home_screen.dart` is huge): `Grep` for the symbol, then `Read` only
  the needed line range. Use the `dev-notes/` files on demand, not all at once.
- Keep CLAUDE.md lean: put details in `dev-notes/`, put in-progress state in `HANDOFF.md`, and
  record only lessons that prevent a repeat mistake.

### Codex 2026-10-26: My Teams Goals alert (included in 1.0.41)

`codex/my-teams-goals-alert` adds an off-by-default, per-viewer Interface toggle.
Root `GoalsAlertOverlay` polls the existing scoreboard cache while foregrounded,
shows score increases for followed teams at top-left without touching playback/focus,
and stacks below reminders on phones. Hide scores suppresses alerts immediately.
Not instant push: 30s polling plus existing feed cache. First observation after launch,
profile change or backgrounding is silent. See `dev-notes/sports-tab.md` for details.

### Codex 2026-10-26: Refined finish (unreleased branch)

`codex/refined-finish` initially added Settings > Interface > Theme > Refined finish,
 off by default and per viewer. Owner requested a much stronger finish and explicitly
 accepted extra graphics cost (2026-10-26): `codex/refined-glass-finish` adds glossy
 reflections, painted bevels, deeper shadows, artwork edge rims and bounded blur in
 existing focused-control wrappers. Keep child/FocusNode slots and all geometry stable.
 The off state remains original. Never filter/reconfigure the native video surface.
 See `dev-notes/refined-finish.md`; real-device performance/appearance needs QA.
 Test package 1.0.41+458 includes ae5cb7f audio labels; analyze16 and600Flutter
 tests passed, guide59entries/12Node tests passed. Install result: root HANDOFF.md.

### Codex 2026-10-26: decoder HDR reporting (unreleased branch)

`codex/decoder-hdr-reporting` corrects unknown colour metadata being labelled SDR
and adds decoder-output fallback via existing FrameRateProbe callbacks. StatsBridge
retains both input and output evidence; Data pool labels stream/decoder and shows
known disagreement separately. No codec/display/surface configuration changes.
See `dev-notes/decoder-hdr-reporting.md`; a real Shield retest is still required.

### Codex 2026-10-26: reminders on every upcoming Sports Trak card (unreleased)

`codex/game-card-reminders` removes the game-menu My Teams restriction. The existing
reminder widget/scheduler already supports manual reminders without following teams.
Live score popups are Settings > Interface > Goals alert (off by default, My Teams).
Separate completed decoder HDR work remains on codex/decoder-hdr-reporting b0b0889.

### Codex 2026-10-26: combined Formuler test +456

Owner requested installation after Refined finish. codex/formuler-test-456 combines
Refined finish d5874ff, decoder HDR reporting b0b0889 and all-game reminders173d08d.
Version1.0.41+456; analyze17,598Flutter tests and62targeted native tests passed.
This is a local test package only; main/published1.0.41+455 remain unchanged.
Exact package/signature/installation results are in root HANDOFF.md.

### Codex 2026-10-29: sports first-press preview and key stats (unreleased)

`codex/sports-league-fixes` also contains the owner's follow-up: focus updates
matchup information, first OK/tap/click previews a matched game, second opens
full screen using the same opening/playing session. Hold behavior is retained;
no match opens the channel menu. The big matchup adds available key stats via
SportsMatchupStats and the existing gameSummary cache; Hide scores suppresses
live/final details. New strings have FR/ES/IT/EL. Regular cards grow for large
text too. See dev-notes/sports-mode.md and root HANDOFF.md for validation.

### Codex 2026-10-29: combined Formuler test +500

Owner requested merge/build/install/commit. codex/sports-league-fixes combines
all pending league and matchup changes above with claude/multiview-swap-mode
through5853b55 (swap, slower/lower pill, scrollable hold menu). Version1.0.45+500;
analyze16 baseline infos,902Flutter tests passed. Release certificate verified;
installed in place on Formuler Z11 Pro MAX and launched. No public release/push.
Next installed build must exceed500. Artifact and final commit: root HANDOFF.md.

### Codex 2026-10-29: Formuler follow-up +501

Owner reported +500 preview jumping into the rail and getting stuck, and asked
for injuries between the team stats. sports_screen now hands focus to the feed
when that feed mounts after playback opens, not only on the first OK frame;
Right from the rail goes to an active feed and full-screen Back restores it.
Pregame stats reserve left team / centered injuries / right team slots.
Regression reproduces the delayed-start jump before the fix;54targeted and904
full Flutter tests pass, analyze16. See dev-notes/sports-mode.md / root HANDOFF.

Signed +501 installed on Formuler. Actual-device D-pad check passed: first OK
keeps the feed focused/rail collapsed, Left then Down/Right exits the rail,
second OK opens full screen and Back restores the playing feed. Injuries
alignment checked on screen. Next installed build must exceed501.
