# Vesper Remote: plan (The Prez, 2026-12-14, not started)

Owner, 2026-12-14 (TVLink seen on Reddit): "a vesper remote. Instead of YouTube etc have our sections. Sports MediaHub on
demand etc work through same wifi". Photo of TVLink: C:/Users/aarse/.claude/uploads/40b4c1d6-1cdd-4276-86ad-8330fdde3d45/47e96886-image.jpg.

## What it is
A page inside VesperTV on the phone (Android + iPhone), not a separate app: Settings / ☰ > **Remote**, and a shortcut on
the phone's Home. It drives VesperTV on a TV in the same home, while VesperTV is open there. No power, no Home key, no
other apps: we can't, and saying so up front avoids "it doesn't turn my TV on" reports.

## The screen (portrait phone)
1. **Top:** the TV's name + what's on it now (channel logo, programme, a thin progress line; a movie: title + time left;
   a Sports Trak game: the score). Tap = the TV list (several TVs at home).
2. **Sections** (our version of TVLink's app tiles, 2 rows of 4): TV guide, On Demand, Sports Trak, Media Hub, V-Musik,
   Multiview, Recordings, Search. Only the tabs that TV's profile shows.
3. **Keys row:** Back, Home (VesperTV's Home page), Guide, Info, Options (the player's options row), Recall.
4. **Play row:** -skip, Play / Pause, +skip, CH- / CH+, Mute (VesperTV's own volume, not the TV's).
5. **Pad, three modes** (a switch, remembered): **D-pad** (big ring + OK, hold OK = hold), **Swipe** (touch pad: swipe =
   arrow, tap = OK, long press = hold OK, two-finger swipe = page), **123** (number keys for Your provider's channel
   numbers, Enter, and the Last channel key).
6. **Type:** when a text field on the TV has focus, the phone shows a text box with its keyboard and its mic (iPhone and
   Android dictation work there): what's typed goes to the TV's field live. This also fixes the TV keyboard trouble
   (Evilmaggot, onn 4K Pro, Fire TV voice).
Haptics on every press; landscape = pad on the right, keys on the left.

## What exists (reuse)
- **Finding and trusting the TV:** Play on TV (lib/services/play_on_tv/, 2,576 lines): UDP discovery on 47631, HTTP 47632,
  allow-once pairing ("Allow <phone> to play on this TV?"), X25519 keys remembered per device, sync-key trust for
  devices on the same sync, relay fallback. The remote uses the same discovery list and the same allowed phones.
- **Pressing keys on the TV:** Remote assistance's `RemoteAssistBridge.kt` (key / hold / tap / scroll injected into the
  activity with real repeats; works without INJECT_EVENTS) and `RemoteButtons` actions (Guide, Home, Play / Pause, CH,
  the player's tiles: `opt:audio`, `opt:subtitles`...).
- **Opening places:** Vesper AI's `open` / `player` tools, `PlayLink` (vespertv://play), the TV home's section openers.
- **What's playing:** PlaybackService / PlayingGame, already summarised for Vesper AI's `now_playing`.

## What's new
1. A **fast key channel**: one WebSocket per session on the same 47632 server (no HTTP per press), sealed with the pair
   key, a sequence number and a short window against replays. Target: under 50 ms a press on Wi-Fi; a press-and-hold
   sends down / up, not repeats (the TV makes its own repeats, as Remote assistance does).
2. **State back to the phone:** the TV pushes "now on" (title, channel, logo URL, position, playing / paused, which
   section, a text field focused: yes / no + its kind) on change, at most 2 a second.
3. **Text into the TV's field**: a `text` message that replaces the gated field's content (TvTextFieldGate), then
   Search / Done. Passwords: the phone shows dots, the TV never shows them in a notice.
4. The page itself + 8 languages.
No relay for the remote: same Wi-Fi only (owner's words). Remote assistance already covers "help from far away".

## Phases
1. **Keys + sections + now on** (Android TV / Fire TV / Google TV as the TV; Android phone + iPhone as the remote).
   The big part. Box-test on the Homatics and a Fire Stick: latency, holds, Back.
2. **Type + voice** into the TV's fields.
3. **Swipe pad + 123 + landscape**, haptics polish.
4. **Apple TV / computers as the TV**: needs a key-injection path on tvOS / Flutter desktop (none today: Remote
   assistance v1 is Android-only). Separate decision.

## Risks and limits
- Several phones on one TV: last press wins; the TV shows "Remote: <phone>" for 2 s when a new one starts.
- A phone asleep / Wi-Fi switching to mobile data: the page says "Not on the same Wi-Fi as the TV".
- Kids profile on the TV: the remote obeys the TV's profile (PIN-locked groups still ask the PIN on the TV).
- Battery on the TV: the WebSocket only while a remote page is open; the server already runs for Play on TV.
- Security: only allowed phones (the same list as Play on TV, Forget allowed phones in Settings); a TV can turn the
  remote off (Settings > Backup & devices > Play on TV, one switch for both, or its own: ask the owner).
- Apple review (iPhone remote): a remote for our own app on the local network is fine; the Local Network prompt text
  already exists for Play on TV.

## Owner's answers (2026-12-15)
"Vesper remote. Same as play on tv. Yes they can reorder them and same as top pill. Phase 1-2. Make some kinds of
transitional effects when needed. Use the same new style as our new frost theme with pills we already use. Something
appealing. Emphasis on responses time between phone input and TV response".
- Name **Vesper Remote**. One switch with Play on TV (Settings > Backup & devices > Play on TV), same allowed phones.
- Sections = the TV top pill's tabs in the TV viewer's own order (`vesper_tab_order` {tabs, more}); the phone can reorder
  them and that writes the same order (Move on the phone = Move on the pill).
- Phases 1 + 2 in the first test build.
- Look: the Frost theme's glass + our pills (`PhonePillShell` / `PillGlass`, FrostGlass panels), transitions where they
  help (pad press ripple, section tile -> TV switches, now-on card crossfade, text box sliding up when a TV field is
  focused). Never a live blur over a page that animates (§10 rule 13): bake or capture once.
- **Latency first.** Target press -> TV key under 40 ms on home Wi-Fi, measured and shown (debug line + Send log).
  - Socket open while the page is open, TCP_NODELAY.
  - Phone pings every 2 s, so Wi-Fi power save doesn't add 100-300 ms after an idle moment.
  - TV takes a low-latency Wi-Fi lock (`WIFI_MODE_FULL_LOW_LATENCY`, Android 10+) during a session.
  - One AES-GCM session key, no handshake per press.
  - Key straight to `RemoteAssistBridge` dispatch, no extra frame wait.
  - Holds = down / up with the TV's own repeats.
  - The phone's haptic and press ripple fire at once, not on the TV's ack.

## Questions for the owner (answered above)
1. Name on the button: "Remote", "Vesper Remote"?
2. Own switch on the TV, or the same as Play on TV?
3. Which 8 sections by default, and may the viewer reorder them?
4. Phase 1 alone as a first test build, or phases 1 + 2 together (typing is the part people ask for)?

## Computers as the TV (owner, 2026-12-16: a mini PC on a projector, used from the couch; `claude/remote-computers`)
`PlayOnTv.remoteHere` includes Windows, Mac and Linux. A computer uses Apple TV's path (keys made in the app, mpv's
player), with these differences:
- **Receiver**: off by default there (as Play on TV always was). Settings > Backup & devices > Vesper Remote says so
  and its button turns it on; Windows asks about the firewall the first time: allow private networks (said on that
  page and in the Play on TV help). Same allowed phones and pairing.
- **Keys** (`RemoteKeyInjector(backIsEscape, repeatOk)`): Back = the keyboard's Esc, so a screen's own Esc (side
  panel, sources, Multiview) comes first, then `DesktopBackKey`; held Back doesn't repeat. A computer doesn't run
  `HeldOkRepeat`, so a held OK repeats in the injector after 500 ms (hold menus).
- **Player** (`DesktopPlayerScreen`): registered with `RemoteButtons` as on Apple TV. A computer has no options row, so
  Options = its bar. While a phone is connected, OK opens a movie's bar too, its Up / Down open it, Left / Right skip
  (a keyboard alone behaves as before).
- **Window**: the first press of a connection (and a Play on TV message or question) brings it up from the taskbar,
  the notification area or behind other windows (`DesktopWindow.raise`; Windows may keep the keyboard elsewhere,
  which the phone's keys don't need). The receiver keeps listening while minimized (`PlayOnTv.hidden`).
- **Awake** (Windows): the screen and PC stay on while a phone is connected (`DesktopTray.holdScreen`, runner
  `keepScreenOn`). Mac / Linux: no such request.
- **Address**: the QR code skips virtual adapters (Hyper-V / WSL / Docker / VirtualBox / VPN) when a real one is there
  (`PlayOnTv.pickLocalAddress`).
- Also fixed for both mpv TVs: V-Musik playing shows on the phone's now-on card.
- Tests: test/vesper_remote_computer_test.dart. **Not tried on a real computer with a phone.**

## Volume - / + / Mute (owner, 2026-12-16: "just wish we could volume up/down")

- Protocol: actions `volume_up` / `volume_down` / `volume_mute` (RemoteActions); the TV's state says `vo` = `system` |
  `player` (absent = an older TV: the phone shows only the old Mute key), `vl` level 0-100, `vm` muted.
- Android TV / Fire TV: `RemoteAssistBridge.kt` `volume {dir}` = `AudioManager.adjustStreamVolume(STREAM_MUSIC,
  RAISE / LOWER / TOGGLE_MUTE, FLAG_SHOW_UI)` (the system's bar; CEC passes it to the TV on boxes that do), `volumeLevel`
  read when a phone connects. Never a KEYCODE_VOLUME_* into the activity (VesperTV only).
- Apple TV + computers (mpv): the player's volume in steps of 5 (`AppRemoteTvHost._volume`), saved as the device's
  player volume (`saveVolume` -> `setDesktopVolume`, unmutes), a TopNotice "VesperTV's volume: n%"; Mute = the existing
  app mute. tvOS gives apps no system volume. AetherEngine: its PlatformPlayer `setVolume` (not checked on device).
- Phone: a Volume pill under the play pill (held - / + repeat 400 ms then every 150 ms) with "The box's volume ·
  55 %" / "VesperTV's volume"; Android phones: the volume buttons drive the TV while the remote page is open and
  connected (HardwareKeyboard handler, the phone's media volume untouched meanwhile; iPhone: buttons only). The web
  remote has the same row.
- Send log `VesperRemote: volume up -> system (55 %)` / `-> player (60 %)`. Tests: test/vesper_remote_volume_test.dart.

## Slimmer remote + touch pad (2026-12-16, owner on 1337, phone remote on the Homatics)
"Volume works but it's just way too big", "even the shortcuts can be smaller", "the D-pad's size is the priority",
"a touch pad ... some people might like that". (1) Volume: one slim pill (`RemoteVolumePill`, 48 px): Mute (struck icon
when muted) at the left end, Volume -, "Box volume 100 %" / "VesperTV volume 55 %" / "... · Muted" in the middle,
Volume +; no labels; hold repeat unchanged. Strings renamed ("Box volume", "VesperTV volume"). (2) Sections: five tiles
a row on phones held upright too (22 px icon, 10.5 px label scaled to fit, ~52 px tall, >= 44). (3) The pad: 64-78 % of
the width (`remotePadRange`), grows into the room the rest leaves; when even 64 % doesn't fit the page scrolls at that
size (`_scrollsAt`) instead of shrinking it. (4) A switch at the pad's top right (D-pad / Touch pad, this phone only:
SharedPreferences `vesper_remote_touchpad`, in `_transferOnlySkipPrefixes`; the web page: localStorage
`vesper_remote_pad`). `TouchPadGestures` (lib/widgets/remote_touch_pad.dart, the same rules as the page's
`touchPadGestures`): a swipe of 24 px = one arrow, one more per 40 px, held 2 steps away = repeats after 380 ms then
tap = OK, 450 ms still = OK down until lift, a second finger cancels. Owner on 1338 ("hold Right to full screen I couldn't do"): the distance repeat sent separate presses, which the TV reads as taps; now a swiped arrow goes down at the swipe and up at the lift or the next step, and 300 ms still after it = held (a light buzz): one key down, the TV's own repeats, one key up, as a held D-pad wedge. While held, drifting the same way keeps it; a swipe back the other way (one step) lets go and presses that way. Keys go out as the
D-pad's (no protocol / TV change). Haptic + a short arrow flash per press. (5) News tile: the TV names it "News"
(`_label`), the phone and page map `news` to the newspaper icon and "News" for TVs that still send the id.
Not checked on a phone: the 375x667 fit (estimated: the page scrolls a little there, an iPhone Pro / Xiaomi 17 don't).
Tests: remote_touch_pad_test (7), vesper_remote_layout_test (4), web_remote.test.mjs (+1).
Owner on 1339 (holds work): with the player's options row open, a Right swipe moved in the row AND fired the player's
Right: the swiped key stayed down until the lift, so the TV made repeats. Now a swiped step is decided, not sent: at
the lift or the next 40 px step it goes out as one complete press (down + up together); only a finger kept still 300 ms
(within 12 px) on a step sends that arrow down, held until the lift, with no tap before it. A swipe back while held lets
go and decides the new step. Lifted swipes go out at the lift (no wait). App + web page; tests: a swipe held 250 ms then
lifted = one press with nothing down before, a 3-step swipe = 3 presses.
