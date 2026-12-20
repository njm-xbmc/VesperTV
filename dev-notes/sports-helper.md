# Sports helper add-on (2026-12-03, `claude/espn-refused`)

Reddit (vpnify on a Fire Stick / Pixel) and Discord (AlaskanAxeman, NordVPN): Sports Trak loads nothing with the VPN on,
fine with it off. ESPN (Akamai) answers 403 to most VPN servers' addresses (our VPS, a data-centre address, gets 200: not
every data centre is blocked). Owner: no proxy of ours ("bypassing ESPN protection services would probably break their
TOS"), then "The helper and ... let people use external players" (the external player option: `claude/external-player`).

## What it is
- A tiny separate Android app, **VesperTV Sports helper** (`android/sportshelper`, package
  `com.nox.nox_iptv.sportshelper`, signed with VesperTV's key). VPN apps split traffic per app (per Android UID), so a
  second screen inside VesperTV could never leave the VPN on its own: it has to be another app.
- The viewer leaves the helper out of the VPN; VesperTV and its streams stay in. Sports Trak's score requests go through
  the helper = the viewer's own connection, the same as turning the VPN off for Sports Trak alone.
- `FetchProvider` (ContentProvider, read-only): `content://com.nox.nox_iptv.sportshelper.fetch/get?u=<https link>` ->
  a pipe with `<HTTP status> <Retry-After or ->` on the first line, then the body (8 MB cap). Answers only
  `com.nox.nox_iptv` with a matching signature (signature permission `com.nox.nox_iptv.permission.SPORTS_FETCH`, declared
  by both apps so install order doesn't matter, plus a `checkSignatures` caller check) and only `https` GETs to
  `HelperRules.ALLOWED` (ESPN `site.api` / `site.web.api`, TheSportsDB, the CFL's two hosts): never an open proxy.
  `HelperRulesTest` (2).
- `InfoActivity`: a launcher entry (LAUNCHER + LEANBACK_LAUNCHER, VesperTV's banner) saying what to do. VPN apps' split
  tunneling lists often show launchable apps only.

## VesperTV side
- `SportsHelperLink.kt` (channel `vespertv/sports_helper`: `status`, `fetch` on a 4-thread pool), manifest permission +
  `<queries>` package.
- `lib/services/sports_helper.dart`: `SportsHelper` (status cache: `refresh()` at start and when Sports Trak opens;
  `routes(url)`; `fetch`; `install()` = `RemoteKeys.installAddonFrom(addonUrl)`, the remote buttons add-on's download +
  install) and `SportsHelperClient` (an `http.BaseClient` around SportsService's client: allowed hosts through the helper
  when installed, any failure = asked directly; `lastViaHelper`). Logos (`a.espncdn.com`, image cache) are not routed.
- Messages (`SportsService._refusedText`): refused through the helper = "leave VesperTV Sports helper out of the VPN";
  Android without it = "... or add the Sports helper (Settings > Sports Trak) and leave it out of the VPN"; elsewhere =
  "try another VPN server or turn the VPN off".
- Settings > Sports Trak > **Scores with a VPN** (Android only): Add the Sports helper (download + Android's installer) /
  Sports helper installed (OK = the reminder). 8 strings x 8 languages.
- Also on this branch: `EspnBackoffException.status` / `refused`, `EspnBackoff.probeIfRefused` (one request when Sports
  Trak opens after a 403 pause; a 200 ends it; 429 never shortened). Tests: espn_backoff_test (+3), sports_helper_test (7).

## Publishing
- `docs/addons/VesperTV-sports-helper.apk` = `https://vespertv.app/addons/VesperTV-sports-helper.apk` (GitHub Pages, on the
  push to main). Never attach it to a GitHub release (the updater installs a release's first `.apk`).
- Build: `flutter build apk --config-only` once, then from `android/`: `./gradlew :sportshelper:assembleRelease` ->
  `build/sportshelper/outputs/apk/release/`; verify the signature (CLAUDE.md §5), copy over the docs file, bump
  `versionCode` in its build.gradle.kts on any change.
- Not tested on a device with a VPN yet.

## Version 2: "VesperTV VPN helper" + V-Musik (2026-12-19, `claude/vpn-helper`)
Owner: "improve our helper or make it more obvious for users to install when the connection gets refused ... Also V-Musik
would need a similar helper. Many people get refused there too."
- Same package / URL (`docs/addons/VesperTV-sports-helper.apk`), so installed copies update; label + info text "VesperTV
  VPN helper"; versionCode 2.
- **Song pieces stay out of the helper** (measured 2026-12-19, owner-approved plan): resolveAudio = player API
  (`www.youtube.com/youtubei/v1/player`, POST) -> `hlsManifestUrl` (manifest.googlevideo.com) -> media playlist -> pieces
  on `rrN---sn-….googlevideo.com`. Every link carries `ip=<asker>` in `sparams`, but a piece resolved on the PC and fetched
  from the VPS got a 302 to another edge and then 200 (same 86 KB): a different address is redirected, not refused. The bot
  check ("not a bot") is on the player API only. So the helper does the player API, `/sw.js_data` (visitor id) and the
  manifests; the player fetches pieces on VesperTV's own connection (inside the VPN). Not proven against a real VPN exit:
  a piece 403 after a helper lookup logs `VpnHelper: song piece refused after a helper lookup` (MusicPlayer._failed; the
  first failure re-resolves through forgetMusicAudio as before).
- Helper: `FetchProvider.call("music", extras)` (url, method GET/POST, headers Bundle, body bytes) -> {status, body}; rules
  `HelperRules.allowedMusic` = POST `/youtubei/v1/player` and GET `/sw.js_data` on www.youtube.com, GET on
  manifest.googlevideo.com, nothing else (never `videoplayback`, never `/browse` etc.); headers passed only from
  `HelperRules.HEADERS` (no cookie / authorization: a signed-in V-Musik account never goes through the helper); POST <= 64
  KB, answer <= 900 KB (Binder). `HelperRulesTest` (+2).
- App: `SportsHelperLink.kt` `music` (contentResolver.call), `vpn` (active network TRANSPORT_VPN), `openVpnSettings`
  (Settings.ACTION_VPN_SETTINGS, false when the device has none). Dart: `SportsHelper.installedForMusic` (version >= 2),
  `vpnOn`, `openVpnSettings`, `routesMusic`, `fetchMusic`, `lastMusicViaHelper`; `VpnHelperMusicClient` wraps
  YouTubeStreams' client (trailers' player calls go through it too), any failure = asked directly with the same body.
- Prompt (`widgets/vpn_helper_prompt.dart`): `VpnHelper.needFor` = install (no helper, VPN on) / update (music, version 1)
  / leaveOut (installed and the request went through it, or VPN on) / none (no VPN = the old text). Sports Trak: the empty
  page with `SportsService.lastRefused` shows the text + one chip (the `nextgame` focus slot: Add the VPN helper / Open VPN
  settings), checked again on resume (AppLifecycleListener: refresh, retryIfRefused, reload). V-Musik:
  `MusicPlayer.vpnHelperPrompt` (main.dart, Android, never kAppStoreBinary) = a dialog after a bot check, else the old
  notice. Texts say "the music service", never the service's name.
- Tests: vpn_helper_test (8), sports_helper_test (+1, lastRefused).
- Not tested on a device with a VPN; the helper's `call` path not run on Android (only compiled).
