# Vesper Remote (phone drives VesperTV on a TV)

Owner-approved plan: `dev-notes/vesper-remote-plan.md` (phases 1 + 2, his answers at the end). Branch
`claude/vesper-remote` (General, 2026-12-15).

## What it does
A page in VesperTV on a phone (Android, iPhone) drives VesperTV on an Android TV / Fire TV / Google TV box or an Apple
TV (since TestFlight 1314, section "Apple TV as the TV") or a computer (section "Computers as the TV" in
vesper-remote-plan.md) on the same home network, while VesperTV is open there:
- top: what the TV plays now (live: channel + programme + progress; file: title + position; V-Musik: the song),
  crossfading when it changes; a tap on a channel / movie / episode (a full-screen cue at its right) = the TV goes
  full screen on it (Remote buttons' `full_screen`: the player over what's open, as OK on the preview); nothing
  playing, V-Musik, or the player already open = nothing at all, not even a notice (owner, box 1312);
- **Sections**: the TV pill's own tabs, in that TV profile's `vesper_tab_order` (pill tabs, then More's), the current
  one lit; tap = the TV opens it (`GuideKey.openMainTab` -> `TvHomeScreen._openDest`); **Edit order** (or hold a tile)
  reorders and writes the TV's own order (at least 2 tabs stay in the pill; under "In More" = in More); then
  **Settings**, always (never in the order, no hold): the TV's Settings through Remote buttons' `settings` = the TV
  home's `_openSettings` (its PIN, as the pill's More > Settings); lit while Settings covers the home. With no TV home
  (Sports Mode) `AppVesperHost` opened Settings without the PIN: it now asks it there too (Vesper AI and Remote
  buttons too);
