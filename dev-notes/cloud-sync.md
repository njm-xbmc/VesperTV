# Cloud sync (sync code, no accounts)

Owner decisions (2026-11-04): no login, no data collection; a **sync code** links devices; data
is encrypted on the device and only the code holder can read it; the server deletes a sync
after **3 months without any device checking in**. Hosted on the VPS relay (`tools/pair_relay`,
`pair.vespertv.app`), next to Transfer's vault. ~400 active users (estimate) is tiny for it.

## What the server sees
An opaque id, a hashed write token, a version number, the expiry and ciphertext (≤ 4 MB).
No IP is stored (nginx `access_log off`, the relay logs no requests); a per-IP request counter
lives in memory only for rate limiting.

## Keys and codes
- **Sync secret**: 16 random bytes, made by the first device, kept by every linked device
  (device-only pref `vesper_sync_link`). `VaultKeys.fromMaster(secret)` gives the sync id, write
  token and AES-256-GCM key (the same HKDF scheme as Transfer, label space `vesper-vault-v1`).
  Never typed; nothing to brute-force offline.
- **Link code** (to add a device): 16 digits, the same as Transfer's code. The linked device
  uploads the secret to the **vault** (`/api/v/`, 10 minutes, envelope `kind: sync-link`); the new
  device types the code (or scans the QR, below) and gets the secret. `X-Vault-Once: 1` makes each
  link code single-use, for one device; Transfer uploads stay multi-read. Every link/recovery
  code for that secret shares the same limit of 4 devices per sync (6 since 2026-12-18, last section).
- **Scan to link (2026-11-20, owner: "Sync a phone? Scan the QR code"):** the Link a device QR
  holds `https://pair.vespertv.app/sync#<16 digits>` (`syncLinkUrl`); the code is after the `#`,
  which browsers never send, so it never reaches the server. Android opens VesperTV for it (an
  App Link: manifest `autoVerify` filter + the relay's `/.well-known/assetlinks.json` with the
  release cert), `SyncLinkBridge.kt` -> `SyncLinks` (lib/services/sync_link.dart) ->
  `openSyncLink`: Sync with the join screen filled in, Join focused, **it joins only on OK** (a
  stranger's QR would otherwise put this device's setup into their sync); a device that already
  syncs only gets a notice. Opened by a link on a fresh install, the "add your first playlist?"
  prompt is skipped. Without the app (or a verified link), the relay's `/sync` page shows the code
  and an "Open VesperTV" button (`intent://sync?c=` -> `vespertv://sync`). The recovery code's QR
  stays plain text. iPhone: not done (would need universal links).
- **Recovery code**: the secret itself, 26 characters of Crockford base32 (`ABCD-EFGH-…`). Shown
  once at setup ("Save this code. It's the only way back in if you lose all your devices. We
  can't recover it."), again behind the profile PIN, and as a QR. Optional in Backup & restore.
- **Reset sync code** (leak / sold box): overwrite the old encrypted snapshot with a reset
  marker, drop all its device slots, then start a new sync from this device's local data
  using a new secret and the same device id. Other devices must link again. Save the new
  recovery code. The marker expires after 30 days and refuses uploads meanwhile (410).

## What syncs (v1)
The same keys Transfer copies (`StorageService._transferable`): playlists, every viewer's
favourites, hidden groups/channels, own groups, watch positions, history, Sports Trak, Media Hub
sources/favourites/resume, settings. Device-only keys (layout, enabled playlists on this box,
caches, PIN lockout, current viewer, backup timer) never sync. Profile photos do not sync.
**Playlists from a file stay on their device** (2026-12-05, Add Playlist > File and Import from
storage): their copy never leaves it, so `StorageService.exportForSync` drops them from
`nox_playlists` (`LocalPlaylistFiles.isDeviceOnlyEntry`: `localFile` true, or an `imported_playlists`
copy that exists here; another box's copy synced by an older build has our path on Android but no
file here and stays synced, or leaving it out would delete it on its own box). Every write of a
synced `nox_playlists` (live, held for the launch, `applyHeld`) puts this device's own back
(`StorageService._keepDeviceOnlyPlaylists`; its entry wins over a copy still on the server), also when
the key is removed. Their per-playlist keys (favourites, hidden groups...) still sync, unused
elsewhere. Transfer and backups carry the copy (`vesper_imported_playlists`). Test:
sync_local_playlists_test (the relay case: a held rename at a Fast startup launch keeps the file
playlist). **Continue Watching does sync** (since 2026-11-04): each viewer's
`recently_played*` cache file travels as a `file:<name>` key, merges newest first (`mergeSync`
`newestFirst`; Media Hub Recently watched too, by source + title) and is live (`reloadForViewer`).
A missing file means "unknown", never "cleared" (`SyncEngine.keepWhenMissing`): Android may empty the
cache folder, and sync writes the history back instead of wiping every device.

## Profiles (checked 2026-11-04)
- Every profile syncs: the list (`nox_viewer_profiles`, merged per id), each one's keys (`__vp_<id>`
  suffix) and Continue Watching file. Which profile is active stays per device; switching on one box
  never moves another. One sync per device covers all profiles (Settings is PIN-gated for kids).
- Parental PIN (hashed) syncs, so it's the same everywhere; lockout counters stay per device.
- Deleting a profile removes it everywhere; a box using it falls back to Main at its next launch
  (`ViewerProfileService` init). Its history file counts as removed, not "missing"
  (`keepHistoryWhenMissing`).
- **Not synced: profile photos** (files up to 2 MB each): other devices show the default avatar.
- Profiles match on join by trimmed, case/accent-insensitive name. Main never remaps; only the
  first local duplicate claims an unambiguous server profile. Other duplicates keep their data.
  See `dev-notes/sync-profile-matching.md` for held migrations, suffixes and history-file ids.

## Size (measured 2026-11-04)
Owner's Windows install: 69 keys, 40 KB gzipped. Synthetic heavy user (13 playlists x ~1650 hidden
groups, 3 profiles, 3000 watched titles): ~600 KB gzipped, hidden groups = most of it. Cap raised
1 MB -> 4 MB (owner OK). Every upload is the whole snapshot: ~600 KB per push for such a user, at most
every 2 min while watching. If Send log `Sync: … pushed N KB` shows big users, split the snapshot
into parts (progress / lists / rest) so playback only sends a few KB.

## Applying while the app runs
Services read storage once at launch and keep their own copy, so a pulled value they own could be
saved back over by them. So:
- **Live keys** (`StorageService.isLiveSyncKey`: favourites, favourite groups/order, own groups,
  hidden groups/channels, watch positions, palette) are written at once and the app runs the
  profile-switch reload (`applyActiveViewer`, `reloadForViewer`, `reloadPaletteForViewer`).
- **Everything else** (playlists, Media Hub, settings, Sports Trak) is **held**
  (`SyncState.deferred`): already merged and on the server, written at the next launch, before the
  services load, by `CloudSyncService.applyHeldBeforeLoad` (every launch, also Fast startup): the
  same merge with the base standing in for the server (`SyncEngine.applyHeld`, no network). An
  empty `cloud_sync.json.held` file beside the state says something is held, so a launch with
  nothing held costs one file check. With Fast startup off, `syncBeforeLoad` (online, max 4 s)
  runs after it as before. A join that remapped playlist/profile ids holds everything, favourites
  included, until that launch.
  Held keys are never pushed back as old values. A local edit to one goes on top of what the sync
  meant to write (`rebaseHeldEdit`: lists by entry, JSON objects such as own groups / editor edits
  field by field, plain values = the edit), and the key stays held in the saved state until a
  round completes, so a round cut short (network, busy) rebases it again next time.
