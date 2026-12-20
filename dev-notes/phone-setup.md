# Setup through a phone

Owner, 2026-12-14 (IDEA in HANDOFF, seen in Vesper Home): "set up everything from the phone, one QR". The Prez's go
with the plan, 2026-12-15, plus: the key also expires after 24 h and a new run makes a new key; the language picked on
the phone switches the TV and the page; the groups page rides the same session (no second QR); Apple: setup stays open
before any purchase, Finish lands on the walkthrough's last page (the purchase entry point there); a wrong password is
shown on the phone and the TV stays on the step. Branch `claude/phone-setup` (General).

## What the viewer sees

- The walkthrough's first page (`welcome`) has **Set up through my phone** beside Let's start, wherever phones can
  reach this device (`PhoneSetupScreen.offered` = `PlayOnTv.setupHere` = `canReceive`: TV boxes, Apple TV, computers;
  never a phone).
- The TV shows **one QR code** and the step list: a check mark when done, "skipped", the step the phone is on lit
  (gold). Under it: "{phone} is setting up this TV", or "Checking the playlist…" while a login is checked. **Use the
  remote instead** (and Back / Menu) closes it and the walkthrough goes on at the page of the step the phone was on
  (`WalkthroughHost.jumpTo`, `PhoneSetup.walkthroughPage`).
- The phone's page (`assets/remote/setup.html`, served by the TV at `/setup` like the web remote's `/remote`) walks
  the steps: Language, Basic or Advanced, Playlist (Xtream Codes or M3U + an optional guide link), Groups, Look (tabs,
  size, colour), Profile (name, a kids profile with its PIN), Open on, Sports Trak (the 13 base leagues), Finish. Basic
  leaves Profile, Open on and Sports Trak out, as the walkthrough does. Pills at the top go to any step; Back / Skip /
  Next under the card.
- **Each step applies on the TV at once**, through the same setters the walkthrough's pages and Settings use.
- **A step is done when the phone moves past it**, not when it writes a setting (owner, box 1315: Next on the English
  already picked showed no check mark). The page's Next sends `{next: true}` for the step (`nextFrom`), the TV marks
  it done (`PhoneSetup._passed`) whether or not its value changed; Next on Groups = Done with groups. Finish stays its
  own button; the playlist step with no playlist has no Next (Skip only). Skip marks "skipped"; Next later = done.
- **Finish** on the phone: the setup key goes, the TV's screen closes and the walkthrough opens its last page (Done;
  on Apple builds the purchase's entry point from `claude/apple-purchase` sits there). Nothing about setup is gated by
  the purchase: its gate is playback only.

## Never on the TV

No password, PIN or login is drawn on the TV. A refused login comes back to the phone only (the provider's own
words, `PlaylistManager.error`); the TV's line says only "Checking the playlist…". The kids profile's PIN is typed on
the phone: it becomes the household PIN when there is none, else it must be that PIN (`ParentalPin.verify`).

## Transport (the web remote's)

- Same server, port and socket as Vesper Remote (`/vtv-play/remote`), same web join (mode `web` + `kid`, the QR key
  in the URL fragment only), same frames (ChaCha20-Poly1305). The setup page's crypto and TV link ARE the remote
  page's: `remote.html` marks them `// VTV_CORE_START` ... `// VTV_CORE_END` and `WebRemotePage.setupPageIn` puts
  that part into `setup.html` where it says `/*VTV_CORE*/` (one copy; `Link` got `onMessage` for other messages).
