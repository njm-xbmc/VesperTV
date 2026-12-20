# Update while VesperTV is closed (Android)

Settings > Profiles & startup > Startup > **Update while VesperTV is closed**. Off by default,
device-only (`vesper_content_updates`: not transferred or synced). Request relayed by the owner,
2026-11-16: "content updates in the background whilst an Android TV box is inactive".

## What it does
An hourly WorkManager job (`ContentUpdateWorker.kt`, constraints: network, battery and storage
not low) refreshes, on the app's own schedules:
1. the guide, when it's older than Settings > EPG refresh interval;
2. each enabled Xtream playlist due for a full sync (its "Update content every"), one at a time;
3. each enabled **M3U link** due (2026-12-10: the same "Update content every" / "Update automatically", `PlaylistSession
   .updatesOnSchedule`): the link is downloaded again, never a playlist from a file (`localFile`). A scheduled download
   never replaces a good saved list with a bad one: see "M3U links" below.

## How
- `ContentDue` (content_updates.dart) decides from prefs alone. Each run writes the next due time
  to `vesper_content_next_due`; the worker reads it natively and skips the run without starting an
  engine until then. The app clears it (= check at the next run) at every launch and when the switch
  changes, and rewrites it each time the app goes to the background.
- **App process alive** (Back > Exit is a warm exit): the worker calls `runInApp` on the app's own
  engine (`ContentUpdates.attachApp`, set up after the bootstrap). No second catalog in memory.
- **No app engine**: a headless engine (SharedPreferences, Sqflite, Jni = path_provider; no
  GeneratedPluginRegistrant, so no player) runs `contentUpdateBackgroundMain`. It must stay in a
  library main.dart imports: a release build leaves out the rest, and the engine then fails with
  "Could not resolve main entrypoint" (seen in the first emulator run).
- Stops: the app coming on screen ends the gate lease (`EpisodeWorkGate`, polled every second),
  Android stopping the job, or 8 minutes (Android's limit is 10). The guide stops at its next
  batch (`EpgService.shouldStop`: like a failed download, old rows kept); a playlist stops between
  categories and stays due (`PlaylistSession.runFullCatalogSync(stop:)` returns false and doesn't
  save the sync time). What's left runs next hour.
- The app waits up to 5 s at launch for a headless run to stop (`waitForBackgroundRun`, then
  reloads prefs). Both engines share sqflite's native connection (static per file in
  SqflitePlugin), so it's safe either way, but **neither side may close the databases**.

## Send log
`ContentUpdateBg: on=true lastCheck=MM-dd HH:mm nextDue=...` then the last 6 runs:
`11-17 11:42 closed result=ok guide=updated playlists=1/1 took=6s`. Results: ok, partial,
nothing_due, stopped(app_opened|android|time), error(...). The headless side prints nothing
(provider errors carry private URLs).

## Testing it on an emulator
`C:\Android\Sdk\emulator` + AVD `vesper_bg_test` (API 34 google_apis, rootable) were installed
2026-11-16. Write `FlutterSharedPreferences.xml` as root (playlist pointing at a fake provider on
`10.0.2.2`), move the clock with `date`, and force the job with
`cmd jobscheduler run -f -n androidx.work.systemjobscheduler com.nox.nox_iptv <id>` (find the id in
`dumpsys jobscheduler`; WorkManager refuses a periodic run before its hour is up).