- **1.0.71 regression (fixed 2026-11-20, +922):** the fast launch (c2e5994) skipped the pre-load
  sync with Fast startup on (the default) and nothing else wrote held keys: linked TVs never got
  playlists / settings / editor changes, and after a remapping join nothing at all. An edit there
  plus one failed round then sent the stale list up as removals (TV 1's favourites 3 -> 1), and a
  new own group replaced the other TV's (non-list values were "the edit"). Tests in
  `cloud_sync_test.dart` (`linkedTvs`).
- The engine uploads before writing anything, and skips the round if the user changed one of the
  keys meanwhile (`SyncResult.busy`).

Wiring (`main.dart`): cold sync right after `StorageService.init`, then `startAutomatic()` (every
5 min), `AppLifecycleListener` resume, and `noteLocalChange` on PlaylistManager / ArchiveService /
PlaybackService notifications (at most one change-sync per 2 min, only if something differs).
Send log: `Sync: N in, N held, pushed N KB, T ms` / `Sync: failed (kind)`; never values.

## Merge (on the device; the server only stores the blob)
Each device keeps the **base**: the last snapshot it agreed with the server. On sync, per key:
- unchanged here since base → take the server's value (or its removal);
- changed here, not on the server → keep ours;
- changed on both → by kind:
  - **string list** (favourites, hidden sets): 3-way set merge (server's list + our additions −
    our removals);
  - **JSON list of objects with `id`** (playlists, Media Hub sources, viewer profiles): 3-way per
    id, the same rules per entry, newer stamp wins an entry both changed;
  - anything else: newest stamp wins (each key's stamp = when a device first uploaded the change).
- A device **joining** (no base yet) merges its lists in but takes the server's scalar values.

Uploads are conditional (`If-Match: <version>`); a 412 means another device uploaded meanwhile:
download, merge again, retry (max 3).

## Timing
Push a few seconds after a change (debounced) and when leaving the player; pull at start, when
the app comes back to the screen, when a show/movie page opens, and every 5 minutes while open
(`If-None-Match` → 304, a few bytes). No push notifications (they'd need Google/Amazon).

## Logins that refresh themselves (phase 3)
- Trakt/Simkl refresh tokens rotate: the device that refreshes must sync the new token at once.
- Jellyfin/Emby/Plex logins are per device: sync the server + user, each device signs in once.

## Server API (`relay.py`, `/api/sync/<id>`)
All current clients send `X-VesperTV-App` and a random `X-Sync-Device` id. A sync has at most
4 device slots, stored as hashes and last check-in times in `dev`; no hardware ids. Valid GETs
(including 304) and PUTs enroll/check in the device. A slot expires after 30 days idle; its
last-seen write is throttled to once an hour. New link/recovery codes never reset this budget.

- `GET` → 200 blob + `ETag: "<version>"`, 304 on `If-None-Match` match, 404. Refreshes the
  active snapshot's 3-month expiry (at most once a day); reset markers never extend their expiry.
- `PUT` (`X-Vault-Token`, `If-Match: "<version>"`, `"0"` = create) → 204 + new `ETag`;
  412 version mismatch, 403 wrong token, 413 over 4 MB, 507 shared disk cap. A reset adds
  `X-Sync-Revoke: 1`, overwrites the old snapshot, drops `dev`, sets `revoked: true` and a fixed
  30-day expiry. Further PUTs to that id get 410, including resets retried after success.
- Fourth device on GET/PUT → **403**, `X-Sync-Error: device-limit`, `X-Sync-Max-Devices: 3`.
  The client throws `SyncDeviceLimit`; the service clears its state and shows `SyncStatus.full`.
  This differs from 403 for a wrong write token, which has no device-limit header.
- `DELETE /api/sync/<id>/device` (`X-Vault-Token`, `X-Sync-Device`) → 204 / 404; frees only
  this device's slot, retaining the snapshot and other devices. Wrong token = 403, malformed
  device/token = 400. Stop syncing calls it best effort before deleting the local sync state.
- `DELETE /api/sync/<id>` (`X-Vault-Token`) → 204 / 404; removes the entire server copy.
- 429 over 1200 requests/hour per IP (in memory). Shares the vault's 2 GB disk cap.
- Legacy clients without `X-Sync-Device` remain allowed/unaccounted while
  `PAIR_SYNC_REQUIRE_DEVICE` is unset/0 (+609/+610 compatibility). With it set to 1, missing
  device ids are rejected with 400 on the slot-checking paths. Invalid supplied ids are always
  rejected. Changing that flag needs separate owner approval; no count endpoint was added.

`/api/v/<id>` link uploads add `X-Vault-Once: 1`: first GET returns the encrypted blob and deletes
both files; later GETs return 404. Vault uploads without that header retain Transfer's normal
multi-read lifetime. The relay never decrypts either snapshot or reset marker.

## Phases
1. **Core (this branch):** relay endpoint + tests; `cloud_sync.dart` (secret, link/recovery
   codes, client with retries), `sync_merge.dart` (pure merge), storage export/apply; unit +
   local-relay tests. No UI, no app wiring.
2. **App:** lifecycle + live apply + Send log (done, Claude); Settings > Device & data > **Sync**
   screen, playlist matching on join, relay tests/deploy prep, docs (Codex, HANDOFF pickup).
3. **Logins + polish:** token rotation, per-device media-server sign-in, reminder to save the
   recovery code, Backup & restore option.

Deploying the relay change needs the owner's OK (back up the service, restart only pair-relay).

## Device limit + reset wipe (Claude, 2026-11-04, owner-approved design)
- **4 devices per sync**, counted per sync (secret), not per link code: every code and the
  recovery code lead to the same sync id, so a new code never resets the count.
  Each device keeps a random `SyncState.deviceId` (state file key `device`; old states get one at
  their next sync) and sends `X-Sync-Device` on every sync call. The relay keeps a hash of it +
  last check-in in the meta (`dev`); a 4th id gets **403 + `X-Sync-Error: device-limit`**
  (`X-Sync-Max-Devices: 3`) -> `SyncDeviceLimit` -> `SyncStatus.full` (engine stopped, nothing
  kept). `joinWithLinkCode`/`joinWithRecoveryCode` throw `SyncDeviceLimit` for the screen.
  A device silent **30 days** loses its slot. **Stop syncing** frees the slot first
  (`DELETE /api/sync/<id>/device`, best effort). Requests without a device id are allowed and not
  counted until `PAIR_SYNC_REQUIRE_DEVICE=1` (test builds +609/+610 don't send one).
- **Link codes are single-use** (`X-Vault-Once: 1`): the relay deletes the code on the first
  download. Transfer codes are unchanged (any number of downloads until expiry).
- **Reset sync code** PUTs the reset marker with `X-Sync-Revoke: 1`: the encrypted snapshot is
  overwritten, all device slots dropped, later PUTs on the old id get **410**, and the marker
  itself is deleted after **30 days** (devices that were offline still learn of the reset).
  The resetting device keeps its device id on the new sync.
- Limitation (no accounts): a modified build could reuse another device's id. Fine for the
  normal app / casual sharing.

## Devices on this sync (Claude, 2026-11-29)
Reddit (Individual-Room27): "How can I see which devices are limited so I can manage them and avoid
waiting 30 days for a slot?" Settings > Backup & devices > Sync > **Devices on this sync**
(`_SyncDevicesScreen`): every place in use, most recently seen first, with the device's name, an icon
(TV / phone / computer), "This device" or "Last synced: <time>"; OK on another device = **Remove**.
- **Names never reach the server in clear:** each device sends `X-Sync-Label` on its sync calls =
  `SyncDeviceLabel` JSON (`n` name, `k` kind, `a` app version) sealed with the sync's vault key
  (`sealVaultBlob`, AAD = sync id), base64url. The relay keeps it beside the slot hash (`lbl` in the
  meta, dropped with the slot) and returns it in the list; any device holding the secret opens it.
  The sealed text is cached per sync + text (`_sealedLabels`): a new one each call would rewrite the
  meta each time. `describeSyncDevice`: Android `ro.product.manufacturer` + `model` (`syncDeviceName`
  drops a repeated maker), TV = `DeviceTypeService.isTelevision`; Apple TV; iPhone / iPad; computers
  `Windows · <hostname>`. 1.0.73 and older send no label: "A device without a name".
- **Relay:** `GET /api/sync/<id>/devices` (X-Vault-Token; X-Sync-Device marks `you`) -> `{max, idle,
  now, devices: [{id, seen, you, label?}]}`; `DELETE /api/sync/<id>/devices/<slot>` (X-Vault-Token)
  frees the slot and puts its hash in `gone` for 30 days: that device's next GET / PUT gets **403 +
  `X-Sync-Error: device-removed`** -> `SyncRemoved` -> `SyncStatus.removed` (engine stopped; linking
  it again gives it a new device id). Reset drops `gone` with everything else.
- **A device refused for the limit can make room:** `CloudSyncService._refused` keeps the secret it
  tried (memory only) so the Sync page shows Devices on this sync under the limit message; Remove ->
  `joinAgain()` -> back to the Sync page when it got the place.
- Tests: tools/pair_relay/test_sync.py (list, remove + gone, labels, reset), test/sync_devices_test.dart
  (sealed names against a local relay, removed device, refused device makes room, names).

## Lists a device left out are kept (Claude, 2026-12-01, GitHub #29)

A key missing from a device's upload used to be a removal everywhere. A build whose export drops lists (the non-Android
builds before 1.0.74 lost every string list after a restart, 5231a10) then emptied every other device's hidden groups at
their next sync (paulsmid: Mac + Android TV, every hidden group back after an update). Now hidden / shown groups, hidden
channels, starred groups and favourites (`keepSyncListWhenMissing`, sync_merge.dart) missing on the server while this
device and the base still hold them read as unchanged there (`SyncEngine.keepWhenServerMissing`, `_withKeptKeys`): this
device keeps its list and its upload puts it back. The same rule covers this device's own export (`keepWhenMissing`). The
app never removes these keys (none = an empty list, a deleted playlist keeps its keys); the one real removal is a deleted
profile's keys (`deleteViewerData`): a key of a profile missing from the synced profile list (`syncViewerIds`) still goes.
Log: `Sync: kept N list(s) another device left out: ...`; `syncKeyLabel` shortens playlist ids so keys stop showing as
`<token>`. test/sync_keep_lists_test.dart.

### CODEX PICKUP (sync device limit — completed 2026-11-04)
Done by Claude (committed on `claude/cloud-sync`): relay (`tools/pair_relay/relay.py`), client
(`cloud_sync.dart`, `cloud_sync_service.dart`, `cloud_transfer.dart`), the link-code test updated.
Initial checks: analyze 16, `test/cloud_sync_test.dart` 12/12, relay unittest OK.
**Codex follow-up checklist (items 1–5 now complete; verification below):**
1. **Sync screen** (`lib/screens/settings/sync_screen.dart`):
   - `SyncStatus.full` banner (like `revoked`): "This sync already has 4 devices. Stop syncing on
     one of them, then try again. A device unused for 30 days frees its place on its own."
   - Join screen: catch `SyncDeviceLimit` from `joinWithLinkCode`/`joinWithRecoveryCode` and show
     the same text (don't treat it as a wrong code).
   - **Reset confirmation text** (owner wording, polish it): "Resetting the sync code removes all
     your encrypted data from the server. Every other device stops syncing and must be linked
     again with a new code. Save the new recovery code." (replaces "Other devices will stop
     syncing until you link them again. Save the new recovery code.")
   - Link-a-device screen: say the code works for **one** device.
   - Optional: "Devices: n of 3" needs a relay count endpoint; skip unless the owner asks.
2. **Translations** for every new string: fr, es, it, el, de.
3. **Tests**: relay unittest cases (4th device 403 on GET and PUT, leave frees a slot, 30-day idle
   frees a slot, revoke drops `dev` + 30-day exp + 410 on PUT, `X-Vault-Once` deletes on first GET,
   Transfer vault still multi-read, `PAIR_SYNC_REQUIRE_DEVICE`); update
   `test_metadata_contains_only_hashed_token_expiry_size_version` for `dev`/`revoked`/`once`.
   Dart: limit -> `SyncStatus.full`, stop() calls leave, reset keeps deviceId, old state without
   `device` gets one.
4. **Docs**: remote guide Sync tab + FAQ + homepage "05 / SYNC" section in `docs/index.html`
   (4 devices, single-use link code, reset wording), README/help index regen, this file's Server
   API section (new endpoint/headers/status codes).
5. **Deploy prep only**: relay redeploy steps in `tools/pair_relay/README.md`. **Do not deploy,
   push, merge to main or release** without the owner's OK.

Codex verification (2026-11-04): analyzer **16 issues found**; **1,229 Flutter tests passed**
(including all 19 Sync widget tests and 17 core sync tests); **18 relay unittests passed**,
including the disposable smoke with device ids required. Guide extraction: **102 answers**;
**17 Node help tests** and **6 Python help deployment-script tests** pass locally.
The full-state join test also caught/fixed a parent-route focus steal: status changes under
the join page no longer move focus away from its retry action. All new strings have
FR/ES/IT/EL/DE entries. The relay-only redeploy instructions preserve compatibility for
+609/+610 (`PAIR_SYNC_REQUIRE_DEVICE` unset/0); changing that flag requires separate approval.
No deployment, push, merge to main, release, version bump or device installation was performed.
Exact commit and results: main-checkout `HANDOFF.md`.

## Sync on the viewer's own Tuliprox (Claude, 2026-12-01, `claude/tuliprox-sync`)
uzumaki (Tuliprox's dev), via the owner: Tuliprox users' sync could live on their own server, "that way they could
sync as many devices as they wish". Owner, on the limit: "There must be a way to sync everything": the sync still holds
everything (every playlist, Tuliprox or not); the Tuliprox only stores the sealed blob. **Tuliprox 3.3.215 (PR #1018)**
keeps it under the Player API: `{web_ui_path}/api/v1/me/vesper-sync/{id}` + `/device` + `/devices[/slot]`, same
contract as `/api/sync` here (ETag / If-Match / If-None-Match, X-Vault-Token, X-Sync-Device / -Label / -Revoke, 410,
`device-removed`), Bearer sign-in of the playlist user, `max: 0` (no limit), 29 B..4 MiB, 1200 requests / hour / user
(429), 90 days unused, `403 feature_disabled` when `player_features.vesper_sync` is off for the user, 507 when full.
Found through `GET /api/v1/me/capabilities` (`vesper_sync`, `vesper_sync_path`), not `player_api.php`.
- **Where it lives:** `SyncState.server` (`SyncServer`: `root`, `tuliprox`, Player API `base`, `user`, `pass`; null = our
  relay). The login travels only sealed (sync data, link code, the device's sync state file), so a device without that
  playlist can join. `SyncServer.authFor` = `Tuliprox.syncAuth` (`playerLogin`, 20 min cache); a 401 signs in again
  once (`SyncClient.reauth`), still 401 = `SyncServerRefused(signIn)`; `feature_disabled` = `(off)`; 507 = `(full)`
  (Tuliprox only: the relay keeps its old meanings).
- **Which Tuliprox:** `CloudSyncService.tuliproxHomes()` = `Tuliprox.syncHomes` over the playlists' logins
  (`playlistServerLogin`: Xtream, or an M3U `get.php` link), hosts known as Tuliprox (`_found`), capabilities
  `vesper_sync`; root = `syncRootOf(base, path)` (base + `/api/v1/me/vesper-sync`: keeps a reverse-proxy prefix).
- **Moving (`moveTo`):** probe the target (fetch), write the note `vesper_sync_home` (`SyncEngine.homeNote`: sync id +
  server JSON; synced, never transferred / backed up, a live key), sync the old copy (carries the note), then
  `SyncEngine.switchTo(target, follow: false)`: an older copy already on the target is REPLACED (base = that copy, so
  this device's values win; joining it would take the server's values for every plain key = settings revert + a stale
  note bouncing devices back), unless that copy's note already says "here" (another device moved there first: follow).
  Then sync there. This device's place on the old server is freed (`leave`).
- **Following:** after every successful sync `syncNow` asks `SyncEngine.movedElsewhere()` (the note in the merged base,
  this sync's id, another server) -> `switchTo(follow: true)`: keeps its base (the old copy the new one grew from), so a
  three-way merge keeps what changed there since; then syncs again. Window: a change made on the old copy by a device
  that hadn't moved yet, after the move, can be lost (seconds to minutes).
- **Joining:** a link code carries the server (`uploadSyncLink(server:)`); a recovery code first asks this device's
  Tuliprox homes (`_tuliproxHolding`), else our relay, whose old copy's note sends it on. Tuliprox devices read our
  relay's copy every 20 days (`keepRelayCopy`, no device id = no place) so it isn't deleted after 3 months.
- **Reset sync code** on a Tuliprox: the new sync starts on our relay and moves to the same Tuliprox (so the relay
  holds the note for the new id too).
- **Settings > Sync:** "Kept on ..." line; Set up sync asks where (`_SyncWhereScreen`) when a Tuliprox keeps it;
  **Move the sync to your Tuliprox server** / **back to VesperTV's server** (confirmations); the Tuliprox's refusal in
  words; Devices: "{used} devices on this sync ... no device limit" when `max` is 0. 16 strings x 8 languages.
- **A reverse proxy in front of Tuliprox** must let the upload through: nginx's default `client_max_body_size` is 1 MB, Tuliprox takes up to 4 MiB (uploads seen in user logs: 400-471 KB).
- Tests: tuliprox_sync_server_test (14: state / client / 401 / refusals / capabilities / homes / sign-in / playlist
  logins), tuliprox_sync_move_test (3: two local relay.py, one standing in for the Tuliprox: move there and back with
  no revert or bounce, a recovery-code join sent on, a second device moving back follows), sync_tuliprox_screen_test
  (6). Not yet run against the real Tuliprox (box test).

- **Tuliprox renames it to a generic sync API (uzumaki's brief, 2026-12-10, `claude/tuliprox-generic-sync`; not in a
  Tuliprox release yet, its CHANGELOG "Player sync API renamed to generic sync"):** base `/api/v1/me/vesper-sync` ->
  `/api/v1/me/sync`, capabilities `vesper_sync` / `vesper_sync_path` -> `sync` / `sync_path`, `player_features
  .vesper_sync` -> `.sync`, header `X-VesperTV-App: <version>` -> `X-Player-App: vespertv/<version>`. Routes below the
  base, bodies, ETags, `X-Sync-*`, 403 `feature_disabled`: unchanged; one sync id works on both paths. Servers before the
  rename have only the old names, servers after it both (the old ones are deprecated aliases, one warning per user in
  their log), later ones only the new. `TuliproxCapabilities.syncRoutes`: `sync` + `sync_path` first, else `vesper_sync`
  + `vesper_sync_path`, else `vesper_sync` without a path = the old routes on the base (as 1.0.75 read it), else no
  sync (no sync request). `Tuliprox.syncRootOf` puts either path on the base (never `/api/v1` twice). Every Tuliprox sync
  request (`SyncClient.tuliprox`) names the app both ways (`SyncClient.tuliproxAppHeaders`, version from package_info);
  our relay keeps `X-VesperTV-App: 1` alone (it refuses requests without it). **The old names can go** (the old-path
  fallback, `X-VesperTV-App` to Tuliprox) once Tuliprox drops the deprecated aliases: that only happens after a VesperTV
  stable with this change is out and old installs have updated. A device whose sync already lives on a Tuliprox saved the old root (`SyncState.server.root`): after a sync round
  that went through, `CloudSyncService.renameTuliproxRoot` (at most every 6 h) asks that server's capabilities for the
  same user; `sync` + `sync_path` offered (same host) and the new path answering for this sync (GET, version not behind)
  = the saved root moves there, version and base kept, log `Sync: Tuliprox renamed its sync routes, now on ...`. Never
  with only the old names. The next round failing on the new root puts the old one back and syncs again there
  (`_renamedFrom`, log `... failed, back on ...`); one round going through confirms it. Tests:
  tuliprox_sync_server_test (+6), tuliprox_sync_rename_test (5).

## Sync on the viewer's Dispatcharr (Claude, 2026-12-02, `claude/dispatcharr-sync`)
Owner (screenshot of Dispatcharr's User > App Data tab): "Can we somehow transfer sync to Dispatcharr server too ?". AMD asked
the Dispatcharr devs on their Discord: seth and SergeantPanda (lead) don't want an endpoint for one app, but are open to a
bigger default per-app limit that the admin can adjust. The version check (ETag / If-Match) wasn't answered. Owner: "Yes build it".

- **Dispatcharr App Data** (0.33+, `apps/accounts/app_data.py`): `GET/PUT/DELETE /api/accounts/users/me/app-data/<key>/`,
  any user level, the account's API key (`X-API-Key`, the one Settings > Dispatcharr already keeps) + the "UI" network rule.
  The value must be a JSON object (depth 8); 128 KiB per app, 1 MiB and 25 apps per user; `GET .../app-data/` = `limits`,
  `total_bytes`, `apps`. 404 `key_not_found`, 413 `value_too_large` / `total_too_large` / `body_too_large`, 409 `max_apps`.
  A PUT replaces the value: **no version check**.
- **Where:** `SyncServer.dispatcharrAt(server, apiKey:, user:)` (`dispatcharr: true`, root `<server>/api/accounts/users/me/app-data`);
  saved with `root: dispatcharr:<base>` so a build from before this one ignores the move note (`fromJson` null) and stays on the
  old copy instead of following to an address it can't talk to. The key travels sealed like a Tuliprox's password.
  `CloudSyncService.dispatcharrHome()` = the Settings > Dispatcharr login (no network); `_tuliproxHolding` asks it too (recovery code).
- **The value** under `vespertv.sync.<sync id>`: `v` version (unique: clock in µs-ish + random, `_appNextVersion`), `w` writer
  nonce, `b` the sealed snapshot (base64url, the same blob the relay keeps), `d` devices `{slot: {s: last upload, l: sealed label}}`,
  `g` removed slots. `SyncClient(appData: true)` routes every call there (`_appFetch`, `_appPut`, `_appWrite`, `_appDevices`,
  `_appRemoveDevice`, `_appLeave`, revoke = a sealed revoked blob, delete).
- **No If-Match, so:** a write GETs the version just before it (`SyncConflict` when it moved), PUTs a fresh nonce, waits
  `appDataSettle` (1.5 s) and reads it back: another nonce = someone wrote at the same moment = `SyncConflict` (the engine
  merges theirs and writes again; test: dispatcharr_sync_test "a write replaced at the same moment"). Still a hole: B's whole
  write landing between A's check-GET and A's PUT (one round trip) loses B's change on the server. B's own readback runs 1.5 s
  later, so this only happens when A's PUT takes longer than that.
- **Size:** before every write `_appCheckRoom` compares the value with the server's limits (`SyncServerProblem.tooBig` past one
  app, `.full` past what's left of the user's total, with `size` / `limit`). `moveTo` checks first (`checkRoomFor(base)` + 1 KB
  room): a sync too big never moves (Settings: "Your sync is {size}, and ... keeps up to {limit} for each app"). Logged syncs
  (Logs/, largest push per log, 2026-12-02): 17 of 27 fit 128 KiB, 21 fit 512 KiB, all 1 MiB.
- **Outgrew it later:** a live sync refused with tooBig / full on a Dispatcharr -> `CloudSyncService._moveBackFrom`: the relay
  note (`homeNote(null)`), `SyncClient.markMoved(null)` (a sealed `moved` marker replaces the Dispatcharr copy), `switchTo(null)`,
  upload. Other devices reading the marker get `SyncMoved` -> follow (`_afterRefusal`). `switchTo(target, follow: false)` onto a
  marker replaces it (empty base). Settings: "The sync grew past what your Dispatcharr server ... keeps for one app".
- **Refusals in Dispatcharr words:** 401 = `signIn` (the key the sync keeps; move back, then move again), 403 = `network`
  (Dispatcharr's Network Access keeps this device's network out, as its sign-in answers: a phone away from home when only the
  home network may use the API; that device can't sync while away, nothing moves on its own), a 404 without App Data's code =
  `off` (older than 0.33), tooBig, full.
- **Devices on this sync:** no limit (`max` 0); rows update when a device uploads ("Each device shows when it last sent a change");
  Remove = row out + slot in `g` (that device stops: `SyncRemoved`); Stop syncing takes the row out.
- 11 strings x 8 languages; remote.html "Sync on your own Dispatcharr" + guide.json. Tests: dispatcharr_sync_test (8, a fake App
  Data server as Dispatcharr 0.34 answers), sync_dispatcharr_screen_test (5), sync_tuliprox_screen_test (fake updated). Not run
  against a real Dispatcharr yet.

## What each device uses: Profiles on this device (Part 1, 2026-12-15)

cillfog (Discord, "Per-user sync"): a profile synced between some devices only. Plan:
C:/Users/aarse/sync-choice-plan/PLAN.md (Part 2, "What this device syncs", parked). One sync for the household;
each device chooses locally which profiles it offers.

- Key `vesper_sync_profiles_hidden_here` (`AppConstants.keyProfilesHiddenHere`): the HIDDEN ids, in
  `_transferSkipPrefixes` (never synced or transferred), so a profile made on another device shows by default.
- `ViewerProfileService.shownProfiles` (= `profiles` minus hidden here, the active one always, never empty) for
  every place a viewer picks a profile: Who is watching?, Home's profiles row (its index-based places all read
  the one list), Settings > Profiles (hidden ones under "Not on this device", Show here), the profile editor
  (Show on this device switch; switching to a hidden one offers Show here first), Vesper AI `profiles` list /
  switch (rename / delete / parental on a hidden name = "not on this device"; the 12-profile cap counts all).
  `profiles` stays for data work: sync remap, `deleteViewerData`, migrations, V-Musik server logins and
  `SourceProfiles.pick` (lists every profile, hidden ones marked "Not on this device": listing only shown ones
  made "Every profile" turn a source OFF for the hidden ones household-wide).
- `setShownHere` / `whyNotHide`: the profile in use can't be hidden (short note, no switch under Settings), nor
  the last shown one. Main can be hidden.
- `profileSelectorApplies` (main.dart `_launchWithProfiles`, ProfileGate too): one shown profile = no Who's
  watching for Launch with profiles selector; a locked profile still asks (`lockActive`).
- Active profile deleted on another device: the first one shown here, Main only when none is left.
- A join that renames ids: `StorageService._followHiddenHere` (like `_followActiveViewer`).
- Background alerts (Notify me = `EpisodeAlertsBackground`, game reminders / goals =
  `SportsPhoneNotifications`) run for `getViewerProfilesHere()` only; Show here plans them again from then on.
- New profiles synced in show at the next launch (the service reads the list at start, as before).
- Delete still deletes everywhere; the confirm says so. Hidden profiles' data syncs through untouched.
- Tests: test/profiles_here_test.dart (10), vesper_profiles_tool_test (+1). Not done: a Home-row widget test (Home
  reads the same `shownProfiles`).


## What each device uses: parts + the mother ship (Part 2, 2026-12-17, `claude/sync-device-choice`)

Owner: "select a device and toggle what is being sync for it and directly on the device also ... a Mother ship
device that can control all and each device can also change their own". Plan: C:/Users/aarse/sync-choice-plan/PLAN.md.

- **Parts** (`lib/services/sync_parts.dart`): playlists, favourites, history, appearance, playback, media_hub, sports,
  music (ids are saved: never rename). `syncPartOf(key)`: longest matching prefix in `_partPrefixes` (per-viewer /
  per-playlist forms match too); no match = Appearance, so a new key never silently stops syncing. Always synced
  (`syncPartOf` = null): profiles, the PIN (+ fail count / lock), `keySyncHome`, the device entries and the mother ship.
  A new key that belongs to another part: add its prefix there (Appearance is the default, not a list).
- **Engine** (`SyncEngine.skipKey`, cloud_sync.dart): a skipped key reads as the server's value (the base's while the
  server lacks it) before the stamps and after the fetch, so the device never stamps, uploads or removes it, and the
  write loop never writes it (log `Sync: N key(s) passed through (parts off)`). Held keys of an off part are dropped,
  pending stamps too. The base saved is the merged (= server) values as always. #29 safe: a key missing here reads as
  the server's, never as a removal. `takeSynced(keys)`: a part back on holds its differing keys like a join's
  (`SyncState.deferred`), so the next sync writes the server's copy (or the cold start does: `applyHeld`); a key only
  this device has is removed. Tests: test/sync_parts_test.dart (17).
- **Entries**: `vesper_sync_device_<slot>` (slot = `syncDeviceSlot(deviceId)`, the id Devices on this sync shows)
  = `SyncDeviceChoice` JSON {name, off, profilesHidden, locked, by, at}; `vesper_sync_mothership` = {id: slot, at}. Both
  synced only (in `_transferSkipPrefixes`, let through by `_syncable` like `keySyncHome`) and live keys. One key per device:
  two devices editing different devices never conflict; one entry = last write wins. This device's slot is
  `vesper_sync_own_slot` (device-only, cleared by Stop syncing with every entry). No entry = everything on, no profile
  hidden (older builds). The first successful sync writes this device's entry once (`_seedOwnChoice`), Part 1's
  device-only hidden profiles in it; `StorageService.getProfilesHiddenHere` reads the entry first and keeps the old key in
  step as the fallback (sync off). Removing a device in Devices on this sync removes its entry (and the mother ship if it
  was).
- **CloudSyncService**: `_followOwnChoice` reads this device's entry into `engine.skipKey` when the engine is made (so
  `applyHeldBeforeLoad` at a cold start already skips: tested), before every sync and after it; a part that went from
  off to on (here, or the mother ship's entry arriving) runs `takeSynced` + one more round. A part the mother ship turns
  OFF takes effect from the device's next sync (the sync that brings the entry still writes that part once).
  `canEdit(slot)` = the mother ship, or the device itself unless locked. `makeMothership` (the page asks the parental PIN
  when set, else a confirm). Send log `Sync: parts off here: ...`.
- **Playlists & guide off** (The Prez's question, chose the note): favourites / hides / order keys carry playlist ids;
  with Playlists off a device keeps its own list, so a playlist added separately there has another id and the other
  parts' entries don't match it. The join remap (`matchSyncJoin`) is NOT kept running for them. Nothing is deleted
  either way: removing a playlist only changes `keyPlaylists` + `keyPlaylistsOff` (both Playlists, passed through);
  favourites of unknown ids just sit there. The switch says so. Test: sync_device_choice_test "Playlists off here".
- **UI** (sync_screen.dart): Sync > What this device syncs (`SyncDeviceScreen`: 8 switches with one line each, the
  warning before a part comes back, Profiles on this device, Make this the mother ship); Devices on this sync: OK on a
  device = its page (read-only unless the mother ship; Lock this device's choices; Remove), rows say Mother ship and
  "Keeps its own: ...". Profiles on this device refuses changes while locked.
- Tests: sync_device_choice_test (8, phone service + a box engine on the local relay: entry seeded, part off both ways,
  cold-start held key, the mother ship turning a part back on, lock + take over, Playlists off deletes nothing,
  remove / stop), sync_device_screen_test (5).
- **The Monkey's review (fixed):** an entry's `profilesHidden` is null until that device itself fills it from Part 1's
  key (`_seedOwnChoice`, also when the mother ship wrote the entry first), so a mother ship's write never shows profiles
  the device had hidden; `getProfilesHiddenHere` falls back to the old key while it's null. Every way of leaving or
  starting a sync (stop, revoked, removed, refused for the limit, set up, join) clears the entries (`_forgetChoices`;
  Reset sync code keeps only this device's own), so another sync never gets a ghost entry, lock or mother ship. Profiles
  on this device changes reach the sync within the 2-minute change window (ViewerProfileService -> noteLocalChange).
- **Known limits:** the sync that brings "part X off" from the mother ship still writes X once with the old setting
  (fixing it means reading the entry from the pulled snapshot before the merge). When the mother ship turns a part back
  on for a device, that device's own copy is replaced without a question on it (the warning shows on the mother ship).
- Not done: a mother ship removing a profile from a device that uses it right now waits for that device's own rules
  (the profile in use always shows); no tvOS-specific UI check (shared Dart, not run on a device).

## Profile-first sync: a profile's own sync (steps 2-4, 2026-12-17, `claude/profile-sync`)

Owner + cillfog (Discord): each profile its own sync, a household optional; a profile's Devices page. Owner-facing plan:
https://claude.ai/artifact/Y1WqQRZFrZP7SsiXmjLN49, technical brief C:/Users/aarse/sync-choice-plan/PROFILE-FIRST.md. Built
on Part 2 (`claude/sync-device-choice`).
- **Step 2, which settings are a profile's** (`lib/services/profile_keys.dart`): every base that goes through
  `StorageService._vk` / `_vkp` (exact names + families like `nox_hidden_groups_<playlist>`), Media Hub's option sections,
  the helpers that pass keys on. Main's settings are the bare keys, another profile's end in `__vp_<id>`:
  `profileKeyOwner` / `canonicalProfileKey` (Main's form) / `localProfileKey`. test/profile_keys_test.dart reads
  storage_service.dart and fails on a `_vk` setting missing from the list (it found `vesper_archive_playback` at once).
- **Step 3, a profile's own sync** (`lib/services/profile_sync.dart` + CloudSyncService): a second `SyncEngine` per
  profile, an ordinary sync on the same server as the household (relay / Tuliprox / Dispatcharr: each keyed by its own
  sync id), data = `ProfileSyncData` (that profile's settings under Main's names; only profile settings are ever
  written from it). The household's note, one key per profile `vesper_sync_profile_sync_<viewer>` = {s: secret,
  server, by, at} (`ProfileSyncLink`; one key each so two devices giving two profiles their own sync at once keep both;
  synced with the household only, always synced whatever parts are off, never transferred), says which profiles have
  one. The household engine's `SyncEngine.leaveOut` (+ `leavesOutKey = householdLeavesOut`) drops those profiles'
  settings from every side of the merge (this device, the server's copy, the base, held + pending), going by the
  SERVER's note (+ profiles shared here, minus the ones this device is putting back): by this device's own copy of the
  note, a device that hadn't seen another device put a profile back stripped its settings from the household's server: never uploaded, never written, never read as removed; the upload drops
  them from the household's server copy. After each successful household round `_syncProfiles` runs every profile sync in
  the note that shows here (joins it = the engine's join rules: lists merge in, values are the profile sync's; a changed
  key re-joins), leaves the ones it no longer shows / no longer in the note (`stop(leave: true)`), held keys at launch
  (`_applyHeldProfiles`), local changes trigger a sync (`_profilesHaveChanges`). `giveOwnSync(viewer)`: refused with
  `ProfileSyncNotReady(names)` while a household device's label lacks `kProfileSyncFeature` (label field `s`,
  `SyncDeviceLabel.syncFeatures`; an older build would read the settings leaving as removals and delete them); uploads
  the profile's settings first (nothing changes if that fails), then writes the note and syncs. `returnToHousehold`:
  note entry gone, its sync left, two household rounds put the settings back. Stop syncing / joining another household
  ends the profile syncs here (`_forgetProfileSyncs`); Reset sync code keeps them. Logs `ProfileSync:` (profile ids cut
  to 6 characters, never values).
- **Step 4, a profile's Devices page** (service side): `SyncDeviceChoice.offFor` {viewer: parts} in each device's entry
  (household-synced like the rest of the entry; older builds drop it when they rewrite their own entry). A profile
  setting is skipped when its part is off for the whole device or for its profile (`syncSkipForDevice`; a profile
  sync's engine: `offForProfile`). Part back on = the synced copy (takeSynced), device or profile. API:
  `profileDevices(viewer)` (devices showing it, this one first; `ProfileDevice` = slot, off, deviceOff, canEdit),
  `setProfilePartsOff(slot, viewer, parts)`, `canEditProfileOn(slot, viewer)` (mother ship, or a device showing that
  profile unless the slot is locked), `removeProfileFrom(slot, viewer)`.
- **Step 5, playlists that belong to a profile:** `PlaylistProfile.owner` (viewer id, JSON `owner` only when set; older
  builds ignore it = everyone sees it, and drop it when they save). Only the owner sees it (`PlaylistManager._shown`,
  `shownProfiles`, `isPlaylistOffForViewer`, `playlistViewers`); `setPlaylistOwner(id, viewer | null)`,
  `playlistOwner(id)`. When the owner has its own sync (or is shared here from another home) the household export
  leaves the entry out of `nox_playlists` and an incoming household list keeps this device's copy (the same path as
  device-only file playlists, `_keepDeviceOnlyPlaylists`; the note arriving in the same changes counts), and the
  profile's sync carries it as the virtual key `vesper_profile_playlists` (its entries without `owner`;
  `StorageService.profilePlaylistsFor` / `setProfilePlaylists`, which puts the owner back with this device's id).
  Returning to the household puts it back in the household's list. Still loaded by every device that has the entry,
  even one not showing its owner (harmless, a provider connection only while something plays).
- **Step 6, Share on another TV:** `shareProfile(viewer)` (gives it its own sync first when needed) = a one-time
  10-minute code, transfer kind `profile-share` (`kProfileShareKind`; a sync link code never reads it).
  `addSharedProfile(code)` on the other home's TV: a new local id (`g` + 10 characters: every home's first profile is
  Main), the profile kept in the device-only `vesper_guest_profiles` [{profile, link}] (never synced with that TV's
  household, never transferred / backed up; `StorageService.getViewerProfiles` = the household's list + these,
  `setViewerProfiles` splits them back out, a deleted one takes its playlists along), then one sync before it is
  offered (its details arrive as the virtual key `vesper_profile_record` {name, colorIndex, isRestricted, isLocked},
  applied on shared-in profiles only; a Kids profile stays one). Its settings and playlists stay out of that TV's
  household (`profilesOutOfHousehold` = own syncs + shared-in). It syncs on a TV whose own sync is off too (`syncNow`
  runs the shared-in ones alone; change timers allow it, `_anySync`). Ends: its home removes that TV from the
  profile's Devices page (`removeProfileFrom(slot, viewer, sharedTo: true)` -> the TV reads SyncRemoved), or changes
  the profile's key (`changeProfileKey`: new key uploaded by this device, the household's note updated, then the old
  key revoked -> the TV reads SyncRevoked), or the TV takes it off (`removeSharedProfile`): its entry, settings and
  playlists go there (`_endGuest`, `removeGuestProfile`) and `onProfilesChanged` (main.dart ->
  `ViewerProfileService.reloadProfiles`, which moves off it when it was in use). The profile's Devices page lists the
  TVs it is shared to (`ProfileDevice.sharedTo`, from the profile sync's own device list). Photos don't travel, on purpose (owner,
  2026-12-18: saves space on the relay; colour avatar there; Transfer / backups still carry them).
- **Step 8, Kids profiles with their own PIN and guardians:** `vesper_profile_pin` ({v, salt, hash} like the household
  PIN) and `vesper_profile_guardians` ([{id: a guardian profile's own sync id, name}]) are profile settings (in the
  registry by hand: stored with an explicit viewer id, `StorageService.getProfilePin` / `getProfileGuardians`), so they
  travel with the Kids profile to every TV. `ParentalPin(storage, viewerId:)` = that profile's own PIN (setPin /
  clearPin / hasOwnPin); the default instance checks, while a Kids profile with its own PIN is in use, that PIN
  (leaving it, Settings from it), else the household's. Failure counts / lockout stay the device's. `promptForPin` /
  `setupPinFlow` take `pin:` for a given profile's PIN. `shareProfile` of a Kids profile without its own PIN throws
  `ProfileSyncNeedsPin` (another home doesn't know this one's PIN). Guardians: `addGuardian(kid, guardian)` (gives the
  guardian its own sync first: its identity on every TV is that sync's id, `profileSyncId`), `removeGuardian`,
  `guardiansOf`, `activeIsGuardianOf(kid)` (the screens skip the PIN on the kid's page when true). The kid's allowed
  groups are its own settings and travel too (they only match where both homes' playlists name groups the same).
- **Review fixes (independent review agent, 2026-12-17):** (1) a profile put back by another device: this device's old
  copy gives way in the same round (`SyncEngine.takeServerFor` -> `_putBackElsewhere`: the last synced note listed it,
  the server's doesn't); the device putting it back first pulls the profile sync's latest (joined for it if needed),
  then uploads it in the round that drops the note entry (`_returning`). (2) A household playlist entry with the same id
  wins over a local copy that belongs to a profile (only file playlists win over it): a playlist given back to everyone
  was deleted household-wide. (3) Transfer and backups leave shared-in profiles out (their `__vp_<id>` settings and
  playlists) and a restore keeps them (`_isGuestKey`, `_dropGuestPlaylists`, `_keepGuestPlaylists`): a restore on the
  TV wiped them and their sync then deleted the other home's copy. (4) One note key per profile (above). (5) A removed
  shared-in profile's data goes before its entry. (6) Joining a profile's sync (first time, shown again, new key) takes
  that sync's copy (`SyncEngine.start(takeServer: true)`: every local key held; lists don't union back removed
  entries); a held key the merge left as it is is no longer kept held. Also: giveOwnSync syncs the household first and
  guards its new engine (`_giving`), profile rounds run one at a time (`_profilesRunning`), leaving the household frees
  the profile syncs' places, a shared-in profile's settings for that TV's own playlists stay on that TV
  (`householdPlaylistIds`), and this home's PIN still opens a Kids profile that has its own (a profile shared here
  must not lock the TV's home out).
- **Known limits:** a household device can read every profile's secret (the note sits in the household's sync); it only
  downloads the profiles it shows. A device that stops showing a profile keeps its old copy of that profile's
  settings (nothing is deleted). Media Hub sources are a household list with per-profile switches, so they don't move
  into a profile's sync. A profile deleted while it has its own sync leaves its note entry (harmless; its engine stops
  everywhere since the profile is unknown).
- Tests: test/profile_kids_pin_test.dart (2), test/profile_share_test.dart (13 with the Kids PIN, sharing a Kids
  profile and guardians; his TV adds Anna, nothing of her in his household, a TV without its own
  sync, the same code twice, removed / new key / taken off, deleting takes her playlists, Anna's side: Share, Devices
  page Remove, new key), test/playlist_profiles_test.dart (+1 owner), test/profile_keys_test.dart (7),
  test/profile_sync_test.dart (phone service + box + tablet on the local relay:
  waits for older devices, leaves the household, both ways, hidden = leaves, back in the household, Devices page,
  Appearance off for Main on the phone, stop).

### Send log: == Sync (2026-12-18, for the move to profile syncs)

Owner: "Add lines to the log if you need to help us migrate better". Send log now has a **== Sync** section
(`CloudSyncService.diagnostics`, hooked through `AppLog.syncSection`), written at send time: status + server kind, the
household's counts (settings here, last merge, unsent, held, how many left out for profiles with their own sync), this
device's place / mother ship / parts off / off for a profile / profiles hidden, **every device on the sync** (kind, never its
name: Android's can be the one its owner gave it, VesperTV version, profile syncs yes / no, last seen, parts off) + "Profile syncs known by N of M",
and **each profile** (kids / locked / shown here, own PIN + guardians, its settings count, own playlists, household or
own sync: given by which place and when, joined here, unsent / held, last sync, error), plus notes for profiles not on
this device. Never a secret, a sync id, an address or a device's name; places and profiles by 6 letters. Event
lines added: `ProfileSync: <profile> waits for N device(s) on an older VesperTV` and, once a run after the first good
round, `ProfileSync: N profile(s) with their own sync (...), G shared to this TV, this device runs E`.
Test: profile_sync_test "the Send log's sync section ...".

## The Sync page in Playlist Manager's look (2026-12-18, `claude/sync-panes`)
Owner: the Sync settings weren't plain enough for new users; then a photo of Playlist Manager's detail pane: that look.
`SyncScreen(page: home)` = the Sync page, `SyncScreen(tab:)` (`SyncTab` overview / devices / profiles / advanced):
- **Layout:** title + the status in plain words (`syncStatusText`), `GlassFilterChip` tabs (sideways scroll on a narrow
  screen), `SectionLabel` + `SettingsPanel` cards, two columns from 640 px, stacked below. Remote: Left / Right along the
  tabs, Down = the body's first control (`_firstControl`), Up from a column's first control = its tab, Up from the tabs =
  Back, Down from Back = the tab; side by side Right / Left cross columns (Playlist Manager's `_column` pattern, CLAUDE.md
  §10). Focus after an action stays on the row; a status change (setup, stop) lands on Sync now / Just me.
- **Overview:** This device (status, Restart now, Sync now, What this device syncs, Profiles on this device) and Your sync
  (devices · profiles count, where it is kept, last sync, Add a device, Add a profile from another home). No "I have a
  code" while on: joining another sync is refused there (a scanned code says "stop syncing here first").
- **Devices:** `devices()` loaded once when the page opens with sync on (and after a device page, Remove, Add a device);
  a card per device, this one first: kind · VesperTV version (`SyncDeviceLabel.app`), last synced, Mother ship (the word
  the UI already used), Keeps its own, "Needs the newer VesperTV for profile syncs" (`syncFeatures` without
  `kProfileSyncFeature`), What it syncs (`SyncDeviceScreen`), Remove (asks first); then the places line + Add a device.
- **Profiles:** a card per profile: photo, tag (With the household / With your devices for a person alone / Its own
  sync / Shared from another home), the devices that show it (`choiceOf(slot).profilesHidden`, from the loaded list), a
  plain line on what that means, **Change how (name) syncs** = `openSyncProfile` (the PIN / kids / guardian rules of
  `_unlockProfile`, then `SyncProfileScreen` with its actions as before).
- **Advanced:** Where it's kept (+ the moves), Recovery (recovery code, Reset sync code), This device (Stop syncing),
  How sync works (+ the restart / photos / file playlists note).
- **Sync off:** no tabs, Overview only: the first question on the page (Just me / My household), I have a code, New to
  sync? See how it works, Devices when refused for the limit, Add a profile from another home.
- **How sync works** (`sync/sync_how_it_works.dart`): 5 slides, pictures drawn from Material icons (no image files),
  PageView (swipe), Left / Right, OK = Next / Done on the last, dots, Back closes. Also Settings > Sync's
  `sync_how` row with sync off.
- Settings > Sync's rows now open the page's tabs (This device = Overview, Profiles, Devices, Advanced; the question =
  the page); Add a profile from another home only with sync off (it's on the page otherwise).
- Send log `== Sync`: "(no device limit)" instead of "(max 0)".
- Tests: sync_tabs_test (10: each tab at 960x540 and phone size, Back / tab moves, sync off, the slideshow),
  sync_screen_test's home cases rewritten for the tabs.

**Box 1348 follow-up (owner's photos: "Rookie mistake", "way too big"):** one Sync layout. The Sync category is the page
(`SettingsCategory.page`, `SettingsPageBuilder`): Settings' right pane shows `SyncScreen(entry:, help:)` (Right from the
categories focuses `entry`, the page hands it to the tab showing or Just me; Left at the page's left edge / the first tab
is ignored, so Settings' `_paneKey` goes back to the categories; nothing takes the remote while the categories have it);
a phone's Settings > Sync opens the page (also `SettingsCategoryScreen`); the category's rows stay for Settings search
only. Compact like Playlist Manager: Settings' `SettingRow`s (one line, the explanation in the help line), 15 / 12.5
text, cards 8 px padding; device cards = icon + name, "Phone · 1.0.77-dev.1346 · 09:45", tags, small icon actions (What
it syncs, Remove) 3 to a row; profiles 2x2 with a small icon action; the places line under the cards; the card header
no longer repeats the status (the page's top line says it); Advanced's restart / photos / file-playlists note is the help
line of How sync works. Remote inside a tab: each arrow goes to the nearest control that way by position (`_bodyKey`).
`sync_tabs_test` "Settings pane 960x540: every tab fits": scroll extent 0 on every tab with 3 devices (mother ship,
keeps Appearance, test-build versions) and 4 profiles. Shared row finder for tests: test/sync_rows.dart.

**Box 1349 follow-up (owner: "I don't see how to share my profile to another tv"):** his sync had an older device (the
Apple TV without profile syncs), so the profile page showed the older-devices branch and he couldn't tell why. The rule
stays; the reason shows: `profileSyncWaitsFor` ("Sharing and their own sync wait for: (device) (needs the newer
VesperTV). Update it or remove it in Devices.", names as the Devices tab gives them, an unnamed one = "A device without a
name") on the profile page above Open Sync > Devices (replaces "Update VesperTV on … first" + "Not used any more?…") and
once at the top of the Profiles tab (same for every profile, so one line, not one per card; shown while a profile can
still get its own sync). The cards' meaning line went to the help line of their action, so the tab still fits. The
keypad page and remote.html now give the path through the tabs: Sync > the Profiles tab > Change how … syncs > Share on
another TV.

### 6 devices per sync + a household cap across profile syncs (2026-12-18, `claude/sync-cap`)
Owner: ~866 synced devices used ~8 GB a month (2026-12-18) and the relay moved to Oracle (10 TB a month), so the limit
isn't about cost. 6 for now, reassessed with growth: "its easier to giveaway to users than it is to takeaway".
- Relay `SYNC_MAX_DEVICES` 4 -> 6 (`X-Sync-Max-Devices` / the devices list's `max` say 6); app `kSyncMaxDevices` 6
  (only used when the server doesn't say). Own Tuliprox / Dispatcharr: no limit, as before.
- Profile syncs are separate syncs on the relay, each with its own limit, and the relay can't tell they belong together
  (by design), so the app keeps a **household cap** `kHouseholdMaxDevices` = 6 (profile_sync.dart): the household
  sync's places + every profile sync it owns on VesperTV's server (`CloudSyncService.householdDevices`), each physical
  device once (`householdDeviceCount`: a household device joins its profile syncs with its household device id, so the
  relay place is the same; places sealing the same Play on TV id are one device too). A TV of another home a profile is
  shared to counts on top. A profile sync that can't be listed is left out; a household list that fails lets the action
  go (the server still has its own limit).
- Checked at: Share on another TV (+1, and the profile sync's own `max`), Add a device / link code (+1: the new device
  joins its profiles' syncs), Give (name) their own sync (+0: its devices are the household's; refused only past 6).
  Refusal = `SyncHouseholdFull` (a `SyncDeviceLimit`): "Your sync is at its limit of {max} devices. Remove one in
  Devices to make room." on the Profiles tab / profile page / Add a device. Not checked: the other home's TV adding the
  code (it can't see this household; the share-time check and the relay's own limit cover it), a recovery code join.
- "This sync already has {max} devices" and "That profile is already on {max} devices" now take the server's `max`.
- Relay hourly traffic line beside "app calls last hour" (tools/pair_relay/README.md): bytes in / out by kind and sync
  GET 200 / 304 + PUTs, totals only.