- keys: Back, Home, Guide, Info, Options (the player's options row), Recall; the round pad (arrows + OK; a hold is a
  hold: down on touch, up on release, the TV repeats after 400 ms then every 50 ms like a remote); Rewind, CH-,
  Play / Pause, CH+, Fast forward (all down / up), Mute (VesperTV's own sound: controller volume 0 / 1, kept on zaps);
- **typing (phase 2)**: when a text field on the TV has focus (any `TvTextFieldGate` field: Search, logins...), a
  text box slides up on the phone with its keyboard (and its mic); each change goes into the TV's field as typed
  (`EditableTextState.userUpdateTextEditingValue`, cause keyboard: the field's onChanged runs), the action key
  (Search / Done / Next / Go / Send) runs the TV field's action. Passwords show as dots with an eye, never sent back
  in the state. The TV's bracketed remote hint ("(press OK to type)") is left out of the phone's label;
- a line under the pad: press -> TV time with p50 / p90, and the round trip.

Not done: TV power / system volume, the
Quick Settings tile and iOS 18 Control Center control (later, owner).

## Apple TV as the TV (owner, 2026-12-15: "Yes A for sure", for TestFlight 1314)
tvOS lets no app press keys, so the TV side makes them in Dart (`RemoteKeyInjector`,
lib/services/vesper_remote/remote_key_injector.dart): a phone's Android key code becomes a Flutter `KeyDownEvent` /
`KeyRepeatEvent` / `KeyUpEvent` handed to `HardwareKeyboard.handleKeyEvent` and then
`keyEventManager.keyMessageHandler` (the focus tree: early handlers, focused node and parents, late handlers), the
path `HeldOkRepeat` already takes for OK's repeats. Arrows -> arrow keys, OK -> select, the play row -> media keys,
CH+ / CH- -> channelUp / channelDown (DesktopPlayerScreen zaps on them), digits, Enter, Delete. A held key repeats
after 400 ms then every 50 ms (Android's numbers); OK / Enter are left to `HeldOkRepeat`, which repeats any activate
key that goes down. **Back** = a `popRoute` pushed on Flutter's navigation channel (`ui.channelBuffers`), what the
tvOS engine sends for Menu, so PopScope, the TV home's Back chain and AppleTvMenu's notes take it as theirs (at the
TV home's root it arms AppleTvMenu's exit like an in-app Back; it never leaves the app by itself). A key the Siri
Remote holds isn't pressed again; the last phone leaving releases anything still held.
- **What plays** is mpv's (`AppRemoteTvHost(mpv: isAppleTv)`): DesktopPlayerScreen registers with RemoteButtons on
  Apple TV as `RemotePlayerTarget` + `RemoteMpvScreen` (lib/services/vesper_remote/remote_mpv.dart), else the guide's
  preview (`DesktopMiniPlayer`). Now-on card from its channel + mpv's position / pause; the card's tap = the preview
  full screen on the same player (`take()`, as OK on it in the guide); Info = the player bar, Options = the options
  row, Recall = its Recall picker, Mute = mpv's volume 0 / the viewer's own (kept at 0 after a zap: the 1 s poll).
- The QR (Settings > Backup & devices > Vesper Remote, the pill's More) and the web page work as on a box; the
  Info.plist local-network texts (iOS + tvOS) name Vesper Remote.
- Tests: test/vesper_remote_apple_tv_test.dart (keys reach the focused widget, holds repeat, OK left to
  HeldOkRepeat, a key the Siri Remote holds, release all, Back closes the top page through the real navigation
  channel, key codes, the host's routing and the preview's now-on card). **Not run on an Apple TV**: the owner's own
  Apple TV test of 1314 is the first. Fallback if it misbehaves there: `remoteHere` back to Android boxes, and the
  phone's TV list says it doesn't work with Apple TV yet.

## Trust and protocol (lib/services/vesper_remote/)
- Same switch and allowed phones as Play on TV (`PlayOnTvReceiver`, port 47632): the TV's hello lists `remote` in its
  features. A phone on the TV's sync joins at once (keys from the sync secret); another phone is asked once on the TV:
  "Allow {phone} to control VesperTV on this TV?" (OK remembers it, Settings > Play on TV > Forget allowed phones).
- WebSocket at `/vtv-play/remote` on the same server, upgraded by hand (`detachSocket`), TCP_NODELAY both ends, no
  compression. Handshake in text frames: hello (id, name, pub, sync tag, one-time challenge) -> join (mode sync |
  pair, nonce, sealed {n, k, t}, aad `vtv-remote/join/<mode>/<tvId>/<challenge>`) -> `{'j': ok | asking | refused |
  busy | notready | off}`. Session key = HKDF-SHA256(base, salt `challenge|nonce`, info `vesper-remote-v1/session`).
- Frames: `[seq u64][AES-256-GCM ciphertext + tag]`, nonce = direction byte + seq, aad `vtv-remote/1`, 64-wide replay
  window (a frame counts as seen only once it opens). Phone -> TV: key (d / u / p), action, open tab, text, reorder,
  ping (every 2 s), bye. TV -> phone: ack (with the TV's own handling time), pong, state (at most every 500 ms, only
  when it changed; the position only on > 3 s drift; plus a 1 s poll while a session is open).
- The TV ends a session after 10 s with nothing, 20 s of a held key releases it, at most 6 sessions. Keys go to
  `RemoteAssistBridge` (keyDown / keyUp / keysUp, dispatched on the main thread like Remote assistance's); the TV
  holds `WIFI_MODE_FULL_LOW_LATENCY` (Android 10+, else HIGH_PERF) while a phone is on, and so does an Android phone.
- The phone's link closes (a bye) when the app leaves the screen and comes back when it returns
  (`AppLifecycleListener` in the page): Android keeps the engine after the window closes, so the page would otherwise
  keep pinging.

## Latency (measured 2026-12-15, emulators)
Android TV emulator (API 36) + phone emulator (API 34) on this PC, the phone reaching the TV through the host
(10.0.2.2 -> adb forward -> TV): Android TV emulators have no Wi-Fi interface, so discovery can't find them and the
address was typed in. 62 presses (Up / Down in the guide):
- press -> TV key: **p50 6.7 ms, p90 11.0 ms** (target: under 40 ms); round trip p50 9.8, p90 17.6 ms;
- the TV's own part (frame in -> key dispatched): p50 3.7 ms, p90 6.7 ms (122 key events).
Not measured on real Wi-Fi with a real box (the adb forward adds its own hop; a home Wi-Fi with power save off should
land in the same range, Wi-Fi power save on a phone is the usual cause of 100+ ms spikes: hence the low-latency lock).
Send log lines: phone `VesperRemote: press -> TV X ms (p50 ..., p90 ..., N presses) · round trip ...` every 25 presses
and when the page closes; TV `VesperRemote: a remote left after N keys, the TV took p50 ... ms, p90 ... ms a key`.

## Shortcuts (owner, 2026-12-15)
- Android: the app icon's long press "Vesper Remote" (a dynamic shortcut published at each start on a phone: a static
  shortcuts.xml can't follow the alpha package / scheme) and **Add to Home screen** on the page
  (`requestPinShortcut`, Android 8+; the launcher asks the viewer itself; a launcher without pinned shortcuts = a
  message). Icon: `ic_shortcut_remote` (adaptive: a remote over the brand's black + the gold four-point star). Both open
  `vespertv://remote` (+ extra `vesper_remote`) on MainActivity; `RemoteShortcut.kt`, channel `vespertv/remote_shortcut`.
- iPhone: the icon's quick action (Info.plist `UIApplicationShortcutItems`, type `app.vespertv.remote`, symbol
  `av.remote`), `VesperRemoteShortcut` in AppDelegate.swift: a `FlutterSceneLifeCycleDelegate` registered when the
  implicit engine starts; a cold launch's `connectionOptions.shortcutItem` is kept for Dart's `takeLaunch`, a tap while
  running sends "open". Not on tvOS. **Swift not compiled here** (only the iOS CI compiles Swift; branch not pushed).
- **Remote-only start (Android)**: a launch from a shortcut opens the remote page alone: `_bootstrap` stops right after
  storage (`_remoteOnlyLaunch`: preferences for the theme and language, sync read from disk, Play on TV's identity;
  `RemoteLaunch.prepare`), no splash, no playlists / catalog / guide / channel, no StartupRoutes. It connects to the
  last TV (`play_on_tv_dev_remote_tv`, device-only) at once while it looks for TVs. Measured (phone emulator, cold):
  window drawn 0.9 s after the tap, page 18 ms into the start, pad connected 120 ms after the page opened.
  Back or the app leaving the screen = a full exit, so the next launch is a normal one.
  **The owner's rule: a shortcut never changes Settings > Open on** (nothing is saved for it; the start section and
  its crash guard are never touched): test/vesper_remote_launch_test.dart; checked on the emulator (Open on = Movies:
  shortcut launch, Back, normal launch = Movies).
- App already running (V-Musik playing...): the shortcut pushes the remote page over it (never a second one), Back
  returns there. iPhone: always this way (an iPhone app can't close itself, so a remote-only start would stay that way
  until the next relaunch): the quick action opens the page after the usual start.
- Entry points without a shortcut: the phone's header remote button and ☰ > Vesper Remote, Settings > Backup &
  devices > Vesper Remote (phones only: `VesperRemoteScreen.available` = `PlayOnTv.canSend`).

## On the web, no app needed (owner, 2026-12-15, branch `claude/web-remote`)
A TV box shows a QR code: Settings > Backup & devices > **Vesper Remote** (`WebRemoteQrScreen`, row only where
`PlayOnTv.remoteHere`) and the pill's More > Vesper Remote. It opens `http://<tv-ip>:<Play on TV port>/remote#<tvId>.<keyId>.<key>`,
a page the TV serves itself (`assets/remote/remote.html`, routes `/remote`, `/remote/manifest.json`, `/remote/icon.png` in
`PlayOnTvReceiver._webRemoteFile`, only with the remote on: Play on TV's switch). The page is the phone remote: the now-on
card (tap = full screen), the pill's tabs + Settings, keys, D-pad (holds), play row, typing into the TV's field, the
latency line; frost look, no blur; `navigator.vibrate` where it exists (never on iOS).
- **Trust:** the key is 32 random bytes in the URL fragment only (never sent to a server). Each QR opening makes a new key
  (`PlayOnTvReceiver.newWebRemote`), waiting in memory 15 min (4 at most); the first page that joins with it becomes an
  allowed phone (`web:<keyId>.<key>` in Play on TV's allowed list, device-only): no "Allow?" on the TV (scanning the
  TV's screen = being in the room). Forget allowed phones forgets them, waiting keys included.
- **Join:** mode `web` + `kid`; the who box is ChaCha20-Poly1305 with the QR key (`sealRemoteWebJson`, version byte 2,
  aad `RemoteAad.join('web', ...)`); session key HKDF-SHA256 as the app's; frames the app's format with
  ChaCha20-Poly1305 instead of AES-GCM (`RemoteCipher(web: true)`): an http page on a LAN address is no secure context,
  no WebCrypto, so the page brings plain-JS SHA-256 / HMAC / HKDF / ChaCha20-Poly1305 (Poly1305 on BigInt). Checked
  against node's own crypto (test/web_remote.test.mjs) and the same vectors in Dart (test/vesper_remote_web_test.dart).
- **Page:** the key goes to localStorage too; the fragment stays in the address so Add to Home Screen keeps it (an
  iPhone's Home screen copy has its own storage; the manifest has no start_url). The TV's words come in the page
  (`WebRemotePage.strings` translated by `tr`, `<` escaped). The TV checks Origin nowhere: the key is the gate. CSP:
  inline script / style only, images from anywhere (logos), the socket back to the TV.
- **Says what's wrong:** another TV answered at that address (`othertv`), the TV refused the key (forgotten) = scan
  again; three tries without reaching the TV = "Can't reach the TV ... if its address changed, scan its QR code
  again" (it keeps trying). A Home screen copy whose TV moved to another address can't even load the page (no offline
  cache over http: no service worker outside a secure context): the phone's browser shows its own error.
- Hidden page = a bye and the socket closes (the TV lets go at once); shown again = reconnects. One socket at a time
  (a second visibilitychange opened another: the TV kept two sessions). A new code scanned while the page is open only
  changes the '#': the page reloads with the new key (else it kept the old, forgotten one).
- Emulator run (Android TV + desktop Chrome through adb forward, 2026-12-15): page, manifest, icon and headers served;
  join with the QR key, no question; tap the card = full screen; Settings tile (lit while open); pad; Search typed live.
  Found there: Settings opened over another page had no focus (the TV home's guide restore took it back under the
  page; fixed, bugs-and-fixes row). Not checked: a real phone (iPhone Safari, Add to Home Screen), a real box.

## Tests
vesper_remote_protocol_test (frames, replay, latency maths, session key), vesper_remote_session_test (a real loopback
receiver + server + client: sync join, pair ask, refusal, key order + acks, held key release, pings, reorder, text,
raw replay, wrong challenge), vesper_remote_tv_test (field read / typing, passwords, numbers, tab order merge, label
trim, full screen only with something playing and no player open, Settings, Sports Mode's Settings asks the PIN),
vesper_remote_launch_test (Open on untouched, the next launch's section, the pad's zones and holds, the now-on card +
its tap, the Settings tile, the text box). The web remote: test/web_remote.test.mjs (node: the page's crypto against
node's, the shared vectors, a whole session against a fake TV, replay, other TV, refused key, unreachable, tiles,
HTML escaping, zones, translations) and test/vesper_remote_web_test.dart (the vectors in Dart, the page routes and
headers, a web join over real sockets with no question, allowed after, unknown / wrong / forgotten keys refused,
every page text translated, the QR screen). Emulator run: everything above, landscape + portrait, Search typed live into the TV.

## Not checked
A real box + phone on Wi-Fi (latency there), an iPhone at all (the page, the quick action), Fire OS / Google TV focus
quirks with the TV's own keyboard up while the phone types, a TV profile with Main tabs = column (the tiles follow the
same order; opening works through the same path).