## Why it rarely worked (2026-11-27, owner: "I still get the update content prompt on launch")
Three causes, found in Send logs and on the owner's Homatics:
1. **After a restart the job waited months.** A box without a clock battery boots at its
   firmware's date (Homatics: May 22 2026) and sets the real time from the network a little
   later. WorkManager schedules its jobs again at the app's first start after a boot (our
   BootReceiver starts the process at once): JobScheduler's wait = next run (the real date) - now
   (the firmware's date). `dumpsys jobscheduler` on the owner's box 13 h after its 05:16 reboot:
   both our jobs (content updates and episode alerts) `Delay=+185d20h`. KEEP at launch never
   replaced them. Fix: `WorkClock.kt`: our pending WorkManager jobs whose wait is over 12 h (we
   never ask for more than 3 h) are enqueued again (`CANCEL_AND_REENQUEUE`: a new wait from the
   current clock) when the clock is set (`WorkClockReceiver`, TIME_SET, after 4 s for WorkManager
   to finish its own scheduling), 3 minutes after a boot (`checkAfterBoot`, ELAPSED_REALTIME
   alarm) and at every launch (`schedule` -> `WorkClock.repair` off the main thread). Log tag
   `VesperWorkClock`; Send log `ContentUpdateBg: ... jobWait=59m` (the wait JobScheduler was
   given; months = this bug) and `repaired: MM-dd HH:mm <work> waited 186d, scheduled again (why)`.
   JobInfo extra `EXTRA_WORK_SPEC_ID` maps a job to its work; Android 14+ keeps WorkManager's jobs
   in the `androidx.work.systemjobscheduler` namespace (`pendingJobsInAllNamespaces`).
2. **Back left the app in memory, and the job gave up every hour.** Send logs (onn 4K Pro,
   SHIELD, AMD): `app result=partial guide=failed playlists=0/1 took=0s` hour after hour. The
   app's own guide timer and a catalog warm-up / launch sync left running behind the app wake
   together with the job when Android lets the hidden app run again; `refreshOnce` returned false
   when a refresh was running, `runDueCatalogSync` returned at once when a full sync was, and a
   forced `_warmCategories` returned false while the launch warm-up ran. The job then ended and
   Android 14 froze the app again mid-download, so nothing ever finished. Now each waits for the
   work already running (`EpgService._running`, `PlaylistManager._fullSyncsIdle`,
   `isWarmingCatalog` polled), then does what's still due, within the 8-minute budget (the app
   path got the same `stop` as the headless one). Same fix for a manual Update Content pressed
   while the launch warm-up still loads (it did nothing for movies / shows).
3. **A sync done at launch came due again at the next launch.** Each full sync starts the next
   interval, so with one launch a day the playlist came due right around the launch, and the
   hourly job rarely got there first. The job now syncs `ContentDue.earlyFor(interval)` early: a
   quarter of the interval, at most 3 h (`ContentDue.playlists`, `runDueCatalogSync(early:)`,
   `PlaylistSession.needsFullSync(early:)`). The launch check is unchanged.

Not fixable here: a box that powers off (or deep-sleeps) overnight runs no job at all; then only
a launch can update. Emulator check of 1: `date` six months back, force-stop, start the process
(BOOT_COMPLETED to BootReceiver as root) = WorkManager reschedules with the wrong clock; `date`
back to now = TIME_SET -> `VesperWorkClock` line, `dumpsys jobscheduler` wait back to < 1 h.
Tests: test/content_updates_test.dart (early window, forced pass waits for the warm-up, the job
waits for a running full sync), test/epg_guide_priority_test.dart (refreshOnce waits).

## M3U links (2026-12-10, `claude/playlist-tabs`)
Dwayne (Google TV Streamer): an EPGenius M3U on Google Drive that its maker updates every few hours; VesperTV only read it
again on a manual Update Content. Owner: "there is no reason" M3U can't be scheduled like Xtream.
- **Due:** `PlaylistSession.needsFullSync` = `isXtream || updatesOnSchedule` (an M3U link: not `localFile`, not a `file:`
  link, link set). Same interval / `autoSync` / `lastFullSyncAt` as Xtream (default 1 day, 1 / 3 / 6 h choices). Every
  successful `loadFromUrl` (Add Playlist, Update Content, scheduled) sets `lastFullSyncAt`, so a manual Update Content
  restarts the interval. **An M3U link with no saved time (every one made before links had a schedule) is not due at the
  first launch after the update: its interval starts then** (`StorageService.m3uScheduleStart` seeds `lastFullSyncAt` to
  now, in `needsFullSync` and `ContentDue`); Xtream keeps "no time = due". `ContentDue.playlists` includes M3U links
  (`ContentDue.updatesOnSchedule`), so the hourly job counts them in `playlists=synced/due`.