- **The setup key**: `PlayOnTv.newSetupLink(fresh:)` makes 32 random bytes, saved device-only
  (`play_on_tv_dev_setup`: kid, key, time) so the same QR works after the app restarts; it lasts until Finish or
  **24 h** (`setupKeyLife`, `setupKeyFrom`); a new walkthrough run makes a new one (answer `phoneSetupKey`). A setup
  key never becomes an allowed phone (not in Play on TV's list, no question).
- `VesperRemoteServer(setupKey:, setup:)`: a join with the setup key is a setup session (`setup = true`): not counted
  as a remote, keys / actions ignored, refused when no setup screen is open on the TV (`PlayOnTv.setupHost` null);
  `remoteReady` keeps a remote's own "the TV's host is set" check.
- Messages: phone -> TV `sq` (`RemoteSetupAsk`: q, step, values, `go` = "the phone is on this step"), TV -> phone `sa`
  (`RemoteSetupAnswer`: q, ok, e = the error in the TV's language, x = extra: the groups page's link), TV -> phone `ss`
  (`RemoteSetupState`: steps + their state, the current one, choices: languages, palettes, start sections, leagues),
  pushed when it changes.
- **Language**: the page gets the TV's words and language at serve time (`/*VTV_LANG*/`); a state with another
  language reloads the page, so a language picked on the phone switches both.
- **Groups**: the TV starts the playlist editor's server (Group Management's "Use your phone") and sends its Groups
  page link (`qrUrlFor(tab: groups)`, with the editor's own code) over the setup session: the phone opens it in a new
  tab, no second QR. "Done with groups" (or Next) marks the step and starts an Xtream playlist's catalog download
  (`warmAllCategories`, as Add Playlist's Download after Choose Groups First). The editor server stops with the TV's
  screen.
- Closing the TV's screen closes the setup pages (`closeSetupPages`) and keeps the key: picking Set up through my
  phone again resumes with the same QR. A closed / asleep phone rejoins by itself, or by scanning the same QR.

## Files

`lib/screens/walkthrough/phone_setup.dart` (`PhoneSetup`: steps, state, apply), `phone_setup_screen.dart` (the TV's
screen, `PhoneSetupScreen.open`), `steps/start_steps.dart` (the button), `walkthrough_step.dart` + `walkthrough_screen.dart`
(`jumpTo`), `services/vesper_remote/remote_protocol.dart` (`sq` / `sa` / `ss`), `remote_server.dart` (setup sessions),
`services/play_on_tv/play_on_tv.dart` (key, link, host), `play_on_tv_receiver.dart` (`/setup`), `web_remote_page.dart`
(`setupStrings`, `setupPageIn`), `assets/remote/setup.html`, `remote.html` (core markers). 42 strings x 8 languages
(Sonnet agent).

## Tests

- test/phone_setup.test.mjs (node): the page built with the remote's core once, the setup key kept under its own name,
  a whole session against a fake TV (state, a playlist asked, a wrong password answered, the `go` asks), the reload
  on another language.
- test/phone_setup_test.dart: every page text listed and translated in 8 languages; `setupPageIn` (core once, words,
  language, no text closes the script); the key's 24 h; over real sockets: the setup key joins (no allowed phone, not
  a remote), the wrong password told on the phone with nothing kept and the TV on the step, then the right one; the
  language; no setup open / an unknown key refused; the kids profile's PIN; Finish; Basic's shorter list.
- test/phone_setup_screen_test.dart: QR + steps, the phone's step lit, Use the remote instead -> the walkthrough on that
  step, a typed password never on the TV, Finish -> the last page, Back = the remote.

## Not done / not checked

- Out of v1 (the plan): the relay (away from the Wi-Fi), photos and wallpaper, Media Hub server logins, V-Musik
  sign-in, Trakt, Sync, free guides: those stay on the TV's own walkthrough pages.
- Run on the Android TV emulator (build 1314 from this branch) with desktop Chrome as the phone (adb forward), 2026-12-15:
  the button, QR, French picked on the phone (TV and page both French), a refused Xtream login told on the phone with
  the TV on its step and nothing kept, an M3U added, the groups page opened from the session's link (the editor on that
  playlist's Groups), Aqua at once, a kids profile with its PIN (never on the TV), Open on, leagues, Finish (the phone
  says All set, the TV on the walkthrough's last page), the link refused after Finish, a new key per run. Found and fixed
  there: opening the groups page from a blank tab lost the session (a hidden page lets the TV go), so the link is asked
  for when the step shows and opened as a plain link; "Exception:" left off a refused login; the walkthrough's own
  "Skip for now".
- Not run: a real phone's browser (iPhone Safari, Android Chrome's keyboard), a real box, an Apple TV (Swift untouched;
  the tvOS CI only compiles), a computer (its firewall question when Play on TV is turned on from the screen).
