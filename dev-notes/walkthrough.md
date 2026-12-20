# First-setup walkthrough

Owner, 2026-12-11: "I think we could improve our First setup. Guiding the new users better. An actual start up
walkthrough. First time on VesperTV? If they chose yes they get into the walkthrough. If No and it's a fresh launch.
Offer the usual screen." Then: "add whatever you feel needed ... fill the gaps. Even top pill or left tab layout with
pictures".

Built by a team, one branch per part, merged by Julius:
- The Spartan (`claude/walkthrough`): the framework, the entry, start / playlist / groups / look / finish.
- SONNET: profile / home / sports.
- The Senate: guide / Media Hub / V-Musik / devices + the Apple review.

## Order

start (welcome, mode), playlist, groups, guide, look, profile, home, sports, hub, music, devices, finish
(`lib/screens/walkthrough/walkthrough_steps.dart`; the other parts' classes go in its comment slots at merge).

## The framework (The Spartan)

Files: `lib/screens/walkthrough/`.
- **`walkthrough_step.dart`**: the shared contract (`WalkthroughStep`, `WalkthroughHost`, `WalkthroughAnswers`,
  `WalkthroughAction`). Same text in every branch; changed only on `claude/walkthrough`, after asking Julius.
- **`walkthrough_card.dart`**: `WalkthroughCard(title, body, picture?, child?, actions)`.
  - A dark glass panel with a gold edge, centred, max 720 wide; it scrolls when it doesn't fit.
  - Buttons are `ModeButton`s: a row, or stacked under 600 px wide / large text.
  - The first button has the remote, or the one with `primary: true`.
  - No blur or full-screen gradient (CLAUDE.md §10 (13), (19)).
  - The progress line at the top ("Groups · 3 / 9" + a thin bar) comes from the host's `WalkthroughProgress`
    (an InheritedWidget). It counts only the pages this device shows.
- **`walkthrough_screen.dart`**: `WalkthroughScreen` = the host (its State implements `WalkthroughHost`).
  - **next**: the next available page by order. **skipSection**: the first available page of another section.
  - **back**: the last page in the history that is still available. On the first page it asks
    "Leave the walkthrough?" (Stay focused / Leave).
  - **finish** (Done, Leave, or Next past the last page): clears the progress, pops the walkthrough's route,
    then `onFinished`.
  - The system / remote Back and Esc go through its `PopScope` to `back()`.
  - A page whose saved id is gone or no longer available falls to the next shown one. With nothing to show, it ends.
  - A language picked on a page redraws the page (it selects `AppPreferences.language`).
  - Route name `walkthrough` (`WalkthroughScreen.routeName`). Add Playlist's "back to the app" after a new save
    (`popUntil`) stops at it, so a playlist added from the walkthrough lands back on it.
- **`walkthrough_coach.dart`**: `host.openScreen(route, coach:)` pushes the real screen and puts the coach line in
  the Navigator's overlay.
  - The line is a dark pill at the top, gold edge, with a second line "Back: return to the setup walkthrough".
  - `IgnorePointer` + `ExcludeFocus`: the remote and taps stay on the screen.
  - It hides while another page, a dialog or a menu is over that screen and goes when the screen closes.
    `openScreen` completes then. `WalkthroughCoach.observer` (in main.dart's navigatorObservers) rechecks
    `route.isCurrent` on every push / pop; `appRouteObserver` only reports a page over a page, never a dialog.
  - VesperTV's own keyboard (a popup over the field's page) doesn't hide it (`VesperKeyboard.guards`).
- **`walkthrough_store.dart`**: progress = `{step, history, answers}` JSON under `vesper_walkthrough`
  (`AppConstants.keyWalkthrough`, `StorageService.get/setWalkthroughProgress`).
  - It is saved after every move.
  - It's in `_transferSkipPrefixes`: never transferred, synced or backed up.
  - Answers JSON can't hold are dropped.
  - `MemoryWalkthroughStore` for tests.

## Apple (The Senate's review, 2026-12-11)

- Hooks for tests: `debugWalkthroughAppleTv` / `debugWalkthroughIos` (walkthrough_coach.dart) stand in for `isAppleTv`
  / `isIosTarget`, through `walkthroughAppleTv` / `walkthroughIos`.
- **Menu at the top level** (App Review: Menu there goes to the Home screen, no dialog), Apple TV only:
  - On "First time on VesperTV?", Menu answers No: the usual welcome screen.
  - On the walkthrough's first page, Menu leaves at once (`_systemBack`). The Not now button and other platforms keep
    the "Leave the walkthrough?" dialog.
  - A later page's Menu is the page before, as everywhere.
- **Leave vs Done**: leaving calls `onLeft`, Done calls `onFinished`. From a launch walkthrough, main.dart's
  `_walkthroughLeft` pushes the usual welcome screen when no playlist exists (`WelcomeAddPlaylistScreen(standalone:
  false)`: no MaterialApp of its own; Add Playlist / From another device replace it, Skip closes it). With a playlist
  it does what Done does.
- **Safe area**: TvCanvas reports no padding on Apple TV, so the card's content (progress line to the last button)
  and the coach pill keep `walkthroughSafeMargin` = 30 canvas px from the top and bottom there.
- **Local Network**: iPhone / Apple TV ask for it the first time a "from your phone" page opens (a QR to a server on
  the Wi-Fi). `walkthroughLanHint()` = "If asked, allow VesperTV to find devices on your network." there, '' elsewhere.
  `withWalkthroughLanHint(line)` adds it to the Add Playlist (TV / computer line) and Group Management (phone line)
  coach lines; Julius adds it to the other parts' at merge.

## Set up through my phone (2026-12-15)

The first page's **Set up through my phone** (TV boxes, Apple TV, computers): one QR code, the whole walkthrough on
the phone's page, each step applied here at once, the TV following with check marks; Use the remote instead lands
on the page of the phone's step (`WalkthroughHost.jumpTo`). Design, transport, tests: dev-notes/phone-setup.md.

## Entry

- `WalkthroughScreen.launchChoice` (main.dart `_bootstrap`, where the welcome screen was asked):
  - Progress saved (the app closed half-way): **resume**. Its page opens again after the UI is up, no question.
  - No playlist, not V-Musik only, no sync link waiting: **ask**. That is the old welcome condition.
  - Else nothing. So once a playlist is there it is never asked again, finished or not.
- Ask = **`FirstTimeQuestionScreen`** (`first_time_screen.dart`, its own MaterialApp like the welcome screen):
  "First time on VesperTV?".
  - **Yes, walk me through it** (focused) = `WelcomeChoice.walkthrough`: the walkthrough is pushed over the TV
    root once the app's Navigator exists.
  - **No, I know my way** = today's `WelcomeAddPlaylistScreen`, unchanged.
- The launch resume (`_fullscreenResumePlanned`, `_resumeLastChannel`) is off while a walkthrough has progress: no
  channel opens over it. Send log: `Resume: skipped (setup walkthrough)`.
- Done / Leave of a walkthrough opened at launch = `_walkthroughDone`: the app is built again from its first route
  (`_startupRoutes.reopen` + one frame without the app, as Apple TV's relaunch does), so it opens on Startup >
  Open on as chosen in the walkthrough.
- **Settings > Help > Setup walkthrough** (`setup_walkthrough`, a SettingsAction, every platform, not in V-Musik
  only) = `WalkthroughScreen.rerunFrom`. It starts from the first page (old progress cleared) with answer
  `rerun: true`. It ends back on Settings: no relaunch.
- Send log: `Walkthrough: starts / resumes at <id> / page <id> / skipped <section> / ended on <id>`.

## My pages

Code: `steps/start_steps.dart`, `playlist_steps.dart`, `groups_steps.dart`, `look_steps.dart`, `finish_steps.dart`.

- **welcome** (start): logo, "Welcome to VesperTV", a **Language: …** button, Let's start / Not now (= back = asks
  to leave). The button is Settings' own language list (`SettingsCatalog.languages`) in a glass menu,
  `AppPreferences.setLanguage`.
- **playlist**: what a playlist is (Xtream login, M3U link, a file; VesperTV ships no channels).
  - **Add a playlist** opens `AddPlaylistScreen` with a coach line:
    - TV / computer: "Pick what your provider gave you: Xtream Codes (server, username, password), an M3U URL or
      a File. From phone lets you type it all on your phone."
    - Phones: the same without From phone.
  - Back on the page:
    - A new playlist id: saved as answer `playlistId`, then next.
    - None: "No playlist was added. Try again, or skip ..." in gold.
  - Playlists already there (run from Settings): "You already have N playlists.", Next / Add another playlist.
  - Skip this part passes groups too: they need a playlist.
- **groups_why**: why Group Management (shorter guide, faster on small boxes, nothing deleted) and when to skip (a
  small playlist). Open Group Management / Skip this part.
- **groups**: opens `GroupManagementScreen(playlistId:)` at once, on answer `playlistId` else the newest playlist.
  - Coach line, TV / computer: "Want to use your phone? Go all the way right on the top bar and pick Use your
    phone. Done when you are finished." Phones: "Untick the groups you never watch, then Done."
  - When it closes: next.
  - Back onto this page (answer `groupsOpened`) shows a card (Next / Open Group Management again) instead of
    opening it again.
  - Both groups pages are available only with a playlist, and not when its groups were picked while it was added.
    Add Playlist's "Choose Groups First" / "Choose on your phone" followed by Group Management's Done puts the
    playlist in `AddPlaylistScreen.groupsChosenFirst` (this app run only). The playlist page then saves answer
    `groupsChosen` (true / false) with `playlistId`, so a restart keeps the choice.
- **look_tabs**: Main tabs as three drawn pictures (left column / top pill / top pill that fades with an Up arrow).
  - The pictures are widgets in the theme's colours, not screenshots.
  - The one in use is outlined in gold and focused.
  - OK = `AppPreferences.setMainTabs` (Settings' setter, per profile).
- **look_size**: a guide row drawn at Compact / Normal / Large (`setUiSize`).
- **look_tabs** and **look_size** show on TV boxes, computers and a phone on its side. They are not on a phone held
  upright: its bottom tab bar is fixed and the size is TV-home only.
- **look_colour**: every palette of `AppConstants.cyberpunkPalettes` as a round swatch (primary -> secondary), the
  name under it.
  - OK = `setPalette`. The app's theme follows, so the walkthrough recolours at once.
- `PictureChoice` (look_steps.dart) is public for other parts' picture choices.
- **finish**: "You're all set", lines:
  - Everything is in Settings.
  - Remote tips: TV, not App Store.
  - Ask Vesper: where the Vesper AI shortcut is on, `prefs.vesperShortcut`.
  - Run this again from Settings > Help.
  - Buttons: Done (= finish) / Remote tips (TV) / Back.

## Tests

- `test/walkthrough_fake_host.dart`: `FakeWalkthroughHost`, `pumpWalkthroughStep`, `tapWalkthroughAction`, the two
  sizes. Shared with the other parts.
- `test/walkthrough_host_test.dart`:
  - next / skipSection / back / finish;
  - resume after a restart, a gone page, an answer that shows a page;
  - Leave / Stay, system Back;
  - the first button focused;
  - the coach line over a screen, hidden under another page, gone after;
  - the app list's order;
  - device-only storage (not in transfer / backup / sync);
  - `launchChoice`.
- `test/walkthrough_steps_test.dart`:
  - every page at 960x540 and 360x640;
  - each page's buttons, and what it sets is saved;
  - availability gates;
  - First time on VesperTV?;
  - the whole app list at both sizes in fr / de / el / pl / uk / pt.

## Not done / not checked

- No device run: a TV box's D-pad on the pages and in Add Playlist / Group Management under the coach line, Fire OS'
  keyboard, a phone, Apple TV's Siri Remote, a computer.
- The relaunch after Done on a box (`_walkthroughDone`).
- No widget test of main.dart's launch flow (the decision is tested through `launchChoice`).

## Profile, home and Sports Trak pages (SONNET, branch claude/walkthrough-profile-sports, 2026-12-11)

Files: `lib/screens/walkthrough/steps/profile_steps.dart` (profile + home),
`steps/sports_steps.dart`; the contract `walkthrough_step.dart` is the shared
copy; `walkthrough_card.dart` and `test/walkthrough_fake_host.dart` are copies of
claude/walkthrough's (the merge takes theirs). `profileWalkthroughSteps()` /
`sportsWalkthroughSteps()` list
the classes in order for `walkthrough_steps.dart`.

Every page sends the viewer into the real screen with `host.openScreen(route,
coach:)` or calls the setters that screen calls, so Settings shows exactly
what was chosen. A page that opened a screen stays put when it closes (the
card has Next); nothing here pops the walkthrough.

| step | section | available | what it does |
|---|---|---|---|
| `profile_ask` | profile | always | Yes sets `setupProfile = true`; No asks (Skip it / Set up my profile): Skip it sets false and `skipSection()` (the home pages are then off too) |
| `profile` | profile | not declined | the active profile's editor (`ProfileDetailScreen`: name, photo, From phone) / `AddProfileScreen`; a kids profile in use asks the PIN first, like Settings |
| `profile_kids` | profile | only after a yes | "Is there a child watching?": sets the household PIN when none (`setupPinFlow`), then `AddProfileScreen(kids: true)` (new `kids` flag: Kids profile on at start); Skip / Next |
| `startup` | profile | not declined | `prefs.setLaunchWithProfiles` + `prefs.setStartSection` (the choices `availableStartSections`: V-Musik only where it opens); writes `answers[startSection]` |
| `home_rows` | home | not declined, Home not hidden, start section = Home (the answer, else the saved one) | `HomeRowsPage`: a switch per `HomeRowKind` (what Home's own "Home rows" menu lists), saved through `HomeRows.save` at each change |
| `home_wallpaper` | home | same | `HomeWallpaperScreen`, optional |
| `sports_leagues` | sports | not a kids profile, Sports Trak not hidden / off | what Sports Trak does, then `SportsLeagueManagerScreen` with the coach line; Next / Skip this part |
| `sports_open` | sports | same | All leagues or one of the saved leagues: `setSportsOpenFavourite` + `setSportsFavoriteLeague` (All keeps the star) |
| `sports_teams` | sports | same | `SportsMyTeamsScreen` built with no channel matching (`matchGames` empty, game taps do nothing): it is for following teams only |

Not done / not run: nothing on a device (TV D-pad focus order inside the
real screens, Apple TV, iPhone, a phone); the coach line over the pushed
screens and Back / no double pop belong to the host (tested here with a fake
host that only records `openScreen`; TV focus staying on screen is tested in
all 9 languages in `test/walkthrough_profile_sports_test.dart`). My Teams opened from here has no game
menu or channel picking.

Outside the walkthrough folder: `AddProfileScreen(kids:)` and
`HomeRows.editedElsewhere` (bumped by `HomeRowsPage`; `HomeScreen` reloads its
rows, so a Home open under a re-run does not keep and later save its old list).
Tests: `test/walkthrough_home_rows_test.dart` mounts the real Home: the page
saves exactly what Home's "Edit Home rows" saves, and a Home open underneath
reloads (that test fails without the listener).

## Media Hub, V-Musik, TV guide and devices (The Senate)

Plan sections 8, 9, 11 and 14. Four step files under `lib/screens/walkthrough/steps/`; each page is a
`WalkthroughCard` or opens the real Settings page through `host.openScreen` with a coach line. What a page sets
goes through the same setters as Settings, so Settings shows it afterwards.

### Media Hub (`hub_steps.dart`, section `hub`)
- `hub_intro` (`HubIntroStep`): what Media Hub is ("sources you add yourself, VesperTV comes with no content"),
  then one line per way to add one:
  - a media server: Jellyfin, Emby, Plex or Silo (every build);
  - Apple only (`Platform.isIOS`): a V-Musik server from a box or computer, added like a Jellyfin server;
  - not in App Store builds: add-ons by link (manifest.json, several at once), Import from Stremio;
  - Trakt or Simkl.
  - Buttons: Add sources (next) / Skip Media Hub.
- `hub_sources` (`HubSourcesStep`): opens Settings > Media Hub sources at once, on **Add a source**
  (`ArchiveSourcesScreen(startOnAdd: true)`, new optional flag: `_selected` + the rail's autofocus start there).
  Coach: "Add a source, then press Back to go on." Leaving the page = next. The card under it (if the viewer
  comes back with Back from the next page): Next / Open Media Hub sources / Skip Media Hub.
- Left out while the Media Hub tab is hidden (`hideArchive`) or on a kids profile (its sources ask the PIN).
- App Store binary: the add-on / Stremio lines sit behind `if (!kAppStoreBinary)` on the const itself, and
  their translations are in the `k..Streams` maps. Nothing on these pages names torrent, debrid or usenet.

### V-Musik (`music_steps.dart`, section `music`)
- `music` (`MusicStep`): "V-Musik is the music tab": Sign in (V-Musik's own account page,
  `MusicAccountScreen`: a TV box gets its phone QR there) / Import from Spotify (`SpotifyImportScreen`) / Skip
  V-Musik. Back from either page: Next leads and Skip goes.
- Only where `MusicPlayer.supported` (Android, computers) and the V-Musik tab isn't hidden. The step's own text
  never names the service V-Musik plays from (the pages it opens are V-Musik's own, unchanged).
- **Merge:** list it as `if (!kAppStoreBinary) const MusicStep()` in walkthrough_steps.dart, so an App Store
  build never compiles the music pages in.

### TV guide (`guide_steps.dart`, section `guide`)
- `guide_intro`: the playlist's guide loads by itself + "N of M channels have a guide" (`GuideCoverage.of`:
  shown playlists' live channels with `EpgService.hasPrograms`), "Loading guide…" while it loads. It waits for
  `ensureLiveChannelsLoaded` and redraws.
- `guide_free`: only when under 70 % of the channels have a guide (and not while loading). Add free guides opens
  Free guides by country on the playlist with the thinnest guide (its countries are ticked by the page itself).
- `guide_updates`: the Auto-refresh interval as chips (`StorageService.setRefreshInterval` +
  `EpgService.startAutoRefresh`, as the EPG page does) and, on Android (`ContentUpdates.supported`), Update while
  VesperTV is closed (`AppPreferences.setContentUpdates`).
- Left out in Music only mode and with no playlist.

### Devices (`devices_steps.dart`, section `devices`)
- `devices_sync`: "VesperTV on another device too?" Set up Sync opens Settings' Sync page (coach), leaving it =
  next. On a phone / tablet (Android not a TV, iPhone / iPad) a line about Play on TV.
- `devices_remote` (Android TV boxes only): Open by itself as chips (Settings' own pick,
  `SettingsCatalog.pickAutoStart`, new public wrapper: saved, then what the box still needs), Remote tips and
  Remote buttons (their Settings pages, they come back to this card). Apple TV has none of the three.
- `devices_remote_apple` (Apple TV only, `DevicesAppleRemoteStep`): the Siri Remote's Touch surface (Less
  sensitive / Normal / Very sensitive, a line each), the same steps as Settings > Remote > Touch surface
  (`AppleTvRemote.apply` + `StorageService.setAppleTvTouch`): it changes at once, so the viewer tries a swipe on
  the page.

### Strings
35 new (4 for the Apple TV remote page), in a "Setup walkthrough: Media Hub, V-Musik, TV guide, devices (The Senate)" block at the end of each
main map (32) and of each `k..Streams` map (3: add-ons, Stremio, the V-Musik line naming Spotify). Translated by
a Sonnet agent; the Greek verb for "plays films" could be reviewed.

### Tests
`test/walkthrough_hub_music_steps_test.dart` (28): every page at 960x540 and 360x640, the buttons
(next / skipSection), the screens they open (route names, the coach, Add a source first), the App Store
build's hub lines, the gates (Media Hub hidden, V-Musik supported / hidden, coverage under 70 %, loading, Music
only, TV box, Apple TV), and what is saved (guide interval + the app's timer, closed-app updates, Open by itself,
the touch surface).

### Not checked
- On a device: none of it (no box, phone, Apple TV or computer run).
- The App Store binary scan with the walkthrough wired in (it isn't listed in walkthrough_steps.dart on this
  branch, so the compiler drops it here): after the merge, run the `flutter assemble ... VESPER_APPSTORE`
  check from tools/appstore/check_binary.py's header.

## Motion (2026-12-11, owner on test build 1270: "a little more 2026 ... a *wow* effect")

`walkthrough_motion.dart` + `WalkthroughCard` (now a StatefulWidget) + the host. One shared Dart path, so it runs on
TV boxes, Apple TV and phones.
- **Page change**: the host tells the new card which way it came (`WalkthroughMotion`: Next +1, Back -1, a skipped
  section = bigger). The panel slides in 40 px (72 for a skipped section) from that side with a scale 0.96 -> 1 and a
  fade of its fill and edge, 420 ms (520), easeOutCubic. The old page is gone at once: nothing is kept alive under it,
  so focus is exactly as before (the new page's primary button autofocuses, hold / Back / the Leave dialog unchanged).
- **Inside the card**: picture, title, body, child and each button fade + rise 14 px, 60 ms apart (`WalkthroughReveal`,
  FadeTransition per line, no whole-page layer). One light runs once along the gold edge (`WalkthroughEdgeSweep`, a
  stroked SweepGradient, 900 ms). The progress bar fills from the page before's value (`WalkthroughProgress.from`).
- **Sky** (`WalkthroughSky`, behind every page, in the host's Stack): black + two soft glows in the viewer's colour
  **baked once** (`BakedBackdrop`), ~34 dots drawn by one small painter in its own RepaintBoundary. After each page
  change the stars twinkle for 4.2 s with a fading envelope and then rest at their base light; the field shifts a few
  pixels the way the page moved; a shooting star crosses on a section change. The card's Scaffold is see-through when
  the host's progress line is there (a card on its own stays black).
- **Welcome** (`hero: true`): the logo scales in (easeOutBack) with a glow, a ring and five sparkles. **Finish**
  (`celebrate: true`): a one-shot burst of 40 gold / white sparks from the picture, 2.3 s.
- **Small touches**: a focused button gets a gold glow (`WalkthroughFocusGlow`, 220 ms); a picked colour swatch swells
  and sends a ring out (`_SwatchState._bloom`, not for the colour already chosen).
- **Rules kept**: every controller runs once and rests (nothing repeats; the sky and a card stop with their route when
  the coach opens a real screen: opaque route = TickerMode off); no BackdropFilter; reduce motion
  (`MediaQuery.disableAnimationsOf`) = no slide, no stars moving, no sweep / hero / burst / bloom / glow, the page only
  fades in over 180 ms. No new strings.
- Tests: `test/walkthrough_motion_test.dart` (Next / Back direction, focus on the new page's first button, settles with
  nothing left running, skipped section moves further, reduce motion = no slide, progress bar, hero + burst on a phone,
  the sky rests).
- Not run on a box; frame cost on weak boxes unmeasured (the first second of a page repaints the panel's small
  Opacity layers; the sweep and the burst are the busiest moments).

## Basic or Advanced (`mode`, 2026-12-12, branch claude/walkthrough-mode)

Owner: "add the Minimalist option during the setup walkthrough. Explain what it does and sell it as *Your typical basic
IPTV player* and the *Advance* option which is the full potential of the app as the *Universal Media player*".
`steps/mode_steps.dart`, right after `welcome`, section `start`; not with `AppPreferences.musicOnly`.
- Two cards (`ModeChoiceCard`), side by side from 560 px of content, stacked below (phones either way up). Basic: "Your
  typical basic IPTV player", Minimalist's own help as lines (classic compact guide, groups that fold away, Movies and
  TV Shows from the playlist, no Refined finish, no Home / profiles / Sports Trak / Media Hub, and V-Musik where it
  exists). Advanced: "The Universal Media Player" (Home with rows and profiles, Sports Trak, the Media Hub: own media
  servers and sources, Multiview, V-Musik where it exists). Under them: "You can switch any time in Settings >
  Appearance > Look > Minimalist." (the place names through tr()).
- V-Musik is named only where `ModeStep.music` (`!kAppStoreBinary && MusicPlayer.supported`); no service names
  (add-ons, torrents, debrid, YouTube, Spotify): every string is in the main maps.
- OK / tap on a card = `prefs.setMinimalist(true / false)` (the same setter; off is a no-op when already off), then
  next. The only button is Back. The remote starts on the card in use (a post-frame `requestFocus`: the card itself
  autofocuses its first button): Advanced on a first run, the picked one when Back comes to the page again.
- Pages that follow: hub (`hideArchive`), music (`hideMusic`), sports (`sportsTabHidden`) already did. Profile
  section (`profile_ask`, `profile`, `profile_kids`, `startup`) and home (`home_rows`, `home_wallpaper`) now also say
  no while Minimalist is on (`_basic` in profile_steps.dart). Look, guide, groups, devices stay. With the profile Yes
  and V-Musik on a TV box: 22 pages with Advanced, 12 with Basic; the progress line counts live.
- Tests: test/walkthrough_mode_test.dart (13): placement; Basic / Advanced set and clear Minimalist; the left-out
  pages and the count; home pages; D-pad Left / Right + OK; Back shows the choice; texts (switch line, V-Musik only
  where it exists, no service words); fits 960x540, a phone, a phone on its side and the Apple TV margins. The
  walkthrough's own 9-language / Apple TV fit tests cover the page through `walkthroughSteps()`.