- **Run:** launch: `PlaylistManager.runFullCatalogSync(dueM3u: true)` (main.dart, both call sites) reads the due M3U links
  after the Xtream ones, behind the same question / `dueSyncIsAutomatic` / "Updating Content" screen; the manual Update
  Content still downloads every M3U itself (`tv_home_screen._refreshPlaylist`), so it does not pass `dueM3u`. Closed-app
  job and app-alive run: `runDueCatalogSync(closedApp: true)` -> `_updateM3u(closedApp: true)`: **no XtreamSwitch there**
  (launch and Update Content keep `_startThroughXtream`: it changes the playlist's channel ids, someone should be there),
  then `PlaylistSession.runScheduledM3uUpdate`. **Only lists whose saved copy has <= 50,000 entries**
  (`ContentDue.closedAppM3uLimit`; the size is kept per playlist, `StorageService.setM3uEntries`, unknown = not yet
  loaded = left to launch): bigger ones update at launch only, and the Send log says `M3uUpdate: "name" is due but has N
  entries: left for the next launch`. Stop is checked before each list; the download itself is one isolate import, **a
  stop request (app opened, time) cannot interrupt it**, it ends the run after that playlist.
- **Never a bad list over a good one:** `M3uParser.fetchAndParse` throws `M3uBadReplyError` for a reply whose first line
  starts with `<` (Google Drive's scan warning, quota and sign-in pages) and for one with no entry at all (also on a manual
  load: that shows "The link did not give a playlist..." instead of silently emptying the playlist). A scheduled update also
  refuses a list under a fifth of the saved one when that had 100+ entries (`_cutLimit`, `M3uImport` `keepAtLeast`: checked
  before `finishM3uImport` removes the old rows). A byte order mark in front of the first line is ignored by the web-page
  check. The saved copy read back at launch is **not** checked (`verifyReply: false`: restored as it is, even empty).
  A refused update changes nothing (no error on the playlist, counts and `lastFullSyncAt` stay) and is remembered per
  playlist on this device (`M3uRefusal`, key `nox_m3u_refusal_<id>`, never synced / transferred): **it is tried again after
  min(its interval, 2 h)**, not at every check. **The same smaller list within 10 % three times in a row is taken** (a real
  lineup cut: `M3uRefusal.least` lowers the floor after two such refusals; log `M3uUpdate: took the smaller list`). A good
  update clears it. The Updates tab shows the last refusal of a web page / empty list / much smaller list in one line
  (`Last update refused (<date>): ...`; plain network failures are not shown).
- **Send log** (app running): `M3uUpdate: 3 -> 5 entries, took 4 s` or `M3uUpdate: kept the saved list: <the link answered a
  web page, not a playlist | the link answered no playlist entries | the new list is much smaller (N entries) | HTTP 403 |
  the download stopped | no answer>`; never the address. The headless run prints nothing, as before.
- Tests: test/m3u_scheduled_update_test.dart (seeded first look / due / file never, `ContentDue` incl. the size limit, HTML /
  BOM + HTML / empty / header-only / HTTP 403 / cut / three-times acceptance / backoff / good answer, manager launch +
  closed-app paths with the real import, no Xtream switch from the job, big list left to launch).


## While VesperTV sits unused (2026-12-10, `claude/idle-updates`)
Owner, Homatics 1261: "Update content now? Your catalog was last fully synced 3 days ago" again, then "Is there not a way
for the app (in the background) to see *oh the 72h update is due in 5h and the box is not in use so I'll do it now*";
he picked "Playing = in use". His box keeps VesperTV on screen playing TV all day: `ContentUpdateWorker.doWork` returned
at once whenever `gate.foreground` (16:30-19:30, ~5 ms each), nothing on screen syncs playlists, and the next launch asked.
- **The job on screen:** `doWork` no longer leaves when the app is in front: after the `nextDue` short-cut it calls the
  app's engine (`runInApp`, argument `onScreen: true`, record path `screen`); never a headless engine while on screen
  (no app engine yet = nothing, the launch sync runs).
- **In use** (`lib/services/box_in_use.dart`, `BoxInUse.reasonOf` pure + `current` live): the player has a channel
  (`PlaybackService.isPlayingSomething`: playing or paused, main player, guide preview / mini player), Multiview open
  (`BoxInUse.multiviewOpen`, Android `MultiviewScreen` init / dispose), V-Musik playing or buffering, a recording or
  download in `RecState.recording`, or a key / touch / mouse in the last 30 min (`UserActivity.lastInput`: the existing
  HardwareKeyboard handler + global pointer route, which also sees keys VesperTV's own keyboard takes). Hooks set in
  main.dart beside `attachApp`.
- **Dart:** `ContentUpdates.runInApp(onScreen:)`: in use = `busy(in_use)` at once, nothing loaded, debugPrint
  `ContentUpdateBg: on screen, in use (why)`, not kept in the job's run list (`ContentUpdateWork.shouldRecord`). Not in
  use = the same `ContentUpdateRunner` (guide, then due playlists, `closedApp: true` so the 50,000-entry M3U limit applies),
  no prompt, no page; its stop check adds in use -> `stopped(in_use)` between steps / categories (a stopped pass is not
  a full sync: the next hourly check carries on). Off screen (asleep, another app in front): as before, in use not asked.
- **Early window:** `ContentDue.earlyFor` = a quarter of the interval, at most 12 h (was 3 h): 72 h = 12 h early, 24 h =
  6 h, 6 h = 1.5 h. Used only by the job (both paths) and `nextDue`; the launch prompt still asks only when truly due
  (`needsFullSync()` without `early`). The guide's closed minimum (3 h) is unchanged; on screen the app's own guide timer
  keeps the guide fresh, so the job rarely finds it due.
- **Send log:** after the job's lines, `ContentUpdates: on-screen check HH:MM in use (player) | not in use, ran; early
  window 72 h -> 12 h early, ...` (this run only; `ContentUpdates.screenDiagnostics`).
- Tests: test/box_in_use_test.dart (each reason, the 30 min clock, the live hooks), test/content_updates_test.dart group
  "on screen" (idle runs, in use = busy, a key press mid-run stops it, hidden ignores in use, the 72 / 24 / 6 h windows),
  ContentUpdateWorkTest.kt (busy not recorded). Not run on a box.

## Computers, iPhone, Apple TV: the same update while on screen (2026-12-12, `claude/apple-parity-1`)

Julius (owner: "Make sure every new android features are in iOS TvOS before pushing to testflight"): they have no
WorkManager job, so an app left open all day never updated and the next launch asked "Update content now?".
- `ContentUpdates.screenChecksSupported` (media_kit, not Android): `attachApp` starts `OnScreenUpdates` instead of the
  channel: every hour while the app is on screen, with the same switch (`getContentUpdates`, off at first; shown there
  as **Update while VesperTV is not in use**, its own help), it calls `runInApp(onScreen: true)`: the same `BoxInUse`
  rules, the same early window (`runDueCatalogSync(early: true)`), nothing due = nothing loaded. The clock stops on
  hide (`AppLifecycleListener`) and starts a full hour again on show; one run at a time, the next hour counts from the
  end of a run. No update with the app closed there (not possible on iOS / tvOS).
- In use on mpv: `BoxInUse.playerScreens` (DesktopPlayerScreen init / dispose), `BoxInUse.multiviewOpen`
  (DesktopMultiviewScreen too), main.dart's `playerOpen` also counts `DesktopMiniPlayer.instance.channel` (guide
  preview / mini player); V-Musik and recordings were already shared.
- Send log (every platform now): `ContentUpdates: on-screen checks on, every hour | off` + the `screenDiagnostics` line;
  each check logs `ContentUpdateBg: on screen, in use (...)` or `ContentUpdates: on screen, not in use ...` as Android.
- Not changed: the setup walkthrough's guide page offers the switch on Android only; Vesper AI's
  `update_while_closed` key stays Android only.
- Tests: test/on_screen_updates_test.dart (hourly, switch off, one run at a time, background pause, mpv players in use,
  runInApp's same rules). Only run in tests: not on an Apple TV, iPhone or computer.

## Update content at a set time (2026-12-17, Claude, `claude/content-time`)

Critical (Discord, Shield; 2 TVs + a phone + a home server on one sync, his Tuliprox refreshes ~04:00): "update my
content at 04:30 every morning" by voice / an AI app. Owner approved via The Prez.

- Setting: Playlist Manager > a playlist > Updates > **Update content at a set time** (beside Update content every;
  Android only: `ContentUpdates.supported`): No set time (default) or a quarter hour (an AI may set any minute; the
  picker keeps it). Labels follow the 12/24 h clock (`ContentUpdateTime.label`).
- Household: key `vesper_content_update_time` ("HH:mm", absent = off) is synced and transferred (older builds ignore
  it) and in `_liveSyncPrefixes`; a pulled change re-arms through `CloudSyncService.onApplied` in main.dart. Each
  device adds its own 0-10 minutes (`vesper_content_time_offset`, picked once at random, `_transferSkipPrefixes`:
  never synced / transferred / backed up).
- Android: `ContentTimeAlarm.kt`: an exact RTC_WAKEUP alarm (the recorder's USE_EXACT_ALARM; inexact without the
  permission) -> `ContentTimeReceiver` arms tomorrow's and enqueues `ContentUpdateWorker` once (unique work
  `vespertv-content-time`, network required) with `setTime`. Armed at every launch and on each change (the
  `schedule` channel call), after a boot (`BootReceiver`), on TIME_SET / TIMEZONE_CHANGED (`WorkClockReceiver`), and
  after each firing. The wall time is computed per date (`nextAt`), so DST keeps 04:30 at 04:30. Music only = no
  alarm. Independent of "Update while VesperTV is closed" (that hourly job stays as the fallback).
- The run: `runInApp(setTime:)` (app engine, on screen or hidden) or the headless engine with the Dart entry-point
  argument `setTime`; `ContentUpdateRunner(force: true)` = the guide and every playlist `ContentDue.playlists` lists
  (Xtream + M3U links, the closed-app M3U size limit; never a file playlist), due or not, through
  `runDueCatalogSync(all: true)`. Each sync writes the usual last-sync times, so the hourly job finds nothing due
  after it. In-app runs go one at a time (`_inAppRun`).
- In use (on screen, `BoxInUse`) = `busy(in_use)` / `stopped(in_use)`, or the app opening over a headless run
  (`stopped(app_opened)`), or the app's engine still starting: tried again every 15 min (`retryLater`) until 3 h after
  the alarm, then `skipped(in_use)` and the next day's alarm.
- Send log: `ContentUpdates: set time 04:30 (+3m this device), next alarm 12-18 04:33, last run 12-17 04:33 ok`
  (under `ContentUpdateBg:`); runs are recorded with path `app-time` / `screen-time` / `closed`.
- Vesper AI / AI apps: settings key `content_update_time` ("04:30" / "off"; type time; get adds `last_updated` per
  playlist + `guide_last_updated`; "Android only" on Apple / computers) and action `update_content` (Update Content
  now: every enabled playlist + the guide behind the app; ran started / already_running / refused on a kids profile,
  with each playlist's last update; no TV question, like update_guide). vesper_help topic `content_updates`.
- Tests: test/content_update_time_test.dart (normalize, next run today / tomorrow / offset past midnight / DST, the
  offset kept, synced but not the offset, forced run, in use, file playlist, one at a time),
  vesper_settings_tool_test (+2), native ContentTimeAlarmTest (9: parse, next alarm incl. DST, retry window, what
  waits). Not run on a device.
